# EterLib/GrpExpandedImageInstance.cpp: CGraphicExpandedImageInstance, an image instance that
# also rotates around an origin, stretches by a rendering rectangle and blends in a mode.
# Under __BL_CLIP_MASK__ its OnRender takes the mask and ignores it, as the original does.
class_name CGraphicExpandedImageInstance
extends CGraphicImageInstance

# GrpExpandedImageInstance.h ERenderingMode
const RENDERING_MODE_NORMAL := 0
const RENDERING_MODE_SCREEN := 1
const RENDERING_MODE_COLOR_DODGE := 2
const RENDERING_MODE_MODULATE := 3

var m_fDepth: float = 0.0
var m_v2Origin: Vector2 = Vector2.ZERO
var m_fRotation: float = 0.0
## RECT of LONGs: the float products are truncated when stored.
var m_RenderingRect: Dictionary = {"left": 0, "top": 0, "right": 0, "bottom": 0}
var m_iRenderingMode: int = RENDERING_MODE_NORMAL


# GrpExpandedImageInstance.cpp:18 CGraphicExpandedImageInstance::New
static func New() -> CGraphicExpandedImageInstance:
	return CGraphicExpandedImageInstance.new()


# GrpExpandedImageInstance.cpp:23 CGraphicExpandedImageInstance::Delete
static func Delete(pkImgInst: CGraphicImageInstance) -> void:
	pkImgInst.Destroy()


# GrpExpandedImageInstance.cpp:235 CGraphicExpandedImageInstance::CGraphicExpandedImageInstance
func _init() -> void:
	super()
	Initialize()


# GrpExpandedImageInstance.cpp:30 CGraphicExpandedImageInstance::OnRender(RECT* rMask)
func OnRender(_rMask: Variant = null) -> void:
	var pImage := m_roImage
	var pTexture := pImage.GetTexturePointer()
	var c_rRect := pImage.GetRectReference()
	var rl: int = m_RenderingRect["left"]
	var rt: int = m_RenderingRect["top"]
	var rr: int = m_RenderingRect["right"]
	var rb: int = m_RenderingRect["bottom"]
	var texReverseWidth := 1.0 / float(pTexture.GetWidth())
	var texReverseHeight := 1.0 / float(pTexture.GetHeight())
	var su := (c_rRect.position.x - rl) * texReverseWidth
	var sv := (c_rRect.position.y - rt) * texReverseHeight
	var eu := (c_rRect.position.x + rr + c_rRect.size.x) * texReverseWidth
	var ev := (c_rRect.position.y + rb + c_rRect.size.y) * texReverseHeight
	var base := Vector2(m_v2Position.x - 0.5, m_v2Position.y - 0.5)
	var p := [base, base, base, base]
	if 0.0 == m_fRotation:
		var fimgWidth := float(pImage.GetWidth()) * m_v2Scale.x
		var fimgHeight := float(pImage.GetHeight()) * m_v2Scale.y
		p[0] += Vector2(-rl, -rt)
		p[1] += Vector2(fimgWidth + rr, -rt)
		p[2] += Vector2(-rl, fimgHeight + rb)
		p[3] += Vector2(fimgWidth + rr, fimgHeight + rb)
		# D3DCULL_CCW for a mirrored quad: the canvas draws both windings.
	else:
		var fimgHalfWidth := float(pImage.GetWidth()) / 2.0 * m_v2Scale.x
		var fimgHalfHeight := float(pImage.GetHeight()) / 2.0 * m_v2Scale.y
		for i in 4:
			p[i] += m_v2Origin
		var fRadian := deg_to_rad(m_fRotation)
		var c := cos(fRadian)
		var s := sin(fRadian)
		p[0] += Vector2((-fimgHalfWidth * c) - (-fimgHalfHeight * s), (-fimgHalfWidth * s) + (-fimgHalfHeight * c))
		p[1] += Vector2((+fimgHalfWidth * c) - (-fimgHalfHeight * s), (+fimgHalfWidth * s) + (-fimgHalfHeight * c))
		p[2] += Vector2((-fimgHalfWidth * c) - (+fimgHalfHeight * s), (-fimgHalfWidth * s) + (+fimgHalfHeight * c))
		p[3] += Vector2((+fimgHalfWidth * c) - (+fimgHalfHeight * s), (+fimgHalfWidth * s) + (+fimgHalfHeight * c))
	var st := CStateManager.Instance()
	match m_iRenderingMode:
		RENDERING_MODE_SCREEN, RENDERING_MODE_COLOR_DODGE:
			st.SaveRenderState(CStateManager.D3DRS_SRCBLEND, CStateManager.D3DBLEND_INVDESTCOLOR)
			st.SaveRenderState(CStateManager.D3DRS_DESTBLEND, CStateManager.D3DBLEND_ONE)
		RENDERING_MODE_MODULATE:
			st.SaveRenderState(CStateManager.D3DRS_SRCBLEND, CStateManager.D3DBLEND_ZERO)
			st.SaveRenderState(CStateManager.D3DRS_DESTBLEND, CStateManager.D3DBLEND_SRCCOLOR)
	_DrawQuad(pTexture,
			PackedVector3Array([Vector3(p[0].x, p[0].y, m_fDepth), Vector3(p[1].x, p[1].y, m_fDepth),
				Vector3(p[2].x, p[2].y, m_fDepth), Vector3(p[3].x, p[3].y, m_fDepth)]),
			PackedVector2Array([Vector2(su, sv), Vector2(eu, sv), Vector2(su, ev), Vector2(eu, ev)]),
			CGraphicBase.D3DXColorToDword(m_DiffuseColor))
	match m_iRenderingMode:
		RENDERING_MODE_SCREEN, RENDERING_MODE_COLOR_DODGE, RENDERING_MODE_MODULATE:
			st.RestoreRenderState(CStateManager.D3DRS_SRCBLEND)
			st.RestoreRenderState(CStateManager.D3DRS_DESTBLEND)
	st.SetRenderState(CStateManager.D3DRS_CULLMODE, CStateManager.D3DCULL_CW)


