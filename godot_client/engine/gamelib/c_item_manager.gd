# GameLib/ItemManager.cpp: CItemManager, the item proto and the client's item files, keyed by
# vnum, with the "selected" item the item module's functions read.
#
# The converted assets hold the proto as JSON (`VFS.load_item_proto`) where the original reads
# the MIPX/LZO binary, and item_scale.txt and aura_scale.txt as JSON with their numbers already
# scaled; the loaders read those forms and keep the original's order of operations.
class_name CItemManager
extends RefCounted

# ItemManager.h:10 ITEMDESC_COL_*
const ITEMDESC_COL_VNUM := 0
const ITEMDESC_COL_NAME := 1
const ITEMDESC_COL_DESC := 2
const ITEMDESC_COL_SUMM := 3
const ITEMDESC_COL_NUM := 4

static var _instance: CItemManager = null

var m_ItemMap: Dictionary = {}
var m_vec_ItemRange: Array = []
var m_pSelectedItemData: CItemData = null
# ItemManager.h:88 std::multimap<std::string, CItemData*>: [name, CItemData] pairs, ordered by
# name (byte order) and, for equal names, by insertion.
var m_NameItemMap: Array = []


static func Instance() -> CItemManager:
	if _instance == null:
		_instance = CItemManager.new()
	return _instance


static func _Vfs() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("VFS")


# EterBase/FileLoader.cpp:146 CMemoryTextFileLoader::Bind: lines end at \r or \n, and a pair of
# them ends one line. The converted text assets are UTF-8.
static func _Bind(data: PackedByteArray) -> PackedStringArray:
	var lines := PackedStringArray()
	var start := 0
	var pos := 0
	var bufSize := data.size()
	while pos < bufSize:
		var c := data[pos]
		pos += 1
		if c == 0x0a or c == 0x0d:
			lines.append(data.slice(start, pos - 1).get_string_from_utf8())
			if pos < bufSize and (data[pos] == 0x0a or data[pos] == 0x0d):
				pos += 1
			start = pos
	lines.append(data.slice(start, bufSize).get_string_from_utf8())
	return lines


# EterBase/FileLoader.cpp:83 CMemoryTextFileLoader::SplitLine; null where it returns false.
static func _SplitLine(c_rstLine: String, c_szDelimeter: String = " \t") -> Variant:
	var tokens := PackedStringArray()
	var basePos := 0
	var n := c_rstLine.length()
	while true:
		var beginPos := basePos
		while beginPos < n and c_szDelimeter.contains(c_rstLine[beginPos]):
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
			while endPos < n and not c_szDelimeter.contains(c_rstLine[endPos]):
				endPos += 1
			basePos = endPos
		tokens.append(c_rstLine.substr(beginPos, endPos - beginPos))
		var rest := basePos
		while rest < n and c_szDelimeter.contains(c_rstLine[rest]):
			rest += 1
		if rest >= n or basePos >= n:
			break
	return tokens


# EterBase/FileLoader.cpp:13 CMemoryTextFileLoader::SplitLineByTab; null where it returns false.
static func _SplitLineByTab(c_rstLine: String) -> Variant:
	if c_rstLine.is_empty():
		return null
	var tokens := PackedStringArray()
	var basePos := 0
	while true:
		var beginPos := c_rstLine.find("\t", basePos)
		if beginPos < 0:
			tokens.append(c_rstLine.substr(basePos))
			break
		tokens.append(c_rstLine.substr(basePos, beginPos - basePos))
		basePos = beginPos + 1
		if basePos >= c_rstLine.length():
			break
	return tokens


# atoi: leading blanks, a sign and digits; 0 when none.
static func _atoi(s: String) -> int:
	var t := s.strip_edges(true, false)
	var i := 0
	var neg := false
	if i < t.length() and (t[i] == "-" or t[i] == "+"):
		neg = t[i] == "-"
		i += 1
	var v := 0
	while i < t.length() and t.unicode_at(i) >= 48 and t.unicode_at(i) <= 57:
		v = v * 10 + (t.unicode_at(i) - 48)
		i += 1
	v = -v if neg else v
	# int conversion to 32 bits, as the DWORD or int it is stored in.
	v &= 0xffffffff
	return v - 0x100000000 if v >= 0x80000000 else v


