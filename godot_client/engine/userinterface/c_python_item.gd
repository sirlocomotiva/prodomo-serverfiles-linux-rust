# UserInterface/PythonItem.cpp: CPythonItem, the items lying on the ground (by VID) and the
# item use and drop sounds.
#
# The ground item's model (CGraphicThingInstance), its drop animation, its effect and its text
# tail are drawing and are not ported here: an instance keeps the data the rest of the client
# reads (vnum, end position, ownership, drop sound type). The position an item is drawn at once
# its 300 ms drop animation ends is its end position, which is what GetGroundItemPosition
# answers.
class_name CPythonItem
extends RefCounted

# PythonItem.h:16-45
const INVALID_ID := 0xffffffff
const VNUM_MONEY := 1
const USESOUND_NONE := 0
const USESOUND_DEFAULT := 1
const USESOUND_ARMOR := 2
const USESOUND_WEAPON := 3
const USESOUND_BOW := 4
const USESOUND_ACCESSORY := 5
const USESOUND_POTION := 6
const USESOUND_PORTAL := 7
const USESOUND_NUM := 8
const DROPSOUND_DEFAULT := 0
const DROPSOUND_ARMOR := 1
const DROPSOUND_WEAPON := 2
const DROPSOUND_BOW := 3
const DROPSOUND_ACCESSORY := 4
const DROPSOUND_NUM := 5

# PythonItem.cpp:17 SGroundItemInstance::ms_astDropSoundFileName
static var ms_astDropSoundFileName: Array = ["", "", "", "", ""]
static var _instance: CPythonItem = null


## PythonItem.h:47 SGroundItemInstance, without the drawing members.
class TGroundItemInstance:
	extends RefCounted
	var dwVirtualNumber := 0
	var v3EndPosition := Vector3.ZERO
	var dwStartTime := 0
	var dwEndTime := 0
	var eDropSoundType := 0
	var bAnimEnded := false
	var stOwnership := ""

	# PythonItem.cpp:27 SGroundItemInstance::Clear
	func Clear() -> void:
		stOwnership = ""


# PythonItem.h:126 m_GroundItemInstanceMap (a std::map: iterated in VID order)
var m_GroundItemInstanceMap: Dictionary = {}
var m_dwDropItemEffectID := 0
var m_dwPickedItemID := INVALID_ID
var m_nMouseX := 0
var m_nMouseY := 0
var m_astUseSoundFileName: Array = ["", "", "", "", "", "", "", ""]
var m_NoGradeNameItemData: Array = []


static func Instance() -> CPythonItem:
	if _instance == null:
		_instance = CPythonItem.new()
	return _instance


# PythonItem.cpp:763 CPythonItem::CPythonItem
func _init() -> void:
	m_dwPickedItemID = INVALID_ID


func _SortedVids() -> Array:
	var keys := m_GroundItemInstanceMap.keys()
	keys.sort()
	return keys


# PythonItem.cpp:19 CPythonItem::GetInfo
func GetInfo(pstInfo: Array) -> void:
	pstInfo.append("Item: Inst %d, Pool %d" % [m_GroundItemInstanceMap.size(), m_GroundItemInstanceMap.size()])


# PythonItem.cpp:114 CPythonItem::Update: the models are not ported, so nothing intersects the
# mouse; the text tail pick (CPythonTextTail::Pick) is the text tail port's.
func Update(c_rkPtMouse: Vector2i) -> void:
	m_nMouseX = c_rkPtMouse.x
	m_nMouseY = c_rkPtMouse.y
	m_dwPickedItemID = __Pick(c_rkPtMouse)


# PythonItem.cpp:127 CPythonItem::Render: draws the models; not ported.
func Render() -> void:
	pass


# PythonItem.cpp:154 CPythonItem::SetUseSoundFileName
func SetUseSoundFileName(eItemType: int, c_rstFileName: String) -> void:
	eItemType &= 0xffffffff
	if eItemType >= USESOUND_NUM:
		return
	m_astUseSoundFileName[eItemType] = c_rstFileName


