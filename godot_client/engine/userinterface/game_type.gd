# Port of the DEFAULT_FONT part of `client/source/UserInterface/GameType.cpp` (lines 9-80).
# The rest of GameType.cpp (resource paths, guild symbol path, ...) is not ported here.
class_name GameType
extends RefCounted

# GameType.cpp:10-11. The compiled-in face is Korean "Gulimche" (CP949 bytes in the original).
static var gs_strDefaultFontName: String = "굴림체:12.fnt"
static var gs_strDefaultItalicFontName: String = "굴림체:12i.fnt"
static var gs_pkDefaultFont: CResource = null
static var gs_pkDefaultItalicFont: CResource = null

static var gs_isReloadDefaultFont: bool = false


# GameType.cpp:17 DefaultFont_Startup
static func DefaultFont_Startup() -> void:
	gs_pkDefaultFont = null


# GameType.cpp:22 DefaultFont_Cleanup
static func DefaultFont_Cleanup() -> void:
	if gs_pkDefaultFont:
		gs_pkDefaultFont.Release()


# GameType.cpp:28 ReloadDefaultFonts. The original dereferences a null pointer when the resource
# manager returns none (Defect); here a missing font keeps the previous one.
static func ReloadDefaultFonts() -> bool:
	var rkResMgr := CResourceManager.Instance()

	gs_isReloadDefaultFont = false

	var pkNewFont: CResource = rkResMgr.GetResourcePointer(gs_strDefaultFontName)
	if pkNewFont:
		pkNewFont.AddReference()
		if gs_pkDefaultFont:
			gs_pkDefaultFont.Release()
		gs_pkDefaultFont = pkNewFont

	var pkNewItalicFont: CResource = rkResMgr.GetResourcePointer(gs_strDefaultItalicFontName)
	if pkNewItalicFont:
		pkNewItalicFont.AddReference()
		if gs_pkDefaultItalicFont:
			gs_pkDefaultItalicFont.Release()
		gs_pkDefaultItalicFont = pkNewItalicFont

	return true


# GameType.cpp:51 DefaultFont_SetName
static func DefaultFont_SetName(c_szFontName: String) -> void:
	gs_strDefaultFontName = c_szFontName
	gs_strDefaultFontName += ".fnt"
	gs_strDefaultItalicFontName = c_szFontName

	if c_szFontName.contains(":"):
		gs_strDefaultItalicFontName += "i"

	gs_strDefaultItalicFontName += ".fnt"
	gs_isReloadDefaultFont = true


# GameType.cpp:65 DefaultFont_GetResource
static func DefaultFont_GetResource() -> CResource:
	if not gs_pkDefaultFont or gs_isReloadDefaultFont:
		ReloadDefaultFonts()
	return gs_pkDefaultFont


# GameType.cpp:72 DefaultItalicFont_GetResource
static func DefaultItalicFont_GetResource() -> CResource:
	if not gs_pkDefaultItalicFont or gs_isReloadDefaultFont:
		ReloadDefaultFonts()
	return gs_pkDefaultItalicFont


# GameType.cpp:7 g_strGuildSymbolPathName (the intro port, G3).
static var g_strGuildSymbolPathName: String = "mark/10/"


# GameType.cpp:79 SetGuildSymbolPath
static func SetGuildSymbolPath(c_szPathName: String) -> void:
	g_strGuildSymbolPathName = "mark/"
	g_strGuildSymbolPathName += c_szPathName
	g_strGuildSymbolPathName += "/"


# GameType.cpp:86 GetGuildSymbolFileName
static func GetGuildSymbolFileName(dwGuildID: int) -> String:
	return "%s%03d.jpg" % [g_strGuildSymbolPathName, dwGuildID]


# --- The player, item and skill port (G4): GameType.h's item positions and slot ranges, and
# the GameType.cpp tables they need. ---------------------------------------------------------

