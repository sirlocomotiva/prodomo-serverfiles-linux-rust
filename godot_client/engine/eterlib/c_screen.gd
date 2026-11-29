# EterLib/GrpScreen.cpp: CScreen, the primitives drawn with the current diffuse colour: lines,
# boxes, bars, gradation bars, cubes, circles and texture boxes, and the picking ray.
# GRAPHICS_CAPS_CAN_NOT_DRAW_LINE is false on every device this port draws on.
# ENABLE_WINDOW_SLIDE_EFFECT is not defined.
class_name CScreen
extends CGraphicBase

# GrpScreen.cpp:6
static var ms_diffuseColor: int = 0xffffffff
static var ms_clearColor: int = 0
static var ms_clearStencil: int = 0
static var ms_clearDepth: float = 1.0


static func _Draw(primType: int, p: PackedVector3Array, colors: PackedInt64Array,
		indices: Variant = null, uvs: PackedVector2Array = PackedVector2Array()) -> void:
	var st := CStateManager.Instance()
	if indices == null:
		st.DrawPrimitive(primType, p, colors, uvs)
	else:
		st.DrawIndexedPrimitive(primType, indices, p, colors, uvs)


static func _Fill(n: int, dw: int) -> PackedInt64Array:
	var a := PackedInt64Array()
	a.resize(n)
	a.fill(dw)
	return a


# GrpScreen.cpp:85 CScreen::RenderLine3d
func RenderLine3d(sx: float, sy: float, sz: float, ex: float, ey: float, ez: float) -> void:
	var st := CStateManager.Instance()
	st.SetTexture(0, null)
	st.SetTexture(1, null)
	_Draw(CStateManager.D3DPT_LINELIST, PackedVector3Array([Vector3(sx, sy, sz), Vector3(ex, ey, ez)]),
			_Fill(2, ms_diffuseColor))


# GrpScreen.cpp:125 CScreen::RenderBox3d. The last line ends one pixel further, as the
# original's comment says, so the bottom-right corner is drawn.
func RenderBox3d(sx: float, sy: float, sz: float, ex: float, ey: float, ez: float) -> void:
	var st := CStateManager.Instance()
	st.SetTexture(0, null)
	st.SetTexture(1, null)
	_Draw(CStateManager.D3DPT_LINELIST, PackedVector3Array([
		Vector3(sx, sy, sz), Vector3(ex, sy, sz),
		Vector3(sx, sy, sz), Vector3(sx, ey, ez),
		Vector3(ex, sy, sz), Vector3(ex, ey, ez),
		Vector3(sx, ey, ez), Vector3(ex + 1.0, ey, ez),
	]), _Fill(8, ms_diffuseColor))


# GrpScreen.cpp:174 CScreen::RenderBar3d. With one argument it is the four-corner overload
# (GrpScreen.cpp:219).
func RenderBar3d(sx: Variant, sy: float = 0.0, sz: float = 0.0, ex: float = 0.0, ey: float = 0.0,
		ez: float = 0.0) -> void:
	var st := CStateManager.Instance()
	st.SetTexture(0, null)
	st.SetTexture(1, null)
	if sx is PackedVector3Array or sx is Array:
		var c: Array = Array(sx)
		_Draw(CStateManager.D3DPT_TRIANGLESTRIP, PackedVector3Array([c[0], c[2], c[1], c[3]]),
				_Fill(4, ms_diffuseColor))
		return
	var fx := float(sx)
	_Draw(CStateManager.D3DPT_TRIANGLESTRIP, PackedVector3Array([
		Vector3(fx, sy, sz), Vector3(fx, ey, ez), Vector3(ex, sy, sz), Vector3(ex, ey, ez),
	]), _Fill(4, ms_diffuseColor))


# GrpScreen.cpp:241 CScreen::RenderGradationBar3d
func RenderGradationBar3d(sx: float, sy: float, sz: float, ex: float, ey: float, ez: float,
		dwStartColor: int, dwEndColor: int) -> void:
	if sx == ex:
		return
	if sy == ey:
		return
	var st := CStateManager.Instance()
	st.SetTexture(0, null)
	st.SetTexture(1, null)
	_Draw(CStateManager.D3DPT_TRIANGLESTRIP, PackedVector3Array([
		Vector3(sx, sy, sz), Vector3(sx, ey, ez), Vector3(ex, sy, sz), Vector3(ex, ey, ez),
	]), PackedInt64Array([dwStartColor, dwEndColor, dwStartColor, dwEndColor]))


