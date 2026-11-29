# Port of `client/root/uiquest.py` class `QuestDialog` (line 241).
extends "res://ui/ui/script_window.gd"

const ToolTipImageBox = preload("res://ui/uiQuest/tool_tip_image_box.gd")
const QuestCurtainClass = preload("res://ui/uiQuest/quest_curtain.gd")
const EventCurtain = preload("res://ui/uiQuest/event_curtain.gd")
const BarButton = preload("res://ui/uiQuest/bar_button.gd")
const DescriptionWindow = preload("res://ui/uiQuest/description_window.gd")


const QUEST_BOARD_IMAGE_DIR = "d:/ymir work/ui/game/questboard/"

const TITLE_STATE_NONE = 0
const TITLE_STATE_APPEAR = 1
const TITLE_STATE_SHOW = 2
const TITLE_STATE_DISAPPEAR = 3

const SKIN_NONE = 0
const SKIN_CINEMA = 5

const QUEST_BUTTON_MAX_NUM = 8

static var QuestCurtain = null

var focusIndex: int = 0
var board = null
var sx: int = 0
var sy: int = 0
var skin: int = 0
var nextCurtainMode: int = 0
var descIndex = null
var descWindow = null
var eventCurtain = null
var OnCloseEvent = null
var btnAnswer = null
var btnNext = null
var nextButtonType = 0
var imgLeft = null
var imgTop = null
var imgBackground = null
var imgTitle = null
var titleState: int = TITLE_STATE_NONE
var titleShowTime = 0
var images = []
var prevbutton = null
var nextbutton = null
var needInputString: bool = false
var editSlot = null
var editLine = null


# uiquest.py:253 QuestDialog.__init__
func _init(p_skin, idx):
	super._init()
	self.SetWindowName("quest dialog")
	self.AddFlag("movable")

	self.focusIndex = 0
	self.board = null
	self.sx = 0
	self.sy = 0

	self.skin = p_skin
	if p_skin == 3:
		event.SetRestrictedCount(idx, 36)
	else:
		event.SetRestrictedCount(idx, 60)

	QuestCurtainClass.BarHeight = UiUtil.div(wndMgr.GetScreenHeight() - UiUtil.div(wndMgr.GetScreenWidth() * 9, 16), 2)
	if QuestCurtainClass.BarHeight < 0:
		QuestCurtainClass.BarHeight = 50
	if QuestCurtain == null:
		QuestCurtain = QuestCurtainClass.new()
		QuestCurtain.Show()

	QuestCurtain.CurtainMode = 1
	self.nextCurtainMode = 0
	if self.skin:
		QuestCurtain.CurtainMode = 1
		self.nextCurtainMode = 0
		self.LoadDialog(self.skin)
	else:
		QuestCurtain.CurtainMode = -1
		self.nextCurtainMode = -1

	self.descIndex = idx
	self.descWindow = DescriptionWindow.new(idx)
	self.descWindow.Show()
	self.eventCurtain = EventCurtain.new(idx)
	event.SetEventHandler(idx, self)

	self.OnCloseEvent = null
	self.btnAnswer = null
	self.btnNext = null
	self.imgLeft = null
	self.imgTop = null
	self.imgBackground = null
	self.imgTitle = null
	self.titleState = TITLE_STATE_NONE
	self.titleShowTime = 0
	self.images = []
	self.prevbutton = null
	self.nextbutton = null

	self.needInputString = false
	self.editSlot = null
	self.editLine = null


# uiquest.py:315 QuestDialog.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiquest.py:318 QuestDialog.LoadDialog
func LoadDialog(p_skin):
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/questdialog.py")

	self.board = self.GetChild("board")

	self.SetCenterPosition()
	if SKIN_CINEMA == p_skin:
		self.board.Hide()


# uiquest.py:335 QuestDialog.OnCancel
func OnCancel():
	self.nextCurtainMode = -1
	self.CloseSelf()


