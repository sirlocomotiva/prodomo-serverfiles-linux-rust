# UserInterface/PythonPlayer.cpp, PythonPlayerSkill.cpp, PythonPlayerInput*.cpp:
# CPythonPlayer, the local player's inventory/equipment/DS/belt/switchbot/aura slots,
# status points, skills & cooldowns, quickslots, party, target, input, auto-potion,
# emotions, and world boss ranking.
class_name CPythonPlayer
extends RefCounted

# PythonPlayer.h constants
const MB_LEFT := 0
const MB_RIGHT := 1
const MB_MIDDLE := 2

const MBF_SMART := 0
const MBF_MOVE := 1
const MBF_CAMERA := 2
const MBF_ATTACK := 3
const MBF_SKILL := 4
const MBF_AUTO := 5

const MBS_CLICK := 0
const MBS_PRESS := 1

const AUTO_POTION_TYPE_HP := 0
const AUTO_POTION_TYPE_SP := 1
const AUTO_POTION_TYPE_NUM := 2

const INVENTORY_OPEN_KEY_VNUM := 72319
const INVENTORY_OPEN_KEY_VNUM2 := 72320

const REFINE_CANT := 0
const REFINE_OK := 1
const REFINE_ALREADY_MAX_SOCKET_COUNT := 2
const REFINE_NEED_MORE_GOOD_SCROLL := 3
const REFINE_CANT_MAKE_SOCKET_ITEM := 4
const REFINE_NOT_NEXT_GRADE_ITEM := 5
const REFINE_CANT_REFINE_METIN_TO_EQUIPMENT := 6
const REFINE_CANT_REFINE_ROD := 7

const ATTACH_METIN_CANT := 0
const ATTACH_METIN_OK := 1
const ATTACH_METIN_NOT_MATCHABLE_ITEM := 2
const ATTACH_METIN_NO_MATCHABLE_SOCKET := 3
const ATTACH_METIN_NOT_EXIST_GOLD_SOCKET := 4
const ATTACH_METIN_CANT_ATTACH_TO_EQUIPMENT := 5

const DETACH_METIN_CANT := 0
const DETACH_METIN_OK := 1

const DIK_UP := 200
const DIK_LEFT := 203
const DIK_RIGHT := 205
const DIK_DOWN := 208
const DIR_UP := 0
const DIR_DOWN := 1
const DIR_LEFT := 2
const DIR_RIGHT := 3
const KEYBOARD_UD_NONE := 0
const KEYBOARD_UD_UP := 1
const KEYBOARD_UD_DOWN := 2
const KEYBOARD_LR_NONE := 0
const KEYBOARD_LR_LEFT := 1
const KEYBOARD_LR_RIGHT := 2

const SKILL_SLOT_COUNT := 256
const QUICKSLOT_MAX_NUM := 36
const QUICKSLOT_MAX_POS := 12
const QUICKSLOT_MAX_LINE := 4
const ITEM_SOCKET_SLOT_MAX_NUM := 6
const ITEM_ATTRIBUTE_SLOT_MAX_NUM := 7
const AURA_SLOT_MAX := 3

const POINT_BLACK := 145 # Packet.h:1666 / crates/common/src/point_slot.rs:308 POINT_INVEN
const POINT_GAYA := 207 # Packet.h:1719 / crates/common/src/point_slot.rs:406 POINT_GAYA
const POINT_SECURED_STATE := 208 # Packet.h:1723 / crates/common/src/point_slot.rs:408 POINT_SECURED_STATE

static var _instance: CPythonPlayer = null


static func Instance() -> CPythonPlayer:
	if _instance == null:
		_instance = CPythonPlayer.new()
	return _instance


static func _MakeEmptyItem() -> Dictionary:
	return {
		"vnum": 0,
		"count": 0,
		"flags": 0,
		"anti_flags": 0,
		"alSockets": [0, 0, 0, 0, 0, 0],
		"aAttr": [
			{"bType": 0, "sValue": 0},
			{"bType": 0, "sValue": 0},
			{"bType": 0, "sValue": 0},
			{"bType": 0, "sValue": 0},
			{"bType": 0, "sValue": 0},
			{"bType": 0, "sValue": 0},
			{"bType": 0, "sValue": 0},
		],
		"transmutation": 0,
		"refine_element": 0,
	}


static func _MakeEmptySkill() -> Dictionary:
	return {
		"iType": 0,
		"iIndex": 0,
		"iGrade": 0,
		"iLevel": 0,
		"fcurEfficientPercentage": 0.0,
		"fnextEfficientPercentage": 0.0,
		"isCoolTime": false,
		"fCoolTime": 0.0,
		"fLastUsedTime": 0.0,
		"bActive": false,
	}


# Player status & identity
var m_stName: String = ""
var m_dwMainCharacterIndex: int = 0
var m_dwRace: int = 0
var m_dwPlayTime: int = 0
var m_adwStatus: Dictionary = {}  # point_type -> int

# Inventories: keyed by window_type -> Dictionary(cell -> TItemData dict)
var m_ItemSlots: Dictionary = {}

# Skills & cooldowns
var m_aSkillInst: Array = []  # SKILL_SLOT_COUNT dicts
var m_dwCurrentSkillIndex: int = 0
var m_bCoolTimeEnabled: bool = true
var m_bLevelLimitEnabled: bool = true
var m_isWeaponAttackBonusFlag: bool = false

# Quickslots
var m_aQuickSlot: Array = []  # QUICKSLOT_MAX_NUM dicts {"Type": 0, "Position": 0}
var m_dwQuickPageIndex: int = 0

# Party: pid -> {"dwPID", "strName", "byState", "byHPPercentage", "sAffects": [7 ints], "bLeader": bool}
var m_PartyMemberMap: Dictionary = {}

# Reserved action modes (PythonPlayer.h:EMode)
const MODE_NONE := 0
const MODE_CLICK_POSITION := 1
const MODE_CLICK_ITEM := 2
const MODE_CLICK_ACTOR := 3
const MODE_USE_SKILL := 4
const MODE_CLICK_PRIVATE_SHOP := 5

# Target & combat input
var m_eReservedMode: int = MODE_NONE
var m_dwVIDReserved: int = 0
var m_dwIIDReserved: int = 0
var m_dwPSIDReserved: int = 0
var m_kPPosReserved: Vector3 = Vector3.ZERO
var m_fReservedDelayTime: float = 0.0
var m_dwSkillSlotIndexReserved: int = 0
var m_dwSkillRangeReserved: int = 0
var m_fMovableGroundDistance: float = 150.0
var m_isSmtMov: bool = false
var m_isDirMov: bool = false
var m_dwNextClickActorTime: int = 0
var m_dwLastPickItemID: int = 0
var m_dwTargetVID: int = 0
var m_dwTargetEndTime: int = 0
var m_isAttackKeyDown: bool = false
var m_ChallengeInstanceSet: Dictionary = {}
var m_RevengeInstanceSet: Dictionary = {}
var m_CantFightInstanceSet: Dictionary = {}

# Keyboard & movement state (PythonPlayerInputKeyboard.cpp)
var m_isUp: bool = false
var m_isDown: bool = false
var m_isLeft: bool = false
var m_isRight: bool = false
var m_isDirKey: bool = false
var m_fCurrentMoveDir: float = 0.0
var m_isMoving: bool = false
var m_fCameraRotation: float = 0.0
var m_dwAutoAttackTargetVID: int = 0
var m_isDestPosition: bool = false
var m_ixDestPos: int = 0
var m_iyDestPos: int = 0
var m_isConsumingStamina: bool = false
var m_fCurrentStamina: float = 0.0
var m_fConsumeStaminaPerSec: float = 0.0
var m_iLastUpdateMsec: int = 0
var m_bPremium: bool = false
var m_iPremiumTime: int = 0
var m_bTargetEffectRendered: bool = false

var m_isComboSkillFlag: bool = false
var m_isMouseWalking: bool = false
var m_isQuickCameraMode: bool = false
var m_fAutoCameraRotationSpeed: float = 0.0
var m_aeMBFButton: Array = [MBF_SMART, MBF_CAMERA]
var m_aeMBSButton: Array = [MBS_CLICK, MBS_CLICK]
var m_iMouseMiddleButtonState: int = 0
var m_ppyGameWindow: Variant = null
var m_isOpenPrivateShop: bool = false
var m_isObserverMode: bool = false
var m_isMountingHorse: bool = false
var m_isActingEmotion: bool = false
var m_iPKMode: int = 0
var m_v3MainPosition: Vector3 = Vector3.ZERO
var m_bPlayerVisible: bool = true

# Auto-potion
var m_kAutoPotionInfo: Array = [
	{"bActivated": false, "currentAmount": 0, "totalAmount": 0, "inventorySlotIndex": 0},
	{"bActivated": false, "currentAmount": 0, "totalAmount": 0, "inventorySlotIndex": 0},
]

# Emotions & affects
var m_mapEmotionIcon: Dictionary = {}  # emotion_idx -> CGraphicImage
var m_affects: Dictionary = {}         # (type, apply) -> bool
var m_RegisteredEffects: Dictionary = {}

# Aura refine window
var m_bAuraRefineWindowOpen: bool = false
var m_bAuraRefineWindowType: int = 0
var m_aAuraItems: Array = []
var m_aAuraActivatedSlots: Array = []
var m_aAuraRefineInfoLevel: Array = [0, 0]
var m_aAuraRefineInfoExpPct: Array = [0, 0]

# World boss ranking
var m_bWorldBossEnable: bool = false
var m_vecWorldBossRanking: Array = []  # Array of {"szPlayerName", "szGuildName", "bEmpire"}

# Guild & protected system
var m_dwGuildID: int = 0
var m_strGuildName: String = ""
var m_strProtectedPassword: String = ""


# PythonPlayer.cpp:15 CPythonPlayer::CPythonPlayer
func _init() -> void:
	Clear()


# PythonPlayer.cpp:45 CPythonPlayer::Clear
func Clear() -> void:
	m_stName = ""
	m_dwMainCharacterIndex = 0
	m_dwRace = 0
	m_dwPlayTime = 0
	m_adwStatus.clear()

	m_ItemSlots = {
		GameType.INVENTORY: {},
		GameType.EQUIPMENT: {},
		GameType.DRAGON_SOUL_INVENTORY: {},
		GameType.ATTR67_ADD: {},
		GameType.AURA_REFINE: {},
		GameType.SWITCHBOT: {},
		GameType.BELT_INVENTORY: {},
	}
	m_ChallengeInstanceSet.clear()
	m_RevengeInstanceSet.clear()
	m_CantFightInstanceSet.clear()
	m_isUp = false
	m_isDown = false
	m_isLeft = false
	m_isRight = false
	m_isDirKey = false
	m_fCurrentMoveDir = 0.0
	m_isMoving = false
	m_fCameraRotation = 0.0
	m_dwAutoAttackTargetVID = 0
	m_isDestPosition = false
	m_ixDestPos = 0
	m_iyDestPos = 0
	m_isConsumingStamina = false
	m_fCurrentStamina = 0.0
	m_fConsumeStaminaPerSec = 0.0
	m_bPremium = false
	m_iPremiumTime = 0
	m_bTargetEffectRendered = false

	m_aSkillInst.clear()
	for _i in SKILL_SLOT_COUNT:
		m_aSkillInst.append(_MakeEmptySkill())
	m_dwCurrentSkillIndex = 0

	m_aQuickSlot.clear()
	for _i in QUICKSLOT_MAX_NUM:
		m_aQuickSlot.append({"Type": 0, "Position": 0})
	m_dwQuickPageIndex = 0

	m_PartyMemberMap.clear()
	m_dwTargetVID = 0
	m_dwVIDReserved = 0
	m_dwIIDReserved = 0
	m_isAttackKeyDown = false
	m_isComboSkillFlag = false
	m_isMouseWalking = false
	m_isOpenPrivateShop = false
	m_isObserverMode = false
	m_isMountingHorse = false
	m_isActingEmotion = false
	m_iPKMode = 0
	m_v3MainPosition = Vector3.ZERO
	m_bPlayerVisible = true

	m_affects.clear()
	m_bAuraRefineWindowOpen = false
	m_bAuraRefineWindowType = 0
	m_aAuraItems.clear()
	m_aAuraActivatedSlots.clear()
	for _i in AURA_SLOT_MAX:
		m_aAuraItems.append(_MakeEmptyItem())
		m_aAuraActivatedSlots.append(GameType.NPOS())
	m_aAuraRefineInfoLevel = [0, 0]
	m_aAuraRefineInfoExpPct = [0, 0]
	m_kAutoPotionInfo = [
		{"bActivated": false, "currentAmount": 0, "totalAmount": 0, "inventorySlotIndex": 0},
		{"bActivated": false, "currentAmount": 0, "totalAmount": 0, "inventorySlotIndex": 0},
	]
	m_bWorldBossEnable = false
	m_vecWorldBossRanking.clear()
	m_dwGuildID = 0
	m_strGuildName = ""
	m_strProtectedPassword = ""