# GameType.h:13-37 EWindows, ATTR67_ADD_SLOT_MAX
const RESERVED_WINDOW := 0
const INVENTORY := 1
const EQUIPMENT := 2
const SAFEBOX := 3
const MALL := 4
const DRAGON_SOUL_INVENTORY := 5
const ATTR67_ADD := 6
const AURA_REFINE := 7
const SWITCHBOT := 8
const BELT_INVENTORY := 9
const GROUND := 10
const ATTR67_ADD_SLOT_MAX := 1
const WORD_MAX := 0xffff
# GameType.h:48-212
const c_Inventory_Page_Column := 5
const c_Inventory_Page_Row := 9
const c_Inventory_Page_Size := 45
const c_Inventory_Page_Count := 4
const c_ItemSlot_Count := 180
const c_Equipment_Count := 12
const c_Equipment_Start := 180
const c_New_Equipment_Start := 205
const c_New_Equipment_Count := 32
const c_Costume_Slot_Start := 199
const c_Costume_Slot_Count := 11
const c_Wear_Max := 64
const c_DragonSoul_Equip_Start := 244
const c_DragonSoul_Equip_Slot_Max := 6
const c_DragonSoul_Equip_End := 256
const c_Belt_Inventory_Slot_Start := 274
const c_Belt_Inventory_Width := 4
const c_Belt_Inventory_Height := 4
const c_Belt_Inventory_Slot_Count := 16
const c_Belt_Inventory_Slot_End := 290
const c_Inventory_Count := 1370
const c_DragonSoul_Inventory_Box_Size := 32
const c_DragonSoul_Inventory_Count := 1152
const DS_INVENTORY_MAX_NUM := 1152
const SWITCHBOT_SLOT_COUNT := 5
const c_QuickBar_Line_Count := 3
const c_QuickBar_Slot_Count := 12
# GameType.h:236-250 ESlotType
const SLOT_TYPE_NONE := 0
const SLOT_TYPE_INVENTORY := 1
const SLOT_TYPE_SKILL := 2
const SLOT_TYPE_EMOTION := 3
const SLOT_TYPE_SHOP := 4
const SLOT_TYPE_EXCHANGE_OWNER := 5
const SLOT_TYPE_EXCHANGE_TARGET := 6
const SLOT_TYPE_QUICK_SLOT := 7
const SLOT_TYPE_SAFEBOX := 8
const SLOT_TYPE_PRIVATE_SHOP := 9
const SLOT_TYPE_MALL := 10
const SLOT_TYPE_DRAGON_SOUL_INVENTORY := 11
const SLOT_TYPE_FISH_EVENT := 12
const SLOT_TYPE_AURA := 13
const SLOT_TYPE_SWITCHBOT := 14
const SLOT_TYPE_MAX := 15


# GameType.h:422 SItemPos: a TItemPos is {"window_type", "cell"}; the default constructor is
# (INVENTORY, WORD_MAX).
static func TItemPos(window_type: int = INVENTORY, cell: int = WORD_MAX) -> Dictionary:
	return {"window_type": window_type & 0xff, "cell": cell & 0xffff}


# GameType.h:507 NPOS
static func NPOS() -> Dictionary:
	return TItemPos(RESERVED_WINDOW, WORD_MAX)


# GameType.h:437 SItemPos::IsValidCell
static func TItemPos_IsValidCell(pos: Dictionary) -> bool:
	var cell: int = pos["cell"]
	match pos["window_type"]:
		INVENTORY:
			return cell < c_Inventory_Count
		EQUIPMENT:
			return cell < c_DragonSoul_Equip_End
		DRAGON_SOUL_INVENTORY:
			return cell < DS_INVENTORY_MAX_NUM
		ATTR67_ADD:
			return cell < ATTR67_ADD_SLOT_MAX
		SWITCHBOT:
			return cell < SWITCHBOT_SLOT_COUNT
	return false


# GameType.h:463 SItemPos::IsEquipCell
static func TItemPos_IsEquipCell(pos: Dictionary) -> bool:
	var cell: int = pos["cell"]
	match pos["window_type"]:
		INVENTORY, EQUIPMENT:
			return (c_Equipment_Start + c_Wear_Max > cell) and (c_Equipment_Start <= cell)
	return false


# GameType.h:483 SItemPos::IsBeltInventoryCell
static func TItemPos_IsBeltInventoryCell(pos: Dictionary) -> bool:
	var cell: int = pos["cell"]
	return c_Belt_Inventory_Slot_Start <= cell and c_Belt_Inventory_Slot_End > cell


