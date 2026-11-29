# GameLib/ItemData.cpp: CItemData, one row of the item proto with the client's own data (icon,
# models, description, scale tables). The enums of ItemData.h are the "item" module constants
# (modules/constants/item_constants.gd), so this class extends them; the ones the module does
# not export are declared below with their ItemData.h line.
#
# TItemTable (ItemData.h:716 SItemTable_r156) is a Dictionary keyed by the C field names. The
# drawing members (model things, LOD, attaching data, the aura effect) are kept as file names;
# nothing here draws.
class_name CItemData
extends item_constants

# ItemData.h:15-20
const ITEM_LIMIT_MAX_NUM := 2
const ITEM_VALUES_MAX_NUM := 6
const ITEM_SMALL_DESCR_MAX_LEN := 256
# ItemData.h:27
const ITEM_SHINING_MAX_COUNT := 3
# ItemData.h:199-208
# ItemData.h:229 EWeaponSubTypes
const WEAPON_NONE := WEAPON_NUM_TYPES + 1
const WEDDING_TUXEDO1 := 11901
const WEDDING_TUXEDO2 := 11902
const WEDDING_BRIDE_DRESS1 := 11903
const WEDDING_BRIDE_DRESS2 := 11904
const WEDDING_TUXEDO3 := 11911
const WEDDING_TUXEDO4 := 11912
const WEDDING_BRIDE_DRESS3 := 11913
const WEDDING_BRIDE_DRESS4 := 11914
const WEDDING_BOUQUET1 := 50201
const WEDDING_BOUQUET2 := 50202
# ItemData.h:266-284 ECostumeSubTypes
const COSTUME_BODY := 0
const COSTUME_HAIR := 1
const COSTUME_MOUNT := 2
const COSTUME_SASH := 3
const COSTUME_WEAPON := 4
const COSTUME_AURA := 5
const COSTUME_PET := 6
# COSTUME_SASH_SKIN (7) is not redeclared: item_constants holds the module's slot constant of
# the same name (209), PythonItemModule.cpp:937.
# ItemData.h:289-345 EUseSubTypes, the members the module does not export.
const USE_BUCKET := 15
const USE_POTION_CONTINUE := 16
const USE_CLEAN_SOCKET := 17
const USE_CHANGE_ATTRIBUTE := 18
const USE_ADD_ATTRIBUTE := 19
const USE_ADD_ACCESSORY_SOCKET := 20
const USE_PUT_INTO_ACCESSORY_SOCKET := 21
const USE_ADD_ATTRIBUTE2 := 22
const USE_RECIPE := 23
const USE_CHANGE_ATTRIBUTE2 := 24
const USE_BIND := 25
const USE_UNBIND := 26
const USE_PUT_INTO_BELT_SOCKET := 29
const USE_PUT_INTO_RING_SOCKET := 30
const USE_CHANGE_COSTUME_ATTR := 31
const USE_RESET_COSTUME_ATTR := 32
const USE_UNK33 := 33
const USE_CHANGE_ATTRIBUTE_PLUS := 34
const USE_ELEMENT_UPGRADE := 36
const USE_ELEMENT_DOWNGRADE := 37
const USE_ELEMENT_CHANGE := 38
const USE_UNLOCK_SHAMAN := 47
# ItemData.h:416-430 EItemFlag
const ITEM_FLAG_REFINEABLE := 1 << 0
const ITEM_FLAG_SAVE := 1 << 1
const ITEM_FLAG_STACKABLE := 1 << 2
const ITEM_FLAG_COUNT_PER_1GOLD := 1 << 3
const ITEM_FLAG_SLOW_QUERY := 1 << 4
const ITEM_FLAG_MAKECOUNT := 1 << 7
const ITEM_FLAG_IRREMOVABLE := 1 << 8
const ITEM_FLAG_QUEST_USE := 1 << 10
const ITEM_FLAG_QUEST_USE_MULTIPLE := 1 << 11
const ITEM_FLAG_UNUSED03 := 1 << 12
const ITEM_FLAG_LOG := 1 << 13
const ITEM_FLAG_APPLICABLE := 1 << 14
# GameLib/GameType.h:30 NRaceData::EJobs
const JOB_WARRIOR := 0
const JOB_ASSASSIN := 1
const JOB_SURA := 2
const JOB_SHAMAN := 3

