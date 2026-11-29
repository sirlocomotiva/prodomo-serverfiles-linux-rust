extends "res://ui/ui/thin_board.gd"
## Port of `TipBoardNew` from `client/root/uitip.py:141`.


var __tipList = []
var __min_width = 0
var __min_height = 30
var __yPos = 70
var __max_duration = 0.0
var __process_duration = 0.0
var __process_text = 0.0
var __text_duration = 0.0
var __sleepTime = 0.0
var __currentTip = ""
var __textBar = null
var processType = false
var __open_max_duration = 0.0
var __open_text_duration = 0.0
var __close_max_duration = 0.0
var __close_text_duration = 0.0
var __click_close_max_duration = 0.0
var __click_close_text_duration = 0.0
var __alpha_duration = 0.0
var __alphaValue = 0.0
var __alpha = 0.0


# uitip.py:144 Destroy
func Destroy():
	__tipList = []
	__min_width = 0
	__max_duration = 0.0
	__process_duration = 0.0
	__text_duration = 0.0
	__sleepTime = 0.0
	__currentTip = ""
	__textBar = null
	processType = false
	__open_max_duration = 0.0
	__open_text_duration = 0.0
	__close_max_duration = 0.0
	__close_text_duration = 0.0
	__click_close_max_duration = 0.0
	__click_close_text_duration = 0.0


# uitip.py:160 __init__
func _init() -> void:
	super._init()
	SetWindowHorizontalAlignCenter()
	Destroy()

	__min_width = 40
	__min_height = 30
	__yPos = 70
	processType = true

	__open_max_duration = 5.0
	__open_text_duration = 0.30
	__close_max_duration = 1.0
	__close_text_duration = 0.1
	__click_close_max_duration = 0.7
	__click_close_text_duration = 0.05

	var tb = ui.TextLine_.new()
	tb.SetParent(self)
	tb.AddFlag("not_pick")
	tb.SetOutline()
	tb.SetHorizontalAlignCenter()
	tb.SetVerticalAlignCenter()
	tb.SetWindowHorizontalAlignCenter()
	tb.SetWindowVerticalAlignCenter()
	__textBar = tb

	AddFlag("attach")
	AddFlag("movable")
	AddFlag("float")
	SetMouseOverInEvent(Callable(self, "OnMouseOverIn"))
	SetMouseOverOutEvent(Callable(self, "OnMouseOverOut"))
	SetMouseLeftButtonUpEvent(Callable(self, "OnMouseClick"))


# uitip.py:197 OnMouseClick
func OnMouseClick():
	processType = false
	__process_duration = app.GetTime() + __click_close_max_duration
	if len(__currentTip) > 0:
		__text_duration = __click_close_text_duration / float(len(__currentTip))


# uitip.py:201 SetYPos
func SetYPos(globalY):
	__yPos = globalY


# uitip.py:203 OnMouseOverIn
func OnMouseOverIn():
	SetAlpha(0.5)


# uitip.py:205 OnMouseOverOut
func OnMouseOverOut():
	SetAlpha(1.0)


# uitip.py:207 SetDefaultData
func SetDefaultData():
	__sleepTime = 0.0
	__text_duration = 0.0
	__process_text = 0.0
	__process_duration = 0.0
	__currentTip = ""


# uitip.py:213 SetNewTipHideData
func SetNewTipHideData():
	__process_text = 0.0
	__process_duration = app.GetTime() + __close_max_duration
	if len(__currentTip) > 0:
		__text_duration = __close_text_duration / float(len(__currentTip))
	processType = false


# uitip.py:218 SetNewTipOpenData
func SetNewTipOpenData(tipMessage):
	if len(tipMessage) == 0:
		return
	__textBar.SetText("")
	__process_text = 0.0
	__process_duration = app.GetTime() + __open_max_duration
	__currentTip = tipMessage
	__text_duration = __open_text_duration / float(len(__currentTip))
	processType = true
	SetPosition(0, __yPos)
	if not __textBar.IsShow():
		__textBar.Show()
		__textBar.SetTop()
		SetSize(__min_width + __textBar.GetTextSize()[0], __min_height)
		SetPosition(0, __yPos)


# uitip.py:233 SetTip
func SetTip(newTip):
	if __process_duration != 0.0:
		__tipList.append(newTip)
		return
	__sleepTime = app.GetTime() + 0.5
	__alpha_duration = 0.0
	__alphaValue = 0.0
	__alpha = 0.5 / 30.0
	SetNewTipOpenData(newTip)
	Show()


# uitip.py:243 OnUpdate
func OnUpdate():
	if __sleepTime >= app.GetTime():
		if app.GetTime() >= __alpha_duration:
			__alphaValue += __alpha
			__alpha_duration = app.GetTime() + 0.01
			if processType:
				SetAlpha(0.5 + __alphaValue)
			else:
				SetAlpha(1.0 - __alphaValue)
		return
	if __process_duration != 0:
		var lastDuration = __process_duration - app.GetTime()
		if processType:
			if app.GetTime() > __process_text:
				__process_text = app.GetTime() + __text_duration
				var nextChar = len(__textBar.GetText())
				if nextChar < len(__currentTip):
					__textBar.SetText(__textBar.GetText() + __currentTip[nextChar])
				if lastDuration <= 0.0:
					SetNewTipHideData()
		else:
			if app.GetTime() > __process_text:
				__process_text = app.GetTime() + __text_duration
				var nextChar = len(__textBar.GetText())
				if nextChar > 0:
					__textBar.SetText(__textBar.GetText().substr(0, nextChar - 1))
					if len(__textBar.GetText()) == 0:
						if len(__tipList) > 0:
							lastDuration = 0
						else:
							__sleepTime = app.GetTime() + 0.5
							__alpha_duration = 0.0
							__alphaValue = 0.0
							__alpha = 0.5 / 30.0
				else:
					lastDuration = 0.0
			if lastDuration <= 0.0:
				if len(__tipList) > 0:
					SetNewTipOpenData(__tipList[0])
					__tipList.remove_at(0)
					return
				SetDefaultData()
				Hide()
		SetSize(__min_width + __textBar.GetTextSize()[0], __min_height)
		SetPosition(0, __yPos)
