Option Explicit

' Native StarBasic + UNO. No Excel Object Model, VBA compatibility, COM or PowerShell.
Sub WF1Refresh(Optional wfEvent As Variant)
    Dim wfDoc As Object, wfSheet As Object, wfNumber As Double
    wfDoc = ThisComponent : wfSheet = wfDoc.Sheets.getByName("Tire Setup")
    wfNumber = wfSheet.getCellRangeByName("B54").Value
    If wfNumber < 2 Or wfNumber > 64 Or wfNumber <> Int(wfNumber) Then
        MsgBox "Bristles must be a whole number from 2 to 64.", 48, "WF1"
        Exit Sub
    End If
    If wfSheet.getCellRangeByName("B10").Value <= 0 Then
        MsgBox "Vertical load must be positive.",48,"WF1" : Exit Sub
    End If
    wfDoc.calculateAll()
    WF1RefreshBristleCharts
End Sub

Sub WF1OpenSetup(Optional wfEvent As Variant)
    ThisComponent.CurrentController.setActiveSheet(ThisComponent.Sheets.getByName("Tire Setup"))
End Sub

Sub WF1OpenSolver(Optional wfEvent As Variant)
    ThisComponent.CurrentController.setActiveSheet(ThisComponent.Sheets.getByName("Combined Research"))
End Sub

Sub WF1OpenLibrary(Optional wfEvent As Variant)
    ThisComponent.CurrentController.setActiveSheet(ThisComponent.Sheets.getByName("Import Library"))
End Sub

Sub WF1ApplyBristles(Optional wfEvent As Variant)
    Dim wfSheet As Object, wfRaw As String, wfNumber As Double
    wfSheet = ThisComponent.Sheets.getByName("Tire Setup")
    wfRaw = InputBox("Bristles per full contact patch (2–64)","WF1",CStr(wfSheet.getCellRangeByName("B54").Value))
    If wfRaw = "" Then Exit Sub
    If Not IsNumeric(wfRaw) Then MsgBox "Enter a whole number.",48,"WF1" : Exit Sub
    wfNumber = CDbl(wfRaw)
    If wfNumber < 2 Or wfNumber > 64 Or wfNumber <> Int(wfNumber) Then MsgBox "Enter a whole number from 2 to 64.",48,"WF1" : Exit Sub
    wfSheet.getCellRangeByName("B54").Value = wfNumber
    WF1Refresh
End Sub

Function PickWF1File(ByVal wfFilter As String) As String
    Dim wfPicker As Object, wfAccess As Variant
    wfPicker = CreateUnoService("com.sun.star.ui.dialogs.FilePicker")
    wfPicker.appendFilter("WF1 game files",wfFilter)
    If wfPicker.execute() = 1 Then
        wfAccess = wfPicker.getFiles() : PickWF1File = ConvertFromURL(wfAccess(0))
    Else
        PickWF1File = ""
    End If
    wfPicker.dispose()
End Function

Function WF1QuoteArg(ByVal wfText As String) As String
    If InStr(wfText,Chr(34)) > 0 Then Error 5
    WF1QuoteArg = Chr(34) & wfText & Chr(34)
End Function

Function WF1TempUrl() As String
    Dim wfTemp As Object
    wfTemp = CreateUnoService("com.sun.star.io.TempFile")
    wfTemp.RemoveFile = False
    WF1TempUrl = wfTemp.Uri
    On Error Resume Next
    wfTemp.closeOutput()
    wfTemp.closeInput()
End Function

Sub DeleteWF1Temp(ByVal wfUrl As String)
    On Error Resume Next
    Dim wfAccess As Object
    wfAccess = CreateUnoService("com.sun.star.ucb.SimpleFileAccess")
    If wfAccess.exists(wfUrl) Then wfAccess.kill(wfUrl)
End Sub

Sub WriteWF1Text(ByVal wfUrl As String, ByVal wfData As String)
    Dim wfAccess As Object, wfOutput As Object
    wfAccess = CreateUnoService("com.sun.star.ucb.SimpleFileAccess")
    wfOutput = CreateUnoService("com.sun.star.io.TextOutputStream")
    wfOutput.setOutputStream(wfAccess.openFileWrite(wfUrl)) : wfOutput.setEncoding("UTF-8")
    wfOutput.writeString(wfData) : wfOutput.closeOutput()
End Sub