# uiquest.py:340 QuestDialog.CloseSelf
func CloseSelf():
	if QuestCurtain != null:
		QuestCurtain.CurtainMode = self.nextCurtainMode
	self.Hide()
	self.btnNext = null
	self.descWindow = null
	self.btnAnswer = null
	self.Destroy()
	if self.descIndex != null:
		event.ClearEventSet(self.descIndex)
		self.descIndex = null
	if self.hWnd != null:
		wndMgr.Destroy(self.hWnd)
		self.hWnd = null

	self.focusIndex = 0

# uiquest.py:352 QuestDialog.Destroy
func Destroy():
	self.ClearDictionary()
	if self.OnCloseEvent:
		if self.OnCloseEvent is Callable:
			self.OnCloseEvent.call()
		self.OnCloseEvent = null

		if self.needInputString:
			if self.editLine:
				var text = self.editLine.GetText()
				net.SendQuestInputStringPacket(text)

	self.imgTitle = null
	self.images = null
	self.eventCurtain = null
	self.board = null


# uiquest.py:370 QuestDialog.OnUpdate
func OnUpdate():
	if self.descIndex == null:
		return
	if self.skin == SKIN_CINEMA:
		event.UpdateEventSet(self.descIndex, 50, -(wndMgr.GetScreenHeight() - 44))
	elif self.skin == 3:
		if self.board:
			var pos = self.board.GetGlobalPosition()
			event.UpdateEventSet(self.descIndex, pos[0] + 20 + self.sx, -pos[1] - 20 - self.sy)
			event.SetEventSetWidth(self.descIndex, self.board.GetWidth() - 40)
	elif self.skin:
		if self.board:
			var pos = self.board.GetGlobalPosition()
			event.UpdateEventSet(self.descIndex, pos[0] + 20, -pos[1] - 20)
			event.SetEventSetWidth(self.descIndex, self.board.GetWidth() - 40)
	else:
		event.UpdateEventSet(self.descIndex, 0, 0)

	if TITLE_STATE_NONE != self.titleState:
		var curTime = app.GetTime()
		var elapsedTime = curTime - self.titleShowTime

		if TITLE_STATE_APPEAR == self.titleState:
			self.imgTitle.SetAlpha(elapsedTime * 2)
			if elapsedTime > 0.5:
				self.titleState = TITLE_STATE_SHOW
				self.titleShowTime = curTime
		elif TITLE_STATE_SHOW == self.titleState:
			if elapsedTime > 1.0:
				self.titleState = TITLE_STATE_DISAPPEAR
				self.titleShowTime = curTime
		elif TITLE_STATE_DISAPPEAR == self.titleState:
			self.imgTitle.SetAlpha(1.0 - elapsedTime * 2)
			if elapsedTime > 0.5:
				self.titleState = TITLE_STATE_NONE
				self.titleShowTime = curTime


# uiquest.py:412 QuestDialog.AddOnCloseEvent
func AddOnCloseEvent(f):
	if self.OnCloseEvent:
		var prev = self.OnCloseEvent
		self.OnCloseEvent = func():
			if prev is Callable:
				prev.call()
			if f is Callable:
				f.call()
	else:
		self.OnCloseEvent = f


# uiquest.py:418 QuestDialog.AddOnDoneEvent
func AddOnDoneEvent(f):
	QuestCurtainClass.OnDoneEventList.append(f)


# uiquest.py:421 QuestDialog.SetOnCloseEvent
func SetOnCloseEvent(f):
	self.OnCloseEvent = f


# uiquest.py:424 QuestDialog.SetEventSetPosition
func SetEventSetPosition(x, y):
	self.sx = x
	self.sy = y


# uiquest.py:428 QuestDialog.AdjustEventSetPosition
func AdjustEventSetPosition(x, y):
	self.sx += x
	self.sy += y