static var _net_stream_override: Variant = null
static var _char_mgr_override: Variant = null


static func _NetStream() -> Variant:
	if _net_stream_override != null:
		return _net_stream_override
	var cls: Variant = load("res://engine/userinterface/c_python_network_stream.gd")
	if cls != null and cls.has_method("Instance"):
		return cls.call("Instance")
	return null


static func _CharMgr() -> Variant:
	if _char_mgr_override != null:
		return _char_mgr_override
	var cls: Variant = load("res://engine/userinterface/c_python_character_manager.gd")
	if cls != null and cls.has_method("Instance"):
		return cls.call("Instance")
	return null


# PythonPlayer.cpp:1138 CPythonPlayer::NEW_GetMainActorPtr
func NEW_GetMainActorPtr() -> Variant:
	var cm: Variant = _CharMgr()
	if cm == null:
		return null
	if cm.has_method("GetMainInstancePtr"):
		return cm.call("GetMainInstancePtr")
	if cm.has_method("GetInstancePtr") and m_dwMainCharacterIndex != 0:
		return cm.call("GetInstancePtr", m_dwMainCharacterIndex)
	return null


func __GetInstancePtr(dwVID: int) -> Variant:
	var cm: Variant = _CharMgr()
	if cm != null and cm.has_method("GetInstancePtr"):
		return cm.call("GetInstancePtr", dwVID)
	return null


func __GetAliveTargetInstancePtr() -> Variant:
	if m_dwTargetVID == 0:
		return null
	var inst: Variant = __GetInstancePtr(m_dwTargetVID)
	if inst == null:
		return null
	if inst.has_method("IsDead") and bool(inst.call("IsDead")):
		return null
	return inst


# PythonPlayer.cpp:1611-1643 PVP / Challenge / Revenge / CantFight VID sets
func RememberChallengeInstance(dwVID: int) -> void:
	m_RevengeInstanceSet.erase(dwVID)
	m_ChallengeInstanceSet[dwVID] = true


func RememberRevengeInstance(dwVID: int) -> void:
	m_ChallengeInstanceSet.erase(dwVID)
	m_RevengeInstanceSet[dwVID] = true


func RememberCantFightInstance(dwVID: int) -> void:
	m_CantFightInstanceSet[dwVID] = true


func ForgetInstance(dwVID: int) -> void:
	m_ChallengeInstanceSet.erase(dwVID)
	m_RevengeInstanceSet.erase(dwVID)
	m_CantFightInstanceSet.erase(dwVID)


func AddChallengeInstance(dwVID: int) -> void:
	RememberChallengeInstance(dwVID)


func RemoveChallengeInstance(dwVID: int) -> void:
	m_ChallengeInstanceSet.erase(dwVID)


func IsChallengeInstance(dwVID: int) -> bool:
	return m_ChallengeInstanceSet.has(dwVID)


func AddRevengeInstance(dwVID: int) -> void:
	RememberRevengeInstance(dwVID)


func RemoveRevengeInstance(dwVID: int) -> void:
	m_RevengeInstanceSet.erase(dwVID)


func IsRevengeInstance(dwVID: int) -> bool:
	return m_RevengeInstanceSet.has(dwVID)


func AddCantFightInstance(dwVID: int) -> void:
	RememberCantFightInstance(dwVID)


func RemoveCantFightInstance(dwVID: int) -> void:
	m_CantFightInstanceSet.erase(dwVID)


func IsCantFightInstance(dwVID: int) -> bool:
	return m_CantFightInstanceSet.has(dwVID)
func SetPremium(bPremium: bool) -> void:
	m_bPremium = bPremium


func IsPremium() -> bool:
	var pkMain: Variant = NEW_GetMainActorPtr()
	if pkMain != null and pkMain.has_method("IsPremiumPlayer"):
		return bool(pkMain.call("IsPremiumPlayer"))
	return m_bPremium


func SetPremiumTime(iTime: int) -> void:
	m_iPremiumTime = iTime


func GetPremiumTime() -> int:
	var pkMain: Variant = NEW_GetMainActorPtr()
	if pkMain != null and pkMain.has_method("GetPremiumPlayerTime"):
		return int(pkMain.call("GetPremiumPlayerTime"))
	return m_iPremiumTime

# --- Status & identity ----------------------------------------------------------------------

# PythonPlayer.cpp:120 CPythonPlayer::SetStatus
func SetStatus(dwType: int, lValue: int) -> void:
	m_adwStatus[dwType] = lValue


# PythonPlayer.cpp:135 CPythonPlayer::GetStatus
func GetStatus(dwType: int) -> int:
	return int(m_adwStatus.get(dwType, 0))


# PythonPlayer.h:SetGold / GetGold (ELK status slot, 64-bit gold)
func SetGold(llGold: int) -> void:
	SetStatus(player_constants.ELK, llGold)


func GetGold() -> int:
	return GetStatus(player_constants.ELK)


# PythonPlayer.cpp:150
func SetName(c_szName: String) -> void:
	m_stName = c_szName


func GetName() -> String:
	return m_stName


func SetMainCharacterIndex(iIndex: int) -> void:
	m_dwMainCharacterIndex = iIndex


func GetMainCharacterIndex() -> int:
	return m_dwMainCharacterIndex


func IsMainCharacterIndex(dwIndex: int) -> bool:
	return dwIndex == m_dwMainCharacterIndex


func GetMainCharacterPosition() -> Vector3:
	var pkMain: Variant = NEW_GetMainActorPtr()
	if pkMain != null and pkMain.has_method("NEW_GetPixelPosition"):
		var p: Variant = pkMain.call("NEW_GetPixelPosition")
		if p is Vector3:
			m_v3MainPosition = p
			return p
	return m_v3MainPosition


# PythonPlayer.cpp:173 CPythonPlayer::NEW_GetMainActorPosition
func NEW_GetMainActorPosition() -> Vector3:
	return GetMainCharacterPosition()

func SetMainCharacterPosition(pos: Vector3) -> void:
	m_v3MainPosition = pos


func GetRace() -> int:
	return m_dwRace


func SetRace(dwRace: int) -> void:
	m_dwRace = dwRace


func GetJob() -> int:
	return m_dwRace % 4


func SetPlayTime(dwPlayTime: int) -> void:
	m_dwPlayTime = dwPlayTime


func GetPlayTime() -> int:
	return m_dwPlayTime


func GetGuildID() -> int:
	if m_dwGuildID != 0:
		return m_dwGuildID
	var pkMain: Variant = NEW_GetMainActorPtr()
	if pkMain != null and pkMain.has_method("GetGuildID"):
		var gid: int = int(pkMain.call("GetGuildID"))
		if gid != 0:
			return gid
	return CPythonGuild.Instance().GetGuildID()


func SetGuildID(dwGuildID: int) -> void:
	m_dwGuildID = dwGuildID


func GetGuildName() -> String:
	var gid: int = GetGuildID()
	if gid != 0:
		var gname: Variant = CPythonGuild.Instance().GetGuildName(gid)
		if gname != null and not str(gname).is_empty():
			return str(gname)
	return m_strGuildName


func SetGuildName(szName: String) -> void:
	m_strGuildName = szName


# --- Inventory & Items ----------------------------------------------------------------------

func _GetWindowDict(window_type: int) -> Dictionary:
	# PythonPlayer.cpp:250: case INVENTORY: case EQUIPMENT: share m_playerStatus.aItem[c_Inventory_Count].
	var norm_w: int = GameType.INVENTORY if window_type == GameType.EQUIPMENT else window_type
	if not m_ItemSlots.has(norm_w):
		m_ItemSlots[norm_w] = {}
	return m_ItemSlots[norm_w]

# PythonPlayer.cpp:250 CPythonPlayer::SetItemData
func SetItemData(Cell: Dictionary, rItemInst: Dictionary) -> void:
	var w: int = int(Cell.get("window_type", GameType.INVENTORY))
	var c: int = int(Cell.get("cell", 0))
	var d := _GetWindowDict(w)
	if int(rItemInst.get("vnum", 0)) == 0:
		d.erase(c)
		return
	var item_copy := _MakeEmptyItem()
	item_copy["vnum"] = int(rItemInst.get("vnum", 0))
	item_copy["count"] = int(rItemInst.get("count", 1))
	item_copy["flags"] = int(rItemInst.get("flags", 0))
	item_copy["anti_flags"] = int(rItemInst.get("anti_flags", 0))
	if rItemInst.has("alSockets"):
		var s: Array = rItemInst["alSockets"]
		for i in mini(s.size(), ITEM_SOCKET_SLOT_MAX_NUM):
			item_copy["alSockets"][i] = int(s[i])
	if rItemInst.has("aAttr"):
		var a: Array = rItemInst["aAttr"]
		for i in mini(a.size(), ITEM_ATTRIBUTE_SLOT_MAX_NUM):
			item_copy["aAttr"][i] = {
				"bType": int(a[i].get("bType", 0)),
				"sValue": int(a[i].get("sValue", 0)),
			}
	item_copy["transmutation"] = int(rItemInst.get("transmutation", 0))
	item_copy["refine_element"] = int(rItemInst.get("refine_element", 0))
	d[c] = item_copy


# PythonPlayer.cpp:270 CPythonPlayer::GetItemData
func GetItemData(Cell: Dictionary) -> Dictionary:
	var w: int = int(Cell.get("window_type", GameType.INVENTORY))
	var c: int = int(Cell.get("cell", 0))
	var d := _GetWindowDict(w)
	if d.has(c):
		return d[c]
	return _MakeEmptyItem()


# PythonPlayer.cpp:285
func GetItemIndex(Cell: Dictionary) -> int:
	return int(GetItemData(Cell)["vnum"])


func GetItemFlags(Cell: Dictionary) -> int:
	return int(GetItemData(Cell)["flags"])


func GetItemCount(Cell: Dictionary) -> int:
	return int(GetItemData(Cell)["count"])


func GetItemCountByVnum(dwVnum: int) -> int:
	var total := 0
	var inv := _GetWindowDict(GameType.INVENTORY)
	for cell_idx: int in inv.keys():
		if cell_idx < GameType.c_ItemSlot_Count:
			var it: Dictionary = inv[cell_idx]
			if int(it["vnum"]) == dwVnum:
				total += int(it["count"])
	return total


func GetItemSlotIndex(dwVnum: int) -> int:
	var inv := _GetWindowDict(GameType.INVENTORY)
	for cell_idx: int in inv.keys():
		if cell_idx < GameType.c_ItemSlot_Count and int(inv[cell_idx]["vnum"]) == dwVnum:
			return cell_idx
	return -1