# PythonItem.cpp:164 CPythonItem::SetDropSoundFileName
func SetDropSoundFileName(eItemType: int, c_rstFileName: String) -> void:
	eItemType &= 0xffffffff
	if eItemType >= DROPSOUND_NUM:
		return
	ms_astDropSoundFileName[eItemType] = c_rstFileName


# PythonItem.cpp:174 CPythonItem::PlayUseSound: the file the sound manager plays, or "" when
# none (the sound manager is not ported; its port plays what this returns).
func PlayUseSound(dwItemID: int) -> String:
	var pkItemData := CItemManager.Instance().GetItemDataPointer(dwItemID)
	if pkItemData == null:
		return ""
	var eItemType := __GetUseSoundType(pkItemData)
	if eItemType == USESOUND_NONE:
		return ""
	if eItemType >= USESOUND_NUM:
		return ""
	return m_astUseSoundFileName[eItemType]


# PythonItem.cpp:192 CPythonItem::PlayDropSound (as PlayUseSound)
func PlayDropSound(dwItemID: int) -> String:
	var pkItemData := CItemManager.Instance().GetItemDataPointer(dwItemID)
	if pkItemData == null:
		return ""
	var eItemType := __GetDropSoundType(pkItemData)
	if eItemType >= DROPSOUND_NUM:
		return ""
	return ms_astDropSoundFileName[eItemType]


# PythonItem.cpp:207 CPythonItem::PlayUsePotionSound
func PlayUsePotionSound() -> String:
	return m_astUseSoundFileName[USESOUND_POTION]


# PythonItem.cpp:212 CPythonItem::__GetDropSoundType
func __GetDropSoundType(c_rkItemData: CItemData) -> int:
	match c_rkItemData.GetType():
		CItemData.ITEM_TYPE_WEAPON:
			match c_rkItemData.GetWeaponType():
				CItemData.WEAPON_BOW:
					return DROPSOUND_BOW
				CItemData.WEAPON_ARROW:
					return DROPSOUND_DEFAULT
				_:
					return DROPSOUND_WEAPON
		CItemData.ITEM_TYPE_ARMOR:
			match c_rkItemData.GetSubType():
				CItemData.ARMOR_NECK, CItemData.ARMOR_EAR:
					return DROPSOUND_ACCESSORY
				CItemData.ARMOR_BODY:
					return DROPSOUND_ARMOR
				_:
					return DROPSOUND_DEFAULT
	return DROPSOUND_DEFAULT


# PythonItem.cpp:253 CPythonItem::__GetUseSoundType
func __GetUseSoundType(c_rkItemData: CItemData) -> int:
	match c_rkItemData.GetType():
		CItemData.ITEM_TYPE_WEAPON:
			match c_rkItemData.GetWeaponType():
				CItemData.WEAPON_BOW:
					return USESOUND_BOW
				CItemData.WEAPON_ARROW:
					return USESOUND_DEFAULT
				_:
					return USESOUND_WEAPON
		CItemData.ITEM_TYPE_ARMOR:
			match c_rkItemData.GetSubType():
				CItemData.ARMOR_NECK, CItemData.ARMOR_EAR:
					return USESOUND_ACCESSORY
				CItemData.ARMOR_BODY:
					return USESOUND_ARMOR
				_:
					return USESOUND_DEFAULT
		CItemData.ITEM_TYPE_USE:
			match c_rkItemData.GetSubType():
				CItemData.USE_ABILITY_UP:
					return USESOUND_POTION
				CItemData.USE_POTION:
					return USESOUND_NONE
				CItemData.USE_TALISMAN:
					return USESOUND_PORTAL
				_:
					return USESOUND_DEFAULT
	return USESOUND_DEFAULT


