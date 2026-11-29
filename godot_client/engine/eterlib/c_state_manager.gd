# EterLib/StateManager.cpp: CStateManager, the Direct3D device state cache (STATEMANAGER).
#
# In the port it is also the device: the transforms, the blend states, the bound texture and the
# viewport live here, and DrawPrimitive / DrawIndexedPrimitive turn D3D vertices into commands
# on the UI canvas. CPythonGraphic.BeginUIRender(canvas_item) points it at a canvas.
#
# Coordinates. A vertex goes through world, view and projection, then the viewport, as in D3D.
# D3D9 puts a pixel's centre on the integer coordinate, Godot on +0.5; every vertex is shifted by
# +0.5 after the viewport, so a quad the original draws from x - 0.5 covers the same pixels.
# Axis-aligned lines follow D3D's diamond-exit rule (the last pixel is not drawn) and are drawn as
# one-pixel rects; other lines are Godot primitive lines.
#
# Blending. SRCALPHA/INVSRCALPHA is Godot's mix; ZERO/SRCCOLOR is blend_mul; SRCALPHA/ONE is
# blend_add; a disabled blend is blend_disabled. INVDESTCOLOR/ONE (the expanded image's SCREEN
# and COLOR_DODGE modes) has no Godot blend factor: it is drawn premultiplied with alpha set to
# the brightest channel, which equals D3D's src*(1-dst)+dst for a grey source (Divergence).
# A change of blend or filter starts a new child canvas item, so draw order is kept.
class_name CStateManager
extends RefCounted

const D3DTS_VIEW := 2
const D3DTS_PROJECTION := 3
const D3DTS_WORLD := 256

const D3DRS_CULLMODE := 22
const D3DRS_SRCBLEND := 19
const D3DRS_DESTBLEND := 20
const D3DRS_ALPHABLENDENABLE := 27
const D3DRS_FOGENABLE := 28
const D3DRS_TEXTUREFACTOR := 60
const D3DRS_LIGHTING := 137

const D3DBLEND_ZERO := 1
const D3DBLEND_ONE := 2
const D3DBLEND_SRCCOLOR := 3
const D3DBLEND_INVSRCCOLOR := 4
const D3DBLEND_SRCALPHA := 5
const D3DBLEND_INVSRCALPHA := 6
const D3DBLEND_DESTALPHA := 7
const D3DBLEND_INVDESTALPHA := 8
const D3DBLEND_DESTCOLOR := 9
const D3DBLEND_INVDESTCOLOR := 10

const D3DCULL_NONE := 1
const D3DCULL_CW := 2
const D3DCULL_CCW := 3

# D3D8 texture stage states for the filters.
const D3DTSS_MAGFILTER := 16
const D3DTSS_MINFILTER := 17
const D3DTSS_MIPFILTER := 18
const D3DTEXF_NONE := 0
const D3DTEXF_POINT := 1
const D3DTEXF_LINEAR := 2

const D3DPT_POINTLIST := 1
const D3DPT_LINELIST := 2
const D3DPT_LINESTRIP := 3
const D3DPT_TRIANGLELIST := 4
const D3DPT_TRIANGLESTRIP := 5
const D3DPT_TRIANGLEFAN := 6

static var _instance: CStateManager = null

var m_matrices: Dictionary = {}
var m_renderStates: Dictionary = {}
var m_savedRenderStates: Dictionary = {}
var m_textureStageStates: Dictionary = {}
var m_savedTextureStageStates: Dictionary = {}
var m_savedTransforms: Dictionary = {}
var m_texture: RID = RID()
# D3DVIEWPORT8 {X, Y, Width, Height, MinZ, MaxZ}
var m_viewport: Dictionary = {"X": 0, "Y": 0, "Width": 0, "Height": 0, "MinZ": 0.0, "MaxZ": 1.0}

# The canvas being drawn on, and the pool of child canvas items under it.
var _parent: RID = RID()
var _pool: Array[RID] = []
var _used: int = 0
var _currentKey: String = ""
var _materials: Dictionary = {}
var _transformStack: Array[Transform2D] = []


