# EterLib/GrpBase.cpp: CGraphicBase, the statics every graphic object shares: the back buffer
# size, the view and projection matrices, the matrix stack, the viewport and the camera calls.
#
# Matrices are Godot Projections in column-vector form (clip = proj * view * world * v), the
# transpose of the row-vector D3DXMATRIX: D3D's `a * b` (a first) is `b * a` here, and an
# element D3D calls `_ij` is column j's component i (`_11` is x.x, `_41` is w.x).
#
# The camera (CCameraManager, GameLib) and the culling manager are other ports; they are looked
# up by their class names when called, and a call does nothing while they do not exist.
class_name CGraphicBase
extends RefCounted

# GrpBase.h:143 the default index buffers (GrpDevice.cpp:689)
const DEFAULT_IB_LINE := 0
const DEFAULT_IB_LINE_TRI := 1
const DEFAULT_IB_LINE_RECT := 2
const DEFAULT_IB_LINE_CUBE := 3
const DEFAULT_IB_FILL_TRI := 4
const DEFAULT_IB_FILL_RECT := 5
const DEFAULT_IB_FILL_CUBE := 6
const DEFAULT_IB_NUM := 7
static var DEFAULT_IB_INDICES: Array[PackedInt32Array] = [
	PackedInt32Array([0, 1]),
	PackedInt32Array([0, 1, 0, 2, 1, 2]),
	PackedInt32Array([0, 1, 0, 2, 1, 3, 2, 3]),
	PackedInt32Array([0, 1, 0, 2, 1, 3, 2, 3, 0, 4, 1, 5, 2, 6, 3, 7, 4, 5, 4, 6, 5, 7, 6, 7]),
	PackedInt32Array([0, 1, 2]),
	PackedInt32Array([0, 2, 1, 2, 3, 1]),
	PackedInt32Array([0, 1, 2, 1, 3, 2, 2, 0, 6, 0, 4, 6, 0, 1, 4, 1, 5, 4, 1, 3, 5, 3, 7, 5, 3, 2, 7, 2, 6, 7,
		4, 5, 6, 5, 7, 6]),
]

## The back buffer size (CGraphicDevice::Create). CPythonGraphic.BeginUIRender sets it to the
## size of the viewport the canvas draws in, which is the back buffer of this port.
static var ms_iWidth: int = 0
static var ms_iHeight: int = 0

static var ms_matIdentity: Projection = Projection.IDENTITY
static var ms_matView: Projection = Projection.IDENTITY
static var ms_matProj: Projection = Projection.IDENTITY
static var ms_matInverseView: Projection = Projection.IDENTITY
static var ms_matInverseViewYAxis: Projection = Projection.IDENTITY
static var ms_matWorld: Projection = Projection.IDENTITY
static var ms_matWorldView: Projection = Projection.IDENTITY
## ID3DXMatrixStack: the last element is the top.
static var ms_lpd3dMatStack: Array[Projection] = [Projection.IDENTITY]
## D3DVIEWPORT8 {X, Y, Width, Height, MinZ, MaxZ}
static var ms_Viewport: Dictionary = {"X": 0, "Y": 0, "Width": 0, "Height": 0, "MinZ": 0.0, "MaxZ": 1.0}

static var ms_vtPickRayOrig: Vector3 = Vector3.ZERO
static var ms_vtPickRayDir: Vector3 = Vector3.ZERO

static var ms_fFieldOfView: float = 0.0
static var ms_fNearY: float = 0.0
static var ms_fFarY: float = 0.0
static var ms_fAspect: float = 0.0

static var ms_dwWavingEndTime: int = 0
static var ms_iWavingPower: int = 0
static var ms_dwFlashingEndTime: int = 0
static var ms_FlashingColor: Color = Color(0, 0, 0, 0)

static var _classes: Dictionary = {}


## Another port's class by its class_name, or null while it is not ported.
static func _FindClass(name: String) -> Variant:
	if _classes.has(name):
		return _classes[name]
	var found: Variant = null
	for c: Dictionary in ProjectSettings.get_global_class_list():
		if c["class"] == name:
			found = load(c["path"])
			break
	_classes[name] = found
	return found


## CCameraManager::Instance().GetCurrentCamera(), or null.
static func _GetCurrentCamera() -> Variant:
	var cls: Variant = _FindClass("CCameraManager")
	if cls == null:
		return null
	var mgr: Variant = cls.Instance()
	if mgr == null:
		return null
	return mgr.GetCurrentCamera()


# --- float32 colour conversions ----------------------------------------------------------------

static func _f32(x: float) -> float:
	var a := PackedFloat32Array([x])
	return a[0]