# GameType.h:489 SItemPos::IsNPOS
static func TItemPos_IsNPOS(pos: Dictionary) -> bool:
	return pos["window_type"] == RESERVED_WINDOW and pos["cell"] == WORD_MAX


# GameType.cpp:91 c_aSlotTypeToInvenType.
# Defect: the original's array leaves out SLOT_TYPE_FISH_EVENT, so AURA_REFINE sits at the
# fish event's index, SWITCHBOT at the aura's, and the switchbot's index is zero
# (RESERVED_WINDOW). Each slot type has its own entry here.
const c_aSlotTypeToInvenType := [
	RESERVED_WINDOW, INVENTORY, RESERVED_WINDOW, RESERVED_WINDOW, RESERVED_WINDOW,
	RESERVED_WINDOW, RESERVED_WINDOW, RESERVED_WINDOW, RESERVED_WINDOW, RESERVED_WINDOW,
	RESERVED_WINDOW, DRAGON_SOUL_INVENTORY, RESERVED_WINDOW, AURA_REFINE, SWITCHBOT,
]


# GameType.cpp:220 SlotTypeToInvenType
static func SlotTypeToInvenType(bSlotType: int) -> int:
	bSlotType &= 0xff
	if bSlotType >= SLOT_TYPE_MAX:
		return RESERVED_WINDOW
	return c_aSlotTypeToInvenType[bSlotType]


# GameType.cpp:120 aApplyInfo, the POINT_ of each APPLY_ (CItemData::MAX_APPLY_NUM = 130).
# Defect: the original lists 94 rows: APPLY_ATTBONUS_METIN (90) to APPLY_ENCHANT_DARK (97) are
# missing, so APPLY_ATTBONUS_METIN gives POINT_SUNGMA_STR, APPLY_SUNGMA_* and every later
# APPLY_ give POINT_NONE. Rows 90-129 follow the server's table (game/constants.cpp:820).
const aApplyInfo := [
	0, 6, 8, 13, 15, 12, 14, 17, 19, 21, 32, 33, 37, 38, 39, 40, 41, 43, 44, 45, 46, 47, 48, 63,
	64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86,
	87, 88, 89, 90, 0, 34, 95, 96, 97, 98, 42, 10, 54, 55, 56, 57, 53, 93, 115, 116, 117, 118,
	119, 120, 121, 122, 123, 124, 0, 59, 60, 61, 62, 128, 20, 130, 131, 132, 133, 134, 135, 136,
	137, 138, 139, 140, 141, 142, 143, 144, 145, 169, 170, 171, 172, 178, 179, 180, 181, 182,
	183, 184, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200,
	201, 202, 203, 204, 205,
]


# GameType.cpp:229 ApplyTypeToPointType
static func ApplyTypeToPointType(bApplyType: int) -> int:
	bApplyType &= 0xff
	if bApplyType >= aApplyInfo.size():
		return 0
	return aApplyInfo[bApplyType]


# GameType.cpp:238 s_aiAuraRefineInfo (ENABLE_AURA_SYSTEM)
const s_aiAuraRefineInfo := [
	[1, 1, 49, 1000, 30617, 10, 5000000, 100],
	[2, 50, 99, 2000, 31136, 10, 5000000, 100],
	[3, 100, 149, 4000, 31137, 10, 5000000, 100],
	[4, 150, 199, 8000, 31138, 10, 8000000, 100],
	[5, 200, 249, 16000, 31138, 20, 10000000, 100],
	[6, 250, 250, 0, 0, 0, 0, 0],
	[0, 0, 0, 0, 0, 0, 0, 0],
]


# GameType.cpp:248 GetAuraRefineInfo: the row, or null.
static func GetAuraRefineInfo(bLevel: int) -> Variant:
	bLevel &= 0xff
	if bLevel > 250:
		return null
	# Defect: the original loops to AURA_GRADE_MAX_NUM + 1 and reads one row past the table's
	# seven; the loop stops at the last row.
	for i in s_aiAuraRefineInfo.size():
		if bLevel >= s_aiAuraRefineInfo[i][1] and bLevel <= s_aiAuraRefineInfo[i][2]:
			return s_aiAuraRefineInfo[i]
	return null