# GrpExpandedImageInstance.cpp:154 CGraphicExpandedImageInstance::SetDepth
func SetDepth(fDepth: float) -> void:
	m_fDepth = fDepth


# GrpExpandedImageInstance.cpp:159/164 CGraphicExpandedImageInstance::SetOrigin; with no
# argument the origin is the image's centre.
func SetOrigin(fx: Variant = null, fy: Variant = null) -> void:
	if fx == null:
		SetOrigin(float(GetWidth()) / 2.0, float(GetHeight()) / 2.0)
		return
	m_v2Origin = Vector2(float(fx), float(fy))


# GrpExpandedImageInstance.cpp:170 CGraphicExpandedImageInstance::SetRotation
func SetRotation(fRotation: float) -> void:
	m_fRotation = fRotation


# GrpExpandedImageInstance.cpp:175 CGraphicExpandedImageInstance::SetScale
func SetScale(fx: float, fy: float) -> void:
	m_v2Scale = Vector2(fx, fy)


# GrpExpandedImageInstance.cpp:181 CGraphicExpandedImageInstance::SetRenderingRect
func SetRenderingRect(fLeft: float, fTop: float, fRight: float, fBottom: float) -> void:
	if IsEmpty():
		return
	var fWidth := float(GetWidth())
	var fHeight := float(GetHeight())
	m_RenderingRect = {"left": int(fWidth * fLeft), "top": int(fHeight * fTop),
		"right": int(fWidth * fRight), "bottom": int(fHeight * fBottom)}


# GrpExpandedImageInstance.cpp:197 CGraphicExpandedImageInstance::SetRenderingMode
func SetRenderingMode(iMode: int) -> void:
	m_iRenderingMode = iMode


# GrpExpandedImageInstance.cpp:202 CGraphicExpandedImageInstance::Type
static func Type() -> int:
	return "CGraphicExpandedImageInstance".hash()


# GrpExpandedImageInstance.cpp:208 CGraphicExpandedImageInstance::OnSetImagePointer
func OnSetImagePointer() -> void:
	if IsEmpty():
		return
	SetOrigin(float(GetWidth()) / 2.0, float(GetHeight()) / 2.0)


# GrpExpandedImageInstance.cpp:216 CGraphicExpandedImageInstance::OnIsType. Defect fix
# (ADR-0008): legacy returns CGraphicImageInstance::IsType(dwType), which is the virtual
# OnIsType again, so asking about any other type recursed until the stack overflowed; here it
# asks the base class's OnIsType.
func OnIsType(dwType: int) -> bool:
	if CGraphicExpandedImageInstance.Type() == dwType:
		return true
	return super.OnIsType(dwType)


# GrpExpandedImageInstance.cpp:224 CGraphicExpandedImageInstance::Initialize
func Initialize() -> void:
	super.Initialize()
	m_iRenderingMode = RENDERING_MODE_NORMAL
	m_fDepth = 0.0
	m_v2Origin = Vector2.ZERO
	m_v2Scale = Vector2.ONE
	m_fRotation = 0.0
	m_RenderingRect = {"left": 0, "top": 0, "right": 0, "bottom": 0}


# GrpExpandedImageInstance.cpp:230 CGraphicExpandedImageInstance::Destroy
func Destroy() -> void:
	super.Destroy()
	Initialize()
