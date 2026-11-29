## Port of CGuildMarkManager (client/source/UserInterface/MarkManager.h & .cpp).
## Maps guild_id -> mark_id, manages CGuildMarkImage instances by imgIdx,
## persists/loads mark images and index tables, and stores guild symbols.
class_name CGuildMarkManager
extends RefCounted

# MarkManager.h:11
const MAX_IMAGE_COUNT := 5
const INVALID_MARK_ID := 0xFFFFFFFF

static var _instance: CGuildMarkManager = null

var m_mapIdx_Image: Dictionary = {}  # imgIdx (int) -> CGuildMarkImage
var m_mapGID_MarkID: Dictionary = {} # guildID (int) -> markID (int)
var m_setFreeMarkID: Dictionary = {} # markID (int) -> true
var m_pathPrefix: String = "0"
var m_baseDir: String = "user://mark"
var m_mapSymbol: Dictionary = {}     # guildID (int) -> { "crc": int, "raw": PackedByteArray }


static func Instance() -> CGuildMarkManager:
	if _instance == null:
		_instance = CGuildMarkManager.new()
	return _instance


# MarkManager.cpp:24 CGuildMarkManager::CGuildMarkManager
func _init() -> void:
	_reset_free_ids()


func _reset_free_ids() -> void:
	m_setFreeMarkID.clear()
	for i in range(MAX_IMAGE_COUNT * CGuildMarkImage.MARK_TOTAL_COUNT):
		m_setFreeMarkID[i] = true


func Clear() -> void:
	for img_v in m_mapIdx_Image.values():
		if img_v is CGuildMarkImage:
			(img_v as CGuildMarkImage).Destroy()
	m_mapIdx_Image.clear()
	m_mapGID_MarkID.clear()
	m_mapSymbol.clear()
	_reset_free_ids()


func SetBaseDir(dir_path: String) -> void:
	m_baseDir = dir_path.trim_suffix("/")


# MarkManager.cpp:51 CGuildMarkManager::SetMarkPathPrefix
func SetMarkPathPrefix(prefix: String) -> void:
	m_pathPrefix = prefix


func GetMarkPathPrefix() -> String:
	return m_pathPrefix


# MarkManager.cpp:41 CGuildMarkManager::GetMarkImageFilename
func GetMarkImageFilename(imgIdx: int) -> String:
	if imgIdx < 0 or imgIdx >= MAX_IMAGE_COUNT:
		return ""
	return "%s/%s_%d.tga" % [m_baseDir, m_pathPrefix, imgIdx]


func GetMarkImageRelFilename(imgIdx: int) -> String:
	if imgIdx < 0 or imgIdx >= MAX_IMAGE_COUNT:
		return ""
	return "mark/%s_%d.tga" % [m_pathPrefix, imgIdx]


## Returns atlas index and pixel rectangle for a given markID.
func GetMarkPosition(markID: int) -> Dictionary:
	if markID < 0 or markID >= MAX_IMAGE_COUNT * CGuildMarkImage.MARK_TOTAL_COUNT:
		return {}
	@warning_ignore("integer_division")
	var img_idx: int = markID / CGuildMarkImage.MARK_TOTAL_COUNT
	var pos_mark: int = markID % CGuildMarkImage.MARK_TOTAL_COUNT
	var col: int = pos_mark % CGuildMarkImage.MARK_COL_COUNT
	@warning_ignore("integer_division")
	var row: int = pos_mark / CGuildMarkImage.MARK_COL_COUNT
	return {
		"img_idx": img_idx,
		"pos_mark": pos_mark,
		"col": col,
		"row": row,
		"x": col * CGuildMarkImage.MARK_WIDTH,
		"y": row * CGuildMarkImage.MARK_HEIGHT,
		"width": CGuildMarkImage.MARK_WIDTH,
		"height": CGuildMarkImage.MARK_HEIGHT,
	}


# MarkManager.cpp:57 CGuildMarkManager::LoadMarkIndex
func LoadMarkIndex() -> bool:
	var idx_path: String = "%s/%s_index" % [m_baseDir, m_pathPrefix]
	if not FileAccess.file_exists(idx_path):
		return false
	var txt: String = FileAccess.get_file_as_string(idx_path)
	for raw_line in txt.split("\n"):
		var line: String = raw_line.strip_edges()
		if line.is_empty():
			continue
		var parts: PackedStringArray = line.replace("\t", " ").split(" ", false)
		if parts.size() >= 2:
			AddMarkIDByGuildID(int(parts[0]), int(parts[1]))
	LoadMarkImages()
	return true


