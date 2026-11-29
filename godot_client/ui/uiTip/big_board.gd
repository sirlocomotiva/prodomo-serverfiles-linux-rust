extends "res://ui/ui/bar.gd"
## Port of `BigBoard` from `client/root/uitip.py:299`.


const BigTextBar = preload("res://ui/uiTip/big_text_bar.gd")

const SCROLL_WAIT_TIME = 5.0
const TIP_DURATION = 10.0
const FONT_WIDTH = 18
const FONT_HEIGHT = 18
const LINE_WIDTH = 500
const LINE_HEIGHT = FONT_HEIGHT + 5
const STEP_HEIGHT = LINE_HEIGHT * 2
const LINE_CHANGE_LIMIT_WIDTH = 350

const FRAME_IMAGE_FILE_NAME_LIST = [
	"season1/interface/oxevent/frame_0.sub",
	"season1/interface/oxevent/frame_1.sub",
	"season1/interface/oxevent/frame_2.sub",
]

const FRAME_IMAGE_STEP = 256
const FRAME_BASE_X = -20
const FRAME_BASE_Y = -12

var tipList = []
var curPos = 0
var dstPos = 0
var nextScrollTime = 0.0
var imgList = []
var textBar = null


# uitip.py:321 __init__
func _init() -> void:
	super._init()
	AddFlag("not_pick")
	tipList = []
	curPos = 0
	dstPos = 0
	nextScrollTime = 0.0

	SetPosition(0, 150)
	SetSize(512, 55)
	SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.5))
	SetWindowHorizontalAlignCenter()

	__CreateTextBar()
	__LoadFrameImages()


# uitip.py:339 __LoadFrameImages
func __LoadFrameImages():
	var x = FRAME_BASE_X
	var y = FRAME_BASE_Y
	imgList = []
	for imgFileName in FRAME_IMAGE_FILE_NAME_LIST:
		imgList.append(__LoadImage(x, y, imgFileName))
		x += FRAME_IMAGE_STEP


# uitip.py:347 __LoadImage
func __LoadImage(x, y, fileName):
	var img = ui.ImageBox.new()
	img.SetParent(self)
	img.AddFlag("not_pick")
	img.LoadImage(fileName)
	img.SetPosition(x, y)
	img.Show()
	return img


# uitip.py:359 __CreateTextBar
func __CreateTextBar():
	var pos = GetGlobalPosition()
	var y = pos[1]
	textBar = BigTextBar.new(LINE_WIDTH, 300, FONT_HEIGHT)
	textBar.SetParent(self)
	textBar.SetPosition(6, 8)
	textBar.SetTextColor(242, 231, 193)
	textBar.SetClipRect(0, y + 8, wndMgr.GetScreenWidth(), y + 8 + STEP_HEIGHT)
	textBar.Show()


# uitip.py:370 __CleanOldTip
func __CleanOldTip():
	var curTime = app.GetTime()
	var leaveList = []
	for entry in tipList:
		var madeTime = entry[0]
		# Defect: uitip.py:374 had `curTime + self.TIP_DURATION <= madeTime` and appended bare `text`
		if curTime - madeTime <= TIP_DURATION:
			leaveList.append(entry)

	tipList = leaveList
	if leaveList.is_empty():
		textBar.ClearBar()
		Hide()
		return
	__RefreshBoard()


# uitip.py:386 __RefreshBoard
func __RefreshBoard():
	textBar.ClearBar()
	if len(tipList) == 1:
		var text = tipList[0][1]
		var ext = textBar.GetTextExtent(text)
		textBar.TextOut((500 - ext[0]) / 2, (STEP_HEIGHT - 8 - ext[1]) / 2, text)
	else:
		var index = 0
		for entry in tipList:
			var text = entry[1]
			var ext = textBar.GetTextExtent(text)
			textBar.TextOut((500 - ext[0]) / 2, index * LINE_HEIGHT, text)
			index += 1


# uitip.py:402 SetTip
func SetTip(text):
	if not app.IsVisibleNotice():
		return
	var curTime = app.GetTime()
	__AppendText(curTime, text)
	__RefreshBoard()
	nextScrollTime = curTime + 1.0
	if not IsShow():
		curPos = -STEP_HEIGHT
		dstPos = -STEP_HEIGHT
		textBar.SetPosition(3, 8 - curPos)
		Show()


# uitip.py:419 __AppendText
func __AppendText(curTime, text):
	var prevPos = 0
	while true:
		var cPos = text.find(" ", prevPos)
		if cPos < 0:
			break
		var ext = textBar.GetTextExtent(text.substr(0, cPos))
		if ext[0] > LINE_CHANGE_LIMIT_WIDTH:
			tipList.append([curTime, text.substr(0, prevPos)])
			tipList.append([curTime, text.substr(prevPos)])
			return
		prevPos = cPos + 1
	tipList.append([curTime, text])


# uitip.py:437 OnUpdate
func OnUpdate():
	if tipList.is_empty():
		Hide()
		return
	if app.GetTime() > nextScrollTime:
		nextScrollTime = app.GetTime() + SCROLL_WAIT_TIME
		dstPos = curPos + STEP_HEIGHT
	if dstPos > curPos:
		curPos += 1
		textBar.SetPosition(3, 8 - curPos)
		if curPos > len(tipList) * LINE_HEIGHT:
			curPos = -STEP_HEIGHT
			dstPos = -STEP_HEIGHT
			__CleanOldTip()
