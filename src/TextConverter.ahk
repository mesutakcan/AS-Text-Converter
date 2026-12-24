/*
AS Text Converter
Open source utility that converts text using various algorithms.
=============================
v1.3
24/12/2026
=============================
Mesut Akcan
makcan@gmail.com
youtube.com/mesutakcan
mesutakcan.blogspot.com
*/

#Requires AutoHotkey v2.0
#SingleInstance Force

;@Ahk2Exe-SetName AS Text Converter
;@Ahk2Exe-SetDescription Converts text using various algorithms
;@Ahk2Exe-SetFileVersion 1.3
;@Ahk2Exe-SetCopyright ©2026 Mesut Akcan
;@Ahk2Exe-SetMainIcon icons\app.ico
;@Ahk2Exe-AddResource icons\clear.ico, 160
;@Ahk2Exe-AddResource icons\open.ico, 161
;@Ahk2Exe-AddResource icons\copy.ico, 162
;@Ahk2Exe-AddResource icons\paste.ico, 163
;@Ahk2Exe-AddResource icons\save.ico, 164
;@Ahk2Exe-AddResource icons\refresh.ico, 165

#Include IconButton.ahk
#Include CtrlToolTip.ahk

appName := "AS Text Converter"
appVer := "v1.3"

SettingsFile := A_ScriptDir "\settings.ini"
AlphabetsDir := A_ScriptDir "\alphabets"
ActiveAlphabetMap := Map()
ActiveLocale := ""
AlphabetNames := []
AlphabetError := ""
SettingsSaved := false
IsLayoutReady := false
IsAdjustingLayout := false
IsNormalizingInput := false
ActiveSplitter := 0
DragStartScreenY := 0
DragStartH := 0
MinEditH := 55
MinEditW := 460
SplitterH := 6
LargeInputFileThreshold := 5 * 1024 * 1024
ResizeCursorNS := DllCall("user32\LoadCursor", "ptr", 0, "ptr", 32645, "ptr") ; IDC_SIZENS

if !A_IsCompiled
	TraySetIcon(A_ScriptDir "\icons\app.ico")

A_TrayMenu.Delete()
A_TrayMenu.Add("Open Text Converter", ShowMainWindow)
A_TrayMenu.Add("Exit", (*) => ExitApp())
A_TrayMenu.Default := "Open Text Converter"

; Create the GUI
MyGui := Gui("+Resize", "Text Converter")
MyGui.SetFont("s10", "Segoe UI")

AutoCopy := false
SelectPasted := true
AlwaysOnTop := false

MainMenu := MenuBar()
FileMenu := Menu()
FileMenu.Add("&Open text file...`tCtrl+O", OpenTextFile)
FileMenu.Add("&Save converted text...`tCtrl+S", SaveResult)
FileMenu.Add()
FileMenu.Add("E&xit", (*) => ExitApp())

EditMenu := Menu()
EditMenu.Add("&Clear input`tCtrl+L", ClearAll)
EditMenu.Add()
EditMenu.Add("&Paste input", PasteInput)
EditMenu.Add("Copy &input", CopyInput)
EditMenu.Add("Copy &result`tCtrl+Shift+C", CopyResult)

ViewMenu := Menu()
ViewMenu.Add("Open &alphabets folder", OpenAlphabetsFolder)
ViewMenu.Add("&Refresh alphabets", RefreshAlphabets)

SettingsMenu := Menu()
SettingsMenu.Add("&Copy automatically", OnSettingsMenuClick)
SettingsMenu.Add("&Select pasted text", OnSettingsMenuClick)
SettingsMenu.Add("Always on &top", OnSettingsMenuClick)

HelpMenu := Menu()
HelpMenu.Add("&About...`tF1", About)

MainMenu.Add("&File", FileMenu)
MainMenu.Add("&Edit", EditMenu)
MainMenu.Add("&View", ViewMenu)
MainMenu.Add("&Settings", SettingsMenu)
MainMenu.Add("Help", HelpMenu)
MyGui.MenuBar := MainMenu

; Header and character counter
MyGui.Add("Text", "xm y10", "Original Text:")
TxtCharCount := MyGui.Add("Text", "x+10 yp w320 Right cGray", "Characters: 0 | Words: 0 | Lines: 0")

; 1. Input text box
EditInput := MyGui.Add("Edit", "xm y+5 w460 r5 WantReturn")
EditInput.OnEvent("Change", OnEditInputChange)
BtnClear := IconButton(MyGui, "xm y+3 w28 h24")
SetButtonIcon(BtnClear, "clear")
BtnOpenInput := IconButton(MyGui, "x+2 yp w28 h24")
SetButtonIcon(BtnOpenInput, "open")
BtnCopyInput := IconButton(MyGui, "x+2 yp w28 h24")
SetButtonIcon(BtnCopyInput, "copy")
BtnPaste := IconButton(MyGui, "x+2 yp w28 h24")
SetButtonIcon(BtnPaste, "paste")
SplitterInput := CreateSplitterBar(460, SplitterH)

; 2. Read-only output text box
LblOutput := MyGui.Add("Text", "xm y+6", "Converted Text:")
EditOutput := MyGui.Add("Edit", "xm y+4 w460 r5 ReadOnly BackgroundF4F4F4")
BtnCopy := IconButton(MyGui, "xm y+3 w28 h24")
SetButtonIcon(BtnCopy, "copy")
BtnSave := IconButton(MyGui, "x+2 yp w28 h24")
SetButtonIcon(BtnSave, "save")
SplitterOutput := CreateSplitterBar(460, SplitterH)

; --- OPTIONS SECTION ---

BottomControls := []
TrackBottom(ctrl) {
	BottomControls.Push({ ctrl: ctrl, x: 0, dy: 0 })
	return ctrl
}

LblLanguage := TrackBottom(MyGui.Add("Text", "xm y+10 w75", "Language:"))
DdlAlphabet := TrackBottom(MyGui.Add("DropDownList", "x+4 yp-3 w295"))
BtnOpenAlphabets := TrackBottom(IconButton(MyGui, "x+4 yp-1 w28 h24"))
SetButtonIcon(BtnOpenAlphabets, "open")
BtnRefreshAlphabets := TrackBottom(IconButton(MyGui, "x+4 yp w28 h24"))
SetButtonIcon(BtnRefreshAlphabets, "refresh")
ChkTransliterate := TrackBottom(MyGui.Add("CheckBox", "xm y+8 w460 Checked", "Replace characters"))

; 1. Group: Space operations
TrackBottom(MyGui.Add("GroupBox", "xm y+10 w225 h140 Section", "Space Operations"))
RadSpaceKeep := TrackBottom(MyGui.Add("Radio", "xs+12 ys+25 Checked", "Keep unchanged"))
RadSpaceDel := TrackBottom(MyGui.Add("Radio", "xs+12 y+8", "Remove spaces"))
RadSpaceRep := TrackBottom(MyGui.Add("Radio", "xs+12 y+8", "Replace with:"))
EditSpaceRep := TrackBottom(MyGui.Add("Edit", "x+4 yp-3 w70", "_"))
ChkSingleSpace := TrackBottom(MyGui.Add("CheckBox", "xs+12 y+8 w205", "Collapse repeated spaces"))

; 2. Group: Letter case
TrackBottom(MyGui.Add("GroupBox", "xs+235 ys w225 h140 Section", "Letter Case"))
RadCaseKeep := TrackBottom(MyGui.Add("Radio", "xs+12 ys+25 Checked", "Keep unchanged"))
RadCaseLower := TrackBottom(MyGui.Add("Radio", "xs+12 y+8", "Convert to lowercase"))
RadCaseUpper := TrackBottom(MyGui.Add("Radio", "xs+12 y+8", "CONVERT TO UPPERCASE"))
RadCaseTitle := TrackBottom(MyGui.Add("Radio", "xs+12 y+8", "Convert to title case"))

; 3. Group: Custom character cleanup and replacement
TrackBottom(MyGui.Add("GroupBox", "xm y+22 w460 h90 Section", "Custom Character Operations"))

ChkCustomDel := TrackBottom(MyGui.Add("CheckBox", "xs+12 ys+25 w175", "Characters to remove:"))
EditCustomDel := TrackBottom(MyGui.Add("Edit", "x+5 yp-3 w218", "?!/\*"))
BtnClearCustomDel := TrackBottom(IconButton(MyGui, "x+4 yp w24 h24"))
SetButtonIcon(BtnClearCustomDel, "clear")

