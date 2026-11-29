extends SceneTree
## Tests the graphics port: the `grp`, `grpImage` and `grpText` modules and the EterLib classes
## behind them (CGraphicImage, CGraphicSubImage, CGraphicImageInstance, CGraphicText,
## CGraphicTextInstance, CPythonGraphic).
## Run: Godot --headless --path godot_client --script res://tests/test_grp_graphics.gd
##
## The pixel checks draw primitives into a SubViewport and read the pixels back. A headless run
## has the dummy renderer, which draws nothing, so it runs this script again in a child Godot
## with a window (`-- --pixels`) and takes that run's result line.
##
## The scripts are loaded at run time: a `--script` run compiles its own script before the
## autoloads (the VFS the resource manager reads through) exist.

var _failed := 0
var _checks := 0


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, what: String) -> void:
	_checks += 1
	if ok:
		print("ok   ", what)
	else:
		_failed += 1
		printerr("FAIL ", what)


func _run() -> void:
	if OS.get_cmdline_user_args().has("--pixels"):
		await _test_pixels()
		print("PIXELS: %d failed of %d" % [_failed, _checks])
		quit(0 if _failed == 0 and _checks > 0 else 1)
		return
	_test_generate_color()
	_test_sub_image()
	_test_image_instance()
	_test_text()
	_test_spliting()
	_test_pixels_in_child()
	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 and _checks > 0 else 1)


func _cls(name: String) -> Variant:
	for c in ProjectSettings.get_global_class_list():
		if c["class"] == name:
			return load(c["path"])
	return null


# PythonGraphic.cpp GenerateColor: CGraphicBase::GetColor ((BYTE)(255.0f * x) per channel), signed.
func _test_generate_color() -> void:
	var grp: Variant = _cls("grp")
	_check(grp != null, "grp compiles")
	if grp == null:
		return
	_check(grp.GenerateColor(1.0, 1.0, 1.0, 1.0) == -1, "GenerateColor white is 0xffffffff, signed -1")
	_check(grp.GenerateColor(0.0, 0.0, 0.0, 0.0) == 0, "GenerateColor clear is 0")
	_check(grp.GenerateColor(1.0, 0.0, 0.0, 1.0) == -65536, "GenerateColor red is 0xffff0000")
	_check(grp.GenerateColor(0.0, 0.0, 1.0, 0.0) == 0xff, "GenerateColor blue is 0x000000ff")
	# 0.5 * 255 = 127.5, which the (BYTE) cast truncates to 0x7f.
	_check(grp.GenerateColor(0.0, 0.5, 0.0, 0.0) == 0x7f00, "GenerateColor 0.5 green is 0x7f00")
	# Negative control: the unsigned value is not what Python sees.
	_check(grp.GenerateColor(1.0, 1.0, 1.0, 1.0) != 0xffffffff, "GenerateColor is not unsigned")


# A .sub names a region of its parent texture (version 1.0: search path + image name).
func _test_sub_image() -> void:
	var rm: Variant = _cls("CResourceManager").Instance()
	var path := "d:/ymir work/ui/public/close_button_01.sub"
	var sub: Variant = rm.GetResourcePointer(path)
	_check(sub != null and sub.IsType(_cls("CGraphicSubImage").Type()), "close_button_01.sub is a CGraphicSubImage")
	if sub == null:
		return
	# Negative control: GetResourcePointer does not load (CResource loads on its first reference).
	_check(sub.IsEmpty(), "an unreferenced sub image is not loaded yet")
	sub.AddReference()
	_check(not sub.IsEmpty(), "the referenced sub image loaded its parent")
	_check(sub.IsType(_cls("CGraphicImage").Type()), "a sub image is an image")
	# The file: image "Public.dds", left 25 top 425 right 40 bottom 440.
	_check(sub.GetRectReference() == Rect2i(25, 425, 15, 15), "rect is 25,425 to 40,440: %s" % sub.GetRectReference())
	_check(sub.GetWidth() == 15 and sub.GetHeight() == 15, "the sub image is 15 x 15")
	var parent: Variant = rm.GetResourcePointer("d:/ymir work/ui/public.dds")
	sub.Release()
	_check(parent != null and sub.GetTexturePointer() != null, "the parent texture is loaded")
	if parent != null:
		var tex: Variant = sub.GetTexturePointer()
		_check(tex.GetWidth() == 256 and tex.GetHeight() == 512, "its texture is public.dds, 256 x 512")
		_check(tex.GetD3DTexture() == parent.GetTexturePointer().GetD3DTexture(), "the sub image shares the parent's texture")
	# Negative control: a missing file is no image.
	var missing: Variant = rm.GetResourcePointer("d:/ymir work/ui/public/no_such_file.sub")
	_check(missing == null or missing.IsEmpty(), "a missing .sub is empty")


func _test_image_instance() -> void:
	var grpImage: Variant = _cls("grpImage")
	_check(grpImage != null, "grpImage compiles")
	if grpImage == null:
		return
	var h: Variant = grpImage.Generate("d:/ymir work/ui/public.dds")
	_check(h != null and not (h is int), "Generate returns an instance")
	if h == null or h is int:
		return
	_check(grpImage.GetWidth(h) == 256 and grpImage.GetHeight(h) == 512, "the instance is the converted texture's 256 x 512")
	grpImage.SetFileName(h, "d:/ymir work/ui/public/close_button_01.sub")
	_check(grpImage.GetWidth(h) == 15 and grpImage.GetHeight(h) == 15, "SetFileName to the .sub gives 15 x 15")
	_check(grpImage.Generate("") == 0, "Generate of an empty name is 0")
	var e: Variant = grpImage.GenerateExpanded("d:/ymir work/ui/public/close_button_01.sub")
	_check(e != null and e.IsType(_cls("CGraphicExpandedImageInstance").Type()), "GenerateExpanded gives an expanded instance")
	# Negative control: a plain instance is not an expanded one, so SetScale refuses it.
	_check(not h.IsType(_cls("CGraphicExpandedImageInstance").Type()), "a plain instance is not expanded")
	grpImage.Delete(h)
	if e != null:
		grpImage.DeleteExpanded(e)


