let
    T = Table.Buffer(FactTrips),
    L = Table.Buffer(DimLocation),
    Status = (s as text) => Table.RowCount(Table.SelectRows(T, each [Duration Status] = s)),
    Unmatched = (key as text) =>
        Table.RowCount(Table.NestedJoin(T, {key}, L, {"LocationID"}, "m", JoinKind.LeftAnti)),
    Money = (column as list) => Number.Round(List.Sum(column), 2),

    Checks = {
        {"Trip rows", 100000, Table.RowCount(T)},
        {"Distinct Trip IDs", 100000, List.Count(List.Distinct(T[Trip ID]))},
        {"Location rows", 265, Table.RowCount(L)},
        {"Trip rows with errors", 0, Table.RowCount(Table.SelectRowsWithErrors(T))},
        {"Trip rows with blanks", 0, Table.RowCount(Table.SelectRows(T,
            each List.Contains(Record.FieldValues(_), null)))},
        {"Unmatched pickup IDs", 0, Unmatched("PU LocationID")},
        {"Unmatched drop-off IDs", 0, Unmatched("DO LocationID")},
        {"Drop-off before pickup", 0, Table.RowCount(Table.SelectRows(T,
            each [#"Trip Duration (min)"] < 0))},
        {"Total fare amount", 1090106.0, Money(T[Fare Amount])},
        {"Total surge fee", 94559.12, Money(T[Surge Fee])},
        {"Total booking value", 1184665.12, Money(T[Booking Value])},
        {"Total trip distance", 304003.51, Money(T[#"Trip Distance (mi)"])},
        {"Under 1 minute", 50, Status("Under 1 min")},
        {"Over 180 minutes", 100, Status("Over 180 min")},
        {"Valid duration rows", 99850, Status("Valid")},
        {"Avg duration, all trips", 18.97,
            Number.Round(List.Average(T[#"Trip Duration (min)"]), 2)},
        {"Avg duration, 1 to 180 min", 18.19,
            Number.Round(List.Average(Table.SelectRows(T,
                each [Duration Status] = "Valid")[#"Trip Duration (min)"]), 2)},
        {"Day trips", 60808, Table.RowCount(Table.SelectRows(T, each [#"Day/Night"] = "Day"))},
        {"Night trips", 39192, Table.RowCount(Table.SelectRows(T, each [#"Day/Night"] = "Night"))},
        {"Surge above fare", 0, Table.RowCount(Table.SelectRows(T, each [Surge Above Fare]))},
        {"Zones in The Bronx", 39, Table.RowCount(Table.SelectRows(L,
            each [Borough] = "The Bronx"))}
    },
    Result = Table.FromRows(Checks, {"Check", "Expected", "Actual"}),
    Flag = Table.AddColumn(Result, "Result",
        each if [Expected] = [Actual] then "PASS" else "FAIL", type text)
in
    Flag