# uiquest.py:434 QuestDialog.MakeNextButton
func MakeNextButton(button_type):
	if SKIN_NONE == self.skin:
		return

	var yPos = event.GetEventSetLocalYPosition(self.descIndex)

	var b = BarButton.new()
	b.SetParent(self.board)

	if app.ENABLE_QUEST_WIDTH_EXPANSION:
		b.SetSize(280, 26)
		b.SetPosition(self.sx + UiUtil.div(self.board.GetWidth(), 2) - 140, self.sy + yPos)
	else:
		b.SetSize(100, 26)
		b.SetPosition(self.sx + UiUtil.div(self.board.GetWidth(), 2) - 50, self.sy + yPos)

	self.nextButtonType = button_type

	if event.BUTTON_TYPE_CANCEL == button_type:
		b.SetEvent(Callable(self, "__OnNextCancel"))
		b.SetText(localeInfo.Get("UI_CANCEL"))
	elif event.BUTTON_TYPE_DONE == button_type:
		b.SetEvent(Callable(self, "CloseSelf"))
		b.SetText(localeInfo.Get("UI_OK"))
	elif event.BUTTON_TYPE_NEXT == button_type:
		b.SetEvent(Callable(self, "__OnNextContinue"))
		b.SetText(localeInfo.Get("UI_NEXT"))
	b.Show()
	b.SetTextColor(0xffffffff)
	self.btnNext = b


func __OnNextCancel():
	event.SelectAnswer(self.descIndex, 254)
	self.OnCancel()


func __OnNextContinue():
	event.SelectAnswer(self.descIndex, 254)
	self.CloseSelf()


# uiquest.py:465 QuestDialog.MakeQuestion
func MakeQuestion(n):
	uiQuest.entire_questpage_number = UiUtil.div(n - 2, 7) + 1
	uiQuest.entire_questbutton_number = n

	if not self.board:
		return

	self.btnAnswer = []
	for i in range(n):
		self.btnAnswer.append(self.MakeEachButton(i))

	self.prevbutton = self.MakeNextPrevPageButton()
	if app.ENABLE_QUEST_WIDTH_EXPANSION:
		self.prevbutton.SetPosition(self.sx + UiUtil.div(self.board.GetWidth(), 2) - 340, self.sy + (event.GetLineCount(self.descIndex) + QUEST_BUTTON_MAX_NUM - 1) * 16 + 20 + 5)
	else:
		self.prevbutton.SetPosition(self.sx + UiUtil.div(self.board.GetWidth(), 2) - 164, self.sy + (event.GetLineCount(self.descIndex) + QUEST_BUTTON_MAX_NUM - 1) * 16 + 20 + 5)

	self.prevbutton.SetText(localeInfo.Get("UI_PREVPAGE"))
	self.prevbutton.SetEvent(Callable(self, "PrevQuestPageEvent"), 1, n)

	self.nextbutton = self.MakeNextPrevPageButton()
	if app.ENABLE_QUEST_WIDTH_EXPANSION:
		self.nextbutton.SetPosition(self.sx + UiUtil.div(self.board.GetWidth(), 2) + 288, self.sy + (event.GetLineCount(self.descIndex) + QUEST_BUTTON_MAX_NUM - 1) * 16 + 20 + 5)
	else:
		self.nextbutton.SetPosition(self.sx + UiUtil.div(self.board.GetWidth(), 2) + 112, self.sy + (event.GetLineCount(self.descIndex) + QUEST_BUTTON_MAX_NUM - 1) * 16 + 20 + 5)

	self.nextbutton.SetText(localeInfo.Get("UI_NEXTPAGE"))
	self.nextbutton.SetEvent(Callable(self, "NextQuestPageEvent"), 1, n)

	if uiQuest.cur_questpage_number != 1:
		uiQuest.cur_questpage_number = 1


