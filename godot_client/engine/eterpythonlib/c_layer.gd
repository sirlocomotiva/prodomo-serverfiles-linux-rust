# PythonWindow.h: UI::CLayer, one of the five layers CWindowManager puts under its root.
class_name CLayer
extends CWindow


# PythonWindow.h CLayer::CLayer
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)


# PythonWindow.h CLayer::IsWindow
func IsWindow() -> bool:
	return false
