# EterPythonLib/PythonGraphicModule.cpp: the `grp` module. Every function of its method table
# (PythonGraphicModule.cpp:932) is a static function here, drawing through CPythonGraphic.
# A text bar handle is the CTextBar object (the original returns the pointer as an int); a
# failed create returns 0, as the NULL pointer. A call whose arguments the original refuses
# (Py_BuildException) reports the error with push_error and returns null.
class_name grp
extends grp_constants

## The bars a handle keeps alive until DestroyTextBar (the original's `new` without a delete).
static var _textBars: Array[CTextBar] = []


static func _TextBar(iHandle: Variant) -> CTextBar:
	return iHandle as CTextBar if iHandle is CTextBar else null


# PythonGraphicModule.cpp:7 grpCreateTextBar
static func CreateTextBar(iWidth: int, iHeight: int) -> Variant:
	var pTextBar := CTextBar.new(12, false)
	if not pTextBar.Create(null, iWidth, iHeight):
		return 0
	_textBars.push_back(pTextBar)
	return pTextBar


# PythonGraphicModule.cpp:26 grpCreateBigTextBar
static func CreateBigTextBar(iWidth: int, iHeight: int, iFontSize: int) -> Variant:
	var pTextBar := CTextBar.new(iFontSize, true)
	if not pTextBar.Create(null, iWidth, iHeight):
		return 0
	_textBars.push_back(pTextBar)
	return pTextBar


# PythonGraphicModule.cpp:49 grpDestroyTextBar
static func DestroyTextBar(iHandle: Variant) -> void:
	var pTextBar := _TextBar(iHandle)
	if pTextBar:
		_textBars.erase(pTextBar)


# PythonGraphicModule.cpp:61 grpRenderTextBar
static func RenderTextBar(iHandle: Variant, ix: int, iy: int) -> void:
	var pTextBar := _TextBar(iHandle)
	if pTextBar:
		pTextBar.Render(ix, iy)


# PythonGraphicModule.cpp:80 grpTextBarSetTextColor
static func TextBarSetTextColor(iHandle: Variant, r: int, g: int, b: int) -> void:
	var pTextBar := _TextBar(iHandle)
	if pTextBar:
		pTextBar.SetTextColor(r, g, b)


# PythonGraphicModule.cpp:102 grpTextBarGetTextExtent: (cx, cy)
static func TextBarGetTextExtent(iHandle: Variant, szText: String) -> Array:
	var pTextBar := _TextBar(iHandle)
	if pTextBar:
		return pTextBar.GetTextExtent(szText)
	return [0, 0]


# PythonGraphicModule.cpp:119 grpTextBarTextOut
static func TextBarTextOut(iHandle: Variant, ix: int, iy: int, szText: String) -> void:
	var pTextBar := _TextBar(iHandle)
	if pTextBar:
		pTextBar.TextOut(ix, iy, szText)


# PythonGraphicModule.cpp:141 grpClearTextBar
static func ClearTextBar(iHandle: Variant) -> void:
	var pTextBar := _TextBar(iHandle)
	if pTextBar:
		pTextBar.ClearBar()


# PythonGraphicModule.cpp:154 grpSetTextBarClipRect
static func SetTextBarClipRect(iHandle: Variant, isx: int, isy: int, iex: int, iey: int) -> void:
	var pTextBar := _TextBar(iHandle)
	if pTextBar:
		pTextBar.SetClipRect(Rect2i(isx, isy, iex - isx, iey - isy))


# PythonGraphicModule.cpp:185 grpCulling -> CCullingManager::Process (the 3D port's)
static func Culling() -> void:
	var cls: Variant = CGraphicBase._FindClass("CCullingManager")
	if cls != null:
		cls.Instance().Process()


# PythonGraphicModule.cpp:191 grpInitScreenEffect
static func InitScreenEffect() -> void:
	CPythonGraphic.Instance().InitScreenEffect()