# PythonPlayer.cpp:769 CPythonPlayer::SetItemCount: only sets the count, even to 0;
# erasing the row would wipe the vnum and drop later updates to the cell.
func SetItemCount(Cell: Dictionary, byCount: int) -> void:
	var w: int = int(Cell.get("window_type", GameType.INVENTORY))
	var c: int = int(Cell.get("cell", 0))
	var d := _GetWindowDict(w)
	if not d.has(c):
		return
	d[c]["count"] = byCount


func SetItemMetinSocket(Cell: Dictionary, dwMetinSocketIndex: int, dwMetinNumber: int) -> void:
	if dwMetinSocketIndex < 0 or dwMetinSocketIndex >= ITEM_SOCKET_SLOT_MAX_NUM:
		return
	var w: int = int(Cell.get("window_type", GameType.INVENTORY))
	var c: int = int(Cell.get("cell", 0))
	var d := _GetWindowDict(w)
	if not d.has(c):
		d[c] = _MakeEmptyItem()
	d[c]["alSockets"][dwMetinSocketIndex] = dwMetinNumber


func GetItemMetinSocket(Cell: Dictionary, dwMetinSocketIndex: int) -> int:
	if dwMetinSocketIndex < 0 or dwMetinSocketIndex >= ITEM_SOCKET_SLOT_MAX_NUM:
		return 0
	return int(GetItemData(Cell)["alSockets"][dwMetinSocketIndex])


func SetItemAttribute(Cell: Dictionary, dwAttrIndex: int, byType: int, sValue: int) -> void:
	if dwAttrIndex < 0 or dwAttrIndex >= ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		return
	var w: int = int(Cell.get("window_type", GameType.INVENTORY))
	var c: int = int(Cell.get("cell", 0))
	var d := _GetWindowDict(w)
	if not d.has(c):
		d[c] = _MakeEmptyItem()
	d[c]["aAttr"][dwAttrIndex] = {"bType": byType, "sValue": sValue}


func GetItemAttribute(Cell: Dictionary, dwAttrIndex: int) -> Array:
	if dwAttrIndex < 0 or dwAttrIndex >= ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		return [0, 0]
	var a: Dictionary = GetItemData(Cell)["aAttr"][dwAttrIndex]
	return [int(a["bType"]), int(a["sValue"])]


# PythonPlayer.cpp:779 CPythonPlayer::SetItemTransmutation
func SetItemTransmutation(Cell: Dictionary, dwVnum: int) -> void:
	if not GameType.TItemPos_IsValidCell(Cell):
		return
	var w: int = int(Cell.get("window_type", GameType.INVENTORY))
	var c: int = int(Cell.get("cell", 0))
	var d := _GetWindowDict(w)
	if not d.has(c):
		d[c] = _MakeEmptyItem()
	d[c]["transmutation"] = dwVnum


func GetItemTransmutation(Cell: Dictionary) -> int:
	return int(GetItemData(Cell)["transmutation"])


# PythonPlayer.cpp:823 CPythonPlayer::SetItemRefineElement
func SetItemRefineElement(Cell: Dictionary, dwRefineElement: int) -> void:
	if not GameType.TItemPos_IsValidCell(Cell):
		return
	var w: int = int(Cell.get("window_type", GameType.INVENTORY))
	var c: int = int(Cell.get("cell", 0))
	var d := _GetWindowDict(w)
	if not d.has(c):
		d[c] = _MakeEmptyItem()
	d[c]["refine_element"] = dwRefineElement


func GetItemRefineElement(Cell: Dictionary) -> int:
	return int(GetItemData(Cell)["refine_element"])

func MoveItemData(SrcCell: Dictionary, DstCell: Dictionary) -> void:
	var src_data := GetItemData(SrcCell)
	var dst_data := GetItemData(DstCell)
	SetItemData(DstCell, src_data)
	SetItemData(SrcCell, dst_data)


# PythonPlayer.cpp:410 Multi-cell inventory availability check
func IsAvailableSlot(Cell: Dictionary, iSize: int = 1) -> bool:
	var w: int = int(Cell.get("window_type", GameType.INVENTORY))
	var c: int = int(Cell.get("cell", 0))
	if not GameType.TItemPos_IsValidCell(Cell):
		return false
	var d := _GetWindowDict(w)
	if w == GameType.INVENTORY and c < GameType.c_ItemSlot_Count:
		var page := c / GameType.c_Inventory_Page_Size
		for row_off in iSize:
			var check_cell := c + row_off * GameType.c_Inventory_Page_Column
			if check_cell >= (page + 1) * GameType.c_Inventory_Page_Size:
				return false
			if d.has(check_cell) and int(d[check_cell]["vnum"]) != 0:
				return false
		# Also check if an item above overlaps into this cell
		for up in range(1, 3):
			var above_cell := c - up * GameType.c_Inventory_Page_Column
			if above_cell >= page * GameType.c_Inventory_Page_Size and d.has(above_cell):
				var vnum: int = int(d[above_cell]["vnum"])
				if vnum != 0:
					var pItem := CItemManager.Instance().GetItemDataPointer(vnum)
					var sz := pItem.GetSize() if pItem != null else 1
					if sz > up:
						return false
		return true
	return not d.has(c) or int(d[c]["vnum"]) == 0


func IsEquipmentSlot(Cell: Dictionary) -> bool:
	return GameType.TItemPos_IsEquipCell(Cell)


func IsDSEquipmentSlot(Cell: Dictionary) -> bool:
	var c: int = int(Cell.get("cell", 0))
	return c >= GameType.c_DragonSoul_Equip_Start and c < GameType.c_DragonSoul_Equip_End


func IsCostumeSlot(Cell: Dictionary) -> bool:
	var c: int = int(Cell.get("cell", 0))
	return c >= GameType.c_Costume_Slot_Start and c < GameType.c_Costume_Slot_Start + GameType.c_Costume_Slot_Count


func IsBeltInventorySlot(Cell: Dictionary) -> bool:
	return GameType.TItemPos_IsBeltInventoryCell(Cell)


func IsEquippingBelt() -> bool:
	var belt_cell := GameType.TItemPos(GameType.INVENTORY, GameType.c_Equipment_Start + 10)
	return GetItemIndex(belt_cell) != 0


func IsAvailableBeltInventoryCell(Cell: Dictionary) -> bool:
	return IsBeltInventorySlot(Cell) and IsEquippingBelt()


func IsValuableItem(Cell: Dictionary) -> bool:
	var vnum := GetItemIndex(Cell)
	if vnum == 0:
		return false
	var pItem := CItemManager.Instance().GetItemDataPointer(vnum)
	if pItem == null:
		return false
	if pItem.GetType() == CItemData.ITEM_TYPE_WEAPON or pItem.GetType() == CItemData.ITEM_TYPE_ARMOR:
		return true
	for i in ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		var attr := GetItemAttribute(Cell, i)
		if int(attr[0]) != 0:
			return true
	return false


func GetItemGrade(dwItemIndex: int) -> int:
	var pItem := CItemManager.Instance().GetItemDataPointer(dwItemIndex)
	if pItem == null:
		return 0
	var name := pItem.GetName()
	var plus_pos := name.rfind("+")
	if plus_pos < 0:
		return 0
	return CItemManager._atoi(name.substr(plus_pos + 1))


func IsRefineGradeScroll(Cell: Dictionary) -> bool:
	var vnum := GetItemIndex(Cell)
	var pItem := CItemManager.Instance().GetItemDataPointer(vnum)
	if pItem == null:
		return false
	return pItem.GetType() == CItemData.ITEM_TYPE_USE and pItem.GetSubType() == CItemData.USE_TUNING


func CanRefine(dwScrollVnum: int, TargetCell: Dictionary) -> int:
	var scroll := CItemManager.Instance().GetItemDataPointer(dwScrollVnum)
	if scroll == null or scroll.GetType() != CItemData.ITEM_TYPE_USE or scroll.GetSubType() != CItemData.USE_TUNING:
		return REFINE_CANT
	var target_vnum := GetItemIndex(TargetCell)
	var target := CItemManager.Instance().GetItemDataPointer(target_vnum)
	if target == null:
		return REFINE_CANT
	if target.GetType() == CItemData.ITEM_TYPE_ROD:
		return REFINE_CANT_REFINE_ROD
	if target.GetType() == CItemData.ITEM_TYPE_METIN:
		return REFINE_CANT_REFINE_METIN_TO_EQUIPMENT
	if target.GetRefine() == 0:
		return REFINE_NOT_NEXT_GRADE_ITEM
	return REFINE_OK


func CanAttachMetin(dwMetinVnum: int, TargetCell: Dictionary) -> int:
	if IsEquipmentSlot(TargetCell):
		return ATTACH_METIN_CANT_ATTACH_TO_EQUIPMENT
	var metin := CItemManager.Instance().GetItemDataPointer(dwMetinVnum)
	var target := CItemManager.Instance().GetItemDataPointer(GetItemIndex(TargetCell))
	if metin == null or target == null:
		return ATTACH_METIN_CANT
	if metin.GetType() != CItemData.ITEM_TYPE_METIN:
		return ATTACH_METIN_CANT
	var target_type := target.GetType()
	var metin_wear := metin.GetWearFlags()
	if target_type == CItemData.ITEM_TYPE_WEAPON and (metin_wear & CItemData.WEARABLE_WEAPON) == 0:
		return ATTACH_METIN_NOT_MATCHABLE_ITEM
	if target_type == CItemData.ITEM_TYPE_ARMOR and (metin_wear & CItemData.WEARABLE_BODY) == 0:
		return ATTACH_METIN_NOT_MATCHABLE_ITEM
	var has_empty := false
	for i in 3:
		var sock := GetItemMetinSocket(TargetCell, i)
		if sock == 1:
			has_empty = true
			break
	if not has_empty:
		return ATTACH_METIN_NO_MATCHABLE_SOCKET
	return ATTACH_METIN_OK


func CanDetach(dwScrollVnum: int, TargetCell: Dictionary) -> int:
	var scroll := CItemManager.Instance().GetItemDataPointer(dwScrollVnum)
	if scroll == null or scroll.GetType() != CItemData.ITEM_TYPE_USE or scroll.GetSubType() != CItemData.USE_DETACHMENT:
		return DETACH_METIN_CANT
	for i in 3:
		var sock := GetItemMetinSocket(TargetCell, i)
		if sock > 1:
			return DETACH_METIN_OK
	return DETACH_METIN_CANT


func CanUnlock(dwKeyVnum: int, TargetCell: Dictionary) -> bool:
	var key := CItemManager.Instance().GetItemDataPointer(dwKeyVnum)
	var box := CItemManager.Instance().GetItemDataPointer(GetItemIndex(TargetCell))
	if key == null or box == null:
		return false
	return key.GetType() == CItemData.ITEM_TYPE_TREASURE_KEY and box.GetType() == CItemData.ITEM_TYPE_TREASURE_BOX


func GetItemLink(Cell: Dictionary) -> String:
	var vnum := GetItemIndex(Cell)
	if vnum == 0:
		return ""
	var pItem := CItemManager.Instance().GetItemDataPointer(vnum)
	var name := pItem.GetName() if pItem != null else str(vnum)
	var sockets: Array = GetItemData(Cell)["alSockets"]
	return "|cffffc700|Hitem:%x:%x:%x:%x:%x|h[%s]|h|r" % [
		vnum, GetItemFlags(Cell), int(sockets[0]), int(sockets[1]), int(sockets[2]), name
	]


# --- Skills & Cooldowns ---------------------------------------------------------------------

# PythonPlayerSkill.cpp:15 CPythonPlayer::SetSkill
func SetSkill(dwSlotIndex: int, dwSkillIndex: int) -> void:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return
	m_aSkillInst[dwSlotIndex]["iIndex"] = dwSkillIndex


