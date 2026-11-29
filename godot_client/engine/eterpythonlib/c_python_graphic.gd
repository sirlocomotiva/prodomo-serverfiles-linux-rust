# EterPythonLib/PythonGraphic.cpp: CPythonGraphic, the CScreen singleton the UI draws with.
#
# THE UI RENDER CONTRACT. The window tree draws inside one CanvasItem's _draw:
#
#     func _draw() -> void:
#         CPythonGraphic.Instance().BeginUIRender(self)
#         CPythonGraphic.Instance().SetInterfaceRenderState()
#         CWindowManager.Instance().Render()     # (ui_canvas.gd: OnUIRender)
#         CPythonGraphic.Instance().EndUIRender()
#
# BeginUIRender takes the back buffer size from the canvas item's viewport (ms_iWidth/Height),
# points CStateManager at the canvas, and clears what the last frame drew there. Every primitive,
# image and text drawn until EndUIRender becomes a command on child canvas items of that canvas,
# in draw order. Outside BeginUIRender/EndUIRender drawing does nothing. The canvas item calls
# queue_redraw() each frame (the original redraws every frame).
#
# Transforms. D3DTS_WORLD is a Projection in CStateManager; GetTransform() returns it as a
# Transform2D and SetTransform(Transform2D) sets it, which is how CWindow::Render applies its
# scaling. PushTransform(xf)/PopTransform() compose a Transform2D onto the world and restore it.
class_name CPythonGraphic
extends CScreen

static var _instance: CPythonGraphic = null

# PythonGraphic.h:54
var m_lightColor: int = 0
var m_darkColor: int = 0
var m_stateStack: Array = []
var m_backupViewport: Dictionary = {"X": 0, "Y": 0, "Width": 0, "Height": 0, "MinZ": 0.0, "MaxZ": 0.0}
var m_fOrthoDepth: float = 1000.0


static func Instance() -> CPythonGraphic:
	if _instance == null:
		_instance = CPythonGraphic.new()
	return _instance


# PythonGraphic.cpp:610 CPythonGraphic::CPythonGraphic
func _init() -> void:
	m_lightColor = GetColor(1.0, 1.0, 1.0)
	m_darkColor = GetColor(0.0, 0.0, 0.0)
	m_fOrthoDepth = 1000.0


## The contract above: starts a UI frame on canvas_item.
func BeginUIRender(canvas_item: CanvasItem) -> void:
	var size := canvas_item.get_viewport_rect().size
	if int(size.x) != ms_iWidth or int(size.y) != ms_iHeight:
		ms_iWidth = int(size.x)
		ms_iHeight = int(size.y)
		CStateManager.Instance().SetViewport({"X": 0, "Y": 0, "Width": ms_iWidth, "Height": ms_iHeight,
				"MinZ": 0.0, "MaxZ": 1.0})
	CStateManager.Instance().BeginCanvas(canvas_item)


## The contract above: ends the UI frame.
func EndUIRender() -> void:
	CStateManager.Instance().EndCanvas()


## Composes xf onto the world transform (see the contract).
func PushTransform(xf: Transform2D) -> void:
	CStateManager.Instance().PushTransform(xf)


func PopTransform() -> void:
	CStateManager.Instance().PopTransform()


## The world transform as a Transform2D (STATEMANAGER.GetTransform(D3DTS_WORLD)).
func GetTransform() -> Transform2D:
	return CStateManager.Instance().GetTransform(CStateManager.D3DTS_WORLD)


## STATEMANAGER.SetTransform(D3DTS_WORLD, xf)
func SetTransform(xf: Variant) -> void:
	CStateManager.Instance().SetTransform(CStateManager.D3DTS_WORLD, xf)


# PythonGraphic.cpp:8 CPythonGraphic::Destroy
func Destroy() -> void:
	pass


# PythonGraphic.cpp:17 CPythonGraphic::GetOrthoDepth
func GetOrthoDepth() -> float:
	return m_fOrthoDepth


# PythonGraphic.cpp:22 CPythonGraphic::SetInterfaceRenderState
func SetInterfaceRenderState() -> void:
	var st := CStateManager.Instance()
	st.SetTransform(CStateManager.D3DTS_PROJECTION, ms_matIdentity)
	st.SetTransform(CStateManager.D3DTS_VIEW, ms_matIdentity)
	st.SetTransform(CStateManager.D3DTS_WORLD, ms_matIdentity)
	st.SetTextureStageState(0, CStateManager.D3DTSS_MINFILTER, CStateManager.D3DTEXF_NONE)
	st.SetTextureStageState(0, CStateManager.D3DTSS_MAGFILTER, CStateManager.D3DTEXF_NONE)
	st.SetTextureStageState(0, CStateManager.D3DTSS_MIPFILTER, CStateManager.D3DTEXF_NONE)
	st.SetRenderState(CStateManager.D3DRS_ALPHABLENDENABLE, 1)
	st.SetRenderState(CStateManager.D3DRS_SRCBLEND, CStateManager.D3DBLEND_SRCALPHA)
	st.SetRenderState(CStateManager.D3DRS_DESTBLEND, CStateManager.D3DBLEND_INVSRCALPHA)
	CPythonGraphic.Instance().SetBlendOperation()
	CPythonGraphic.Instance().SetOrtho2D(ms_iWidth, ms_iHeight, GetOrthoDepth())
	st.SetRenderState(CStateManager.D3DRS_LIGHTING, 0)


