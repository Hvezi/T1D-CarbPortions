' modCalculator (module)
' ClearMeal (key C): empties Barcode and Amount of every row to start a new meal.
' Product, Carbs and Portions empty themselves, because their formulas need a barcode.

Sub ClearMeal()
    With ThisWorkbook.Worksheets("Calculator").ListObjects("tblMeal")
        .ListColumns("Barcode").DataBodyRange.ClearContents
        .ListColumns("Amount (g or ml)").DataBodyRange.ClearContents
    End With
End Sub