static func Instance() -> CStateManager:
	if _instance == null:
		_instance = CStateManager.new()
	return _instance


# StateManager.cpp:191 CStateManager::SetDefaultState (the states the UI relies on)
func _init() -> void:
	m_matrices[D3DTS_WORLD] = Projection.IDENTITY
	m_matrices[D3DTS_VIEW] = Projection.IDENTITY
	m_matrices[D3DTS_PROJECTION] = Projection.IDENTITY
	m_renderStates[D3DRS_ALPHABLENDENABLE] = 0
	m_renderStates[D3DRS_SRCBLEND] = D3DBLEND_SRCALPHA
	m_renderStates[D3DRS_DESTBLEND] = D3DBLEND_INVSRCALPHA
	m_renderStates[D3DRS_CULLMODE] = D3DCULL_CW
	m_renderStates[D3DRS_FOGENABLE] = 0
	m_renderStates[D3DRS_LIGHTING] = 0
	m_textureStageStates[D3DTSS_MINFILTER] = D3DTEXF_LINEAR
	m_textureStageStates[D3DTSS_MAGFILTER] = D3DTEXF_LINEAR
	m_textureStageStates[D3DTSS_MIPFILTER] = D3DTEXF_LINEAR


# --- transforms -----------------------------------------------------------------------------

# StateManager.cpp CStateManager::SetTransform. The world transform also takes the Transform2D
# the window code keeps for its scaling (CWindow::Render).
func SetTransform(eType: Variant, matrix: Variant = null) -> void:
	if eType is Transform2D:
		m_matrices[D3DTS_WORLD] = _ProjectionFrom2D(eType)
		return
	if matrix is Transform2D:
		m_matrices[int(eType)] = _ProjectionFrom2D(matrix)
	elif matrix is Projection:
		m_matrices[int(eType)] = matrix


# StateManager.cpp CStateManager::GetTransform. With no argument it returns the world transform
# as a Transform2D (its x, y and translation), which is what the UI composes.
func GetTransform(eType: int = D3DTS_WORLD) -> Variant:
	var m: Projection = m_matrices.get(eType, Projection.IDENTITY)
	if eType == D3DTS_WORLD:
		return Transform2D(Vector2(m.x.x, m.x.y), Vector2(m.y.x, m.y.y), Vector2(m.w.x, m.w.y))
	return m


func GetTransformMatrix(eType: int) -> Projection:
	return m_matrices.get(eType, Projection.IDENTITY)


# StateManager.cpp CStateManager::SaveTransform
func SaveTransform(eType: int, matrix: Variant) -> void:
	m_savedTransforms[eType] = m_matrices.get(eType, Projection.IDENTITY)
	SetTransform(eType, matrix)


# StateManager.cpp CStateManager::RestoreTransform
func RestoreTransform(eType: int) -> void:
	if m_savedTransforms.has(eType):
		m_matrices[eType] = m_savedTransforms[eType]


## PushTransform/PopTransform: the 2D world stack the UI uses (draw_set_transform_matrix's role).
func PushTransform(xf: Transform2D) -> void:
	_transformStack.push_back(GetTransform(D3DTS_WORLD))
	SetTransform(D3DTS_WORLD, (GetTransform(D3DTS_WORLD) as Transform2D) * xf)


func PopTransform() -> void:
	if _transformStack.is_empty():
		return
	SetTransform(D3DTS_WORLD, _transformStack.pop_back())


static func _ProjectionFrom2D(xf: Transform2D) -> Projection:
	return Projection(Vector4(xf.x.x, xf.x.y, 0, 0), Vector4(xf.y.x, xf.y.y, 0, 0),
			Vector4(0, 0, 1, 0), Vector4(xf.origin.x, xf.origin.y, 0, 1))


# --- render states --------------------------------------------------------------------------

# StateManager.cpp CStateManager::SetRenderState
func SetRenderState(eState: int, dwValue: int) -> void:
	m_renderStates[eState] = dwValue


