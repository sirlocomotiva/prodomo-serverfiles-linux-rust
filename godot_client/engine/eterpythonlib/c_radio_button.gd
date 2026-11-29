# PythonWindow.cpp: UI::CRadioButton, a button that stays down until released by code.
class_name CRadioButton
extends CButton


# PythonWindow.cpp:2173 CRadioButton::CRadioButton
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)


# PythonWindow.cpp:2180 CRadioButton::OnMouseLeftButtonDown
func OnMouseLeftButtonDown() -> bool:
	if not IsEnable():
		return true
	if not m_isPressed:
		Down()
		CallHandler(m_poHandler, "CallEvent")
	return true


# PythonWindow.cpp:2193 CRadioButton::OnMouseLeftButtonUp
func OnMouseLeftButtonUp() -> bool:
	return true


# PythonWindow.cpp:2197 CRadioButton::OnMouseOverIn
func OnMouseOverIn() -> void:
	if not IsEnable():
		return
	if not m_isPressed:
		SetCurrentVisual(m_overVisual)
	CallHandler(m_poHandler, "ShowToolTip")


# PythonWindow.cpp:2209 CRadioButton::OnMouseOverOut
func OnMouseOverOut() -> void:
	if not IsEnable():
		return
	if not m_isPressed:
		SetCurrentVisual(m_upVisual)
	CallHandler(m_poHandler, "HideToolTip")
