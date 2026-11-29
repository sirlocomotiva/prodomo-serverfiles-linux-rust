# PythonWindow.cpp: UI::CExpandedImageBox, an image box that can scale, rotate and crop.
class_name CExpandedImageBox
extends CImageBox


# PythonWindow.cpp:1625 CExpandedImageBox::Type
static func Type() -> int:
	return "CExpandedImageBox".hash()


# PythonWindow.cpp:1631 CExpandedImageBox::OnIsType. Quirk kept: it answers only for its own
# type, so IsType(CWindow::Type()) is false for an expanded image box.
func OnIsType(dwType: int) -> bool:
	if CExpandedImageBox.Type() == dwType:
		return true
	return false


# PythonWindow.cpp:1639 CExpandedImageBox::CExpandedImageBox
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)


# PythonWindow.cpp:1647 CExpandedImageBox::OnCreateInstance
func OnCreateInstance() -> void:
	OnDestroyInstance()
	m_pImageInstance = CGraphicExpandedImageInstance.New()


# PythonWindow.cpp:1653 CExpandedImageBox::OnDestroyInstance
func OnDestroyInstance() -> void:
	if m_pImageInstance:
		CGraphicExpandedImageInstance.Delete(m_pImageInstance)
		m_pImageInstance = null


# PythonWindow.cpp:1662 CExpandedImageBox::SetScale. The window takes the image's size times the
# scale, truncated as `long(float)` truncates. `fx` and `fy` are C `float`s (PyTuple_GetFloat) and
# the product is a `float`: 90 * 1.3f is 116.99999, so 116, where a double product gives 117.
func SetScale(fx: float, fy: float) -> void:
	if not m_pImageInstance:
		return
	var f32 := PackedFloat32Array([fx, fy])
	(m_pImageInstance as CGraphicExpandedImageInstance).SetScale(f32[0], f32[1])
	var size := PackedFloat32Array([float(GetWidth()) * f32[0], float(GetHeight()) * f32[1]])
	SetSize(int(size[0]), int(size[1]))


# PythonWindow.cpp:1670 CExpandedImageBox::SetOrigin
func SetOrigin(fx: float, fy: float) -> void:
	if not m_pImageInstance:
		return
	(m_pImageInstance as CGraphicExpandedImageInstance).SetOrigin(fx, fy)


# PythonWindow.cpp:1677 CExpandedImageBox::SetRotation
func SetRotation(fRotation: float) -> void:
	if not m_pImageInstance:
		return
	(m_pImageInstance as CGraphicExpandedImageInstance).SetRotation(fRotation)


# PythonWindow.cpp:1684 CExpandedImageBox::SetRenderingRect
func SetRenderingRect(fLeft: float, fTop: float, fRight: float, fBottom: float) -> void:
	if not m_pImageInstance:
		return
	(m_pImageInstance as CGraphicExpandedImageInstance).SetRenderingRect(
			fLeft, fTop, fRight, fBottom)


# PythonWindow.cpp:1692 CExpandedImageBox::SetRenderingMode. Defect fix (ADR-0008): legacy
# dereferences the instance without the null check its siblings make, so a call before LoadImage
# crashed the client; here it does nothing.
func SetRenderingMode(iMode: int) -> void:
	if not m_pImageInstance:
		return
	(m_pImageInstance as CGraphicExpandedImageInstance).SetRenderingMode(iMode)


# PythonWindow.cpp:1697 CExpandedImageBox::OnUpdate: calls the handler's OnUpdate and does not
# refresh the clipping mask.
func OnUpdate() -> void:
	CallHandler(m_poHandler, "OnUpdate")


# PythonWindow.cpp:1702 CExpandedImageBox::OnRender (no mask)
func OnRender() -> void:
	if not m_pImageInstance:
		return
	if IsShow():
		m_pImageInstance.Render()
