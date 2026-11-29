## Port of the "fly" module (source/UserInterface/PythonFlyModule.cpp).
class_name fly
extends fly_constants


# PythonFlyModule.cpp:3 flyUpdate
static func Update() -> void:
	CFlyingManager.Instance().Update()


# PythonFlyModule.cpp:9 flyRender
static func Render() -> void:
	CFlyingManager.Instance().Render()