# ItemManager.cpp:15 CItemManager::SelectItemData
func SelectItemData(dwIndex: int) -> bool:
	dwIndex &= 0xffffffff
	var f: CItemData = m_ItemMap.get(dwIndex)
	if f == null:
		for p: CItemData in m_vec_ItemRange:
			var pTable := p.GetTable()
			if pTable["dwVnum"] < dwIndex and dwIndex < pTable["dwVnum"] + pTable["dwVnumRange"]:
				m_pSelectedItemData = p
				return true
		return false
	m_pSelectedItemData = f
	return true


# ItemManager.cpp:42 CItemManager::GetSelectedItemDataPointer
func GetSelectedItemDataPointer() -> CItemData:
	return m_pSelectedItemData


# ItemManager.cpp:47 CItemManager::GetItemDataPointer: the CItemData, or null where the original
# returns FALSE.
func GetItemDataPointer(dwItemID: int) -> CItemData:
	dwItemID &= 0xffffffff
	if 0 == dwItemID:
		return null
	var f: CItemData = m_ItemMap.get(dwItemID)
	if f == null:
		for p: CItemData in m_vec_ItemRange:
			var pTable := p.GetTable()
			if pTable["dwVnum"] < dwItemID and dwItemID < pTable["dwVnum"] + pTable["dwVnumRange"]:
				return p
		return null
	return f


# ItemManager.cpp:77 CItemManager::MakeItemData
func MakeItemData(dwIndex: int) -> CItemData:
	dwIndex &= 0xffffffff
	var f: CItemData = m_ItemMap.get(dwIndex)
	if f == null:
		var pItemData := CItemData.New()
		m_ItemMap[dwIndex] = pItemData
		return pItemData
	return f


# ItemManager.cpp:94 CItemManager::GetItemByName: the first item, in name order, whose
# lower-cased name starts with the lower-cased input; null where the original returns false.
func GetItemByName(c_szInput: String) -> CItemData:
	var strInput := c_szInput.to_lower()
	for kv: Array in m_NameItemMap:
		var pItemData: CItemData = kv[1]
		if pItemData.IsAntiFlag(CItemData.ITEM_ANTIFLAG_MYSHOP) or pItemData.IsAntiFlag(CItemData.ITEM_ANTIFLAG_GIVE):
			continue
		var strItemName: String = (kv[0] as String).to_lower()
		if strItemName.length() < strInput.length():
			continue
		if strItemName.substr(0, strInput.length()) == strInput:
			return pItemData
	return null


# ItemManager.cpp:125 CItemManager::GetItemListByName: [vnum, name] pairs.
func GetItemListByName(c_szInput: String, r_vec_itemName: Array) -> void:
	var strInput := c_szInput.to_lower()
	for kv: Array in m_NameItemMap:
		var pItemData: CItemData = kv[1]
		if pItemData.IsAntiFlag(CItemData.ITEM_ANTIFLAG_MYSHOP) or pItemData.IsAntiFlag(CItemData.ITEM_ANTIFLAG_GIVE):
			continue
		var strItemName: String = (kv[0] as String).to_lower()
		if strItemName.length() < strInput.length():
			continue
		if strItemName.substr(0, strInput.length()) == strInput:
			r_vec_itemName.push_back([pItemData.GetTable()["dwVnum"], pItemData.GetName()])


