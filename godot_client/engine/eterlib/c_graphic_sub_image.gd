# EterLib/GrpSubImage.cpp: CGraphicSubImage, a .sub file naming a rectangle of another image.
class_name CGraphicSubImage
extends CGraphicImage

# GrpSubImage.cpp:7
static var m_SearchPath: String = "D:/Ymir Work/UI/"

var m_roImage: CGraphicImage = null


# GrpSubImage.cpp:15 CGraphicSubImage::CGraphicSubImage
func _init(c_szFileName: String = "") -> void:
	super(c_szFileName)


# GrpSubImage.cpp:15 CGraphicSubImage::Type
static func Type() -> int:
	return StringToType("CGraphicSubImage")


# GrpSubImage.cpp:24 CGraphicSubImage::CreateDeviceObjects
func CreateDeviceObjects() -> bool:
	m_imageTexture.CreateFromTexturePointer(m_roImage.GetTexturePointer())
	return true


# GrpSubImage.cpp:30 CGraphicSubImage::SetImagePointer (m_roImage is a CRef: it references)
func SetImagePointer(pImage: CGraphicImage) -> void:
	var pOld := m_roImage
	m_roImage = pImage
	if m_roImage:
		m_roImage.AddReference()
	if pOld:
		pOld.Release()
	CreateDeviceObjects()


# GrpSubImage.cpp:36 CGraphicSubImage::SetImageFileName. Defect fix (ADR-0008): legacy calls
# IsType on the pointer GetResourcePointer returns without checking it, and that pointer is NULL
# for an image name with an unsupported extension, which crashed the client; here it answers false.
func SetImageFileName(c_szFileName: String) -> bool:
	var pResource: CResource = CResourceManager.Instance().GetResourcePointer(c_szFileName)
	if pResource == null:
		return false
	if not pResource.IsType(CGraphicImage.Type()):
		return false
	SetImagePointer(pResource as CGraphicImage)
	return true


# GrpSubImage.cpp:47 CGraphicSubImage::SetRectPosition
func SetRectPosition(left: int, top: int, right: int, bottom: int) -> void:
	m_rect = Rect2i(left, top, right - left, bottom - top)


# GrpSubImage.cpp:55 CGraphicSubImage::SetRectReference
func SetRectReference(c_rRect: Rect2i) -> void:
	m_rect = c_rRect


# GrpSubImage.cpp:60 CGraphicSubImage::SetSearchPath
static func SetSearchPath(c_szFileName: String) -> void:
	m_SearchPath = c_szFileName.left(255)


# EterBase/FileLoader.cpp:146 CMemoryTextFileLoader::Bind: lines end at \r or \n, and a pair of
# them ends one line.
static func _Bind(data: PackedByteArray) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := PackedByteArray()
	var pos := 0
	var bufSize := data.size()
	while pos < bufSize:
		var c := data[pos]
		pos += 1
		if c == 0x0a or c == 0x0d:
			if pos < bufSize and (data[pos] == 0x0a or data[pos] == 0x0d):
				pos += 1
			lines.append(line.get_string_from_ascii())
			line = PackedByteArray()
		else:
			line.append(c)
	lines.append(line.get_string_from_ascii())
	return lines


# EterBase/FileLoader.cpp:83 CMemoryTextFileLoader::SplitLine with the delimiters " \t".
# Returns null where the original returns false.
static func _SplitLine(c_rstLine: String) -> Variant:
	var tokens := PackedStringArray()
	var basePos := 0
	var n := c_rstLine.length()
	while true:
		var beginPos := basePos
		while beginPos < n and (c_rstLine[beginPos] == " " or c_rstLine[beginPos] == "\t"):
			beginPos += 1
		if beginPos >= n:
			return null
		var endPos := 0
		if c_rstLine[beginPos] == "\"":
			beginPos += 1
			endPos = c_rstLine.find("\"", beginPos)
			if endPos < 0:
				return null
			basePos = endPos + 1
		else:
			endPos = beginPos
			while endPos < n and c_rstLine[endPos] != " " and c_rstLine[endPos] != "\t":
				endPos += 1
			basePos = endPos
		tokens.append(c_rstLine.substr(beginPos, endPos - beginPos))
		var rest := basePos
		while rest < n and (c_rstLine[rest] == " " or c_rstLine[rest] == "\t"):
			rest += 1
		if rest >= n:
			break
		if basePos >= n:
			break
	return tokens


# GrpSubImage.cpp:65 CGraphicSubImage::OnLoad
func OnLoad(_iSize: int, c_pvBuf: Variant) -> bool:
	if c_pvBuf == null:
		return false
	var stTokenMap := {}
	for line in _Bind(c_pvBuf):
		var stTokenVector: Variant = _SplitLine(line)
		if stTokenVector == null:
			continue
		if (stTokenVector as PackedStringArray).size() != 2:
			return false
		stTokenMap[(stTokenVector[0] as String).to_lower()] = (stTokenVector[1] as String).to_lower()
	var c_rstTitle: String = stTokenMap.get("title", "")
	var c_rstVersion: String = stTokenMap.get("version", "")
	var c_rstImage: String = stTokenMap.get("image", "")
	if c_rstTitle != "subimage":
		return false
	var szFileName := ""
	if "2.0" == c_rstVersion:
		var c_rstSubFileName := GetFileNameString()
		var nPos := c_rstSubFileName.rfind("\\")
		if nPos >= 0:
			szFileName = c_rstSubFileName.substr(0, nPos + 1) + c_rstImage
		else:
			szFileName = c_rstImage
	else:
		szFileName = (m_SearchPath + c_rstImage).left(255)
	SetImageFileName(szFileName)
	SetRectPosition(_atoi(stTokenMap.get("left", "")), _atoi(stTokenMap.get("top", "")),
			_atoi(stTokenMap.get("right", "")), _atoi(stTokenMap.get("bottom", "")))
	return true


# CRT atoi: leading blanks, an optional sign, then digits up to the first non-digit.
static func _atoi(s: String) -> int:
	var i := 0
	while i < s.length() and (s[i] == " " or s[i] == "\t"):
		i += 1
	var sign := 1
	if i < s.length() and (s[i] == "-" or s[i] == "+"):
		if s[i] == "-":
			sign = -1
		i += 1
	var v := 0
	while i < s.length() and s.unicode_at(i) >= 48 and s.unicode_at(i) <= 57:
		v = v * 10 + s.unicode_at(i) - 48
		i += 1
	return sign * v


# GrpSubImage.cpp:131 CGraphicSubImage::OnClear
func OnClear() -> void:
	if m_roImage:
		m_roImage.Release()
	m_roImage = null
	m_rect = Rect2i()


# GrpSubImage.cpp:137 CGraphicSubImage::OnIsEmpty
func OnIsEmpty() -> bool:
	if m_roImage != null:
		if not m_roImage.IsEmpty():
			return false
	return true


# GrpSubImage.cpp:146 CGraphicSubImage::OnIsType
func OnIsType(type: int) -> bool:
	if CGraphicSubImage.Type() == type:
		return true
	return super.OnIsType(type)
