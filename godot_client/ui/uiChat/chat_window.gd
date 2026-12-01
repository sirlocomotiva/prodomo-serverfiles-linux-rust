extends "res://ui/ui/window.gd"
## Port of `ChatWindow` from `client/root/uichat.py:522`.

const ChatInputSet = preload("res://ui/uiChat/chat_input_set.gd")

const EDIT_LINE_HEIGHT = 25
const CHAT_WINDOW_WIDTH = 600


# uichat.py:532 ChatBackBoard
class ChatBackBoard extends "res://ui/ui/window.gd":
	func _init() -> void:
		super._init()


# uichat.py:538 ChatButton
class ChatButton extends "res://ui/ui/drag_button.gd":

	var topFlag = false
	var owner = null

	func _init() -> void:
		super._init()
		AddFlag("float")
		AddFlag("movable")
		AddFlag("restrict_x")
		topFlag = false
		SetWindowName("ChatWindow:ChatButton")

	func SetOwner(pOwner):
		owner = pOwner

	func OnMouseOverIn():
		app.SetCursor(app.VSIZE)

	func OnMouseOverOut():
		app.SetCursor(app.NORMAL)

	func OnTop():
		if topFlag:
			return
		topFlag = true
		if owner != null:
			owner.SetTop()
		topFlag = false


var BOARD_START_COLOR = 0
var BOARD_END_COLOR = 0
var BOARD_MIDDLE_COLOR = 0
var CHAT_OUTLINE_COLOR = 0

var boardState = 0
var chatID = 0
var xBar = 0
var yBar = 0
var widthBar = 0
var heightBar = 0
var curHeightBar = 0
var visibleLineCount = 0
var scrollBarPos = 1.0
var scrollLock = false

var chatInputSet = null
var btnSendWhisper = null
var btnChatLog = null
var btnChatSizing = null
var imgChatBarLeft = null
var imgChatBarRight = null
var imgChatBarMiddle = null
var scrollBar = null


# uichat.py:569 __init__
func _init() -> void:
	super._init()
	BOARD_START_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 0.0)
	BOARD_END_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 0.8)
	BOARD_MIDDLE_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 0.5)
	CHAT_OUTLINE_COLOR = grp.GenerateColor(1.0, 1.0, 1.0, 1.0)

	AddFlag("float")
	SetWindowName("ChatWindow")
	__RegisterChatColorDict()

	boardState = chat.BOARD_STATE_VIEW
	chatID = chat.CreateChatSet(chat.CHAT_SET_CHAT_WINDOW)
	chat.SetBoardState(chatID, chat.BOARD_STATE_VIEW)

	xBar = 0
	yBar = 0
	widthBar = 0
	heightBar = 0
	curHeightBar = 0
	visibleLineCount = 0
	scrollBarPos = 1.0
	scrollLock = false

	chatInputSet = ChatInputSet.new()
	chatInputSet.SetParent(self)
	chatInputSet.SetEscapeEvent(Callable(self, "CloseChat"))
	chatInputSet.SetReturnEvent(Callable(self, "CloseChat"))
	chatInputSet.SetSize(550, 25)

	btnSendWhisper = ui.Button_.new()
	btnSendWhisper.SetParent(self)
	btnSendWhisper.SetUpVisual("d:/ymir work/ui/game/taskbar/Send_Whisper_Button_01.sub")
	btnSendWhisper.SetOverVisual("d:/ymir work/ui/game/taskbar/Send_Whisper_Button_02.sub")
	btnSendWhisper.SetDownVisual("d:/ymir work/ui/game/taskbar/Send_Whisper_Button_03.sub")
	btnSendWhisper.SetToolTipText(localeInfo.Get("CHAT_SEND_MEMO"))
	btnSendWhisper.Hide()

	btnChatLog = ui.Button_.new()
	btnChatLog.SetParent(self)
	btnChatLog.SetUpVisual("d:/ymir work/ui/game/taskbar/Open_Chat_Log_Button_01.sub")
	btnChatLog.SetOverVisual("d:/ymir work/ui/game/taskbar/Open_Chat_Log_Button_02.sub")
	btnChatLog.SetDownVisual("d:/ymir work/ui/game/taskbar/Open_Chat_Log_Button_03.sub")
	btnChatLog.SetToolTipText(localeInfo.Get("CHAT_LOG"))
	btnChatLog.Hide()

	btnChatSizing = ChatButton.new()
	btnChatSizing.SetOwner(self)
	btnChatSizing.SetMoveEvent(Callable(self, "Refresh"))
	btnChatSizing.Hide()

	imgChatBarLeft = ui.ImageBox.new()
	imgChatBarLeft.SetParent(btnChatSizing)
	imgChatBarLeft.AddFlag("not_pick")
	imgChatBarLeft.LoadImage("d:/ymir work/ui/pattern/chat_bar_left.tga")
	imgChatBarLeft.Show()

	imgChatBarRight = ui.ImageBox.new()
	imgChatBarRight.SetParent(btnChatSizing)
	imgChatBarRight.AddFlag("not_pick")
	imgChatBarRight.LoadImage("d:/ymir work/ui/pattern/chat_bar_right.tga")
	imgChatBarRight.Show()

	imgChatBarMiddle = ui.ExpandedImageBox.new()
	imgChatBarMiddle.SetParent(btnChatSizing)
	imgChatBarMiddle.AddFlag("not_pick")
	imgChatBarMiddle.LoadImage("d:/ymir work/ui/pattern/chat_bar_middle.tga")
	imgChatBarMiddle.Show()

	scrollBar = ui.ScrollBar_.new()
	scrollBar.AddFlag("float")
	scrollBar.SetScrollEvent(Callable(self, "OnScroll"))

	Refresh()
	chatInputSet.RefreshPosition()