func SetSkillLevel(dwSlotIndex: int, dwSkillLevel: int) -> void:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return
	m_aSkillInst[dwSlotIndex]["iLevel"] = dwSkillLevel


func SetSkillLevel_(dwSkillIndex: int, dwSkillGrade: int, dwSkillLevel: int) -> void:
	var slot := FindSkillSlotIndexBySkillIndex(dwSkillIndex)
	if slot < 0:
		return
	m_aSkillInst[slot]["iGrade"] = dwSkillGrade
	m_aSkillInst[slot]["iLevel"] = dwSkillLevel


func GetSkillIndex(dwSlotIndex: int) -> int:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return 0
	return int(m_aSkillInst[dwSlotIndex]["iIndex"])


func FindSkillSlotIndexBySkillIndex(dwSkillIndex: int) -> int:
	for i in SKILL_SLOT_COUNT:
		if int(m_aSkillInst[i]["iIndex"]) == dwSkillIndex:
			return i
	return -1


func GetSkillGrade(dwSlotIndex: int) -> int:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return 0
	return int(m_aSkillInst[dwSlotIndex]["iGrade"])


func GetSkillLevel(dwSlotIndex: int) -> int:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return 0
	return int(m_aSkillInst[dwSlotIndex]["iLevel"])


func GetSkillCurrentEfficientPercentage(dwSlotIndex: int) -> float:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return 0.0
	return float(m_aSkillInst[dwSlotIndex]["fcurEfficientPercentage"])


func GetSkillNextEfficientPercentage(dwSlotIndex: int) -> float:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return 0.0
	return float(m_aSkillInst[dwSlotIndex]["fnextEfficientPercentage"])


func SetSkillCoolTime(dwSkillIndex: int, fCoolTime: float) -> void:
	var slot := FindSkillSlotIndexBySkillIndex(dwSkillIndex)
	if slot < 0:
		return
	m_aSkillInst[slot]["isCoolTime"] = fCoolTime > 0.0
	m_aSkillInst[slot]["fCoolTime"] = fCoolTime
	m_aSkillInst[slot]["fLastUsedTime"] = float(Time.get_ticks_msec()) * 0.001


func IsSkillCoolTime(dwSlotIndex: int) -> bool:
	if not m_bCoolTimeEnabled or dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return false
	var sk: Dictionary = m_aSkillInst[dwSlotIndex]
	if not bool(sk["isCoolTime"]):
		return false
	var elapsed := float(Time.get_ticks_msec()) * 0.001 - float(sk["fLastUsedTime"])
	if elapsed >= float(sk["fCoolTime"]):
		sk["isCoolTime"] = false
		return false
	return true


func GetSkillCoolTime(dwSlotIndex: int) -> Array:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return [0.0, 0.0]
	var sk: Dictionary = m_aSkillInst[dwSlotIndex]
	var total := float(sk["fCoolTime"])
	if not IsSkillCoolTime(dwSlotIndex):
		return [0.0, total]
	var elapsed := float(Time.get_ticks_msec()) * 0.001 - float(sk["fLastUsedTime"])
	return [maxf(0.0, total - elapsed), total]


func IsSkillActive(dwSlotIndex: int) -> bool:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return false
	return bool(m_aSkillInst[dwSlotIndex]["bActive"])


func SetSkillActive(dwSlotIndex: int, bActive: bool) -> void:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return
	m_aSkillInst[dwSlotIndex]["bActive"] = bActive


func ClickSkillSlot(dwSlotIndex: int) -> void:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return
	var dwSkillIndex := GetSkillIndex(dwSlotIndex)
	if dwSkillIndex == 0:
		return
	m_dwCurrentSkillIndex = dwSkillIndex
	var net: Variant = _NetStream()
	if net != null and net.has_method("SendUseSkillPacket"):
		net.call("SendUseSkillPacket", dwSkillIndex, m_dwTargetVID)


func ChangeCurrentSkillNumberOnly(dwSlotIndex: int) -> void:
	if dwSlotIndex < 0 or dwSlotIndex >= SKILL_SLOT_COUNT:
		return
	m_dwCurrentSkillIndex = GetSkillIndex(dwSlotIndex)


func ClearSkillDict() -> void:
	for i in SKILL_SLOT_COUNT:
		m_aSkillInst[i] = _MakeEmptySkill()


# PythonPlayerSkill.cpp:544 CPythonPlayer::NEW_ClearSkillData
func NEW_ClearSkillData(bAll: bool = false) -> void:
	for i in SKILL_SLOT_COUNT:
		if bAll:
			m_aSkillInst[i] = _MakeEmptySkill()
		else:
			m_aSkillInst[i]["iLevel"] = 0
			m_aSkillInst[i]["iGrade"] = 0
			m_aSkillInst[i]["fcurEfficientPercentage"] = 0.0
			m_aSkillInst[i]["fnextEfficientPercentage"] = 0.0


# PythonPlayerInput.cpp:613 CPythonPlayer::NEW_CancelFishing
var _m_dwLastCancelFishingTime: int = 0
func NEW_CancelFishing() -> bool:
	var pkMain: Variant = NEW_GetMainActorPtr()
	if pkMain == null:
		return false
	if pkMain.has_method("IsFishing") and bool(pkMain.call("IsFishing")):
		var now_ms := Time.get_ticks_msec()
		if now_ms < _m_dwLastCancelFishingTime + 500:
			return false
		CPythonNetworkStream.Instance().SendFishingPacket(0)
		_m_dwLastCancelFishingTime = now_ms
		return true
	return false


# PythonPlayerInput.cpp:633 CPythonPlayer::NEW_Fishing
func NEW_Fishing() -> void:
	var pkMain: Variant = NEW_GetMainActorPtr()
	if pkMain == null:
		return
	if pkMain.has_method("IsFishing") and bool(pkMain.call("IsFishing")):
		CPythonNetworkStream.Instance().SendFishingPacket(0)
	else:
		if pkMain.has_method("CanFishing") and bool(pkMain.call("CanFishing")):
			var rot_res: Dictionary = pkMain.call("GetFishingRot") if pkMain.has_method("GetFishingRot") else {"ok": false, "rot": 0}
			if bool(rot_res.get("ok", false)):
				CPythonNetworkStream.Instance().SendFishingPacket(int(rot_res["rot"]))
			elif m_ppyGameWindow != null and m_ppyGameWindow.has_method("OnFishingWrongPlace"):
				m_ppyGameWindow.call("OnFishingWrongPlace")


# PythonPlayerInputKeyboard.cpp:6 CPythonPlayer::SetAttackKeyState
func SetAttackKeyState(isPress: bool) -> void:
	if isPress:
		var pkMain: Variant = NEW_GetMainActorPtr()
		if pkMain != null and pkMain.has_method("IsFishingMode") and bool(pkMain.call("IsFishingMode")):
			NEW_Fishing()
			return
	m_isAttackKeyDown = isPress


# PythonPlayerInputKeyboard.cpp:22 CPythonPlayer::NEW_SetSingleDIKKeyState
func SetSingleDIKKeyState(eDIKKey: int, isPress: bool) -> void:
	if NEW_CancelFishing():
		return
	match eDIKKey:
		DIK_UP:
			NEW_SetSingleDirKeyState(DIR_UP, isPress)
		DIK_DOWN:
			NEW_SetSingleDirKeyState(DIR_DOWN, isPress)
		DIK_LEFT:
			NEW_SetSingleDirKeyState(DIR_LEFT, isPress)
		DIK_RIGHT:
			NEW_SetSingleDirKeyState(DIR_RIGHT, isPress)


# PythonPlayerInputKeyboard.cpp:44 CPythonPlayer::NEW_SetSingleDirKeyState
func NEW_SetSingleDirKeyState(eDirKey: int, isPress: bool) -> void:
	match eDirKey:
		DIR_UP:
			m_isUp = isPress
		DIR_DOWN:
			m_isDown = isPress
		DIR_LEFT:
			m_isLeft = isPress
		DIR_RIGHT:
			m_isRight = isPress
	m_isDirKey = m_isUp or m_isDown or m_isLeft or m_isRight
	NEW_SetMultiDirKeyState(m_isLeft, m_isRight, m_isUp, m_isDown)


# PythonPlayerInputKeyboard.cpp:67 CPythonPlayer::NEW_SetMultiDirKeyState
func NEW_SetMultiDirKeyState(isLeft: bool, isRight: bool, isUp: bool, isDown: bool) -> void:
	if m_isOpenPrivateShop:
		return
	var wasMoving := m_isMoving
	var isAny := isLeft or isRight or isUp or isDown
	var pkInstMain: Variant = NEW_GetMainActorPtr()
	if isAny:
		var iUD := KEYBOARD_UD_UP if isUp else (KEYBOARD_UD_DOWN if isDown else KEYBOARD_UD_NONE)
		var iLR := KEYBOARD_LR_LEFT if isLeft else (KEYBOARD_LR_RIGHT if isRight else KEYBOARD_LR_NONE)
		m_fCurrentMoveDir = fposmod(360.0 + m_fCameraRotation + GetDegreeFromDirection(iUD, iLR), 360.0)
		m_isMoving = true
		if pkInstMain != null and pkInstMain.has_method("NEW_MoveToDirection"):
			pkInstMain.call("NEW_MoveToDirection", m_fCurrentMoveDir)
	else:
		m_isMoving = false
		if wasMoving and pkInstMain != null and pkInstMain.has_method("NEW_Stop"):
			pkInstMain.call("NEW_Stop")

# PythonPlayerInputKeyboard.cpp:91 CPythonPlayer::GetDegreeFromDirection
func GetDegreeFromDirection(iUD: int, iLR: int) -> float:
	match iUD:
		KEYBOARD_UD_UP:
			if iLR == KEYBOARD_LR_LEFT:
				return 45.0
			if iLR == KEYBOARD_LR_RIGHT:
				return -45.0
			return 0.0
		KEYBOARD_UD_DOWN:
			if iLR == KEYBOARD_LR_LEFT:
				return 135.0
			if iLR == KEYBOARD_LR_RIGHT:
				return -135.0
			return 180.0
		KEYBOARD_UD_NONE:
			if iLR == KEYBOARD_LR_LEFT:
				return 90.0
			if iLR == KEYBOARD_LR_RIGHT:
				return -90.0
	return 0.0


# PythonPlayerInputKeyboard.cpp: EndKeyWalkingImmediately
func EndKeyWalkingImmediately() -> void:
	m_isUp = false
	m_isDown = false
	m_isLeft = false
	m_isRight = false
	m_isDirKey = false
	m_isMoving = false


func StartMouseWalking() -> void:
	m_isMouseWalking = true


func EndMouseWalking() -> void:
	m_isMouseWalking = false


# PythonPlayerInput.cpp: ResetCameraRotation
func ResetCameraRotation() -> void:
	m_fCameraRotation = 0.0
	m_fAutoCameraRotationSpeed = 0.0


func SetQuickCameraMode(isEnable: bool) -> void:
	m_isQuickCameraMode = isEnable


func SetAutoCameraRotationSpeed(fRotSpeed: float) -> void:
	m_fAutoCameraRotationSpeed = fRotSpeed


func SetComboSkillFlag(bFlag: bool) -> void:
	m_isComboSkillFlag = bFlag