# ItemManager.cpp:159 CItemManager::LoadItemStackAttrFile, over EterLib/TextFileLoader.cpp:207
# CTextFileLoader::LoadGroup for this file's one level of groups: a "group" line opens a node,
# the lines inside are a key (lower-cased) and its tokens.
func LoadItemStackAttrFile(c_szFileName: String) -> bool:
	var vfs := _Vfs()
	if vfs == null or not vfs.file_exists(c_szFileName):
		return false
	var lines := _Bind(vfs.read_bytes(c_szFileName))
	var kNodes: Array = []
	var curNode: Variant = null
	var i := 0
	while i < lines.size():
		var tok: Variant = _SplitLine(lines[i])
		i += 1
		if tok == null:
			continue
		var stTokenVector: PackedStringArray = tok
		stTokenVector[0] = stTokenVector[0].to_lower()
		if stTokenVector[0].begins_with("{"):
			continue
		if stTokenVector[0].begins_with("}"):
			curNode = null
			continue
		if stTokenVector[0] == "group":
			if stTokenVector.size() != 2:
				continue
			curNode = {}
			kNodes.append(curNode)
			continue
		if curNode == null or stTokenVector.size() == 1:
			continue
		(curNode as Dictionary)[stTokenVector[0]] = stTokenVector.slice(1)
	for node: Dictionary in kNodes:
		if not node.has("vnum"):
			continue
		var iVnum := _atoi(node["vnum"][0])
		# Defect: the original calls SelectItemData and reads m_pSelectedItemData whether or
		# not the vnum was found, so an unknown vnum gave its bonuses to the item selected
		# before it (and skipped SetParentNode, leaving the loader one level down). An
		# unknown vnum is skipped here.
		if not SelectItemData(iVnum):
			continue
		var item := m_pSelectedItemData
		var sNewItem := CItemData.MakeItemStackAttrTable()
		for k in range(1, 4):
			var buf := str(k)
			if node.has(buf):
				var pTok: PackedStringArray = node[buf]
				# Defect: the original reads pTok->at(0..4) and throws on a short line.
				if pTok.size() < 5:
					push_error("CItemManager::LoadItemStackAttrFile - short line %d of %d" % [k, iVnum])
					break
				sNewItem["GetBonusVnum"][k - 1] = _atoi(pTok[0])
				sNewItem["TypeBonus"][k - 1] = _atoi(pTok[1])
				sNewItem["BonusType"][k - 1] = _atoi(pTok[2])
				sNewItem["BonusRewardProgress"][k - 1] = _atoi(pTok[3])
				sNewItem["BonusMaxStack"][k - 1] = _atoi(pTok[4])
				continue
			break
		item.SetItemStackAttrTable(sNewItem)
	return true


# ItemManager.cpp:229 CItemManager::LoadItemList. USE_VIETNAM_CONVERT_WEAPON_VNUM is FALSE in
# the release build; only its else branch is ported.
func LoadItemList(c_szFileName: String) -> bool:
	var vfs := _Vfs()
	if vfs == null or not vfs.file_exists(c_szFileName):
		return false
	var lines := _Bind(vfs.read_bytes(c_szFileName))
	for i in lines.size():
		var tok: Variant = _SplitLine(lines[i], "\t")
		if tok == null:
			continue
		var TokenVector: PackedStringArray = tok
		if not (TokenVector.size() == 3 or TokenVector.size() == 4):
			push_error(" CItemManager::LoadItemList(%s) - StrangeLine in %d\n" % [c_szFileName, i])
			continue
		var c_rstrType := TokenVector[1]
		var c_rstrIcon := TokenVector[2]
		var dwItemVNum := _atoi(TokenVector[0]) & 0xffffffff
		var pItemData := MakeItemData(dwItemVNum)
		if 4 == TokenVector.size():
			# ENABLE_AURA_SYSTEM
			if c_rstrType == "AURA":
				pItemData.SetAuraEffectID(TokenVector[3])
				pItemData.SetDefaultItemData(c_rstrIcon)
			else:
				pItemData.SetDefaultItemData(c_rstrIcon, TokenVector[3])
		else:
			pItemData.SetDefaultItemData(c_rstrIcon)
	return true