## MSVC (BYTE)(float): truncation to an int, then the low 8 bits.
static func _ByteFromFloat(f: float) -> int:
	if is_nan(f) or absf(f) >= 2147483648.0:
		return 0
	return int(f) & 0xFF


# GrpBase.cpp:444 CGraphicBase::GetColor: the ARGB DWORD of (BYTE)(255.0f * x).
static func GetColor(r: float, g: float, b: float, a: float = 1.0) -> int:
	var bb := _ByteFromFloat(_f32(255.0 * _f32(b)))
	var gg := _ByteFromFloat(_f32(255.0 * _f32(g)))
	var rr := _ByteFromFloat(_f32(255.0 * _f32(r)))
	var aa := _ByteFromFloat(_f32(255.0 * _f32(a)))
	return (aa << 24) | (rr << 16) | (gg << 8) | bb


## d3dx8math.inl D3DXCOLOR::operator DWORD: each channel clamped, then (DWORD)(c * 255 + 0.5).
static func D3DXColorToDword(c: Color) -> int:
	var ch := func(v: float) -> int:
		var f := _f32(v)
		if f >= 1.0:
			return 0xff
		if f <= 0.0:
			return 0
		return int(_f32(_f32(f * 255.0) + 0.5))
	return (int(ch.call(c.a)) << 24) | (int(ch.call(c.r)) << 16) | (int(ch.call(c.g)) << 8) | int(ch.call(c.b))


## d3dx8math.inl D3DXCOLOR(DWORD)
static func DwordToD3DXColor(dw: int) -> Color:
	return Color(((dw >> 16) & 0xff) / 255.0, ((dw >> 8) & 0xff) / 255.0, (dw & 0xff) / 255.0,
			((dw >> 24) & 0xff) / 255.0)


# --- device ---------------------------------------------------------------------------------

# GrpBase.cpp:123 CGraphicBase::GetBackBufferSize: [width, height]
static func GetBackBufferSize() -> Array:
	return [ms_iWidth, ms_iHeight]


# GrpBase.cpp:129 CGraphicBase::SetDefaultIndexBuffer: the index list a DrawIndexedPrimitive uses.
static func GetDefaultIndexBuffer(eDefIB: int) -> PackedInt32Array:
	if eDefIB < 0 or eDefIB >= DEFAULT_IB_NUM:
		return PackedInt32Array()
	return DEFAULT_IB_INDICES[eDefIB]


# GrpBase.cpp:213 CGraphicBase::GetViewMatrix
static func GetViewMatrix() -> Projection:
	return ms_matView


# GrpBase.cpp:218 CGraphicBase::GetIdentityMatrix
static func GetIdentityMatrix() -> Projection:
	return ms_matIdentity


# --- camera ---------------------------------------------------------------------------------

# GrpBase.cpp:223 CGraphicBase::SetEyeCamera
func SetEyeCamera(xEye: float, yEye: float, zEye: float, xCenter: float, yCenter: float,
		zCenter: float, xUp: float, yUp: float, zUp: float) -> void:
	var pCamera: Variant = _GetCurrentCamera()
	if pCamera == null:
		return
	pCamera.SetViewParams(Vector3(xEye, yEye, zEye), Vector3(xCenter, yCenter, zCenter), Vector3(xUp, yUp, zUp))
	UpdateViewMatrix()


# GrpBase.cpp:236 CGraphicBase::SetSimpleCamera
func SetSimpleCamera(x: float, y: float, z: float, pitch: float, roll: float) -> void:
	var pCamera: Variant = _GetCurrentCamera()
	if pCamera == null:
		return
	pCamera.SetViewParams(Vector3(0.0, y, 0.0), Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0))
	pCamera.RotateEyeAroundTarget(pitch, roll)
	pCamera.Move(Vector3(x, y, z))
	UpdateViewMatrix()
	ms_matWorld = CStateManager.Instance().GetTransformMatrix(CStateManager.D3DTS_WORLD)
	ms_matWorldView = ms_matView * ms_matWorld


# GrpBase.cpp:252 CGraphicBase::SetAroundCamera
func SetAroundCamera(distance: float, pitch: float, roll: float, lookAtZ: float) -> void:
	var pCamera: Variant = _GetCurrentCamera()
	if pCamera == null:
		return
	pCamera.SetViewParams(Vector3(0.0, -distance, 0.0), Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0))
	pCamera.RotateEyeAroundTarget(pitch, roll)
	var v3Target: Vector3 = pCamera.GetTarget()
	v3Target.z = lookAtZ
	pCamera.SetTarget(v3Target)
	UpdateViewMatrix()
	ms_matWorld = CStateManager.Instance().GetTransformMatrix(CStateManager.D3DTS_WORLD)
	ms_matWorldView = ms_matView * ms_matWorld


