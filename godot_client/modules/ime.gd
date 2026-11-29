## Port of the "ime" module (source/UserInterface/PythonIMEModule.cpp). Functions are ported by the ports that need them.
class_name ime
extends ime_constants

# ---------------------------------------------------------------------------------------------
# The `ime` module's functions (PythonIMEModule.cpp) and the part of `CPythonIME` / `CIME`
# (UserInterface/PythonIME.cpp, EterLib/IME.cpp) they reach, ported by the `ui` port. The text
# buffer, the cursor, the limits and the input modes are CIME's; the Win32 IMM composition,
# candidate and reading windows have no macOS counterpart, so the composition stays empty
# (`ms_compLen` 0), there are no candidates and no reading string, as on Windows with a
# keyboard layout that is not an IME. CIME's statics and members are this module's statics
# (CPythonIME is a singleton).

const IMESTR_MAXLEN := 1024 # IME.h:30

## CIME::ms_uInputCodePage / ms_uOutputCodePage: the input locale's ANSI code page, which
## `CheckInputLocale` (IME.cpp:1520) reads from the keyboard layout; 1250 for the shipped
## Romanian/European locale (`loca.cfg`). Text in the buffer is Unicode (`wchar_t`).
static var ms_uInputCodePage := 1250
static var ms_uOutputCodePage := 1250

static var m_wText := "" # IME.cpp:13, the first ms_lastpos characters are the text
static var ms_curpos := 0
static var ms_lastpos := 0
static var ms_compLen := 0
static var ms_ulbegin := 0
static var ms_ulend := 0
static var m_max := 0
static var m_userMax := 0
static var m_bInputMode := 0 # MODE_STRING (ENABLE_PREMIUM_PRIVATE_SHOP is defined)
static var m_exceptKey: Array = []
static var m_bEnablePaste := false
static var ms_bInitialized := false
static var ms_bImeEnabled := false
static var ms_bCaptureInput := false
static var ms_iReadingError := 0
static var ms_wstrReading := ""
static var ms_dwCandidateCount := 0
static var ms_dwCandidatePageSize := 0
static var ms_dwCandidateSelection := 0

## CIME::ms_pEvent, the CPythonIME event sink: an object with the IAbstractApplication
## callbacks `RunIMEUpdate`, `RunIMETabEvent`, `RunIMEReturnEvent` (PythonIME.cpp:52-67), set
## by the application port. Null: the events go nowhere.
static var ms_pEvent: Object = null


## PythonIMEModule.cpp:5 imeEnable -> CIME::Initialize (IME.cpp:304)
static func Enable() -> void:
	ms_bInitialized = true


## PythonIMEModule.cpp:11 imeDisable -> CIME::Uninitialize (IME.cpp:364)
static func Disable() -> void:
	ms_bInitialized = false


## PythonIMEModule.cpp:17 -> CIME::EnableCaptureInput (IME.cpp:407)
static func EnableCaptureInput() -> void:
	ms_bCaptureInput = true


## PythonIMEModule.cpp:23 -> CIME::DisableCaptureInput (IME.cpp:412)
static func DisableCaptureInput() -> void:
	ms_bCaptureInput = false


## PythonIMEModule.cpp:29 -> CIME::SetMax (IME.cpp:451)
static func SetMax(iMax: int) -> void:
	m_max = iMax


## PythonIMEModule.cpp:39 -> CIME::SetUserMax (IME.cpp:456)
static func SetUserMax(iMax: int) -> void:
	m_userMax = iMax


## PythonIMEModule.cpp:49 -> CIME::SetText (IME.cpp:461). The text before the first `@NNNN`
## token is in the input code page and the rest in the token's; both are Unicode here, so the
## token's five characters are dropped as MultiByteToWideChar skipped them.
static func SetText(szText: String) -> void:
	ms_compLen = 0
	ms_ulbegin = 0
	ms_ulend = 0
	var iter := _FindToken(szText)
	var text := szText.substr(0, iter)
	if iter < szText.length():
		text += szText.substr(iter + 5)
	m_wText = text.substr(0, IMESTR_MAXLEN)
	ms_lastpos = m_wText.length()
	ms_curpos = mini(ms_curpos, ms_lastpos)


## PythonIMEModule.cpp:59 -> CIME::GetText (IME.cpp:481): the text before the cursor, the
## composition, and the rest. `bCodePage` only chose a code-page prefix the original comments out.
static func GetText(bCodePage: int = 0) -> String:
	return m_wText.substr(0, ms_curpos) + m_wText.substr(ms_curpos, ms_lastpos - ms_curpos)


## PythonIMEModule.cpp:70 -> CIME::GetCodePage (IME.cpp:542)
static func GetCodePage() -> int:
	return ms_uOutputCodePage


