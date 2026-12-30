# Data Model (star schema)

```mermaid
erDiagram
    DimDate ||--o{ FactTrips : "Date to Pickup Date"
    DimPickupLocation ||--o{ FactTrips : "LocationID to PU LocationID"
    DimDropoffLocation ||--o{ FactTrips : "LocationID to DO LocationID"
```

All three relationships are one-to-many, single direction (dimension filters fact) and active.
`Measure Selector` is disconnected. `DimLocation` has no relationships and is hidden.

Primary keys: `DimDate[Date]`, `LocationID` in each location table, `FactTrips[Trip ID]`.
Foreign keys: `Pickup Date`, `PU LocationID`, `DO LocationID`.

Two location tables are used because one table can have only one active relationship to the same fact table.
The alternative is one table with an inactive relationship switched on with `USERELATIONSHIP`.
Single direction filtering avoids ambiguous filter paths.
