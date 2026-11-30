# Port of CPythonPrivateShopManager (client/source/UserInterface/PythonPrivateShopManager.cpp)
# Manages private shop world instances, selection/search highlights, and position/distance queries.
class_name CPythonPrivateShopManager
extends RefCounted

const MAX_VIEW_DISTANCE := 10000.0
const SELECT_EFFECT_NAME := "d:/ymir work/effect/etc/direction/direction_land2.mse"

static var _instance: CPythonPrivateShopManager
static var _player_override: Object = null
static var _graphic_override: Object = null
static var _minimap_override: Object = null
static var _text_tail_override: Object = null

# Dictionary<int dwVirtualID, Dictionary {dwVID, strName, dwVirtualNumber, x, y, z, visible, selected_effect}>
var m_map_privateShopInstance: Dictionary = {}
# Dictionary<int dwVirtualID, Dictionary>
var m_map_selectedPrivateShop: Dictionary = {}
var m_pSelectedInstance: Variant = null


static func Instance() -> CPythonPrivateShopManager:
	if _instance == null:
		_instance = CPythonPrivateShopManager.new()
	return _instance


static func _get_player() -> Object:
	if _player_override != null:
		return _player_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_player.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


static func _get_graphic() -> Object:
	if _graphic_override != null:
		return _graphic_override
	var scr: Variant = ResourceLoader.load("res://engine/eterpythonlib/c_python_graphic.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


static func _get_minimap() -> Object:
	if _minimap_override != null:
		return _minimap_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_minimap.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


static func _get_text_tail() -> Object:
	if _text_tail_override != null:
		return _text_tail_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_text_tail.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


# PythonPrivateShopManager.cpp:17 CPythonPrivateShop::CreatePrivateShopInstance
func CreatePrivateShopInstance(dwVirtualID: int, dwVirtualNumber: int, c_szName: String, lX: float, lY: float, lZ: float) -> Dictionary:
	if m_map_privateShopInstance.has(dwVirtualID):
		DeletePrivateShopInstance(dwVirtualID)
	var pz: float = lZ
	if pz == 0.0:
		var bg_scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_background.gd")
		if bg_scr != null and bg_scr.has_method("Instance"):
			var bg: Object = bg_scr.call("Instance")
			if bg != null and bg.has_method("GetHeight"):
				pz = float(bg.call("GetHeight", lX, lY))
	var inst: Dictionary = {
		"dwVID": dwVirtualID,
		"dwVirtualNumber": dwVirtualNumber,
		"strName": c_szName,
		"x": lX,
		"y": -lY,
		"z": pz,
		"visible": true,
		"selected_effect": 0,
	}
	m_map_privateShopInstance[dwVirtualID] = inst
	var tt: Object = _get_text_tail()
	if tt != null and tt.has_method("RegisterPrivateShopTextTail"):
		tt.call("RegisterPrivateShopTextTail", dwVirtualID)
	return inst


# PythonPrivateShopManager.cpp:46 CPythonPrivateShop::GetPrivateShopInstance
func GetPrivateShopInstance(dwVirtualID: int) -> Variant:
	if not m_map_privateShopInstance.has(dwVirtualID):
		return null
	return m_map_privateShopInstance[dwVirtualID]


# PythonPrivateShopManager.cpp:56 CPythonPrivateShop::GetPrivateShopInstanceVID
func GetPrivateShopInstanceVID(c_szOwnerName: String) -> int:
	for vid in m_map_privateShopInstance.keys():
		var inst: Dictionary = m_map_privateShopInstance[vid]
		if str(inst["strName"]) == c_szOwnerName:
			return int(inst["dwVID"])
	return 0


# PythonPrivateShopManager.cpp:68 CPythonPrivateShop::DeletePrivateShopInstance
func DeletePrivateShopInstance(dwVirtualID: int) -> bool:
	if not m_map_privateShopInstance.has(dwVirtualID):
		return false
	var tt: Object = _get_text_tail()
	if tt != null and tt.has_method("DeletePrivateShopTextTail"):
		tt.call("DeletePrivateShopTextTail", dwVirtualID)
	UnselectSearchPrivateShop(dwVirtualID)
	m_map_privateShopInstance.erase(dwVirtualID)
	if m_pSelectedInstance != null and int(m_pSelectedInstance["dwVID"]) == dwVirtualID:
		m_pSelectedInstance = null
	return true


# PythonPrivateShopManager.cpp:85 CPythonPrivateShop::GetPickedInstanceVID
func GetPickedInstanceVID() -> Array:
	if m_pSelectedInstance == null:
		return [false, 0]
	return [true, int(m_pSelectedInstance["dwVID"])]


# PythonPrivateShopManager.cpp:94 CPythonPrivateShop::GetPrivateShopPosition
func GetPrivateShopPosition(dwVirtualID: int) -> Variant:
	var inst: Variant = GetPrivateShopInstance(dwVirtualID)
	if inst == null:
		return null
	var d: Dictionary = inst
	return Vector3(float(d["x"]), -float(d["y"]), float(d["z"]))


# PythonPrivateShopManager.cpp:109 CPythonPrivateShop::SelectSearchPrivateShop
func SelectSearchPrivateShop(dwVirtualID: int) -> void:
	if m_map_selectedPrivateShop.has(dwVirtualID):
		return
	var inst: Variant = GetPrivateShopInstance(dwVirtualID)
	if inst == null:
		return
	var d: Dictionary = inst
	var mm: Object = _get_minimap()
	if mm != null and mm.has_method("AddWayPoint"):
		mm.call("AddWayPoint", 0, dwVirtualID, float(d["x"]), -float(d["y"]), "", dwVirtualID)
	d["selected_effect"] = 1
	m_map_selectedPrivateShop[dwVirtualID] = d


# PythonPrivateShopManager.cpp:126 CPythonPrivateShop::UnselectSearchPrivateShop
func UnselectSearchPrivateShop(dwVirtualID: int) -> void:
	if not m_map_selectedPrivateShop.has(dwVirtualID):
		return
	var d: Dictionary = m_map_selectedPrivateShop[dwVirtualID]
	d["selected_effect"] = 0
	var mm: Object = _get_minimap()
	if mm != null and mm.has_method("RemoveWayPoint"):
		mm.call("RemoveWayPoint", int(d["dwVID"]))
	m_map_selectedPrivateShop.erase(dwVirtualID)


# PythonPrivateShopManager.cpp:140 CPythonPrivateShop::ClearSelectedSearchPrivateShop
func ClearSelectedSearchPrivateShop() -> void:
	var mm: Object = _get_minimap()
	for vid in m_map_selectedPrivateShop.keys():
		var d: Dictionary = m_map_selectedPrivateShop[vid]
		d["selected_effect"] = 0
		if mm != null and mm.has_method("RemoveWayPoint"):
			mm.call("RemoveWayPoint", int(d["dwVID"]))
	m_map_selectedPrivateShop.clear()


# PythonPrivateShopManager.cpp:255 CPythonPrivateShop::Destroy (instance part)
func Destroy() -> void:
	var tt: Object = _get_text_tail()
	for vid in m_map_privateShopInstance.keys():
		if tt != null and tt.has_method("DeletePrivateShopTextTail"):
			tt.call("DeletePrivateShopTextTail", int(vid))
	ClearSelectedSearchPrivateShop()
	m_map_privateShopInstance.clear()
	m_pSelectedInstance = null