## PythonIMEModule.cpp:75 -> CIME::GetCandidatePageCount (IME.cpp:547)
static func GetCandidateCount() -> int:
	return ms_dwCandidatePageSize


## PythonIMEModule.cpp:80 -> CIME::GetCandidate (IME.cpp:557): no candidate list exists.
static func GetCandidate(index: int) -> Array:
	return ["", 0]


## PythonIMEModule.cpp:91 -> CIME::GetCandidateSelection (IME.cpp:579)
static func GetCandidateSelection() -> int:
	return ms_dwCandidateSelection


## PythonIMEModule.cpp:96 -> CIME::GetReading (IME.cpp:432): "" while no reading string exists.
static func GetReading() -> String:
	return ms_wstrReading


## PythonIMEModule.cpp:103 -> CIME::GetReadingError (IME.cpp:446)
static func GetReadingError() -> int:
	return ms_iReadingError


## PythonIMEModule.cpp:108 -> CIME::EnableIME (IME.cpp:389): does nothing before Initialize.
static func EnableIME() -> void:
	if not ms_bInitialized:
		return
	ms_bImeEnabled = true


## PythonIMEModule.cpp:114 -> CIME::DisableIME (IME.cpp:402)
static func DisableIME() -> void:
	if not ms_bInitialized:
		return
	ms_bImeEnabled = false


## PythonIMEModule.cpp:120 -> CIME::SetInputMode (IME.cpp:584): the IMM conversion status;
## there is no IMM context, so nothing changes.
static func SetInputMode(mode: int) -> void:
	pass


## PythonIMEModule.cpp:165 -> CIME::GetInputMode (IME.cpp:593): IME_CMODE_ALPHANUMERIC (0).
static func GetInputMode() -> int:
	return 0


## PythonIMEModule.cpp:130 -> CIME::SetNumberMode (IME.cpp:606)
static func SetNumberMode() -> void:
	m_bInputMode = MODE_NUMBER


## PythonIMEModule.cpp:159 -> CIME::SetStringMode (IME.cpp:615)
static func SetStringMode() -> void:
	m_bInputMode = MODE_STRING


## PythonIMEModule.cpp:224 -> CIME::SetCurrencyMode (IME.h, ENABLE_PREMIUM_PRIVATE_SHOP)
static func SetCurrencyMode() -> void:
	m_bInputMode = MODE_CURRENCY


## PythonIMEModule.cpp:136 -> CIME::AddExceptKey (IME.cpp:624)
static func AddExceptKey(key: int) -> void:
	m_exceptKey.append(key)


## PythonIMEModule.cpp:146 -> CIME::ClearExceptKey (IME.cpp:629)
static func ClearExceptKey() -> void:
	m_exceptKey.clear()


## PythonIME.cpp:21 CPythonIME::MoveLeft -> CIME::DecCurPos (IME.cpp:817)
static func MoveLeft() -> void:
	if ms_curpos > 0:
		var pos := _FindColorTagStartPosition(ms_curpos - 1, ms_curpos)
		if pos > 0:
			ms_curpos = mini(ms_lastpos, maxi(0, ms_curpos - (pos + 1)))
		else:
			ms_curpos -= 1


## PythonIME.cpp:26 CPythonIME::MoveRight -> CIME::IncCurPos (IME.cpp:803)
static func MoveRight() -> void:
	if ms_curpos < ms_lastpos:
		var pos := _FindColorTagEndPosition(ms_curpos, ms_lastpos - ms_curpos)
		if pos > 0:
			ms_curpos = mini(ms_lastpos, maxi(0, ms_curpos + (pos + 1)))
		else:
			ms_curpos += 1


## PythonIME.cpp:31 CPythonIME::MoveHome
static func MoveHome() -> void:
	ms_curpos = 0


## PythonIME.cpp:36 CPythonIME::MoveEnd
static func MoveEnd() -> void:
	ms_curpos = ms_lastpos


## PythonIME.cpp:41 CPythonIME::SetCursorPosition -> CIME::SetCurPos (IME.cpp:838)
static func SetCursorPosition(iPosition: int) -> void:
	if iPosition < 0 or iPosition > ms_lastpos:
		ms_curpos = ms_lastpos
	else:
		ms_curpos = mini(ms_lastpos, _GetTextTagInternalPosFromRenderPos(ms_lastpos, iPosition))


## PythonIME.cpp:46 CPythonIME::Delete -> CIME::DelCurPos (IME.cpp:853)
static func Delete() -> void:
	if ms_curpos < ms_lastpos:
		var eraseCount := _FindColorTagEndPosition(ms_curpos, ms_lastpos - ms_curpos) + 1
		m_wText = m_wText.substr(0, ms_curpos) + m_wText.substr(ms_curpos + eraseCount)
		ms_lastpos -= eraseCount
		ms_curpos = mini(ms_lastpos, ms_curpos)