# MarkManager.cpp:82 CGuildMarkManager::SaveMarkIndex
func SaveMarkIndex() -> bool:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(m_baseDir))
	var idx_path: String = "%s/%s_index" % [m_baseDir, m_pathPrefix]
	var f: FileAccess = FileAccess.open(idx_path, FileAccess.WRITE)
	if f == null:
		push_error("CGuildMarkManager::SaveMarkIndex: cannot open %s" % idx_path)
		return false
	var keys: Array = m_mapGID_MarkID.keys()
	keys.sort()
	for gid_v in keys:
		var gid: int = int(gid_v)
		f.store_line("%d %d" % [gid, int(m_mapGID_MarkID[gid])])
	f.close()
	return true


# MarkManager.cpp:102 CGuildMarkManager::LoadMarkImages
func LoadMarkImages() -> void:
	var exists: Array[bool] = []
	exists.resize(MAX_IMAGE_COUNT)
	exists.fill(false)
	for mark_v in m_mapGID_MarkID.values():
		var markID: int = int(mark_v)
		if markID >= 0 and markID < MAX_IMAGE_COUNT * CGuildMarkImage.MARK_TOTAL_COUNT:
			@warning_ignore("integer_division")
			var idx: int = markID / CGuildMarkImage.MARK_TOTAL_COUNT
			exists[idx] = true
	for i in range(MAX_IMAGE_COUNT):
		if exists[i]:
			__GetImage(i)


# MarkManager.cpp:122 CGuildMarkManager::SaveMarkImage
func SaveMarkImage(imgIdx: int) -> bool:
	var path: String = GetMarkImageFilename(imgIdx)
	if path.is_empty():
		return false
	var img: CGuildMarkImage = __GetImage(imgIdx)
	if img == null:
		return false
	return img.Save(path)


# MarkManager.cpp:131 CGuildMarkManager::__GetImage
func __GetImage(imgIdx: int) -> CGuildMarkImage:
	if imgIdx < 0 or imgIdx >= MAX_IMAGE_COUNT:
		return null
	if m_mapIdx_Image.has(imgIdx):
		return m_mapIdx_Image[imgIdx] as CGuildMarkImage
	var imagePath: String = GetMarkImageFilename(imgIdx)
	if imagePath.is_empty():
		return null
	var pkImage := CGuildMarkImage.new()
	m_mapIdx_Image[imgIdx] = pkImage
	if FileAccess.file_exists(imagePath):
		pkImage.Load(imagePath)
	else:
		pkImage.BuildAllBlocks()
	return pkImage


func GetImage(imgIdx: int) -> CGuildMarkImage:
	return __GetImage(imgIdx)


# MarkManager.cpp:153 CGuildMarkManager::AddMarkIDByGuildID
func AddMarkIDByGuildID(guildID: int, markID: int) -> bool:
	if markID < 0 or markID >= MAX_IMAGE_COUNT * CGuildMarkImage.MARK_TOTAL_COUNT:
		return false
	m_mapGID_MarkID[guildID] = markID
	m_setFreeMarkID.erase(markID)
	return true


# MarkManager.cpp:165 CGuildMarkManager::GetMarkID
func GetMarkID(guildID: int) -> int:
	if not m_mapGID_MarkID.has(guildID):
		return INVALID_MARK_ID
	return int(m_mapGID_MarkID[guildID])


# MarkManager.cpp:175 CGuildMarkManager::__AllocMarkID
func __AllocMarkID(guildID: int) -> int:
	if m_setFreeMarkID.is_empty():
		return INVALID_MARK_ID
	var free_keys: Array = m_setFreeMarkID.keys()
	free_keys.sort()
	var markID: int = int(free_keys[0])
	@warning_ignore("integer_division")
	var imgIdx: int = markID / CGuildMarkImage.MARK_TOTAL_COUNT
	var pkImage: CGuildMarkImage = __GetImage(imgIdx)
	if pkImage != null and AddMarkIDByGuildID(guildID, markID):
		return markID
	return INVALID_MARK_ID


# MarkManager.cpp:193 CGuildMarkManager::GetMarkImageCount
func GetMarkImageCount() -> int:
	return m_mapIdx_Image.size()


# MarkManager.cpp:198 CGuildMarkManager::GetMarkCount
func GetMarkCount() -> int:
	return m_mapGID_MarkID.size()


# MarkManager.cpp:203 CGuildMarkManager::CopyMarkIdx
func CopyMarkIdx() -> PackedByteArray:
	var keys: Array = m_mapGID_MarkID.keys()
	keys.sort()
	var out := PackedByteArray()
	out.resize(keys.size() * 4)
	for i in range(keys.size()):
		var gid: int = int(keys[i])
		var mid: int = int(m_mapGID_MarkID[gid])
		out.encode_u16(i * 4, gid & 0xFFFF)
		out.encode_u16(i * 4 + 2, mid & 0xFFFF)
	return out