# ItemManager.cpp:325 __SnapString: strips a leading quote and a trailing one.
static func __SnapString(c_rstSrc: String) -> String:
	var uSrcLen := c_rstSrc.length()
	if uSrcLen < 2:
		return c_rstSrc
	if c_rstSrc[0] != "\"":
		return c_rstSrc
	var uLeftCut := 1
	var uRightCut := uSrcLen
	if c_rstSrc[uSrcLen - 1] == "\"":
		uRightCut = uSrcLen - 1
	return c_rstSrc.substr(uLeftCut, uRightCut - uLeftCut)


# ItemManager.cpp:345 CItemManager::LoadAuraScale (ENABLE_AURA_SYSTEM), over the converted JSON:
# mesh_scale is already the column times 0.01, replicate is AURA_GRADE_MAX_NUM.
func LoadAuraScale(c_szFileName: String) -> bool:
	var root: Variant = _LoadJson(c_szFileName)
	if root == null:
		return false
	for e: Dictionary in root.get("entries", []):
		var dwItemVnum := int(e.get("vnum", 0))
		var c_rstrJob := String(e.get("job", ""))
		var byJob := 0
		if c_rstrJob == "JOB_WARRIOR":
			byJob = CItemData.JOB_WARRIOR
		if c_rstrJob == "JOB_ASSASSIN":
			byJob = CItemData.JOB_ASSASSIN
		if c_rstrJob == "JOB_SURA":
			byJob = CItemData.JOB_SURA
		if c_rstrJob == "JOB_SHAMAN":
			byJob = CItemData.JOB_SHAMAN
		# Quirk: BYTE bySex = c_rstrSex[0] == 'M', so a male row is index 1. A JOB_WOLFMAN row
		# keeps byJob 0 and writes the warrior's entry.
		var c_rstrSex := String(e.get("sex", ""))
		var bySex := 1 if c_rstrSex.begins_with("M") else 0
		var mesh: Array = e.get("mesh_scale", [0, 0, 0])
		var fParticleScale := float(e.get("particle_scale", 0))
		for i in CItemData.AURA_GRADE_MAX_NUM:
			var pItemData := MakeItemData(dwItemVnum + i)
			pItemData.SetAuraScaleTableData(byJob, bySex, float(mesh[0]), float(mesh[1]),
					float(mesh[2]), fParticleScale)
	return true


# ItemManager.cpp:408 CItemManager::LoadItemDesc
func LoadItemDesc(c_szFileName: String) -> bool:
	var vfs := _Vfs()
	if vfs == null or not vfs.file_exists(c_szFileName):
		return false
	for line in _Bind(vfs.read_bytes(c_szFileName)):
		var tok: Variant = _SplitLineByTab(line)
		if tok == null:
			continue
		var kTokenVector: PackedStringArray = tok
		while kTokenVector.size() < ITEMDESC_COL_NUM:
			kTokenVector.push_back("")
		var dwVnum := _atoi(kTokenVector[ITEMDESC_COL_VNUM]) & 0xffffffff
		var pkItemDataFind: CItemData = m_ItemMap.get(dwVnum)
		if pkItemDataFind == null:
			continue
		pkItemDataFind.SetDescription(__SnapString(kTokenVector[ITEMDESC_COL_DESC]))
		pkItemDataFind.SetSummary(__SnapString(kTokenVector[ITEMDESC_COL_SUMM]))
	return true


# ItemManager.cpp:449 GetHashCode: djb2 over the name's chars, each sign-extended (a char is
# signed), in 32 bits. The converted proto holds the name as text; its UTF-8 bytes are hashed,
# which keeps what the hash is used for (finding an earlier item of the same name).
static func GetHashCode(pString: String) -> int:
	var result := 5381
	for b in pString.to_utf8_buffer():
		var ch := b - 256 if b >= 128 else b
		result = (((result << 5) + result) + ch) & 0xffffffff
	return result


