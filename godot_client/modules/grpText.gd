# EterPythonLib/PythonGraphicTextModule.cpp: the `grpText` module. Every function of its method
# table (PythonGraphicTextModule.cpp:396) is a static function here. A text handle is the
# CGraphicTextInstance object; a refused argument reports push_error and returns null, the
# GDScript form of Py_BuildException.
#
# Defect fix (ADR-0008): GetSplitingTextLineCount and GetSplitingTextLine step two bytes over any
# byte with the high bit set (a DBCS lead byte). The europe Locale's code page 1252 is single
# byte, so the original swallows the character after every accented letter and can step past the
# terminator; the port steps one character at a time.
class_name grpText
extends grpText_constants


static func _Exception(strFunc: String) -> Variant:
	push_error("grpText.%s: bad arguments" % strFunc)
	return null


# PythonGraphicTextModule.cpp:3 PyTuple_GetTextInstance: a null handle fails.
static func _Get(handle: Variant) -> CGraphicTextInstance:
	return handle if handle is CGraphicTextInstance else null


# PythonGraphicTextModule.cpp:17 grpTextGenerate
static func Generate() -> CGraphicTextInstance:
	return CGraphicTextInstance.New()


# PythonGraphicTextModule.cpp:23 grpTextDestroy
static func Destroy(handle: Variant) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("Destroy")
	CGraphicTextInstance.Delete(p)
	return null


# PythonGraphicTextModule.cpp:33 grpTextGetSize: (width, height).
static func GetSize(handle: Variant) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("GetSize")
	return p.GetTextSize()


# PythonGraphicTextModule.cpp:44 grpTextSetPosition: integer coordinates.
static func SetPosition(handle: Variant, ix: int, iy: int) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("SetPosition")
	p.SetPosition(float(ix), float(iy))
	return null


# PythonGraphicTextModule.cpp:61 grpTextSetText
static func SetText(handle: Variant, szText: String) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("SetText")
	p.SetValue(szText)
	return null


# PythonGraphicTextModule.cpp:75 grpTextSetSecret
static func SetSecret(handle: Variant, bValue: bool) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("SetSecret")
	p.SetSecret(bValue)
	return null


# PythonGraphicTextModule.cpp:89 grpTextOutline
static func SetOutline(handle: Variant, bValue: bool) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("SetOutline")
	p.SetOutline(bValue)
	return null


# PythonGraphicTextModule.cpp:103 grpTextGetText
static func GetText(handle: Variant) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("GetText")
	return p.GetValueStringReference()


# PythonGraphicTextModule.cpp:112 grpTextSetFontName: the font resource "<name>.fnt".
static func SetFontName(handle: Variant, szFontName: String) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("SetFontName")
	var pResource := CResourceManager.Instance().GetResourcePointer(szFontName + ".fnt")
	p.SetTextPointer(pResource as CGraphicText if pResource is CGraphicText else null)
	return null


# PythonGraphicTextModule.cpp:130 grpTextSetFontColor: (handle, dword) or (handle, r, g, b).
static func SetFontColor(handle: Variant, a1: Variant = null, a2: Variant = null,
		a3: Variant = null) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("SetFontColor")
	if a1 != null and a2 == null and a3 == null:
		if typeof(a1) != TYPE_INT:
			return _Exception("SetFontColor")
		p.SetColor(int(a1) & 0xffffffff)
	elif a1 != null and a2 != null and a3 != null:
		p.SetColor(float(a1), float(a2), float(a3))
	else:
		return _Exception("SetFontColor")
	return null


# PythonGraphicTextModule.cpp:164 grpTextSetOutLineColor
static func SetOutLineColor(handle: Variant, fRed: float, fGreen: float, fBlue: float,
		fAlpha: float) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("SetOutLineColor")
	p.SetOutLineColor(fRed, fGreen, fBlue, fAlpha)
	return null


# PythonGraphicTextModule.cpp:190 grpTextRender
static func Render(handle: Variant) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("Render")
	p.Render()
	return null


# PythonGraphicTextModule.cpp:200 grpTextUpdate
static func Update(handle: Variant) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("Update")
	p.Update()
	return null


# PythonGraphicTextModule.cpp:210 grpTextShowCursor
static func ShowCursor(handle: Variant) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("ShowCursor")
	p.ShowCursor()
	return null


# PythonGraphicTextModule.cpp:220 grpTextHideCursor
static func HideCursor(handle: Variant) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("HideCursor")
	p.HideCursor()
	return null


# PythonGraphicTextModule.cpp:230 grpSetHorizontalAlign
static func SetHorizontalAlign(handle: Variant, iAlign: int) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("SetHorizontalAlign")
	p.SetHorizonalAlign(iAlign)
	return null


# PythonGraphicTextModule.cpp:244 grpSetVerticalAlign
static func SetVerticalAlign(handle: Variant, iAlign: int) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("SetVerticalAlign")
	p.SetVerticalAlign(iAlign)
	return null


# PythonGraphicTextModule.cpp:258 grpSetMax
static func SetMax(handle: Variant, iValue: int) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("SetMax")
	p.SetMax(iValue)
	return null


# PythonGraphicTextModule.cpp:272 grpGetSplitingTextLineCount: '|' ends a line, and a line
# also ends after iLineLimitation characters.
static func GetSplitingTextLineCount(szText: String, iLineLimitation: int) -> int:
	var iPosition := 0
	var iLineCount := 0
	for i in szText.length():
		if szText[i] == "|":
			if iPosition > 0:
				iLineCount += 1
			iPosition = 0
			continue
		iPosition += 1
		if iPosition >= iLineLimitation:
			iLineCount += 1
			iPosition = 0
	if iPosition > 0:
		iLineCount += 1
	return iLineCount


# PythonGraphicTextModule.cpp:318 grpGetSplitingTextLine: line iGettingLine of the same split.
static func GetSplitingTextLine(szText: String, iLineLimitation: int, iGettingLine: int) -> String:
	var strLine := ""
	var iPosition := 0
	var iLineCount := 0
	for i in szText.length():
		if szText[i] == "|":
			if iPosition > 0:
				iLineCount += 1
			iPosition = 0
			continue
		if iLineCount == iGettingLine:
			strLine += szText[i]
		iPosition += 1
		if iPosition >= iLineLimitation:
			iLineCount += 1
			iPosition = 0
	return strLine


# PythonGraphicTextModule.cpp:377 grpTextPixelPositionToCharacterPosition
static func PixelPositionToCharacterPosition(handle: Variant, iPixelPosition: int) -> Variant:
	var p := _Get(handle)
	if p == null:
		return _Exception("PixelPositionToCharacterPosition")
	return p.PixelPositionToCharacterPosition(iPixelPosition)