# PythonItem.cpp:310 CPythonItem::CreateItem. The drop puts the item on the terrain height
# (CPythonBackground::GetHeight + 10), which the background port provides; until it exists the
# z given is kept.
func CreateItem(dwVirtualID: int, dwVirtualNumber: int, x: float, y: float, z: float,
		bDrop: bool = true) -> void:
	dwVirtualID &= 0xffffffff
	var pItemData := CItemManager.Instance().GetItemDataPointer(dwVirtualNumber)
	if pItemData == null:
		return
	var pGroundItemInstance := TGroundItemInstance.new()
	pGroundItemInstance.dwVirtualNumber = dwVirtualNumber & 0xffffffff
	if bDrop:
		pGroundItemInstance.bAnimEnded = false
	else:
		pGroundItemInstance.bAnimEnded = true
	pGroundItemInstance.eDropSoundType = __GetDropSoundType(pItemData)
	# Defect: the original sets v3EndPosition only for a drop; an item created without one
	# (already on the ground when the player arrives) kept a pooled instance's old position,
	# which GetCloseItem and GetCloseItemVector read. Both cases set it here.
	pGroundItemInstance.v3EndPosition = Vector3(x, -y, z)
	if bDrop:
		pGroundItemInstance.dwStartTime = CTimer.Instance().GetCurrentMillisecond()
		pGroundItemInstance.dwEndTime = pGroundItemInstance.dwStartTime + 300
	# Quirk: std::map::insert keeps an existing VID's instance.
	if not m_GroundItemInstanceMap.has(dwVirtualID):
		m_GroundItemInstanceMap[dwVirtualID] = pGroundItemInstance


# PythonItem.cpp:524 CPythonItem::SetOwnership
func SetOwnership(dwVID: int, c_pszName: String) -> void:
	var pGroundItemInstance: TGroundItemInstance = m_GroundItemInstanceMap.get(dwVID & 0xffffffff)
	if pGroundItemInstance == null:
		return
	pGroundItemInstance.stOwnership = c_pszName


# PythonItem.cpp:538 CPythonItem::GetOwnership: the name, or null where it returns false.
func GetOwnership(dwVID: int) -> Variant:
	var pGroundItemInstance: TGroundItemInstance = m_GroundItemInstanceMap.get(dwVID & 0xffffffff)
	if pGroundItemInstance == null:
		return null
	return pGroundItemInstance.stOwnership


# PythonItem.cpp:551 CPythonItem::DeleteAllItems
func DeleteAllItems() -> void:
	for vid: int in _SortedVids():
		(m_GroundItemInstanceMap[vid] as TGroundItemInstance).Clear()
	m_GroundItemInstanceMap.clear()


# PythonItem.cpp:566 CPythonItem::DeleteItem
func DeleteItem(dwVirtualID: int) -> void:
	dwVirtualID &= 0xffffffff
	var pGroundItemInstance: TGroundItemInstance = m_GroundItemInstanceMap.get(dwVirtualID)
	if pGroundItemInstance == null:
		return
	pGroundItemInstance.Clear()
	m_GroundItemInstanceMap.erase(dwVirtualID)


# DWORD(float): the truncated value, in 32 bits.
static func _DW(f: float) -> int:
	return int(f) & 0xffffffff


# PythonItem.cpp:582 CPythonItem::GetCloseMoney: the VID, or null where it returns false.
func GetCloseMoney(c_rPixelPosition: Vector3, dwDistance: int = 300) -> Variant:
	var dwCloseItemID := 0
	var dwCloseItemDistance := 1000 * 1000
	for vid: int in _SortedVids():
		var pInstance: TGroundItemInstance = m_GroundItemInstanceMap[vid]
		if pInstance.dwVirtualNumber != VNUM_MONEY:
			continue
		var dwxDistance := _DW(c_rPixelPosition.x - pInstance.v3EndPosition.x)
		var dwyDistance := _DW(c_rPixelPosition.y - (-pInstance.v3EndPosition.y))
		var d := (dwxDistance * dwxDistance + dwyDistance * dwyDistance) & 0xffffffff
		if d < dwCloseItemDistance:
			dwCloseItemID = vid
			dwCloseItemDistance = d
	if dwCloseItemDistance > float(dwDistance) * float(dwDistance):
		return null
	return dwCloseItemID


