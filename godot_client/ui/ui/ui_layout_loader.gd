# Pure GDScript UI layout loader (ADR-0011; replaces PythonScriptLoader, ui.py:8338).
# Loads compiled GDScript layout builders from `UILayouts` (`res://ui/layouts/`) with zero
# runtime `.py` parsing or Python execution.
extends RefCounted

const BODY_KEY_LIST = ["x", "y", "width", "height"] # ui.py:8340
const DEFAULT_KEY_LIST = ["type", "x", "y"] # ui.py:8344
const WINDOW_KEY_LIST = ["width", "height"] # ui.py:8345
const IMAGE_KEY_LIST = ["image"] # ui.py:8346
const EXPANDED_IMAGE_KEY_LIST = ["image"] # ui.py:8347
const ANI_IMAGE_KEY_LIST = ["images"] # ui.py:8348
const SLOT_KEY_LIST = ["width", "height", "slot"] # ui.py:8349
const CANDIDATE_LIST_KEY_LIST = ["item_step", "item_xsize", "item_ysize"] # ui.py:8350
const GRID_TABLE_KEY_LIST = ["start_index", "x_count", "y_count", "x_step", "y_step"] # ui.py:8351
const EDIT_LINE_KEY_LIST = ["width", "height", "input_limit"] # ui.py:8352
const COMBO_BOX_KEY_LIST = ["width", "height", "item"] # ui.py:8353
const TITLE_BAR_KEY_LIST = ["width"] # ui.py:8354
const HORIZONTAL_BAR_KEY_LIST = ["width"] # ui.py:8355
const BOARD_KEY_LIST = ["width", "height"] # ui.py:8356
const BOARD_WITH_TITLEBAR_KEY_LIST = ["width", "height", "title"] # ui.py:8357
const BOX_KEY_LIST = ["width", "height"] # ui.py:8358
const BAR_KEY_LIST = ["width", "height"] # ui.py:8359
const LINE_KEY_LIST = ["width", "height"] # ui.py:8360
const SLOTBAR_KEY_LIST = ["width", "height"] # ui.py:8361
const GAUGE_KEY_LIST = ["width", "color"] # ui.py:8362
const SCROLLBAR_KEY_LIST = ["size"] # ui.py:8363
const LIST_BOX_KEY_LIST = ["width", "height"] # ui.py:8364
const MODERN_SCROLLBAR_KEY_LIST = ["size"] # ui.py:8365
const SUB_TITLE_BAR_KEY_LIST = ["width"] # ui.py:8368
const LIST_BAR_KEY_LIST = ["width"] # ui.py:8369

var ScriptDictionary: Dictionary = {}
var InsertFunction: Variant = 0


# ui.py:8371 __init__
func _init():
	self.Clear()


# ui.py:8374 Clear
func Clear():
	self.ScriptDictionary = {
		"SCREEN_WIDTH": wndMgr.GetScreenWidth(),
		"SCREEN_HEIGHT": wndMgr.GetScreenHeight(),
	}
	self.InsertFunction = 0


# Load directly from an in-memory GDScript layout Dictionary (replaces LoadScriptData exec).
func LoadLayoutDict(window, Body: Dictionary):
	var w
	var h
	self.Clear()
	self.ScriptDictionary["window"] = Body
	self.CheckKeyList("window", Body, self.BODY_KEY_LIST)
	window.ClearDictionary()
	self.InsertFunction = window.InsertChild
	window.SetPosition(int(Body["x"]), int(Body["y"]))
	if localeInfo.IsARABIC():
		w = wndMgr.GetScreenWidth()
		h = wndMgr.GetScreenHeight()
		if Body.has("width"):
			w = int(Body["width"])
		if Body.has("height"):
			h = int(Body["height"])
		window.SetSize(w, h)
	else:
		window.SetSize(int(Body["width"]), int(Body["height"]))
		if Body.has("style"):
			for StyleList in Body["style"]:
				window.AddFlag(StyleList)
	self.LoadChildren(window, Body)