# StateManager.cpp CStateManager::GetRenderState
func GetRenderState(eState: int) -> int:
	return m_renderStates.get(eState, 0)


# StateManager.cpp CStateManager::SaveRenderState
func SaveRenderState(eState: int, dwValue: int) -> void:
	m_savedRenderStates[eState] = GetRenderState(eState)
	SetRenderState(eState, dwValue)


# StateManager.cpp CStateManager::RestoreRenderState
func RestoreRenderState(eState: int) -> void:
	if m_savedRenderStates.has(eState):
		SetRenderState(eState, m_savedRenderStates[eState])


# StateManager.cpp CStateManager::SetTextureStageState (stage 0 is the only one drawn)
func SetTextureStageState(dwStage: int, eType: int, dwValue: int) -> void:
	if dwStage == 0:
		m_textureStageStates[eType] = dwValue


func GetTextureStageState(dwStage: int, eType: int) -> int:
	return m_textureStageStates.get(eType, 0) if dwStage == 0 else 0


# StateManager.cpp CStateManager::SaveTextureStageState
func SaveTextureStageState(dwStage: int, eType: int, dwValue: int) -> void:
	if dwStage != 0:
		return
	m_savedTextureStageStates[eType] = GetTextureStageState(0, eType)
	SetTextureStageState(0, eType, dwValue)


# StateManager.cpp CStateManager::RestoreTextureStageState
func RestoreTextureStageState(dwStage: int, eType: int) -> void:
	if dwStage == 0 and m_savedTextureStageStates.has(eType):
		SetTextureStageState(0, eType, m_savedTextureStageStates[eType])


# StateManager.cpp CStateManager::SetTexture: a CGraphicTexture, a Texture2D, an RID or null.
func SetTexture(dwStage: int, texture: Variant) -> void:
	if dwStage != 0:
		return
	if texture == null:
		m_texture = RID()
	elif texture is RID:
		m_texture = texture
	elif texture is Texture2D:
		m_texture = (texture as Texture2D).get_rid()
	elif texture is CGraphicTexture:
		var t: Texture2D = (texture as CGraphicTexture).GetD3DTexture()
		m_texture = t.get_rid() if t != null else RID()
	else:
		m_texture = RID()


# IDirect3DDevice8::SetViewport / GetViewport
func SetViewport(viewport: Dictionary) -> void:
	m_viewport = viewport.duplicate()


func GetViewport() -> Dictionary:
	return m_viewport.duplicate()


# --- the canvas -----------------------------------------------------------------------------

## Starts drawing on canvas_item (CPythonGraphic.BeginUIRender). Clears what the last frame drew.
func BeginCanvas(canvas_item: CanvasItem) -> void:
	var parent := canvas_item.get_canvas_item()
	if parent != _parent:
		_FreePool()
		_parent = parent
	for rid in _pool:
		RenderingServer.canvas_item_clear(rid)
	_used = 0
	_currentKey = ""
	if int(m_viewport["Width"]) == 0 or int(m_viewport["Height"]) == 0:
		m_viewport = {"X": 0, "Y": 0, "Width": CGraphicBase.ms_iWidth, "Height": CGraphicBase.ms_iHeight,
				"MinZ": 0.0, "MaxZ": 1.0}


## Ends the frame (CPythonGraphic.EndUIRender).
func EndCanvas() -> void:
	_currentKey = ""


func IsDrawing() -> bool:
	return _parent.is_valid()


func _FreePool() -> void:
	for rid in _pool:
		RenderingServer.free_rid(rid)
	_pool.clear()
	_used = 0
	_currentKey = ""


func _BlendKey() -> String:
	if GetRenderState(D3DRS_ALPHABLENDENABLE) == 0:
		return "opaque"
	var s := GetRenderState(D3DRS_SRCBLEND)
	var d := GetRenderState(D3DRS_DESTBLEND)
	if s == D3DBLEND_ZERO and d == D3DBLEND_SRCCOLOR:
		return "mul"
	if s == D3DBLEND_INVDESTCOLOR and d == D3DBLEND_ONE:
		return "screen"
	if s == D3DBLEND_SRCALPHA and d == D3DBLEND_ONE:
		return "add"
	return "mix"