# uiquest.py:499 QuestDialog.MakeEachButton
func MakeEachButton(i):
	var button
	if self.skin == 3:
		button = BarButton.new("TOP_MOST", 0x50000000, 0x50404040, 0x50606060)
		button.SetParent(self.board)
		if app.ENABLE_QUEST_WIDTH_EXPANSION:
			button.SetSize(560, 26)
			button.SetPosition(self.sx + UiUtil.div(self.board.GetWidth(), 2) - 280, self.sy + (event.GetLineCount(self.descIndex) + i * 2) * 16 + 20 + 5)
		else:
			button.SetSize(200, 26)
			button.SetPosition(self.sx + UiUtil.div(self.board.GetWidth(), 2) - 100, self.sy + (event.GetLineCount(self.descIndex) + i * 2) * 16 + 20 + 5)
		button.SetText("a")
		button.SetTextColor(0xff000000)
	else:
		var idx = i % 8
		button = BarButton.new("TOP_MOST")
		button.SetParent(self.board)
		if app.ENABLE_QUEST_WIDTH_EXPANSION:
			button.SetSize(560, 26)
			button.SetPosition(self.sx + UiUtil.div(self.board.GetWidth(), 2) - 280, self.sy + (event.GetLineCount(self.descIndex) + idx * 2) * 16 + 20 + 5)
		else:
			button.SetSize(200, 26)
			button.SetPosition(self.sx + UiUtil.div(self.board.GetWidth(), 2) - 100, self.sy + (event.GetLineCount(self.descIndex) + idx * 2) * 16 + 20 + 5)
		button.SetText("a")
		button.SetTextColor(0xffffffff)
	return button


# uiquest.py:525 QuestDialog.MakeNextPrevPageButton
func MakeNextPrevPageButton():
	var button = BarButton.new("TOP_MOST")
	button.SetParent(self.board)
	button.SetSize(52, 26)
	button.SetText("a")
	button.SetTextColor(0xffffffff)
	return button


# uiquest.py:533 QuestDialog.RefreshQuestPage
func RefreshQuestPage(n):
	var num = 0
	var Showing_button_inx = (uiQuest.cur_questpage_number - 1) * QUEST_BUTTON_MAX_NUM

	while num < n:
		if num >= Showing_button_inx and num < Showing_button_inx + QUEST_BUTTON_MAX_NUM:
			self.btnAnswer[num].Show()
		else:
			self.btnAnswer[num].Hide()
		num = num + 1

	if uiQuest.cur_questpage_number == 1:
		self.prevbutton.Hide()
		self.nextbutton.Show()
	elif uiQuest.cur_questpage_number == uiQuest.entire_questpage_number:
		self.prevbutton.Show()
		self.nextbutton.Hide()
	else:
		self.prevbutton.Show()
		self.nextbutton.Show()


# uiquest.py:556 QuestDialog.NextQuestPageEvent
func NextQuestPageEvent(one, n):
	uiQuest.cur_questpage_number = uiQuest.cur_questpage_number + one
	self.RefreshQuestPage(n)


# uiquest.py:561 QuestDialog.PrevQuestPageEvent
func PrevQuestPageEvent(one, n):
	uiQuest.cur_questpage_number = uiQuest.cur_questpage_number - one
	self.RefreshQuestPage(n)


# uiquest.py:566 QuestDialog.ClickAnswerEvent
func ClickAnswerEvent(ai):
	event.SelectAnswer(self.descIndex, ai)
	self.nextbutton = null
	self.prevbutton = null
	self.CloseSelf()


# uiquest.py:572 QuestDialog.AppendQuestion
func AppendQuestion(p_name, idx):
	if not self.btnAnswer:
		return

	var text_name = str(p_name)
	var posStartClose = text_name.find("#T#")
	var posEndClose = text_name.find("#t#")
	if posStartClose != -1 and posEndClose != -1:
		var closeName = text_name.substr(posStartClose + 3, posEndClose - (posStartClose + 3))
		var oldCloseName = "#T#" + closeName + "#t#"
		text_name = text_name.replace(oldCloseName, str(localeInfo.GetVariableValue(closeName)))

	self.btnAnswer[idx].SetText(text_name)
	self.btnAnswer[idx].SetEvent(Callable(self, "ClickAnswerEvent"), idx)

	var Showing_button_idx = (uiQuest.cur_questpage_number - 1) * QUEST_BUTTON_MAX_NUM
	if Showing_button_idx <= idx and idx < Showing_button_idx + QUEST_BUTTON_MAX_NUM:
		self.btnAnswer[idx].Show()
	else:
		self.btnAnswer[idx].Hide()
	if uiQuest.entire_questbutton_number >= QUEST_BUTTON_MAX_NUM:
		self.nextbutton.Show()