## PythonIMEModule.cpp:233 imeEnablePaste -> CIME::EnablePaste (IME.cpp:642)
static func EnablePaste(iFlag: int) -> void:
	m_bEnablePaste = iFlag != 0


## PythonIMEModule.cpp:227 -> CIME::PasteTextFromClipBoard (IME.cpp:647): the system clipboard.
static func PasteTextFromClipBoard() -> void:
	if not m_bEnablePaste:
		return
	var strClipboard := DisplayServer.clipboard_get()
	if strClipboard.is_empty():
		return
	_InsertString(strClipboard.substr(0, IMESTR_MAXLEN))
	_OnUpdate()


## PythonIMEModule.cpp:242 imePasteString -> CIME::PasteString (IME.cpp:864)
static func PasteString(szText: String) -> void:
	_InsertString(szText.substr(0, IMESTR_MAXLEN))
	_OnUpdate()


## PythonIMEModule.cpp:251 imePasteBackspace: WMChar(VK_BACK)
static func PasteBackspace() -> void:
	WMChar(0x08)


## PythonIMEModule.cpp:257 imePasteReturn: WMChar(VK_RETURN)
static func PasteReturn() -> void:
	WMChar(0x0D)


## IME.cpp:2345 CIME::WMChar: one WM_CHAR, the character's code in the input code page's
## Unicode form. The application port calls it for each typed character.
static func WMChar(c: int) -> void:
	if c == 8:
		if not ms_bCaptureInput:
			return
		if ms_curpos > 0:
			MoveLeft()
			Delete()
		_OnUpdate()
		return
	if _OnWM_CHAR(c):
		return
	if not ms_bCaptureInput:
		return
	_OnChar(c)
	if c == 0x7C: # L'|'
		_OnChar(c)
	_OnUpdate()


## PythonIME.cpp:69 CPythonIME::OnWM_CHAR
static func _OnWM_CHAR(c: int) -> bool:
	match c & 0xff:
		0x0D: # VK_RETURN
			if ms_pEvent != null:
				ms_pEvent.RunIMEReturnEvent()
			return true
		0x09: # VK_TAB
			if not ms_bCaptureInput:
				return false
			if ms_pEvent != null:
				ms_pEvent.RunIMETabEvent()
			return true
		0x1B: # VK_ESCAPE; OnEscape's event is commented out in the original
			if not ms_bCaptureInput:
				return false
			return true
	return false


## PythonIME.cpp:52 CPythonIME::OnUpdate
static func _OnUpdate() -> void:
	if ms_pEvent != null:
		ms_pEvent.RunIMEUpdate()


## IME.cpp:890 CIME::OnChar
static func _OnChar(c: int) -> void:
	if m_bInputMode == MODE_NUMBER:
		if not _iswdigit(c):
			return
	if m_bInputMode == MODE_CURRENCY:
		if not _iswdigit(c) and c != 0x6B and c != 0x4B:
			return
		if c == 0x6B:
			c = 0x4B
		var strCurrentText := GetText()
		if _iswdigit(c):
			if ms_curpos and not _iswdigit(strCurrentText.unicode_at(ms_curpos - 1)):
				return
		else:
			# `strCurrentText[ms_curpos + 1]` reads one past the cursor (and past the end when
			# the cursor is last but one; std::string gives its NUL there). Kept as written.
			if ms_curpos < strCurrentText.length() and ms_curpos + 1 < strCurrentText.length():
				return
	if c == 0x16:
		return
	if (c >= 0x00 and c <= 0x1f) or c == 0x7f:
		return
	_InsertString(String.chr(c))


## IME.cpp:876 CIME::InsertString
static func _InsertString(wString: String) -> void:
	if _IsMax(wString):
		return
	m_wText = m_wText.substr(0, ms_curpos) + wString + m_wText.substr(ms_curpos, ms_lastpos - ms_curpos)
	ms_curpos += wString.length()
	ms_lastpos += wString.length()


## IME.cpp:1292 CIME::IsMax. The byte lengths are the output code page's: one byte a
## character for the single-byte code page 1250.
static func _IsMax(wInput: String) -> bool:
	var length := wInput.length()
	if ms_lastpos + length > IMESTR_MAXLEN:
		return true
	var textLen := ms_lastpos
	var inputLen := length
	if textLen + inputLen > m_max:
		return true
	if m_bInputMode == MODE_CURRENCY:
		# The original adds the 'K' widths to locals it never reads again; nothing follows.
		return false
	elif m_userMax != 0 and m_max != m_userMax:
		var s := _GetTextTagOutputString(m_wText.substr(0, ms_lastpos))
		var inp := _GetTextTagOutputString(wInput)
		return s.length() + inp.length() > m_userMax
	return false