const c_szDefaultDropModel := "d:/ymir work/item/etc/item_bag.gr2"

# PythonApplicationModule.cpp:12 TWOHANDED_WEWAPON_ATT_SPEED_DECREASE_VALUE, the global the item
# and player modules subtract from a two-handed weapon's attack speed. It is kept here until the
# app module's SetTwoHandedWeaponAttSpeedDecreaseValue (PythonApplicationModule.cpp:150) is
# ported; that port sets this variable.
static var TWOHANDED_WEWAPON_ATT_SPEED_DECREASE_VALUE := 0

var m_strModelFileName := ""
var m_strSubModelFileName := ""
var m_strDropModelFileName := ""
var m_strIconFileName := ""
var m_strDescription := ""
var m_strSummary := ""
var m_strLODModelFileNameVector: Array = []
var m_pIconImage: CResource = null
var m_ItemTable: Dictionary = {}
# ItemData.h:883 TItemStackAttrTable
var m_ItemStackAttrTable: Dictionary = {}
# ItemData.h:875 TScaleTable: ten SScaleInfo
var m_ScaleTable: Array = []
# ItemData.h:102 TAuraScaleTable: v3MeshScale[sex][job], fParticleScale[sex][job]
var m_AuraScaleTable: Dictionary = {}
var m_dwAuraEffectID := 0
var m_strAuraEffectFileName := ""
# ItemData.h:975 szShinings[ITEM_SHINING_MAX_COUNT]
var m_ItemShiningTable: Array = []


# ItemData.cpp:667 CItemData::CItemData
func _init() -> void:
	Clear()


# ItemData.cpp:12 CItemData::New
static func New() -> CItemData:
	return CItemData.new()


## An empty TItemTable (`= {0}`).
static func MakeItemTable() -> Dictionary:
	var aLimits: Array = []
	for i in ITEM_LIMIT_MAX_NUM:
		aLimits.append({"bType": 0, "lValue": 0})
	var aApplies: Array = []
	for i in ITEM_APPLY_MAX_NUM:
		aApplies.append({"bType": 0, "lValue": 0})
	return {
		"dwVnum": 0, "dwVnumRange": 0, "szName": "", "szLocaleName": "", "bType": 0,
		"bSubType": 0, "bWeight": 0, "bSize": 0, "dwAntiFlags": 0, "dwFlags": 0,
		"dwWearFlags": 0, "dwImmuneFlag": 0, "dwIBuyItemPrice": 0, "dwISellItemPrice": 0,
		"aLimits": aLimits, "aApplies": aApplies, "alValues": [0, 0, 0, 0, 0, 0],
		"alSockets": [0, 0, 0], "dwRefinedVnum": 0, "wRefineSet": 0,
		"bAlterToMagicItemPct": 0, "bSpecular": 0, "bGainSocketPct": 0,
	}


## ItemData.h:891 SItemStackAttr::SItemStackAttr: every array zeroed.
static func MakeItemStackAttrTable() -> Dictionary:
	return {
		"TypeBonus": [0, 0, 0], "BonusType": [0, 0, 0], "BonusRewardProgress": [0, 0, 0],
		"BonusMaxStack": [0, 0, 0], "GetBonusVnum": [0, 0, 0],
	}


# ItemData.cpp:25 CItemData::SetAuraScaleTableData
func SetAuraScaleTableData(byJob: int, bySex: int, fMeshScaleX: float, fMeshScaleY: float,
		fMeshScaleZ: float, fParticleScale: float) -> void:
	m_AuraScaleTable["v3MeshScale"][bySex][byJob] = Vector3(fMeshScaleX, fMeshScaleY, fMeshScaleZ)
	m_AuraScaleTable["fParticleScale"][bySex][byJob] = fParticleScale


# ItemData.cpp:33 CItemData::GetAuraMeshScaleVector
func GetAuraMeshScaleVector(byJob: int, bySex: int) -> Vector3:
	return m_AuraScaleTable["v3MeshScale"][bySex][byJob]