# PythonGraphicModule.cpp:197 grpClearDepthBuffer
static func ClearDepthBuffer() -> void:
	CPythonGraphic.Instance().ClearDepthBuffer()


# PythonGraphicModule.cpp:203 grpPushState
static func PushState() -> void:
	CPythonGraphic.Instance().PushState()


# PythonGraphicModule.cpp:209 grpPopState
static func PopState() -> void:
	CPythonGraphic.Instance().PopState()


# PythonGraphicModule.cpp:215 grpPushMatrix
static func PushMatrix() -> void:
	CPythonGraphic.Instance().PushMatrix()


# PythonGraphicModule.cpp:221 grpPopMatrix
static func PopMatrix() -> void:
	CPythonGraphic.Instance().PopMatrix()


# PythonGraphicModule.cpp:227 grpTranslate
static func Translate(x: float, y: float, z: float) -> void:
	CPythonGraphic.Instance().Translate(x, y, z)


# PythonGraphicModule.cpp:246 grpRotate
static func Rotate(Degree: float, x: float, y: float, z: float) -> void:
	CPythonGraphic.Instance().Rotate(Degree, x, y, z)


# PythonGraphicModule.cpp:269 grpSetColorRenderState
static func SetColorRenderState(_a: Variant = null, _b: Variant = null, _c: Variant = null, _d: Variant = null) -> void:
	pass


# PythonGraphicModule.cpp:274 grpSetAroundCamera
static func SetAroundCamera(distance: float, pitch: float, roll: float, lookAtZ: float) -> void:
	CPythonGraphic.Instance().SetAroundCamera(distance, pitch, roll, lookAtZ)


# PythonGraphicModule.cpp:296 grpSetPositionCamera
static func SetPositionCamera(fx: float, fy: float, fz: float, distance: float, pitch: float, roll: float) -> void:
	CPythonGraphic.Instance().SetPositionCamera(fx, fy, fz, distance, pitch, roll)


# PythonGraphicModule.cpp:326 grpSetEyeCamera
static func SetEyeCamera(xEye: float, yEye: float, zEye: float, xCenter: float, yCenter: float,
		zCenter: float, xUp: float, yUp: float, zUp: float) -> void:
	CPythonGraphic.Instance().SetEyeCamera(xEye, yEye, zEye, xCenter, yCenter, zCenter, xUp, yUp, zUp)


# PythonGraphicModule.cpp:370 grpSetPerspective
static func SetPerspective(fov: float, aspect: float, zNear: float, zFar: float) -> void:
	CPythonGraphic.Instance().SetPerspective(fov, aspect, zNear, zFar)


# PythonGraphicModule.cpp:393 grpSetOrtho2D (the table's name is SetOrtho2d)
static func SetOrtho2d(width: float, height: float, length: float) -> void:
	CPythonGraphic.Instance().SetOrtho2D(width, height, length)


# PythonGraphicModule.cpp:413 grpSetOrtho3D (SetOrtho3d)
static func SetOrtho3d(width: float, height: float, zmin: float, zmax: float) -> void:
	CPythonGraphic.Instance().SetOrtho3D(width, height, zmin, zmax)


# PythonGraphicModule.cpp:436 grpGenerateColor: the DWORD as Py_BuildValue("l") gives it, a
# signed 32-bit long (white is -1).
static func GenerateColor(r: float, g: float, b: float, a: float) -> int:
	return CPythonGraphic.Instance().GenerateColor(r, g, b, a)


# PythonGraphicModule.cpp:458 grpSetColor
static func SetColor(color: int) -> void:
	CPythonGraphic.Instance().SetDiffuseColor(color & 0xffffffff)


# PythonGraphicModule.cpp:468 grpSetAlpha: does nothing (the call is commented out).
static func SetAlpha(_Alpha: float) -> void:
	pass


# PythonGraphicModule.cpp:478 grpGetCursorPosition3d: (x, y, z). The original returns
# uninitialised floats when the ray misses; the port returns 0, 0, 0 (Defect).
static func GetCursorPosition3d() -> Array:
	var r := CPythonGraphic.Instance().GetCursorPosition()
	return [r[1], r[2], r[3]]


