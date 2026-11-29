class_name ui
## Port of `client/root/ui.py` (godot_client/PORTING.md): the module-level constants and
## functions, and one preload per class, so the client writes `ui.Board.new()` as the Python
## wrote `ui.Board()`. The classes are in `ui/ui/<class>.gd`.
##
## Six classes share their names with Godot classes (Window, Button, CheckBox, TextLine,
## ScrollBar, Animation), and a member of such a name does not compile ("shadows a native
## class"): their constants end in an underscore, `ui.Button_.new()` for `ui.Button()`.

## Python 2 operations GDScript lacks (int division, slicing, ...), used by the class files.
const _py = preload("res://ui/ui/_py.gd")

const Window_ = preload("res://ui/ui/window.gd") # ui.py:92 (`Window` is a Godot class)
const ListBoxNew = preload("res://ui/ui/list_box_new.gd") # ui.py:508
const ListBoxEx = preload("res://ui/ui/list_box_ex.gd") # ui.py:583
const CandidateListBox = preload("res://ui/ui/candidate_list_box.gd") # ui.py:779
const ListBoxExNew = preload("res://ui/ui/list_box_ex_new.gd") # ui.py:818
const TextLine_ = preload("res://ui/ui/text_line.gd") # ui.py:1019 (`TextLine` is a Godot class)
const MultiTextLineAuto = preload("res://ui/ui/multi_text_line_auto.gd") # ui.py:1106
const MultiTextLine = preload("res://ui/ui/multi_text_line.gd") # ui.py:1210
const EmptyCandidateWindow = preload("res://ui/ui/empty_candidate_window.gd") # ui.py:1287
const EditLine = preload("res://ui/ui/edit_line.gd") # ui.py:1312
const MarkBox = preload("res://ui/ui/mark_box.gd") # ui.py:1679
const ImageBox = preload("res://ui/ui/image_box.gd") # ui.py:1703
const ImageBoxF = preload("res://ui/ui/image_box_f.gd") # ui.py:1801
const ExpandedImageBox = preload("res://ui/ui/expanded_image_box.gd") # ui.py:1900
const AniImageBox = preload("res://ui/ui/ani_image_box.gd") # ui.py:1951
const ImageBoxShop = preload("res://ui/ui/image_box_shop.gd") # ui.py:2076
const ImageBoxRender = preload("res://ui/ui/image_box_render.gd") # ui.py:2136
const ExpandedImageBoxShop = preload("res://ui/ui/expanded_image_box_shop.gd") # ui.py:2195
const ExpandedImageBoxRender = preload("res://ui/ui/expanded_image_box_render.gd") # ui.py:2258
const CheckBox_ = preload("res://ui/ui/check_box.gd") # ui.py:5787 (`CheckBox` is a Godot class)
const CheckBoxBiologist = preload("res://ui/ui/check_box_biologist.gd") # ui.py:2379
const Button_ = preload("res://ui/ui/button.gd") # ui.py:2463 (`Button` is a Godot class)
const RadioButton = preload("res://ui/ui/radio_button.gd") # ui.py:2729
const RadioButtonGroup = preload("res://ui/ui/radio_button_group.gd") # ui.py:2739
const ToggleButton = preload("res://ui/ui/toggle_button.gd") # ui.py:2806
const DragButton = preload("res://ui/ui/drag_button.gd") # ui.py:2847
const NumberLine = preload("res://ui/ui/number_line.gd") # ui.py:2879
const Box = preload("res://ui/ui/box.gd") # ui.py:2906
const Bar = preload("res://ui/ui/bar.gd") # ui.py:2914
const Line = preload("res://ui/ui/line.gd") # ui.py:2922
const SlotBar = preload("res://ui/ui/slot_bar.gd") # ui.py:2930
const Bar3D = preload("res://ui/ui/bar3_d.gd") # ui.py:2939
const SlotWindow = preload("res://ui/ui/slot_window.gd") # ui.py:2950
const GridSlotWindow = preload("res://ui/ui/grid_slot_window.gd") # ui.py:3402
const SibTitleBar = preload("res://ui/ui/sib_title_bar.gd") # ui.py:3427
const TitleBar = preload("res://ui/ui/title_bar.gd") # ui.py:3488
const SubTitleBar = preload("res://ui/ui/sub_title_bar.gd") # ui.py:3613
const ListBar = preload("res://ui/ui/list_bar.gd") # ui.py:3661
const HorizontalBar = preload("res://ui/ui/horizontal_bar.gd") # ui.py:3697
const SibBar = preload("res://ui/ui/sib_bar.gd") # ui.py:3745
const Gauge = preload("res://ui/ui/gauge.gd") # ui.py:3790
const BattlePassGauge = preload("res://ui/ui/battle_pass_gauge.gd") # ui.py:4045
const DynamicGauge = preload("res://ui/ui/dynamic_gauge.gd") # ui.py:4188
const Board = preload("res://ui/ui/board.gd") # ui.py:4238
const BorderA = preload("res://ui/ui/border_a.gd") # ui.py:4441
const BoxedBoard = preload("res://ui/ui/boxed_board.gd") # ui.py:4474
const ModernScrollBar = preload("res://ui/ui/modern_scroll_bar.gd") # ui.py:4565
const InvisibleBoard = preload("res://ui/ui/invisible_board.gd") # ui.py:4723
const BorderB = preload("res://ui/ui/border_b.gd") # ui.py:4761
const SibBoard = preload("res://ui/ui/sib_board.gd") # ui.py:4818
const BoardWithTitleBar = preload("res://ui/ui/board_with_title_bar.gd") # ui.py:4900
const ThinBoard = preload("res://ui/ui/thin_board.gd") # ui.py:4956
const ThinBoardNew = preload("res://ui/ui/thin_board_new.gd") # ui.py:5076
const ThinBoardGold = preload("res://ui/ui/thin_board_gold.gd") # ui.py:5511
const ThinBoardCircle = preload("res://ui/ui/thin_board_circle.gd") # ui.py:5614
const MiddleBoard = preload("res://ui/ui/middle_board.gd") # ui.py:5418
const ScrollBarTemplate = preload("res://ui/ui/scroll_bar_template.gd") # ui.py:5871
const ScrollBarNew23 = preload("res://ui/ui/scroll_bar_new23.gd") # ui.py:6137
const ScrollBarNew = preload("res://ui/ui/scroll_bar_new.gd") # ui.py:6268
const ScrollBar_ = preload("res://ui/ui/scroll_bar.gd") # ui.py:6474 (`ScrollBar` is a Godot class)
const ScrollBar2 = preload("res://ui/ui/scroll_bar2.gd") # ui.py:6664
const ThinScrollBar = preload("res://ui/ui/thin_scroll_bar.gd") # ui.py:6854
const SmallThinScrollBar = preload("res://ui/ui/small_thin_scroll_bar.gd") # ui.py:6897
const SliderBar = preload("res://ui/ui/slider_bar.gd") # ui.py:6940
const ListBox = preload("res://ui/ui/list_box.gd") # ui.py:7004
const ListBox2 = preload("res://ui/ui/list_box2.gd") # ui.py:7184
const ExpandedButton = preload("res://ui/ui/expanded_button.gd") # ui.py:7275
const ComboBox = preload("res://ui/ui/combo_box.gd") # ui.py:7458
const ScriptWindow = preload("res://ui/ui/script_window.gd") # ui.py:7619
const Animation_ = preload("res://ui/ui/animation.gd") # ui.py:7643 (`Animation` is a Godot class)
const BoardAnimation = preload("res://ui/ui/board_animation.gd") # ui.py:7722
const DynamicListBox = preload("res://ui/ui/dynamic_list_box.gd") # ui.py:7753
const DynamicComboBoxImage = preload("res://ui/ui/dynamic_combo_box_image.gd") # ui.py:7949
const ShopDecoThinboard = preload("res://ui/ui/shop_deco_thinboard.gd") # ui.py:8177
const PythonScriptLoader = preload("res://ui/ui/python_script_loader.gd") # ui.py:8338
const ReadingWnd = preload("res://ui/ui/reading_wnd.gd") # ui.py:9503
const ComboBoxImage = preload("res://ui/ui/combo_box_image.gd") # ui.py:9750

