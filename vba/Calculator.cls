' Calculator (sheet module)
' Opens the calculator at 90%.
' The key C is in vba/modCalculator.bas.

Private Sub Worksheet_Activate()
    ActiveWindow.Zoom = 90
End Sub