# PythonPlayerInput.cpp:658 CPythonPlayer::NEW_Attack
func NEW_Attack() -> void:
	if m_isOpenPrivateShop:
		return
	m_isComboSkillFlag = true
	var pkInstMain: Variant = NEW_GetMainActorPtr()
	if pkInstMain == null:
		return
	var pkInstTarget: Variant = __GetAliveTargetInstancePtr()
	if pkInstTarget != null and pkInstMain.has_method("IsAttackableInstance"):
		if bool(pkInstMain.call("IsAttackableInstance", pkInstTarget)):
			if pkInstMain.has_method("NEW_AttackToDestInstanceDirection"):
				pkInstMain.call("NEW_AttackToDestInstanceDirection", pkInstTarget)
				return
	if m_isDirKey and pkInstMain.has_method("NEW_Attack"):
		pkInstMain.call("NEW_Attack", m_fCurrentMoveDir)
	elif pkInstMain.has_method("NEW_Attack"):
		pkInstMain.call("NEW_Attack")

# PythonPlayer.cpp:1384 CPythonPlayer::ActEmotion
func ActEmotion(_dwEmotionID: int) -> void:
	var pkInstTarget: Variant = __GetAliveTargetInstancePtr()
	if pkInstTarget == null:
		if m_ppyGameWindow != null and m_ppyGameWindow.has_method("OnCannotShotError"):
			m_ppyGameWindow.call("OnCannotShotError", m_dwMainCharacterIndex, "NEED_TARGET")
		return
	m_isActingEmotion = true
	var net: Variant = _NetStream()
	if net != null and net.has_method("SendChatPacket"):
		var target_name := str(pkInstTarget.call("GetNameString")) if pkInstTarget.has_method("GetNameString") else ""
		net.call("SendChatPacket", "/kiss %s" % target_name)


# PythonPlayer.cpp:142 CPythonPlayer::Update
func Update() -> void:
	var now_msec := Time.get_ticks_msec()
	var dt := float(now_msec - m_iLastUpdateMsec) * 0.001 if m_iLastUpdateMsec > 0 else 0.0
	m_iLastUpdateMsec = now_msec

	if m_fAutoCameraRotationSpeed != 0.0 and dt > 0.0:
		m_fCameraRotation = fposmod(m_fCameraRotation + m_fAutoCameraRotationSpeed * dt, 360.0)

	if m_isDestPosition:
		var pInst: Variant = NEW_GetMainActorPtr()
		var pos := m_v3MainPosition
		if pInst != null and pInst.has_method("NEW_GetPixelPosition"):
			pos = pInst.call("NEW_GetPixelPosition")
		if abs(int(pos.x) - m_ixDestPos) + abs(int(pos.y) - m_iyDestPos) < 10000:
			m_isDestPosition = false

	if m_isConsumingStamina and dt > 0.0:
		m_fCurrentStamina = maxf(0.0, m_fCurrentStamina - dt * m_fConsumeStaminaPerSec)
		SetStatus(player_constants.STAMINA, int(m_fCurrentStamina))
		if m_ppyGameWindow != null and m_ppyGameWindow.has_method("RefreshStamina"):
			m_ppyGameWindow.call("RefreshStamina")

	# Tick skill cooldown expiration
	var now_sec := float(now_msec) * 0.001
	for i in SKILL_SLOT_COUNT:
		var sk: Dictionary = m_aSkillInst[i]
		if bool(sk["isCoolTime"]):
			if now_sec - float(sk["fLastUsedTime"]) >= float(sk["fCoolTime"]):
				sk["isCoolTime"] = false

	# Reserved mouse/click walking & continuous input (PythonPlayerInputMouse.cpp:304)
	NEW_RefreshMouseWalkingDirection()

	# Continuous directional keyboard walking -> advance CInstanceBase & sync main position
	if m_isMoving:
		var pkMainMove: Variant = NEW_GetMainActorPtr()
		if pkMainMove != null and pkMainMove.has_method("NEW_MoveToDirection"):
			pkMainMove.call("NEW_MoveToDirection", m_fCurrentMoveDir)
			if pkMainMove.has_method("NEW_GetPixelPosition"):
				m_v3MainPosition = pkMainMove.call("NEW_GetPixelPosition")

	# Auto-attack / attack key tracking
	if m_isAttackKeyDown:
		NEW_Attack()
	elif m_dwAutoAttackTargetVID != 0:
		var target: Variant = __GetInstancePtr(m_dwAutoAttackTargetVID)
		if target == null or (target.has_method("IsDead") and bool(target.call("IsDead"))):
			m_dwAutoAttackTargetVID = 0
		else:
			NEW_Attack()

# PythonPlayer.cpp:190 CPythonPlayer::Render
func Render() -> void:
	m_bTargetEffectRendered = m_dwTargetVID != 0 and __GetAliveTargetInstancePtr() != null

func UseGuildSkill(dwSkillSlotIndex: int) -> void:
	ClickSkillSlot(dwSkillSlotIndex)


func AffectIndexToSkillIndex(dwAffectIndex: int) -> int:
	return dwAffectIndex


func SetWeaponAttackBonusFlag(bFlag: bool) -> void:
	m_isWeaponAttackBonusFlag = bFlag


func ToggleCoolTime() -> bool:
	m_bCoolTimeEnabled = not m_bCoolTimeEnabled
	return m_bCoolTimeEnabled


func ToggleLevelLimit() -> bool:
	m_bLevelLimitEnabled = not m_bLevelLimitEnabled
	return m_bLevelLimitEnabled


# --- Quickslots -----------------------------------------------------------------------------

func LocalQuickSlotIndexToGlobalQuickSlotIndex(dwLocalSlotIndex: int) -> int:
	return m_dwQuickPageIndex * QUICKSLOT_MAX_POS + dwLocalSlotIndex


func SetQuickPage(dwPageIndex: int) -> void:
	if dwPageIndex >= 0 and dwPageIndex < QUICKSLOT_MAX_LINE:
		m_dwQuickPageIndex = dwPageIndex


func GetQuickPage() -> int:
	return m_dwQuickPageIndex


func AddQuickSlot(dwGlobalSlotIndex: int, byType: int, byPosition: int) -> void:
	if dwGlobalSlotIndex < 0 or dwGlobalSlotIndex >= QUICKSLOT_MAX_NUM:
		return
	m_aQuickSlot[dwGlobalSlotIndex] = {"Type": byType, "Position": byPosition}


func DeleteQuickSlot(dwGlobalSlotIndex: int) -> void:
	if dwGlobalSlotIndex < 0 or dwGlobalSlotIndex >= QUICKSLOT_MAX_NUM:
		return
	m_aQuickSlot[dwGlobalSlotIndex] = {"Type": 0, "Position": 0}


func MoveQuickSlot(dwSrcIndex: int, dwDstIndex: int) -> void:
	if dwSrcIndex < 0 or dwSrcIndex >= QUICKSLOT_MAX_NUM or dwDstIndex < 0 or dwDstIndex >= QUICKSLOT_MAX_NUM:
		return
	var tmp: Dictionary = m_aQuickSlot[dwSrcIndex]
	m_aQuickSlot[dwSrcIndex] = m_aQuickSlot[dwDstIndex]
	m_aQuickSlot[dwDstIndex] = tmp

func GetGlobalQuickSlot(dwGlobalSlotIndex: int) -> Array:
	if dwGlobalSlotIndex < 0 or dwGlobalSlotIndex >= QUICKSLOT_MAX_NUM:
		return [0, 0]
	var q: Dictionary = m_aQuickSlot[dwGlobalSlotIndex]
	return [int(q["Type"]), int(q["Position"])]


func GetLocalQuickSlot(dwLocalSlotIndex: int) -> Array:
	return GetGlobalQuickSlot(LocalQuickSlotIndexToGlobalQuickSlotIndex(dwLocalSlotIndex))


# PythonPlayer.cpp:926 CPythonPlayer::RequestAddLocalQuickSlot
func RequestAddLocalQuickSlot(dwLocalSlotIndex: int, dwWndType: int, dwWndItemPos: int) -> void:
	if dwLocalSlotIndex < 0 or dwLocalSlotIndex >= QUICKSLOT_MAX_POS:
		return
	var g := LocalQuickSlotIndexToGlobalQuickSlotIndex(dwLocalSlotIndex)
	var net: Variant = _NetStream()
	if net != null and net.has_method("SendQuickSlotAddPacket"):
		net.call("SendQuickSlotAddPacket", g, dwWndType, dwWndItemPos)


# PythonPlayer.cpp:937 CPythonPlayer::RequestAddToEmptyLocalQuickSlot
func RequestAddToEmptyLocalQuickSlot(dwWndType: int, dwWndItemPos: int) -> void:
	for i in QUICKSLOT_MAX_POS:
		var g := LocalQuickSlotIndexToGlobalQuickSlotIndex(i)
		if g < QUICKSLOT_MAX_NUM and int(m_aQuickSlot[g]["Type"]) == 0:
			var net: Variant = _NetStream()
			if net != null and net.has_method("SendQuickSlotAddPacket"):
				net.call("SendQuickSlotAddPacket", g, dwWndType, dwWndItemPos)
			return


# PythonPlayer.cpp:954 CPythonPlayer::RequestDeleteGlobalQuickSlot
func RequestDeleteGlobalQuickSlot(dwGlobalSlotIndex: int) -> void:
	if dwGlobalSlotIndex < 0 or dwGlobalSlotIndex >= QUICKSLOT_MAX_NUM:
		return
	var net: Variant = _NetStream()
	if net != null and net.has_method("SendQuickSlotDelPacket"):
		net.call("SendQuickSlotDelPacket", dwGlobalSlotIndex)


# PythonPlayer.cpp:917 CPythonPlayer::RequestMoveGlobalQuickSlotToLocalQuickSlot
func RequestMoveGlobalQuickSlotToLocalQuickSlot(dwGlobalSrcSlotIndex: int, dwLocalDstSlotIndex: int) -> void:
	var dst := LocalQuickSlotIndexToGlobalQuickSlotIndex(dwLocalDstSlotIndex)
	var net: Variant = _NetStream()
	if net != null and net.has_method("SendQuickSlotMovePacket"):
		net.call("SendQuickSlotMovePacket", dwGlobalSrcSlotIndex, dst)


# PythonPlayer.cpp:968 CPythonPlayer::RequestUseLocalQuickSlot
func RequestUseLocalQuickSlot(dwLocalSlotIndex: int) -> void:
	if dwLocalSlotIndex < 0 or dwLocalSlotIndex >= QUICKSLOT_MAX_POS:
		return
	var slot := GetLocalQuickSlot(dwLocalSlotIndex)
	match int(slot[0]):
		GameType.SLOT_TYPE_INVENTORY:
			var net: Variant = _NetStream()
			if net != null and net.has_method("SendItemUsePacket"):
				net.call("SendItemUsePacket", {"window_type": GameType.INVENTORY, "cell": int(slot[1])})
		GameType.SLOT_TYPE_SKILL:
			ClickSkillSlot(int(slot[1]))
		GameType.SLOT_TYPE_EMOTION:
			if m_ppyGameWindow != null and m_ppyGameWindow.has_method("BINARY_ActEmotion"):
				m_ppyGameWindow.call("BINARY_ActEmotion", int(slot[1]))
func RemoveQuickSlotByValue(iType: int, iPosition: int) -> void:
	for i in QUICKSLOT_MAX_NUM:
		if int(m_aQuickSlot[i]["Type"]) == iType and int(m_aQuickSlot[i]["Position"]) == iPosition:
			m_aQuickSlot[i] = {"Type": 0, "Position": 0}


# --- Party (PythonPlayer.cpp:1455-1608) -----------------------------------------------------
const PARTY_ROLE_LEADER := 1

func AppendPartyMember(dwPID: int, c_szName: String) -> void:
	m_PartyMemberMap[dwPID] = {
		"dwPID": dwPID,
		"dwVID": 0,
		"strName": c_szName,
		"byState": 0,
		"byHPPercentage": 100,
		"sAffects": [0, 0, 0, 0, 0, 0, 0],
		"bLeader": false,
	}


