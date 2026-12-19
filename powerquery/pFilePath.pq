/*
    pFilePath
    Reads the path of the data file from the named cell "FilePath" (sheet Settings).
    The workbook no longer refreshes its data, so the cell is empty. The query stays
    to show how the data was loaded (decisions.md, "Data inside the workbook").
*/
let
    // Value of the first row and first column of the named cell
    Source = Excel.CurrentWorkbook(){[Name="FilePath"]}[Content]{0}[Column1]
in
    Source