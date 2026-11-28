' Search (sheet module)
' Opens the sheet at 80%.
' See docs/decisions.md, "Simpler search"

Private Sub Worksheet_Activate()
    ActiveWindow.Zoom = 80
End Sub
