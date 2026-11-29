# EterLib/GrpMarkInstance.cpp: CGraphicMarkInstance, one 16x12 guild mark cut from a mark image
# by its index.
class_name CGraphicMarkInstance
extends RefCounted

# GrpMarkInstance.h:48
const MARK_WIDTH := 16
const MARK_HEIGHT := 12

var m_DiffuseColor: Color = Color(1, 1, 1, 1)
var m_v2Position: Vector2 = Vector2.ZERO
var m_uIndex: int = 0
var m_fScale: float = 1.0
var m_fDepth: float = 0.0
var m_roImage: CGraphicImage = null
var m_stImageFileName: String = ""


# GrpMarkInstance.cpp:7 CGraphicMarkInstance::SetImageFileName
func SetImageFileName(c_szFileName: String) -> void:
	m_stImageFileName = c_szFileName


# GrpMarkInstance.cpp:12 CGraphicMarkInstance::GetImageFileName
func GetImageFileName() -> String:
	return m_stImageFileName


static func CreateSystem(_uCapacity: int) -> void:
	pass


static func DestroySystem() -> void:
	pass


# GrpMarkInstance.cpp:27 CGraphicMarkInstance::New
static func New() -> CGraphicMarkInstance:
	return CGraphicMarkInstance.new()


# GrpMarkInstance.cpp:32 CGraphicMarkInstance::Delete
static func Delete(pkImgInst: CGraphicMarkInstance) -> void:
	pkImgInst.Destroy()


func _init() -> void:
	Initialize()


# GrpMarkInstance.cpp:42 CGraphicMarkInstance::Render
func Render() -> void:
	if IsEmpty():
		return
	OnRender()


# GrpMarkInstance.cpp:57 CGraphicMarkInstance::OnRender
func OnRender() -> void:
	var pImage := m_roImage
	var pTexture := pImage.GetTexturePointer()
	var uColCount := pImage.GetWidth() / MARK_WIDTH
	if uColCount <= 0:
		return
	var uCol := m_uIndex % uColCount
	var uRow := m_uIndex / uColCount
	var kLeft := uCol * MARK_WIDTH
	var kTop := uRow * MARK_HEIGHT
	var kRight := kLeft + MARK_WIDTH
	var kBottom := kTop + MARK_HEIGHT
	var texReverseWidth := 1.0 / float(pTexture.GetWidth())
	var texReverseHeight := 1.0 / float(pTexture.GetHeight())
	var su := kLeft * texReverseWidth
	var sv := kTop * texReverseHeight
	var eu := kRight * texReverseWidth
	var ev := kBottom * texReverseHeight
	var fRenderWidth := MARK_WIDTH * m_fScale
	var fRenderHeight := MARK_HEIGHT * m_fScale
	var x0 := m_v2Position.x - 0.5
	var y0 := m_v2Position.y - 0.5
	var x1 := m_v2Position.x + fRenderWidth - 0.5
	var y1 := m_v2Position.y + fRenderHeight - 0.5
	CGraphicImageInstance._DrawQuad(pTexture,
			PackedVector3Array([Vector3(x0, y0, 0), Vector3(x1, y0, 0), Vector3(x0, y1, 0), Vector3(x1, y1, 0)]),
			PackedVector2Array([Vector2(su, sv), Vector2(eu, sv), Vector2(su, ev), Vector2(eu, ev)]),
			CGraphicBase.D3DXColorToDword(m_DiffuseColor))


# GrpMarkInstance.cpp:128 CGraphicMarkInstance::GetTextureReference
func GetTextureReference() -> CGraphicTexture:
	return m_roImage.GetTextureReference()


# GrpMarkInstance.cpp:133 CGraphicMarkInstance::GetTexturePointer
func GetTexturePointer() -> CGraphicTexture:
	return m_roImage.GetTexturePointer()


# GrpMarkInstance.cpp:138 CGraphicMarkInstance::GetGraphicImagePointer
func GetGraphicImagePointer() -> CGraphicImage:
	return m_roImage


# GrpMarkInstance.cpp:143 CGraphicMarkInstance::SetScale
func SetScale(fScale: float) -> void:
	m_fScale = fScale


# GrpMarkInstance.cpp:148 CGraphicMarkInstance::SetIndex (UINT)
func SetIndex(uIndex: int) -> void:
	m_uIndex = uIndex & 0xFFFFFFFF


# GrpMarkInstance.cpp:153 CGraphicMarkInstance::GetWidth
func GetWidth() -> int:
	if IsEmpty():
		return 0
	return 16


# GrpMarkInstance.cpp:162 CGraphicMarkInstance::GetHeight
func GetHeight() -> int:
	if IsEmpty():
		return 0
	return 12


# GrpMarkInstance.cpp:171 CGraphicMarkInstance::SetDiffuseColor
func SetDiffuseColor(fr: float, fg: float, fb: float, fa: float) -> void:
	m_DiffuseColor = Color(fr, fg, fb, fa)


# GrpMarkInstance.cpp:179 CGraphicMarkInstance::SetPosition
func SetPosition(fx: float, fy: float) -> void:
	m_v2Position = Vector2(fx, fy)


# GrpMarkInstance.cpp:185 CGraphicMarkInstance::Load
func Load() -> void:
	if GetImageFileName().is_empty():
		return
	var pResource: CResource = CResourceManager.Instance().GetResourcePointer(GetImageFileName())
	if pResource == null:
		push_error("CGraphicMarkinstance::Load - [%s] NOT EXIST" % GetImageFileName())
		return
	if pResource.IsType(CGraphicImage.Type()):
		SetImagePointer(pResource as CGraphicImage)


# GrpMarkInstance.cpp:201 CGraphicMarkInstance::SetImagePointer
func SetImagePointer(pImage: CGraphicImage) -> void:
	var pOld := m_roImage
	m_roImage = pImage
	if m_roImage:
		m_roImage.AddReference()
	if pOld:
		pOld.Release()
	OnSetImagePointer()


# GrpMarkInstance.cpp:207 CGraphicMarkInstance::IsEmpty
func IsEmpty() -> bool:
	if m_roImage != null and not m_roImage.IsEmpty():
		return false
	return true


# GrpMarkInstance.cpp:220 CGraphicMarkInstance::Type
static func Type() -> int:
	return "CGraphicMarkInstance".hash()


# GrpMarkInstance.cpp:226 CGraphicMarkInstance::IsType
func IsType(dwType: int) -> bool:
	return OnIsType(dwType)


# GrpMarkInstance.cpp:231 CGraphicMarkInstance::OnIsType
func OnIsType(dwType: int) -> bool:
	return CGraphicMarkInstance.Type() == dwType


# GrpMarkInstance.cpp:239 CGraphicMarkInstance::OnSetImagePointer
func OnSetImagePointer() -> void:
	pass


# GrpMarkInstance.cpp:243 CGraphicMarkInstance::Initialize
func Initialize() -> void:
	m_DiffuseColor = Color(1, 1, 1, 1)
	m_v2Position = Vector2.ZERO
	m_uIndex = 0
	m_fScale = 1.0


# GrpMarkInstance.cpp:251 CGraphicMarkInstance::Destroy
func Destroy() -> void:
	SetImagePointer(null)
	Initialize()
