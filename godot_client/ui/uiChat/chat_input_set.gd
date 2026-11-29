extends "res://ui/ui/window.gd"
## Port of `ChatInputSet` from `client/root/uichat.py:409`.


const ChatModeButton = preload("res://ui/uiChat/chat_mode_button.gd")
const ChatLine = preload("res://ui/uiChat/chat_line.gd")

var CHAT_OUTLINE_COLOR = 0
var chatModeButton = null
var chatLine = null
var btnSend = null


# uichat.py:413 __init__
func _init() -> void:
	super._init()
	CHAT_OUTLINE_COLOR = grp.GenerateColor(1.0, 1.0, 1.0, 1.0)
	SetWindowName("ChatInputSet")
	uiChat.InsertChatInputSetWindow(self)
	__Create()


# uichat.py:423 __Create
func __Create():
	chatModeButton = ChatModeButton.new()
	chatModeButton.SetParent(self)
	chatModeButton.SetSize(40, 17)
	chatModeButton.SetText(localeInfo.Get("CHAT_NORMAL"))
	chatModeButton.SetPosition(7, 2)
	chatModeButton.SAFE_SetEvent(Callable(self, "OnChangeChatMode"))

	chatLine = ChatLine.new()
	chatLine.SetParent(self)
	chatLine.SetMax(512)
	chatLine.SetUserMax(76)
	chatLine.SetText("")
	chatLine.SAFE_SetTabEvent(Callable(self, "OnChangeChatMode"))
	chatLine.x = 0
	chatLine.y = 0
	chatLine.width = 0
	chatLine.height = 0

	btnSend = ui.Button_.new()
	btnSend.SetParent(self)
	btnSend.SetUpVisual("d:/ymir work/ui/game/taskbar/Send_Chat_Button_01.sub")
	btnSend.SetOverVisual("d:/ymir work/ui/game/taskbar/Send_Chat_Button_02.sub")
	btnSend.SetDownVisual("d:/ymir work/ui/game/taskbar/Send_Chat_Button_03.sub")
	btnSend.SetToolTipText(localeInfo.Get("CHAT_SEND_CHAT"))
	btnSend.SAFE_SetEvent(Callable(chatLine, "OnIMEReturn"))


# uichat.py:454 Destroy
func Destroy():
	chatModeButton = null
	chatLine = null
	btnSend = null


# uichat.py:459 Open
func Open():
	chatLine.Show()
	chatLine.SetPosition(57, 5)
	chatLine.SetFocus()
	chatLine.OpenChat()

	chatModeButton.SetPosition(7, 2)
	chatModeButton.Show()

	btnSend.Show()
	Show()

	RefreshPosition()
	return true


# uichat.py:474 Close
func Close():
	chatLine.KillFocus()
	chatLine.Hide()
	chatModeButton.Hide()
	btnSend.Hide()
	Hide()
	return true


# uichat.py:482 SetEscapeEvent
func SetEscapeEvent(ev):
	chatLine.SetEscapeEvent(ev)


# uichat.py:485 SetReturnEvent
func SetReturnEvent(ev):
	chatLine.SetReturnEvent(ev)


# uichat.py:488 OnChangeChatMode
func OnChangeChatMode():
	uiChat.RefreshChatMode()


# uichat.py:491 OnRefreshChatMode
func OnRefreshChatMode():
	chatLine.ChangeChatMode()
	chatModeButton.SetText(chatLine.GetCurrentChatModeName())


# uichat.py:495 SetChatFocus
func SetChatFocus():
	chatLine.SetFocus()


# uichat.py:498 KillChatFocus
func KillChatFocus():
	chatLine.KillFocus()


# uichat.py:501 SetChatMax
func SetChatMax(pMax):
	chatLine.SetUserMax(pMax)


# uichat.py:504 RefreshPosition
func RefreshPosition():
	if localeInfo.IsARABIC():
		chatLine.SetSize(GetWidth() - 93 - 25, 18)
	else:
		chatLine.SetSize(GetWidth() - 93 - 25, 13)
	btnSend.SetPosition(GetWidth() - 25, 2)
	var r = chatLine.GetRect()
	chatLine.x = r[0]
	chatLine.y = r[1]
	chatLine.width = r[2]
	chatLine.height = r[3]


# uichat.py:514 BindInterface
func BindInterface(pInterface):
	chatLine.BindInterface(pInterface)


# uichat.py:517 OnRender
func OnRender():
	var r = chatLine.GetRect()
	ui.RenderRoundBox(r[0] - 4, r[1] - 3, r[2] + 7, r[3] + 4, CHAT_OUTLINE_COLOR)