# The C++ modules, reached through PyModules at run time (ui/pyscript/py_modules.gd), so that
# a module or function another port has not written yet is a run-time error where Python
# would raise, not a compile error. The names are the modules' own.
@warning_ignore("shadowed_global_identifier")
static var app = PyModules.find("app")
@warning_ignore("shadowed_global_identifier")
static var chr = PyModules.find("chr")
@warning_ignore("shadowed_global_identifier")
static var dbg = PyModules.find("dbg")
@warning_ignore("shadowed_global_identifier")
static var grp = PyModules.find("grp")
@warning_ignore("shadowed_global_identifier")
static var guild = PyModules.find("guild")
@warning_ignore("shadowed_global_identifier")
static var ime = PyModules.find("ime")
@warning_ignore("shadowed_global_identifier")
static var item = PyModules.find("item")
@warning_ignore("shadowed_global_identifier")
static var player = PyModules.find("player")
@warning_ignore("shadowed_global_identifier")
static var privateShop = PyModules.find("privateShop")
@warning_ignore("shadowed_global_identifier")
static var skill = PyModules.find("skill")
@warning_ignore("shadowed_global_identifier")
static var snd = PyModules.find("snd")
@warning_ignore("shadowed_global_identifier")
static var wndMgr = PyModules.find("wndMgr")