# ui.py:8409 LoadScriptFile (ADR-0011: resolves compiled GDScript layout from UILayouts)
func LoadScriptFile(window, FileName):
	var Body
	var w
	var h
	self.Clear()
	print("===== Load Script File : %s" % [FileName])
	var sw: int = int(self.ScriptDictionary["SCREEN_WIDTH"])
	var sh: int = int(self.ScriptDictionary["SCREEN_HEIGHT"])
	self.ScriptDictionary["PLAYER_NAME_MAX_LEN"] = chr.PLAYER_NAME_MAX_LEN
	self.ScriptDictionary["DRAGON_SOUL_EQUIPMENT_SLOT_START"] = player.DRAGON_SOUL_EQUIPMENT_SLOT_START
	self.ScriptDictionary["LOCALE_PATH"] = app.GetLocalePath()
	if not UILayouts.has_layout(String(FileName)):
		dbg.TraceError("UISCRIPT_LOAD_ERROR: Layout not registered: '%s' [filename %s]" % [FileName, FileName])
		dbg.TraceError("Failed to load script file : %s" % [FileName])
		return null
	Body = UILayouts.build(
		String(FileName),
		sw,
		sh,
		int(self.ScriptDictionary["PLAYER_NAME_MAX_LEN"]),
		int(self.ScriptDictionary["DRAGON_SOUL_EQUIPMENT_SLOT_START"]),
		String(self.ScriptDictionary["LOCALE_PATH"])
	)
	if Body.is_empty():
		dbg.TraceError("Failed to load script file : %s" % [FileName])
		return null
	self.ScriptDictionary["window"] = Body
	self.CheckKeyList("window", Body, self.BODY_KEY_LIST)
	window.ClearDictionary()
	self.InsertFunction = window.InsertChild
	window.SetPosition(int(Body["x"]), int(Body["y"]))
	if localeInfo.IsARABIC():
		w = wndMgr.GetScreenWidth()
		h = wndMgr.GetScreenHeight()
		if Body.has("width"):
			w = int(Body["width"])
		if Body.has("height"):
			h = int(Body["height"])
		window.SetSize(w, h)
	else:
		window.SetSize(int(Body["width"]), int(Body["height"]))
		if true == Body.has("style"):
			for StyleList in Body["style"]:
				window.AddFlag(StyleList)
	self.LoadChildren(window, Body)