# ItemData.cpp:38 CItemData::GetAuraParticleScale
func GetAuraParticleScale(byJob: int, bySex: int) -> float:
	return m_AuraScaleTable["fParticleScale"][bySex][byJob]


# ItemData.cpp:43 CItemData::SetAuraEffectID. The effect is registered by the effect manager,
# which is not ported; the file name is kept for it.
func SetAuraEffectID(szAuraEffectPath: String) -> void:
	m_strAuraEffectFileName = szAuraEffectPath


# ItemData.h:117 CItemData::GetAuraEffectID
func GetAuraEffectID() -> int:
	return m_dwAuraEffectID


# ItemData.cpp:73 CItemData::GetIconImage
func GetIconImage() -> CResource:
	if m_pIconImage == null and not m_strIconFileName.is_empty():
		__SetIconImage(m_strIconFileName)
	return m_pIconImage


# ItemData.cpp:121 CItemData::SetSummary
func SetSummary(c_rstSumm: String) -> void:
	m_strSummary = c_rstSumm


# ItemData.cpp:126 CItemData::SetDescription
func SetDescription(c_rstDesc: String) -> void:
	m_strDescription = c_rstDesc


# ItemData.cpp:183 CItemData::SetDefaultItemData
func SetDefaultItemData(c_szIconFileName: String, c_szModelFileName: Variant = null) -> void:
	if c_szModelFileName != null:
		m_strModelFileName = c_szModelFileName
		m_strDropModelFileName = c_szModelFileName
	else:
		m_strModelFileName = ""
		m_strDropModelFileName = c_szDefaultDropModel
	m_strIconFileName = c_szIconFileName
	m_strSubModelFileName = ""
	m_strDescription = ""
	m_strSummary = ""
	m_ItemTable["alSockets"] = [0, 0, 0]
	__LoadFiles()


# ItemData.cpp:205 CItemData::__LoadFiles: loads the model things. Models are drawn by the
# character port; the file names stay in the members above.
func __LoadFiles() -> void:
	pass


# ItemData.cpp:232 CItemData::__SetIconImage
func __SetIconImage(c_szFileName: String) -> void:
	var rkResMgr := CResourceManager.Instance()
	if not rkResMgr.IsFileExist(c_szFileName):
		push_error("%s [optimizare-prodomo-error] CItemData::__SetIconImage" % c_szFileName)
		m_pIconImage = null
		const c_szAlterIconImage := "icon/item/27995.tga"
		if rkResMgr.IsFileExist(c_szAlterIconImage):
			m_pIconImage = rkResMgr.GetResourcePointer(c_szAlterIconImage)
	elif m_pIconImage == null:
		m_pIconImage = rkResMgr.GetResourcePointer(c_szFileName)


# ItemData.cpp:248 CItemData::SetItemTableData (a memcpy: the row is copied, not shared)
func SetItemTableData(pItemTable: Dictionary) -> void:
	m_ItemTable = pItemTable.duplicate(true)


# ItemData.cpp:254 CItemData::SetItemScale
func SetItemScale(strJob: String, strSex: String, strScaleX: String, strScaleY: String,
		strScaleZ: String, strPositionX: String, strPositionY: String,
		strPositionZ: String) -> void:
	# Defect: the original leaves dwPos uninitialised for a job it does not name and then
	# writes tInfo[garbage]; such a line is skipped here.
	var dwPos := -1
	if strJob == "JOB_WARRIOR":
		dwPos = JOB_WARRIOR
	elif strJob == "JOB_ASSASSIN":
		dwPos = JOB_ASSASSIN
	elif strJob == "JOB_SURA":
		dwPos = JOB_SURA
	elif strJob == "JOB_SHAMAN":
		dwPos = JOB_SHAMAN
	if dwPos < 0:
		push_error("CItemData::SetItemScale: unknown job %s" % strJob)
		return
	dwPos += 1
	if strSex == "F":
		dwPos += 5
	var info: Dictionary = m_ScaleTable[dwPos]
	info["fScaleX"] = strScaleX.to_float() / 100.0
	info["fScaleY"] = strScaleY.to_float() / 100.0
	info["fScaleZ"] = strScaleZ.to_float() / 100.0
	info["fPositionX"] = strPositionX.to_float() * 100.0
	info["fPositionY"] = strPositionY.to_float() * 100.0
	info["fPositionZ"] = strPositionZ.to_float() * 100.0


