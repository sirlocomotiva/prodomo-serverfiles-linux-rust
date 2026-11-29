extends "res://ui/ui/bar.gd"
## Port of `TipBoard` from `client/root/uitip.py:35`.


const TextBar = preload("res://ui/uiTip/text_bar.gd")

const SCROLL_WAIT_TIME = 3.0
const TIP_DURATION = 5.0
const STEP_HEIGHT = 17

var tipList = []
var curPos = 0
var dstPos = 0
var nextScrollTime = 0.0
var width = 370
var textBar = null


# uitip.py:41 __init__
func _init() -> void:
	super._init()
	AddFlag("not_pick")
	tipList = []
	curPos = 0
	dstPos = 0
	nextScrollTime = 0.0
	width = 370

	SetPosition(0, 70)
	SetSize(370, 20)
	SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.5))
	SetWindowHorizontalAlignCenter()

	__CreateTextBar()


# uitip.py:62 __CreateTextBar
func __CreateTextBar():
	var pos = GetGlobalPosition()
	var y = pos[1]
	textBar = TextBar.new(370, 300)
	textBar.SetParent(self)
	textBar.SetPosition(3, 5)
	textBar.SetClipRect(0, y, wndMgr.GetScreenWidth(), y + 18)
	textBar.Show()


# uitip.py:72 __CleanOldTip
func __CleanOldTip():
	var leaveList = []
	for tip in tipList:
		var madeTime = tip[0]
		if app.GetTime() - madeTime <= TIP_DURATION:
			leaveList.append(tip)

	tipList = leaveList
	if leaveList.is_empty():
		textBar.ClearBar()
		Hide()
		return
	__RefreshBoard()


# uitip.py:90 __RefreshBoard
func __RefreshBoard():
	textBar.ClearBar()
	var index = 0
	for tip in tipList:
		var text = tip[1]
		textBar.TextOut(0, index * STEP_HEIGHT, text)
		index += 1


# uitip.py:100 SetTip
func SetTip(text):
	if not app.IsVisibleNotice():
		return
	var curTime = app.GetTime()
	tipList.append([curTime, text])
	__RefreshBoard()
	nextScrollTime = app.GetTime() + 1.0
	if not IsShow():
		curPos = -STEP_HEIGHT
		dstPos = -STEP_HEIGHT
		textBar.SetPosition(3, 5 - curPos)
		Show()


# uitip.py:117 OnUpdate
func OnUpdate():
	if tipList.is_empty():
		Hide()
		return
	if app.GetTime() > nextScrollTime:
		nextScrollTime = app.GetTime() + SCROLL_WAIT_TIME
		dstPos = curPos + STEP_HEIGHT
	if dstPos > curPos:
		curPos += 1
		textBar.SetPosition(3, 5 - curPos)
		if curPos > len(tipList) * STEP_HEIGHT:
			curPos = -STEP_HEIGHT
			dstPos = -STEP_HEIGHT
			__CleanOldTip()
