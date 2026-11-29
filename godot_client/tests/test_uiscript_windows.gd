extends SceneTree
## The G2 exit test: the original layout files, loaded through the ported `ui.ScriptWindow` and
## `ui.PythonScriptLoader`, give the windows the original would give.
##
## 1. Every layout file in `tests/golden/uiscript_windows.json` (146 files), at both screen sizes
##    it records, loads through `PythonScriptLoader.LoadScriptFile` with the window manager's
##    screen size and resolution set to that size. A file the golden file records as refused by
##    CPython must fail to load (the negative control); every other file must load with no
##    `UISCRIPT_LOAD_ERROR` and no script error. Then the golden dict tree and the loaded window
##    tree are walked side by side (matched by index and by `name`), and each window's global
##    position, width and height are compared with values computed here from the dict alone:
##    the size each `LoadElement*` gives its type (`client/root/ui.py:8837-9500`), images measured
##    from the converted files through VFS (the PNG header, the JPEG decoder, a `.sub` file's
##    rectangle; never `CGraphicImage`), and the position `CWindow::UpdateRect` gives
##    (`client/source/EterPythonLib/PythonWindow.cpp:351-421`, the non-RTL branch: the
##    `_USE_CPP_RTL_FLIP` switch is defined nowhere).
## 2. In a windowed child run (`-- --pixels`), `loginwindow.py` in a `UICanvas` at 800x600 is
##    drawn into a SubViewport: the Background and LoginButton rectangles have pixels, and after
##    the root window's `Hide()` they are clear. The frame is saved to `.tmp/login_window.png`.
##
## Run: Godot --headless --path godot_client --script res://tests/test_uiscript_windows.gd

const GOLDEN := "res://tests/golden/uiscript_windows.json"

# ui.py's element types whose size the loader takes from the dict's width and height
# (`window.SetSize(int(value["width"]), int(value["height"]))` before `LoadDefaultData`).
const DICT_SIZED := ["window", "board", "board_with_titlebar", "border_a", "thinboard",
	"thinboard_circle", "thinboard_gold", "thinboard_deco", "thinboard_new", "middleboard",
	"boxed_board", "invisibleboard", "box", "bar", "line", "slotbar", "slot", "listbox",
	"listbox2", "listbox_new", "listboxex", "combobox", "editline"]
# The types `LoadElementImage` loads: the window takes the image's size (`CImageBox::LoadImage`,
# PythonWindow.cpp:1461). A width or height in the dict is not read.
const IMAGE_SIZED := ["image", "image_f"]
const BUTTONS := ["button", "radio_button", "toggle_button"]
# Types whose size a ui.py class computes (a font, a slot grid, a scrollbar's fixed width): not
# derivable from the dict alone, so only their position is compared, and only where it does not
# depend on their own size.
const CLASS_SIZED := ["text", "multi_text", "grid_table", "scrollbar", "scrollbar2",
	"scrollbar_new", "thin_scrollbar", "small_thin_scrollbar", "sliderbar", "modern_scrollbar",
	"candidate_list", "mark"]
# The least size each board class's SetSize allows: `max(CORNER_WIDTH*2, width)` and the same
# for the height (Board ui.py:4320 and BoardWithTitleBar and InvisibleBoard on 32-pixel corners;
# BorderA, the live definition at ui.py:4441, runs Board.SetSize with its own 16-pixel corners;
# ThinBoard 5033, ThinBoardGold 5562, ThinBoardNew and MiddleBoard on 16; ThinBoardCircle 5728
# on 4; BoxedBoard 4532 `max(width, 2 * borderSize + 1)` with borderSize 1).
const MIN_SIZE := {"board": 64, "board_with_titlebar": 64, "border_a": 32, "invisibleboard": 64,
	"thinboard": 32, "thinboard_gold": 32, "thinboard_new": 32, "middleboard": 32,
	"thinboard_circle": 8, "boxed_board": 3}