# Tahoma at lfHeight 12 is ppem 10; the hinted advances are Tahoma's own hdmx row for ppem 10
# (H 7, e 5, l 2, o 6, space 3, W 10, r 4, d 6), read from the font file, and the cell is tmHeight 12.
func _test_text() -> void:
	var grpText: Variant = _cls("grpText")
	_check(grpText != null, "grpText compiles")
	if grpText == null:
		return
	var t: Variant = grpText.Generate()
	grpText.SetFontName(t, "Tahoma:12")
	grpText.SetText(t, "Hello")
	grpText.Update(t)
	var size: Array = grpText.GetSize(t)
	_check(size == [22, 12], "Hello in Tahoma:12 is 22 x 12: %s" % [size])
	grpText.SetText(t, "Hello World")
	grpText.Update(t)
	size = grpText.GetSize(t)
	_check(size[0] == 22 + 3 + 10 + 6 + 4 + 2 + 6, "Hello World is 53 wide: %s" % [size])
	grpText.SetText(t, "|cffff0000Hello|r")
	grpText.Update(t)
	size = grpText.GetSize(t)
	_check(size == [22, 12], "a colour tag is stripped: %s" % [size])
	_check(grpText.GetText(t) == "|cffff0000Hello|r", "GetText returns the tagged text")
	# Negative control: the tag's characters, drawn, would be wider.
	grpText.SetText(t, "cffff0000Hello")
	grpText.Update(t)
	_check(grpText.GetSize(t)[0] > 22, "the same characters untagged are wider")
	_check(grpText.PixelPositionToCharacterPosition(t, 0) == 0, "pixel 0 is character 0")
	grpText.Destroy(t)
	# CGraphicText "face:size.fnt"
	var f: Variant = _cls("CResourceManager").Instance().GetResourcePointer("Tahoma:12.fnt")
	_check(f != null and not f.IsEmpty(), "Tahoma:12.fnt loads")


func _test_spliting() -> void:
	var grpText: Variant = _cls("grpText")
	if grpText == null:
		return
	_check(grpText.GetSplitingTextLineCount("abcdef|gh", 4) == 3, "abcdef|gh at 4 is three lines")
	_check(grpText.GetSplitingTextLine("abcdef|gh", 4, 1) == "ef", "line 1 is ef")
	_check(grpText.GetSplitingTextLine("abcdef|gh", 4, 2) == "gh", "line 2 is gh")
	# An accented letter is one character in code page 1252 (the original stepped two bytes).
	_check(grpText.GetSplitingTextLine("\u00e9ab", 2, 0) == "\u00e9a", "an accented letter is one character")


func _test_pixels_in_child() -> void:
	if DisplayServer.get_name() != "headless":
		await _test_pixels()
		return
	var out: Array = []
	var args := ["--path", ProjectSettings.globalize_path("res://"), "--script",
			"res://tests/test_grp_graphics.gd", "--", "--pixels"]
	var code := OS.execute(OS.get_executable_path(), args, out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("ok   ") or line.begins_with("FAIL "):
			print("  [pixels] ", line)
	_check(code == 0 and text.contains("PIXELS: 0 failed"), "pixel checks in a windowed child pass (exit %d)" % code)



# The contract of c_python_graphic.gd: BeginUIRender, SetInterfaceRenderState, draw, EndUIRender.
func _test_pixels() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(64, 64)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var node := Node2D.new()
	vp.add_child(node)
	root.add_child(vp)
	var g: Variant = _cls("CPythonGraphic").Instance()
	node.draw.connect(func() -> void:
		g.BeginUIRender(node)
		g.SetInterfaceRenderState()
		g.SetDiffuseColor(1.0, 0.0, 0.0, 1.0)
		g.RenderBar2d(10, 10, 30, 30)
		g.SetDiffuseColor(0.0, 1.0, 0.0, 1.0)
		g.RenderBox2d(5, 40, 25, 60)
		g.EndUIRender())
	node.queue_redraw()
	for i in 4:
		await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	_check(img != null and not img.is_empty(), "the viewport has pixels")
	if img == null or img.is_empty():
		return
	var red := img.get_pixel(20, 20)
	_check(red.r > 0.9 and red.g < 0.1 and red.a > 0.9, "inside RenderBar2d is red: %s" % red)
	_check(img.get_pixel(40, 20).a < 0.1, "right of the bar is clear")
	_check(img.get_pixel(5, 3).a < 0.1, "above the bar is clear")
	var edge := img.get_pixel(5, 50)
	_check(edge.g > 0.9 and edge.r < 0.1, "RenderBox2d's left edge is green: %s" % edge)
	_check(img.get_pixel(15, 50).a < 0.1, "inside RenderBox2d is clear")
	var top := img.get_pixel(15, 40)
	_check(top.g > 0.9, "RenderBox2d's top edge is green: %s" % top)
	vp.queue_free()