# ItemManager.cpp:466 CItemManager::LoadItemTable, over the converted JSON proto.
func LoadItemTable(c_szFileName: String) -> bool:
	var vfs := _Vfs()
	if vfs == null or not vfs.file_exists(c_szFileName):
		return false
	var entries: Array = vfs.load_item_proto(c_szFileName)
	if entries.is_empty():
		return false
	var rkResMgr := CResourceManager.Instance()
	m_NameItemMap.clear()
	var itemNameMap := {}
	for e: Dictionary in entries:
		var table := _TableFromProto(e)
		var dwVnum: int = table["dwVnum"]
		var pItemData: CItemData = m_ItemMap.get(dwVnum)
		if pItemData == null:
			var szName := "icon/item/%05d.tga" % dwVnum
			if not rkResMgr.IsFileExist(szName):
				var h := GetHashCode(table["szName"])
				if itemNameMap.has(h):
					szName = "icon/item/%05d.tga" % itemNameMap[h]
				else:
					szName = "icon/item/%05d.tga" % (dwVnum - dwVnum % 10)
				if not rkResMgr.IsFileExist(szName):
					const EmptyBowl := 27995
					szName = "icon/item/%05d.tga" % EmptyBowl
			pItemData = CItemData.New()
			pItemData.SetDefaultItemData(szName)
			m_ItemMap[dwVnum] = pItemData
		var hName := GetHashCode(table["szName"])
		if not itemNameMap.has(hName):
			itemNameMap[hName] = table["dwVnum"]
		pItemData.SetItemTableData(table)
		__NameItemMapEmplace(pItemData.GetName(), pItemData)
		if 0 != table["dwVnumRange"]:
			m_vec_ItemRange.push_back(pItemData)
	return true


# std::multimap::emplace: after every equal key, in key order.
func __NameItemMapEmplace(strName: String, pItemData: CItemData) -> void:
	var key := strName.to_utf8_buffer()
	var lo := 0
	var hi := m_NameItemMap.size()
	while lo < hi:
		var mid := (lo + hi) / 2
		if _ByteLess(key, (m_NameItemMap[mid][0] as String).to_utf8_buffer()):
			hi = mid
		else:
			lo = mid + 1
	m_NameItemMap.insert(lo, [strName, pItemData])


static func _ByteLess(a: PackedByteArray, b: PackedByteArray) -> bool:
	var n := mini(a.size(), b.size())
	for i in n:
		if a[i] != b[i]:
			return a[i] < b[i]
	return a.size() < b.size()


## The TItemTable of one converted proto entry (the JSON keys of `VFS.load_item_proto`).
static func _TableFromProto(e: Dictionary) -> Dictionary:
	var t := CItemData.MakeItemTable()
	t["dwVnum"] = int(e.get("vnum", 0)) & 0xffffffff
	t["dwVnumRange"] = int(e.get("vnum_range", 0)) & 0xffffffff
	t["szName"] = String(e.get("name", ""))
	t["szLocaleName"] = String(e.get("locale_name", ""))
	t["bType"] = int(e.get("type", 0)) & 0xff
	t["bSubType"] = int(e.get("subtype", 0)) & 0xff
	t["bWeight"] = int(e.get("weight", 0)) & 0xff
	t["bSize"] = int(e.get("size", 0)) & 0xff
	t["dwAntiFlags"] = int(e.get("antiflags", 0)) & 0xffffffff
	t["dwFlags"] = int(e.get("flags", 0)) & 0xffffffff
	t["dwWearFlags"] = int(e.get("wearflags", 0)) & 0xffffffff
	t["dwImmuneFlag"] = int(e.get("immuneflag", 0)) & 0xffffffff
	t["dwIBuyItemPrice"] = int(e.get("buy_price", 0)) & 0xffffffff
	t["dwISellItemPrice"] = int(e.get("sell_price", 0)) & 0xffffffff
	var limits: Array = e.get("limits", [])
	for i in CItemData.ITEM_LIMIT_MAX_NUM:
		if 2 * i + 1 < limits.size():
			t["aLimits"][i] = {"bType": int(limits[2 * i]) & 0xff, "lValue": int(limits[2 * i + 1])}
	var applies: Array = e.get("applies", [])
	for i in CItemData.ITEM_APPLY_MAX_NUM:
		if 2 * i + 1 < applies.size():
			t["aApplies"][i] = {"bType": int(applies[2 * i]) & 0xff, "lValue": int(applies[2 * i + 1])}
	var values: Array = e.get("values", [])
	for i in mini(values.size(), CItemData.ITEM_VALUES_MAX_NUM):
		t["alValues"][i] = int(values[i])
	var sockets: Array = e.get("sockets", [])
	for i in mini(sockets.size(), CItemData.ITEM_SOCKET_MAX_NUM):
		t["alSockets"][i] = int(sockets[i])
	t["dwRefinedVnum"] = int(e.get("refined_vnum", 0)) & 0xffffffff
	t["wRefineSet"] = int(e.get("refine_set", 0)) & 0xffff
	t["bAlterToMagicItemPct"] = int(e.get("magic_pct", 0)) & 0xff
	t["bSpecular"] = int(e.get("specular", 0)) & 0xff
	t["bGainSocketPct"] = int(e.get("gain_socket_pct", 0)) & 0xff
	return t