# PythonGraphic.cpp:43 CPythonGraphic::SetGameRenderState
func SetGameRenderState() -> void:
	var st := CStateManager.Instance()
	st.SetTextureStageState(0, CStateManager.D3DTSS_MINFILTER, CStateManager.D3DTEXF_LINEAR)
	st.SetTextureStageState(0, CStateManager.D3DTSS_MAGFILTER, CStateManager.D3DTEXF_LINEAR)
	st.SetTextureStageState(0, CStateManager.D3DTSS_MIPFILTER, CStateManager.D3DTEXF_LINEAR)
	st.SetRenderState(CStateManager.D3DRS_ALPHABLENDENABLE, 0)
	st.SetRenderState(CStateManager.D3DRS_LIGHTING, 1)


# PythonGraphic.cpp:53 CPythonGraphic::SetCursorPosition(x, y): the screen's resolution.
func SetCursorPosition(x: int, y: int, hres: int = 0, vres: int = 0) -> void:
	if hres == 0 or vres == 0:
		hres = ms_iWidth
		vres = ms_iHeight
	super.SetCursorPosition(x, y, hres, vres)


# PythonGraphic.cpp:58 CPythonGraphic::SetOmniLight: the fixed-function lights of the 3D
# scene. The UI canvas has no lighting; it is the 3D port's to provide.
func SetOmniLight() -> void:
	pass


# PythonGraphic.cpp:99 CPythonGraphic::SetViewport (the DWORD fields truncate the floats).
# With MinZ/MaxZ it is CGraphicBase::SetViewport, which this one hides in C++ by name.
func SetViewport(dwX: float, dwY: float, dwWidth: float, dwHeight: float, fMinZ: Variant = null,
		fMaxZ: Variant = null) -> void:
	if fMinZ != null:
		super.SetViewport(dwX, dwY, dwWidth, dwHeight, fMinZ, fMaxZ)
		return
	var st := CStateManager.Instance()
	m_backupViewport = st.GetViewport()
	st.SetViewport({"X": int(dwX), "Y": int(dwY), "Width": int(dwWidth), "Height": int(dwHeight),
			"MinZ": 0.0, "MaxZ": 1.0})


# PythonGraphic.cpp:121 CPythonGraphic::RestoreViewport
func RestoreViewport() -> void:
	CStateManager.Instance().SetViewport(m_backupViewport)


# PythonGraphic.cpp:126 CPythonGraphic::SetGamma. The original returns when the device cannot
# set a full-screen gamma ramp; a Godot window has none, so it always returns.
func SetGamma(_fGammaFactor: float = 1.0) -> void:
	return


# PythonGraphic.cpp:173 CPythonGraphic::SaveJPEG (quality 85)
func SaveJPEG(pszFileName: String, image: Image) -> bool:
	return image.save_jpg(pszFileName, 0.85) == OK


# PythonGraphic.cpp:178 CPythonGraphic::SaveScreenShot: the back buffer as a JPEG. The EXIF tag
# is written only when g_isScreenShotKey, which nothing in the client sets.
func SaveScreenShot(c_pszFileName: String) -> bool:
	var loop := Engine.get_main_loop()
	if not loop is SceneTree:
		push_error("Failed to get back buffer")
		return false
	var tex := (loop as SceneTree).root.get_texture()
	if tex == null:
		push_error("Failed to get back buffer")
		return false
	var img := tex.get_image()
	if img == null:
		push_error("Failed to get back buffer")
		return false
	img.convert(Image.FORMAT_RGB8)
	if not SaveJPEG(c_pszFileName, img):
		push_error("Failed to save JPEG file. (%s, %d, %d)" % [c_pszFileName, img.get_width(), img.get_height()])
		return false
	return true


# PythonGraphic.cpp:384 CPythonGraphic::PushState
func PushState() -> void:
	m_stateStack.push_back({"matProj": ms_matProj, "matView": ms_matView})


# PythonGraphic.cpp:397 CPythonGraphic::PopState
func PopState() -> void:
	if m_stateStack.is_empty():
		push_error("PythonGraphic::PopState StateStack is EMPTY")
		return
	var rState: Dictionary = m_stateStack.pop_back()
	ms_matProj = rState["matProj"]
	ms_matView = rState["matView"]
	UpdatePipeLineMatrix()


# PythonGraphic.cpp:417 CPythonGraphic::RenderImage. The half-texel UVs are the original's
# (a Quirk: the image is drawn shifted by half a texel).
func RenderImage(pImageInstance: CGraphicImageInstance, x: float, y: float) -> void:
	var c_pTexture := pImageInstance.GetTexturePointer()
	var width := float(pImageInstance.GetWidth())
	var height := float(pImageInstance.GetHeight())
	if c_pTexture:
		c_pTexture.SetTextureStage(0)
	RenderTextureBox(x, y, x + width, y + height, 0.0, 0.5 / width, 0.5 / height,
			(width + 0.5) / width, (height + 0.5) / height)