# ui.py:8510 LoadChildren
func LoadChildren(parent, dicChildren):
	var style
	var Index
	var ChildrenList
	var ElementValue
	var Name
	var Type
	if localeInfo.IsARABIC():
		parent.AddFlag("rtl")
	if (true == dicChildren.has("style")):
		for _i1 in dicChildren["style"]:
			style = _i1
			parent.AddFlag(style)
	if (false == dicChildren.has("children")):
		return false
	Index = 0
	ChildrenList = dicChildren["children"]
	parent.Children = range(len(ChildrenList))
	for _i2 in ChildrenList:
		ElementValue = _i2
		if not ElementValue.has("name"):
			ElementValue["name"] = "NONAME"
		Name = ElementValue["name"]
		if not ElementValue.has("type"):
			ElementValue["type"] = "window"
		Type = ElementValue["type"]
		if (UiUtil.eq(false, self.CheckKeyList(Name, ElementValue, self.DEFAULT_KEY_LIST))):
			UiUtil.delitem(parent.Children, Index)
			continue
		if (UiUtil.eq(Type, "window")):
			parent.Children[Index] = ui.ScriptWindow.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementWindow(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "button")):
			parent.Children[Index] = ui.Button_.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementButton(parent.Children[Index], ElementValue, parent)
		elif app.ENABLE_MULTIFARM_BLOCK and (UiUtil.eq(Type, "sibtitlebar")):
			parent.Children[Index] = ui.SibTitleBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementTitleBar(parent.Children[Index], ElementValue, parent)
		elif app.ENABLE_MULTIFARM_BLOCK and (UiUtil.eq(Type, "sibbar")):
			parent.Children[Index] = ui.SibBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementHorizontalBar(parent.Children[Index], ElementValue, parent)
		elif app.ENABLE_MULTIFARM_BLOCK and (UiUtil.eq(Type, "sibboard")):
			parent.Children[Index] = ui.SibBoard.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementBoard(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "radio_button")):
			parent.Children[Index] = ui.RadioButton.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementButton(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "toggle_button")):
			parent.Children[Index] = ui.ToggleButton.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementButton(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "mark")):
			parent.Children[Index] = ui.MarkBox.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementMark(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "image_f")):
			parent.Children[Index] = ui.ImageBoxF.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementImage(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "image")):
			parent.Children[Index] = ui.ImageBox.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementImage(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "expanded_image")):
			parent.Children[Index] = ui.ExpandedImageBox.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementExpandedImage(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "ani_image")):
			parent.Children[Index] = ui.AniImageBox.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementAniImage(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "slot")):
			parent.Children[Index] = ui.SlotWindow.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementSlot(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "candidate_list")):
			parent.Children[Index] = ui.CandidateListBox.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementCandidateList(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "grid_table")):
			parent.Children[Index] = ui.GridSlotWindow.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementGridTable(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "text")):
			parent.Children[Index] = ui.TextLine_.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementText(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "multi_text")):
			parent.Children[Index] = ui.MultiTextLine.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementMultiText(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "editline")):
			parent.Children[Index] = ui.EditLine.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementEditLine(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "titlebar")):
			parent.Children[Index] = ui.TitleBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementTitleBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "horizontalbar")):
			parent.Children[Index] = ui.HorizontalBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementHorizontalBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "board")):
			parent.Children[Index] = ui.Board.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementBoard(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "invisibleboard")):
			parent.Children[Index] = ui.InvisibleBoard.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementBoard(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "board_with_titlebar")):
			parent.Children[Index] = ui.BoardWithTitleBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementBoardWithTitleBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "border_a")):
			parent.Children[Index] = ui.BorderA.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementBorderA(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "boxed_board")):
			parent.Children[Index] = ui.BoxedBoard.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementThinBoard(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "thinboard")):
			parent.Children[Index] = ui.ThinBoard.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementThinBoard(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "thinboard_gold")):
			parent.Children[Index] = ui.ThinBoardGold.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementThinBoardGold(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "thinboard_circle")):
			parent.Children[Index] = ui.ThinBoardCircle.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementThinBoardCircle(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "thinboard_new")):
			parent.Children[Index] = ui.ThinBoardNew.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementThinBoard(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "middleboard")):
			parent.Children[Index] = ui.MiddleBoard.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementMiddleBoard(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "box")):
			parent.Children[Index] = ui.Box.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementBox(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "bar")):
			parent.Children[Index] = ui.Bar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "line")):
			parent.Children[Index] = ui.Line.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementLine(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "slotbar")):
			parent.Children[Index] = ui.SlotBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementSlotBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "gauge")):
			parent.Children[Index] = ui.Gauge.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementGauge(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "scrollbar")):
			parent.Children[Index] = ui.ScrollBar_.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementScrollBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "scrollbar_new")):
			parent.Children[Index] = ui.ScrollBarNew23.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementScrollBarNew23(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "scrollbar2")):
			parent.Children[Index] = ui.ScrollBar2.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementScrollBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "thin_scrollbar")):
			parent.Children[Index] = ui.ThinScrollBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementScrollBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "small_thin_scrollbar")):
			parent.Children[Index] = ui.SmallThinScrollBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementScrollBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "sliderbar")):
			parent.Children[Index] = ui.SliderBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementSliderBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "listbox")):
			parent.Children[Index] = ui.ListBox.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementListBox(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "combobox")):
			parent.Children[Index] = ui.ComboBox.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementComboBox(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "modern_scrollbar")):
			parent.Children[Index] = ui.ModernScrollBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementModernScrollBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "listbox2")):
			parent.Children[Index] = ui.ListBox2.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementListBox2(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "listboxex")):
			parent.Children[Index] = ui.ListBoxEx.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementListBoxEx(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "listbox_new")):
			parent.Children[Index] = ui.ListBoxNew.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementListBox(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "subtitlebar")) and app.ENABLE_QUEST_RENEWAL:
			parent.Children[Index] = ui.SubTitleBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementSubTitleBar(parent.Children[Index], ElementValue, parent)
		elif (UiUtil.eq(Type, "listbar")) and app.ENABLE_QUEST_RENEWAL:
			parent.Children[Index] = ui.ListBar.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementListBar(parent.Children[Index], ElementValue, parent)
		elif app.ENABLE_PREMIUM_PRIVATE_SHOP and (UiUtil.eq(Type, "thinboard_deco")):
			parent.Children[Index] = ui.ShopDecoThinboard.new()
			parent.Children[Index].SetParent(parent)
			self.LoadElementThinBoard(parent.Children[Index], ElementValue, parent)
		else:
			Index += 1
			continue
		parent.Children[Index].SetWindowName(Name)
		if (not UiUtil.eq(0, self.InsertFunction)):
			self.InsertFunction.call(Name, parent.Children[Index])
		self.LoadChildren(parent.Children[Index], ElementValue)
		Index += 1


