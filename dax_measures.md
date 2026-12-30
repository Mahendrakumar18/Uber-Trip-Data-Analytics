# DAX: create in this order

## A. Tables (Modeling > New table)
```dax
DimDate =
ADDCOLUMNS (
    CALENDAR ( DATE ( 2024, 6, 1 ), DATE ( 2024, 6, 30 ) ),
    "Day Name", FORMAT ( [Date], "ddd" ),
    "Day No", WEEKDAY ( [Date], 2 ),
    "Day Type", IF ( WEEKDAY ( [Date], 2 ) > 5, "Weekend", "Weekday" ),
    "Week Block", INT ( ( DAY ( [Date] ) - 1 ) / 7 ) + 1
)
```
```dax
DimPickupLocation = DimLocation
```
```dax
DimDropoffLocation = DimLocation
```
```dax
Measure Selector =
DATATABLE ( "Measure", STRING, "Order", INTEGER,
    { { "Total Bookings", 1 }, { "Total Booking Value", 2 }, { "Total Trip Distance", 3 } } )
```
Then: sort `Day Name` by `Day No`, and `Measure` by `Order` (Column tools > Sort by column).
Mark `DimDate` as date table. In Model view, drag the three relationships shown in `data_model.md`. Hide `DimLocation`.

## B. Calculated columns on FactTrips (New column), after the relationships exist
```dax
Value Band =
SWITCH ( TRUE (),
    FactTrips[Booking Value] < 10, "1. Under 10",
    FactTrips[Booking Value] < 20, "2. 10 to 20",
    FactTrips[Booking Value] < 30, "3. 20 to 30",
    FactTrips[Booking Value] < 50, "4. 30 to 50",
    "5. 50 and over" )
```
```dax
Route =
RELATED ( DimPickupLocation[Location Label] ) & " to " & RELATED ( DimDropoffLocation[Location Label] )
```

## C. Measures (right-click FactTrips > New measure, one at a time)
```dax
Total Bookings = COUNTROWS ( FactTrips )
Total Fare Amount = SUM ( FactTrips[Fare Amount] )
Total Surge Fee = SUM ( FactTrips[Surge Fee] )
Total Booking Value = SUM ( FactTrips[Booking Value] )
Average Booking Value = DIVIDE ( [Total Booking Value], [Total Bookings] )
Average Fare = DIVIDE ( [Total Fare Amount], [Total Bookings] )
Total Trip Distance = SUM ( FactTrips[Trip Distance (mi)] )
Average Trip Distance = AVERAGE ( FactTrips[Trip Distance (mi)] )
Average Trip Time = CALCULATE ( AVERAGE ( FactTrips[Trip Duration (min)] ), KEEPFILTERS ( FactTrips[Duration Status] = "Valid" ) )
Average Trip Time All = AVERAGE ( FactTrips[Trip Duration (min)] )
Revenue per Mile = DIVIDE ( [Total Booking Value], [Total Trip Distance] )
Surge Share = DIVIDE ( [Total Surge Fee], [Total Booking Value] )
Farthest Trip = MAX ( FactTrips[Trip Distance (mi)] )
Weekday Bookings = CALCULATE ( [Total Bookings], KEEPFILTERS ( DimDate[Day Type] = "Weekday" ) )
Weekend Bookings = CALCULATE ( [Total Bookings], KEEPFILTERS ( DimDate[Day Type] = "Weekend" ) )
Vehicle Value Share = DIVIDE ( [Total Booking Value], CALCULATE ( [Total Booking Value], ALLSELECTED ( FactTrips[Vehicle] ) ) )
Payment Share = DIVIDE ( [Total Bookings], CALCULATE ( [Total Bookings], ALLSELECTED ( FactTrips[Payment Type] ) ) )
```
Each line above is a separate measure.

```dax
Booking WoW % =
VAR w = SELECTEDVALUE ( DimDate[Week Block] )
VAR prev = CALCULATE ( [Total Bookings], FILTER ( ALL ( DimDate ), DimDate[Week Block] = w - 1 ) )
RETURN IF ( w > 1 && w <= 4, DIVIDE ( [Total Bookings] - prev, prev ) )
```
```dax
Revenue WoW % =
VAR w = SELECTEDVALUE ( DimDate[Week Block] )
VAR prev = CALCULATE ( [Total Booking Value], FILTER ( ALL ( DimDate ), DimDate[Week Block] = w - 1 ) )
RETURN IF ( w > 1 && w <= 4, DIVIDE ( [Total Booking Value] - prev, prev ) )
```
Month-over-month growth is left out: the data has one month.
```dax
Selected Value =
SWITCH ( SELECTEDVALUE ( 'Measure Selector'[Measure], "Total Bookings" ),
    "Total Bookings", [Total Bookings],
    "Total Booking Value", [Total Booking Value],
    "Total Trip Distance", [Total Trip Distance] )
```
```dax
Chart Title = SELECTEDVALUE ( 'Measure Selector'[Measure], "Total Bookings" ) & " analysis"
```
```dax
Preferred Vehicle =
VAR t = ADDCOLUMNS ( VALUES ( FactTrips[Vehicle] ), "@b", [Total Bookings] )
RETURN CONCATENATEX ( TOPN ( 1, t, [@b], DESC ), FactTrips[Vehicle], ", " )
```

## Check (cards with no filters)
Total Bookings 100,000; Fare 1,090,106.00; Booking Value 1,184,665.12; Distance 304,003.51; Average Trip Time 18.19; All 18.97.
