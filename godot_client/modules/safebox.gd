## Port of the "safebox" module (source/UserInterface/PythonSafeBox.cpp:368).
class_name safebox
extends safebox_constants


# PythonSafeBox.cpp:156 safeboxGetCurrentSafeboxSize
static func GetCurrentSafeboxSize() -> int:
	return CPythonSafeBox.Instance().GetCurrentSafeBoxSize()


# PythonSafeBox.cpp:161 safeboxGetItemID
static func GetItemID(ipos: int) -> int:
	var inst: Variant = CPythonSafeBox.Instance().GetItemDataPtr(ipos)
	if inst == null:
		return 0
	return int(inst["vnum"])


# PythonSafeBox.cpp:174 safeboxGetItemCount
static func GetItemCount(ipos: int) -> int:
	var inst: Variant = CPythonSafeBox.Instance().GetItemDataPtr(ipos)
	if inst == null:
		return 0
	return int(inst["count"])


# PythonSafeBox.cpp:187 safeboxGetItemFlags
static func GetItemFlags(ipos: int) -> int:
	var inst: Variant = CPythonSafeBox.Instance().GetItemDataPtr(ipos)
	if inst == null:
		return 0
	return int(inst["flags"])


# PythonSafeBox.cpp:200 safeboxGetItemMetinSocket
static func GetItemMetinSocket(iSlotIndex: int, iSocketIndex: int) -> int:
	# Defect: PythonSafeBox.cpp:209 only checked >= ITEM_SOCKET_SLOT_MAX_NUM, not < 0.
	if iSocketIndex < 0 or iSocketIndex >= CPythonSafeBox.ITEM_SOCKET_SLOT_MAX_NUM:
		return 0
	var inst: Variant = CPythonSafeBox.Instance().GetItemDataPtr(iSlotIndex)
	if inst == null:
		return 0
	var sockets: Array = inst["alSockets"]
	if iSocketIndex < sockets.size():
		return int(sockets[iSocketIndex])
	return 0


# PythonSafeBox.cpp:219 safeboxGetItemAttribute
static func GetItemAttribute(iSlotIndex: int, iAttrSlotIndex: int) -> Array:
	if iAttrSlotIndex >= 0 and iAttrSlotIndex < CPythonSafeBox.ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		var inst: Variant = CPythonSafeBox.Instance().GetItemDataPtr(iSlotIndex)
		if inst != null:
			var attrs: Array = inst["aAttr"]
			if iAttrSlotIndex < attrs.size():
				var attr: Dictionary = attrs[iAttrSlotIndex]
				return [int(attr["bType"]), int(attr["sValue"])]
	return [0, 0]


# PythonSafeBox.cpp:238 safeboxGetMoney
static func GetMoney() -> int:
	return CPythonSafeBox.Instance().GetMoney()


# PythonSafeBox.cpp:243 safeboxGetMallItemID
static func GetMallItemID(ipos: int) -> int:
	var inst: Variant = CPythonSafeBox.Instance().GetMallItemDataPtr(ipos)
	if inst == null:
		return 0
	return int(inst["vnum"])


# PythonSafeBox.cpp:256 safeboxGetMallItemCount
static func GetMallItemCount(ipos: int) -> int:
	var inst: Variant = CPythonSafeBox.Instance().GetMallItemDataPtr(ipos)
	if inst == null:
		return 0
	return int(inst["count"])


# PythonSafeBox.cpp:269 safeboxGetMallItemMetinSocket
static func GetMallItemMetinSocket(iSlotIndex: int, iSocketIndex: int) -> int:
	# Defect: PythonSafeBox.cpp:278 only checked >= ITEM_SOCKET_SLOT_MAX_NUM, not < 0.
	if iSocketIndex < 0 or iSocketIndex >= CPythonSafeBox.ITEM_SOCKET_SLOT_MAX_NUM:
		return 0
	var inst: Variant = CPythonSafeBox.Instance().GetMallItemDataPtr(iSlotIndex)
	if inst == null:
		return 0
	var sockets: Array = inst["alSockets"]
	if iSocketIndex < sockets.size():
		return int(sockets[iSocketIndex])
	return 0


# PythonSafeBox.cpp:288 safeboxGetMallItemAttribute
static func GetMallItemAttribute(iSlotIndex: int, iAttrSlotIndex: int) -> Array:
	if iAttrSlotIndex >= 0 and iAttrSlotIndex < CPythonSafeBox.ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		var inst: Variant = CPythonSafeBox.Instance().GetMallItemDataPtr(iSlotIndex)
		if inst != null:
			var attrs: Array = inst["aAttr"]
			if iAttrSlotIndex < attrs.size():
				var attr: Dictionary = attrs[iAttrSlotIndex]
				return [int(attr["bType"]), int(attr["sValue"])]
	return [0, 0]


# PythonSafeBox.cpp:307 safeboxGetMallSize
static func GetMallSize() -> int:
	return CPythonSafeBox.Instance().GetMallSize()


# PythonSafeBox.cpp:313 safeboxGetItemTransmutation (ENABLE_CHANGELOOK_SYSTEM)
static func GetItemTransmutation(iPos: int) -> int:
	var inst: Variant = CPythonSafeBox.Instance().GetItemDataPtr(iPos)
	if inst == null:
		return 0
	return int(inst["transmutation"])


# PythonSafeBox.cpp:326 safeboxGetMallItemTransmutation (ENABLE_CHANGELOOK_SYSTEM)
static func GetMallItemTransmutation(iPos: int) -> int:
	var inst: Variant = CPythonSafeBox.Instance().GetMallItemDataPtr(iPos)
	if inst == null:
		return 0
	return int(inst["transmutation"])


# PythonSafeBox.cpp:341 safeboxGetItemRefineElement (ENABLE_REFINE_ELEMENT)
static func GetItemRefineElement(iPos: int) -> int:
	var inst: Variant = CPythonSafeBox.Instance().GetItemDataPtr(iPos)
	if inst == null:
		return 0
	return int(inst["dwRefineElement"])


# PythonSafeBox.cpp:354 safeboxGetMallItemRefineElement (ENABLE_REFINE_ELEMENT)
static func GetMallItemRefineElement(iPos: int) -> int:
	var inst: Variant = CPythonSafeBox.Instance().GetMallItemDataPtr(iPos)
	if inst == null:
		return 0
	return int(inst["dwRefineElement"])
