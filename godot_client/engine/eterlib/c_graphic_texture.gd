# EterLib/GrpTexture.cpp: CGraphicTexture, a texture and its size. The Direct3D texture is a
# Godot Texture2D.
class_name CGraphicTexture
extends RefCounted

var m_lpd3dTexture: Texture2D = null
var m_width: int = 0
var m_height: int = 0
var m_bEmpty: bool = true


# GrpTexture.cpp:52 CGraphicTexture::CGraphicTexture
func _init() -> void:
	Initialize()


# GrpTexture.cpp:6 CGraphicTexture::DestroyDeviceObjects
func DestroyDeviceObjects() -> void:
	m_lpd3dTexture = null


# GrpTexture.cpp:11 CGraphicTexture::Destroy
func Destroy() -> void:
	DestroyDeviceObjects()
	Initialize()


# GrpTexture.cpp:18 CGraphicTexture::Initialize
func Initialize() -> void:
	m_lpd3dTexture = null
	m_width = 0
	m_height = 0
	m_bEmpty = true


# GrpTexture.cpp:26 CGraphicTexture::IsEmpty
func IsEmpty() -> bool:
	return m_bEmpty


# GrpTexture.cpp:31 CGraphicTexture::SetTextureStage
func SetTextureStage(stage: int) -> void:
	CStateManager.Instance().SetTexture(stage, m_lpd3dTexture)


# GrpTexture.cpp:37 CGraphicTexture::GetD3DTexture
func GetD3DTexture() -> Texture2D:
	return m_lpd3dTexture


# GrpTexture.cpp:42 CGraphicTexture::GetWidth
func GetWidth() -> int:
	return m_width


# GrpTexture.cpp:47 CGraphicTexture::GetHeight
func GetHeight() -> int:
	return m_height