static func _iswdigit(c: int) -> bool:
	return c >= 0x30 and c <= 0x39


## GrpTextInstance.cpp:109 FindToken: the index of the first `@NNNN` with more characters after
## it, or the length.
static func _FindToken(s: String) -> int:
	var i := 0
	while i < s.length():
		i = s.find("@", i)
		if i < 0:
			return s.length()
		if s.length() - i > 5 and s.substr(i + 1, 4).is_valid_int() and not s.substr(i + 1, 4).contains("-") and not s.substr(i + 1, 4).contains("+"):
			return i
		i += 1
	return s.length()


## TextTag.cpp:4 GetTextTag on m_wText-like text `src` from `i`: [tag, tagLen].
## 0 plain, 1 color, 2 tag (`||`), 3 restore, 4 hyperlink start, 5 end, 6 emoji start, 7 end.
static func _GetTextTag(src: String, i: int, maxLen: int) -> Array:
	if maxLen < 2 or src[i] != "|":
		return [0, 1]
	var cur := src[i + 1]
	if cur == "c":
		if maxLen < 10:
			return [0, 1]
		return [1, 10]
	match cur:
		"|": return [2, 2]
		"r": return [3, 2]
		"H": return [4, 2]
		"h": return [5, 2]
		"E": return [6, 2]
		"e": return [7, 2]
	return [0, 1]


## TextTag.cpp:55 GetTextTagOutputString
static func _GetTextTagOutputString(src: String) -> String:
	var dst := ""
	var hyperlinkStep := 0
	var i := 0
	while i < src.length():
		var t := _GetTextTag(src, i, src.length() - i)
		var tag: int = t[0]
		if tag == 0 or tag == 2:
			if hyperlinkStep == 0:
				dst += src[i]
		elif tag == 4 or tag == 6:
			hyperlinkStep = 1
		elif tag == 5 or tag == 7:
			hyperlinkStep = 0
		i += t[1]
	return dst


## TextTag.cpp:86 GetTextTagInternalPosFromRenderPos over m_wText[0:src_len]
static func _GetTextTagInternalPosFromRenderPos(src_len: int, offset: int) -> int:
	var output_len := 0
	var hyperlinkStep := 0
	var color_tag := false
	var internal_offset := 0
	var i := 0
	while i < src_len:
		var t := _GetTextTag(m_wText, i, src_len - i)
		var tag: int = t[0]
		if tag == 1:
			color_tag = true
			internal_offset = i
		elif tag == 3:
			color_tag = false
		elif tag == 0 or tag == 2:
			if hyperlinkStep == 0:
				if not color_tag:
					internal_offset = i
				if offset <= output_len:
					return internal_offset
				output_len += 1
		elif tag == 4 or tag == 6:
			hyperlinkStep = 1
		elif tag == 5 or tag == 7:
			hyperlinkStep = 0
		i += t[1]
	return internal_offset


## TextTag.cpp:171 FindColorTagStartPosition, `src` = m_wText[at], looking backwards; the
## code page is not Arabic, so the tags are `|c` and `|r`.
static func _FindColorTagStartPosition(at: int, src_len: int) -> int:
	if src_len < 2:
		return 0
	var cur := at
	if _ch(cur) == "r" and _ch(cur - 1) == "|":
		var length := src_len
		if length >= 2 and _ch(cur - 2) == "|":
			return 1
		cur -= 2
		length -= 2
		while length > 1:
			if _ch(cur) == "c" and _ch(cur - 1) == "|":
				return (at - cur) + 1
			cur -= 1
			length -= 1
		return src_len
	elif _ch(cur) == "|" and _ch(cur - 1) == "|":
		return 1
	return 0


## TextTag.cpp:216 FindColorTagEndPosition, `src` = m_wText[at]
static func _FindColorTagEndPosition(at: int, src_len: int) -> int:
	if src_len >= 4 and _ch(at) == "|" and _ch(at + 1) == "c":
		var left := src_len - 2
		var cur := at + 2
		while left > 1:
			if _ch(cur) == "|" and _ch(cur + 1) == "r":
				return (cur - at) + 1
			left -= 1
			cur += 1
	elif src_len >= 2 and _ch(at) == "|" and _ch(at + 1) == "|":
		return 1
	return 0


## m_wText[i], or "" outside it (the original reads the zeroed static buffer there).
static func _ch(i: int) -> String:
	if i < 0 or i >= m_wText.length():
		return ""
	return m_wText[i]
