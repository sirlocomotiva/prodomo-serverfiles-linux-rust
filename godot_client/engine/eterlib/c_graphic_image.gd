# EterLib/GrpImage.cpp: CGraphicImage, an image resource: its texture and the rectangle of it
# that is the image (all of it here; a CGraphicSubImage narrows it).
class_name CGraphicImage
extends CResource

var m_imageTexture: CGraphicImageTexture = CGraphicImageTexture.new()
# RECT {left, top, right, bottom}
var m_rect: Rect2i = Rect2i()
var m_dwFilter: int = 0


# GrpImage.cpp:4 CGraphicImage::CGraphicImage
func _init(c_szFileName: String = "", dwFilter: int = 0) -> void:
	super(c_szFileName)
	m_dwFilter = dwFilter
	m_rect = Rect2i()


# GrpImage.cpp:15 CGraphicImage::CreateDeviceObjects
func CreateDeviceObjects() -> bool:
	return m_imageTexture.CreateDeviceObjects()


# GrpImage.cpp:20 CGraphicImage::DestroyDeviceObjects
func DestroyDeviceObjects() -> void:
	m_imageTexture.DestroyDeviceObjects()


# GrpImage.cpp:25 CGraphicImage::Type
static func Type() -> int:
	return StringToType("CGraphicImage")


# GrpImage.cpp:31 CGraphicImage::OnIsType
func OnIsType(type: int) -> bool:
	if CGraphicImage.Type() == type:
		return true
	return super.OnIsType(type)


# GrpImage.cpp:39 CGraphicImage::GetWidth (right - left)
func GetWidth() -> int:
	return m_rect.size.x


# GrpImage.cpp:44 CGraphicImage::GetHeight (bottom - top)
func GetHeight() -> int:
	return m_rect.size.y


# GrpImage.cpp:49 CGraphicImage::GetTextureReference
func GetTextureReference() -> CGraphicTexture:
	return m_imageTexture


# GrpImage.cpp:54 CGraphicImage::GetTexturePointer
func GetTexturePointer() -> CGraphicTexture:
	return m_imageTexture


# GrpImage.cpp:59 CGraphicImage::GetRectReference: {left, top, right, bottom} as a Rect2i
# (position = left, top; end = right, bottom).
func GetRectReference() -> Rect2i:
	return m_rect


# GrpImage.cpp:64 CGraphicImage::OnLoad
func OnLoad(iSize: int, c_pvBuf: Variant) -> bool:
	if c_pvBuf == null:
		return false
	m_imageTexture.SetFileName(GetFileName())
	if not m_imageTexture.CreateFromMemoryFile(iSize, c_pvBuf, 0, m_dwFilter):
		push_error("CGraphicImage::OnLoad: CreateFromMemoryFile: texture not found(%s)" % GetFileName())
		return false
	m_rect = Rect2i(0, 0, m_imageTexture.GetWidth(), m_imageTexture.GetHeight())
	return true


# GrpImage.cpp:84 CGraphicImage::OnClear
func OnClear() -> void:
	m_imageTexture.Destroy()
	m_rect = Rect2i()


# GrpImage.cpp:91 CGraphicImage::OnIsEmpty
func OnIsEmpty() -> bool:
	return m_imageTexture.IsEmpty()