# ui.py:8828 CheckKeyList
func CheckKeyList(name, value, key_list):
	var DataKey
	for _i1 in key_list:
		DataKey = _i1
		if (false == value.has(DataKey)):
			print("Failed to find data key", " ", ((("[" + name) + "/") + DataKey) + "]")
			return false
	return true


# ui.py:8837 LoadDefaultData
func LoadDefaultData(window, value, parentWindow):
	var loc_x
	var loc_y
	loc_x = int(value["x"])
	loc_y = int(value["y"])
	if value.has("vertical_align"):
		if (UiUtil.eq("center", value["vertical_align"])):
			window.SetWindowVerticalAlignCenter()
		elif (UiUtil.eq("bottom", value["vertical_align"])):
			window.SetWindowVerticalAlignBottom()
	if parentWindow.IsRTL():
		loc_x = int(value["x"]) + window.GetWidth()
		if value.has("horizontal_align"):
			if (UiUtil.eq("center", value["horizontal_align"])):
				window.SetWindowHorizontalAlignCenter()
				loc_x = -int(value["x"])
			elif (UiUtil.eq("right", value["horizontal_align"])):
				window.SetWindowHorizontalAlignLeft()
				loc_x = int(value["x"]) - window.GetWidth()
		else:
			window.SetWindowHorizontalAlignRight()
		if value.has("all_align"):
			window.SetWindowVerticalAlignCenter()
			window.SetWindowHorizontalAlignCenter()
			loc_x = -int(value["x"])
	elif value.has("horizontal_align"):
		if (UiUtil.eq("center", value["horizontal_align"])):
			window.SetWindowHorizontalAlignCenter()
		elif (UiUtil.eq("right", value["horizontal_align"])):
			window.SetWindowHorizontalAlignRight()
	window.SetPosition(loc_x, loc_y)
	window.Show()