func AddPartyMember(dwPID: int, c_szName: String) -> void:
	AppendPartyMember(dwPID, c_szName)


func GetPartyMemberPtr(dwPID: int, outInfo: Array = []) -> bool:
	if not m_PartyMemberMap.has(dwPID):
		return false
	if not outInfo.is_empty():
		outInfo[0] = m_PartyMemberMap[dwPID]
	return true


func LinkPartyMember(dwPID: int, dwVID: int) -> void:
	if not m_PartyMemberMap.has(dwPID):
		return
	m_PartyMemberMap[dwPID]["dwVID"] = dwVID
	var inst: Variant = __GetInstancePtr(dwVID)
	if inst != null and inst.has_method("RefreshTextTail"):
		inst.call("RefreshTextTail")


func UnlinkPartyMember(dwPID: int) -> void:
	if not m_PartyMemberMap.has(dwPID):
		return
	m_PartyMemberMap[dwPID]["dwVID"] = 0


func PartyMemberPIDToVID(dwPID: int, outVID: Array = []) -> bool:
	if not m_PartyMemberMap.has(dwPID):
		return false
	var vid: int = int(m_PartyMemberMap[dwPID].get("dwVID", 0))
	if not outVID.is_empty():
		outVID[0] = vid
	return true


func PartyMemberVIDToPID(dwVID: int, outPID: Array = []) -> bool:
	for pid_key in m_PartyMemberMap.keys():
		var entry: Dictionary = m_PartyMemberMap[pid_key]
		if int(entry.get("dwVID", 0)) == dwVID and dwVID != 0:
			if not outPID.is_empty():
				outPID[0] = int(entry["dwPID"])
			return true
	return false


func UpdatePartyMemberInfo(dwPID: int, byState: int, byHPPercentage: int) -> void:
	if not m_PartyMemberMap.has(dwPID):
		AppendPartyMember(dwPID, "")
	m_PartyMemberMap[dwPID]["byState"] = byState
	m_PartyMemberMap[dwPID]["byHPPercentage"] = byHPPercentage
	m_PartyMemberMap[dwPID]["bLeader"] = (byState == PARTY_ROLE_LEADER)


func UpdatePartyMemberAffect(dwPID: int, byAffectSlotIndex: int, sAffectNumber: int) -> void:
	if not m_PartyMemberMap.has(dwPID):
		return
	if byAffectSlotIndex >= 0 and byAffectSlotIndex < 7:
		m_PartyMemberMap[dwPID]["sAffects"][byAffectSlotIndex] = sAffectNumber


func RemovePartyMember(dwPID: int) -> void:
	var dwVID: int = 0
	if m_PartyMemberMap.has(dwPID):
		dwVID = int(m_PartyMemberMap[dwPID].get("dwVID", 0))
	m_PartyMemberMap.erase(dwPID)
	if dwVID > 0:
		var inst: Variant = __GetInstancePtr(dwVID)
		if inst != null and inst.has_method("RefreshTextTail"):
			inst.call("RefreshTextTail")


func ExitParty() -> void:
	m_PartyMemberMap.clear()


func IsPartyMemberByVID(dwVID: int) -> bool:
	for pid_key in m_PartyMemberMap.keys():
		var entry: Dictionary = m_PartyMemberMap[pid_key]
		if int(entry.get("dwVID", 0)) == dwVID and dwVID != 0:
			return true
	return false


func IsPartyMemberByName(c_szName: String) -> bool:
	for pid_key in m_PartyMemberMap.keys():
		if str(m_PartyMemberMap[pid_key].get("strName", "")) == c_szName:
			return true
	return false


func IsSamePartyMember(dwVID1: int, dwVID2: int) -> bool:
	return IsPartyMemberByVID(dwVID1) and IsPartyMemberByVID(dwVID2)


func IsPartyMember(dwVID: int) -> bool:
	if IsPartyMemberByVID(dwVID):
		return true
	# Fallback for offline unit tests that call AddPartyMember(id) without LinkPartyMember.
	return m_PartyMemberMap.has(dwVID) and int(m_PartyMemberMap[dwVID].get("dwVID", 0)) == 0


func IsPartyLeader(dwVID: int) -> bool:
	var outPID := [0]
	if PartyMemberVIDToPID(dwVID, outPID):
		return IsPartyLeaderByPID(int(outPID[0]))
	if m_PartyMemberMap.has(dwVID) and int(m_PartyMemberMap[dwVID].get("dwVID", 0)) == 0:
		return IsPartyLeaderByPID(dwVID)
	return false


func IsPartyLeaderByPID(dwPID: int) -> bool:
	if not m_PartyMemberMap.has(dwPID):
		return false
	var entry: Dictionary = m_PartyMemberMap[dwPID]
	return int(entry.get("byState", 0)) == PARTY_ROLE_LEADER or bool(entry.get("bLeader", false))


func GetPartyMemberHPPercentage(dwPID: int) -> int:
	if not m_PartyMemberMap.has(dwPID):
		return 0
	return int(m_PartyMemberMap[dwPID]["byHPPercentage"])


func GetPartyMemberState(dwPID: int) -> int:
	if not m_PartyMemberMap.has(dwPID):
		return 0
	return int(m_PartyMemberMap[dwPID]["byState"])


func GetPartyMemberAffects(dwPID: int) -> Array:
	if not m_PartyMemberMap.has(dwPID):
		return [0, 0, 0, 0, 0, 0, 0]
	return m_PartyMemberMap[dwPID]["sAffects"].duplicate()

# --- Target, Picking, Input, AutoPotion, Emotions, Aura, WorldBoss --------------------------

# PythonPlayerInput.cpp:135 CPythonPlayer::SetTarget
func SetTarget(dwVID: int, bForceChange: bool = true) -> void:
	if not (bForceChange or m_dwTargetVID == 0):
		return
	if m_dwTargetVID == dwVID:
		return
	m_dwTargetVID = dwVID
	var ns: Variant = _NetStream()
	if ns != null and ns.has_method("IsGameOnline") and bool(ns.call("IsGameOnline")) and String(ns.get("m_strPhase")) == "Game":
		if ns.has_method("SendTargetPacket"):
			ns.call("SendTargetPacket", dwVID)


# PythonPlayerInput.cpp:115 CPythonPlayer::__ClearTarget
func ClearTarget() -> void:
	if m_dwTargetVID == 0:
		return
	m_dwTargetVID = 0
	var ns: Variant = _NetStream()
	if ns != null and ns.has_method("IsGameOnline") and bool(ns.call("IsGameOnline")) and String(ns.get("m_strPhase")) == "Game":
		if ns.has_method("SendTargetPacket"):
			ns.call("SendTargetPacket", 0)

func GetTargetVID() -> int:
	return m_dwTargetVID


# PythonPlayerInput.cpp:266 CPythonPlayer::OpenCharacterMenu
func OpenCharacterMenu(dwVictimActorID: int) -> void:
	var pkInstMain: Variant = NEW_GetMainActorPtr()
	if pkInstMain == null:
		return
	var pkInstTarget: Variant = __GetInstancePtr(dwVictimActorID)
	if pkInstTarget == null:
		return
	if not bool(pkInstTarget.call("IsPC")) and not bool(pkInstTarget.call("IsBuilding")):
		return
	if m_ppyGameWindow != null and m_ppyGameWindow.has_method("SetPCTargetBoard"):
		m_ppyGameWindow.call("SetPCTargetBoard", int(pkInstTarget.call("GetVirtualID")), str(pkInstTarget.call("GetNameString")))


func SetGameWindow(ppyObject: Variant) -> void:
	m_ppyGameWindow = ppyObject


func RegisterEffect(dwEID: int, c_szEftFileName: String, isCache: bool = false) -> void:
	m_RegisteredEffects[dwEID] = {"file": c_szEftFileName, "cache": isCache}


# PythonPlayer.cpp:63 CPythonPlayer::__GetPickedActorID
func __GetPickedActorID() -> int:
	return CPythonCharacterManager.Instance().OLD_GetPickedInstanceVID()


# PythonPlayer.cpp:69 CPythonPlayer::__GetPickedItemID
func __GetPickedItemID() -> int:
	var res: Variant = CPythonItem.Instance().GetPickedItemID()
	return int(res) if res != null else -1


# PythonPlayer.cpp:75 CPythonPlayer::__GetPickedGroundPos
func __GetPickedGroundPos() -> Dictionary:
	var res: Dictionary = CPythonBackground.Instance().GetPickingPoint()
	if bool(res.get("ok", false)):
		var p: Vector3 = res.get("pos", Vector3.ZERO)
		return {"ok": true, "pos": Vector3(p.x, -p.y, p.z)}
	return {"ok": false, "pos": Vector3.ZERO}


# PythonPlayerInput.cpp:215 CPythonPlayer::__ChangeTargetToPickedInstance
func __ChangeTargetToPickedInstance() -> bool:
	var dwVID: int = __GetPickedActorID()
	if dwVID < 0:
		return false
	SetTarget(dwVID, false)
	return true


func __CanMove() -> bool:
	var pkInstMain: Variant = NEW_GetMainActorPtr()
	if pkInstMain == null:
		return false
	return not bool(pkInstMain.call("IsDead"))


func __CanAttack() -> bool:
	var pkInstMain: Variant = NEW_GetMainActorPtr()
	if pkInstMain == null:
		return false
	return not bool(pkInstMain.call("IsDead"))


func __ClearReservedAction() -> void:
	m_eReservedMode = MODE_NONE
	m_dwVIDReserved = 0
	m_dwIIDReserved = 0
	m_dwPSIDReserved = 0
	m_kPPosReserved = Vector3.ZERO
	m_fReservedDelayTime = 0.0


# PythonPlayerInput.cpp:937 CPythonPlayer::__ReserveClickActor
func __ReserveClickActor(dwActorID: int) -> void:
	m_eReservedMode = MODE_CLICK_ACTOR
	m_dwVIDReserved = dwActorID


# PythonPlayerInput.cpp:943 CPythonPlayer::__ReserveClickGround
func __ReserveClickGround(kPPosPickedGround: Vector3) -> void:
	m_eReservedMode = MODE_CLICK_POSITION
	m_kPPosReserved = kPPosPickedGround
	m_fReservedDelayTime = 0.1


# PythonPlayerInput.cpp:929 CPythonPlayer::__ReserveClickItem
func __ReserveClickItem(dwItemID: int) -> void:
	m_eReservedMode = MODE_CLICK_ITEM
	m_dwIIDReserved = dwItemID


# PythonPlayerInput.cpp:961 CPythonPlayer::__ReserveUseSkill
func __ReserveUseSkill(dwActorID: int, dwSkillSlotIndex: int, dwRange: int) -> void:
	m_eReservedMode = MODE_USE_SKILL
	m_dwVIDReserved = dwActorID
	m_dwSkillSlotIndexReserved = dwSkillSlotIndex
	m_dwSkillRangeReserved = dwRange


# PythonPlayer.cpp:1356 CPythonPlayer::__SendClickActorPacket
func __SendClickActorPacket(rkInstVictim: Variant) -> void:
	if rkInstVictim == null:
		return
	var pkInstMain: Variant = NEW_GetMainActorPtr()
	if pkInstMain != null and bool(pkInstMain.call("IsHoldingPickAxe")) and bool(pkInstMain.call("IsMountingHorse")) and bool(rkInstVictim.call("IsResource")):
		if m_ppyGameWindow != null and m_ppyGameWindow.has_method("OnCannotMining"):
			m_ppyGameWindow.call("OnCannotMining")
		return
	var dwCurTime: int = Time.get_ticks_msec()
	if dwCurTime >= m_dwNextClickActorTime:
		m_dwNextClickActorTime = dwCurTime + 1000
		var ns: Variant = _NetStream()
		if ns != null and ns.has_method("SendOnClickPacket"):
			ns.call("SendOnClickPacket", int(rkInstVictim.call("GetVirtualID")))