# PythonGraphic.cpp:441 CPythonGraphic::RenderAlphaImage
func RenderAlphaImage(pImageInstance: CGraphicImageInstance, x: float, y: float, aLeft: float,
		aRight: float) -> void:
	var d1 := D3DXColorToDword(Color(1.0, 1.0, 1.0, aLeft))
	var d2 := D3DXColorToDword(Color(1.0, 1.0, 1.0, aRight))
	var c_pTexture := pImageInstance.GetTexturePointer()
	var width := float(pImageInstance.GetWidth())
	var height := float(pImageInstance.GetHeight())
	if c_pTexture:
		c_pTexture.SetTextureStage(0)
	var sx := x
	var sy := y
	var ex := x + width
	var ey := y + height
	_Draw(CStateManager.D3DPT_TRIANGLELIST, PackedVector3Array([
		Vector3(sx, sy, 0), Vector3(ex, sy, 0), Vector3(sx, ey, 0), Vector3(ex, ey, 0),
	]), PackedInt64Array([d1, d2, d1, d2]), GetDefaultIndexBuffer(DEFAULT_IB_FILL_RECT),
			PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]))


# PythonGraphic.cpp:500 CPythonGraphic::RenderCoolTimeBox
func RenderCoolTimeBox(fxCenter: float, fyCenter: float, fRadius: float, fTime: float) -> void:
	if fTime >= 1.0:
		return
	fTime = maxf(0.0, fTime)
	var color := D3DXColorToDword(Color(0.0, 0.0, 0.0, 0.5))
	var s_v2BoxPos := [Vector2(-1, -1), Vector2(-1, 0), Vector2(-1, 1), Vector2(0, 1),
		Vector2(1, 1), Vector2(1, 0), Vector2(1, -1), Vector2(0, -1)]
	var f := _f32(8.0 - _f32(8.0 * fTime))
	var iTriCount := int(f)
	var fLastPercentage := _f32(f - iTriCount)
	var vertices := PackedVector3Array([Vector3(fxCenter, fyCenter, 0), Vector3(fxCenter, fyCenter - fRadius, 0)])
	for j in iTriCount:
		var bp: Vector2 = s_v2BoxPos[j]
		vertices.append(Vector3(fxCenter + bp.x * fRadius, fyCenter + bp.y * fRadius, 0))
	if fLastPercentage > 0.0:
		var pv2LastPos: Vector2 = s_v2BoxPos[(iTriCount - 1 + 8) % 8]
		var pv2Pos: Vector2 = s_v2BoxPos[(iTriCount + 8) % 8]
		vertices.append(Vector3(
				fxCenter + ((pv2Pos.x - pv2LastPos.x) * fLastPercentage + pv2LastPos.x) * fRadius,
				fyCenter + ((pv2Pos.y - pv2LastPos.y) * fLastPercentage + pv2LastPos.y) * fRadius, 0))
		iTriCount += 1
	var st := CStateManager.Instance()
	st.SetTexture(0, null)
	st.SetTexture(1, null)
	# DrawPrimitive(D3DPT_TRIANGLEFAN, 0, iTriCount) draws iTriCount + 2 vertices.
	_Draw(CStateManager.D3DPT_TRIANGLEFAN, vertices.slice(0, iTriCount + 2), _Fill(iTriCount + 2, color))


# PythonGraphic.cpp:584 CPythonGraphic::GenerateColor: the DWORD as a signed 32-bit long.
func GenerateColor(r: float, g: float, b: float, a: float) -> int:
	var dw := GetColor(r, g, b, a)
	return dw - 0x100000000 if dw >= 0x80000000 else dw


# PythonGraphic.cpp:589 CPythonGraphic::RenderDownButton
func RenderDownButton(sx: float, sy: float, ex: float, ey: float) -> void:
	RenderBox2d(sx, sy, ex, ey)
	SetDiffuseColor(m_darkColor)
	RenderLine2d(sx, sy, ex, sy)
	RenderLine2d(sx, sy, sx, ey)
	SetDiffuseColor(m_lightColor)
	RenderLine2d(sx, ey, ex, ey)
	RenderLine2d(ex, sy, ex, ey)


# PythonGraphic.cpp:602 CPythonGraphic::RenderUpButton
func RenderUpButton(sx: float, sy: float, ex: float, ey: float) -> void:
	RenderBox2d(sx, sy, ex, ey)
	SetDiffuseColor(m_lightColor)
	RenderLine2d(sx, sy, ex, sy)
	RenderLine2d(sx, sy, sx, ey)
	SetDiffuseColor(m_darkColor)
	RenderLine2d(sx, ey, ex, ey)
	RenderLine2d(ex, sy, ex, ey)


# PythonGraphic.cpp:615 CPythonGraphic::GetAvailableMemory (GetAvailableTextureMem). Godot does
# not report free video memory; the port reports the texture memory still unused under 2 GB.
func GetAvailableMemory() -> int:
	var used := int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
	return maxi(0, 0x7fffffff - used)