ChkCustomRep := TrackBottom(MyGui.Add("CheckBox", "xs+12 y+12 w175 Disabled", "Characters to replace:"))
EditCustomRep1 := TrackBottom(MyGui.Add("Edit", "x+5 yp-3 w84"))
BtnClearCustomRep1 := TrackBottom(IconButton(MyGui, "x+3 yp w24 h24"))
SetButtonIcon(BtnClearCustomRep1, "clear")
TrackBottom(MyGui.Add("Text", "x+5 yp+3 w10 Center", "→"))
EditCustomRep2 := TrackBottom(MyGui.Add("Edit", "x+4 yp-3 w84"))
BtnClearCustomRep2 := TrackBottom(IconButton(MyGui, "x+3 yp w24 h24"))
SetButtonIcon(BtnClearCustomRep2, "clear")

; 4. Group: Extra cleanup
GrpCleanup := TrackBottom(MyGui.Add("GroupBox", "xm y+22 w460 h85 Section", "Extra Cleanup"))
ChkCleanNumbers := TrackBottom(MyGui.Add("CheckBox", "xs+12 ys+25", "Remove numbers"))
ChkMergeLines := TrackBottom(MyGui.Add("CheckBox", "x+12 yp", "Merge lines"))
ChkRemoveNonAscii := TrackBottom(MyGui.Add("CheckBox", "x+12 yp", "Remove non-ASCII characters"))
ChkCleanSpecial := TrackBottom(MyGui.Add("CheckBox", "xs+12 y+12", "Remove punctuation and symbols (.,:;!?+= etc.)"))

; Event handlers
Controls := [RadSpaceKeep, RadSpaceDel, RadSpaceRep,
	RadCaseKeep, RadCaseLower, RadCaseUpper, RadCaseTitle,
	ChkCleanSpecial, ChkSingleSpace, ChkCleanNumbers,
	ChkCustomDel, ChkCustomRep, ChkTransliterate, ChkMergeLines, ChkRemoveNonAscii]

for ctrl in Controls {
	ctrl.OnEvent("Click", (*) => ConvertText())
}

DdlAlphabet.OnEvent("Change", OnAlphabetChange)
BtnOpenAlphabets.OnEvent("Click", OpenAlphabetsFolder)
BtnRefreshAlphabets.OnEvent("Click", RefreshAlphabets)

EditSpaceRep.OnEvent("Change", (*) => ConvertText())
EditCustomDel.OnEvent("Change", (*) => ConvertText())
EditCustomRep1.OnEvent("Change", ValidateAndConvert)
EditCustomRep2.OnEvent("Change", ValidateAndConvert)
BtnClearCustomDel.OnEvent("Click", (*) => ClearCustomField(EditCustomDel))
BtnClearCustomRep1.OnEvent("Click", (*) => ClearCustomField(EditCustomRep1))
BtnClearCustomRep2.OnEvent("Click", (*) => ClearCustomField(EditCustomRep2))

BtnClear.OnEvent("Click", ClearAll)
BtnOpenInput.OnEvent("Click", OpenTextFile)
BtnPaste.OnEvent("Click", PasteInput)
BtnCopy.OnEvent("Click", CopyResult)
BtnSave.OnEvent("Click", SaveResult)
BtnCopyInput.OnEvent("Click", CopyInput)

AddTip(BtnClear, "Clear the original text")
AddTip(BtnOpenInput, "Open a text file in the original text box")
AddTip(BtnPaste, "Paste from the clipboard")
AddTip(BtnCopy, "Copy the converted text")
AddTip(BtnSave, "Save the converted text to a text file")
AddTip(BtnCopyInput, "Copy the original text")
AddTip(EditSpaceRep, "Each space is replaced with this text")
AddTip(BtnOpenAlphabets, "Open the alphabets folder")
AddTip(BtnRefreshAlphabets, "Reload the alphabet files")
AddTip(DdlAlphabet, "Language rules for character replacement. Letter case follows the language when character replacement is off")
AddTip(ChkTransliterate, "Replace the language's special letters with ASCII equivalents")
AddTip(ChkMergeLines, "Replace one or more line breaks with a single space")
AddTip(ChkRemoveNonAscii, "Runs after character replacement. Accented and non-Latin letters that are not replaced are removed")
AddTip(BtnClearCustomDel, "Clear this field")
AddTip(BtnClearCustomRep1, "Clear this field")
AddTip(BtnClearCustomRep2, "Clear this field")
AddTip(EditCustomRep1, "Both fields must have the same number of characters to enable replacement")
AddTip(EditCustomRep2, "Both fields must have the same number of characters to enable replacement")

; Save layout measurements
MarginX := MyGui.MarginX
MarginY := MyGui.MarginY
EditInput.GetPos(, &InputTopY, &CurrentEditW, &EditInputH)
EditOutput.GetPos(, , , &EditOutputH)
TxtCharCount.GetPos(, , &CharCountW)
LblOutput.GetPos(, , , &LblOutputH)
BtnClear.GetPos(, , &BtnClearW, &BtnRowH)
LblLanguage.GetPos(, &OptionsOriginY)
GrpCleanup.GetPos(, &grpY, , &grpH)

GapBetweenEdits := 3 + BtnRowH + 4 + SplitterH + 6 + LblOutputH + 4
GapAfterOutput := 3 + BtnRowH + 4 + SplitterH + 10
OptionsBlockH := (grpY + grpH) - OptionsOriginY
FixedChromeH := InputTopY + GapBetweenEdits + GapAfterOutput + OptionsBlockH + MarginY

for item in BottomControls {
	item.ctrl.GetPos(&cx, &cy)
	item.x := cx
	item.dy := cy - OptionsOriginY
}

LoadSettings()
SyncSettingsMenu()
MyGui.OnEvent("Size", OnGuiSize)
MyGui.OnEvent("Close", (*) => ExitApp())
OnExit(CleanupAndSaveSettings)
OnMessage(0x0020, OnSetCursor)
OnMessage(0x0201, OnSplitterLButtonDown)
OnMessage(0x0200, OnSplitterMouseMove)
OnMessage(0x0202, OnSplitterLButtonUp)

HotIfWinActive("ahk_id " MyGui.Hwnd)
Hotkey("F1", About)
Hotkey("^o", OpenTextFile)
Hotkey("^s", SaveResult)
Hotkey("^l", ClearAll)
Hotkey("^+c", CopyResult)
HotIfWinActive()

EditDropTarget := RegisterEditDropTarget(EditInput, InsertDroppedText, InsertDroppedFileNames)

ApplyLayout(CurrentEditW)
initClientW := CurrentEditW + MarginX * 2
initClientH := FixedChromeH + EditInputH + EditOutputH
IsLayoutReady := true
MyGui.Show("w" initClientW " h" initClientH)

; Set the minimum client area size
MyGui.Opt("+MinSize" (MinEditW + MarginX * 2) "x" (FixedChromeH + MinEditH * 2))
FitWindowToWorkArea()

if (AlwaysOnTop) {
	ToggleOnTop()
}

ShowAlphabetWarning()

; --- FUNCTIONS ---

ShowMainWindow(*) {
	global MyGui
	MyGui.Show()
}

LoadAlphabetList(selectedName := "Turkish") {
	global AlphabetsDir, AlphabetNames, ActiveAlphabetMap, ActiveLocale, DdlAlphabet, AlphabetError

	AlphabetError := ""
	if (!DirExist(AlphabetsDir)) {
		try DirCreate(AlphabetsDir)
	}

	rawNames := ""
	loop files AlphabetsDir "\*.txt" {
		SplitPath(A_LoopFileName, , , , &baseName)
		rawNames .= (rawNames != "" ? "`n" : "") baseName
	}

	AlphabetNames := []
	if (rawNames != "") {
		sorted := Sort(rawNames)
		for name in StrSplit(sorted, "`n") {
			if (name != "") {
				AlphabetNames.Push(name)
			}
		}
	}

	DdlAlphabet.Delete()
	if (!AlphabetNames.Length) {
		ActiveAlphabetMap := Map()
		ActiveLocale := ""
		AlphabetError := "No alphabet files were found in:`n" AlphabetsDir
		UpdateReplaceLabel()
		return
	}

	DdlAlphabet.Add(AlphabetNames)

	selectedIndex := 0
	for index, name in AlphabetNames {
		if (name = selectedName) {
			selectedIndex := index
			break
		}
	}
	if (selectedIndex = 0) {
		for index, name in AlphabetNames {
			if (name = "Turkish") {
				selectedIndex := index
				break
			}
		}
	}
	DdlAlphabet.Choose(selectedIndex > 0 ? selectedIndex : 1)
	LoadAlphabetMap(DdlAlphabet.Text)
	UpdateReplaceLabel()
}

UpdateReplaceLabel() {
	global ChkTransliterate, DdlAlphabet
	name := DdlAlphabet.Text
	ChkTransliterate.Text := name != "" ? "Replace " name " characters" : "Replace characters"
}