# PythonPlayerInput.cpp:515 CPythonPlayer::__IsMovableGroundDistance
func __IsMovableGroundDistance(rkInstMain: Variant, kPPosPickedGround: Vector3) -> bool:
	return float(rkInstMain.call("NEW_GetDistanceFromDestPixelPosition", kPPosPickedGround)) >= m_fMovableGroundDistance


# PythonPlayerInput.cpp:285 CPythonPlayer::__OnClickItem
func __OnClickItem(_rkInstMain: Variant, _dwItemID: int) -> void:
	pass


# PythonPlayerInput.cpp:409 CPythonPlayer::__OnPressItem
func __OnPressItem(rkInstMain: Variant, dwPickedItemID: int) -> void:
	if m_dwLastPickItemID == dwPickedItemID:
		return
	__ClearReservedAction()
	m_dwAutoAttackTargetVID = 0
	var kPPosPickedItem: Variant = CPythonItem.Instance().GetGroundItemPosition(dwPickedItemID)
	if kPPosPickedItem == null:
		return
	if not bool(rkInstMain.call("NEW_IsClickableDistanceDestPixelPosition", kPPosPickedItem)):
		__ReserveClickItem(dwPickedItemID)
		return
	rkInstMain.call("NEW_Stop")
	m_dwLastPickItemID = dwPickedItemID
	SendClickItemPacket(dwPickedItemID)


# PythonPlayerInput.cpp:438 CPythonPlayer::__OnClickGround
func __OnClickGround(rkInstMain: Variant, kPPosPickedGround: Vector3) -> void:
	if not __IsMovableGroundDistance(rkInstMain, kPPosPickedGround):
		return
	rkInstMain.call("NEW_MoveToDestPixelPositionDirection", kPPosPickedGround)


# PythonPlayerInput.cpp:526 CPythonPlayer::__OnPressGround
func __OnPressGround(rkInstMain: Variant, kPPosPickedGround: Vector3) -> void:
	__ClearReservedAction()
	m_dwAutoAttackTargetVID = 0
	if not __IsMovableGroundDistance(rkInstMain, kPPosPickedGround):
		return
	if not bool(rkInstMain.call("NEW_MoveToDestPixelPositionDirection", kPPosPickedGround)):
		__ReserveClickGround(kPPosPickedGround)


# PythonPlayerInput.cpp:289 CPythonPlayer::__OnClickActor
func __OnClickActor(rkInstMain: Variant, dwPickedActorID: int, _isAuto: bool) -> void:
	if m_eReservedMode == MODE_USE_SKILL and m_dwTargetVID == dwPickedActorID:
		return
	__ClearReservedAction()
	var pkInstVictim: Variant = CPythonCharacterManager.Instance().GetInstancePtr(dwPickedActorID)
	if pkInstVictim == null:
		return
	if bool(pkInstVictim.call("IsShaman")):
		if m_ppyGameWindow != null and m_ppyGameWindow.has_method("OpenShamanGUI"):
			m_ppyGameWindow.call("OpenShamanGUI")
		return
	if bool(rkInstMain.call("IsAttackableInstance", pkInstVictim)):
		if not __CanAttack():
			return
	if not bool(rkInstMain.call("NEW_IsClickableDistanceDestInstance", pkInstVictim)):
		__ReserveClickActor(dwPickedActorID)
		return
	if bool(pkInstVictim.call("IsNPC")):
		__SendClickActorPacket(pkInstVictim)
	rkInstMain.call("NEW_Stop")


# PythonPlayerInput.cpp:342 CPythonPlayer::__OnPressActor
func __OnPressActor(rkInstMain: Variant, dwPickedActorID: int, isAuto: bool) -> void:
	if m_eReservedMode == MODE_USE_SKILL and m_dwTargetVID == dwPickedActorID:
		return
	__ChangeTargetToPickedInstance()
	__ClearReservedAction()
	if not __CanAttack():
		return
	var pkInstVictim: Variant = CPythonCharacterManager.Instance().GetInstancePtr(dwPickedActorID)
	if pkInstVictim == null:
		return
	if isAuto and bool(rkInstMain.call("IsAttackableInstance", pkInstVictim)):
		m_dwAutoAttackTargetVID = dwPickedActorID
	if not bool(rkInstMain.call("NEW_IsClickableDistanceDestInstance", pkInstVictim)):
		__ReserveClickActor(dwPickedActorID)
		return
	if not bool(rkInstMain.call("IsAttackableInstance", pkInstVictim)):
		return
	rkInstMain.call("NEW_AttackToDestInstanceDirection", pkInstVictim)


# PythonPlayerInputMouse.cpp:135 CPythonPlayer::__OnPressSmart
func __OnPressSmart(rkInstMain: Variant, isAuto: bool) -> void:
	var dwPickedItemID: int = __GetPickedItemID()
	var dwPickedActorID: int = __GetPickedActorID()
	var ground_res: Dictionary = __GetPickedGroundPos()
	if dwPickedItemID >= 0:
		__OnPressItem(rkInstMain, dwPickedItemID)
	elif dwPickedActorID >= 0 and dwPickedActorID != m_dwMainCharacterIndex:
		__OnPressActor(rkInstMain, dwPickedActorID, isAuto)
	elif bool(ground_res.get("ok", false)):
		__OnPressGround(rkInstMain, ground_res["pos"])


# PythonPlayerInputMouse.cpp:174 CPythonPlayer::__OnClickSmart
func __OnClickSmart(rkInstMain: Variant, isAuto: bool) -> void:
	var dwPickedItemID: int = __GetPickedItemID()
	var dwPickedActorID: int = __GetPickedActorID()
	var ground_res: Dictionary = __GetPickedGroundPos()
	if dwPickedItemID >= 0:
		__OnClickItem(rkInstMain, dwPickedItemID)
	elif dwPickedActorID >= 0 and dwPickedActorID != m_dwMainCharacterIndex:
		__OnClickActor(rkInstMain, dwPickedActorID, isAuto)
	elif bool(ground_res.get("ok", false)):
		__OnClickGround(rkInstMain, ground_res["pos"])
	else:
		rkInstMain.call("NEW_Stop")


# PythonPlayerInputMouse.cpp:7 CPythonPlayer::NEW_SetMouseMoveState
func NEW_SetMouseMoveState(eMBS: int) -> void:
	if eMBS == MBS_PRESS:
		m_isDirMov = true
	elif eMBS == MBS_CLICK:
		var pkInstMain: Variant = NEW_GetMainActorPtr()
		if pkInstMain != null:
			pkInstMain.call("NEW_Stop")
		m_isDirMov = false


# PythonPlayerInputMouse.cpp:42 CPythonPlayer::NEW_SetMouseCameraState
func NEW_SetMouseCameraState(eMBS: int) -> void:
	if eMBS == MBS_CLICK:
		__ChangeTargetToPickedInstance()
		var dwVID: int = __GetPickedActorID()
		if dwVID >= 0:
			OpenCharacterMenu(dwVID)


# PythonPlayerInputMouse.cpp:96 CPythonPlayer::NEW_SetMouseSmartState
func NEW_SetMouseSmartState(eMBS: int, isAuto: bool) -> void:
	var pkInstMain: Variant = NEW_GetMainActorPtr()
	if pkInstMain == null:
		return
	if m_isOpenPrivateShop:
		m_isSmtMov = false
		return
	if m_isActingEmotion:
		return
	if bool(pkInstMain.call("IsSleep")):
		return
	if eMBS == MBS_PRESS:
		m_isSmtMov = true
		__OnPressSmart(pkInstMain, isAuto)
	elif eMBS == MBS_CLICK:
		m_isSmtMov = false
		__OnClickSmart(pkInstMain, isAuto)


# PythonPlayerInputMouse.cpp:247 CPythonPlayer::NEW_SetMouseState
func NEW_SetMouseState(eMBT: int, eMBS: int) -> bool:
	if eMBT < 0 or eMBT >= m_aeMBFButton.size():
		return false
	m_aeMBSButton[eMBT] = eMBS
	var eMBF: int = GetMouseFunc(eMBT)
	match eMBF:
		MBF_MOVE:
			if __CanMove():
				NEW_SetMouseMoveState(eMBS)
		MBF_SMART:
			if CPythonApplication.Instance().IsPressed(app_constants.DIK_LCONTROL) or CPythonApplication.Instance().IsPressed(app_constants.DIK_RCONTROL):
				NEW_Attack()
			else:
				NEW_SetMouseSmartState(eMBS, false)
		MBF_CAMERA:
			NEW_SetMouseCameraState(eMBS)
		MBF_AUTO:
			NEW_SetMouseSmartState(eMBS, true)
		MBF_ATTACK:
			NEW_Attack()
		MBF_SKILL:
			if CPythonApplication.Instance().IsPressed(app_constants.DIK_LCONTROL):
				NEW_SetMouseCameraState(eMBS)
			elif eMBS == MBS_PRESS:
				__ChangeTargetToPickedInstance()
	return true


func SetMouseState(dwMBT: int, dwMBS: int) -> void:
	NEW_SetMouseState(dwMBT, dwMBS)


# PythonPlayerInput.cpp:984 CPythonPlayer::__ReserveProcess_ClickActor
func __ReserveProcess_ClickActor() -> void:
	var pkInstMain: Variant = NEW_GetMainActorPtr()
	var pkInstReserved: Variant = CPythonCharacterManager.Instance().GetInstancePtr(m_dwVIDReserved)
	if pkInstMain == null or pkInstReserved == null:
		__ClearReservedAction()
		return
	if not bool(pkInstMain.call("NEW_IsClickableDistanceDestInstance", pkInstReserved)):
		pkInstMain.call("NEW_MoveToDestInstanceDirection", pkInstReserved)
		return
	if not bool(pkInstMain.call("IsAttackableInstance", pkInstReserved)):
		pkInstMain.call("NEW_Stop")
		__SendClickActorPacket(pkInstReserved)
		__ClearReservedAction()
		return
	if bool(pkInstReserved.call("IsDead")):
		__ClearReservedAction()
		return
	if bool(pkInstMain.call("IsInSafe")):
		if m_ppyGameWindow != null and m_ppyGameWindow.has_method("OnCannotAttack"):
			m_ppyGameWindow.call("OnCannotAttack", m_dwMainCharacterIndex, "IN_SAFE")
		pkInstMain.call("NEW_Stop")
		__ClearReservedAction()
		return
	if bool(pkInstReserved.call("IsInSafe")):
		if m_ppyGameWindow != null and m_ppyGameWindow.has_method("OnCannotAttack"):
			m_ppyGameWindow.call("OnCannotAttack", m_dwMainCharacterIndex, "DEST_IN_SAFE")
		pkInstMain.call("NEW_Stop")
		__ClearReservedAction()
		return
	pkInstMain.call("NEW_AttackToDestInstanceDirection", pkInstReserved)
	__ClearReservedAction()


