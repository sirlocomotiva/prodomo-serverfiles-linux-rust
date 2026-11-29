## Port of CPythonPlayerEventHandler (client/source/UserInterface/PythonPlayerEventHandler.cpp):
## Bridges CInstanceBase movement, attack, skill, and hit-frame callbacks to CPythonNetworkStream
## (`SendCharacterStatePacket`, `SendAttackPacket`) and `CPythonPlayer` (`SetTarget`, affects).
class_name CPythonPlayerEventHandler
extends RefCounted

static var ms_singleton: CPythonPlayerEventHandler = null
const _FUNC_WAIT := 0
const _FUNC_MOVE := 1
const _FUNC_COMBO := 3
const _FUNC_SKILL := 0x80

var m_kPPosPrevWaiting: Vector3 = Vector3.ZERO
var m_dwNextWaitingNotifyTime: int = 0
var m_dwNextMovingNotifyTime: int = 0

static func Instance() -> CPythonPlayerEventHandler:
	if ms_singleton == null:
		ms_singleton = CPythonPlayerEventHandler.new()
	return ms_singleton


static func _IsLiveGameStream() -> CPythonNetworkStream:
	var ns := CPythonNetworkStream.Instance()
	if ns == null or not ns.IsGameOnline() or ns.m_strPhase != "Game":
		return null
	return ns


# PythonPlayerEventHandler.cpp:17 CPythonPlayerEventHandler::OnClearAffects
func OnClearAffects() -> void:
	CPythonPlayer.Instance().ClearAffects()


# PythonPlayerEventHandler.cpp:22 CPythonPlayerEventHandler::OnSetAffect
func OnSetAffect(uAffect: int) -> void:
	CPythonPlayer.Instance().SetAffect(uAffect)


# PythonPlayerEventHandler.cpp:27 CPythonPlayerEventHandler::OnResetAffect
func OnResetAffect(uAffect: int) -> void:
	CPythonPlayer.Instance().ResetAffect(uAffect)


# PythonPlayerEventHandler.cpp:32 CPythonPlayerEventHandler::OnSyncing
func OnSyncing(kPPosSelf: Vector3) -> void:
	m_kPPosPrevWaiting = kPPosSelf


# PythonPlayerEventHandler.cpp:38 CPythonPlayerEventHandler::OnWaiting
func OnWaiting(kPPosSelf: Vector3, fAdvRotSelf: float) -> void:
	var dwCurTime: int = Time.get_ticks_msec()
	if m_dwNextWaitingNotifyTime > dwCurTime:
		return
	m_dwNextWaitingNotifyTime = dwCurTime + 100
	var dx: float = m_kPPosPrevWaiting.x - kPPosSelf.x
	var dy: float = m_kPPosPrevWaiting.y - kPPosSelf.y
	if sqrt(dx * dx + dy * dy) < 1.0:
		return
	m_kPPosPrevWaiting = kPPosSelf
	var ns := _IsLiveGameStream()
	if ns != null:
		ns.SendCharacterStatePacket(Vector2(kPPosSelf.x, kPPosSelf.y), fAdvRotSelf, _FUNC_WAIT, 0)


# PythonPlayerEventHandler.cpp:62 CPythonPlayerEventHandler::OnMoving
func OnMoving(kPPosSelf: Vector3, fAdvRotSelf: float) -> void:
	var dwCurTime: int = Time.get_ticks_msec()
	if m_dwNextMovingNotifyTime > dwCurTime:
		return
	m_dwNextMovingNotifyTime = dwCurTime + 300
	var ns := _IsLiveGameStream()
	if ns != null:
		ns.SendCharacterStatePacket(Vector2(kPPosSelf.x, kPPosSelf.y), fAdvRotSelf, _FUNC_MOVE, 0)


# PythonPlayerEventHandler.cpp:76 CPythonPlayerEventHandler::OnMove
func OnMove(kPPosSelf: Vector3, fAdvRotSelf: float) -> void:
	var dwCurTime: int = Time.get_ticks_msec()
	m_dwNextWaitingNotifyTime = dwCurTime + 100
	m_dwNextMovingNotifyTime = dwCurTime + 300
	var ns := _IsLiveGameStream()
	if ns != null:
		ns.SendCharacterStatePacket(Vector2(kPPosSelf.x, kPPosSelf.y), fAdvRotSelf, _FUNC_MOVE, 0)


# PythonPlayerEventHandler.cpp:88 CPythonPlayerEventHandler::OnStop
func OnStop(kPPosSelf: Vector3, fAdvRotSelf: float) -> void:
	m_kPPosPrevWaiting = kPPosSelf
	var ns := _IsLiveGameStream()
	if ns != null:
		ns.SendCharacterStatePacket(Vector2(kPPosSelf.x, kPPosSelf.y), fAdvRotSelf, _FUNC_WAIT, 0)


# PythonPlayerEventHandler.cpp:96 CPythonPlayerEventHandler::OnWarp
func OnWarp(kPPosSelf: Vector3, fAdvRotSelf: float) -> void:
	var ns := _IsLiveGameStream()
	if ns != null:
		ns.SendCharacterStatePacket(Vector2(kPPosSelf.x, kPPosSelf.y), fAdvRotSelf, _FUNC_WAIT, 0)


# PythonPlayerEventHandler.cpp:102 CPythonPlayerEventHandler::OnAttack
func OnAttack(kPPosSelf: Vector3, fAdvRotSelf: float, wMotionIndex: int) -> void:
	var ns := _IsLiveGameStream()
	if ns != null:
		ns.SendCharacterStatePacket(Vector2(kPPosSelf.x, kPPosSelf.y), fAdvRotSelf, _FUNC_COMBO, wMotionIndex & 0xFF)


# PythonPlayerEventHandler.cpp:120 CPythonPlayerEventHandler::OnUseSkill
func OnUseSkill(kPPosSelf: Vector3, fAdvRotSelf: float, uMotSkill: int, uArg: int) -> void:
	var ns := _IsLiveGameStream()
	if ns != null:
		ns.SendCharacterStatePacket(Vector2(kPPosSelf.x, kPPosSelf.y), fAdvRotSelf, _FUNC_SKILL | (uMotSkill & 0x7F), uArg & 0xFF)


# PythonPlayerEventHandler.cpp:130 CPythonPlayerEventHandler::OnChangeShape
func OnChangeShape() -> void:
	CPythonPlayer.Instance().EndKeyWalkingImmediately()


# PythonPlayerEventHandler.cpp:135 CPythonPlayerEventHandler::OnHit
func OnHit(uSkill: int, rkInstVictim: Variant, isSendPacket: bool = true) -> void:
	if rkInstVictim == null:
		return
	var dwVIDVictim: int = int(rkInstVictim.call("GetVirtualID"))
	CPythonPlayer.Instance().SetTarget(dwVIDVictim, false)
	if isSendPacket:
		var ns := _IsLiveGameStream()
		if ns != null:
			ns.SendAttackPacket(uSkill, dwVIDVictim)
