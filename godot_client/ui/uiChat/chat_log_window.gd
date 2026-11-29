extends "res://ui/ui/window.gd"
## Port of `ChatLogWindow` from `client/root/uichat.py:871`.

const ChatInputSet = preload("res://ui/uiChat/chat_input_set.gd")

const BLOCK_WIDTH = 32
const CHAT_LOG_WINDOW_MINIMUM_WIDTH = 450
const CHAT_LOG_WINDOW_MINIMUM_HEIGHT = 120


# uichat.py:889 ResizeButton
class ResizeButton extends "res://ui/ui/drag_button.gd":

	func _init() -> void:
		super._init()

	func OnMouseOverIn():
		app.SetCursor(app.HVSIZE)

	func OnMouseOverOut():
		app.SetCursor(app.NORMAL)


var CHAT_MODE_NAME = []
var CHAT_MODE_INDEX = []

var allChatMode = true
var chatInputSet = null
var chatID = 0
var imgLeft = null
var imgCenter = null
var imgRight = null
var btnClose = null
var btnSizing = null
var titleName = null
var btnAll = null
var modeButtonList = []
var scrollBar = null
var scrollBarPos = 1.0
var interface = null


# uichat.py:903 __init__
func _init() -> void:
	super._init()
	CHAT_MODE_NAME = [
		localeInfo.Get("CHAT_NORMAL"),
		localeInfo.Get("CHAT_PARTY"),
		localeInfo.Get("CHAT_GUILD"),
		localeInfo.Get("CHAT_SHOUT"),
		localeInfo.Get("CHAT_INFORMATION"),
		localeInfo.Get("CHAT_NOTICE"),
	]
	CHAT_MODE_INDEX = [
		chat.CHAT_TYPE_TALKING,
		chat.CHAT_TYPE_PARTY,
		chat.CHAT_TYPE_GUILD,
		chat.CHAT_TYPE_SHOUT,
		chat.CHAT_TYPE_INFO,
		chat.CHAT_TYPE_NOTICE,
	]
	if app.ENABLE_DICE_SYSTEM:
		# Disabled in Reference client (ENABLE_DICE_SYSTEM == 0); CHAT_TYPE_DICE_INFO not exported.
		pass

	allChatMode = true
	chatInputSet = null

	AddFlag("float")
	AddFlag("movable")
	SetWindowName("ChatLogWindow")
	__CreateChatInputSet()
	__CreateWindow()
	__CreateButton()
	__CreateScrollBar()

	chatID = chat.CreateChatSet(chat.CHAT_SET_LOG_WINDOW)
	chat.SetBoardState(chatID, chat.BOARD_STATE_LOG)
	for i in CHAT_MODE_INDEX:
		chat.EnableChatMode(chatID, i)

	SetPosition(20, 20)
	SetSize(CHAT_LOG_WINDOW_MINIMUM_WIDTH, CHAT_LOG_WINDOW_MINIMUM_HEIGHT)
	btnSizing.SetPosition(CHAT_LOG_WINDOW_MINIMUM_WIDTH - btnSizing.GetWidth(), CHAT_LOG_WINDOW_MINIMUM_HEIGHT - btnSizing.GetHeight() + 2)
	OnResize()


# uichat.py:928 __CreateChatInputSet
func __CreateChatInputSet():
	chatInputSet = ChatInputSet.new()
	chatInputSet.SetParent(self)
	chatInputSet.SetEscapeEvent(Callable(self, "Close"))
	chatInputSet.SetWindowVerticalAlignBottom()
	chatInputSet.Open()


