## Port of CPythonCharacterManager's instance bookkeeping (source/UserInterface/
## PythonCharacterManager.cpp): the map of live instances by virtual ID and the instance the
## `chr` module's functions act on (m_pkInstBind). An instance keeps the values CInstanceBase
## is given (race, armor, hair, sash, name, rotation, shown, the motions asked for); building
## and animating the 3D actor from them (CInstanceBase::SetRace loading the race data,
## SetArmor the model, the motion queue, Update/Deform/Render) is the 3D engine port's, which
## replaces SInstance with CInstanceBase.
class_name CPythonCharacterManager
extends RefCounted

static var ms_singleton: CPythonCharacterManager = null


## The CInstanceBase values the intro windows set and read.
class SInstance:
	extends RefCounted
	var m_dwVirtualID := 0
	var m_stName := ""
	var m_dwRace := 0
	var m_dwArmor := 0
	var m_dwHair := 0
	var m_dwSash := 0
	var m_fRotation := 0.0
	var m_isShow := true
	var m_iMotionMode := 0
	var m_wLoopMotion := 0
	## [motion index, blend time] in the order PushOnceMotion asked for them.
	var m_kOnceMotions: Array = []


## PythonCharacterManager.h m_kAliveInstMap: virtual ID -> SInstance.
var m_kAliveInstMap: Dictionary = {}
var m_pkInstBind: SInstance = null


static func Instance() -> CPythonCharacterManager:
	if ms_singleton == null:
		ms_singleton = CPythonCharacterManager.new()
	return ms_singleton


# PythonCharacterManager.cpp:574 CPythonCharacterManager::RegisterInstance
func RegisterInstance(VirtualID: int) -> SInstance:
	if m_kAliveInstMap.has(VirtualID):
		return null
	var pCharacterInstance := SInstance.new()
	m_kAliveInstMap[VirtualID] = pCharacterInstance
	return pCharacterInstance


# PythonCharacterManager.cpp:589 CPythonCharacterManager::DeleteInstance: the bound instance
# is unbound with it (m_pkInstBind = NULL).
func DeleteInstance(dwDelVID: int) -> void:
	if not m_kAliveInstMap.has(dwDelVID):
		print("DeleteCharacterInstance: no vid by %d" % dwDelVID)
		return
	var pkInstDel: SInstance = m_kAliveInstMap[dwDelVID]
	if pkInstDel == m_pkInstBind:
		m_pkInstBind = null
	m_kAliveInstMap.erase(dwDelVID)


# PythonCharacterManager.cpp:635 CPythonCharacterManager::SelectInstance: an unknown ID keeps
# the instance bound before.
func SelectInstance(VirtualID: int) -> void:
	if not m_kAliveInstMap.has(VirtualID):
		print("SelectCharacterInstance: no vid by %d" % VirtualID)
		return
	m_pkInstBind = m_kAliveInstMap[VirtualID]


# PythonCharacterManager.cpp:648 CPythonCharacterManager::GetInstancePtr
func GetInstancePtr(VirtualID: int) -> SInstance:
	return m_kAliveInstMap.get(VirtualID, null)


# PythonCharacterManager.cpp:673 CPythonCharacterManager::GetSelectedInstancePtr
func GetSelectedInstancePtr() -> SInstance:
	return m_pkInstBind