# ItemData.cpp:278 CItemData::GetItemScale: [fScaleX, fScaleY, fScaleZ, fPositionX, fPositionY,
# fPositionZ].
func GetItemScale(dwPos: int) -> Array:
	var info: Dictionary = m_ScaleTable[dwPos]
	return [info["fScaleX"], info["fScaleY"], info["fScaleZ"], info["fPositionX"],
			info["fPositionY"], info["fPositionZ"]]


# ItemData.cpp:290 CItemData::GetTable
func GetTable() -> Dictionary:
	return m_ItemTable


# ItemData.cpp:297 CItemData::GetItemStackAttrTable (returned by value)
func GetItemStackAttrTable() -> Dictionary:
	return m_ItemStackAttrTable.duplicate(true)


# ItemData.cpp:302 CItemData::SetItemStackAttrTable
func SetItemStackAttrTable(pTable: Dictionary) -> void:
	m_ItemStackAttrTable = pTable.duplicate(true)


# ItemData.cpp:308 CItemData::GetIndex
func GetIndex() -> int:
	return m_ItemTable["dwVnum"]


# ItemData.cpp:313 CItemData::GetName: the locale name.
func GetName() -> String:
	return m_ItemTable["szLocaleName"]


# ItemData.cpp:318 CItemData::GetDescription
func GetDescription() -> String:
	return m_strDescription


# ItemData.cpp:323 CItemData::GetSummary
func GetSummary() -> String:
	return m_strSummary


# ItemData.cpp:329 CItemData::GetType
func GetType() -> int:
	return m_ItemTable["bType"]


# ItemData.cpp:334 CItemData::GetSubType
func GetSubType() -> int:
	return m_ItemTable["bSubType"]


# ItemData.cpp:341 CItemData::GetUseTypeString
func GetUseTypeString() -> String:
	if GetType() != ITEM_TYPE_USE:
		return "NOT_USE_TYPE"
	match GetSubType():
		USE_TUNING: return "USE_TUNING"
		USE_DETACHMENT: return "USE_DETACHMENT"
		USE_CLEAN_SOCKET: return "USE_CLEAN_SOCKET"
		USE_CHANGE_ATTRIBUTE: return "USE_CHANGE_ATTRIBUTE"
		USE_CHANGE_ATTRIBUTE2: return "USE_CHANGE_ATTRIBUTE2"
		USE_ADD_ATTRIBUTE: return "USE_ADD_ATTRIBUTE"
		USE_ADD_ATTRIBUTE2: return "USE_ADD_ATTRIBUTE2"
		USE_ADD_ACCESSORY_SOCKET: return "USE_ADD_ACCESSORY_SOCKET"
		USE_PUT_INTO_ACCESSORY_SOCKET: return "USE_PUT_INTO_ACCESSORY_SOCKET"
		USE_PUT_INTO_BELT_SOCKET: return "USE_PUT_INTO_BELT_SOCKET"
		USE_PUT_INTO_RING_SOCKET: return "USE_PUT_INTO_RING_SOCKET"
		USE_CHANGE_COSTUME_ATTR: return "USE_CHANGE_COSTUME_ATTR"
		USE_RESET_COSTUME_ATTR: return "USE_RESET_COSTUME_ATTR"
		USE_PUT_INTO_AURA_SOCKET: return "USE_PUT_INTO_AURA_SOCKET"  # ENABLE_AURA_SYSTEM
		USE_ELEMENT_UPGRADE: return "USE_ELEMENT_UPGRADE"  # ENABLE_REFINE_ELEMENT
		USE_ELEMENT_DOWNGRADE: return "USE_ELEMENT_DOWNGRADE"
		USE_ELEMENT_CHANGE: return "USE_ELEMENT_CHANGE"
		USE_SET_ATT_COSTUME: return "USE_SET_ATT_COSTUME"
		USE_SET_ATT_PET: return "USE_SET_ATT_PET"
		USE_SET_ATT_MOUNT: return "USE_SET_ATT_MOUNT"
		USE_SET_ATT_COSTUME_WEAPON: return "USE_SET_ATT_COSTUME_WEAPON"
		USE_ADD_ATTRIBUTE_TALISMAN: return "USE_ADD_ATTRIBUTE_TALISMAN"
		USE_CHANGE_ATTRIBUTE_TALISMAN: return "USE_CHANGE_ATTRIBUTE_TALISMAN"
		USE_ADD_ATTRIBUTE_GLOVE: return "USE_ADD_ATTRIBUTE_GLOVE"
		USE_CHANGE_ATTRIBUTE_GLOVE: return "USE_CHANGE_ATTRIBUTE_GLOVE"
	return "USE_UNKNOWN_TYPE"


