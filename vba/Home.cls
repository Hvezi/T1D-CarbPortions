' Home (sheet module)
' Fits columns A to AF to the width of the window when the sheet is opened,
' so the cards fill the screen on any computer.

Private Sub Worksheet_Activate()
    Me.Range("A1:AF1").Select
    ActiveWindow.Zoom = True
    Me.Range("A1").Select
End Sub