static var BACKGROUND_COLOR # ui.py:19
static var DARK_COLOR # ui.py:20
static var BRIGHT_COLOR # ui.py:21
static var SELECT_COLOR # ui.py:24
static var WHITE_COLOR # ui.py:28
static var HALF_WHITE_COLOR # ui.py:29
static var createToolTipWindowDict # ui.py:31


# ui.py: the module body, run once when the module is first loaded.
static func _static_init() -> void:
	# ui.py:19
	BACKGROUND_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 1.0)
	# ui.py:20
	DARK_COLOR = grp.GenerateColor(0.2, 0.2, 0.2, 1.0)
	# ui.py:21
	BRIGHT_COLOR = grp.GenerateColor(0.7, 0.7, 0.7, 1.0)
	# ui.py:23
	if localeInfo.IsCANADA():
		SELECT_COLOR = grp.GenerateColor(0.9, 0.03, 0.01, 0.4)
	else:
		SELECT_COLOR = grp.GenerateColor(0.0, 0.0, 0.5, 0.3)
	# ui.py:24
	SELECT_COLOR = grp.GenerateColor(0.9, 0.03, 0.01, 0.4)
	# ui.py:28
	WHITE_COLOR = grp.GenerateColor(1.0, 1.0, 1.0, 0.5)
	# ui.py:29
	HALF_WHITE_COLOR = grp.GenerateColor(1.0, 1.0, 1.0, 0.2)
	# ui.py:30
	app.SetDefaultFontName(localeInfo.Get("UI_DEF_FONT"))
	# ui.py:31
	createToolTipWindowDict = {}
	# ui.py:9927
	RegisterToolTipWindow("TEXT", TextLine_)


# ui.py:32 RegisterCandidateWindowClass
static func RegisterCandidateWindowClass(codePage, candidateWindowClass):
	EditLine.candidateWindowClassDict[codePage] = candidateWindowClass


# ui.py:34 RegisterToolTipWindow
static func RegisterToolTipWindow(type, createToolTipWindow):
	createToolTipWindowDict[type] = createToolTipWindow


# ui.py:9744 calculateRect; redefines ui.py:1945, which is dead
static func calculateRect(curValue, maxValue):
	if float(maxValue) == 0.0:
		return 0.0
	return -1.0 + float(curValue) / float(maxValue)


