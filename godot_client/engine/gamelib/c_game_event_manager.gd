## Port of CGameEventManager (client/source/GameLib/GameEventManager.h,
## GameEventManager.cpp).
##
## Tracks the listener center position and dispatches range-culled cinematic /
## motion events (screen waving) to CGraphicBase::SetScreenEffectWaving.
class_name CGameEventManager
extends RefCounted

static var ms_singleton: CGameEventManager = null

var m_CenterPosition: Vector3 = Vector3.ZERO


static func Instance() -> CGameEventManager:
	if ms_singleton == null:
		ms_singleton = CGameEventManager.new()
	return ms_singleton


# GameEventManager.cpp:30 CGameEventManager::CGameEventManager
func _init() -> void:
	m_CenterPosition = Vector3.ZERO


# GameEventManager.cpp:4 CGameEventManager::SetCenterPosition
func SetCenterPosition(fx: float, fy: float, fz: float) -> void:
	m_CenterPosition.x = +fx
	m_CenterPosition.y = -fy
	m_CenterPosition.z = +fz


# GameEventManager.cpp:11 CGameEventManager::Update
func Update() -> void:
	pass


# GameEventManager.cpp:15 CGameEventManager::ProcessEventScreenWaving
func ProcessEventScreenWaving(pActorInstance: Variant, c_pData: Dictionary) -> void:
	var pixel_pos := Vector3.ZERO
	if pActorInstance is Vector3:
		pixel_pos = pActorInstance as Vector3
	elif pActorInstance is Object and pActorInstance != null:
		if pActorInstance.has_method("NEW_GetPixelPosition"):
			var p: Vector3 = pActorInstance.call("NEW_GetPixelPosition")
			# CActorInstance::GetPixelPosition stores render-space (x, -y, z)
			pixel_pos = Vector3(p.x, -p.y, p.z)
		elif pActorInstance.has_method("GetPixelPosition"):
			pixel_pos = pActorInstance.call("GetPixelPosition")
	elif pActorInstance is Dictionary:
		var d: Dictionary = pActorInstance
		pixel_pos = Vector3(float(d.get("x", 0.0)), float(d.get("y", 0.0)), float(d.get("z", 0.0)))
	else:
		return

	var fdx: float = pixel_pos.x - m_CenterPosition.x
	var fdy: float = pixel_pos.y - m_CenterPosition.y
	var fdz: float = pixel_pos.z - m_CenterPosition.z
	var affecting_range: float = float(c_pData.get("iAffectingRange", 0))
	if fdx * fdx + fdy * fdy + fdz * fdz > affecting_range * affecting_range:
		return

	var duration: float = float(c_pData.get("fDurationTime", 0.0))
	var power: int = int(c_pData.get("iPower", 0))
	CGraphicBase.new().SetScreenEffectWaving(duration, power)