# uichat.py:936 __CreateWindow
func __CreateWindow():
	imgLeft = ui.ImageBox.new()
	imgLeft.AddFlag("not_pick")
	imgLeft.SetParent(self)

	imgCenter = ui.ExpandedImageBox.new()
	imgCenter.AddFlag("not_pick")
	imgCenter.SetParent(self)

	imgRight = ui.ImageBox.new()
	imgRight.AddFlag("not_pick")
	imgRight.SetParent(self)

	if localeInfo.IsARABIC():
		imgLeft.LoadImage("locale/ae/ui/pattern/titlebar_left.tga")
		imgCenter.LoadImage("locale/ae/ui/pattern/titlebar_center.tga")
		imgRight.LoadImage("locale/ae/ui/pattern/titlebar_right.tga")
	else:
		imgLeft.LoadImage("d:/ymir work/ui/pattern/chatlogwindow_titlebar_left.tga")
		imgCenter.LoadImage("d:/ymir work/ui/pattern/chatlogwindow_titlebar_middle.tga")
		imgRight.LoadImage("d:/ymir work/ui/pattern/chatlogwindow_titlebar_right.tga")

	imgLeft.Show()
	imgCenter.Show()
	imgRight.Show()

	btnClose = ui.Button_.new()
	btnClose.SetParent(self)
	btnClose.SetUpVisual("d:/ymir work/ui/public/close_button_01.sub")
	btnClose.SetOverVisual("d:/ymir work/ui/public/close_button_02.sub")
	btnClose.SetDownVisual("d:/ymir work/ui/public/close_button_03.sub")
	btnClose.SetToolTipText(localeInfo.Get("UI_CLOSE"), 0, -23)
	btnClose.SetEvent(Callable(self, "Close"))
	btnClose.Show()

	btnSizing = ResizeButton.new()
	btnSizing.SetParent(self)
	btnSizing.SetMoveEvent(Callable(self, "OnResize"))
	btnSizing.SetSize(16, 16)
	btnSizing.Show()

	titleName = ui.TextLine_.new()
	titleName.SetParent(self)
	if localeInfo.IsARABIC():
		titleName.SetPosition(GetWidth() - 20, 6)
	else:
		titleName.SetPosition(20, 6)
	titleName.SetText(localeInfo.Get("CHAT_LOG_TITLE"))
	titleName.Show()


# uichat.py:995 __CreateButton
func __CreateButton():
	var bx = 20 if localeInfo.IsARABIC() else 13

	btnAll = ui.RadioButton.new()
	btnAll.SetParent(self)
	btnAll.SetPosition(bx, 24)
	btnAll.SetUpVisual("d:/ymir work/ui/public/xsmall_button_01.sub")
	btnAll.SetOverVisual("d:/ymir work/ui/public/xsmall_button_02.sub")
	btnAll.SetDownVisual("d:/ymir work/ui/public/xsmall_button_03.sub")
	btnAll.SetText(localeInfo.Get("CHAT_ALL"))
	btnAll.SetEvent(Callable(self, "ToggleAllChatMode"))
	btnAll.Down()
	btnAll.Show()

	var x = bx + 48
	var i = 0
	modeButtonList = []
	for mName in CHAT_MODE_NAME:
		var btn = ui.ToggleButton.new()
		btn.SetParent(self)
		btn.SetPosition(x, 24)
		btn.SetUpVisual("d:/ymir work/ui/public/xsmall_button_01.sub")
		btn.SetOverVisual("d:/ymir work/ui/public/xsmall_button_02.sub")
		btn.SetDownVisual("d:/ymir work/ui/public/xsmall_button_03.sub")
		btn.SetText(mName)
		btn.Show()

		var mode = CHAT_MODE_INDEX[i]
		btn.SetToggleUpEvent(Callable(self, "ToggleChatMode").bind(mode))
		btn.SetToggleDownEvent(Callable(self, "ToggleChatMode").bind(mode))
		modeButtonList.append(btn)

		x += 48
		i += 1


# uichat.py:1035 __CreateScrollBar
func __CreateScrollBar():
	scrollBar = ui.SmallThinScrollBar.new()
	scrollBar.SetParent(self)
	scrollBar.Show()
	scrollBar.SetScrollEvent(Callable(self, "OnScroll"))
	scrollBarPos = 1.0


# uichat.py:1046 Destroy
func Destroy():
	imgLeft = null
	imgCenter = null
	imgRight = null
	btnClose = null
	btnSizing = null
	modeButtonList = []
	scrollBar = null
	chatInputSet = null


# uichat.py:1056 ToggleAllChatMode
func ToggleAllChatMode():
	if allChatMode:
		return
	allChatMode = true
	for i in CHAT_MODE_INDEX:
		chat.EnableChatMode(chatID, i)
	for btn in modeButtonList:
		btn.SetUp()


# uichat.py:1067 ToggleChatMode
func ToggleChatMode(mode):
	if allChatMode:
		allChatMode = false
		for i in CHAT_MODE_INDEX:
			chat.DisableChatMode(chatID, i)
		chat.EnableChatMode(chatID, mode)
		btnAll.SetUp()
	else:
		chat.ToggleChatMode(chatID, mode)
		if app.FIX_CHAT_HISTORY_UPDATE:
			var res = chat.GetChatMode(chatID)
			if not res[0]:
				btnAll.Down()
				ToggleAllChatMode()