# ui.py:9533 MakeSlotBar
static func MakeSlotBar(parent, x, y, width, height):
	var slotBar
	slotBar = SlotBar.new()
	slotBar.SetParent(parent)
	slotBar.SetSize(width, height)
	slotBar.SetPosition(x, y)
	slotBar.Show()
	return slotBar


# ui.py:9541 MakeImageBox
static func MakeImageBox(parent, name, x, y):
	var image
	image = ImageBox.new()
	image.SetParent(parent)
	image.LoadImage(name)
	image.SetPosition(x, y)
	image.Show()
	return image


# ui.py:9551 MakeGauge
static func MakeGauge(parent, x, y, size):
	var gauge_make
	gauge_make = BattlePassGauge.new()
	gauge_make.SetParent(parent)
	gauge_make.MakeGauge(size, "bpass")
	gauge_make.SetPosition(x, y)
	gauge_make.Show()
	return gauge_make


# ui.py:9559 MakeImageBoxNoImg
static func MakeImageBoxNoImg(parent, x, y):
	var image
	image = ImageBox.new()
	image.SetParent(parent)
	image.SetPosition(x, y)
	image.Show()
	return image


# ui.py:9645 MakeExpandedImageBox; redefines ui.py:9566, which is dead
static func MakeExpandedImageBox(parent, name, x, y, flag = ""):
	var image
	image = ExpandedImageBox.new()
	image.SetParent(parent)
	image.LoadImage(name)
	image.SetPosition(x, y)
	if (not _py.eq(flag, "")):
		image.AddFlag(flag)
	image.Show()
	return image


# ui.py:9576 MakeGridSlot
static func MakeGridSlot(parent, x, y, vnum, count):
	var grid
	grid = GridSlotWindow.new()
	grid.SetParent(parent)
	grid.SetPosition(x, y)
	grid.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
	grid.ArrangeSlot(0, 1, 1, 32, 32, 0, 3)
	grid.SetItemSlot(0, vnum, count)
	grid.RefreshSlot()
	grid.Show()
	return grid


# ui.py:9588 MakeTextLine
static func MakeTextLine(parent, horizontalAlign = true, verticalAlgin = true, x = 0, y = 0):
	var textLine
	textLine = TextLine_.new()
	textLine.SetParent(parent)
	if (_py.eq(horizontalAlign, true)):
		textLine.SetWindowHorizontalAlignCenter()
	if (_py.eq(verticalAlgin, true)):
		textLine.SetWindowVerticalAlignCenter()
	textLine.SetHorizontalAlignCenter()
	textLine.SetVerticalAlignCenter()
	if (not _py.eq(x, 0)) and (not _py.eq(y, 0)):
		textLine.SetPosition(x, y)
	textLine.Show()
	return textLine


# ui.py:9607 AddTextLine
static func AddTextLine(parent, x, y, text, outline = 0):
	var textLine
	textLine = TextLine_.new()
	textLine.SetParent(parent)
	textLine.SetPosition(x, y)
	if (not _py.eq(outline, 0)):
		textLine.SetOutline()
	textLine.SetText(text)
	textLine.Show()
	return textLine


# ui.py:9618 MakeTextLineNewPP
static func MakeTextLineNewPP(parent, x, y, text, textColor):
	var textLine
	textLine = TextLine_.new()
	textLine.SetParent(parent)
	textLine.SetPosition(x, y)
	textLine.SetText(text)
	textLine.SetTextColor(textColor)
	textLine.SetHorizontalAlignCenter()
	textLine.Show()
	return textLine


# ui.py:9629 MakeNewTextLine
static func MakeNewTextLine(parent, horizontalAlign = true, verticalAlgin = true, x = 0, y = 0):
	var textLine
	textLine = TextLine_.new()
	textLine.SetParent(parent)
	if (_py.eq(horizontalAlign, true)):
		textLine.SetWindowHorizontalAlignCenter()
	if (_py.eq(verticalAlgin, true)):
		textLine.SetWindowVerticalAlignCenter()
	textLine.SetHorizontalAlignCenter()
	textLine.SetVerticalAlignCenter()
	if false: # app.WJ_MULTI_TEXTLINE (never defined)
		textLine.DisableEnterToken()
	if (not _py.eq(x, 0)) and (not _py.eq(y, 0)):
		textLine.SetPosition(x, y)
	textLine.Show()
	return textLine


