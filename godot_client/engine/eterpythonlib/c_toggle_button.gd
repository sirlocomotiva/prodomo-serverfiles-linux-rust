# PythonWindow.cpp: UI::CToggleButton, a button that flips between up and down on each press.
class_name CToggleButton
extends CButton


# PythonWindow.cpp:2226 CToggleButton::CToggleButton
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)


# PythonWindow.cpp:2233 CToggleButton::OnMouseLeftButtonDown
func OnMouseLeftButtonDown() -> bool:
	if not IsEnable():
		return true
	if m_isPressed:
		SetUp()
		if IsIn():
			SetCurrentVisual(m_overVisual)
		else:
			SetCurrentVisual(m_upVisual)
		CallHandler(m_poHandler, "OnToggleUp")
	else:
		Down()
		CallHandler(m_poHandler, "OnToggleDown")
	return true


# PythonWindow.cpp:2255 CToggleButton::OnMouseLeftButtonUp
func OnMouseLeftButtonUp() -> bool:
	return true


# PythonWindow.cpp:2260 CToggleButton::OnMouseOverIn
func OnMouseOverIn() -> void:
	if not IsEnable():
		return
	if not m_isPressed:
		SetCurrentVisual(m_overVisual)
	CallHandler(m_poHandler, "ShowToolTip")


# PythonWindow.cpp:2272 CToggleButton::OnMouseOverOut
func OnMouseOverOut() -> void:
	if not IsEnable():
		return
	if not m_isPressed:
		SetCurrentVisual(m_upVisual)
	CallHandler(m_poHandler, "HideToolTip")