# GrpBase.cpp:270 CGraphicBase::SetPositionCamera. The screen waving needs CTimer; the shake
# is applied when the waving is on, with the ms clock.
func SetPositionCamera(fx: float, fy: float, fz: float, distance: float, pitch: float, roll: float) -> void:
	if ms_dwWavingEndTime > Time.get_ticks_msec():
		if ms_iWavingPower > 0:
			fx += float(randi() % ms_iWavingPower) / 10.0
			fy += float(randi() % ms_iWavingPower) / 10.0
			fz += float(randi() % ms_iWavingPower) / 10.0
	var pCamera: Variant = _GetCurrentCamera()
	if pCamera == null:
		return
	pCamera.SetViewParams(Vector3(0.0, -distance, 0.0), Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0))
	pitch = minf(80.0, maxf(-80.0, pitch))
	pCamera.RotateEyeAroundTarget(pitch, roll)
	pCamera.Move(Vector3(fx, fy, fz))
	UpdateViewMatrix()
	ms_matWorld = CStateManager.Instance().GetTransformMatrix(CStateManager.D3DTS_WORLD)
	ms_matWorldView = ms_matView * ms_matWorld


# --- projection -----------------------------------------------------------------------------

## D3DXMatrixOrthoOffCenterRH
static func _OrthoOffCenterRH(l: float, r: float, b: float, t: float, zn: float, zf: float) -> Projection:
	return Projection(Vector4(2.0 / (r - l), 0, 0, 0), Vector4(0, 2.0 / (t - b), 0, 0),
			Vector4(0, 0, 1.0 / (zn - zf), 0), Vector4((l + r) / (l - r), (t + b) / (b - t), zn / (zn - zf), 1))


# GrpBase.cpp:295 CGraphicBase::SetOrtho2D
func SetOrtho2D(hres: float, vres: float, zres: float) -> void:
	ms_matProj = _OrthoOffCenterRH(0, hres, vres, 0, 0, zres)
	UpdateProjMatrix()


# GrpBase.cpp:303 CGraphicBase::SetOrtho3D (D3DXMatrixOrthoRH)
func SetOrtho3D(hres: float, vres: float, zmin: float, zmax: float) -> void:
	ms_matProj = Projection(Vector4(2.0 / hres, 0, 0, 0), Vector4(0, 2.0 / vres, 0, 0),
			Vector4(0, 0, 1.0 / (zmin - zmax), 0), Vector4(0, 0, zmin / (zmin - zmax), 1))
	UpdateProjMatrix()


# GrpBase.cpp:311 CGraphicBase::SetPerspective (D3DXMatrixPerspectiveFovRH)
func SetPerspective(fov: float, aspect: float, nearz: float, farz: float) -> void:
	ms_fFieldOfView = fov
	ms_fAspect = aspect
	ms_fNearY = nearz
	ms_fFarY = farz
	var yScale := 1.0 / tan(deg_to_rad(fov) / 2.0)
	var xScale := yScale / ms_fAspect
	ms_matProj = Projection(Vector4(xScale, 0, 0, 0), Vector4(0, yScale, 0, 0),
			Vector4(0, 0, farz / (nearz - farz), -1), Vector4(0, 0, nearz * farz / (nearz - farz), 0))
	UpdateProjMatrix()


# GrpBase.cpp:330 CGraphicBase::UpdateProjMatrix
func UpdateProjMatrix() -> void:
	CStateManager.Instance().SetTransform(CStateManager.D3DTS_PROJECTION, ms_matProj)


# GrpBase.cpp:335 CGraphicBase::UpdateViewMatrix. The camera hands out its view matrix in the
# column form above (a Projection, or a Transform3D).
func UpdateViewMatrix() -> void:
	var pkCamera: Variant = _GetCurrentCamera()
	if pkCamera == null:
		return
	var m: Variant = pkCamera.GetViewMatrix()
	ms_matView = m if m is Projection else Projection(m as Transform3D)
	CStateManager.Instance().SetTransform(CStateManager.D3DTS_VIEW, ms_matView)
	ms_matInverseView = ms_matView.inverse()
	ms_matInverseViewYAxis.x.x = ms_matInverseView.x.x
	ms_matInverseViewYAxis.x.y = ms_matInverseView.x.y
	ms_matInverseViewYAxis.y.x = ms_matInverseView.y.x
	ms_matInverseViewYAxis.y.y = ms_matInverseView.y.y


# GrpBase.cpp:354 CGraphicBase::UpdatePipeLineMatrix
func UpdatePipeLineMatrix() -> void:
	UpdateProjMatrix()
	UpdateViewMatrix()