# ItemData.cpp:424 CItemData::GetWeaponType
func GetWeaponType() -> int:
	if GetType() == ITEM_TYPE_COSTUME and GetSubType() == COSTUME_WEAPON:
		return GetValue(3) & 0xffffffff
	return m_ItemTable["bSubType"]


# ItemData.cpp:433 CItemData::GetSize
func GetSize() -> int:
	return m_ItemTable["bSize"]


# ItemData.cpp:438 CItemData::IsAntiFlag
func IsAntiFlag(dwFlag: int) -> bool:
	return (dwFlag & m_ItemTable["dwAntiFlags"]) != 0


# ItemData.cpp:443 CItemData::IsFlag
func IsFlag(dwFlag: int) -> bool:
	return (dwFlag & m_ItemTable["dwFlags"]) != 0


# ItemData.cpp:448 CItemData::IsWearableFlag
func IsWearableFlag(dwFlag: int) -> bool:
	return (dwFlag & m_ItemTable["dwWearFlags"]) != 0


# ItemData.cpp:453 CItemData::HasNextGrade
func HasNextGrade() -> bool:
	return 0 != m_ItemTable["dwRefinedVnum"]


# ItemData.cpp:459 CItemData::GetAttr67MaterialVnum
func GetAttr67MaterialVnum() -> int:
	var ItemLimit: Variant = GetLimit(0)
	# Defect: the original tests `!GetLimit(0, &ItemLimit) && ItemLimit.bType != LIMIT_LEVEL`;
	# GetLimit(0) always succeeds, so the limit type was never checked and an item limited by
	# a stat got the fragment of its stat value. `||` is what the comment above it intends.
	if ItemLimit == null or ItemLimit["bType"] != LIMIT_LEVEL:
		return 0
	var lValue: int = ItemLimit["lValue"]
	if lValue <= 29:
		return 39070
	elif lValue == 30:
		return 39071
	elif lValue >= 31 and lValue <= 39:
		return 39072
	elif lValue >= 40 and lValue <= 49:
		return 39073
	elif lValue >= 50 and lValue <= 59:
		return 39074
	elif lValue >= 60 and lValue <= 74:
		return 39075
	elif lValue == 75:
		return 39076
	elif lValue >= 76 and lValue <= 89:
		return 39077
	elif lValue >= 90 and lValue <= 104:
		return 39078
	elif lValue == 105:
		return 39079
	elif lValue >= 106 and lValue <= 120:
		return 39080
	elif lValue >= 120 and lValue <= 150:
		return 39081
	return 0


# ItemData.cpp:507 CItemData::GetWearFlags
func GetWearFlags() -> int:
	return m_ItemTable["dwWearFlags"]


# ItemData.cpp:512 CItemData::GetIBuyItemPrice
func GetIBuyItemPrice() -> int:
	return m_ItemTable["dwIBuyItemPrice"]


# ItemData.cpp:517 CItemData::GetISellItemPrice
func GetISellItemPrice() -> int:
	return m_ItemTable["dwISellItemPrice"]