# uiquest.py:598 QuestDialog.FadeOut
func FadeOut(p_speed):
	self.eventCurtain.FadeOut(p_speed)


# uiquest.py:601 QuestDialog.FadeIn
func FadeIn(p_speed):
	self.eventCurtain.FadeIn(p_speed)


# uiquest.py:604 QuestDialog.WhiteOut
func WhiteOut(p_speed):
	self.eventCurtain.WhiteOut(p_speed)


# uiquest.py:607 QuestDialog.WhiteIn
func WhiteIn(p_speed):
	self.eventCurtain.WhiteIn(p_speed)


# uiquest.py:610 QuestDialog.DoneEvent
func DoneEvent():
	self.nextCurtainMode = -1
	if SKIN_NONE == self.skin or SKIN_CINEMA == self.skin:
		self.CloseSelf()


# uiquest.py:615 QuestDialog.__GetQuestImageFileName
func __GetQuestImageFileName(filename):
	var s = str(filename)
	if s.length() > 1:
		if s[1] != ":":
			s = QUEST_BOARD_IMAGE_DIR + s
	return s


# uiquest.py:623 QuestDialog.OnKeyDown
func OnKeyDown(key):
	if self.btnAnswer == null:
		if self.btnNext != null:
			if app.DIK_RETURN == key:
				self.OnPressEscapeKey()
			if app.DIK_UP == key or app.DIK_DOWN == key:
				self.btnNext.ShowToolTip()
		return true

	var f_idx = self.focusIndex
	var lastFocusIndex = f_idx
	var answerCount = self.btnAnswer.size()

	if app.DIK_DOWN == key:
		f_idx += 1
	if app.DIK_UP == key:
		f_idx -= 1
	if f_idx < 0:
		f_idx = answerCount - 1
	if f_idx >= answerCount:
		f_idx = 0

	self.focusIndex = f_idx

	var focusBtn = self.btnAnswer[f_idx]
	var lastFocusBtn = self.btnAnswer[lastFocusIndex]

	if f_idx != lastFocusIndex:
		focusBtn.ShowToolTip()
		lastFocusBtn.HideToolTip()

	if app.DIK_RETURN == key:
		focusBtn.CallEvent()

	return true


# uiquest.py:666 QuestDialog.OnPressEscapeKey
func OnPressEscapeKey():
	if self.descIndex == null:
		self.Hide()
		return false
	if self.btnNext != null:
		if event.BUTTON_TYPE_CANCEL == self.nextButtonType:
			event.SelectAnswer(self.descIndex, 254)
			self.OnCancel()
		elif event.BUTTON_TYPE_DONE == self.nextButtonType:
			self.CloseSelf()
		elif event.BUTTON_TYPE_NEXT == self.nextButtonType:
			event.SelectAnswer(self.descIndex, 254)
			self.CloseSelf()
	else:
		event.SelectAnswer(self.descIndex, uiQuest.entire_questbutton_number - 1)
		self.nextbutton = null
		self.prevbutton = null
		self.CloseSelf()
	return true


# uiquest.py:684 QuestDialog.OnIMEReturn
func OnIMEReturn():
	if self.needInputString:
		self.CloseSelf()
		return true
	return false


# uiquest.py:689 QuestDialog.OnIMEUpdate
func OnIMEUpdate():
	if not self.needInputString:
		return
	if not self.editLine:
		return
	self.editLine.OnIMEUpdate()