# GrpBase.cpp:360 CGraphicBase::SetViewport(DWORD x4, float, float). CPythonGraphic's
# four-argument SetViewport hides it; the two share this signature.
func SetViewport(dwX: float, dwY: float, dwWidth: float, dwHeight: float, fMinZ: Variant = null,
		fMaxZ: Variant = null) -> void:
	ms_Viewport = {"X": int(dwX), "Y": int(dwY), "Width": int(dwWidth), "Height": int(dwHeight),
		"MinZ": float(fMinZ) if fMinZ != null else 0.0, "MaxZ": float(fMaxZ) if fMaxZ != null else 1.0}


# GrpBase.cpp:370 CGraphicBase::GetTargetPosition: [x, y, z]
func GetTargetPosition() -> Array:
	var pCamera: Variant = _GetCurrentCamera()
	if pCamera == null:
		return [0.0, 0.0, 0.0]
	var v: Vector3 = pCamera.GetTarget()
	return [v.x, v.y, v.z]


# GrpBase.cpp:377 CGraphicBase::GetCameraPosition: [x, y, z]
func GetCameraPosition() -> Array:
	var pCamera: Variant = _GetCurrentCamera()
	if pCamera == null:
		return [0.0, 0.0, 0.0]
	var v: Vector3 = pCamera.GetEye()
	return [v.x, v.y, v.z]


# GrpBase.cpp:384 CGraphicBase::GetMatrix
func GetMatrix() -> Projection:
	return ms_lpd3dMatStack.back()


# GrpBase.cpp:407 CGraphicBase::GetFOV / GetAspect / GetNear / GetFar
func GetFOV() -> float:
	return ms_fFieldOfView


func GetAspect() -> float:
	return ms_fAspect


func GetNear() -> float:
	return ms_fNearY


func GetFar() -> float:
	return ms_fFarY


# --- the matrix stack (ID3DXMatrixStack) ----------------------------------------------------

# GrpBase.cpp:428 CGraphicBase::PushMatrix
func PushMatrix() -> void:
	ms_lpd3dMatStack.push_back(ms_lpd3dMatStack.back())


# GrpBase.cpp:477 CGraphicBase::PopMatrix (the stack keeps its last matrix)
func PopMatrix() -> void:
	if ms_lpd3dMatStack.size() > 1:
		ms_lpd3dMatStack.pop_back()


## ID3DXMatrixStack::MultMatrix: top = top * m (D3D order), m applied after the top.
static func _MultTop(m: Projection) -> void:
	ms_lpd3dMatStack[ms_lpd3dMatStack.size() - 1] = m * ms_lpd3dMatStack.back()


# GrpBase.cpp:433 CGraphicBase::Scale
func Scale(x: float, y: float, z: float) -> void:
	_MultTop(Projection(Transform3D(Basis.from_scale(Vector3(x, y, z)), Vector3.ZERO)))


# GrpBase.cpp:438 CGraphicBase::Rotate (degrees about an axis)
func Rotate(degree: float, x: float, y: float, z: float) -> void:
	var axis := Vector3(x, y, z)
	if axis.is_zero_approx():
		return
	_MultTop(Projection(Transform3D(Basis(axis.normalized(), deg_to_rad(degree)), Vector3.ZERO)))


# GrpBase.cpp:461 CGraphicBase::Translate
func Translate(x: float, y: float, z: float) -> void:
	_MultTop(Projection(Transform3D(Basis.IDENTITY, Vector3(x, y, z))))


# GrpBase.cpp:466 CGraphicBase::LoadMatrix
func LoadMatrix(c_rSrcMatrix: Projection) -> void:
	ms_lpd3dMatStack[ms_lpd3dMatStack.size() - 1] = c_rSrcMatrix


# --- screen effects -------------------------------------------------------------------------

# GrpBase.cpp:457 CGraphicBase::InitScreenEffect
func InitScreenEffect() -> void:
	ms_dwWavingEndTime = 0
	ms_dwFlashingEndTime = 0
	ms_iWavingPower = 0
	ms_FlashingColor = Color(0, 0, 0, 0)


# GrpBase.cpp:465 CGraphicBase::SetScreenEffectWaving (CTimer's ms clock)
func SetScreenEffectWaving(fDuringTime: float, iPower: int) -> void:
	ms_dwWavingEndTime = Time.get_ticks_msec() + int(fDuringTime * 1000.0)
	ms_iWavingPower = iPower


# GrpBase.cpp:471 CGraphicBase::SetScreenEffectFlashing
func SetScreenEffectFlashing(fDuringTime: float, c_rColor: Color) -> void:
	ms_dwFlashingEndTime = Time.get_ticks_msec() + int(fDuringTime * 1000.0)
	ms_FlashingColor = c_rColor