LoadAlphabetMap(alphabetName) {
	global AlphabetsDir, ActiveAlphabetMap, ActiveLocale, AlphabetError

	ActiveAlphabetMap := Map()
	ActiveLocale := ""
	AlphabetError := ""
	if (alphabetName = "") {
		return
	}

	filePath := AlphabetsDir "\" alphabetName ".txt"
	try {
		content := FileRead(filePath, "UTF-8")
	} catch as err {
		AlphabetError := "Could not load the alphabet file:`n" filePath "`n`n" err.Message
		return
	}
	if (SubStr(content, 1, 1) = Chr(0xFEFF)) {
		content := SubStr(content, 2)
	}

	for line in StrSplit(content, "`n", "`r") {
		trimmed := Trim(line)
		if (trimmed = "") {
			continue
		}
		firstChar := SubStr(trimmed, 1, 1)
		if (firstChar = ";" || firstChar = "#") {
			if (RegExMatch(trimmed, "i)^[;#]\s*locale\s*:\s*([A-Za-z0-9-]+)", &localeMatch)) {
				ActiveLocale := localeMatch[1]
			}
			continue
		}
		eqPos := InStr(line, "=")
		if (eqPos > 1) {
			key := Trim(SubStr(line, 1, eqPos - 1))
			val := Trim(SubStr(line, eqPos + 1))
			ActiveAlphabetMap[key] := val
		}
	}

	if (!ActiveAlphabetMap.Count) {
		AlphabetError := "No character rules were found in:`n" filePath
	}
}

ShowAlphabetWarning() {
	global AlphabetError, MyGui

	if (AlphabetError = "") {
		return
	}
	MyGui.Opt("+OwnDialogs")
	MsgBox(AlphabetError "`n`nCharacter replacement is not available. Other features can still be used.", "Alphabet warning", "Icon!")
}

OnAlphabetChange(*) {
	global DdlAlphabet
	LoadAlphabetMap(DdlAlphabet.Text)
	UpdateReplaceLabel()
	ConvertText()
	ShowAlphabetWarning()
}

RefreshAlphabets(*) {
	global DdlAlphabet
	LoadAlphabetList(DdlAlphabet.Text)
	ConvertText()
	ShowAlphabetWarning()
}

OpenAlphabetsFolder(*) {
	global AlphabetsDir
	if (!DirExist(AlphabetsDir)) {
		DirCreate(AlphabetsDir)
	}
	Run(AlphabetsDir)
}

ApplyCharacterMap(str, characterMap) {
	chars := SplitChars(str)
	result := ""
	for index, char in chars {
		if (!characterMap.Has(char)) {
			result .= char
			continue
		}

		replacement := characterMap[char]
		if (StrLen(replacement) > 1
			&& IsUpperLetter(char)
			&& (IsUpperAt(chars, index - 1) || IsUpperAt(chars, index + 1))) {
			replacement := StrUpper(replacement)
		}
		result .= replacement
	}
	return result
}

IsUpperAt(chars, index) {
	if (index < 1 || index > chars.Length) {
		return false
	}
	return IsUpperLetter(chars[index])
}

IsUpperLetter(char) {
	return RegExMatch(char, "\p{Lu}") > 0
}

NormalizeNFC(str) {
	len := DllCall("Normaliz\NormalizeString", "Int", 1, "Str", str, "Int", -1, "Ptr", 0, "Int", 0, "Int")
	if (len <= 0) {
		return str
	}

	buf := Buffer(len * 2)
	len := DllCall("Normaliz\NormalizeString", "Int", 1, "Str", str, "Int", -1, "Ptr", buf, "Int", len, "Int")
	return len > 0 ? StrGet(buf) : str
}

CaseMap(str, mode, locale := "") {
	if (str = "") {
		return str
	}

	flags := (mode = "upper" ? 0x200 : 0x100) | 0x01000000
	len := DllCall("LCMapStringEx", "Str", locale, "UInt", flags, "Str", str, "Int", -1, "Ptr", 0, "Int", 0, "Ptr", 0, "Ptr", 0, "Ptr", 0, "Int")
	if (len <= 0) {
		if (locale != "") {
			return CaseMap(str, mode, "")
		}
		return mode = "upper" ? StrUpper(str) : StrLower(str)
	}

	buf := Buffer(len * 2, 0)
	DllCall("LCMapStringEx", "Str", locale, "UInt", flags, "Str", str, "Int", -1, "Ptr", buf, "Int", len, "Ptr", 0, "Ptr", 0, "Ptr", 0, "Int")
	return StrGet(buf)
}

ConvertCase(str, mode, locale := "") {
	if (mode = "title") {
		return TitleCase(str, locale)
	}

	language := locale = "" ? "" : StrLower(StrSplit(locale, "-")[1])
	if (mode = "upper") {
		if (language = "de") {
			str := StrReplace(StrReplace(str, "ß", "SS"), "ẞ", "SS")
		}
		return CaseMap(str, "upper", locale)
	}

	result := CaseMap(str, "lower", locale)
	if (language = "el") {
		result := RegExReplace(result, "(?<=\p{L})σ(?!\p{L})", "ς")
	}
	return result
}

TitleCase(str, locale := "") {
	lowered := ConvertCase(str, "lower", locale)
	result := ""
	atWordStart := true

	length := StrLen(lowered)
	textPtr := StrPtr(lowered)
	index := 1
	while (index <= length) {
		codeUnit := NumGet(textPtr, (index - 1) * 2, "UShort")
		charLength := 1
		if (codeUnit >= 0xD800 && codeUnit <= 0xDBFF && index < length) {
			nextUnit := NumGet(textPtr, index * 2, "UShort")
			if (nextUnit >= 0xDC00 && nextUnit <= 0xDFFF) {
				charLength := 2
			}
		}

		char := SubStr(lowered, index, charLength)
		isUnpairedSurrogate := charLength = 1 && codeUnit >= 0xD800 && codeUnit <= 0xDFFF
		if (!isUnpairedSurrogate && RegExMatch(char, "\p{L}")) {
			result .= atWordStart ? CaseMap(char, "upper", locale) : char
			atWordStart := false
		} else {
			result .= char
			if (char = " " || char = "`t" || char = "`r" || char = "`n") {
				atWordStart := true
			}
		}
		index += charLength
	}
	return result
}

; StrSplit() separates surrogate pairs, so they are joined back into one character
SplitChars(str) {
	chars := []
	for unit in StrSplit(str) {
		code := Ord(unit)
		if (code >= 0xDC00 && code <= 0xDFFF && chars.Length > 0) {
			prev := chars[chars.Length]
			if (StrLen(prev) = 1 && Ord(prev) >= 0xD800 && Ord(prev) <= 0xDBFF) {
				chars[chars.Length] := prev unit
				continue
			}
		}
		chars.Push(unit)
	}
	return chars
}

RemoveCharacters(str, charsToRemove) {
	removeMap := Map()
	for char in SplitChars(charsToRemove) {
		removeMap[char] := true
	}

	result := ""
	for char in SplitChars(str) {
		if (!removeMap.Has(char)) {
			result .= char
		}
	}
	return result
}

ValidateAndConvert(*) {
	len1 := SplitChars(NormalizeNFC(EditCustomRep1.Value)).Length
	len2 := SplitChars(NormalizeNFC(EditCustomRep2.Value)).Length

	; Enable replacement only when both character lists are non-empty and the same length
	if (len1 > 0 && len1 == len2) {
		ChkCustomRep.Enabled := true
	} else {
		ChkCustomRep.Enabled := false
	}

	ConvertText()
}

ClearCustomField(editCtrl) {
	editCtrl.Value := ""
	ValidateAndConvert()
	editCtrl.Focus()
}

CountUnicodeScalars(str) {
	length := StrLen(str)
	textPtr := StrPtr(str)
	count := 0
	index := 1
	while (index <= length) {
		codeUnit := NumGet(textPtr, (index - 1) * 2, "UShort")
		if (codeUnit >= 0xD800 && codeUnit <= 0xDBFF && index < length) {
			nextUnit := NumGet(textPtr, index * 2, "UShort")
			if (nextUnit >= 0xDC00 && nextUnit <= 0xDFFF) {
				index += 1
			}
		}
		count += 1
		index += 1
	}
	return count
}