# PythonItem.cpp:614 CPythonItem::GetCloseItem: the VID, or null where it returns false.
func GetCloseItem(c_rPixelPosition: Vector3, dwDistance: int = 300) -> Variant:
	var dwCloseItemID := 0
	var dwCloseItemDistance := 1000 * 1000
	for vid: int in _SortedVids():
		var pInstance: TGroundItemInstance = m_GroundItemInstanceMap[vid]
		var dwxDistance := _DW(c_rPixelPosition.x - pInstance.v3EndPosition.x)
		var dwyDistance := _DW(c_rPixelPosition.y - (-pInstance.v3EndPosition.y))
		var d := (dwxDistance * dwxDistance + dwyDistance * dwyDistance) & 0xffffffff
		if d < dwCloseItemDistance:
			dwCloseItemID = vid
			dwCloseItemDistance = d
	if dwCloseItemDistance > float(dwDistance) * float(dwDistance):
		return null
	return dwCloseItemID


# PythonItem.cpp:645 CPythonItem::GetCloseItemVector
func GetCloseItemVector(myName: String, c_rPixelPosition: Vector3, itemVidList: Array) -> bool:
	var dwCloseItemDistance := 1000 * 1000
	for vid: int in _SortedVids():
		var pInstance: TGroundItemInstance = m_GroundItemInstanceMap[vid]
		var dwxDistance := _DW(c_rPixelPosition.x - pInstance.v3EndPosition.x)
		var dwyDistance := _DW(c_rPixelPosition.y - (-pInstance.v3EndPosition.y))
		var d := (dwxDistance * dwxDistance + dwyDistance * dwyDistance) & 0xffffffff
		if d < dwCloseItemDistance and (pInstance.stOwnership == "" or pInstance.stOwnership == myName):
			itemVidList.push_back(vid)
	return true


# PythonItem.cpp:667 CPythonItem::GetGroundItemPosition: the pixel position, or null.
func GetGroundItemPosition(dwVirtualID: int) -> Variant:
	var pInstance: TGroundItemInstance = m_GroundItemInstanceMap.get(dwVirtualID & 0xffffffff)
	if pInstance == null:
		return null
	var v := pInstance.v3EndPosition
	return Vector3(v.x, -v.y, v.z)


# PythonItem.cpp:684 CPythonItem::__Pick: no model is drawn, so only the text tail can be
# picked, and the text tail port answers it.
func __Pick(_c_rkPtMouse: Vector2i) -> int:
	return INVALID_ID


# PythonItem.cpp:703 CPythonItem::GetPickedItemID: the VID, or null where it returns false.
func GetPickedItemID() -> Variant:
	if INVALID_ID == m_dwPickedItemID:
		return null
	return m_dwPickedItemID


# PythonItem.cpp:712 CPythonItem::GetVirtualNumberOfGroundItem
func GetVirtualNumberOfGroundItem(dwVID: int) -> int:
	var pInstance: TGroundItemInstance = m_GroundItemInstanceMap.get(dwVID & 0xffffffff)
	if pInstance == null:
		return 0
	return pInstance.dwVirtualNumber


# PythonItem.cpp:722 CPythonItem::BuildNoGradeNameData: its body is commented out.
func BuildNoGradeNameData(_iType: int) -> void:
	pass


# PythonItem.cpp:739 CPythonItem::GetNoGradeNameDataCount
func GetNoGradeNameDataCount() -> int:
	return m_NoGradeNameItemData.size()


# PythonItem.cpp:744 CPythonItem::GetNoGradeNameDataPtr
func GetNoGradeNameDataPtr(dwIndex: int) -> CItemData:
	if dwIndex >= m_NoGradeNameItemData.size():
		return null
	return m_NoGradeNameItemData[dwIndex]


# PythonItem.cpp:752 CPythonItem::Destroy
func Destroy() -> void:
	DeleteAllItems()


# PythonItem.cpp:758 CPythonItem::Create: registers the drop effect, which the effect port
# owns.
func Create() -> void:
	pass