# uichat.py:1082 SetSize
func SetSize(width, height):
	imgCenter.SetRenderingRect(0.0, 0.0, float((width - BLOCK_WIDTH * 2) - BLOCK_WIDTH) / float(BLOCK_WIDTH), 0.0)
	imgCenter.SetPosition(BLOCK_WIDTH, 0)
	imgRight.SetPosition(width - BLOCK_WIDTH, 0)

	if localeInfo.IsARABIC():
		titleName.SetPosition(GetWidth() - 20, 3)
		btnClose.SetPosition(3, 3)
		scrollBar.SetPosition(1, 45)
	else:
		btnClose.SetPosition(width - btnClose.GetWidth() - 5, 5)
		scrollBar.SetPosition(width - 15, 45)

	scrollBar.SetScrollBarSize(height - 45 - 12)
	scrollBar.SetPos(scrollBarPos)
	super.SetSize(width, height)


# uichat.py:1099 Open
func Open():
	OnResize()
	chatInputSet.SetChatFocus()
	Show()


# uichat.py:1104 Close
func Close():
	if chatInputSet != null:
		chatInputSet.KillChatFocus()
	Hide()


# uichat.py:1109 OnResize
func OnResize():
	var pos = btnSizing.GetLocalPosition()
	var x = pos[0]
	var y = pos[1]
	var width = btnSizing.GetWidth()
	var height = btnSizing.GetHeight()

	if x < CHAT_LOG_WINDOW_MINIMUM_WIDTH - width:
		btnSizing.SetPosition(CHAT_LOG_WINDOW_MINIMUM_WIDTH - width, y)
		return
	if y < CHAT_LOG_WINDOW_MINIMUM_HEIGHT - height:
		btnSizing.SetPosition(x, CHAT_LOG_WINDOW_MINIMUM_HEIGHT - height)
		return

	scrollBar.LockScroll()
	SetSize(x + width, y + height)
	scrollBar.UnlockScroll()

	if localeInfo.IsARABIC():
		chatInputSet.SetPosition(20, 25)
	else:
		chatInputSet.SetPosition(0, 25)

	chatInputSet.SetSize(GetWidth() - 20, 20)
	chatInputSet.RefreshPosition()
	chatInputSet.SetChatMax(GetWidth() / 8)


# uichat.py:1134 OnScroll
func OnScroll():
	scrollBarPos = scrollBar.GetPos()
	chat.SetEndPos(chatID, scrollBarPos)


# uichat.py:1143 OnRender
func OnRender():
	var r = GetRect()
	var x = r[0]
	var y = r[1]
	var width = r[2]
	var height = r[3]

	if localeInfo.IsARABIC():
		grp.SetColor(0x77000000)
		grp.RenderBar(x + 2, y + 45, 13, height - 45)
	else:
		grp.SetColor(0x77000000)
		grp.RenderBar(x + width - 15, y + 45, 13, height - 45)

	grp.SetColor(0x77000000)
	grp.RenderBar(x, y, width, height)
	grp.SetColor(0x77000000)
	grp.RenderBox(x, y, width - 2, height)
	grp.SetColor(0x77000000)
	grp.RenderBox(x + 1, y + 1, width - 2, height)

	grp.SetColor(0xff989898)
	grp.RenderLine(x + width - 13, y + height - 1, 11, -11)
	grp.RenderLine(x + width - 9, y + height - 1, 7, -7)
	grp.RenderLine(x + width - 5, y + height - 1, 3, -3)

	chat.ArrangeShowingChat(chatID)
	if localeInfo.IsARABIC():
		chat.SetPosition(chatID, x + width - 10, y + height - 25)
	else:
		chat.SetPosition(chatID, x + 10, y + height - 25)
	chat.SetHeight(chatID, height - 45 - 25)
	chat.Update(chatID)
	chat.Render(chatID)


# uichat.py:1190 OnPressEscapeKey
func OnPressEscapeKey():
	Close()
	return true


# uichat.py:1194 BindInterface
func BindInterface(pInterface):
	interface = pInterface


# uichat.py:1197 OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var hyperlink = ui.GetHyperlink()
	if hyperlink:
		if app.IsPressed(app.DIK_LALT):
			var link = chat.GetLinkFromHyperlink(hyperlink)
			ime.PasteString(link)
		else:
			interface.MakeHyperlinkTooltip(hyperlink)
