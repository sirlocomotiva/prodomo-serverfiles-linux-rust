# Port of `client/root/uitooltip.py` class `ToolTip` (line 78).
extends "res://ui/ui/thin_board.gd"


const TOOL_TIP_WIDTH: int = 190
const TOOL_TIP_HEIGHT: int = 10

const TEXT_LINE_HEIGHT: int = 17

const TITLE_COLOR: int = 0xFFFFC700
const SPECIAL_TITLE_COLOR: int = 0xFFFFB96D
const NORMAL_COLOR: int = 0xFFC8C8C8
const FONT_COLOR: int = 0xFFC8C8C8
const POSITIVE_COLOR: int = 0xFF88CCFF
const NEGATIVE_COLOR: int = 0xFFFF6666
const DISABLE_COLOR: int = 0xFFFF4444
const SPECIAL_POSITIVE_COLOR: int = 0xFFB0DFB4
const SPECIAL_POSITIVE_COLOR2: int = 0xFF88D988
const HIGH_PRICE_COLOR: int = 0xFFFFB96D
const MIDDLE_PRICE_COLOR: int = 0xFF88CCFF
const LOW_PRICE_COLOR: int = 0xFFC8C8C8
const ENABLE_COLOR: int = 0xFFC8C8C8
const CONDITION_COLOR: int = 0xFFBEB47D
const CANNOT_LEVEL_UP_COLOR: int = 0xFFFF6666
const CAN_LEVEL_UP_COLOR: int = 0xFF8EC292
const NEED_SKILL_POINT_COLOR: int = 0xFF9A9CDB

var followFlag: bool = true
var toolTipWidth: int = TOOL_TIP_WIDTH
var toolTipHeight: int = TOOL_TIP_HEIGHT
var xPos: int = -1
var yPos: int = -1
var defFontName: String = ""
var childrenList: Array = []

# uitooltip.py:126 ToolTip.__init__
func _init(width: int = TOOL_TIP_WIDTH, isPickable: bool = false):
	super._init("TOP_MOST")
	if isPickable:
		self.AddFlag("movable")
	else:
		self.AddFlag("not_pick")
	self.AddFlag("float")
	self.followFlag = true
	self.toolTipWidth = width
	self.xPos = -1
	self.yPos = -1
	self.defFontName = str(localeInfo.Get("UI_DEF_FONT"))
	self.ClearToolTip()

# uitooltip.py:145 ToolTip.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uitooltip.py:148 ToolTip.ClearToolTip
func ClearToolTip():
	self.toolTipHeight = 12
	self.childrenList = []

# uitooltip.py:152 ToolTip.SetFollow
func SetFollow(flag: bool):
	self.followFlag = flag

# uitooltip.py:155 ToolTip.SetDefaultFontName
func SetDefaultFontName(fontName: String):
	self.defFontName = fontName

# uitooltip.py:158 ToolTip.AppendSpace
func AppendSpace(size: int):
	self.toolTipHeight += size
	self.ResizeToolTip()

# uitooltip.py:163 ToolTip.SetThinBoardSize
func SetThinBoardSize(width: int, height: int = 12):
	self.toolTipWidth = width
	self.toolTipHeight = height

# uitooltip.py:222 ToolTip.AppendHorizontalLine
func AppendHorizontalLine():
	var line = ui.Line.new()
	line.SetParent(self)
	line.SetPosition(10, self.toolTipHeight + 3)
	line.SetSize(self.toolTipWidth - 20, 1)
	line.SetColor(0x77FFFFFF)
	line.Show()
	self.childrenList.append(line)
	self.toolTipHeight += 8
	self.ResizeToolTip()

# uitooltip.py:254 ToolTip.AlignHorizonalCenter
func AlignHorizonalCenter():
	for child in self.childrenList:
		var pos = child.GetLocalPosition()
		child.SetPosition(int(self.toolTipWidth / 2), pos[1])
	self.ResizeToolTip()

