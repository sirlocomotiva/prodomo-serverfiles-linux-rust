# EterLib/GrpText.cpp: CGraphicText, the font resource. Its file name is the font:
# "face.fnt" is the face at 12, "face:18.fnt" at 18, "face:14i.fnt" italic, "face:14b.fnt" bold.
# No file is read (the .fnt does not exist; CResource::Load calls OnLoad with no data).
class_name CGraphicText
extends CResource

var m_fontTexture: CGraphicFontTexture = CGraphicFontTexture.new()


# GrpText.cpp:5 CGraphicText::CGraphicText
func _init(c_szFileName: String = "") -> void:
	super(c_szFileName)


# GrpText.cpp:13 CGraphicText::CreateDeviceObjects
func CreateDeviceObjects() -> bool:
	return m_fontTexture.CreateDeviceObjects()


# GrpText.cpp:18 CGraphicText::DestroyDeviceObjects
func DestroyDeviceObjects() -> void:
	m_fontTexture.DestroyDeviceObjects()


# GrpText.cpp:23 CGraphicText::GetFontTexturePointer
func GetFontTexturePointer() -> CGraphicFontTexture:
	return m_fontTexture


# GrpText.cpp:28 CGraphicText::Type
static func Type() -> int:
	return StringToType("CGraphicText")


# GrpText.cpp:34 CGraphicText::OnLoad. The original copies the name with strncpy into a static
# buffer and never terminates it, so a shorter face name after a longer one keeps the longer
# one's tail ("arial" after "tahoma" reads "arialt"); the port takes the name alone (Defect).
func OnLoad(_iSize: int, _c_pvBuf: Variant) -> bool:
	var strName := ""
	var size := 12
	var bItalic := false
	var bBold := false
	var fileName := GetFileName()
	var colon := fileName.rfind(":")
	if colon >= 0:
		strName = fileName.substr(0, mini(31, colon))
		var p := colon + 1
		var num := ""
		while p < fileName.length() and num.length() < 7 and fileName[p] >= "0" and fileName[p] <= "9":
			num += fileName[p]
			p += 1
		var tail := fileName[p] if p < fileName.length() else ""
		if tail == "i":
			bItalic = true
		if tail == "b":
			bBold = true
		size = num.to_int()
	else:
		var dot := fileName.rfind(".")
		if dot < 0:
			push_error("CGraphicText::OnLoadFromFile there is no extension (ie: .fnt)")
			strName = ""
		else:
			strName = fileName.substr(0, mini(31, dot))
		size = 12
	if not m_fontTexture.Create(strName, size, bItalic, bBold):
		return false
	return true


# GrpText.cpp:91 CGraphicText::OnClear
func OnClear() -> void:
	m_fontTexture.Destroy()


# GrpText.cpp:96 CGraphicText::OnIsEmpty
func OnIsEmpty() -> bool:
	return m_fontTexture.IsEmpty()


# GrpText.cpp:101 CGraphicText::OnIsType
func OnIsType(type: int) -> bool:
	if CGraphicText.Type() == type:
		return true
	return super.OnIsType(type)