# uichat.py:650 __RegisterChatColorDict
func __RegisterChatColorDict():
	var colorDict = {
		chat.CHAT_TYPE_TALKING: colorInfo.CHAT_RGB_TALK,
		chat.CHAT_TYPE_INFO: colorInfo.CHAT_RGB_INFO,
		chat.CHAT_TYPE_NOTICE: colorInfo.CHAT_RGB_NOTICE,
		chat.CHAT_TYPE_PARTY: colorInfo.CHAT_RGB_PARTY,
		chat.CHAT_TYPE_GUILD: colorInfo.CHAT_RGB_GUILD,
		chat.CHAT_TYPE_COMMAND: colorInfo.CHAT_RGB_COMMAND,
		chat.CHAT_TYPE_SHOUT: colorInfo.CHAT_RGB_SHOUT,
		chat.CHAT_TYPE_WHISPER: colorInfo.CHAT_RGB_WHISPER,
	}
	if app.ENABLE_DICE_SYSTEM:
		# Disabled in Reference client (ENABLE_DICE_SYSTEM == 0); CHAT_TYPE_DICE_INFO not exported.
		pass
	for cType in colorDict:
		var rgb = colorDict[cType]
		chat.SetChatColor(cType, rgb[0], rgb[1], rgb[2])


# uichat.py:669 Destroy
func Destroy():
	Hide()
	if chatInputSet != null:
		chatInputSet.Destroy()
		chatInputSet = null
	btnSendWhisper = null
	btnChatLog = null
	btnChatSizing = null
	if hWnd != null:
		wndMgr.Destroy(hWnd)
		hWnd = null

# uichat.py:679 OpenChat
func OpenChat():
	SetSize(CHAT_WINDOW_WIDTH, 25)
	chat.SetBoardState(chatID, chat.BOARD_STATE_EDIT)
	boardState = chat.BOARD_STATE_EDIT

	var r = GetRect()
	var x = r[0]
	var y = r[1]
	var width = r[2]
	var bpos = btnChatSizing.GetGlobalPosition()
	var btnY = bpos[1]

	if localeInfo.IsARABIC():
		chat.SetPosition(chatID, x + width - 10, y)
	else:
		chat.SetPosition(chatID, x + 10, y)

	chat.SetHeight(chatID, y - btnY - EDIT_LINE_HEIGHT + 100)

	if IsShow():
		btnChatSizing.Show()

	Refresh()

	btnSendWhisper.SetPosition(GetWidth() - 50, 2)
	btnSendWhisper.Show()

	btnChatLog.SetPosition(GetWidth() - 25, 2)
	btnChatLog.Show()

	chatInputSet.Open()
	chatInputSet.SetTop()
	SetTop()


# uichat.py:709 CloseChat
func CloseChat():
	chat.SetBoardState(chatID, chat.BOARD_STATE_VIEW)
	boardState = chat.BOARD_STATE_VIEW

	var r = GetRect()
	var x = r[0]
	var y = r[1]
	var width = r[2]

	if localeInfo.IsARABIC():
		chat.SetPosition(chatID, x + width - 10, y + EDIT_LINE_HEIGHT)
	else:
		chat.SetPosition(chatID, x + 10, y + EDIT_LINE_HEIGHT)

	SetSize(CHAT_WINDOW_WIDTH, 0)

	chatInputSet.Close()
	btnSendWhisper.Hide()
	btnChatLog.Hide()
	btnChatSizing.Hide()
	Refresh()


# uichat.py:730 SetSendWhisperEvent
func SetSendWhisperEvent(ev):
	btnSendWhisper.SetEvent(ev)


# uichat.py:733 SetOpenChatLogEvent
func SetOpenChatLogEvent(ev):
	btnChatLog.SetEvent(ev)


# uichat.py:736 IsEditMode
func IsEditMode():
	return chat.BOARD_STATE_EDIT == boardState


# uichat.py:742 __RefreshSizingBar
func __RefreshSizingBar():
	if btnChatSizing == null:
		return
	var r = GetRect()
	var x = r[0]
	var width = r[2]
	var gpos = btnChatSizing.GetGlobalPosition()
	btnChatSizing.SetPosition(x, gpos[1])
	btnChatSizing.SetSize(width, 22)
	imgChatBarLeft.SetPosition(0, 0)
	imgChatBarRight.SetPosition(width - 64, 0)
	imgChatBarMiddle.SetPosition(64, 0)
	imgChatBarMiddle.SetRenderingRect(0.0, 0.0, float(width - 128) / 64.0 - 1.0, 0.0)