# ui.py:8874 LoadElementWindow
func LoadElementWindow(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.WINDOW_KEY_LIST))):
		return false
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:8886 LoadElementModernScrollBar
func LoadElementModernScrollBar(window, value, parentWindow):
	if not self.CheckKeyList(value["name"], value, self.MODERN_SCROLLBAR_KEY_LIST):
		return false
	window.SetScrollBarSize(value["size"])
	if value.has("content_height"):
		window.SetContentHeight(value["content_height"])
	if value.has("width"):
		window.SetWidth(value["width"])
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:8903 LoadElementButton
func LoadElementButton(window, value, parentWindow):
	if value.has("width") and value.has("height"):
		window.SetSize(int(value["width"]), int(value["height"]))
	if (true == value.has("default_image")):
		window.SetUpVisual(value["default_image"])
	if (true == value.has("over_image")):
		window.SetOverVisual(value["over_image"])
	if (true == value.has("down_image")):
		window.SetDownVisual(value["down_image"])
	if (true == value.has("disable_image")):
		window.SetDisableVisual(value["disable_image"])
	if (true == value.has("text")):
		if (true == value.has("text_height")):
			window.SetText(value["text"], value["text_height"])
		else:
			window.SetText(value["text"])
		if (true == value.has("text_x")) and (true == value.has("text_y")):
			window.SetTextPosition(value["text_x"], value["text_y"])
		if value.has("text_color"):
			window.SetTextColor(value["text_color"])
	if (true == value.has("tooltip_text")):
		if (true == value.has("tooltip_x")) and (true == value.has("tooltip_y")):
			window.SetToolTipText(value["tooltip_text"], int(value["tooltip_x"]), int(value["tooltip_y"]))
		else:
			window.SetToolTipText(value["tooltip_text"])
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:8942 LoadElementMark
func LoadElementMark(window, value, parentWindow):
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:8952 LoadElementImage
func LoadElementImage(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.IMAGE_KEY_LIST))):
		return false
	window.LoadImage(value["image"])
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:8963 LoadElementAniImage
func LoadElementAniImage(window, value, parentWindow):
	var image
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.ANI_IMAGE_KEY_LIST))):
		return false
	if (true == value.has("delay")):
		window.SetDelay(value["delay"])
	for _i1 in value["images"]:
		image = _i1
		window.AppendImage(image)
	if value.has("width") and value.has("height"):
		window.SetSize(value["width"], value["height"])
	if (true == value.has("x_scale")) and (true == value.has("y_scale")):
		window.SetScale(float(value["x_scale"]), float(value["y_scale"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:8985 LoadElementExpandedImage
func LoadElementExpandedImage(window, value, parentWindow):
	var RenderingRect
	var mode
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.EXPANDED_IMAGE_KEY_LIST))):
		return false
	window.LoadImage(value["image"])
	if (true == value.has("x_origin")) and (true == value.has("y_origin")):
		window.SetOrigin(float(value["x_origin"]), float(value["y_origin"]))
	if (true == value.has("x_scale")) and (true == value.has("y_scale")):
		window.SetScale(float(value["x_scale"]), float(value["y_scale"]))
	if (true == value.has("rect")):
		RenderingRect = value["rect"]
		window.SetRenderingRect(RenderingRect[0], RenderingRect[1], RenderingRect[2], RenderingRect[3])
	if (true == value.has("mode")):
		mode = value["mode"]
		if (UiUtil.eq("MODULATE", mode)):
			window.SetRenderingMode(wndMgr.RENDERING_MODE_MODULATE)
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9012 LoadElementSlot
func LoadElementSlot(window, value, parentWindow):
	var global_x
	var global_y
	var global_width
	var global_height
	var r
	var g
	var b
	var a
	var SLOT_ONE_KEY_LIST
	var slot
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.SLOT_KEY_LIST))):
		return false
	global_x = int(value["x"])
	global_y = int(value["y"])
	global_width = int(value["width"])
	global_height = int(value["height"])
	window.SetPosition(global_x, global_y)
	window.SetSize(global_width, global_height)
	window.Show()
	r = 1.0
	g = 1.0
	b = 1.0
	a = 1.0
	if (true == value.has("image_r")) and (true == value.has("image_g")) and (true == value.has("image_b")) and (true == value.has("image_a")):
		r = float(value["image_r"])
		g = float(value["image_g"])
		b = float(value["image_b"])
		a = float(value["image_a"])
	SLOT_ONE_KEY_LIST = ["index", "x", "y", "width", "height"]
	for _i1 in value["slot"]:
		slot = _i1
		if (UiUtil.eq(true, self.CheckKeyList(value["name"] + " - one", slot, SLOT_ONE_KEY_LIST))):
			wndMgr.AppendSlot(window.hWnd, int(slot["index"]), int(slot["x"]), int(slot["y"]), int(slot["width"]), int(slot["height"]))
	if (true == value.has("image")):
		wndMgr.SetSlotBaseImage(window.hWnd, value["image"], r, g, b, a)
	return true


# ui.py:9058 LoadElementCandidateList
func LoadElementCandidateList(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.CANDIDATE_LIST_KEY_LIST))):
		return false
	window.SetPosition(int(value["x"]), int(value["y"]))
	window.SetItemSize(int(value["item_xsize"]), int(value["item_ysize"]))
	window.SetItemStep(int(value["item_step"]))
	window.Show()
	return true


# ui.py:9070 LoadElementGridTable
func LoadElementGridTable(window, value, parentWindow):
	var xBlank
	var yBlank
	var r
	var g
	var b
	var a
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.GRID_TABLE_KEY_LIST))):
		return false
	xBlank = 0
	yBlank = 0
	if (true == value.has("x_blank")):
		xBlank = int(value["x_blank"])
	if (true == value.has("y_blank")):
		yBlank = int(value["y_blank"])
	if localeInfo.IsARABIC():
		pass
	else:
		window.SetPosition(int(value["x"]), int(value["y"]))
	window.ArrangeSlot(int(value["start_index"]), int(value["x_count"]), int(value["y_count"]), int(value["x_step"]), int(value["y_step"]), xBlank, yBlank)
	if (true == value.has("image")):
		r = 1.0
		g = 1.0
		b = 1.0
		a = 1.0
		if (true == value.has("image_r")) and (true == value.has("image_g")) and (true == value.has("image_b")) and (true == value.has("image_a")):
			r = float(value["image_r"])
			g = float(value["image_g"])
			b = float(value["image_b"])
			a = float(value["image_a"])
		wndMgr.SetSlotBaseImage(window.hWnd, value["image"], r, g, b, a)
	if (true == value.has("style")):
		if (UiUtil.eq("select", value["style"])):
			wndMgr.SetSlotStyle(window.hWnd, wndMgr.SLOT_STYLE_SELECT)
	if localeInfo.IsARABIC():
		self.LoadDefaultData(window, value, parentWindow)
	else:
		window.Show()
	return true


