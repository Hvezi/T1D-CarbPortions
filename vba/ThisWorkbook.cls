' ThisWorkbook (workbook module)
' The workbook always opens on the Home sheet.

Private Sub Workbook_Open()
    Me.Worksheets("Home").Activate
End Sub