# uitooltip.py:271 ToolTip.AutoAppendTextLine
func AutoAppendTextLine(text: String, color: int = FONT_COLOR, centerAlign: bool = true):
	var textLine = ui.TextLine_.new()
	textLine.SetParent(self)
	textLine.SetFontName(self.defFontName)
	textLine.SetPackedFontColor(color)
	textLine.SetText(text)
	textLine.SetOutline()
	textLine.SetFeather(false)
	textLine.Show()

	if centerAlign:
		textLine.SetPosition(int(self.toolTipWidth / 2), self.toolTipHeight)
		textLine.SetHorizontalAlignCenter()
	else:
		textLine.SetPosition(10, self.toolTipHeight)

	self.childrenList.append(textLine)
	var textSize = textLine.GetTextSize()
	var textWidth: int = int(textSize[0])
	var textHeight: int = int(textSize[1])
	if textWidth + 40 > self.toolTipWidth:
		self.toolTipWidth = textWidth + 40
	self.toolTipHeight += maxi(textHeight, self.TEXT_LINE_HEIGHT)
	self.ResizeToolTip()
	return textLine

# uitooltip.py:374 ToolTip.AppendTextLine
func AppendTextLine(text: String, color: int = FONT_COLOR, centerAlign: bool = true):
	var textLine = ui.TextLine_.new()
	textLine.SetParent(self)
	textLine.SetFontName(self.defFontName)
	textLine.SetPackedFontColor(color)
	textLine.SetText(text)
	textLine.SetOutline()
	textLine.SetFeather(false)
	textLine.Show()

	if centerAlign:
		textLine.SetPosition(int(self.toolTipWidth / 2), self.toolTipHeight)
		textLine.SetHorizontalAlignCenter()
	else:
		textLine.SetPosition(10, self.toolTipHeight)

	self.childrenList.append(textLine)
	self.toolTipHeight += self.TEXT_LINE_HEIGHT
	self.ResizeToolTip()
	return textLine

# uitooltip.py:404 ToolTip.AppendDescription
func AppendDescription(desc: String, limit: int, color: int = FONT_COLOR):
	if desc.is_empty():
		return
	var lines = uiToolTip.SplitDescription(desc, limit)
	if lines.is_empty():
		return
	self.AppendSpace(5)
	for line in lines:
		self.AppendTextLine(line, color)

# uitooltip.py:431 ToolTip.ResizeToolTip
func ResizeToolTip():
	self.SetSize(self.toolTipWidth, self.TOOL_TIP_HEIGHT + self.toolTipHeight)

# uitooltip.py:440 ToolTip.SetTitle
func SetTitle(titleName: String):
	self.AppendTextLine(titleName, self.TITLE_COLOR)

# uitooltip.py:443 ToolTip.GetLimitTextLineColor
func GetLimitTextLineColor(curValue: int, limitValue: int) -> int:
	if curValue < limitValue:
		return self.DISABLE_COLOR
	return self.ENABLE_COLOR

# uitooltip.py:449 ToolTip.GetChangeTextLineColor
func GetChangeTextLineColor(value: int, isSpecial: bool = false) -> int:
	if value > 0:
		if isSpecial:
			return self.SPECIAL_POSITIVE_COLOR
		else:
			return self.POSITIVE_COLOR
	if 0 == value:
		return self.NORMAL_COLOR
	return self.NEGATIVE_COLOR

# uitooltip.py:483 ToolTip.SetToolTipPosition
func SetToolTipPosition(x: int = -1, y: int = -1):
	self.xPos = x
	self.yPos = y

# uitooltip.py:487 ToolTip.ShowToolTip
func ShowToolTip():
	self.SetTop()
	self.Show()
	self.OnUpdate()

# uitooltip.py:493 ToolTip.HideToolTip
func HideToolTip():
	self.Hide()

# uitooltip.py:496 ToolTip.OnUpdate
func OnUpdate():
	if not self.followFlag:
		return
	var x: int = 0
	var y: int = 0
	var width: int = int(self.GetWidth())
	var height: int = int(self.toolTipHeight)

	if -1 == self.xPos and -1 == self.yPos:
		var mpos = wndMgr.GetMousePosition()
		x = int(mpos[0]) - int(width / 2)
		y = int(mpos[1]) - height - 20
	else:
		x = self.xPos - int(width / 2)
		y = self.yPos - height

	var screenWidth: int = int(wndMgr.GetScreenWidth())
	var screenHeight: int = int(wndMgr.GetScreenHeight())
	x = clampi(x, 0, maxi(0, screenWidth - width))
	y = clampi(y, 0, maxi(0, screenHeight - height))
	self.SetPosition(x, y)

# uitooltip.py:242 ToolTip.TextAlignHorizonalCenter
func TextAlignHorizonalCenter():
	for child in self.childrenList:
		var pos = child.GetLocalPosition()
		if child.has_method("GetText") and str(child.GetText()) != "":
			child.SetPosition(int(self.toolTipWidth / 2), int(pos[1]))
	self.ResizeToolTip()