# ItemData.cpp:523 CItemData::GetLimit: a copy of the TItemLimit, or null where the original
# returns FALSE. The index is a BYTE.
func GetLimit(byIndex: int) -> Variant:
	byIndex &= 0xff
	if byIndex >= ITEM_LIMIT_MAX_NUM:
		return null
	return (m_ItemTable["aLimits"][byIndex] as Dictionary).duplicate()


# ItemData.cpp:536 CItemData::GetApply
func GetApply(byIndex: int) -> Variant:
	byIndex &= 0xff
	if byIndex >= ITEM_APPLY_MAX_NUM:
		return null
	return (m_ItemTable["aApplies"][byIndex] as Dictionary).duplicate()


# ItemData.cpp:548 CItemData::GetValue
func GetValue(byIndex: int) -> int:
	byIndex &= 0xff
	if byIndex >= ITEM_VALUES_MAX_NUM:
		return 0
	return m_ItemTable["alValues"][byIndex]


# ItemData.cpp:559 CItemData::SetSocket: the DWORD is stored in a long.
func SetSocket(byIndex: int, value: int) -> int:
	byIndex &= 0xff
	if byIndex >= ITEM_SOCKET_MAX_NUM:
		return -1
	var lValue := value & 0xffffffff
	if lValue >= 0x80000000:
		lValue -= 0x100000000
	m_ItemTable["alSockets"][byIndex] = lValue
	return lValue


# ItemData.cpp:570 CItemData::GetSocket
func GetSocket(byIndex: int) -> int:
	byIndex &= 0xff
	if byIndex >= ITEM_SOCKET_MAX_NUM:
		return -1
	return m_ItemTable["alSockets"][byIndex]


# ItemData.cpp:585 CItemData::GetSocketCount
func GetSocketCount() -> int:
	return m_ItemTable["bGainSocketPct"]


# ItemData.cpp:590 CItemData::GetIconNumber
func GetIconNumber() -> int:
	return m_ItemTable["dwVnum"]


# ItemData.cpp:597 CItemData::GetSpecularPoweru
func GetSpecularPoweru() -> int:
	return m_ItemTable["bSpecular"]


# ItemData.cpp:602 CItemData::GetSpecularPowerf
func GetSpecularPowerf() -> float:
	return float(GetSpecularPoweru()) / 100.0


# ItemData.cpp:610 CItemData::GetRefine
func GetRefine() -> int:
	return GetIndex() % 10


# ItemData.cpp:615 CItemData::IsEquipment
func IsEquipment() -> bool:
	match GetType():
		ITEM_TYPE_WEAPON, ITEM_TYPE_ARMOR:
			return true
	return false


# ItemData.cpp:629 CItemData::SetItemShiningTableData
func SetItemShiningTableData(bIndex: int, szEffectname: String) -> void:
	# Defect: the original passes the file's text to sprintf as the format string (a '%' in
	# the table reads the stack); the text is copied as it is.
	m_ItemShiningTable[bIndex] = szEffectname.left(255)


# ItemData.cpp:635 CItemData::Clear. m_strDescription is not cleared, as in the original.
func Clear() -> void:
	m_strSummary = ""
	m_strModelFileName = ""
	m_strSubModelFileName = ""
	m_strDropModelFileName = ""
	m_strIconFileName = ""
	m_strLODModelFileNameVector.clear()
	m_pIconImage = null
	m_ItemTable = MakeItemTable()
	m_ItemStackAttrTable = MakeItemStackAttrTable()
	m_ScaleTable = []
	for i in 10:
		m_ScaleTable.append({"fScaleX": 0.0, "fScaleY": 0.0, "fScaleZ": 0.0,
				"fPositionX": 0.0, "fPositionY": 0.0, "fPositionZ": 0.0})
	m_AuraScaleTable = {"v3MeshScale": [], "fParticleScale": []}
	for sex in 2:
		m_AuraScaleTable["v3MeshScale"].append([Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO])
		m_AuraScaleTable["fParticleScale"].append([0.0, 0.0, 0.0, 0.0])
	m_dwAuraEffectID = 0
	m_strAuraEffectFileName = ""
	m_ItemShiningTable = ["", "", ""]
