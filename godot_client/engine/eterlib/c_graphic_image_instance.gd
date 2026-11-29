# EterLib/GrpImageInstance.cpp: CGraphicImageInstance, one drawing of an image at a position,
# scale and diffuse colour. __BL_CLIP_MASK__ is live (UserInterface/Locale_inc.h:109):
# Render takes the mask rectangle; ENABLE_WINDOW_SLIDE_EFFECT is not defined.
class_name CGraphicImageInstance
extends RefCounted

# GrpBase.h:120 c_FillRectIndices
const FILL_RECT_INDICES: PackedInt32Array = [0, 2, 1, 2, 3, 1]

var m_DiffuseColor: Color = Color(1, 1, 1, 1)
var m_v2Position: Vector2 = Vector2.ZERO
var m_v2Scale: Vector2 = Vector2.ONE
## CGraphicImage::TRef: the image, referenced while it is set.
var m_roImage: CGraphicImage = null


# GrpImageInstance.cpp:22 CGraphicImageInstance::New (the CDynamicPool is the allocator)
static func New() -> CGraphicImageInstance:
	return CGraphicImageInstance.new()


# GrpImageInstance.cpp:27 CGraphicImageInstance::Delete
static func Delete(pkImgInst: CGraphicImageInstance) -> void:
	pkImgInst.Destroy()


# GrpImageInstance.cpp:12 CGraphicImageInstance::CreateSystem / DestroySystem: the pool.
static func CreateSystem(_uCapacity: int) -> void:
	pass


static func DestroySystem() -> void:
	pass


# GrpImageInstance.cpp:353 CGraphicImageInstance::CGraphicImageInstance
func _init() -> void:
	Initialize()


# GrpImageInstance.cpp:41 CGraphicImageInstance::Render(RECT* rMask)
func Render(rMask: Variant = null) -> void:
	if IsEmpty():
		return
	OnRender(rMask)


## The vertices of a PDT quad, drawn as DEFAULT_IB_FILL_RECT with the image's texture.
static func _DrawQuad(pTexture: CGraphicTexture, p: PackedVector3Array, uv: PackedVector2Array,
		dwDiffuse: int) -> void:
	var st := CStateManager.Instance()
	st.SetTexture(0, pTexture.GetD3DTexture())
	st.SetTexture(1, null)
	st.DrawIndexedPrimitive(CStateManager.D3DPT_TRIANGLELIST, FILL_RECT_INDICES, p,
			PackedInt64Array([dwDiffuse, dwDiffuse, dwDiffuse, dwDiffuse]), uv)


# GrpImageInstance.cpp:68 CGraphicImageInstance::OnRender(RECT* rMask)
func OnRender(rMask: Variant = null) -> void:
	var pImage := m_roImage
	var pTexture := pImage.GetTexturePointer()
	var fimgWidth := m_roImage.GetWidth() * m_v2Scale.x
	var fimgHeight := m_roImage.GetHeight() * m_v2Scale.y
	var c_rRect := pImage.GetRectReference()
	var texReverseWidth := 1.0 / float(pTexture.GetWidth())
	var texReverseHeight := 1.0 / float(pTexture.GetHeight())
	var su := c_rRect.position.x * texReverseWidth
	var sv := c_rRect.position.y * texReverseHeight
	var eu := (c_rRect.position.x + c_rRect.size.x) * texReverseWidth
	var ev := (c_rRect.position.y + c_rRect.size.y) * texReverseHeight
	var v1 := m_v2Position.x - 0.5
	var v2 := m_v2Position.y - 0.5
	var v3 := m_v2Position.x + fimgWidth - 0.5
	var v4 := m_v2Position.y + fimgHeight - 0.5
	if rMask != null:
		var v5 := v3 - v1
		var v6 := v4 - v2
		var v7 := eu - su
		var v8 := ev - sv
		if v3 < rMask.left:
			return
		if v1 < rMask.left:
			var fCal: float = rMask.left - v1
			su += fCal / v5 * v7
			v1 += fCal
		if v4 < rMask.top:
			return
		if v2 < rMask.top:
			var fCal: float = rMask.top - v2
			sv += fCal / v6 * v8
			v2 += fCal
		if v1 > rMask.right:
			return
		if v1 < rMask.right and v3 > rMask.right:
			var fCal: float = v3 - rMask.right
			v3 -= fCal
			eu -= fCal / v5 * v7
		if v2 > rMask.bottom:
			return
		if v2 < rMask.bottom and v4 > rMask.bottom:
			var fCal: float = v4 - rMask.bottom
			ev -= v8 * fCal / v6
			v4 -= fCal
	_DrawQuad(pTexture,
			PackedVector3Array([Vector3(v1, v2, 0), Vector3(v3, v2, 0), Vector3(v1, v4, 0), Vector3(v3, v4, 0)]),
			PackedVector2Array([Vector2(su, sv), Vector2(eu, sv), Vector2(su, ev), Vector2(eu, ev)]),
			CGraphicBase.D3DXColorToDword(m_DiffuseColor))