# uiquest.py:698 QuestDialog.OnInput
func OnInput():
	self.needInputString = true

	event.AddEventSetLocalYPosition(self.descIndex, 5 + 10)
	var yPos = event.GetEventSetLocalYPosition(self.descIndex)

	self.editSlot = ui.SlotBar.new()
	self.editSlot.SetSize(200, 18)
	self.editSlot.SetPosition(0, yPos)
	self.editSlot.SetParent(self.board)
	self.editSlot.SetWindowHorizontalAlignCenter()
	self.editSlot.Show()

	self.editLine = ui.EditLine.new()
	self.editLine.SetParent(self.editSlot)
	self.editLine.SetPosition(3, 3)
	self.editLine.SetSize(200, 17)
	self.editLine.SetMax(30)
	self.editLine.SetFocus()
	self.editLine.Show()

	event.AddEventSetLocalYPosition(self.descIndex, 25 + 10)

	self.MakeNextButton(event.BUTTON_TYPE_DONE)

	self.editLine.UpdateRect()
	self.editSlot.UpdateRect()
	self.board.UpdateRect()


# uiquest.py:728 QuestDialog.OnImage
func OnImage(x, y, filename, _desc = ""):
	var img_file = self.__GetQuestImageFileName(filename)
	var img = ui.MakeImageBox(self.board, img_file, x, y)
	if self.images != null:
		self.images.append(img)


# uiquest.py:739 QuestDialog.OnInsertItemIcon
func OnInsertItemIcon(p_type, idx, title, desc, index = 0, total = 1):
	if "item" != p_type:
		return

	item.SelectItem(idx)
	var filename = item.GetIconImageFileName()

	var underTitle = title
	var final_title = title
	var final_desc = desc

	if not final_title and not final_desc:
		final_title = item.GetItemName()
		var tempDesc = str(item.GetItemDescription())
		final_desc = ""
		var lineCount = grpText.GetSplitingTextLineCount(tempDesc, 25)
		for i in range(lineCount):
			final_desc += str(grpText.GetSplitingTextLine(tempDesc, 25, i)) + "/"
		if final_desc.length() > 0:
			final_desc = final_desc.substr(0, final_desc.length() - 1)

	self.OnInsertImage(filename, underTitle, final_title, final_desc, index, total)


# uiquest.py:765 QuestDialog.OnInsertImage
func OnInsertImage(filename, underTitle, title, desc, index = 0, total = 1):
	if index == 0:
		event.AddEventSetLocalYPosition(self.descIndex, 24)

	var y = event.GetEventSetLocalYPosition(self.descIndex)
	var boardPos = self.board.GetGlobalPosition()
	var yBoard = boardPos[1]

	var img = ToolTipImageBox.new()
	img.SetParent(self.board)
	img.LoadImage(filename)
	var pos_x = UiUtil.div(self.board.GetWidth() * (index + 1), total + 1) - UiUtil.div(img.GetWidth(), 2)
	img.SetPosition(pos_x, y)
	img.DestroyToolTip()
	if title and desc:
		img.CreateToolTip(self.board, title, desc, 0, yBoard + y + img.GetHeight())
	img.Show()
	if self.images != null:
		self.images.append(img)

	event.AddEventSetLocalYPosition(self.descIndex, img.GetHeight() - 20)

	if underTitle:
		event.AddEventSetLocalYPosition(self.descIndex, 3)
		event.InsertTextInline(self.descIndex, underTitle, UiUtil.div(self.board.GetWidth() * (index + 1), total + 1))
		if index != total - 1:
			event.AddEventSetLocalYPosition(self.descIndex, -(3 + 16))
	else:
		if index == total - 1:
			event.AddEventSetLocalYPosition(self.descIndex, 4)

	if index != total - 1:
		event.AddEventSetLocalYPosition(self.descIndex, -(img.GetHeight() - 20))


# uiquest.py:806 QuestDialog.OnSize
func OnSize(width, height):
	self.board.SetSize(width, height)


