## Port of the "grpThing" module (source/EterPythonLib/PythonGraphicThingModule.cpp).
class_name grpThing
extends grpThing_constants

static var _next_handle: int = 1
static var _instances: Dictionary = {} # handle (int) -> Dictionary


# PythonGraphicThingModule.cpp:16 grpThingGenerate
static func Generate(szFileName: String) -> int:
	if szFileName.is_empty():
		return 0
	var handle := _next_handle
	_next_handle += 1
	_instances[handle] = {
		"file_name": szFileName,
		"position": Vector3.ZERO,
		"rotation": 0.0,
		"scale": Vector3.ONE,
		"updated_count": 0,
		"rendered_count": 0,
	}
	return handle


# PythonGraphicThingModule.cpp:38 grpThingDelete
static func Delete(handle: int) -> void:
	if handle == 0 or not _instances.has(handle):
		return
	_instances.erase(handle)


# PythonGraphicThingModule.cpp:48 grpThingSetFileName
static func SetFileName(handle: int, szFileName: String) -> void:
	if handle == 0 or not _instances.has(handle):
		return
	var inst: Dictionary = _instances[handle]
	inst["file_name"] = szFileName


# PythonGraphicThingModule.cpp:71 grpThingRender
static func Render(handle: int) -> void:
	if handle == 0 or not _instances.has(handle):
		return
	var inst: Dictionary = _instances[handle]
	inst["rendered_count"] = int(inst["rendered_count"]) + 1


# PythonGraphicThingModule.cpp:81 grpThingUpdate
static func Update(handle: int) -> void:
	if handle == 0 or not _instances.has(handle):
		return
	var inst: Dictionary = _instances[handle]
	inst["updated_count"] = int(inst["updated_count"]) + 1


# PythonGraphicThingModule.cpp:92 grpSetThingPosition
static func SetPosition(handle: int, x: float, y: float, z: float) -> void:
	if handle == 0 or not _instances.has(handle):
		return
	var inst: Dictionary = _instances[handle]
	inst["position"] = Vector3(x, y, z)


# PythonGraphicThingModule.cpp:114 grpSetThingRotation
static func SetRotation(handle: int, fDegree: float) -> void:
	if handle == 0 or not _instances.has(handle):
		return
	var inst: Dictionary = _instances[handle]
	inst["rotation"] = fDegree


# PythonGraphicThingModule.cpp:128 grpSetThingScale
static func SetScale(handle: int, x: float, y: float, z: float) -> void:
	if handle == 0 or not _instances.has(handle):
		return
	var inst: Dictionary = _instances[handle]
	inst["scale"] = Vector3(x, y, z)


static func _GetInstance(handle: int) -> Dictionary:
	return _instances.get(handle, {})