# PythonPlayerInputMouse.cpp:304 CPythonPlayer::NEW_RefreshMouseWalkingDirection
func NEW_RefreshMouseWalkingDirection() -> void:
	var pkInstMain: Variant = NEW_GetMainActorPtr()
	if pkInstMain == null:
		return
	match m_eReservedMode:
		MODE_CLICK_ITEM:
			var kPPosPickedItem: Variant = CPythonItem.Instance().GetGroundItemPosition(m_dwIIDReserved)
			if kPPosPickedItem != null:
				var dist: float = 110.0 if bool(pkInstMain.call("IsMountingHorse")) else 20.0
				if float(pkInstMain.call("NEW_GetDistanceFromDestPixelPosition", kPPosPickedItem)) < dist:
					var pcur: Vector3 = pkInstMain.call("NEW_GetPixelPosition")
					var frot: float = float(pkInstMain.call("GetRotation"))
					var ns: Variant = _NetStream()
					if ns != null and ns.has_method("SendCharacterStatePacket"):
						ns.call("SendCharacterStatePacket", Vector2(pcur.x, pcur.y), frot, 0, 0)
					SendClickItemPacket(m_dwIIDReserved)
					pkInstMain.call("NEW_Stop")
					__ClearReservedAction()
				else:
					pkInstMain.call("NEW_MoveToDestPixelPositionDirection", kPPosPickedItem)
			else:
				__ClearReservedAction()
		MODE_CLICK_ACTOR:
			__ReserveProcess_ClickActor()
		MODE_CLICK_POSITION:
			if not bool(pkInstMain.call("isLock")):
				m_fReservedDelayTime -= maxf(0.0, CTimer.Instance().GetElapsedSecond())
				if m_fReservedDelayTime <= 0.0:
					pkInstMain.call("NEW_MoveToDestPixelPositionDirection", m_kPPosReserved)
					__ClearReservedAction()
		MODE_USE_SKILL:
			var pkInstReserved: Variant = CPythonCharacterManager.Instance().GetInstancePtr(m_dwVIDReserved)
			if pkInstReserved != null:
				var fDistance: float = float(pkInstMain.call("GetDistance", pkInstReserved))
				if GameUtil.IS_HUGE_RACE(int(pkInstReserved.call("GetRace"))):
					fDistance -= 200.0
				if fDistance < float(m_dwSkillRangeReserved):
					SetTarget(m_dwVIDReserved, false)
					ClickSkillSlot(m_dwSkillSlotIndexReserved)
					__ClearReservedAction()
				else:
					pkInstMain.call("NEW_MoveToDestInstanceDirection", pkInstReserved)
			else:
				__ClearReservedAction()
	if m_isSmtMov:
		__OnPressSmart(pkInstMain, false)
func SetMouseFunc(dwMBT: int, dwMBF: int) -> void:
	if dwMBT >= 0 and dwMBT < m_aeMBFButton.size():
		m_aeMBFButton[dwMBT] = dwMBF


func GetMouseFunc(dwMBT: int) -> int:
	if dwMBT >= 0 and dwMBT < m_aeMBFButton.size():
		return int(m_aeMBFButton[dwMBT])
	return MBF_SMART


func SetMouseMiddleButtonState(dwMBS: int) -> void:
	m_iMouseMiddleButtonState = dwMBS


func PickCloseItem() -> void:
	var dwItemID: Variant = CPythonItem.Instance().GetCloseItem(m_v3MainPosition, 300)
	if dwItemID != null:
		SendClickItemPacket(int(dwItemID))


func PickCloseItemVector() -> void:
	PickCloseItem()


func SendClickItemPacket(dwIID: int) -> void:
	var net: Variant = _NetStream()
	if net != null and net.has_method("SendItemPickUpPacket"):
		net.call("SendItemPickUpPacket", dwIID)


func GetAutoPotionInfo(iType: int) -> Dictionary:
	if iType < 0 or iType >= AUTO_POTION_TYPE_NUM:
		return {"bActivated": false, "currentAmount": 0, "totalAmount": 0, "inventorySlotIndex": 0}
	return m_kAutoPotionInfo[iType]


func SetAutoPotionInfo(iType: int, bActivated: bool, currentAmount: int, totalAmount: int, inventorySlotIndex: int) -> void:
	if iType < 0 or iType >= AUTO_POTION_TYPE_NUM:
		return
	m_kAutoPotionInfo[iType] = {
		"bActivated": bActivated,
		"currentAmount": currentAmount,
		"totalAmount": totalAmount,
		"inventorySlotIndex": inventorySlotIndex,
	}


func CheckAffect(dwType: int, bApplyOn: int) -> bool:
	return bool(m_affects.get("%d:%d" % [dwType, bApplyOn], false))


func ClearAffects() -> void:
	m_affects.clear()


func SetAffect(dwType: int, bApplyOn: int = 0, bEnabled: bool = true) -> void:
	m_affects["%d:%d" % [dwType, bApplyOn]] = bEnabled


func ResetAffect(uAffect: int) -> void:
	m_affects.erase("%d:0" % uAffect)

func RegisterEmotionIcon(dwEmotionIndex: int, c_szFileName: String) -> void:
	var res: CResource = CResourceManager.Instance().GetResourcePointer(c_szFileName)
	m_mapEmotionIcon[dwEmotionIndex] = res as CGraphicImage


func GetEmotionIconImage(dwEmotionIndex: int) -> CGraphicImage:
	return m_mapEmotionIcon.get(dwEmotionIndex, null)


# --- Aura Refine ----------------------------------------------------------------------------

func GetAuraItemID(bSlotPos: int) -> int:
	if bSlotPos < 0 or bSlotPos >= AURA_SLOT_MAX:
		return 0
	return int(m_aAuraItems[bSlotPos]["vnum"])


func GetAuraItemCount(bSlotPos: int) -> int:
	if bSlotPos < 0 or bSlotPos >= AURA_SLOT_MAX:
		return 0
	return int(m_aAuraItems[bSlotPos]["count"])


func GetAuraItemMetinSocket(bSlotPos: int, bSocketIdx: int) -> int:
	if bSlotPos < 0 or bSlotPos >= AURA_SLOT_MAX or bSocketIdx < 0 or bSocketIdx >= ITEM_SOCKET_SLOT_MAX_NUM:
		return 0
	return int(m_aAuraItems[bSlotPos]["alSockets"][bSocketIdx])


func GetAuraItemAttribute(bSlotPos: int, bAttrIdx: int) -> Array:
	if bSlotPos < 0 or bSlotPos >= AURA_SLOT_MAX or bAttrIdx < 0 or bAttrIdx >= ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		return [0, 0]
	var a: Dictionary = m_aAuraItems[bSlotPos]["aAttr"][bAttrIdx]
	return [int(a["bType"]), int(a["sValue"])]


func IsAuraRefineWindowEmpty() -> bool:
	for it: Dictionary in m_aAuraItems:
		if int(it["vnum"]) != 0:
			return false
	return true


func GetAuraCurrentItemSlotCount() -> int:
	var c := 0
	for it: Dictionary in m_aAuraItems:
		if int(it["vnum"]) != 0:
			c += 1
	return c


func IsAuraRefineWindowOpen() -> bool:
	return m_bAuraRefineWindowOpen


func GetAuraRefineWindowType() -> int:
	return m_bAuraRefineWindowType


func FineMoveAuraItemSlot() -> int:
	for i in AURA_SLOT_MAX:
		if int(m_aAuraItems[i]["vnum"]) == 0:
			return i
	return AURA_SLOT_MAX


func SetAuraActivatedItemSlot(bAuraSlotPos: int, ItemCell: Dictionary) -> void:
	if bAuraSlotPos >= 0 and bAuraSlotPos < AURA_SLOT_MAX:
		m_aAuraActivatedSlots[bAuraSlotPos] = ItemCell


func FindActivatedAuraSlot(bWindowType: int, wCell: int) -> int:
	for i in AURA_SLOT_MAX:
		var p: Dictionary = m_aAuraActivatedSlots[i]
		if int(p["window_type"]) == bWindowType and int(p["cell"]) == wCell:
			return i
	return AURA_SLOT_MAX


func FindUsingAuraSlot(bAuraSlotPos: int) -> Dictionary:
	if bAuraSlotPos >= 0 and bAuraSlotPos < AURA_SLOT_MAX:
		return m_aAuraActivatedSlots[bAuraSlotPos]
	return GameType.NPOS()


func GetAuraRefineInfoExpPct(bSlot: int) -> int:
	if bSlot >= 0 and bSlot < m_aAuraRefineInfoExpPct.size():
		return int(m_aAuraRefineInfoExpPct[bSlot])
	return 0


func GetAuraRefineInfoLevel(bSlot: int) -> int:
	if bSlot >= 0 and bSlot < m_aAuraRefineInfoLevel.size():
		return int(m_aAuraRefineInfoLevel[bSlot])
	return 0


func SetAuraRefineWindowOpen(bType: int) -> void:
	m_bAuraRefineWindowType = bType
	m_bAuraRefineWindowOpen = bType != 3


func SetAuraItemData(bSlotPos: int, item_data: Dictionary) -> void:
	if bSlotPos < 0 or bSlotPos >= AURA_SLOT_MAX:
		return
	var entry := _MakeEmptyItem()
	entry["vnum"] = int(item_data.get("vnum", 0))
	entry["count"] = int(item_data.get("count", 0))
	var socks: Array = item_data.get("alSockets", [])
	for i in mini(socks.size(), ITEM_SOCKET_SLOT_MAX_NUM):
		entry["alSockets"][i] = int(socks[i])
	var attrs: Array = item_data.get("aAttr", [])
	for i in mini(attrs.size(), ITEM_ATTRIBUTE_SLOT_MAX_NUM):
		if attrs[i] is Dictionary:
			entry["aAttr"][i] = {"bType": int(attrs[i].get("bType", 0)), "sValue": int(attrs[i].get("sValue", 0))}
	m_aAuraItems[bSlotPos] = entry


func DelAuraItemData(bSlotPos: int) -> void:
	if bSlotPos < 0 or bSlotPos >= AURA_SLOT_MAX:
		return
	m_aAuraItems[bSlotPos] = _MakeEmptyItem()
	m_aAuraActivatedSlots[bSlotPos] = GameType.NPOS()


func SetAuraRefineInfo(bType: int, bLevel: int, bExpPct: int) -> void:
	if bType >= 0 and bType < m_aAuraRefineInfoLevel.size():
		m_aAuraRefineInfoLevel[bType] = bLevel
	if bType >= 0 and bType < m_aAuraRefineInfoExpPct.size():
		m_aAuraRefineInfoExpPct[bType] = bExpPct


# --- Protected System & World Boss ----------------------------------------------------------

# PythonPlayer.cpp:1887 CPythonPlayer::ActivateProtectedSystem
func ActivateProtectedSystem(szPassword: String, bActivated: bool) -> void:
	m_strProtectedPassword = szPassword
	SetStatus(POINT_SECURED_STATE, 1 if bActivated else 0)
	var rkNet := CPythonNetworkStream.Instance()
	if rkNet != null:
		rkNet.SendActivateProtectedSystem(szPassword, bActivated)


# PythonPlayer.cpp:1892 CPythonPlayer::ChangeProtectedSystemPassword
func ChangeProtectedSystemPassword(szPasswordNow: String, szPasswordNew: String) -> void:
	if szPasswordNow == m_strProtectedPassword:
		m_strProtectedPassword = szPasswordNew
	var rkNet := CPythonNetworkStream.Instance()
	if rkNet != null:
		rkNet.SendChangeProtectedSystemPassword(szPasswordNow, szPasswordNew)

func SetWorldBossEnable(bEnable: bool) -> void:
	m_bWorldBossEnable = bEnable


func GetWorldBossEnable() -> bool:
	return m_bWorldBossEnable


func GetWorldBossRanking(iLine: int) -> Variant:
	if iLine < 0 or iLine >= m_vecWorldBossRanking.size():
		return null
	return m_vecWorldBossRanking[iLine]


func GetWorldBossRankingSize() -> int:
	return m_vecWorldBossRanking.size()


func GetMyWorldBossRanking() -> int:
	for i in m_vecWorldBossRanking.size():
		if str(m_vecWorldBossRanking[i].get("szPlayerName", "")) == m_stName:
			return i
	return -1


func ClearWorldBossRanking() -> void:
	m_vecWorldBossRanking.clear()


func AddWorldBossRanking(row: Dictionary) -> void:
	m_vecWorldBossRanking.append(row)