Function WF1FindProfile(ByVal wfProfileKey As String) As Long
    Dim wfLibrary As Object, wfCursor As Object, wfIndex As Long, wfLastRow As Long
    wfLibrary = ThisComponent.Sheets.getByName("Import Library")
    wfCursor = wfLibrary.createCursor() : wfCursor.gotoEndOfUsedArea(False)
    wfLastRow = wfCursor.RangeAddress.EndRow
    WF1FindProfile = -1
    For wfIndex = 1 To wfLastRow
        If wfLibrary.getCellByPosition(0,wfIndex).String = wfProfileKey Then WF1FindProfile = wfIndex : Exit Function
    Next wfIndex
End Function

Sub ReadWF1Batch(ByVal wfUrl As String)
    Dim wfDoc As Object, wfAccess As Object, wfInput As Object, wfLine As String, wfParts As Variant, wfSheet As Object, wfLibrary As Object, wfRow As Long, wfCursor As Object, wfTarget As Object, wfLocked As Boolean, wfWasAuto As Boolean, wfFirstKey As String, wfMessage As String
    On Error GoTo Failed
    wfDoc = ThisComponent
    wfAccess = CreateUnoService("com.sun.star.ucb.SimpleFileAccess")
    wfInput = CreateUnoService("com.sun.star.io.TextInputStream")
    wfInput.setInputStream(wfAccess.openFileRead(wfUrl)) : wfInput.setEncoding("UTF-8")
    wfLine = wfInput.readLine()
    If wfLine <> "OK" Then
        wfMessage = "Binary import did not produce a valid batch."
        If Not wfInput.isEOF() Then wfMessage = wfInput.readLine()
        wfInput.closeInput() : MsgBox wfMessage,48,"WF1 import" : Exit Sub
    End If
    wfWasAuto = wfDoc.isAutomaticCalculationEnabled()
    wfDoc.lockControllers() : wfLocked = True
    wfDoc.enableAutomaticCalculation(False)
    wfLibrary = wfDoc.Sheets.getByName("Import Library")
    Do While Not wfInput.isEOF()
        wfLine = wfInput.readLine()
        If wfLine <> "" Then
            wfParts = Split(wfLine,Chr(9))
            If UBound(wfParts) < 2 Then Error 5
            If wfParts(0) = "PROFILE" Then
                If UBound(wfParts) <> 4 Then Error 5
                wfRow = WF1FindProfile(wfParts(1))
                If wfRow < 0 Then
                    wfCursor = wfLibrary.createCursor() : wfCursor.gotoEndOfUsedArea(False)
                    wfRow = wfCursor.RangeAddress.EndRow + 1
                    If wfRow < 1 Then wfRow = 1
                End If
                wfLibrary.getCellByPosition(0,wfRow).String = wfParts(1)
                wfLibrary.getCellByPosition(1,wfRow).String = wfParts(2)
                wfLibrary.getCellByPosition(2,wfRow).String = wfParts(3)
                wfLibrary.getCellByPosition(3,wfRow).String = wfParts(4)
                If wfFirstKey = "" Then wfFirstKey = wfParts(1)
            Else
                wfSheet = wfDoc.Sheets.getByName(wfParts(0))
                wfTarget = wfSheet.getCellRangeByName(wfParts(1))
                Select Case wfParts(2)
                    Case "N"
                        If UBound(wfParts) <> 3 Then Error 5
                        wfTarget.Value = Val(wfParts(3))
                    Case "S"
                        If UBound(wfParts) = 2 Then
                            wfTarget.String = ""
                        Else
                            wfTarget.String = wfParts(3)
                        End If
                    Case "C": wfTarget.clearContents(23)
                    Case Else: Error 5
                End Select
            End If
        End If
    Loop
    wfInput.closeInput()
    If wfFirstKey <> "" Then wfDoc.Sheets.getByName("Tire Setup").getCellRangeByName("K4").String = wfFirstKey
    wfDoc.enableAutomaticCalculation(wfWasAuto) : wfDoc.unlockControllers() : wfLocked = False
    wfDoc.calculateAll()
    If wfFirstKey <> "" Then
        MsgBox "Profiles loaded. Edit Tire Setup K4 or select the desired row in Import Library, then run Apply profile.",64,"WF1 import"
    End If
    Exit Sub
Failed:
    wfMessage = Error$
    On Error Resume Next
    wfInput.closeInput()
    If wfLocked Then
        wfDoc.enableAutomaticCalculation(wfWasAuto)
        wfDoc.unlockControllers()
    End If
    MsgBox "Import stopped: " & wfMessage,48,"WF1 import"
End Sub

