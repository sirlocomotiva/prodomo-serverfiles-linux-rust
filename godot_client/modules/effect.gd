## Port of the "effect" module (source/UserInterface/PythonEffectModule.cpp).
class_name effect
extends effect_constants


# PythonEffectModule.cpp:5 effectRegisterEffect
static func RegisterEffect(szFileName: String) -> void:
	CEffectManager.Instance().RegisterEffect(szFileName)


# PythonEffectModule.cpp:15 effectUpdate
static func Update() -> void:
	CEffectManager.Instance().Update()


# PythonEffectModule.cpp:21 effectRender
static func Render() -> void:
	CEffectManager.Instance().Render()


# PythonEffectModule.cpp:27 effectCreateEffect
static func CreateEffect(szEffectName: String) -> int:
	var pixel_pos := Vector3.ZERO
	# Defect: PythonEffectModule.cpp:35 dereferences GetSelectedInstancePtr() without null check.
	if ClassDB.class_exists(&"CPythonCharacterManager") or Engine.has_meta("CPythonCharacterManager"):
		pass
	var chrmgr_cls: Variant = load("res://engine/userinterface/c_python_character_manager.gd")
	if chrmgr_cls != null and chrmgr_cls.has_method("Instance"):
		var mgr: Variant = chrmgr_cls.call("Instance")
		if mgr != null and mgr.has_method("GetSelectedInstancePtr"):
			var pInstance: Variant = mgr.call("GetSelectedInstancePtr")
			if pInstance != null and pInstance.has_method("NEW_GetPixelPosition"):
				var pos: Variant = pInstance.call("NEW_GetPixelPosition")
				if pos is Vector3:
					pixel_pos = pos
	return CEffectManager.Instance().CreateEffect(szEffectName, pixel_pos, Vector3.ZERO)


# PythonEffectModule.cpp:41 effectDeleteEffect
static func DeleteEffect(iIndex: int) -> void:
	CEffectManager.Instance().DestroyEffectInstance(iIndex)


# PythonEffectModule.cpp:52 effectSetPosition
static func SetPosition(iIndex: int, fx: float, fy: float, fz: float) -> void:
	CEffectManager.Instance().SelectEffectInstance(iIndex)
	CEffectManager.Instance().SetEffectInstancePosition(Vector3(fx, fy, fz))


# PythonEffectModule.cpp:73 effectRegisterIndexedFlyData
static func RegisterIndexedFlyData(iIndex: int, iType: int, szFlyDataName: String) -> void:
	CFlyingManager.Instance().RegisterIndexedFlyData(iIndex, iType, szFlyDataName)
