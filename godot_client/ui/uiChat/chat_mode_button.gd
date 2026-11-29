extends "res://ui/ui/window.gd"
## Port of `ChatModeButton` from `client/root/uichat.py:39`.

const BUTTON_STATE_UP = 0
const BUTTON_STATE_OVER = 1
const BUTTON_STATE_DOWN = 2

var OUTLINE_COLOR = 0
var OVER_COLOR = 0
var state = BUTTON_STATE_UP
var buttonText = null
var event = null
var width = 0
var height = 0


# uichat.py:47 __init__
func _init() -> void:
	super._init()
	OUTLINE_COLOR = grp.GenerateColor(1.0, 1.0, 1.0, 1.0)
	OVER_COLOR = grp.GenerateColor(1.0, 1.0, 1.0, 0.3)
	state = BUTTON_STATE_UP
	buttonText = null
	event = null
	SetWindowName("ChatModeButton")
	var insultCheck = uiChat.ENABLE_INSULT_CHECK
	net.EnableChatInsultFilter(insultCheck)


# uichat.py:59 SAFE_SetEvent
func SAFE_SetEvent(ev):
	event = ev


# uichat.py:62 SetText
func SetText(text):
	if buttonText == null:
		var textLine = ui.TextLine_.new()
		textLine.SetParent(self)
		textLine.SetWindowHorizontalAlignCenter()
		textLine.SetWindowVerticalAlignCenter()
		textLine.SetVerticalAlignCenter()
		textLine.SetHorizontalAlignCenter()
		textLine.SetPackedFontColor(OUTLINE_COLOR)
		textLine.Show()
		buttonText = textLine
	buttonText.SetText(text)


# uichat.py:76 SetSize
func SetSize(pWidth, pHeight):
	width = pWidth
	height = pHeight
	super.SetSize(pWidth, pHeight)


# uichat.py:81 OnMouseOverIn
func OnMouseOverIn():
	state = BUTTON_STATE_OVER


# uichat.py:84 OnMouseOverOut
func OnMouseOverOut():
	state = BUTTON_STATE_UP


# uichat.py:87 OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	state = BUTTON_STATE_DOWN


# uichat.py:90 OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	state = BUTTON_STATE_UP
	if IsIn():
		state = BUTTON_STATE_OVER
	if event != null:
		event.call()


# uichat.py:98 OnRender
func OnRender():
	var pos = GetGlobalPosition()
	var x = pos[0]
	var y = pos[1]
	grp.SetColor(OUTLINE_COLOR)
	grp.RenderRoundBox(x, y, width, height)
	if state >= BUTTON_STATE_OVER:
		grp.RenderRoundBox(x + 1, y, width - 2, height)
		grp.RenderRoundBox(x, y + 1, width, height - 2)
		if BUTTON_STATE_DOWN == state:
			grp.SetColor(OVER_COLOR)
			grp.RenderBar(x + 1, y + 1, width - 2, height - 2)
