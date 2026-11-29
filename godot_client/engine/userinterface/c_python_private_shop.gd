# Port of the decoration part of CPythonPrivateShop
# (`client/source/UserInterface/PythonPrivateShopManager.cpp:531-603`, `PythonPrivateShop.h:137-163`,
# under ENABLE_PREMIUM_PRIVATE_SHOP). The rest of the private shop is not ported here.
class_name CPythonPrivateShop
extends RefCounted

# PythonPrivateShop.h:137 EDeco
const DECO_TYPE_APPEARANCE := 1
const DECO_TYPE_TITLE := 2
const APPEARANCE_TOKEN_NAME := 1
const APPEARANCE_TOKEN_VNUM := 2
const APPEARANCE_MAX_TOKEN := 3
const TITLE_TOKEN_NAME := 1
const TITLE_TOKEN_PATH := 2
const TITLE_TOKEN_TEXTCOLOR := 3
const TITLE_MAX_TOKEN := 4

static var _instance: CPythonPrivateShop

# [{stName, dwVnum}] and [{stName, stPath, stTextColor}]
var m_vec_appearanceDeco: Array = []
var m_vec_titleDeco: Array = []


static func Instance() -> CPythonPrivateShop:
	if _instance == null:
		_instance = CPythonPrivateShop.new()
	return _instance


# FileLoader.cpp:146 CMemoryTextFileLoader::Bind: lines end at "\n" or "\r", and a pair of them
# ("\r\n", "\n\r", "\n\n" or "\r\r") ends one line.
static func _BindLines(buf: PackedByteArray) -> Array[PackedByteArray]:
	var lines: Array[PackedByteArray] = []
	var line := PackedByteArray()
	var pos := 0
	while pos < buf.size():
		var c := buf[pos]
		pos += 1
		if c == 0x0A or c == 0x0D:
			if pos < buf.size() and (buf[pos] == 0x0A or buf[pos] == 0x0D):
				pos += 1
			lines.append(line)
			line = PackedByteArray()
		else:
			line.append(c)
	lines.append(line)
	return lines


# FileLoader.cpp:13 CMemoryTextFileLoader::SplitLineByTab: false for an empty line.
static func _SplitLineByTab(line: PackedByteArray) -> PackedStringArray:
	var tokens := PackedStringArray()
	if line.is_empty():
		return tokens
	for token in line.get_string_from_ascii().split("\t"):
		tokens.append(token)
	return tokens


# PythonPrivateShopManager.cpp:531 CPythonPrivateShop::LoadDecoration. Read through the VFS
# autoload (CEterPackManager::Get).
func LoadDecoration(c_szFilePath: String) -> bool:
	var vfs: Object = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("VFS")
	if vfs == null or not vfs.file_exists(c_szFilePath):
		print("CPythonPrivateShop::LoadDecoration(c_szFileName=%s) - Load Error" % c_szFilePath)
		return false

	m_vec_appearanceDeco.clear()
	m_vec_titleDeco.clear()

	var lines := _BindLines(vfs.read_bytes(c_szFilePath))
	for i in lines.size():
		var kTokenVector := _SplitLineByTab(lines[i])
		if kTokenVector.is_empty():
			continue

		# `BYTE bDecoType = atoi(...)`
		var bDecoType := kTokenVector[0].to_int() & 0xFF

		if bDecoType == DECO_TYPE_APPEARANCE:
			if kTokenVector.size() < APPEARANCE_MAX_TOKEN:
				print("CPythonPrivateShop::LoadDecoration(%s) - StrangeLine in %d" % [c_szFilePath, i])
				continue
			m_vec_appearanceDeco.append({"stName": kTokenVector[APPEARANCE_TOKEN_NAME],
				"dwVnum": kTokenVector[APPEARANCE_TOKEN_VNUM].to_int()})
		elif bDecoType == DECO_TYPE_TITLE:
			if kTokenVector.size() < TITLE_MAX_TOKEN:
				print("CPythonPrivateShop::LoadDecoration(%s) - StrangeLine in %d" % [c_szFilePath, i])
				continue
			m_vec_titleDeco.append({"stName": kTokenVector[TITLE_TOKEN_NAME],
				"stPath": kTokenVector[TITLE_TOKEN_PATH],
				"stTextColor": kTokenVector[TITLE_TOKEN_TEXTCOLOR]})

	return true


# PythonPrivateShop.h:262
func GetAppearanceDecoMaxCount() -> int:
	return m_vec_appearanceDeco.size()


# PythonPrivateShop.h:263
func GetTitleDecoMaxCount() -> int:
	return m_vec_titleDeco.size()


# PythonPrivateShopManager.cpp:587 GetAppearanceDeco: the entry, or null past the end.
func GetAppearanceDeco(index: int) -> Variant:
	if index < 0 or index >= m_vec_appearanceDeco.size():
		return null
	return m_vec_appearanceDeco[index]


# PythonPrivateShopManager.cpp:596 GetTitleDeco: the entry, or null past the end. The index is a
# size_t, so a negative one is past the end too.
func GetTitleDeco(index: int) -> Variant:
	if index < 0 or index >= m_vec_titleDeco.size():
		return null
	return m_vec_titleDeco[index]