# uichat.py:752 SetPosition
func SetPosition(x, y, flag = false):
	super.SetPosition(x, y, flag)
	__RefreshSizingBar()


# uichat.py:756 SetSize
func SetSize(width, height):
	super.SetSize(width, height)
	__RefreshSizingBar()


# uichat.py:760 SetHeight
func SetHeight(height):
	var gpos = btnChatSizing.GetGlobalPosition()
	btnChatSizing.SetPosition(gpos[0], wndMgr.GetScreenHeight() - height)


# uichat.py:766 Refresh
func Refresh():
	if boardState == chat.BOARD_STATE_EDIT:
		RefreshBoardEditState()
	elif boardState == chat.BOARD_STATE_VIEW:
		RefreshBoardViewState()


# uichat.py:772 RefreshBoardEditState
func RefreshBoardEditState():
	if btnChatSizing == null:
		return
	var r = GetRect()
	var x = r[0]
	var y = r[1]
	var width = r[2]
	var bpos = btnChatSizing.GetGlobalPosition()
	var btnX = bpos[0]
	var btnY = bpos[1]

	xBar = x
	yBar = btnY
	widthBar = width
	heightBar = y - btnY + EDIT_LINE_HEIGHT
	curHeightBar = heightBar

	if localeInfo.IsARABIC():
		chat.SetPosition(chatID, x + width - 10, y)
	else:
		chat.SetPosition(chatID, x + 10, y)

	chat.SetHeight(chatID, y - btnY - EDIT_LINE_HEIGHT)
	chat.ArrangeShowingChat(chatID)

	if btnY > y:
		btnChatSizing.SetPosition(btnX, y)
		heightBar = EDIT_LINE_HEIGHT


# uichat.py:795 RefreshBoardViewState
func RefreshBoardViewState():
	if btnChatSizing == null:
		return
	var r = GetRect()
	var x = r[0]
	var y = r[1]
	var width = r[2]
	var bpos = btnChatSizing.GetGlobalPosition()
	var btnY = bpos[1]
	var textAreaHeight = visibleLineCount * chat.GetLineStep(chatID)

	if localeInfo.IsARABIC():
		chat.SetPosition(chatID, x + width - 10, y + EDIT_LINE_HEIGHT)
	else:
		chat.SetPosition(chatID, x + 10, y + EDIT_LINE_HEIGHT)

	chat.SetHeight(chatID, y - btnY - EDIT_LINE_HEIGHT + 100)

	if boardState == chat.BOARD_STATE_EDIT:
		textAreaHeight += 45
	elif visibleLineCount != 0:
		textAreaHeight += 20

	xBar = x
	yBar = y + EDIT_LINE_HEIGHT - textAreaHeight
	widthBar = width
	heightBar = textAreaHeight
	scrollBar.Hide()


# uichat.py:821 OnUpdate
func OnUpdate():
	if boardState == chat.BOARD_STATE_EDIT:
		chat.Update(chatID)
	elif boardState == chat.BOARD_STATE_VIEW:
		if systemSetting.IsViewChat():
			chat.Update(chatID)


# uichat.py:828 OnRender
func OnRender():
	if chat.GetVisibleLineCount(chatID) != visibleLineCount:
		visibleLineCount = chat.GetVisibleLineCount(chatID)
		Refresh()

	if curHeightBar != heightBar:
		curHeightBar += (heightBar - curHeightBar) / 10

	if boardState == chat.BOARD_STATE_EDIT:
		grp.SetColor(BOARD_MIDDLE_COLOR)
		grp.RenderBar(xBar, yBar + (heightBar - curHeightBar) + 10, widthBar, curHeightBar)
		chat.Render(chatID)
	elif boardState == chat.BOARD_STATE_VIEW:
		if systemSetting.IsViewChat():
			grp.RenderGradationBar(xBar, yBar + (heightBar - curHeightBar), widthBar, curHeightBar, BOARD_START_COLOR, BOARD_END_COLOR)
			chat.Render(chatID)


# uichat.py:847 OnTop
func OnTop():
	if btnChatSizing != null:
		btnChatSizing.SetTop()
	if scrollBar != null:
		scrollBar.SetTop()

# uichat.py:851 OnScroll
func OnScroll():
	if not scrollLock:
		scrollBarPos = scrollBar.GetPos()
	chat.SetEndPos(chatID, scrollBarPos)


# uichat.py:861 OnChangeChatMode
func OnChangeChatMode():
	chatInputSet.OnChangeChatMode()


# uichat.py:864 SetChatFocus
func SetChatFocus():
	chatInputSet.SetChatFocus()


# uichat.py:867 BindInterface
func BindInterface(pInterface):
	chatInputSet.BindInterface(pInterface)
