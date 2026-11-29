## Port of the "exchange" module (source/UserInterface/PythonExchangeModule.cpp:224).
class_name exchange
extends exchange_constants


# PythonExchangeModule.cpp:4 exchangeInitTrading
static func InitTrading() -> void:
	CPythonExchange.Instance().End()


# PythonExchangeModule.cpp:10 exchangeisTrading
static func isTrading() -> int:
	return 1 if CPythonExchange.Instance().isTrading() else 0


# PythonExchangeModule.cpp:16 exchangeGetElkFromSelf (ENABLE_REMOVE_LIMIT_GOLD)
static func GetElkFromSelf() -> int:
	return CPythonExchange.Instance().GetElkFromSelf()


# PythonExchangeModule.cpp:21 exchangeGetElkFromTarget (ENABLE_REMOVE_LIMIT_GOLD)
static func GetElkFromTarget() -> int:
	return CPythonExchange.Instance().GetElkFromTarget()


# PythonExchangeModule.cpp:37 exchangeGetAcceptFromSelf
static func GetAcceptFromSelf() -> int:
	return 1 if CPythonExchange.Instance().GetAcceptFromSelf() else 0


# PythonExchangeModule.cpp:42 exchangeGetAcceptFromTarget
static func GetAcceptFromTarget() -> int:
	return 1 if CPythonExchange.Instance().GetAcceptFromTarget() else 0


# PythonExchangeModule.cpp:47 exchangeGetItemVnumFromSelf
static func GetItemVnumFromSelf(pos: int) -> int:
	return CPythonExchange.Instance().GetItemVnumFromSelf(pos)


# PythonExchangeModule.cpp:57 exchangeGetItemVnumFromTarget
static func GetItemVnumFromTarget(pos: int) -> int:
	return CPythonExchange.Instance().GetItemVnumFromTarget(pos)


# PythonExchangeModule.cpp:67 exchangeGetItemCountFromSelf
static func GetItemCountFromSelf(pos: int) -> int:
	return CPythonExchange.Instance().GetItemCountFromSelf(pos)


# PythonExchangeModule.cpp:77 exchangeGetItemCountFromTarget
static func GetItemCountFromTarget(pos: int) -> int:
	return CPythonExchange.Instance().GetItemCountFromTarget(pos)


# PythonExchangeModule.cpp:87 exchangeGetNameFromSelf
static func GetNameFromSelf() -> String:
	return CPythonExchange.Instance().GetNameFromSelf()


# PythonExchangeModule.cpp:92 exchangeGetNameFromTarget
static func GetNameFromTarget() -> String:
	return CPythonExchange.Instance().GetNameFromTarget()


# PythonExchangeModule.cpp:98 exchangeGetRaceFromSelf (ENABLE_NEW_EXCHANGE_WINDOW)
static func GetRaceFromSelf() -> int:
	return CPythonExchange.Instance().GetRaceFromSelf()


# PythonExchangeModule.cpp:103 exchangeGetRaceFromTarget (ENABLE_NEW_EXCHANGE_WINDOW)
static func GetRaceFromTarget() -> int:
	return CPythonExchange.Instance().GetRaceFromTarget()


# PythonExchangeModule.cpp:108 exchangeGetLevelFromSelf (ENABLE_NEW_EXCHANGE_WINDOW)
static func GetLevelFromSelf() -> int:
	return CPythonExchange.Instance().GetLevelFromSelf()


# PythonExchangeModule.cpp:113 exchangeGetLevelFromTarget (ENABLE_NEW_EXCHANGE_WINDOW)
static func GetLevelFromTarget() -> int:
	return CPythonExchange.Instance().GetLevelFromTarget()


# PythonExchangeModule.cpp:119 exchangeGetItemMetinSocketFromTarget
static func GetItemMetinSocketFromTarget(pos: int, iMetinSocketPos: int) -> int:
	return CPythonExchange.Instance().GetItemMetinSocketFromTarget(pos, iMetinSocketPos)


# PythonExchangeModule.cpp:130 exchangeGetItemMetinSocketFromSelf
static func GetItemMetinSocketFromSelf(pos: int, iMetinSocketPos: int) -> int:
	return CPythonExchange.Instance().GetItemMetinSocketFromSelf(pos, iMetinSocketPos)


# PythonExchangeModule.cpp:141 exchangeGetItemAttributeFromTarget
static func GetItemAttributeFromTarget(pos: int, iAttrSlotPos: int) -> Array:
	return CPythonExchange.Instance().GetItemAttributeFromTarget(pos, iAttrSlotPos)


# PythonExchangeModule.cpp:157 exchangeGetItemAttributeFromSelf
static func GetItemAttributeFromSelf(pos: int, iAttrSlotPos: int) -> Array:
	return CPythonExchange.Instance().GetItemAttributeFromSelf(pos, iAttrSlotPos)


# PythonExchangeModule.cpp:173 exchangeGetElkMode
static func GetElkMode() -> int:
	return 1 if CPythonExchange.Instance().GetElkMode() else 0


# PythonExchangeModule.cpp:178 exchangeSetElkMode
static func SetElkMode(elk_mode: Variant) -> void:
	CPythonExchange.Instance().SetElkMode(bool(elk_mode))


# PythonExchangeModule.cpp:190 exchangeGetItemTransmutation (ENABLE_CHANGELOOK_SYSTEM)
static func GetItemTransmutation(iPos: int, bSelf: Variant) -> int:
	return CPythonExchange.Instance().GetItemTransmutation(iPos, bool(bSelf))


# PythonExchangeModule.cpp:205 exchangeGetItemRefineElementFromSelf (ENABLE_REFINE_ELEMENT)
static func GetItemRefineElementFromSelf(bPos: int) -> int:
	return CPythonExchange.Instance().GetItemRefineElementFromSelf(bPos)


# PythonExchangeModule.cpp:214 exchangeGetItemRefineElementFromTarget (ENABLE_REFINE_ELEMENT)
static func GetItemRefineElementFromTarget(bPos: int) -> int:
	return CPythonExchange.Instance().GetItemRefineElementFromTarget(bPos)
