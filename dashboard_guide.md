# Dashboard build guide

Canvas 16:9. Theme: View > Themes > Executive. Layout on every page: title top, slicers under it, cards next, charts below.
Slicers (build once, copy to other pages and choose "Sync"): DimDate[Date], FactTrips[Vehicle], FactTrips[Payment Type], DimPickupLocation[Borough].
To filter top N: Filters pane > the category field > Top N > By value = Total Bookings.

## Page 1: Overview
| Visual (why) | Fields |
|---|---|
| 6 cards (headline numbers) | Total Bookings, Total Booking Value, Average Booking Value, Total Trip Distance, Average Trip Distance, Average Trip Time |
| Slicer, single select | Measure Selector[Measure] |
| Line chart (trend) | X: DimDate[Date]; Y: Selected Value; Tooltips: Average Booking Value |
| Bar chart (compare) | Y: Vehicle; X: Selected Value |
| Donut (few parts) | Legend: Payment Type; Values: Selected Value |
| Column (day/night) | X: Day/Night; Y: Selected Value |
| Column (distribution) | X: Value Band; Y: Total Bookings |

For dynamic titles: Format > Title > fx > Field value > Chart Title.

## Page 2: Time
| Visual | Fields |
|---|---|
| Area chart | X: Pickup 10-Min Slot (type Continuous); Y: Selected Value |
| Line chart | X: DimDate[Day Name]; Y: Selected Value |
| Matrix heatmap | Rows: Pickup Hour; Columns: Day Name; Values: Selected Value; add background colour conditional formatting |
| Column (peak hours) | X: Pickup Hour; Y: Total Bookings |
| Clustered column | X: Day Type; Y: Total Bookings divided by days, or show Weekday and Weekend Bookings cards |
| Table (weekly growth) | Week Block, Total Bookings, Booking WoW %, Total Booking Value, Revenue WoW % |

Also add the Measure Selector slicer here. One month of data, so no monthly chart.

## Page 3: Vehicle and Revenue
| Visual | Fields |
|---|---|
| Matrix with conditional formatting | Vehicle; Total Bookings, Total Booking Value, Average Booking Value, Total Trip Distance, Average Trip Distance, Vehicle Value Share |
| Bar | Vehicle; Total Booking Value |
| Stacked column | X: Vehicle; Y: Total Fare Amount, Total Surge Fee |
| Donut | Payment Type; Total Bookings; tooltip Payment Share |
| Cards | Total Surge Fee, Surge Share, Revenue per Mile |

## Page 4: Location
| Visual | Fields |
|---|---|
| Bar, Top 5 | DimPickupLocation[Location Label]; Total Bookings |
| Bar, Top 5 | DimDropoffLocation[Location Label]; Total Bookings |
| Clustered bar | DimPickupLocation[Borough]; Total Bookings |
| Bar | DimPickupLocation[Borough]; Total Booking Value |
| Table, Top 10 | Route; Total Bookings |
| Table | DimPickupLocation[Location Label]; Total Bookings; Preferred Vehicle |
| Card | Farthest Trip |

## Page 5: Trip Details (drill-through)
Table: Trip ID, Pickup DateTime, DropOff DateTime, Vehicle, Payment Type, Route, Trip Distance (mi), Booking Value, Duration Status.
Drag Vehicle, Pickup Hour and Payment Type into "Add drill-through fields here".

## Buttons and bookmarks
- Reset: set all slicers to All, View > Bookmarks > Add, name it Reset (one bookmark per page). Insert > Buttons > Blank > Action > Bookmark > Reset.
- View full data: on page 5, first clear the drill-through filters, add bookmark "Full Data", and link a button to it.
- Data Details: add a text box panel explaining the measures, the tables, the synthetic source and manual refresh. Create "Show info" and "Hide info" bookmarks using the Selection pane.
- Export: select the table > More options (...) > Export data.

## Screenshots
Press Windows + Shift + S on each page and save as `powerbi/dashboard_screenshots/01_overview.png` to `05_trip_details.png`.