func _Material(key: String) -> RID:
	if key == "mix":
		return RID()
	if _materials.has(key):
		return (_materials[key] as ShaderMaterial).get_rid()
	var code := "shader_type canvas_item;\n"
	match key:
		"mul":
			code += "render_mode blend_mul;\n"
		"add":
			code += "render_mode blend_add;\n"
		"opaque":
			code += "render_mode blend_disabled;\n"
		"screen":
			code += "render_mode blend_premul_alpha;\nvoid fragment() { COLOR.a = max(COLOR.r, max(COLOR.g, COLOR.b)); }\n"
	var sh := Shader.new()
	sh.code = code
	var mat := ShaderMaterial.new()
	mat.shader = sh
	_materials[key] = mat
	return mat.get_rid()


func _Item() -> RID:
	var nearest := GetTextureStageState(0, D3DTSS_MAGFILTER) <= D3DTEXF_POINT
	var bb := Rect2i(0, 0, CGraphicBase.ms_iWidth, CGraphicBase.ms_iHeight)
	var vp := Rect2i(int(m_viewport["X"]), int(m_viewport["Y"]), int(m_viewport["Width"]), int(m_viewport["Height"]))
	var clip := vp != bb
	var key := "%s|%s|%s" % [_BlendKey(), nearest, vp if clip else ""]
	if key == _currentKey and _used > 0:
		return _pool[_used - 1]
	if _used >= _pool.size():
		var rid := RenderingServer.canvas_item_create()
		RenderingServer.canvas_item_set_parent(rid, _parent)
		_pool.append(rid)
	var item: RID = _pool[_used]
	_used += 1
	_currentKey = key
	RenderingServer.canvas_item_set_draw_index(item, _used)
	RenderingServer.canvas_item_set_material(item, _Material(_BlendKey()))
	RenderingServer.canvas_item_set_default_texture_filter(item,
			RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_NEAREST if nearest else RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR)
	RenderingServer.canvas_item_set_custom_rect(item, clip, Rect2(vp))
	RenderingServer.canvas_item_set_clip(item, clip)
	return item


# --- drawing --------------------------------------------------------------------------------

static func DwordToColor(dw: int) -> Color:
	return Color8((dw >> 16) & 0xff, (dw >> 8) & 0xff, dw & 0xff, (dw >> 24) & 0xff)


## Transforms D3D positions to D3D screen space (pixel centres on integers).
func _ToScreen(positions: PackedVector3Array) -> PackedVector2Array:
	var m: Projection = (m_matrices[D3DTS_PROJECTION] as Projection) * (m_matrices[D3DTS_VIEW] as Projection) \
			* (m_matrices[D3DTS_WORLD] as Projection)
	var vx := float(m_viewport["X"])
	var vy := float(m_viewport["Y"])
	var hw := float(m_viewport["Width"]) * 0.5
	var hh := float(m_viewport["Height"]) * 0.5
	var out := PackedVector2Array()
	out.resize(positions.size())
	var affine := m.x.w == 0.0 and m.y.w == 0.0 and m.z.w == 0.0 and m.w.w == 1.0
	if affine:
		# ndc -> screen folded into one 2D transform, plus the z column.
		var xf := Transform2D(Vector2(m.x.x * hw, -m.x.y * hh), Vector2(m.y.x * hw, -m.y.y * hh),
				Vector2(vx + (m.w.x + 1.0) * hw, vy + (1.0 - m.w.y) * hh))
		var zc := Vector2(m.z.x * hw, -m.z.y * hh)
		for i in positions.size():
			var p := positions[i]
			out[i] = xf * Vector2(p.x, p.y) + zc * p.z
		return out
	for i in positions.size():
		var p := positions[i]
		var c: Vector4 = m * Vector4(p.x, p.y, p.z, 1.0)
		var w := c.w if absf(c.w) > 1e-12 else 1e-12
		out[i] = Vector2(vx + (c.x / w + 1.0) * hw, vy + (1.0 - c.y / w) * hh)
	return out