ConvertText() {
	str := EditInput.Value
	UpdateInputCopyButton(str != "")
	UpdateClearButtons(
		str != "",
		EditCustomDel.Value != "",
		EditCustomRep1.Value != "",
		EditCustomRep2.Value != ""
	)

	; Update the character counter
	UpdateCounters(str)

	if (str == "") {
		SetOutputText("")
		return
	}

	; Composed form lets decomposed (NFD) text match the character rules
	str := NormalizeNFC(str)

	; 1. Replace custom characters when enabled
	if (ChkCustomRep.Enabled && ChkCustomRep.Value) {
		charsFrom := SplitChars(NormalizeNFC(EditCustomRep1.Value))
		charsTo := SplitChars(NormalizeNFC(EditCustomRep2.Value))
		CustomMap := Map()
		loop charsFrom.Length {
			if (!CustomMap.Has(charsFrom[A_Index])) {
				CustomMap[charsFrom[A_Index]] := charsTo[A_Index]
			}
		}
		str := ApplyCharacterMap(str, CustomMap)
	}

	; 2. Replace characters using the selected alphabet table
	if (ChkTransliterate.Value && ActiveAlphabetMap.Count > 0) {
		str := ApplyCharacterMap(str, ActiveAlphabetMap)
	}

	; 3. Remove custom characters when enabled
	if (ChkCustomDel.Value && EditCustomDel.Value != "") {
		str := RemoveCharacters(str, NormalizeNFC(EditCustomDel.Value))
	}

	; 4. Remove numbers
	if (ChkCleanNumbers.Value) {
		str := RegExReplace(str, "[0-9]", "")
	}

	; 5. Remove punctuation
	if (ChkCleanSpecial.Value) {
		str := RegExReplace(str, "(*UCP)[^\p{L}\p{M}\p{N}\s]", "")
	}

	; 6. Remove non-ASCII characters
	if (ChkRemoveNonAscii.Value) {
		; Non-ASCII spaces become plain spaces so that words do not run together
		str := RegExReplace(str, "[\x{00A0}\x{2000}-\x{200A}\x{202F}\x{205F}\x{3000}]", " ")
		str := RegExReplace(str, "[^\x00-\x7F]", "")
	}

	; 7. Merge lines
	if (ChkMergeLines.Value) {
		str := RegExReplace(str, "\R+", " ")
	}

	; 8. Collapse repeated spaces
	if (ChkSingleSpace.Value) {
		str := RegExReplace(str, "\h{2,}", " ")
	}

	; 9. Convert letter case
	; Locale-specific casing could turn "i" back into a non-ASCII letter
	caseLocale := (ChkTransliterate.Value || ChkRemoveNonAscii.Value) ? "" : ActiveLocale
	if (RadCaseLower.Value) {
		str := ConvertCase(str, "lower", caseLocale)
	} else if (RadCaseUpper.Value) {
		str := ConvertCase(str, "upper", caseLocale)
	} else if (RadCaseTitle.Value) {
		str := ConvertCase(str, "title", caseLocale)
	}

	; 10. Process spaces
	if (RadSpaceDel.Value) {
		str := RegExReplace(str, "\h+", "")
	} else if (RadSpaceRep.Value) {
		str := StrReplace(RegExReplace(str, "\h", Chr(1)), Chr(1), EditSpaceRep.Value)
	}

	; Write the result to the output box
	SetOutputText(str)

	; Copy automatically when enabled
	if (AutoCopy && str != "") {
		SetTimer(CopyResult, -300)
	}
}

SetOutputText(text) {
	global EditOutput, BtnCopy, BtnSave
	EditOutput.Value := text
	shouldEnable := text != ""
	if (BtnCopy.Enabled != shouldEnable) {
		BtnCopy.Enabled := shouldEnable
	}
	if (BtnSave.Enabled != shouldEnable) {
		BtnSave.Enabled := shouldEnable
	}
	SyncMenuItemEnabled(EditMenu, "Copy &result`tCtrl+Shift+C", shouldEnable)
	SyncMenuItemEnabled(FileMenu, "&Save converted text...`tCtrl+S", shouldEnable)
}

UpdateCounters(str) {
	global TxtCharCount
	StrReplace(str, "`n", "", false, &lineBreaks)
	RegExReplace(str, "\S+", "", &wordCount)
	lineCount := str == "" ? 0 : lineBreaks + 1
	TxtCharCount.Value := "Characters: " CountUnicodeScalars(str) " | Words: " wordCount " | Lines: " lineCount
}

UpdateInputCopyButton(hasText) {
	global BtnCopyInput
	if (BtnCopyInput.Enabled != hasText) {
		BtnCopyInput.Enabled := hasText
	}
	SyncMenuItemEnabled(EditMenu, "Copy &input", hasText)
}

UpdateClearButtons(inputHasText, customDeleteHasText, customReplaceFromHasText, customReplaceToHasText) {
	global BtnClear, BtnClearCustomDel, BtnClearCustomRep1, BtnClearCustomRep2
	if (BtnClear.Enabled != inputHasText) {
		BtnClear.Enabled := inputHasText
	}
	SyncMenuItemEnabled(EditMenu, "&Clear input`tCtrl+L", inputHasText)
	if (BtnClearCustomDel.Enabled != customDeleteHasText) {
		BtnClearCustomDel.Enabled := customDeleteHasText
	}
	if (BtnClearCustomRep1.Enabled != customReplaceFromHasText) {
		BtnClearCustomRep1.Enabled := customReplaceFromHasText
	}
	if (BtnClearCustomRep2.Enabled != customReplaceToHasText) {
		BtnClearCustomRep2.Enabled := customReplaceToHasText
	}
}

CopyInput(*) {
	text := GetRawText(EditInput, MyGui)
	if (text = "") {
		return
	}
	try A_Clipboard := text
}