static func _Cube(sx: float, sy: float, sz: float, ex: float, ey: float, ez: float) -> PackedVector3Array:
	return PackedVector3Array([
		Vector3(sx, sy, sz), Vector3(ex, sy, sz), Vector3(sx, ey, sz), Vector3(ex, ey, sz),
		Vector3(sx, sy, ez), Vector3(ex, sy, ez), Vector3(sx, ey, ez), Vector3(ex, ey, ez),
	])


# GrpScreen.cpp:281 CScreen::RenderLineCube (the matrix stack's top becomes the world)
func RenderLineCube(sx: float, sy: float, sz: float, ex: float, ey: float, ez: float) -> void:
	var st := CStateManager.Instance()
	st.SetTexture(0, null)
	st.SetTexture(1, null)
	st.SetTransform(CStateManager.D3DTS_WORLD, ms_lpd3dMatStack.back())
	_Draw(CStateManager.D3DPT_LINELIST, _Cube(sx, sy, sz, ex, ey, ez), _Fill(8, ms_diffuseColor),
			GetDefaultIndexBuffer(DEFAULT_IB_LINE_CUBE))


# GrpScreen.cpp:308/352 CScreen::RenderCube; matRotation (column form) turns the cube about
# its centre.
func RenderCube(sx: float, sy: float, sz: float, ex: float, ey: float, ez: float,
		matRotation: Variant = null) -> void:
	var v := _Cube(sx, sy, sz, ex, ey, ez)
	if matRotation is Projection:
		var c := Vector3((sx + ex) * 0.5, (sy + ey) * 0.5, (sz + ez) * 0.5)
		var m: Projection = matRotation
		for i in 8:
			var q: Vector4 = m * Vector4(v[i].x - c.x, v[i].y - c.y, v[i].z - c.z, 1.0)
			v[i] = Vector3(q.x / q.w, q.y / q.w, q.z / q.w) + c
	var st := CStateManager.Instance()
	st.SetTexture(0, null)
	st.SetTexture(1, null)
	st.SetTransform(CStateManager.D3DTS_WORLD, ms_lpd3dMatStack.back())
	_Draw(CStateManager.D3DPT_TRIANGLELIST, v, _Fill(8, ms_diffuseColor),
			GetDefaultIndexBuffer(DEFAULT_IB_FILL_CUBE))


# GrpScreen.cpp:409 CScreen::RenderLine2d
func RenderLine2d(sx: float, sy: float, ex: float, ey: float, z: float = 0.0) -> void:
	RenderLine3d(sx, sy, z, ex, ey, z)


# GrpScreen.cpp:414 CScreen::RenderBox2d
func RenderBox2d(sx: float, sy: float, ex: float, ey: float, z: float = 0.0) -> void:
	RenderBox3d(sx, sy, z, ex, ey, z)


# GrpScreen.cpp:419 CScreen::RenderBar2d
func RenderBar2d(sx: float, sy: float, ex: float, ey: float, z: float = 0.0) -> void:
	RenderBar3d(sx, sy, z, ex, ey, z)


# GrpScreen.cpp:424 CScreen::RenderGradationBar2d
func RenderGradationBar2d(sx: float, sy: float, ex: float, ey: float, dwStartColor: int,
		dwEndColor: int, ez: float = 0.0) -> void:
	RenderGradationBar3d(sx, sy, ez, ex, ey, ez, dwStartColor, dwEndColor)


# GrpScreen.cpp:429 CScreen::RenderCircle2d (float32 angle steps)
func RenderCircle2d(fx: float, fy: float, fz: float, fRadius: float, iStep: int) -> void:
	if iStep <= 0:
		return
	var pts := PackedVector3Array()
	pts.resize(iStep)
	var theta := 0.0
	var delta := _f32(2.0 * _f32(PI) / float(iStep))
	for count in iStep:
		pts[count] = Vector3(fx + fRadius * cos(theta), fy + fRadius * sin(theta), fz)
		theta = _f32(theta + delta)
	for count in iStep - 1:
		RenderLine3d(pts[count].x, pts[count].y, pts[count].z, pts[count + 1].x, pts[count + 1].y, pts[count + 1].z)
	RenderLine3d(pts[iStep - 1].x, pts[iStep - 1].y, pts[iStep - 1].z, pts[0].x, pts[0].y, pts[0].z)