# PythonGraphicModule.cpp:485 grpSetCursorPosition
static func SetCursorPosition(ix: int, iy: int) -> void:
	CPythonGraphic.Instance().SetCursorPosition(ix, iy)


# PythonGraphicModule.cpp:498 grpRenderLine
static func RenderLine(x: int, y: int, width: int, height: int) -> void:
	CPythonGraphic.Instance().RenderLine2d(float(x), float(y), float(x) + width, float(y) + height)


# PythonGraphicModule.cpp:519 grpRenderRoundBox
static func RenderRoundBox(x: int, y: int, width: int, height: int) -> void:
	var g := CPythonGraphic.Instance()
	var fx := float(x)
	var fy := float(y)
	var fWidth := float(width)
	var fHeight := float(height)
	g.RenderLine2d(fx + 2.0, fy, fx + 2.0 + (fWidth - 3.0), fy)
	g.RenderLine2d(fx + 2.0, fy + fHeight, fx + 2.0 + (fWidth - 3.0), fy + fHeight)
	g.RenderLine2d(fx, fy + 2.0, fx, fy + 2.0 + fHeight - 4.0)
	g.RenderLine2d(fx + fWidth, fy + 1.0, fx + fWidth, fy + 1.0 + fHeight - 3.0)
	g.RenderLine2d(fx, fy + 2.0, fx + 2.0, fy)
	g.RenderLine2d(fx, fy + fHeight - 2.0, fx + 2.0, fy + fHeight)
	g.RenderLine2d(fx + fWidth - 2.0, fy, fx + fWidth, fy + 2.0)
	g.RenderLine2d(fx + fWidth - 2.0, fy + fHeight, fx + fWidth, fy + fHeight - 2.0)


# PythonGraphicModule.cpp:552 grpRenderBox
static func RenderBox(x: int, y: int, width: int, height: int) -> void:
	CPythonGraphic.Instance().RenderBox2d(float(x), float(y), float(x) + width, float(y) + height)


# PythonGraphicModule.cpp:573 grpRenderBar
static func RenderBar(x: int, y: int, width: int, height: int) -> void:
	CPythonGraphic.Instance().RenderBar2d(float(x), float(y), float(x) + width, float(y) + height)


# PythonGraphicModule.cpp:594 grpRenderCube
static func RenderCube(sx: float, sy: float, sz: float, ex: float, ey: float, ez: float) -> void:
	CPythonGraphic.Instance().RenderCube(sx, sy, sz, ex, ey, ez)


# PythonGraphicModule.cpp:623 grpRenderBar3d (integer arguments)
static func RenderBar3d(sx: int, sy: int, sz: int, ex: int, ey: int, ez: int) -> void:
	CPythonGraphic.Instance().RenderBar3d(float(sx), sy, sz, ex, ey, ez)


# PythonGraphicModule.cpp:652 grpRenderGradationBar
static func RenderGradationBar(x: int, y: int, width: int, height: int, iStartColor: int, iEndColor: int) -> void:
	CPythonGraphic.Instance().RenderGradationBar2d(float(x), float(y), float(x) + width, float(y) + height,
			iStartColor & 0xffffffff, iEndColor & 0xffffffff)


# PythonGraphicModule.cpp:681 grpRenderDownButton
static func RenderDownButton(x: int, y: int, width: int, height: int) -> void:
	CPythonGraphic.Instance().RenderDownButton(float(x), float(y), float(x) + width, float(y) + height)


# PythonGraphicModule.cpp:702 grpRenderUpButton
static func RenderUpButton(x: int, y: int, width: int, height: int) -> void:
	CPythonGraphic.Instance().RenderUpButton(float(x), float(y), float(x) + width, float(y) + height)