# ui.py:9120 LoadElementText
func LoadElementText(window, value, parentWindow):
	var fontSize
	var fontName
	if value.has("fontsize"):
		fontSize = value["fontsize"]
		if (UiUtil.eq("LARGE", fontSize)):
			window.SetFontName(localeInfo.Get("UI_DEF_FONT_LARGE"))
	elif value.has("fontname"):
		fontName = value["fontname"]
		window.SetFontName(fontName)
	if value.has("text_horizontal_align"):
		if (UiUtil.eq("left", value["text_horizontal_align"])):
			window.SetHorizontalAlignLeft()
		elif (UiUtil.eq("center", value["text_horizontal_align"])):
			window.SetHorizontalAlignCenter()
		elif (UiUtil.eq("right", value["text_horizontal_align"])):
			window.SetHorizontalAlignRight()
	if value.has("text_vertical_align"):
		if (UiUtil.eq("top", value["text_vertical_align"])):
			window.SetVerticalAlignTop()
		elif (UiUtil.eq("center", value["text_vertical_align"])):
			window.SetVerticalAlignCenter()
		elif (UiUtil.eq("bottom", value["text_vertical_align"])):
			window.SetVerticalAlignBottom()
	if value.has("all_align"):
		window.SetHorizontalAlignCenter()
		window.SetVerticalAlignCenter()
		window.SetWindowHorizontalAlignCenter()
		window.SetWindowVerticalAlignCenter()
	if value.has("r") and value.has("g") and value.has("b"):
		window.SetFontColor(float(value["r"]), float(value["g"]), float(value["b"]))
	elif value.has("color"):
		window.SetPackedFontColor(value["color"])
	else:
		window.SetFontColor(0.8549, 0.8549, 0.8549)
	if value.has("outline"):
		if value["outline"]:
			window.SetOutline()
	if (true == value.has("text")):
		window.SetText(value["text"])
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9171 LoadElementMultiText
func LoadElementMultiText(window, value, parentWindow):
	if (true == value.has("width")):
		window.SetWidth(int(value.get("width", 0)))
	if (true == value.has("text_horizontal_align")):
		if (UiUtil.eq(value["text_horizontal_align"], "center")):
			window.SetTextHorizontalAlignCenter()
	if (true == value.has("text")):
		window.SetText(value["text"])
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9190 LoadElementEditLine
func LoadElementEditLine(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.EDIT_LINE_KEY_LIST))):
		return false
	if value.has("secret_flag"):
		window.SetSecret(value["secret_flag"])
	if value.has("with_codepage"):
		if value["with_codepage"]:
			window.bCodePage = true
	if value.has("only_number"):
		if value["only_number"]:
			window.SetNumberMode()
	if value.has("enable_codepage"):
		window.SetIMEFlag(value["enable_codepage"])
	if value.has("enable_ime"):
		window.SetIMEFlag(value["enable_ime"])
	if value.has("limit_width"):
		window.SetLimitWidth(value["limit_width"])
	if value.has("multi_line"):
		if value["multi_line"]:
			window.SetMultiLine()
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		if value.has("only_currency"):
			if value["only_currency"]:
				window.SetCurrencyMode()
	window.SetMax(int(value["input_limit"]))
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadElementText(window, value, parentWindow)
	return true


# ui.py:9225 LoadElementTitleBar
func LoadElementTitleBar(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.TITLE_BAR_KEY_LIST))):
		return false
	window.MakeTitleBar(int(value["width"]), value.get("color", "red"))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9236 LoadElementHorizontalBar