Sub RunWF1Bridge(ByVal wfMode As String, ByVal wfSource As String)
    Dim wfDoc As Object, wfFolder As String, wfBridge As String, wfNode As String, wfTemp As Object, wfUrl As String, wfConfig As Object, wfMessage As String
    On Error GoTo Failed
    wfDoc = ThisComponent
    If wfDoc.URL = "" Then MsgBox "Save the workbook in its extracted folder first.",48,"WF1" : Exit Sub
    wfFolder = wfDoc.URL
    Do While Right(wfFolder,1) <> "/"
        wfFolder = Left(wfFolder,Len(wfFolder)-1)
    Loop
    wfBridge = ConvertFromURL(wfFolder & "WF1CalcImport.js")
    wfConfig = wfDoc.Sheets.getByName("Native Controls")
    wfNode = wfConfig.getCellRangeByName("B7").String
    If wfNode = "" Then wfNode = "node"
    wfUrl = WF1TempUrl()
    Shell(wfNode,0,WF1QuoteArg(wfBridge) & " " & wfMode & " " & WF1QuoteArg(wfSource) & " " & WF1QuoteArg(ConvertFromURL(wfUrl)),True)
    ReadWF1Batch(wfUrl)
    DeleteWF1Temp(wfUrl)
    Exit Sub
Failed:
    wfMessage = Error$
    On Error Resume Next
    DeleteWF1Temp(wfUrl)
    MsgBox "Cannot run Node import: " & wfMessage & Chr(10) & "Install Node.js and set Native Controls B7 to its full executable path if needed.",48,"WF1 import"
End Sub

Sub WF1ImportVPDP(Optional wfEvent As Variant)
    Dim wfPicker As String
    wfPicker = PickWF1File("*.vpdp")
    If wfPicker <> "" Then RunWF1Bridge "vpdp",wfPicker
End Sub

Sub WF1ImportTire(Optional wfEvent As Variant)
    Dim wfPicker As String
    wfPicker = PickWF1File("*.vtif;*.vtir")
    If wfPicker <> "" Then RunWF1Bridge "tire",wfPicker
End Sub

Function WF1JsonString(ByVal wfText As String) As String
    Dim wfIndex As Long, wfChar As String, wfResult As String, wfCode As Long
    wfResult = Chr(34)
    For wfIndex = 1 To Len(wfText)
        wfChar = Mid(wfText, wfIndex, 1)
        wfCode = Asc(wfChar)
        If wfChar = Chr(34) Or wfChar = Chr(92) Then
            wfResult = wfResult & Chr(92) & wfChar
        ElseIf wfCode >= 0 And wfCode < 32 Then
            wfResult = wfResult & Chr(92) & "u" & Right("0000" & Hex(wfCode), 4)
        Else
            wfResult = wfResult & wfChar
        End If
    Next wfIndex
    WF1JsonString = wfResult & Chr(34)
End Function

Sub WF1ApplyProfile(Optional wfEvent As Variant)
    Dim wfDoc As Object, wfSheet As Object, wfLibrary As Object, wfProfileKey As String, wfRow As Long, wfCursor As Object, wfTemp As Object, wfUrl As String, wfPicker As String, wfSource As String, wfPayload As String
    On Error GoTo Failed
    wfDoc = ThisComponent : wfSheet = wfDoc.Sheets.getByName("Tire Setup") : wfLibrary = wfDoc.Sheets.getByName("Import Library")
    wfProfileKey = wfSheet.getCellRangeByName("K4").String
    If wfDoc.CurrentController.ActiveSheet.Name = "Import Library" Then
        wfCursor = wfDoc.CurrentSelection
        wfRow = -1
        If wfCursor.supportsService("com.sun.star.sheet.SheetCell") Then
            wfRow = wfCursor.CellAddress.Row
        ElseIf wfCursor.supportsService("com.sun.star.sheet.SheetCellRange") Then
            wfRow = wfCursor.RangeAddress.StartRow
        End If
        If wfRow > 0 Then wfProfileKey = wfLibrary.getCellByPosition(0,wfRow).String
    End If
    wfRow = WF1FindProfile(wfProfileKey)
    If wfRow < 1 Then MsgBox "Choose an exact key from Import Library (column A) in Tire Setup K4.",48,"WF1" : Exit Sub
    wfPicker = wfLibrary.getCellByPosition(3,wfRow).String : wfSource = wfLibrary.getCellByPosition(1,wfRow).String
    wfPayload = "{""profile"":" & wfPicker & ",""source"":" & WF1JsonString(wfSource) & "}"
    wfUrl = WF1TempUrl()
    WriteWF1Text wfUrl,wfPayload
    RunWF1Bridge "apply",ConvertFromURL(wfUrl)
    DeleteWF1Temp(wfUrl)
    Exit Sub
Failed:
    Dim wfFailure As String
    wfFailure = Error$
    On Error Resume Next
    If wfUrl <> "" Then DeleteWF1Temp(wfUrl)
    MsgBox "Cannot apply profile: " & wfFailure,48,"WF1"