# PythonGraphicModule.cpp:723 grpRenderBox3d
static func RenderBox3d(sx: float, sy: float, sz: float, ex: float, ey: float, ez: float) -> void:
	CPythonGraphic.Instance().RenderBox3d(sx, sy, sz, ex, ey, ez)


# PythonGraphicModule.cpp:752 grpSetClearColor
static func SetClearColor(fr: float, fg: float, fb: float) -> void:
	CPythonGraphic.Instance().SetClearColor(fr, fg, fb, 1.0)


# PythonGraphicModule.cpp:770 grpSetDiffuseColor
static func SetDiffuseColor(r: float, g: float, b: float, a: float) -> void:
	CPythonGraphic.Instance().SetDiffuseColor(r, g, b, a)


# PythonGraphicModule.cpp:792 grpIdentity
static func Identity() -> void:
	CPythonGraphic.Instance().Identity()


# PythonGraphicModule.cpp:798 grpGetAvailableMemory
static func GetAvailableMemory() -> int:
	return CPythonGraphic.Instance().GetAvailableMemory()


static func _Stamp() -> String:
	var t := Time.get_datetime_dict_from_system()
	return "%02d%02d_%02d%02d%02d.jpg" % [t["month"], t["day"], t["hour"], t["minute"], t["second"]]


# PythonGraphicModule.cpp:805 grpSaveScreenShotToPath: (result, path)
static func SaveScreenShotToPath(szBasePath: String) -> Array:
	var szPath := szBasePath + _Stamp()
	var bResult := CPythonGraphic.Instance().SaveScreenShot(szPath)
	return [1 if bResult else 0, szPath]


# PythonGraphicModule.cpp:831 grpSaveScreenShot: into "<Documents>/METIN2/", made if missing.
static func SaveScreenShot(szDir: String = "") -> Array:
	if not szDir.is_empty():
		return SaveScreenShotToPath(szDir)
	var szPath := OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS).path_join("METIN2") + "/"
	if not DirAccess.dir_exists_absolute(szPath):
		if DirAccess.make_dir_recursive_absolute(szPath) != OK:
			push_error("Failed to create directory [%s]" % szPath)
			return [0, ""]
	szPath += _Stamp()
	var bResult := CPythonGraphic.Instance().SaveScreenShot(szPath)
	return [1 if bResult else 0, szPath]


# PythonGraphicModule.cpp:862 grpSetGamma
static func SetGamma(gamma: float) -> void:
	CPythonGraphic.Instance().SetGamma(gamma)


# PythonGraphicModule.cpp:872 grpSetInterfaceRenderState
static func SetInterfaceRenderState() -> void:
	CPythonGraphic.Instance().SetInterfaceRenderState()


# PythonGraphicModule.cpp:878 grpSetGameRenderState
static func SetGameRenderState() -> void:
	CPythonGraphic.Instance().SetGameRenderState()


# PythonGraphicModule.cpp:884 grpSetViewport: fractions of the back buffer.
static func SetViewport(fx: float, fy: float, fWidth: float, fHeight: float) -> void:
	var bb := CPythonGraphic.GetBackBufferSize()
	var uWidth: int = bb[0]
	var uHeight: int = bb[1]
	CPythonGraphic.Instance().SetViewport(fx * uWidth, fy * uHeight, fWidth * uWidth, fHeight * uHeight)


# PythonGraphicModule.cpp:905 grpRestoreViewport
static func RestoreViewport() -> void:
	CPythonGraphic.Instance().RestoreViewport()


# PythonGraphicModule.cpp:911 grpSetOmniLight
static func SetOmniLight() -> void:
	CPythonGraphic.Instance().SetOmniLight()


# PythonGraphicModule.cpp:917 grpGetCameraPosition: (x, y, z) of the current camera's eye
static func GetCameraPosition() -> Array:
	return CPythonGraphic.Instance().GetCameraPosition()


# PythonGraphicModule.cpp:923 grpGetTargetPosition
static func GetTargetPosition() -> Array:
	return CPythonGraphic.Instance().GetTargetPosition()