func LoadElementHorizontalBar(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.HORIZONTAL_BAR_KEY_LIST))):
		return false
	window.Create(int(value["width"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9247 LoadElementBoard
func LoadElementBoard(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.BOARD_KEY_LIST))):
		return false
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9258 LoadElementBoardWithTitleBar
func LoadElementBoardWithTitleBar(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.BOARD_WITH_TITLEBAR_KEY_LIST))):
		return false
	window.SetSize(int(value["width"]), int(value["height"]))
	window.SetTitleName(value["title"])
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9270 LoadElementBorderA
func LoadElementBorderA(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.BOARD_KEY_LIST))):
		return false
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9308 LoadElementThinBoardCircle
func LoadElementThinBoardCircle(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.BOARD_KEY_LIST))):
		return false
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9289 LoadElementThinBoard
func LoadElementThinBoard(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.BOARD_KEY_LIST))):
		return false
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9300 LoadElementThinBoardGold
func LoadElementThinBoardGold(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.BOARD_KEY_LIST))):
		return false
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9317 LoadElementMiddleBoard
func LoadElementMiddleBoard(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.BOARD_KEY_LIST))):
		return false
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9329 LoadElementSubTitleBar (app.ENABLE_QUEST_RENEWAL)
func LoadElementSubTitleBar(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.SUB_TITLE_BAR_KEY_LIST))):
		return false
	window.MakeSubTitleBar(int(value["width"]), value.get("color", "red"))
	self.LoadElementButton(window, value, parentWindow)
	window.Show()
	return true


# ui.py:9339 LoadElementListBar (app.ENABLE_QUEST_RENEWAL)
func LoadElementListBar(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.LIST_BAR_KEY_LIST))):
		return false
	window.MakeListBar(int(value["width"]), value.get("color", "red"))
	self.LoadElementButton(window, value, parentWindow)
	return true


# ui.py:9349 LoadElementBox
func LoadElementBox(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.BOX_KEY_LIST))):
		return false
	if (true == value.has("color")):
		window.SetColor(value["color"])
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9363 LoadElementBar
func LoadElementBar(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.BAR_KEY_LIST))):
		return false
	if (true == value.has("color")):
		window.SetColor(value["color"])
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9377 LoadElementLine
func LoadElementLine(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.LINE_KEY_LIST))):
		return false
	if (true == value.has("color")):
		window.SetColor(value["color"])
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9391 LoadElementSlotBar
func LoadElementSlotBar(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.SLOTBAR_KEY_LIST))):
		return false
	window.SetSize(int(value["width"]), int(value["height"]))
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9402 LoadElementGauge
func LoadElementGauge(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.GAUGE_KEY_LIST))):
		return false
	window.MakeGauge(value["width"], value["color"])
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9412 LoadElementScrollBarNew23
func LoadElementScrollBarNew23(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.SCROLLBAR_KEY_LIST))):
		return false
	window.SetScrollBarSize(value["size"])
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9423 LoadElementScrollBar
func LoadElementScrollBar(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.SCROLLBAR_KEY_LIST))):
		return false
	window.SetScrollBarSize(value["size"])
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9434 LoadElementSliderBar
func LoadElementSliderBar(window, value, parentWindow):
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9441 LoadElementListBox
func LoadElementListBox(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.LIST_BOX_KEY_LIST))):
		return false
	if value.has("item_align"):
		window.SetTextCenterAlign(value["item_align"])
	window.SetSize(value["width"], value["height"])
	self.LoadDefaultData(window, value, parentWindow)
	return true


# ui.py:9454 LoadElementComboBox
func LoadElementComboBox(window, value, parentWindow):
	var c
	var cbitem
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.COMBO_BOX_KEY_LIST))):
		return false
	window.SetSize(value["width"], value["height"])
	self.LoadDefaultData(window, value, parentWindow)
	if value.has("default_text"):
		window.textLine.SetText(value["default_text"])
	c = 0
	for _i1 in value["item"]:
		cbitem = _i1
		window.InsertItem(c, cbitem)
		c += 1


# ui.py:9471 LoadElementListBox2
func LoadElementListBox2(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.LIST_BOX_KEY_LIST))):
		return false
	window.SetRowCount(value.get("row_count", 10))
	window.SetSize(value["width"], value["height"])
	self.LoadDefaultData(window, value, parentWindow)
	if value.has("item_align"):
		window.SetTextCenterAlign(value["item_align"])
	return true


# ui.py:9484 LoadElementListBoxEx
func LoadElementListBoxEx(window, value, parentWindow):
	if (UiUtil.eq(false, self.CheckKeyList(value["name"], value, self.LIST_BOX_KEY_LIST))):
		return false
	window.SetSize(value["width"], value["height"])
	self.LoadDefaultData(window, value, parentWindow)
	if value.has("itemsize_x") and value.has("itemsize_y"):
		window.SetItemSize(int(value["itemsize_x"]), int(value["itemsize_y"]))
	if value.has("itemstep"):
		window.SetItemStep(int(value["itemstep"]))
	if value.has("viewcount"):
		window.SetViewItemCount(int(value["viewcount"]))
	return true