# GrpImageInstance.cpp:247 CGraphicImageInstance::GetTextureReference
func GetTextureReference() -> CGraphicTexture:
	return m_roImage.GetTextureReference()


# GrpImageInstance.cpp:252 CGraphicImageInstance::GetTexturePointer
func GetTexturePointer() -> CGraphicTexture:
	return m_roImage.GetTexturePointer() if m_roImage else null


# GrpImageInstance.cpp:258 CGraphicImageInstance::GetGraphicImagePointer
func GetGraphicImagePointer() -> CGraphicImage:
	return m_roImage


# GrpImageInstance.cpp:263 CGraphicImageInstance::GetWidth
func GetWidth() -> int:
	if IsEmpty():
		return 0
	return m_roImage.GetWidth()


# GrpImageInstance.cpp:271 CGraphicImageInstance::GetHeight
func GetHeight() -> int:
	if IsEmpty():
		return 0
	return m_roImage.GetHeight()


# GrpImageInstance.cpp:279 CGraphicImageInstance::SetDiffuseColor
func SetDiffuseColor(fr: float, fg: float, fb: float, fa: float) -> void:
	m_DiffuseColor = Color(fr, fg, fb, fa)


## GrpImageInstance.h:50 GetDiffuseColor. The original hands out a reference the caller may write
## through; a Color is a value here, so a caller changes the colour with SetDiffuseColor.
func GetDiffuseColor() -> Color:
	return m_DiffuseColor


# GrpImageInstance.cpp:286 CGraphicImageInstance::SetScale
func SetScale(fx: float, fy: float) -> void:
	m_v2Scale = Vector2(fx, fy)


# GrpImageInstance.cpp:291 CGraphicImageInstance::SetPosition
func SetPosition(fx: float, fy: float) -> void:
	m_v2Position = Vector2(fx, fy)


## Ref.h CRef::SetPointer: references the new object, then releases the old.
func _SetPointer(pImage: CGraphicImage) -> void:
	var pOld := m_roImage
	m_roImage = pImage
	if m_roImage:
		m_roImage.AddReference()
	if pOld:
		pOld.Release()


# GrpImageInstance.cpp:297 CGraphicImageInstance::SetImagePointer
func SetImagePointer(pImage: CGraphicImage) -> void:
	_SetPointer(pImage)
	OnSetImagePointer()


# GrpImageInstance.cpp:304 CGraphicImageInstance::ReloadImagePointer
func ReloadImagePointer(pImage: CGraphicImage) -> void:
	if m_roImage == null:
		SetImagePointer(pImage)
		return
	m_roImage.Reload()


# GrpImageInstance.cpp:318 CGraphicImageInstance::IsEmpty
func IsEmpty() -> bool:
	if m_roImage != null and not m_roImage.IsEmpty():
		return false
	return true


# GrpImageInstance.cpp:326 CGraphicImageInstance::operator ==
func Equals(rhs: CGraphicImageInstance) -> bool:
	return m_roImage == rhs.m_roImage


# GrpImageInstance.cpp:331 CGraphicImageInstance::Type
static func Type() -> int:
	return "CGraphicImageInstance".hash()


# GrpImageInstance.cpp:337 CGraphicImageInstance::IsType
func IsType(dwType: int) -> bool:
	return OnIsType(dwType)


# GrpImageInstance.cpp:342 CGraphicImageInstance::OnIsType
func OnIsType(dwType: int) -> bool:
	return CGraphicImageInstance.Type() == dwType


# GrpImageInstance.cpp:350 CGraphicImageInstance::OnSetImagePointer
func OnSetImagePointer() -> void:
	pass


# GrpImageInstance.cpp:354 CGraphicImageInstance::Initialize
func Initialize() -> void:
	m_DiffuseColor = Color(1, 1, 1, 1)
	m_v2Position = Vector2.ZERO
	m_v2Scale = Vector2.ONE


# GrpImageInstance.cpp:361 CGraphicImageInstance::Destroy
func Destroy() -> void:
	_SetPointer(null)
	Initialize()