# ItemManager.cpp:601 CItemManager::LoadShiningTable (ENABLE_SHINING_SYSTEM). The converted
# assets have no shining table; a missing file fails as the original's Get does.
func LoadShiningTable(szShiningTable: String) -> bool:
	var vfs := _Vfs()
	if vfs == null or not vfs.file_exists(szShiningTable):
		return false
	for line in _Bind(vfs.read_bytes(szShiningTable)):
		var tok: Variant = _SplitLine(line, "\t")
		if tok == null:
			continue
		var TokenVector: PackedStringArray = tok
		if TokenVector.size() > 1 + CItemData.ITEM_SHINING_MAX_COUNT:
			push_error("CItemManager::LoadShiningTable(%s) - RowSize: %d MaxRowSize: %d" % [
					szShiningTable, TokenVector.size(), 1 + CItemData.ITEM_SHINING_MAX_COUNT])
		var pItemData := MakeItemData(_atoi(TokenVector[0]))
		for i in CItemData.ITEM_SHINING_MAX_COUNT:
			if i < TokenVector.size() - 1:
				pItemData.SetItemShiningTableData(i, TokenVector[i + 1])
			else:
				pItemData.SetItemShiningTableData(i, "")
	return true


# ItemManager.cpp:651 CItemManager::LoadItemScale, over the converted JSON: scale is the column
# divided by 100 and pos the column as written, so they go back to SetItemScale as the text it
# parses; replicate is the 5 of the loop.
func LoadItemScale(c_szFileName: String) -> bool:
	var root: Variant = _LoadJson(c_szFileName)
	if root == null:
		return false
	for e: Dictionary in root.get("entries", []):
		var scale: Array = e.get("scale", [0, 0, 0])
		var pos: Array = e.get("pos", [0, 0, 0])
		for j in 5:
			var pItemData := MakeItemData(int(e.get("vnum", 0)) + j)
			pItemData.SetItemScale(String(e.get("job", "")), String(e.get("sex", "")),
					str(float(scale[0]) * 100.0), str(float(scale[1]) * 100.0),
					str(float(scale[2]) * 100.0), str(pos[0]), str(pos[1]), str(pos[2]))
	return true


func _LoadJson(c_szFileName: String) -> Variant:
	var vfs := _Vfs()
	if vfs == null or not vfs.file_exists(c_szFileName):
		return null
	var parser := JSON.new()
	if parser.parse(vfs.read_bytes(c_szFileName).get_string_from_utf8()) != OK:
		return null
	if not parser.data is Dictionary:
		return null
	return parser.data


# ItemManager.cpp:694 CItemManager::Destroy
func Destroy() -> void:
	for p: CItemData in m_ItemMap.values():
		p.Clear()
	m_ItemMap.clear()
	# Defect: the original deletes every CItemData but keeps m_vec_ItemRange,
	# m_NameItemMap and m_pSelectedItemData pointing at the freed rows (LoadLocaleData calls
	# Destroy before reloading). They are cleared with the map.
	m_vec_ItemRange.clear()
	m_NameItemMap.clear()
	m_pSelectedItemData = null
