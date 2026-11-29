## Port of the "switchbot" module (source/UserInterface/PythonSwitchbot.cpp:445, ENABLE_SWITCHBOT).
class_name switchbot
extends switchbot_constants


# PythonSwitchbot.cpp:253 switchbotIsActive
static func IsActive(bSlot: int) -> int:
	return 1 if CPythonSwitchbot.Instance().IsActive(bSlot) else 0


# PythonSwitchbot.cpp:264 switchbotIsFinished
static func IsFinished(bSlot: int) -> int:
	return 1 if CPythonSwitchbot.Instance().IsFinished(bSlot) else 0


# PythonSwitchbot.cpp:275 switchbotGetAttribute
static func GetAttribute(bSlot: int, bAlternative: int, bAttrIndex: int) -> Array:
	var attr: Dictionary = CPythonSwitchbot.Instance().GetAttribute(bSlot, bAlternative, bAttrIndex)
	return [int(attr["bType"]), int(attr["sValue"])]


# PythonSwitchbot.cpp:299 switchbotSetAttribute
static func SetAttribute(bSlot: int, bAlternative: int, bAttrIndex: int, bType: int, iValue: int) -> void:
	CPythonSwitchbot.Instance().SetAttribute(bSlot, bAlternative, bAttrIndex, bType, iValue)


# PythonSwitchbot.cpp:347 switchbotGetAttributesForSet
static func GetAttributesForSet(bSlot: int) -> Array:
	var result: Array = []
	var iAttributeSet: int = CPythonSwitchbot.Instance().GetAttibuteSet(bSlot)
	if iAttributeSet == -1:
		return result
	var vec_attributes: Array = CPythonSwitchbot.Instance().GetAttributesBySet(iAttributeSet)
	vec_attributes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["bType"]) < int(b["bType"])
	)
	for attr in vec_attributes:
		var attr_dict: Dictionary = attr
		result.append([int(attr_dict["bType"]), int(attr_dict["sValue"])])
	return result


# PythonSwitchbot.cpp:384 switchbotGetAttributeMaxValue
static func GetAttributeMaxValue(bSlot: int, bAttrType: int) -> int:
	var iAttributeSet: int = CPythonSwitchbot.Instance().GetAttibuteSet(bSlot)
	if iAttributeSet == -1:
		return 0
	return CPythonSwitchbot.Instance().GetAttributeMaxValue(iAttributeSet, bAttrType)


# PythonSwitchbot.cpp:335 switchbotClearSlot
static func ClearSlot(bSlot: int) -> void:
	CPythonSwitchbot.Instance().ClearSlot(bSlot)


# PythonSwitchbot.cpp:408 switchbotStart
static func Start(bSlot: int) -> void:
	# Defect: PythonSwitchbot.cpp:416 used bSlot > SWITCHBOT_SLOT_COUNT (off-by-one).
	if bSlot < 0 or bSlot >= CPythonSwitchbot.SWITCHBOT_SLOT_COUNT:
		return
	var vec_alternatives: Array = CPythonSwitchbot.Instance().GetAlternatives(bSlot)
	var net_stream: Object = CPythonSwitchbot._get_network_stream()
	if net_stream != null and net_stream.has_method("SendSwitchbotStartPacket"):
		net_stream.call("SendSwitchbotStartPacket", bSlot, vec_alternatives)


# PythonSwitchbot.cpp:428 switchbotStop
static func Stop(bSlot: int) -> void:
	# Defect: PythonSwitchbot.cpp:436 used bSlot > SWITCHBOT_SLOT_COUNT (off-by-one).
	if bSlot < 0 or bSlot >= CPythonSwitchbot.SWITCHBOT_SLOT_COUNT:
		return
	var net_stream: Object = CPythonSwitchbot._get_network_stream()
	if net_stream != null and net_stream.has_method("SendSwitchbotStopPacket"):
		net_stream.call("SendSwitchbotStopPacket", bSlot)