# GrpScreen.cpp:557 CScreen::RenderTextureBox: the texture already set on stage 0.
func RenderTextureBox(sx: float, sy: float, ex: float, ey: float, z: float, su: float, sv: float,
		eu: float, ev: float) -> void:
	_Draw(CStateManager.D3DPT_TRIANGLELIST, PackedVector3Array([
		Vector3(sx, sy, z), Vector3(ex, sy, z), Vector3(sx, ey, z), Vector3(ex, ey, z),
	]), _Fill(4, ms_diffuseColor), GetDefaultIndexBuffer(DEFAULT_IB_FILL_RECT),
			PackedVector2Array([Vector2(su, sv), Vector2(eu, sv), Vector2(su, ev), Vector2(eu, ev)]))


# GrpScreen.cpp:665 CScreen::SetCursorPosition: the picking ray through the pixel.
func SetCursorPosition(x: int, y: int, hres: int = 0, vres: int = 0) -> void:
	if hres == 0 or vres == 0:
		return
	var v := Vector3(-(((2.0 * x) / hres) - 1) / ms_matProj.x.x, (((2.0 * y) / vres) - 1) / ms_matProj.y.y, 1.0)
	var inv := ms_matInverseView
	ms_vtPickRayDir = Vector3(
		v.x * inv.x.x + v.y * inv.y.x + v.z * inv.z.x,
		v.x * inv.x.y + v.y * inv.y.y + v.z * inv.z.y,
		v.x * inv.x.z + v.y * inv.y.z + v.z * inv.z.z)
	ms_vtPickRayOrig = Vector3(inv.w.x, inv.w.y, inv.w.z)


## GrpMath IntersectTriangle (Möller-Trumbore, as the DirectX Pick sample): [hit, u, v, t]
static func IntersectTriangle(orig: Vector3, dir: Vector3, v0: Vector3, v1: Vector3, v2: Vector3) -> Array:
	var edge1 := v1 - v0
	var edge2 := v2 - v0
	var pvec := dir.cross(edge2)
	var det := edge1.dot(pvec)
	var tvec: Vector3
	if det > 0:
		tvec = orig - v0
	else:
		tvec = v0 - orig
		det = -det
	if det < 0.0001:
		return [false, 0.0, 0.0, 0.0]
	var u := tvec.dot(pvec)
	if u < 0.0 or u > det:
		return [false, 0.0, 0.0, 0.0]
	var qvec := tvec.cross(edge1)
	var v := dir.dot(qvec)
	if v < 0.0 or u + v > det:
		return [false, 0.0, 0.0, 0.0]
	var t := edge2.dot(qvec)
	var fInvDet := 1.0 / det
	return [true, u * fInvDet, v * fInvDet, t * fInvDet]


# GrpScreen.cpp:698 CScreen::GetCursorPosition: [ok, x, y, z]
func GetCursorPosition() -> Array:
	var xy := GetCursorXYPosition()
	if not xy[0]:
		return [false, 0.0, 0.0, 0.0]
	var z := GetCursorZPosition()
	if not z[0]:
		return [false, 0.0, 0.0, 0.0]
	return [true, xy[1], xy[2], z[1]]


static func _PickPlane(corners: Array) -> Variant:
	var idx := [0, 2, 1, 2, 3, 1]
	for i in 2:
		var r := IntersectTriangle(ms_vtPickRayOrig, ms_vtPickRayDir, corners[idx[i * 3]],
				corners[idx[i * 3 + 1]], corners[idx[i * 3 + 2]])
		if r[0]:
			return r[3]
	return null


# GrpScreen.cpp:706 CScreen::GetCursorXYPosition: [ok, x, y]
func GetCursorXYPosition() -> Array:
	var pCamera: Variant = _GetCurrentCamera()
	if pCamera == null:
		return [false, 0.0, 0.0]
	var e: Vector3 = pCamera.GetEye()
	var t: Variant = _PickPlane([Vector3(e.x - 90000000.0, e.y + 90000000.0, 0.0),
		Vector3(e.x - 90000000.0, e.y - 90000000.0, 0.0), Vector3(e.x + 90000000.0, e.y + 90000000.0, 0.0),
		Vector3(e.x + 90000000.0, e.y - 90000000.0, 0.0)])
	if t == null:
		return [false, 0.0, 0.0]
	return [true, ms_vtPickRayOrig.x + ms_vtPickRayDir.x * t, ms_vtPickRayOrig.y + ms_vtPickRayDir.y * t]