# Every type LoadChildren knows (ui.py:8510-8825, with ENABLE_MULTIFARM_BLOCK,
# ENABLE_QUEST_RENEWAL and ENABLE_PREMIUM_PRIVATE_SHOP on). Any other type falls to its `else:
# Index += 1; continue`: no window is created, and `parent.Children[Index]` stays the int
# `range()` put there.
const LOADER_TYPES := ["window", "button", "sibtitlebar", "sibbar", "sibboard", "radio_button",
	"toggle_button", "mark", "image_f", "image", "expanded_image", "ani_image", "slot",
	"candidate_list", "grid_table", "text", "multi_text", "editline", "titlebar",
	"horizontalbar", "board", "invisibleboard", "board_with_titlebar", "border_a", "boxed_board",
	"thinboard", "thinboard_gold", "thinboard_circle", "thinboard_new", "middleboard", "box", "bar",
	"line", "slotbar", "gauge", "scrollbar", "scrollbar_new", "scrollbar2", "thin_scrollbar",
	"small_thin_scrollbar", "sliderbar", "listbox", "combobox", "modern_scrollbar", "listbox2",
	"listboxex", "listbox_new", "subtitlebar", "listbar", "thinboard_deco"]


class ErrorLog extends Logger:
	var lines: PackedStringArray = []
	var mutex := Mutex.new()

	func _log_error(_function: String, _file: String, _line: int, code: String,
			rationale: String, _editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		mutex.lock()
		lines.append("%s%s %s" % ["SCRIPT " if error_type == ERROR_TYPE_SCRIPT else "", code, rationale])
		mutex.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass

	func take() -> PackedStringArray:
		mutex.lock()
		var out := lines
		lines = []
		mutex.unlock()
		return out


var _failures := 0
var _passes := 0
var _log := ErrorLog.new()
var _image_sizes := {}
var _vfs: Object


func _init() -> void:
	call_deferred("_run")


var _pixel_mode := false


func _check(ok: bool, what: String) -> void:
	if ok:
		_passes += 1
		if _pixel_mode:
			print("ok   ", what)
	else:
		_failures += 1
		print("FAIL ", what)


func _run() -> void:
	if OS.get_cmdline_user_args().has("--pixels"):
		_pixel_mode = true
		await _test_pixels()
		print("PIXELS: %d failed" % _failures)
		quit(0 if _failures == 0 else 1)
		return
	OS.add_logger(_log)
	_vfs = root.get_node_or_null("VFS")
	_check(_vfs != null, "the VFS autoload is up")
	if _vfs != null:
		_test_controls()
		_test_layouts()
	OS.remove_logger(_log)
	await _test_pixels_in_child()
	print("passed: %d" % _passes)
	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


# ---------------------------------------------------------------- the independent rules

## Python's `int(v)` of a golden value: a bare number, or {"float", "bits"} for a float
## (`int()` truncates toward zero, as GDScript's `int()` does).
static func _num(v: Variant) -> Variant:
	if typeof(v) == TYPE_DICTIONARY and (v as Dictionary).has("bits"):
		var b := PackedByteArray()
		b.resize(8)
		var hex: String = v["bits"]
		for i in 8:
			b[i] = hex.substr(i * 2, 2).hex_to_int()
		return b.decode_double(0)
	return v


static func _int(v: Variant) -> int:
	return int(_num(v))


## The float a C `float` holds for `v`.
static func _f32(v: float) -> float:
	return PackedFloat32Array([v])[0]


## [found, width, height] of an image file, measured from the converted file VFS serves.
func _image_size(path: String) -> Array:
	if _image_sizes.has(path):
		return _image_sizes[path]
	var result := [false, 0, 0]
	var raw: PackedByteArray = _vfs.read_bytes(path)
	if not raw.is_empty():
		if path.to_lower().ends_with(".sub"):
			# GrpSubImage.cpp:65 CGraphicSubImage::OnLoad: "key value" lines; the sub image is the
			# rectangle left/top/right/bottom.
			var keys := {}
			for line in raw.get_string_from_utf8().split("\n"):
				var t := line.strip_edges().split(" ", false)
				if t.size() == 2:
					keys[t[0].to_lower()] = t[1].to_lower()
			if keys.get("title", "") == "subimage":
				result = [true, int(keys.get("right", "0")) - int(keys.get("left", "0")),
					int(keys.get("bottom", "0")) - int(keys.get("top", "0"))]
		elif raw.size() >= 24 and raw[0] == 0x89 and raw[1] == 0x50:
			# PNG: the IHDR chunk's big-endian width and height at bytes 16 and 20.
			result = [true, (raw[16] << 24) | (raw[17] << 16) | (raw[18] << 8) | raw[19],
				(raw[20] << 24) | (raw[21] << 16) | (raw[22] << 8) | raw[23]]
		else:
			var img := Image.new()
			if img.load_jpg_from_buffer(raw) == OK or img.load_png_from_buffer(raw) == OK:
				result = [true, img.get_width(), img.get_height()]
	_image_sizes[path] = result
	return result


## [known_width, width, known_height, height] that the loader gives an element of this dict.
func _model_size(g: Dictionary) -> Array:
	var type: String = g.get("type", "window")
	var has_wh := g.has("width") and g.has("height")
	if type in DICT_SIZED:
		if not has_wh:
			return [false, 0, false, 0]
		var least: int = MIN_SIZE.get(type, 0)
		return [true, maxi(least, _int(g["width"])), true, maxi(least, _int(g["height"]))]
	if type in IMAGE_SIZED:
		var s := _image_size(g.get("image", ""))
		return [true, s[1], true, s[2]]
	if type == "expanded_image":
		# LoadElementExpandedImage: LoadImage, then SetScale with both scales
		# (CExpandedImageBox::SetScale, PythonWindow.cpp:1662: long(float(width) * fx) of the
		# image's size, in C float).
		var s := _image_size(g.get("image", ""))
		var w: int = s[1]
		var h: int = s[2]
		if g.has("x_scale") and g.has("y_scale"):
			w = int(_f32(_f32(float(w)) * _f32(float(_num(g["x_scale"])))))
			h = int(_f32(_f32(float(h)) * _f32(float(_num(g["y_scale"])))))
		return [true, w, true, h]
	if type in BUTTONS:
		# LoadElementButton: the dict's size when it has both, then each of SetUpVisual,
		# SetOverVisual, SetDownVisual and SetDisableVisual, in that order, takes its image's size
		# when the image loads (PythonWindow.cpp:1908, 1925, 1942, 1959). The last image decides:
		# privateshopwindow.py's buttons are their 50-pixel down images' width, not the 57 of
		# their default images (a Quirk of those assets).
		var size := [true, 0, true, 0]
		if has_wh:
			size = [true, _int(g["width"]), true, _int(g["height"])]
		for key: String in ["default_image", "over_image", "down_image", "disable_image"]:
			if g.has(key):
				var s := _image_size(g[key])
				if s[0]:
					size = [true, s[1], true, s[2]]
		return size
	if type == "ani_image":
		# LoadElementAniImage: AppendImage sets no size; the dict's when it has both.
		return [true, _int(g["width"]), true, _int(g["height"])] if has_wh else [true, 0, true, 0]
	if type == "titlebar":
		# TitleBar.MakeTitleBar (ui.py:3504): `width = max(64, width)`; SetWidth: BLOCK_HEIGHT 23
		return [true, maxi(64, _int(g["width"])), true, 23]
	if type == "horizontalbar":
		# HorizontalBar.Create (ui.py:3711): `width = max(96, width)`; SetWidth: BLOCK_HEIGHT 17
		return [true, maxi(96, _int(g["width"])), true, 17]
	if type == "gauge":
		# Gauge.MakeGauge: `self.width = max(48, width)`, but `self.SetSize(width, SLOT_HEIGHT)`
		# (ui.py:3855) takes the width unclamped.
		return [true, _int(g["width"]), true, 7]
	return [false, 0, false, 0]


## The model of a child: CWindow::UpdateRect (PythonWindow.cpp:351), non-RTL branch, after
## LoadDefaultData (ui.py:8837) set the aligns its dict names and SetPosition(x, y). C `long`
## division truncates toward zero, as GDScript's int division does. Returns
## {pos: bool, left, top, kw, w, kh, h}; `pos` is false where the position depends on a size
## the dict does not give.
func _model_child(g: Dictionary, parent: Dictionary) -> Dictionary:
	var s := _model_size(g)
	var m := {"kw": s[0], "w": s[1], "kh": s[2], "h": s[3], "pos": parent["pos"]}
	var x := _int(g.get("x", 0))
	var y := _int(g.get("y", 0))
	var top := y
	var valign: String = g.get("vertical_align", "")
	var halign: String = g.get("horizontal_align", "")
	if g.get("type", "") in ["slot", "grid_table", "candidate_list"]:
		# LoadElementSlot, LoadElementGridTable (non-Arabic) and LoadElementCandidateList set the
		# position themselves and never call LoadDefaultData: their dicts' aligns are not read.
		valign = ""
		halign = ""
	if g.get("type", "") == "text" and g.has("all_align"):
		# LoadElementText (ui.py:9150): all_align centres the window both ways, before
		# LoadDefaultData (whose own all_align is the RTL branch's only).
		valign = "center"
		halign = "center"
	match valign:
		"bottom":
			m["pos"] = m["pos"] and parent["kh"]
			top = parent["h"] - top
		"center":
			m["pos"] = m["pos"] and parent["kh"] and m["kh"]
			top = (parent["h"] - m["h"]) / 2 + top
	var left := x
	match halign:
		"right":
			m["pos"] = m["pos"] and parent["kw"]
			left = absi(parent["w"]) - left
		"center":
			m["pos"] = m["pos"] and parent["kw"] and m["kw"]
			left = parent["w"] / 2 - m["w"] / 2 + left
	# `m_rect.left += 0 < parent width ? parent left : parent right + abs(parent width)`: both
	# are the parent's left.
	m["left"] = left + int(parent["left"])
	m["top"] = top + int(parent["top"])
	return m


# ---------------------------------------------------------------- part 1

func _test_controls() -> void:
	_check(_int({"float": "2.5", "bits": "0000000000000440"}) == 2, "a float position truncates")
	_check(_int({"float": "-2.5", "bits": "00000000000004c0"}) == -2, "toward zero")
	_check(_f32(0.1) != 0.1, "control: a C float is not the double")
	var png := _image_size("d:/ymir work/ui/login/login_button01.tga")
	_check(png[0] and png[1] > 0 and png[2] > 0, "a converted .tga is measured (%s)" % [png])
	_check(not _image_size("d:/ymir work/ui/no_such_image.tga")[0], "control: a missing image is not found")
	var parent := {"pos": true, "left": 10, "top": 20, "kw": true, "w": 101, "kh": true, "h": 51}
	var c := _model_child({"type": "window", "x": 1, "y": 2, "width": 10, "height": 11,
		"horizontal_align": "center", "vertical_align": "center"}, parent)
	# 101 / 2 - 10 / 2 + 1 = 46; (51 - 11) / 2 + 2 = 22
	_check(c["left"] == 56 and c["top"] == 42, "UpdateRect's centring (%d, %d)" % [c["left"], c["top"]])
	c = _model_child({"type": "window", "x": 3, "y": 4, "width": 10, "height": 11,
		"horizontal_align": "right", "vertical_align": "bottom"}, parent)
	_check(c["left"] == 108 and c["top"] == 67, "UpdateRect's right and bottom (%d, %d)" % [c["left"], c["top"]])


func _test_layouts() -> void:
	var golden: Variant = JSON.parse_string(FileAccess.get_file_as_string(GOLDEN))
	_check(typeof(golden) == TYPE_DICTIONARY, "the golden file parses")
	if typeof(golden) != TYPE_DICTIONARY:
		return
	var ui_script: Script = load("res://ui/ui.gd")
	var wnd: Variant = PyModules.find("wndMgr")
	var wm: Object = CWindowManager.Instance()
	var files: Dictionary = golden["files"]
	# CPythonApplication::LoadLocaleData (PythonApplication.cpp:1095, NEW_LOCALE) loads the
	# private shop decorations ShopDecoThinboard reads.
	_check(CPythonPrivateShop.Instance().LoadDecoration("locale/common/shop_deco.txt"), "shop_deco.txt loads")
	_check(privateShop.GetTitleDeco(0)[1] == "d:/ymir work/ui/pattern/myshop/default/p_default", "the first title decoration's path")
	_check(privateShop.GetTitleDeco(9999) == ["", "", ""], "control: no decoration past the end")
	var stats := {"loads": 0, "loaded": 0, "refused": 0, "failed": 0, "elements": 0,
		"skipped": 0, "mismatches": 0, "files": 0, "not_created": 0}
	for path: String in files:
		stats["files"] += 1
		var vpath := path.trim_prefix("client/root/").trim_prefix("client/")
		var sizes: Dictionary = files[path]
		for size: String in sizes:
			var wh := size.split("x")
			var sw := int(wh[0])
			var sh := int(wh[1])
			wnd.SetScreenSize(sw, sh)
			wm.SetResolution(sw, sh)
			var expected: Dictionary = sizes[size]
			_log.take()
			var window: Variant = ui_script.ScriptWindow.new()
			var loader: Variant = ui_script.PythonScriptLoader.new()
			loader.LoadScriptFile(window, vpath)
			var errors := _log.take()
			var load_errors := Array(errors).filter(func(e: String) -> bool:
				return e.contains("UISCRIPT_LOAD_ERROR") or e.contains("Failed to load script file"))
			var script_errors := Array(errors).filter(func(e: String) -> bool: return e.begins_with("SCRIPT "))
			stats["loads"] += 1
			if expected.has("error"):
				# The negative control: CPython refuses this file, and so must the loader.
				stats["refused"] += 1
				_check(not load_errors.is_empty(), "%s %s is refused as CPython refuses it (%s)" % [vpath, size, expected["error"]])
				continue
			if not load_errors.is_empty() or not script_errors.is_empty():
				stats["failed"] += 1
				_check(false, "%s %s loads: %s" % [vpath, size, (load_errors + script_errors).slice(0, 3)])
				continue
			stats["loaded"] += 1
			var mismatches: Array = []
			var g: Dictionary = expected["window"]
			# The root: LoadScriptFile's SetPosition(x, y) and SetSize(width, height), in the
			# layer the window manager sizes to the screen at (0, 0).
			var m := {"pos": true, "left": _int(g["x"]), "top": _int(g["y"]), "kw": true,
				"w": _int(g["width"]), "kh": true, "h": _int(g["height"])}
			_compare(g, window, m, "window", mismatches, stats)
			if not mismatches.is_empty():
				stats["mismatches"] += mismatches.size()
				print("MISMATCH %s %s: %d: %s" % [vpath, size, mismatches.size(), "; ".join(mismatches.slice(0, 6))])
				_check(false, "%s %s: %d rectangles differ" % [vpath, size, mismatches.size()])
	print("layouts: %d files, %d loads, %d loaded, %d refused as CPython refuses them, %d failed; %d elements compared, %d positions not derivable from the dict, %d elements the loader does not create, %d mismatches"
		% [stats["files"], stats["loads"], stats["loaded"], stats["refused"], stats["failed"],
			stats["elements"], stats["skipped"], stats["not_created"], stats["mismatches"]])
	_check(stats["files"] == 146 and stats["loads"] == 292, "146 files at two sizes")
	_check(stats["refused"] == 6, "the three files CPython refuses are refused at both sizes")


func _compare(g: Dictionary, w: Object, m: Dictionary, at: String, out: Array, stats: Dictionary) -> void:
	stats["elements"] += 1
	if m["pos"]:
		var p: Array = w.GetGlobalPosition()
		if int(p[0]) != m["left"] or int(p[1]) != m["top"]:
			out.append("%s at (%d, %d), want (%d, %d)" % [at, p[0], p[1], m["left"], m["top"]])
	else:
		stats["skipped"] += 1
	var width: int = w.GetWidth()
	var height: int = w.GetHeight()
	if m["kw"] and width != m["w"]:
		out.append("%s width %d, want %d" % [at, width, m["w"]])
	if m["kh"] and height != m["h"]:
		out.append("%s height %d, want %d" % [at, height, m["h"]])
	# A size the dict does not give is the loaded window's own for its children's sake: it is
	# not compared, and a child placed by it is not derivable either.
	var children: Array = g.get("children", [])
	if children.is_empty():
		return
	var loaded: Variant = w.get("Children")
	var kept := children.filter(func(c: Dictionary) -> bool: return c.has("x") and c.has("y")).size()
	if typeof(loaded) != TYPE_ARRAY or (loaded as Array).size() != kept:
		out.append("%s has %s children, want %d" % [at, (loaded as Array).size() if loaded is Array else "no", kept])
		return
	var index := 0
	for cg: Dictionary in children:
		# LoadChildren: a child with no name is named NONAME, and one with no type is a window.
		var name: String = cg.get("name", "NONAME")
		var cat := "%s/%s" % [at, name]
		if not (cg.has("x") and cg.has("y")):
			# CheckKeyList(DEFAULT_KEY_LIST) fails: `del parent.Children[Index]`, no window.
			stats["not_created"] += 1
			continue
		var cw: Variant = loaded[index] if index < (loaded as Array).size() else null
		index += 1
		if not (cg.get("type", "window") in LOADER_TYPES):
			# The loader does not know the type: Children[Index] stays an int (a Quirk of the
			# layout file, which names a type this client's loader lacks).
			stats["not_created"] += 1
			if cw is Object:
				out.append("%s of unknown type %s was created" % [cat, cg["type"]])
			else:
				print("NOT CREATED %s (type %s: the loader has no such type)" % [cat, cg["type"]])
			continue
		if not (cw is Object):
			out.append("%s was not created" % cat)
			continue
		if String(cw.GetWindowName()) != name:
			out.append("%s is named %s" % [cat, cw.GetWindowName()])
			continue
		_compare(cg, cw, _model_child(cg, m), cat, out, stats)


# ---------------------------------------------------------------- part 2

func _test_pixels_in_child() -> void:
	if DisplayServer.get_name() != "headless":
		await _test_pixels()
		return
	var out: Array = []
	var args := ["--path", ProjectSettings.globalize_path("res://"), "--script",
			"res://tests/test_uiscript_windows.gd", "--", "--pixels"]
	var code := OS.execute(OS.get_executable_path(), args, out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("ok   ") or line.begins_with("FAIL "):
			print("  [pixels] ", line)
	_check(code == 0 and text.contains("PIXELS: 0 failed"), "pixel checks in a windowed child pass (exit %d)" % code)


## Fraction of pixels in `r` (clipped to the image) that are not the clear colour.
static func _drawn(img: Image, r: Rect2i) -> float:
	var c := r.intersection(Rect2i(0, 0, img.get_width(), img.get_height()))
	if c.size.x <= 0 or c.size.y <= 0:
		return 0.0
	var n := 0
	var total := 0
	for y in range(c.position.y, c.end.y, 2):
		for x in range(c.position.x, c.end.x, 2):
			total += 1
			if img.get_pixel(x, y).a > 0.05:
				n += 1
	return float(n) / float(total)


func _test_pixels() -> void:
	var ui_script: Script = load("res://ui/ui.gd")
	var vp := SubViewport.new()
	vp.size = Vector2i(800, 600)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var canvas := UICanvas.new()
	canvas.size = Vector2(800, 600)
	vp.add_child(canvas)
	await process_frame
	PyModules.find("wndMgr").SetScreenSize(800, 600)
	CWindowManager.Instance().SetResolution(800, 600)
	var window: Variant = ui_script.ScriptWindow.new()
	var loader: Variant = ui_script.PythonScriptLoader.new()
	loader.LoadScriptFile(window, "uiscript/loginwindow.py")
	window.Show()
	var bg: Variant = window.GetChild("Background")
	var btn: Variant = window.GetChild("LoginButton")
	var bg_pos: Array = bg.GetGlobalPosition()
	var btn_pos: Array = btn.GetGlobalPosition()
	var bg_rect := Rect2i(bg_pos[0], bg_pos[1], bg.GetWidth(), bg.GetHeight())
	var btn_rect := Rect2i(btn_pos[0], btn_pos[1], btn.GetWidth(), btn.GetHeight())
	_check(bg_rect.size.x > 0 and bg_rect.size.y > 0, "Background has a size %s" % bg_rect)
	_check(btn_rect.size.x > 0 and btn_rect.size.y > 0, "LoginButton has a size %s" % btn_rect)
	var img := await _frame(vp, canvas)
	_check(img != null, "the viewport has pixels")
	if img == null:
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://").path_join("../.tmp"))
	img.save_png(ProjectSettings.globalize_path("res://").path_join("../.tmp/login_window.png").simplify_path())
	var bg_drawn := _drawn(img, bg_rect)
	var btn_drawn := _drawn(img, btn_rect)
	_check(bg_drawn > 0.95, "the Background's rectangle is drawn (%.3f)" % bg_drawn)
	_check(btn_drawn > 0.2, "the LoginButton's rectangle is drawn (%.3f)" % btn_drawn)
	var outside := _drawn(img, Rect2i(bg_rect.end.x, 0, 800 - bg_rect.end.x, 600)) if bg_rect.end.x < 800 else 0.0
	print("outside the Background: %.3f drawn" % outside)
	# The negative control: the hidden root draws nothing.
	window.Hide()
	img = await _frame(vp, canvas)
	_check(img != null and _drawn(img, bg_rect) == 0.0, "control: hidden, the Background's rectangle is clear")
	_check(img != null and _drawn(img, btn_rect) == 0.0, "control: hidden, the LoginButton's rectangle is clear")
	# Text: loginwindow's buttons carry text (CreateButton), so a TextLine must draw glyphs. On
	# the cleared canvas a lone TextLine's rectangle must hold some drawn pixels, and none once
	# it is hidden.
	var text: Variant = ui_script.TextLine_.new()
	text.SetPosition(20, 20)
	text.SetText("Hello World")
	text.Show()
	var ts: Array = text.GetTextSize()
	var text_rect := Rect2i(18, 18, int(ts[0]) + 4, int(ts[1]) + 4)
	img = await _frame(vp, canvas)
	var text_drawn := _drawn(img, text_rect) if img != null else 0.0
	_check(text_drawn > 0.05, "a TextLine's rectangle %s is drawn (%.3f)" % [text_rect, text_drawn])
	text.Hide()
	img = await _frame(vp, canvas)
	_check(img != null and _drawn(img, text_rect) == 0.0, "control: hidden, the TextLine's rectangle is clear")
	vp.queue_free()


func _frame(vp: SubViewport, canvas: Control) -> Image:
	canvas.queue_redraw()
	for i in 4:
		await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	if img == null or img.is_empty():
		return null
	return img
