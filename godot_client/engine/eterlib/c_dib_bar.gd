# EterLib/DibBar.cpp: CDibBar, a DIB shown through a grid of block textures of at most 256x256.
class_name CDibBar
extends RefCounted

var m_dib: CGraphicDib = CGraphicDib.new()
var m_kVec_pkBlockTexture: Array[CBlockTexture] = []
var m_dwWidth: int = 0
var m_dwHeight: int = 0


# DibBar.cpp:6 CDibBar::Invalidate
func Invalidate() -> void:
	var rect := Rect2i(0, 0, m_dwWidth, m_dwHeight)
	for pTexture in m_kVec_pkBlockTexture:
		pTexture.InvalidateRect(rect)


# DibBar.cpp:18 CDibBar::SetClipRect
func SetClipRect(c_rRect: Rect2i) -> void:
	for pTexture in m_kVec_pkBlockTexture:
		if pTexture == null:
			continue
		pTexture.SetClipRect(c_rRect)


# DibBar.cpp:32 CDibBar::ClearBar
func ClearBar() -> void:
	m_dib.GetPointer().fill(0)
	Invalidate()


# DibBar.cpp:39 CDibBar::Render
func Render(ix: int, iy: int) -> void:
	for pTexture in m_kVec_pkBlockTexture:
		pTexture.Render(ix, iy)


# DibBar.cpp:49 CDibBar::__NearTextureSize
func __NearTextureSize(dwSize: int) -> int:
	if (dwSize & (dwSize - 1)) == 0:
		return dwSize
	var dwRet := 2
	while dwRet < dwSize:
		dwRet <<= 1
	return dwRet


# DibBar.cpp:62 CDibBar::__DivideTextureSize: [step, count, rest]
func __DivideTextureSize(dwSize: int, dwMax: int) -> Array:
	if dwSize < dwMax:
		return [dwMax, 0, dwSize % dwMax]
	return [dwMax, dwSize / dwMax, dwSize % dwMax]


# DibBar.cpp:77 CDibBar::__BuildTextureBlock
func __BuildTextureBlock(dwxPos: int, dwyPos: int, dwImageWidth: int, dwImageHeight: int,
		dwTextureWidth: int, dwTextureHeight: int) -> CBlockTexture:
	if dwTextureWidth == 0 or dwTextureHeight == 0:
		return null
	var posRect := Rect2i(dwxPos, dwyPos, dwImageWidth, dwImageHeight)
	var pBlockTexture := CBlockTexture.new()
	if not pBlockTexture.Create(m_dib, posRect, dwTextureWidth, dwTextureHeight):
		return null
	return pBlockTexture


# DibBar.cpp:94 CDibBar::__BuildTextureBlockList
func __BuildTextureBlockList(dwWidth: int, dwHeight: int, dwMax: int = 256) -> void:
	var dx := __DivideTextureSize(dwWidth, dwMax)
	var dy := __DivideTextureSize(dwHeight, dwMax)
	var dwxStep: int = dx[0]
	var dwxCount: int = dx[1]
	var dwxRest: int = dx[2]
	var dwyStep: int = dy[0]
	var dwyCount: int = dy[1]
	var dwyRest: int = dy[2]
	var dwxTexRest := __NearTextureSize(dwxRest)
	var dwyTexRest := __NearTextureSize(dwyRest)
	for y in dwyCount:
		for x in dwxCount:
			var pTexture := __BuildTextureBlock(x * dwxStep, y * dwyStep, dwxStep, dwyStep, dwMax, dwMax)
			if pTexture:
				m_kVec_pkBlockTexture.push_back(pTexture)
		var pRest := __BuildTextureBlock(dwxCount * dwxStep, y * dwyStep, dwxRest, dwyStep, dwxTexRest, dwMax)
		if pRest:
			m_kVec_pkBlockTexture.push_back(pRest)
	for x in dwxCount:
		var pTexture := __BuildTextureBlock(x * dwxStep, dwyCount * dwyStep, dwxStep, dwyRest, dwMax, dwyTexRest)
		if pTexture:
			m_kVec_pkBlockTexture.push_back(pTexture)
	if dwxRest > 0 and dwyRest > 0:
		var pTexture := __BuildTextureBlock(dwxCount * dwxStep, dwyCount * dwyStep, dwxRest, dwyRest,
				dwxTexRest, dwyTexRest)
		if pTexture:
			m_kVec_pkBlockTexture.push_back(pTexture)


# DibBar.cpp:148 CDibBar::Create
func Create(hdc: Variant, dwWidth: int, dwHeight: int) -> bool:
	if not m_dib.Create(hdc, dwWidth, dwHeight):
		print(" Failed to create CDibBar")
		return false
	m_dwWidth = dwWidth
	m_dwHeight = dwHeight
	__BuildTextureBlockList(dwWidth, dwHeight)
	OnCreate()
	return true


# DibBar.h:24 CDibBar::OnCreate
func OnCreate() -> void:
	pass
