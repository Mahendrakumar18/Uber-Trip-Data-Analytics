let
    Source = Excel.Workbook(File.Contents(pTripFile), null, true),
    Sheet = Source{[Item = "Trip Details", Kind = "Sheet"]}[Data],
    Headers = Table.PromoteHeaders(Sheet, [PromoteAllScalars = true]),
    Types = Table.TransformColumnTypes(Headers, {
        {"Trip ID", Int64.Type},
        {"Pickup Time", type datetime},
        {"Drop Off Time", type datetime},
        {"passenger_count", Int64.Type},
        {"trip_distance", type number},
        {"PULocationID", Int64.Type},
        {"DOLocationID", Int64.Type},
        {"fare_amount", Currency.Type},
        {"Surge Fee", Currency.Type},
        {"Vehicle", type text},
        {"Payment_type", type text}}, "en-US"),
    Renamed = Table.RenameColumns(Types, {
        {"Pickup Time", "Pickup DateTime"},
        {"Drop Off Time", "DropOff DateTime"},
        {"passenger_count", "Passenger Count"},
        {"trip_distance", "Trip Distance (mi)"},
        {"PULocationID", "PU LocationID"},
        {"DOLocationID", "DO LocationID"},
        {"fare_amount", "Fare Amount"},
        {"Payment_type", "Payment Type"}}),
    Trimmed = Table.TransformColumns(Renamed,
        {{"Vehicle", Text.Trim, type text}, {"Payment Type", Text.Trim, type text}}),

    // Booking value = fare plus the extra surge charge
    BookingValue = Table.AddColumn(Trimmed, "Booking Value",
        each Number.Round([Fare Amount] + [Surge Fee], 2), Currency.Type),

    // Whole seconds first, so exact 1 and 180 minute trips are classed correctly
    Minutes = Table.AddColumn(BookingValue, "Trip Duration (min)",
        each Number.Round(Duration.TotalSeconds([DropOff DateTime] - [Pickup DateTime])) / 60,
        type number),
    Status = Table.AddColumn(Minutes, "Duration Status",
        each if [#"Trip Duration (min)"] < 1 then "Under 1 min"
             else if [#"Trip Duration (min)"] > 180 then "Over 180 min"
             else "Valid",
        type text),

    PickupDate = Table.AddColumn(Status, "Pickup Date",
        each DateTime.Date([Pickup DateTime]), type date),
    PickupHour = Table.AddColumn(PickupDate, "Pickup Hour",
        each Time.Hour([Pickup DateTime]), Int64.Type),
    Slot = Table.AddColumn(PickupHour, "Pickup 10-Min Slot",
        each #time(Time.Hour([Pickup DateTime]),
                   Number.RoundDown(Time.Minute([Pickup DateTime]) / 10) * 10, 0),
        type time),

    // Project assumption: Day = 06:00 to 17:59, Night = all other times
    DayNight = Table.AddColumn(Slot, "Day/Night",
        each if [Pickup Hour] >= 6 and [Pickup Hour] < 18 then "Day" else "Night",
        type text),
    SurgeFlag = Table.AddColumn(DayNight, "Surge Above Fare",
        each [Surge Fee] > [Fare Amount], type logical)
in
    SurgeFlag