End Sub

' Bristle Debug shared dashboard: keep native chart ranges equal to the current element count.
Sub WF1RefreshBristleCharts(Optional wfEvent As Variant)
    Dim wfDoc As Object, wfSheet As Object, wfCharts As Object, wfTableChart As Object
    Dim wfChart As Object, wfDiagram As Object, wfRange As Object, wfSeries As Object
    Dim wfN As Long, wfI As Long, wfJ As Long, wfCol As Long, wfMode As String, wfKind As String
    Dim wfColors As Variant, wfNames As Variant, wfRanges As Variant, wfAddr(1) As New com.sun.star.table.CellRangeAddress
    wfDoc = ThisComponent : wfSheet = wfDoc.Sheets.getByName("Bristle Debug")
    wfN = wfDoc.Sheets.getByName("Tire Setup").getCellRangeByName("B54").Value
    If wfN < 2 Or wfN > 64 Then Exit Sub
    wfMode = wfSheet.getCellRangeByName("N4").String
    wfCharts = wfSheet.getCharts()
    wfColors = Array(RGB(0,176,80),RGB(233,80,48),RGB(133,133,133))
    wfNames = Array("WF1Uniform1","WF1Uniform2","WF1Uniform3","WF1Uniform4")
    For wfI = 0 To 3
        wfTableChart = wfCharts.getByName(wfNames(wfI))
        wfChart = wfTableChart.getEmbeddedObject()
        wfCol = 1 + 3*wfI
        wfAddr(0) = wfSheet.getCellRangeByPosition(0,519,0,519+wfN).getRangeAddress()
        wfAddr(1) = wfSheet.getCellRangeByPosition(wfCol,519,wfCol+2,519+wfN).getRangeAddress()
        wfRanges = wfTableChart.getRanges()
        If wfRanges(0).EndRow <> 519+wfN Then
            wfTableChart.setRanges(wfAddr())
            wfTableChart.setHasColumnHeaders(True) : wfTableChart.setHasRowHeaders(True)
        End If
        wfKind = "com.sun.star.chart.BarDiagram"
        If wfMode = "Interpolated" Then wfKind = "com.sun.star.chart.AreaDiagram"
        wfDiagram = wfChart.getDiagram()
        If wfDiagram.getDiagramType() <> wfKind Then
            wfChart.setDiagram(wfChart.createInstance(wfKind))
            wfDiagram = wfChart.getDiagram()
        End If
        wfDiagram.Stacked = True
        On Error Resume Next
        wfDiagram.Vertical = False : wfDiagram.Percent = False
        wfDiagram.getYAxis().GapWidth = 0 : wfDiagram.getYAxis().Overlap = 100
        For wfJ = 0 To 2
            wfSeries = wfDiagram.getDataRowProperties(wfJ)
            wfSeries.FillColor = wfColors(wfJ)
            wfSeries.LineStyle = com.sun.star.drawing.LineStyle.NONE
        Next wfJ
        On Error GoTo 0
    Next wfI
    ' XY diagnostics use explicit two-point coordinates for every active bristle.
    ' Use complete 128-point data range with inactive cells returning #N/A; no category padding.
End Sub

' Content changed event: update native chart ranges/types only for the two controls.
Sub WF1BristleSettingsChanged(Optional wfEvent As Variant)
    Static wfBusy As Boolean
    Dim wfDoc As Object, wfAddr As Object, wfIndex As Long, wfIsMode As Boolean, wfIsCount As Boolean
    On Error GoTo Finished
    If wfBusy Then Exit Sub
    wfDoc = ThisComponent
    wfAddr = wfEvent.getRangeAddress()
    wfIndex = wfDoc.Sheets.getByName("Bristle Debug").getCellRangeByName("N4").getRangeAddress().Sheet
    wfIsMode = (wfAddr.Sheet = wfIndex And wfAddr.StartColumn <= 13 And wfAddr.EndColumn >= 13 And wfAddr.StartRow <= 3 And wfAddr.EndRow >= 3)
    wfIndex = wfDoc.Sheets.getByName("Tire Setup").getCellRangeByName("B54").getRangeAddress().Sheet
    wfIsCount = (wfAddr.Sheet = wfIndex And wfAddr.StartColumn <= 1 And wfAddr.EndColumn >= 1 And wfAddr.StartRow <= 53 And wfAddr.EndRow >= 53)
    If Not (wfIsMode Or wfIsCount) Then Exit Sub
    wfBusy = True
    wfDoc.calculateAll()
    WF1RefreshBristleCharts
Finished:
    wfBusy = False
End Sub