SetButtonIcon(button, name) {
	static ResourceIds := Map("clear", 160, "open", 161, "copy", 162, "paste", 163, "save", 164, "refresh", 165)

	if A_IsCompiled {
		button.SetIcon(A_ScriptFullPath, -ResourceIds[name], 16, "center")
	} else {
		button.SetIcon(A_ScriptDir "\icons\" name ".ico", 1, 16, "center")
	}
}

OpenTextFile(*) {
	global EditInput, MyGui, LargeInputFileThreshold, IsNormalizingInput

	; Owned dialogs stay above the main window when it is always on top
	MyGui.Opt("+OwnDialogs")

	path := FileSelect("1", , "Open text file", "Text files (*.txt)")
	if (path = "") {
		return
	}

	try {
		fileSize := FileGetSize(path)
		if (fileSize > LargeInputFileThreshold) {
			sizeMiB := Round(fileSize / 1024 / 1024, 1)
			answer := MsgBox(
				"This file is large (" sizeMiB " MiB). Loading it may make Text Converter slow or temporarily unresponsive.`n`nDo you want to continue?",
				"Large file warning",
				"YesNo Icon! Default2"
			)
			if (answer != "Yes") {
				return
			}
		}

		text := ReadTextFile(path)
	} catch as err {
		MsgBox("Could not open the text file.`n`n" err.Message, "Open failed", "Iconx")
		return
	}

	IsNormalizingInput := true
	try {
		EditInput.Value := text
	} finally {
		IsNormalizingInput := false
	}
	NormalizeEditInputLineEndings()
	ConvertText()
	EditInput.Focus()
	SendMessage(0x00B1, -1, -1, EditInput, MyGui) ; EM_SETSEL
	SendMessage(0x00B7, 0, 0, EditInput, MyGui) ; EM_SCROLLCARET
}

ReadTextFile(path) {
	data := FileRead(path, "RAW")
	size := data.Size
	if (size = 0) {
		return ""
	}

	if (size >= 3 && NumGet(data, 0, "UChar") = 0xEF && NumGet(data, 1, "UChar") = 0xBB && NumGet(data, 2, "UChar") = 0xBF) {
		return StrGet(data.Ptr + 3, size - 3, "UTF-8")
	}
	if (size >= 2 && NumGet(data, 0, "UShort") = 0xFEFF) {
		return StrGet(data.Ptr + 2, (size - 2) // 2, "UTF-16")
	}
	if (size >= 2 && NumGet(data, 0, "UShort") = 0xFFFE) {
		count := (size - 2) // 2
		if (count = 0) {
			return ""
		}
		swapped := Buffer(count * 2)
		; LCMAP_BYTEREV converts UTF-16 BE to the native little-endian order
		DllCall("LCMapStringW", "UInt", 0x400, "UInt", 0x800, "Ptr", data.Ptr + 2, "Int", count, "Ptr", swapped, "Int", count)
		return StrGet(swapped, count, "UTF-16")
	}

	if DllCall("msvcrt\memchr", "Ptr", data, "Int", 0, "UPtr", size, "Cdecl Ptr") {
		throw Error("Unsupported text encoding or binary file")
	}

	; MB_ERR_INVALID_CHARS makes the call fail if the bytes are not valid UTF-8
	isUtf8 := DllCall("MultiByteToWideChar", "UInt", 65001, "UInt", 0x8, "Ptr", data, "Int", size, "Ptr", 0, "Int", 0, "Int")
	return StrGet(data, size, isUtf8 ? "UTF-8" : "CP0")
}

CopyResult(*) {
	text := EditOutput.Value
	if (text = "") {
		return
	}
	text := RegExReplace(text, "\r\n|\r|\n", "`r`n")
	try A_Clipboard := text
}

SaveResult(*) {
	text := EditOutput.Value
	if (text = "") {
		return
	}

	; Owned dialogs stay above the main window when it is always on top
	MyGui.Opt("+OwnDialogs")

	path := FileSelect("S16", "ConvertedText.txt", "Save converted text", "Text files (*.txt)")
	if (path = "") {
		return
	}

	SplitPath(path, , , &ext)
	if (ext = "") {
		path .= ".txt"
		; The dialog's overwrite prompt only checked the name without the extension
		if (FileExist(path) && MsgBox(path " already exists.`nDo you want to replace it?", "Confirm Save As", "YesNo Icon! Default2") != "Yes") {
			return
		}
	}

	text := RegExReplace(text, "\r\n|\r|\n", "`r`n")
	try {
		file := FileOpen(path, "w", "UTF-8")
		try {
			file.Write(text)
		} finally {
			file.Close()
		}
	} catch as err {
		MsgBox("Could not save the converted text.`n`n" err.Message, "Save failed", "Iconx")
	}
}

AddTip(ctrl, text) {
	control := HasProp(ctrl, "_btn") ? ctrl._btn : ctrl
	CtrlToolTip(control, text)
}

ClearAll(*) {
	EditInput.Value := ""
	ConvertText()
	EditInput.Focus()
}

OnEditInputChange(*) {
	global IsNormalizingInput
	if (IsNormalizingInput) {
		return
	}

	NormalizeEditInputLineEndings()
	ConvertText()
}

NormalizeEditInputLineEndings() {
	global EditInput, MyGui, IsNormalizingInput

	raw := GetRawText(EditInput, MyGui)
	if (!RegExMatch(raw, "(?<!\r)\n|\r(?!\n)")) {
		return
	}

	normalized := RegExReplace(raw, "\r\n|\r|\n", "`r`n")
	if (normalized == raw) {
		return
	}

	startBuf := Buffer(4, 0)
	endBuf := Buffer(4, 0)
	SendMessage(0x00B0, startBuf.Ptr, endBuf.Ptr, EditInput, MyGui) ; EM_GETSEL
	selStart := NumGet(startBuf, 0, "uint")
	selEnd := NumGet(endBuf, 0, "uint")

	newStart := StrLen(RegExReplace(SubStr(raw, 1, selStart), "\r\n|\r|\n", "`r`n"))
	newEnd := StrLen(RegExReplace(SubStr(raw, 1, selEnd), "\r\n|\r|\n", "`r`n"))

	IsNormalizingInput := true
	try {
		SendMessage(0x000C, 0, StrPtr(normalized), EditInput, MyGui) ; WM_SETTEXT
		SendMessage(0x00B1, newStart, newEnd, EditInput, MyGui) ; EM_SETSEL
		SendMessage(0x00B7, 0, 0, EditInput, MyGui) ; EM_SCROLLCARET
	} finally {
		IsNormalizingInput := false
	}
}

PasteInput(*) {
	MyGui.Opt("+OwnDialogs")
	try {
		text := A_Clipboard
	} catch as err {
		MsgBox("Could not read text from the clipboard.`n`n" err.Message, "Paste unavailable", "Iconx")
		return
	}

	if (text = "") {
		MsgBox("The clipboard does not contain text that can be pasted.", "Paste unavailable", "Icon!")
		return
	}

	text := RegExReplace(text, "\r\n|\r|\n", "`r`n")
	GetEditSelection(&selectionStart, &selectionEnd)
	ReplaceEditRange(text, selectionStart, selectionEnd)
}

InsertDroppedText(text, screenX, screenY) {
	if (text = "") {
		return
	}

	text := RegExReplace(text, "\r\n|\r|\n", "`r`n")
	charPos := GetEditCharFromScreenPos(EditInput, screenX, screenY)
	ReplaceEditRange(text, charPos, charPos)
}

GetEditSelection(&selectionStart, &selectionEnd) {
	startBuf := Buffer(4, 0)
	endBuf := Buffer(4, 0)
	SendMessage(0x00B0, startBuf.Ptr, endBuf.Ptr, EditInput, MyGui)
	selectionStart := NumGet(startBuf, 0, "uint")
	selectionEnd := NumGet(endBuf, 0, "uint")
	if (selectionStart > selectionEnd) {
		temp := selectionStart
		selectionStart := selectionEnd
		selectionEnd := temp
	}
}

GetRawText(ctrl, guiObj) {
	textLen := SendMessage(0x000E, 0, 0, ctrl, guiObj)
	if (textLen <= 0) {
		return ""
	}

	buf := Buffer((textLen + 1) * 2, 0)
	SendMessage(0x000D, textLen + 1, buf.Ptr, ctrl, guiObj)
	return StrGet(buf, "UTF-16")
}

ReplaceEditRange(text, selectionStart, selectionEnd) {
	EditInput.Focus()
	SendMessage(0x00B1, selectionStart, selectionEnd, EditInput, MyGui)
	SendMessage(0x00C2, 1, StrPtr(text), EditInput, MyGui)
	insertEnd := selectionStart + StrLen(text)
	SendMessage(0x00B1, SelectPasted ? selectionStart : insertEnd, insertEnd, EditInput, MyGui)
	SendMessage(0x00B7, 0, 0, EditInput, MyGui)
}

GetEditCharFromScreenPos(editCtrl, screenX, screenY) {
	pt := Buffer(8, 0)
	NumPut("int", screenX, pt, 0)
	NumPut("int", screenY, pt, 4)
	DllCall("user32\ScreenToClient", "ptr", editCtrl.Hwnd, "ptr", pt)
	clientX := NumGet(pt, 0, "int")
	clientY := NumGet(pt, 4, "int")
	lParam := (clientX & 0xFFFF) | ((clientY & 0xFFFF) << 16)
	textLength := SendMessage(0x000E, 0, 0, editCtrl)
	res := SendMessage(0x00D7, 0, lParam, editCtrl)
	if (res = -1 || res = 0xFFFFFFFF) {
		return textLength
	}
	charPos := res & 0xFFFF
	lineIndex := (res >> 16) & 0xFFFF
	lineStart := SendMessage(0x00BB, lineIndex, 0, editCtrl)
	if (lineStart > 0) {
		charPos := (lineStart & ~0xFFFF) | charPos
		if (charPos < lineStart) {
			charPos += 0x10000
		}
	}
	if (charPos > textLength) {
		charPos := textLength
	}
	return charPos
}

InsertDroppedFileNames(FileArray, X, Y) {
	if (!FileArray.Length) {
		return
	}

	names := ""
	for filePath in FileArray {
		SplitPath(filePath, &fileName)
		names .= (names != "" ? "`r`n" : "") fileName
	}

	charPos := GetEditCharFromScreenPos(EditInput, X, Y)
	SendMessage(0x00B1, charPos, charPos, EditInput, MyGui)
	GetEditSelection(&selectionStart, &selectionEnd)

	textValue := GetRawText(EditInput, MyGui)
	textLength := StrLen(textValue)

	addedPrefix := 0
	addedSuffix := 0

	if (selectionStart > 0) {
		charBefore := SubStr(textValue, selectionStart, 1)
		if (charBefore != "`r" && charBefore != "`n") {
			names := "`r`n" names
			addedPrefix := 2
		}
	}

	if (selectionEnd < textLength) {
		charAfter := SubStr(textValue, selectionEnd + 1, 1)
		if (charAfter != "`r" && charAfter != "`n") {
			names .= "`r`n"
			addedSuffix := 2
		}
	}

	SendMessage(0x00C2, 1, StrPtr(names), EditInput, MyGui)

	if (SelectPasted) {
		selectStart := selectionStart + addedPrefix
		selectEnd := selectionStart + StrLen(names) - addedSuffix
	} else {
		selectStart := selectionStart + StrLen(names)
		selectEnd := selectStart
	}
	EditInput.Focus()
	SendMessage(0x00B1, selectStart, selectEnd, EditInput, MyGui)
	SendMessage(0x00B7, 0, 0, EditInput, MyGui)
}

RegisterEditDropTarget(editCtrl, onTextDrop, onFilesDrop) {
	oleHr := DllCall("ole32\OleInitialize", "ptr", 0, "int")
	oleInitByUs := (oleHr = 0 || oleHr = 1)
	if (oleHr < 0) {
		return 0
	}

	target := OleDropTarget(editCtrl, onTextDrop, onFilesDrop, oleInitByUs)
	hr := DllCall("ole32\RegisterDragDrop", "ptr", editCtrl.Hwnd, "ptr", target.Ptr, "int")
	if (hr != 0) {
		target.Dispose()
		return 0
	}
	return target
}

class OleDropTarget {
	__New(ctrl, onTextDrop, onFilesDrop, oleInitByUs := false) {
		this.Ctrl := ctrl
		this.OnTextDrop := onTextDrop
		this.OnFilesDrop := onFilesDrop
		this.OleInitByUs := oleInitByUs
		this.RefCount := 1
		this.CanDrop := false
		this.Disposed := false

		this.Callbacks := [
			CallbackCreate(ObjBindMethod(this, "QueryInterface"), "", 3),
			CallbackCreate(ObjBindMethod(this, "AddRef"), "", 1),
			CallbackCreate(ObjBindMethod(this, "Release"), "", 1),
			CallbackCreate(ObjBindMethod(this, "DragEnter"), "", A_PtrSize = 8 ? 5 : 6),
			CallbackCreate(ObjBindMethod(this, "DragOver"), "", A_PtrSize = 8 ? 4 : 5),
			CallbackCreate(ObjBindMethod(this, "DragLeave"), "", 1),
			CallbackCreate(ObjBindMethod(this, "Drop"), "", A_PtrSize = 8 ? 5 : 6)
		]

		this.VTable := Buffer(this.Callbacks.Length * A_PtrSize, 0)
		for index, cb in this.Callbacks {
			NumPut("ptr", cb, this.VTable, (index - 1) * A_PtrSize)
		}

		this.Obj := Buffer(A_PtrSize, 0)
		NumPut("ptr", this.VTable.Ptr, this.Obj, 0)
		this.Ptr := this.Obj.Ptr
	}

	QueryInterface(thisPtr, riid, ppvObject) {
		if (!ppvObject) {
			return 0x80004003 ; E_POINTER
		}
		lo := NumGet(riid, 0, "int64")
		hi := NumGet(riid, 8, "int64")
		; IID_IUnknown or IID_IDropTarget
		if (hi = 0x46000000000000C0 && (lo = 0 || lo = 0x122)) {
			NumPut("ptr", this.Ptr, ppvObject, 0)
			this.RefCount += 1
			return 0 ; S_OK
		}
		NumPut("ptr", 0, ppvObject, 0)
		return 0x80004002 ; E_NOINTERFACE
	}

	AddRef(thisPtr) {
		this.RefCount += 1
		return this.RefCount
	}

	Release(thisPtr) {
		if (this.RefCount > 0) {
			this.RefCount -= 1
		}
		return this.RefCount
	}

	DragEnter(thisPtr, pDataObj, grfKeyState, arg4, arg5, arg6 := 0) {
		pdwEffect := (A_PtrSize = 8) ? arg5 : arg6
		this.CanDrop := this.HasSupportedFormat(pDataObj)
		if (pdwEffect) {
			NumPut("uint", this.CanDrop ? 1 : 0, pdwEffect, 0) ; DROPEFFECT_COPY
		}
		return 0
	}

	DragOver(thisPtr, grfKeyState, arg3, arg4, arg5 := 0) {
		pdwEffect := (A_PtrSize = 8) ? arg4 : arg5
		if (pdwEffect) {
			NumPut("uint", this.CanDrop ? 1 : 0, pdwEffect, 0) ; DROPEFFECT_COPY
		}
		return 0
	}

	DragLeave(thisPtr) {
		this.CanDrop := false
		return 0
	}

	Drop(thisPtr, pDataObj, grfKeyState, arg4, arg5, arg6 := 0) {
		if (A_PtrSize = 8) {
			ptX := (arg4 << 32) >> 32
			ptY := arg4 >> 32
			pdwEffect := arg5
		} else {
			ptX := arg4
			ptY := arg5
			pdwEffect := arg6
		}

		this.CanDrop := false
		handled := false

		files := this.ExtractFiles(pDataObj)
		if (files.Length) {
			this.OnFilesDrop.Call(files, ptX, ptY)
			handled := true
		} else {
			text := this.ExtractUnicodeText(pDataObj)
			if (text != "") {
				this.OnTextDrop.Call(text, ptX, ptY)
				handled := true
			}
		}

		if (pdwEffect) {
			NumPut("uint", handled ? 1 : 0, pdwEffect, 0) ; DROPEFFECT_COPY
		}
		return 0
	}

	HasSupportedFormat(pDataObj) {
		return this.HasFormat(pDataObj, 15) || this.HasFormat(pDataObj, 13) ; CF_HDROP, CF_UNICODETEXT
	}

	HasFormat(pDataObj, cfFormat) {
		fmt := this.MakeFormatEtc(cfFormat)
		return ComCall(5, pDataObj, "ptr", fmt, "int") = 0 ; IDataObject::QueryGetData
	}

	ExtractUnicodeText(pDataObj) {
		fmt := this.MakeFormatEtc(13) ; CF_UNICODETEXT
		stgmed := Buffer(A_PtrSize * 3, 0)
		if (ComCall(3, pDataObj, "ptr", fmt, "ptr", stgmed, "int") != 0) {
			return ""
		}

		text := ""
		hGlobal := NumGet(stgmed, A_PtrSize, "ptr")
		if (hGlobal) {
			pMem := DllCall("kernel32\GlobalLock", "ptr", hGlobal, "ptr")
			if (pMem) {
				text := StrGet(pMem, "UTF-16")
				DllCall("kernel32\GlobalUnlock", "ptr", hGlobal)
			}
		}
		DllCall("ole32\ReleaseStgMedium", "ptr", stgmed)
		return text
	}

	ExtractFiles(pDataObj) {
		files := []
		fmt := this.MakeFormatEtc(15) ; CF_HDROP
		stgmed := Buffer(A_PtrSize * 3, 0)
		if (ComCall(3, pDataObj, "ptr", fmt, "ptr", stgmed, "int") != 0) {
			return files
		}

		hDrop := NumGet(stgmed, A_PtrSize, "ptr")
		if (hDrop) {
			fileCount := DllCall("shell32\DragQueryFileW", "ptr", hDrop, "uint", 0xFFFFFFFF, "ptr", 0, "uint", 0, "uint")
			loop fileCount {
				idx := A_Index - 1
				charLen := DllCall("shell32\DragQueryFileW", "ptr", hDrop, "uint", idx, "ptr", 0, "uint", 0, "uint")
				if (charLen > 0) {
					buf := Buffer((charLen + 1) * 2, 0)
					DllCall("shell32\DragQueryFileW", "ptr", hDrop, "uint", idx, "ptr", buf, "uint", charLen + 1, "uint")
					files.Push(StrGet(buf, "UTF-16"))
				}
			}
		}
		DllCall("ole32\ReleaseStgMedium", "ptr", stgmed)
		return files
	}

	MakeFormatEtc(cfFormat) {
		fmt := Buffer(A_PtrSize = 8 ? 32 : 20, 0)
		NumPut("ushort", cfFormat, fmt, 0)
		NumPut("uint", 1, fmt, A_PtrSize = 8 ? 16 : 8)   ; DVASPECT_CONTENT
		NumPut("int", -1, fmt, A_PtrSize = 8 ? 20 : 12)  ; lindex
		NumPut("uint", 1, fmt, A_PtrSize = 8 ? 24 : 16)  ; TYMED_HGLOBAL
		return fmt
	}

	Dispose() {
		if (this.Disposed) {
			return
		}
		this.Disposed := true
		try {
			DllCall("ole32\RevokeDragDrop", "ptr", this.Ctrl.Hwnd)
		}
		for cb in this.Callbacks {
			CallbackFree(cb)
		}
		this.Callbacks := []
		if (this.OleInitByUs) {
			DllCall("ole32\OleUninitialize")
		}
	}
}

ToggleOnTop(*) {
	WinSetAlwaysOnTop(AlwaysOnTop, MyGui)
}

OnSettingsMenuClick(itemName, *) {
	global AutoCopy, SelectPasted, AlwaysOnTop

	switch itemName {
		case "&Copy automatically":
			AutoCopy := !AutoCopy
			ConvertText()
		case "&Select pasted text":
			SelectPasted := !SelectPasted
		case "Always on &top":
			AlwaysOnTop := !AlwaysOnTop
			ToggleOnTop()
	}
	SyncSettingsMenu()
}

SyncSettingsMenu() {
	SyncMenuItemChecked(SettingsMenu, "&Copy automatically", AutoCopy)
	SyncMenuItemChecked(SettingsMenu, "&Select pasted text", SelectPasted)
	SyncMenuItemChecked(SettingsMenu, "Always on &top", AlwaysOnTop)
}

SyncMenuItemChecked(menuObj, itemName, checked) {
	if (checked) {
		menuObj.Check(itemName)
	} else {
		menuObj.Uncheck(itemName)
	}
}

SyncMenuItemEnabled(menuObj, itemName, enabled) {
	if (enabled) {
		menuObj.Enable(itemName)
	} else {
		menuObj.Disable(itemName)
	}
}

CreateSplitterBar(w, h) {
	global MyGui
	hit := MyGui.Add("Text", "xm y+2 w" w " h" h " +0x100")
	darkLine := MyGui.Add("Text", "xm yp+2 w" w " h1 Background9A9A9A +0x100")
	lightLine := MyGui.Add("Text", "xm yp+1 w" w " h1 BackgroundFFFFFF +0x100")
	return { hit: hit, dark: darkLine, light: lightLine }
}

MoveSplitterBar(splitter, x, y, w, h) {
	lineY := y + (h // 2) - 1
	splitter.hit.Move(x, y, w, h)
	splitter.dark.Move(x, lineY, w, 1)
	splitter.light.Move(x, lineY + 1, w, 1)
}

GetSplitterId(hwnd) {
	global SplitterInput, SplitterOutput
	if (hwnd = SplitterInput.hit.Hwnd || hwnd = SplitterInput.dark.Hwnd || hwnd = SplitterInput.light.Hwnd) {
		return 1
	}
	if (hwnd = SplitterOutput.hit.Hwnd || hwnd = SplitterOutput.dark.Hwnd || hwnd = SplitterOutput.light.Hwnd) {
		return 2
	}
	return 0
}

ApplyLayout(editW) {
	global MyGui, MarginX, InputTopY, EditInputH, EditOutputH, SplitterH, LblOutputH, BtnClearW, BtnRowH, CharCountW
	global TxtCharCount, EditInput, BtnClear, BtnOpenInput, BtnCopyInput, BtnPaste, SplitterInput, LblOutput, BtnCopy, BtnSave, EditOutput, SplitterOutput
	global BottomControls, CurrentEditW

	CurrentEditW := editW
	DllCall("user32\SendMessage", "ptr", MyGui.Hwnd, "uint", 0x000B, "ptr", 0, "ptr", 0) ; WM_SETREDRAW = FALSE
	try {
		TxtCharCount.Move(MarginX + editW - CharCountW)

		EditInput.Move(MarginX, InputTopY, editW, EditInputH)
		btnInY := InputTopY + EditInputH + 3
		BtnClear.Move(MarginX, btnInY)
		BtnOpenInput.Move(MarginX + BtnClearW + 2, btnInY)
		BtnCopyInput.Move(MarginX + (BtnClearW + 2) * 2, btnInY)
		BtnPaste.Move(MarginX + (BtnClearW + 2) * 3, btnInY)
		splitterInY := btnInY + BtnRowH + 4
		MoveSplitterBar(SplitterInput, MarginX, splitterInY, editW, SplitterH)

		outputLabelY := splitterInY + SplitterH + 6
		LblOutput.Move(MarginX, outputLabelY)

		outputTopY := outputLabelY + LblOutputH + 4
		EditOutput.Move(MarginX, outputTopY, editW, EditOutputH)
		btnOutY := outputTopY + EditOutputH + 3
		BtnCopy.Move(MarginX, btnOutY)
		BtnSave.Move(MarginX + BtnClearW + 2, btnOutY)
		splitterOutY := btnOutY + BtnRowH + 4
		MoveSplitterBar(SplitterOutput, MarginX, splitterOutY, editW, SplitterH)

		optionsY := splitterOutY + SplitterH + 10
		for item in BottomControls {
			item.ctrl.Move(item.x, optionsY + item.dy)
		}
	} finally {
		DllCall("user32\SendMessage", "ptr", MyGui.Hwnd, "uint", 0x000B, "ptr", 1, "ptr", 0) ; WM_SETREDRAW = TRUE
	}
	RedrawGui()
}

RedrawGui() {
	global MyGui
	; RDW_INVALIDATE (0x1) | RDW_ERASE (0x4) | RDW_ALLCHILDREN (0x80) | RDW_UPDATENOW (0x100) | RDW_FRAME (0x400)
	DllCall("user32\RedrawWindow", "ptr", MyGui.Hwnd, "ptr", 0, "ptr", 0, "uint", 0x0585)
}

OnGuiSize(GuiObj, MinMax, Width, Height) {
	global IsAdjustingLayout, IsLayoutReady, EditInputH, EditOutputH, FixedChromeH, MinEditH, MarginX, MinEditW

	if (MinMax = -1 || !IsLayoutReady || IsAdjustingLayout) {
		return
	}

	availableH := Height - FixedChromeH
	minTotalH := MinEditH * 2
	if (availableH < minTotalH) {
		availableH := minTotalH
	}

	curTotalH := EditInputH + EditOutputH
	if (curTotalH <= 0) {
		newInputH := availableH // 2
	} else {
		newInputH := Round(availableH * (EditInputH / curTotalH))
	}
	newInputH := Max(MinEditH, Min(availableH - MinEditH, newInputH))
	newOutputH := availableH - newInputH

	EditInputH := newInputH
	EditOutputH := newOutputH
	editW := Max(MinEditW, Width - MarginX * 2)
	ApplyLayout(editW)
}

FitWindowToWorkArea() {
	global MyGui, EditInputH, EditOutputH, MinEditH

	hwndSpec := "ahk_id " MyGui.Hwnd
	WinGetPos(&winX, &winY, &winW, &winH, hwndSpec)
	centerX := winX + winW // 2
	centerY := winY + winH // 2

	monitorIndex := MonitorGetPrimary()
	loop MonitorGetCount() {
		MonitorGetWorkArea(A_Index, &areaLeft, &areaTop, &areaRight, &areaBottom)
		if (centerX >= areaLeft && centerX < areaRight && centerY >= areaTop && centerY < areaBottom) {
			monitorIndex := A_Index
			break
		}
	}
	MonitorGetWorkArea(monitorIndex, &workLeft, &workTop, &workRight, &workBottom)

	overflow := winH - (workBottom - workTop)
	if (overflow > 0) {
		dpiScale := A_ScreenDPI / 96
		totalH := EditInputH + EditOutputH
		reduceH := Min(Ceil(overflow / dpiScale), Max(0, totalH - MinEditH * 2))
		if (reduceH > 0) {
			inputShare := Round(reduceH * EditInputH / totalH)
			EditInputH := Max(MinEditH, EditInputH - inputShare)
			EditOutputH := Max(MinEditH, EditOutputH - (reduceH - inputShare))
			ResizeWindowForEdits()
			WinGetPos(&winX, &winY, &winW, &winH, hwndSpec)
		}
	}

	newX := Max(workLeft, Min(winX, workRight - winW))
	newY := Max(workTop, Min(winY, workBottom - winH))
	if (newX != winX || newY != winY) {
		WinMove(newX, newY, , , hwndSpec)
	}
}

ResizeWindowForEdits() {
	global IsAdjustingLayout, MyGui, CurrentEditW, FixedChromeH, EditInputH, EditOutputH

	IsAdjustingLayout := true
	try {
		MyGui.GetPos(, , &winW, &winH)
		MyGui.GetClientPos(, , &clientW, &clientH)
		targetClientH := FixedChromeH + EditInputH + EditOutputH
		newWinH := winH + (targetClientH - clientH)
		MyGui.Move(, , , newWinH)
		ApplyLayout(CurrentEditW)
	} finally {
		IsAdjustingLayout := false
	}
}

OnSetCursor(wParam, lParam, msg, hwnd) {
	global ActiveSplitter, ResizeCursorNS
	if (GetSplitterId(wParam) != 0 || ActiveSplitter != 0) {
		DllCall("user32\SetCursor", "ptr", ResizeCursorNS)
		return true
	}
}

OnSplitterLButtonDown(wParam, lParam, msg, hwnd) {
	global ActiveSplitter, DragStartScreenY, DragStartH
	global EditInputH, EditOutputH, MyGui

	splitterId := GetSplitterId(hwnd)
	if (splitterId = 0) {
		return
	}
	if (WinGetMinMax(MyGui.Hwnd) = 1) {
		return
	}

	ActiveSplitter := splitterId
	DragStartH := (ActiveSplitter = 1) ? EditInputH : EditOutputH
	pt := Buffer(8, 0)
	DllCall("user32\GetCursorPos", "ptr", pt)
	DragStartScreenY := NumGet(pt, 4, "int")
	DllCall("user32\SetCapture", "ptr", MyGui.Hwnd)
	return 0
}

OnSplitterMouseMove(wParam, lParam, msg, hwnd) {
	global ActiveSplitter, DragStartScreenY, DragStartH, MinEditH, EditInputH, EditOutputH

	if (ActiveSplitter = 0) {
		return
	}
	if (!(wParam & 1)) {
		ActiveSplitter := 0
		DllCall("user32\ReleaseCapture")
		return 0
	}

	pt := Buffer(8, 0)
	DllCall("user32\GetCursorPos", "ptr", pt)
	curY := NumGet(pt, 4, "int")
	dpiScale := A_ScreenDPI / 96
	deltaLogical := Round((curY - DragStartScreenY) / dpiScale)
	newH := Max(MinEditH, DragStartH + deltaLogical)

	if (ActiveSplitter = 1) {
		if (newH = EditInputH) {
			return 0
		}
		EditInputH := newH
	} else {
		if (newH = EditOutputH) {
			return 0
		}
		EditOutputH := newH
	}

	ResizeWindowForEdits()
	return 0
}

OnSplitterLButtonUp(wParam, lParam, msg, hwnd) {
	global ActiveSplitter
	if (ActiveSplitter != 0) {
		ActiveSplitter := 0
		DllCall("user32\ReleaseCapture")
		RedrawGui()
		return 0
	}
}

LoadSettings() {
	global SettingsFile, ChkTransliterate, DdlAlphabet, RadSpaceKeep, RadSpaceDel, RadSpaceRep, EditSpaceRep
	global RadCaseKeep, RadCaseLower, RadCaseUpper, RadCaseTitle, ChkSingleSpace
	global ChkCustomDel, EditCustomDel, ChkCustomRep, EditCustomRep1, EditCustomRep2, ChkMergeLines
	global ChkCleanSpecial, ChkCleanNumbers, ChkRemoveNonAscii, AutoCopy, SelectPasted, AlwaysOnTop
	global CurrentEditW, EditInputH, EditOutputH, MinEditW, MinEditH

	ChkTransliterate.Value := ReadBoolSetting("Conversion", "Transliterate", ChkTransliterate.Value)
	alphabetName := IniRead(SettingsFile, "Conversion", "Alphabet", "Turkish")
	LoadAlphabetList(alphabetName)

	spaceMode := IniRead(SettingsFile, "Conversion", "SpaceMode", "Keep")
	if (!InStr("|Keep|Delete|Replace|", "|" spaceMode "|")) {
		spaceMode := "Keep"
	}
	RadSpaceKeep.Value := (spaceMode = "Keep")
	RadSpaceDel.Value := (spaceMode = "Delete")
	RadSpaceRep.Value := (spaceMode = "Replace")
	EditSpaceRep.Value := IniRead(SettingsFile, "Conversion", "SpaceReplacement", EditSpaceRep.Value)

	caseMode := IniRead(SettingsFile, "Conversion", "CaseMode", "Keep")
	if (!InStr("|Keep|Lower|Upper|Title|", "|" caseMode "|")) {
		caseMode := "Keep"
	}
	RadCaseKeep.Value := (caseMode = "Keep")
	RadCaseLower.Value := (caseMode = "Lower")
	RadCaseUpper.Value := (caseMode = "Upper")
	RadCaseTitle.Value := (caseMode = "Title")

	ChkSingleSpace.Value := ReadBoolSetting("Conversion", "SingleSpace", ChkSingleSpace.Value)
	ChkMergeLines.Value := ReadBoolSetting("Conversion", "MergeLines", ChkMergeLines.Value)
	ChkRemoveNonAscii.Value := ReadBoolSetting("Conversion", "RemoveNonAscii", ChkRemoveNonAscii.Value)
	ChkCustomDel.Value := ReadBoolSetting("Custom", "DeleteEnabled", ChkCustomDel.Value)
	EditCustomDel.Value := IniRead(SettingsFile, "Custom", "DeleteChars", EditCustomDel.Value)
	ChkCustomRep.Value := ReadBoolSetting("Custom", "ReplaceEnabled", ChkCustomRep.Value)
	EditCustomRep1.Value := IniRead(SettingsFile, "Custom", "ReplaceFrom", EditCustomRep1.Value)
	EditCustomRep2.Value := IniRead(SettingsFile, "Custom", "ReplaceTo", EditCustomRep2.Value)
	ChkCleanSpecial.Value := ReadBoolSetting("Options", "CleanPunctuation", ChkCleanSpecial.Value)
	ChkCleanNumbers.Value := ReadBoolSetting("Options", "CleanNumbers", ChkCleanNumbers.Value)
	AutoCopy := ReadBoolSetting("Options", "AutoCopy", AutoCopy)
	SelectPasted := ReadBoolSetting("Options", "SelectPasted", SelectPasted)
	AlwaysOnTop := ReadBoolSetting("Options", "AlwaysOnTop", AlwaysOnTop)

	CurrentEditW := Max(MinEditW, ReadIntSetting("Layout", "EditWidth", CurrentEditW))
	EditInputH := Max(MinEditH, ReadIntSetting("Layout", "EditInputH", EditInputH))
	EditOutputH := Max(MinEditH, ReadIntSetting("Layout", "EditOutputH", EditOutputH))

	ValidateAndConvert()
}

ReadIntSetting(section, key, defaultValue) {
	global SettingsFile
	raw := IniRead(SettingsFile, section, key, defaultValue)
	return IsInteger(raw) ? Integer(raw) : defaultValue
}

ReadBoolSetting(section, key, defaultValue) {
	global SettingsFile
	defaultText := defaultValue ? "1" : "0"
	return IniRead(SettingsFile, section, key, defaultText) = "1"
}

IniWriteText(value, section, key) {
	global SettingsFile
	IniWrite('"' value '"', SettingsFile, section, key)
}

CleanupAndSaveSettings(exitReason := "", *) {
	global EditDropTarget
	if (IsObject(EditDropTarget)) {
		EditDropTarget.Dispose()
		EditDropTarget := 0
	}
	try {
		SaveSettings()
	} catch OSError as err {
		; A message box would hold up Windows logoff and shutdown
		if (exitReason != "Logoff" && exitReason != "Shutdown") {
			MsgBox("Settings could not be saved. Make sure settings.ini and its folder are writable.`n`n"
				SettingsFile "`n`n" err.Message, "Settings not saved", "Icon! 0x40000")
		}
	}
}

SaveSettings(*) {
	global SettingsFile, SettingsSaved, ChkTransliterate, DdlAlphabet
	global RadSpaceKeep, RadSpaceDel, RadSpaceRep, EditSpaceRep
	global RadCaseKeep, RadCaseLower, RadCaseUpper, RadCaseTitle, ChkSingleSpace
	global ChkCustomDel, EditCustomDel, ChkCustomRep, EditCustomRep1, EditCustomRep2, ChkMergeLines
	global ChkCleanSpecial, ChkCleanNumbers, ChkRemoveNonAscii, AutoCopy, SelectPasted, AlwaysOnTop
	global CurrentEditW, EditInputH, EditOutputH

	if (SettingsSaved) {
		return
	}

	spaceMode := "Keep"
	if (RadSpaceDel.Value) {
		spaceMode := "Delete"
	} else if (RadSpaceRep.Value) {
		spaceMode := "Replace"
	}

	caseMode := "Keep"
	if (RadCaseLower.Value) {
		caseMode := "Lower"
	} else if (RadCaseUpper.Value) {
		caseMode := "Upper"
	} else if (RadCaseTitle.Value) {
		caseMode := "Title"
	}

	IniWrite(ChkTransliterate.Value, SettingsFile, "Conversion", "Transliterate")
	IniWrite(DdlAlphabet.Text, SettingsFile, "Conversion", "Alphabet")
	IniWrite(spaceMode, SettingsFile, "Conversion", "SpaceMode")
	IniWriteText(EditSpaceRep.Value, "Conversion", "SpaceReplacement")
	IniWrite(caseMode, SettingsFile, "Conversion", "CaseMode")
	IniWrite(ChkSingleSpace.Value, SettingsFile, "Conversion", "SingleSpace")
	IniWrite(ChkMergeLines.Value, SettingsFile, "Conversion", "MergeLines")
	IniWrite(ChkRemoveNonAscii.Value, SettingsFile, "Conversion", "RemoveNonAscii")
	IniWrite(ChkCustomDel.Value, SettingsFile, "Custom", "DeleteEnabled")
	IniWriteText(EditCustomDel.Value, "Custom", "DeleteChars")
	IniWrite(ChkCustomRep.Value, SettingsFile, "Custom", "ReplaceEnabled")
	IniWriteText(EditCustomRep1.Value, "Custom", "ReplaceFrom")
	IniWriteText(EditCustomRep2.Value, "Custom", "ReplaceTo")
	IniWrite(ChkCleanSpecial.Value, SettingsFile, "Options", "CleanPunctuation")
	IniWrite(ChkCleanNumbers.Value, SettingsFile, "Options", "CleanNumbers")
	IniWrite(AutoCopy, SettingsFile, "Options", "AutoCopy")
	IniWrite(SelectPasted, SettingsFile, "Options", "SelectPasted")
	IniWrite(AlwaysOnTop, SettingsFile, "Options", "AlwaysOnTop")
	IniWrite(CurrentEditW, SettingsFile, "Layout", "EditWidth")
	IniWrite(EditInputH, SettingsFile, "Layout", "EditInputH")
	IniWrite(EditOutputH, SettingsFile, "Layout", "EditOutputH")

	SettingsSaved := true
}

; About dialog
About(*) {
	MyGui.Opt("+OwnDialogs")
	MsgBox(Format("
	(
		{1}
		{2}
		
		©2026
		Mesut Akcan
		makcan@gmail.com
		
		mesutakcan.blogspot.com
		github.com/mesutakcan
		youtube.com/mesutakcan
	)",
		appName, appVer), "About", "Owner" MyGui.Hwnd)
}