# MarkManager.cpp:216 CGuildMarkManager::SaveMark
func SaveMark(guildID: int, pbMarkImage: PackedByteArray) -> int:
	var idMark: int = GetMarkID(guildID)
	if idMark == INVALID_MARK_ID:
		idMark = __AllocMarkID(guildID)
		if idMark == INVALID_MARK_ID:
			return INVALID_MARK_ID
	@warning_ignore("integer_division")
	var imgIdx: int = idMark / CGuildMarkImage.MARK_TOTAL_COUNT
	var posMark: int = idMark % CGuildMarkImage.MARK_TOTAL_COUNT
	var pkImage: CGuildMarkImage = __GetImage(imgIdx)
	if pkImage != null:
		pkImage.SaveMark(posMark, pbMarkImage)
	return idMark


# MarkManager.cpp:249 CGuildMarkManager::DeleteMark
func DeleteMark(guildID: int) -> void:
	if not m_mapGID_MarkID.has(guildID):
		return
	var markID: int = int(m_mapGID_MarkID[guildID])
	@warning_ignore("integer_division")
	var imgIdx: int = markID / CGuildMarkImage.MARK_TOTAL_COUNT
	var pkImage: CGuildMarkImage = __GetImage(imgIdx)
	if pkImage != null:
		pkImage.DeleteMark(markID % CGuildMarkImage.MARK_TOTAL_COUNT)
	m_mapGID_MarkID.erase(guildID)
	m_setFreeMarkID[markID] = true


# MarkManager.cpp:268 CGuildMarkManager::GetDiffBlocks
func GetDiffBlocks(imgIdx: int, crcList: Array) -> Dictionary:
	if not m_mapIdx_Image.has(imgIdx):
		return {}
	var p: CGuildMarkImage = __GetImage(imgIdx)
	if p == null:
		return {}
	return p.GetDiffBlocks(crcList)


# MarkManager.cpp:287 CGuildMarkManager::SaveBlockFromCompressedData
func SaveBlockFromCompressedData(imgIdx: int, posBlock: int, pbBlock: PackedByteArray, dwSize: int = -1) -> bool:
	var pkImage: CGuildMarkImage = __GetImage(imgIdx)
	if pkImage != null:
		return pkImage.SaveBlockFromCompressedData(posBlock, pbBlock, dwSize)
	return false


# MarkManager.cpp:299 CGuildMarkManager::GetBlockCRCList
func GetBlockCRCList(imgIdx: int) -> Array:
	if not m_mapIdx_Image.has(imgIdx):
		return []
	var p: CGuildMarkImage = __GetImage(imgIdx)
	if p == null:
		return []
	return p.GetBlockCRCList()


# --- Guild Symbols (MarkManager.cpp:320-398) ---

# MarkManager.cpp:320 CGuildMarkManager::GetGuildSymbol
func GetGuildSymbol(guildID: int) -> Dictionary:
	return m_mapSymbol.get(guildID, {})


# MarkManager.cpp:330 CGuildMarkManager::LoadSymbol
func LoadSymbol(filename: String) -> bool:
	if not FileAccess.file_exists(filename):
		return true
	var f: FileAccess = FileAccess.open(filename, FileAccess.READ)
	if f == null:
		return false
	if f.get_length() < 4:
		f.close()
		return true
	var symbolCount: int = f.get_32()
	for _i in range(symbolCount):
		if f.get_position() + 8 > f.get_length():
			break
		var gid: int = f.get_32()
		var dwSize: int = f.get_32()
		var raw: PackedByteArray = f.get_buffer(dwSize)
		m_mapSymbol[gid] = {
			"crc": CGuildMarkImage.CalcCRC32(raw),
			"raw": raw,
		}
	f.close()
	return true


# MarkManager.cpp:357 CGuildMarkManager::SaveSymbol
func SaveSymbol(filename: String) -> bool:
	var dir_path: String = filename.get_base_dir()
	if not dir_path.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path))
	var f: FileAccess = FileAccess.open(filename, FileAccess.WRITE)
	if f == null:
		return false
	f.store_32(m_mapSymbol.size())
	var keys: Array = m_mapSymbol.keys()
	keys.sort()
	for gid_v in keys:
		var gid: int = int(gid_v)
		var entry: Dictionary = m_mapSymbol[gid]
		var raw: PackedByteArray = entry.get("raw", PackedByteArray())
		f.store_32(gid)
		f.store_32(raw.size())
		f.store_buffer(raw)
	f.close()
	return true


# MarkManager.cpp:381 CGuildMarkManager::UploadSymbol
func UploadSymbol(guildID: int, pbyData: PackedByteArray) -> void:
	m_mapSymbol[guildID] = {
		"crc": CGuildMarkImage.CalcCRC32(pbyData),
		"raw": pbyData.duplicate(),
	}
