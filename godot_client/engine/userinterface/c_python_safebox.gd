# Port of CPythonSafeBox (client/source/UserInterface/PythonSafeBox.h/.cpp)
class_name CPythonSafeBox
extends RefCounted

# PythonSafeBox.h:6
const SAFEBOX_SLOT_X_COUNT := 5
const SAFEBOX_SLOT_Y_COUNT := 9
const SAFEBOX_PAGE_SIZE := SAFEBOX_SLOT_X_COUNT * SAFEBOX_SLOT_Y_COUNT
const ITEM_SOCKET_SLOT_MAX_NUM := 6
const ITEM_ATTRIBUTE_SLOT_MAX_NUM := 7

static var _instance: CPythonSafeBox

var m_ItemInstanceVector: Array = []
var m_MallItemInstanceVector: Array = []
var m_dwMoney: int = 0


static func Instance() -> CPythonSafeBox:
	if _instance == null:
		_instance = CPythonSafeBox.new()
	return _instance


static func _make_empty_item() -> Dictionary:
	var sockets: Array[int] = []
	sockets.resize(ITEM_SOCKET_SLOT_MAX_NUM)
	sockets.fill(0)
	var attrs: Array = []
	for _i in range(ITEM_ATTRIBUTE_SLOT_MAX_NUM):
		attrs.append({"bType": 0, "sValue": 0})
	return {
		"vnum": 0,
		"count": 0,
		"flags": 0,
		"anti_flags": 0,
		"highlight": 0,
		"transmutation": 0,
		"dwRefineElement": 0,
		"alSockets": sockets,
		"aAttr": attrs,
	}


# PythonSafeBox.cpp:147 CPythonSafeBox::CPythonSafeBox
func _init() -> void:
	m_dwMoney = 0


# PythonSafeBox.cpp:4 CPythonSafeBox::OpenSafeBox
func OpenSafeBox(iSize: int) -> void:
	m_dwMoney = 0
	m_ItemInstanceVector.clear()
	# Defect: PythonSafeBox.cpp:8 passed iSize directly to vector::resize without negative guard.
	var total: int = SAFEBOX_SLOT_X_COUNT * maxi(0, iSize)
	for _i in range(total):
		m_ItemInstanceVector.append(_make_empty_item())


# PythonSafeBox.cpp:17 CPythonSafeBox::SetItemData
func SetItemData(dwSlotIndex: int, rItemInstance: Dictionary) -> void:
	if dwSlotIndex < 0 or dwSlotIndex >= m_ItemInstanceVector.size():
		push_error("CPythonSafeBox::SetItemData(dwSlotIndex=%d) - Strange slot index" % dwSlotIndex)
		return
	var entry: Dictionary = _make_empty_item()
	for k in rItemInstance.keys():
		entry[k] = rItemInstance[k]
	m_ItemInstanceVector[dwSlotIndex] = entry


# PythonSafeBox.cpp:28 CPythonSafeBox::DelItemData
func DelItemData(dwSlotIndex: int) -> void:
	if dwSlotIndex < 0 or dwSlotIndex >= m_ItemInstanceVector.size():
		push_error("CPythonSafeBox::DelItemData(dwSlotIndex=%d) - Strange slot index" % dwSlotIndex)
		return
	m_ItemInstanceVector[dwSlotIndex] = _make_empty_item()


# PythonSafeBox.cpp:40 CPythonSafeBox::SetMoney
func SetMoney(dwMoney: int) -> void:
	m_dwMoney = dwMoney


# PythonSafeBox.cpp:45 CPythonSafeBox::GetMoney
func GetMoney() -> int:
	return m_dwMoney


# PythonSafeBox.cpp:50 CPythonSafeBox::GetCurrentSafeBoxSize
func GetCurrentSafeBoxSize() -> int:
	return m_ItemInstanceVector.size()


# PythonSafeBox.cpp:55 CPythonSafeBox::GetSlotItemID
func GetSlotItemID(dwSlotIndex: int) -> int:
	if dwSlotIndex < 0 or dwSlotIndex >= m_ItemInstanceVector.size():
		push_error("CPythonSafeBox::GetSlotItemID(dwSlotIndex=%d) - Strange slot index" % dwSlotIndex)
		return 0
	var item_data: Dictionary = m_ItemInstanceVector[dwSlotIndex]
	return int(item_data["vnum"])


# PythonSafeBox.cpp:68 CPythonSafeBox::GetItemDataPtr
func GetItemDataPtr(dwSlotIndex: int) -> Variant:
	if dwSlotIndex < 0 or dwSlotIndex >= m_ItemInstanceVector.size():
		push_error("CPythonSafeBox::GetItemData(dwSlotIndex=%d) - Strange slot index" % dwSlotIndex)
		return null
	return m_ItemInstanceVector[dwSlotIndex]


# PythonSafeBox.cpp:81 CPythonSafeBox::OpenMall
func OpenMall(iSize: int) -> void:
	m_MallItemInstanceVector.clear()
	# Defect: PythonSafeBox.cpp:84 passed iSize directly to vector::resize without negative guard.
	var total: int = SAFEBOX_SLOT_X_COUNT * maxi(0, iSize)
	for _i in range(total):
		m_MallItemInstanceVector.append(_make_empty_item())


# PythonSafeBox.cpp:93 CPythonSafeBox::SetMallItemData
func SetMallItemData(dwSlotIndex: int, rItemData: Dictionary) -> void:
	if dwSlotIndex < 0 or dwSlotIndex >= m_MallItemInstanceVector.size():
		push_error("CPythonSafeBox::SetMallItemData(dwSlotIndex=%d) - Strange slot index" % dwSlotIndex)
		return
	var entry: Dictionary = _make_empty_item()
	for k in rItemData.keys():
		entry[k] = rItemData[k]
	m_MallItemInstanceVector[dwSlotIndex] = entry


# PythonSafeBox.cpp:104 CPythonSafeBox::DelMallItemData
func DelMallItemData(dwSlotIndex: int) -> void:
	if dwSlotIndex < 0 or dwSlotIndex >= m_MallItemInstanceVector.size():
		push_error("CPythonSafeBox::DelMallItemData(dwSlotIndex=%d) - Strange slot index" % dwSlotIndex)
		return
	m_MallItemInstanceVector[dwSlotIndex] = _make_empty_item()


# PythonSafeBox.cpp:116 CPythonSafeBox::GetMallItemDataPtr
func GetMallItemDataPtr(dwSlotIndex: int) -> Variant:
	if dwSlotIndex < 0 or dwSlotIndex >= m_MallItemInstanceVector.size():
		push_error("CPythonSafeBox::GetMallSlotItemID(dwSlotIndex=%d) - Strange slot index" % dwSlotIndex)
		return null
	return m_MallItemInstanceVector[dwSlotIndex]


# PythonSafeBox.cpp:129 CPythonSafeBox::GetSlotMallItemID
func GetSlotMallItemID(dwSlotIndex: int) -> int:
	if dwSlotIndex < 0 or dwSlotIndex >= m_MallItemInstanceVector.size():
		push_error("CPythonSafeBox::GetMallSlotItemID(dwSlotIndex=%d) - Strange slot index" % dwSlotIndex)
		return 0
	var item_data: Dictionary = m_MallItemInstanceVector[dwSlotIndex]
	return int(item_data["vnum"])


# PythonSafeBox.cpp:142 CPythonSafeBox::GetMallSize
func GetMallSize() -> int:
	return m_MallItemInstanceVector.size()