## IDirect3DDevice8::DrawPrimitive over a PDT vertex list (positions, DWORD diffuse, uv).
func DrawPrimitive(primType: int, positions: PackedVector3Array, diffuse: PackedInt64Array,
		uvs: PackedVector2Array = PackedVector2Array()) -> void:
	var idx := PackedInt32Array()
	for i in positions.size():
		idx.append(i)
	DrawIndexedPrimitive(primType, idx, positions, diffuse, uvs)


## IDirect3DDevice8::DrawIndexedPrimitive over a PDT vertex list.
func DrawIndexedPrimitive(primType: int, indices: PackedInt32Array, positions: PackedVector3Array,
		diffuse: PackedInt64Array, uvs: PackedVector2Array = PackedVector2Array()) -> void:
	if not _parent.is_valid() or positions.is_empty():
		return
	var pts := _ToScreen(positions)
	var colors := PackedColorArray()
	colors.resize(positions.size())
	for i in positions.size():
		colors[i] = DwordToColor(diffuse[i] if i < diffuse.size() else 0xffffffff)
	if primType == D3DPT_LINELIST or primType == D3DPT_LINESTRIP:
		var step := 2 if primType == D3DPT_LINELIST else 1
		var i := 0
		while i + 1 < indices.size():
			_Line(pts[indices[i]], pts[indices[i + 1]], colors[indices[i]])
			i += step
		return
	var tris := PackedInt32Array()
	match primType:
		D3DPT_TRIANGLELIST:
			tris = indices.slice(0, indices.size() - indices.size() % 3)
		D3DPT_TRIANGLESTRIP:
			for i in range(2, indices.size()):
				if i % 2 == 0:
					tris.append_array([indices[i - 2], indices[i - 1], indices[i]])
				else:
					tris.append_array([indices[i - 1], indices[i - 2], indices[i]])
		D3DPT_TRIANGLEFAN:
			for i in range(2, indices.size()):
				tris.append_array([indices[0], indices[i - 1], indices[i]])
	if tris.is_empty():
		return
	var gpts := PackedVector2Array()
	gpts.resize(pts.size())
	for i in pts.size():
		gpts[i] = pts[i] + Vector2(0.5, 0.5)
	var tuv := uvs
	if tuv.size() != pts.size():
		tuv = PackedVector2Array()
		tuv.resize(pts.size())
	RenderingServer.canvas_item_add_triangle_array(_Item(), tris, gpts, colors, tuv,
			PackedInt32Array(), PackedFloat32Array(), m_texture)


## One line of a LINELIST in D3D screen space.
func _Line(a: Vector2, b: Vector2, color: Color) -> void:
	var item := _Item()
	if absf(a.y - b.y) < 1e-4:
		var y := roundi(a.y)
		var x0 := roundi(a.x)
		var x1 := roundi(b.x)
		if x0 < x1:
			RenderingServer.canvas_item_add_rect(item, Rect2(x0, y, x1 - x0, 1), color)
		elif x0 > x1:
			RenderingServer.canvas_item_add_rect(item, Rect2(x1 + 1, y, x0 - x1, 1), color)
		return
	if absf(a.x - b.x) < 1e-4:
		var x := roundi(a.x)
		var y0 := roundi(a.y)
		var y1 := roundi(b.y)
		if y0 < y1:
			RenderingServer.canvas_item_add_rect(item, Rect2(x, y0, 1, y1 - y0), color)
		elif y0 > y1:
			RenderingServer.canvas_item_add_rect(item, Rect2(x, y1 + 1, 1, y0 - y1), color)
		return
	RenderingServer.canvas_item_add_line(item, a + Vector2(0.5, 0.5), b + Vector2(0.5, 0.5), color, -1.0)