# ui.py:9655 MakeTextLineNew
static func MakeTextLineNew(parent, x, y, text):
	var textLine
	textLine = TextLine_.new()
	textLine.SetParent(parent)
	textLine.SetPosition(x, y)
	textLine.SetText(text)
	textLine.Show()
	return textLine


# ui.py:9663 MakeButton
static func MakeButton(parent, x, y, tooltipText, path, up, over, down):
	var button
	button = Button_.new()
	button.SetParent(parent)
	button.SetPosition(x, y)
	button.SetUpVisual(path + up)
	button.SetOverVisual(path + over)
	button.SetDownVisual(path + down)
	button.SetToolTipText(tooltipText)
	button.Show()
	return button


# ui.py:9674 MakeButtonNew
static func MakeButtonNew(parent, x, y, text, path, up, over, down):
	var button
	button = Button_.new()
	button.SetParent(parent)
	button.SetPosition(x, y)
	button.SetUpVisual(path + up)
	button.SetOverVisual(path + over)
	button.SetDownVisual(path + down)
	button.SetText(text)
	button.UpdateRect()
	button.Show()
	return button


# ui.py:9686 MakeBoardWithTitleBar
static func MakeBoardWithTitleBar(parent, flag, title, closeEvent, width, height):
	var board
	board = BoardWithTitleBar.new()
	board.SetParent(parent)
	board.SetSize(width, height)
	board.AddFlag(flag)
	board.SetTitleName(title)
	board.SetCloseEvent(closeEvent)
	board.Show()
	return board


# ui.py:9696 RenderRoundBox
static func RenderRoundBox(x, y, width, height, color):
	grp.SetColor(color)
	grp.RenderLine(x + 2, y, width - 3, 0)
	grp.RenderLine(x + 2, y + height, width - 3, 0)
	grp.RenderLine(x, y + 2, 0, height - 4)
	grp.RenderLine(x + width, y + 1, 0, height - 3)
	grp.RenderLine(x, y + 2, 2, -2)
	grp.RenderLine(x, (y + height) - 2, 2, 2)
	grp.RenderLine((x + width) - 2, y, 2, 2)
	grp.RenderLine((x + width) - 2, y + height, 2, -2)


# ui.py:9707 GenerateColor
static func GenerateColor(r, g, b):
	r = float(r) / 255.0
	g = float(g) / 255.0
	b = float(b) / 255.0
	return grp.GenerateColor(r, g, b, 1.0)


# ui.py:9713 EnablePaste
static func EnablePaste(flag):
	ime.EnablePaste(flag)


# ui.py:9716 GetHyperlink
static func GetHyperlink():
	return wndMgr.GetHyperlink()


# ui.py:9720 MakeText
static func MakeText(parent, textlineText, x, y, color):
	var textline
	textline = TextLine_.new()
	if (parent != null):
		textline.SetParent(parent)
	textline.SetPosition(x, y)
	if (color != null):
		textline.SetFontColor(color[0], color[1], color[2])
	textline.SetText(textlineText)
	textline.Show()
	return textline


# ui.py:9730 MakeThinBoard
static func MakeThinBoard(parent, x, y, width, heigh, moveable = false, center = false):
	var thin
	thin = ThinBoard.new()
	if (parent != null):
		thin.SetParent(parent)
	if (_py.eq(moveable, true)):
		thin.AddFlag("movable")
		thin.AddFlag("float")
	thin.SetSize(width, heigh)
	thin.SetPosition(x, y)
	if (_py.eq(center, true)):
		thin.SetCenterPosition()
	thin.Show()
	return thin
