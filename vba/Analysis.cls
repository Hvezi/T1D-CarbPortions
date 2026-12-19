' Analysis (sheet module)
' Opens the dashboard at 80%, from the top.

Private Sub Worksheet_Activate()
    ActiveWindow.Zoom = 80
    ActiveWindow.ScrollRow = 1
End Sub
