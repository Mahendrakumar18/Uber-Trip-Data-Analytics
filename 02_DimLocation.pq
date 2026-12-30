let
    Source = Excel.Workbook(File.Contents(pLocationFile), null, true),
    Sheet = Source{[Item = "Location Table", Kind = "Sheet"]}[Data],
    Headers = Table.PromoteHeaders(Sheet, [PromoteAllScalars = true]),
    Types = Table.TransformColumnTypes(Headers,
        {{"LocationID", Int64.Type}, {"Location", type text}, {"City", type text}}),
    Trimmed = Table.TransformColumns(Types,
        {{"Location", Text.Trim, type text}, {"City", Text.Trim, type text}}),

    // City holds boroughs or areas, so name it honestly
    Renamed = Table.RenameColumns(Trimmed, {{"City", "Borough"}}),

    // One spelling for the Bronx
    Bronx = Table.ReplaceValue(Renamed, "Bronx", "The Bronx", Replacer.ReplaceValue, {"Borough"}),
    UnknownBorough = Table.ReplaceValue(Bronx, "N/A", "Unknown", Replacer.ReplaceValue, {"Borough"}),

    // IDs 264 (NV) and 265 (NA) are placeholders, not real zones
    CleanName = Table.ReplaceValue(UnknownBorough,
        each [Location],
        each if [LocationID] = 264 or [LocationID] = 265 then "Unknown" else [Location],
        Replacer.ReplaceValue, {"Location"}),

    // Unique label, because some zone names repeat under different IDs
    Label = Table.AddColumn(CleanName, "Location Label",
        each [Location] & " (ID " & Text.From([LocationID]) & ")", type text)
in
    Label