# GrpScreen.cpp:735 CScreen::GetCursorZPosition: [ok, z]
func GetCursorZPosition() -> Array:
	var pCamera: Variant = _GetCurrentCamera()
	if pCamera == null:
		return [false, 0.0]
	var e: Vector3 = pCamera.GetEye()
	var t: Variant = _PickPlane([Vector3(e.x - 90000000.0, 0.0, e.z + 90000000.0),
		Vector3(e.x - 90000000.0, 0.0, e.z - 90000000.0), Vector3(e.x + 90000000.0, 0.0, e.z + 90000000.0),
		Vector3(e.x + 90000000.0, 0.0, e.z - 90000000.0)])
	if t == null:
		return [false, 0.0]
	return [true, ms_vtPickRayOrig.z + ms_vtPickRayDir.z * t]


# GrpScreen.cpp:763 CScreen::GetPickingPosition: [x, y, z]
func GetPickingPosition(t: float) -> Array:
	return [ms_vtPickRayOrig.x + ms_vtPickRayDir.x * t, ms_vtPickRayOrig.y + ms_vtPickRayDir.y * t,
		ms_vtPickRayOrig.z + ms_vtPickRayDir.z * t]


# GrpScreen.cpp:770/775 CScreen::SetDiffuseColor(DWORD) and (float r, g, b, a = 1)
func SetDiffuseColor(r: Variant, g: Variant = null, b: Variant = null, a: float = 1.0) -> void:
	if g == null:
		ms_diffuseColor = int(r) & 0xFFFFFFFF
		return
	ms_diffuseColor = GetColor(float(r), float(g), float(b), a)


# GrpScreen.cpp:780 CScreen::SetClearColor
func SetClearColor(r: float, g: float, b: float, a: float = 1.0) -> void:
	ms_clearColor = GetColor(r, g, b, a)


# GrpScreen.cpp:785 CScreen::SetClearDepth
func SetClearDepth(depth: float) -> void:
	ms_clearDepth = depth


# GrpScreen.cpp:790 CScreen::SetClearStencil
func SetClearStencil(stencil: int) -> void:
	ms_clearStencil = stencil


# GrpScreen.cpp:795 CScreen::ClearDepthBuffer. The UI canvas has no depth buffer; the call
# changes nothing it draws.
func ClearDepthBuffer() -> void:
	pass


## D3DXVec3Project through ms_Viewport, ms_matProj, ms_matView, ms_matWorld.
static func _Project(v: Vector3) -> Vector3:
	var c: Vector4 = ms_matProj * ms_matView * ms_matWorld * Vector4(v.x, v.y, v.z, 1.0)
	var w := c.w if c.w != 0.0 else 1.0
	var vp := ms_Viewport
	return Vector3(float(vp["X"]) + (1.0 + c.x / w) * float(vp["Width"]) / 2.0,
			float(vp["Y"]) + (1.0 - c.y / w) * float(vp["Height"]) / 2.0,
			float(vp["MinZ"]) + c.z / w * (float(vp["MaxZ"]) - float(vp["MinZ"])))


# GrpScreen.cpp:927/937 CScreen::ProjectPosition: [x, y, z]
func ProjectPosition(x: float, y: float, z: float) -> Array:
	var o := _Project(Vector3(x, y, z))
	return [o.x, o.y, o.z]


# GrpScreen.cpp:948 CScreen::UnprojectPosition (D3DXVec3Unproject): [x, y, z]
func UnprojectPosition(x: float, y: float, z: float) -> Array:
	var vp := ms_Viewport
	var nx := (x - float(vp["X"])) * 2.0 / float(vp["Width"]) - 1.0
	var ny := 1.0 - (y - float(vp["Y"])) * 2.0 / float(vp["Height"])
	var nz := (z - float(vp["MinZ"])) / (float(vp["MaxZ"]) - float(vp["MinZ"]))
	var inv := (ms_matProj * ms_matView * ms_matWorld).inverse()
	var c: Vector4 = inv * Vector4(nx, ny, nz, 1.0)
	var w := c.w if c.w != 0.0 else 1.0
	return [c.x / w, c.y / w, c.z / w]


# GrpScreen.cpp:980 CScreen::SetBlendOperation: texture stage 0 modulates the texture by the
# diffuse colour, which is how the canvas draws a textured vertex.
func SetBlendOperation() -> void:
	pass


# GrpScreen.cpp:1011 CScreen::Identity
func Identity() -> void:
	CStateManager.Instance().SetTransform(CStateManager.D3DTS_WORLD, ms_matIdentity)