# uiquest.py:809 QuestDialog.OnTitleImage
func OnTitleImage(filename):
	var img = ui.ImageBox.new("TOP_MOST")
	img.SetWindowHorizontalAlignCenter()
	img.LoadImage(filename)
	img.SetPosition(0, wndMgr.GetScreenHeight() - UiUtil.div(75, 2) - UiUtil.div(32, 2))
	img.SetAlpha(0.0)
	img.Show()

	self.imgTitle = img
	self.titleState = TITLE_STATE_APPEAR
	self.titleShowTime = app.GetTime()


# uiquest.py:826 QuestDialog.OnLeftImage
func OnLeftImage(imgfile):
	var path = self.__GetQuestImageFileName(imgfile)
	if not self.imgLeft:
		self.imgLeft = ui.ExpandedImageBox.new("TOP_MOST")
		self.imgLeft.SetParent(self)
		self.imgLeft.SetPosition(0, 0)
		var bd = self.board
		var bpos = bd.GetLocalPosition()
		bd.SetPosition(160, bpos[1])
		if self.imgTop:
			var tpos = self.imgTop.GetLocalPosition()
			self.imgTop.SetPosition(160, tpos[1])

	self.imgLeft.LoadImage(path)
	self.imgLeft.SetSize(400, 450)
	self.imgLeft.SetOrigin(UiUtil.div(self.imgLeft.GetWidth(), 2), UiUtil.div(self.imgLeft.GetHeight(), 2))
	self.imgLeft.Show()


# uiquest.py:849 QuestDialog.OnTopImage
func OnTopImage(imgfile):
	var path = self.__GetQuestImageFileName(imgfile)
	var bd = self.board
	var bpos = bd.GetLocalPosition()
	var bx = bpos[0]
	if not self.imgTop:
		self.imgTop = ui.ExpandedImageBox.new("TOP_MOST")
		self.imgTop.SetParent(self)
		bd.SetPosition(bx, 190)
		self.imgTop.SetPosition(bx, 10)

	self.imgTop.LoadImage(path)
	var h = self.imgTop.GetHeight()
	if h > 170:
		bd.SetPosition(bx, 20 + h)
		bd.SetSize(350, 420 - h)
		self.imgTop.SetSize(350, h)
	else:
		self.imgTop.SetSize(350, 170)
		bd.SetPosition(bx, 190)
		bd.SetSize(350, 250)
	self.imgTop.SetOrigin(UiUtil.div(self.imgTop.GetWidth(), 2), UiUtil.div(self.imgTop.GetHeight(), 2))
	self.imgTop.Show()


# uiquest.py:878 QuestDialog.OnBackgroundImage
func OnBackgroundImage(imgfile):
	var path = self.__GetQuestImageFileName(imgfile)
	var c = self.board
	var w = c.GetWidth()
	var h = c.GetHeight()
	var ppos = c.GetLocalPosition()
	var px = ppos[0]
	var py = ppos[1]
	if not self.imgBackground:
		self.imgBackground = ui.ExpandedImageBox.new("TOP_MOST")
		self.imgBackground.SetParent(c)
		self.imgBackground.SetPosition(0, 0)
	self.imgBackground.LoadImage(path)
	var iw = self.imgBackground.GetWidth()
	var ih = self.imgBackground.GetHeight()
	if self.skin == 3:
		iw = 256
		ih = 333
		self.imgBackground.SetSize(iw, ih)
	if w < iw:
		px -= UiUtil.div(iw - w, 2)
		c.SetPosition(px, py)
		w = iw
	if h < ih:
		py -= UiUtil.div(ih - h, 2)
		c.SetPosition(px, py)
		h = ih
	if self.skin == 3:
		w = 256
		h = 333
		self.sx = 0
		self.sy = 100

	c.SetSize(w, h)
	c.HideInternal()

	c.SetWindowHorizontalAlignCenter()
	c.SetWindowVerticalAlignCenter()

	c.SetPosition(0, 0)
	if self.skin == 3:
		c.SetPosition(-190, 0)

	self.imgBackground.SetWindowHorizontalAlignCenter()
	self.imgBackground.SetWindowVerticalAlignCenter()
	self.imgBackground.SetPosition(0, 0)
	self.imgBackground.Show()
