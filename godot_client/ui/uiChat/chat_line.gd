extends "res://ui/ui/edit_line.gd"
## Port of `ChatLine` from `client/root/uichat.py:114`.

var CHAT_MODE_NAME = {}
var lastShoutTime = 0.0
var chatMode = 0
var overTextLine = null
var lastSentenceStack = []
var lastSentencePos = 0
var interface = null
var x = 0
var y = 0
var width = 0
var height = 0


# uichat.py:121 __init__
func _init() -> void:
	super._init()
	CHAT_MODE_NAME = {
		chat.CHAT_TYPE_TALKING: localeInfo.Get("CHAT_NORMAL"),
		chat.CHAT_TYPE_PARTY: localeInfo.Get("CHAT_PARTY"),
		chat.CHAT_TYPE_GUILD: localeInfo.Get("CHAT_GUILD"),
		chat.CHAT_TYPE_SHOUT: localeInfo.Get("CHAT_SHOUT"),
	}
	SetWindowName("Chat Line")
	lastShoutTime = 0.0
	eventEscape = null
	eventReturn = null
	eventTab = null
	chatMode = chat.CHAT_TYPE_TALKING
	bCodePage = true

	overTextLine = ui.TextLine_.new()
	overTextLine.SetParent(self)
	overTextLine.SetPosition(-1, 0)
	overTextLine.SetFontColor(1.0, 1.0, 0.0)
	overTextLine.SetOutline()
	overTextLine.Hide()

	lastSentenceStack = []
	lastSentencePos = 0


# uichat.py:142 SetChatMode
func SetChatMode(mode):
	chatMode = mode


# uichat.py:145 GetChatMode
func GetChatMode():
	return chatMode


# uichat.py:148 ChangeChatMode
func ChangeChatMode():
	if chat.CHAT_TYPE_TALKING == GetChatMode():
		SetChatMode(chat.CHAT_TYPE_PARTY)
		SetText("#")
		SetEndPosition()
	elif chat.CHAT_TYPE_PARTY == GetChatMode():
		SetChatMode(chat.CHAT_TYPE_GUILD)
		SetText("%")
		SetEndPosition()
	elif chat.CHAT_TYPE_GUILD == GetChatMode():
		SetChatMode(chat.CHAT_TYPE_SHOUT)
		SetText("!")
		SetEndPosition()
	elif chat.CHAT_TYPE_SHOUT == GetChatMode():
		SetChatMode(chat.CHAT_TYPE_TALKING)
		SetText("")
	__CheckChatMark()


# uichat.py:171 GetLink
func GetLink(text):
	var start = text.find("http://")
	if start == -1:
		start = text.find("https://")
	if start == -1:
		return ""
	return text.substr(start).split(" ")[0]


# uichat.py:181 GetCurrentChatModeName
func GetCurrentChatModeName():
	return CHAT_MODE_NAME.get(chatMode, "")


# uichat.py:188 SAFE_SetEscapeEvent
func SAFE_SetEscapeEvent(ev):
	eventReturn = ev


# uichat.py:191 SAFE_SetReturnEvent
func SAFE_SetReturnEvent(ev):
	eventEscape = ev


# uichat.py:194 SAFE_SetTabEvent
func SAFE_SetTabEvent(ev):
	eventTab = ev


# uichat.py:197 SetTabEvent
func SetTabEvent(ev):
	eventTab = ev


# uichat.py:200 OpenChat
func OpenChat():
	SetFocus()
	__ResetChat()


# uichat.py:204 __ClearChat
func __ClearChat():
	SetText("")
	lastSentencePos = 0


# uichat.py:208 __ResetChat
func __ResetChat():
	if chat.CHAT_TYPE_PARTY == GetChatMode():
		SetText("#")
		SetEndPosition()
	elif chat.CHAT_TYPE_GUILD == GetChatMode():
		SetText("%")
		SetEndPosition()
	elif chat.CHAT_TYPE_SHOUT == GetChatMode():
		SetText("!")
		SetEndPosition()
	else:
		__ClearChat()
	__CheckChatMark()


# uichat.py:224 __SendChatPacket
func __SendChatPacket(text, pType):
	if net.IsChatInsultIn(text):
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("CHAT_INSULT_STRING"))
	else:
		if app.LINK_IN_CHAT:
			var link = GetLink(text)
			if link != "":
				if not chr.IsGameMaster():
					text = text.replace(link, "|cFF00C0FC|h|Hweb:" + link.replace("://", "XxX") + "|h" + link + "|h|r")
				else:
					text = text.replace(link, "|cFF00C0FC|h|Hsysweb:" + link.replace("://", "XxX") + "|h" + link + "|h|r")
		net.SendChatPacket(text, pType)


# uichat.py:245 __SendPartyChatPacket
func __SendPartyChatPacket(text):
	if 1 == len(text):
		RunCloseEvent()
		return
	__SendChatPacket(text.substr(1), chat.CHAT_TYPE_PARTY)
	__ResetChat()


# uichat.py:254 __SendGuildChatPacket
func __SendGuildChatPacket(text):
	if 1 == len(text):
		RunCloseEvent()
		return
	__SendChatPacket(text.substr(1), chat.CHAT_TYPE_GUILD)
	__ResetChat()


# uichat.py:263 __SendShoutChatPacket
func __SendShoutChatPacket(text):
	if 1 == len(text):
		RunCloseEvent()
		return
	if lastShoutTime != 0.0 and app.GetTime() < lastShoutTime + 15.0:
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("CHAT_SHOUT_LIMIT"))
		__ResetChat()
		return
	__SendChatPacket(text.substr(1), chat.CHAT_TYPE_SHOUT)
	__ResetChat()
	lastShoutTime = app.GetTime()


# uichat.py:279 __SendTalkingChatPacket
func __SendTalkingChatPacket(text):
	__SendChatPacket(text, chat.CHAT_TYPE_TALKING)
	__ResetChat()


# uichat.py:283 OnIMETab
func OnIMETab():
	return false


# uichat.py:291 OnIMEUpdate
func OnIMEUpdate():
	super.OnIMEUpdate()
	__CheckChatMark()


# uichat.py:295 __CheckChatMark
func __CheckChatMark():
	overTextLine.Hide()
	var text = GetText()
	if len(text) > 0:
		if "#" == text[0]:
			overTextLine.SetText("#")
			overTextLine.Show()
		elif "%" == text[0]:
			overTextLine.SetText("%")
			overTextLine.Show()
		elif "!" == text[0]:
			overTextLine.SetText("!")
			overTextLine.Show()


# uichat.py:311 OnIMEKeyDown
func OnIMEKeyDown(key):
	if app.VK_UP == key:
		__PrevLastSentenceStack()
		return true
	if app.VK_DOWN == key:
		__NextLastSentenceStack()
		return true
	super.OnIMEKeyDown(key)


# uichat.py:325 __PrevLastSentenceStack
func __PrevLastSentenceStack():
	if not uiChat.ENABLE_LAST_SENTENCE_STACK:
		return
	if not lastSentenceStack.is_empty() and lastSentencePos < len(lastSentenceStack):
		lastSentencePos += 1
		var lastSentence = lastSentenceStack[len(lastSentenceStack) - lastSentencePos]
		SetText(lastSentence)
		SetEndPosition()


# uichat.py:336 __NextLastSentenceStack
func __NextLastSentenceStack():
	if not uiChat.ENABLE_LAST_SENTENCE_STACK:
		return
	if not lastSentenceStack.is_empty() and lastSentencePos > 1:
		lastSentencePos -= 1
		var lastSentence = lastSentenceStack[len(lastSentenceStack) - lastSentencePos]
		SetText(lastSentence)
		SetEndPosition()


# uichat.py:347 __PushLastSentenceStack
func __PushLastSentenceStack(text):
	if not uiChat.ENABLE_LAST_SENTENCE_STACK:
		return
	if len(text) <= 0:
		return
	var LAST_SENTENCE_STACK_SIZE = 32
	if len(lastSentenceStack) > LAST_SENTENCE_STACK_SIZE:
		lastSentenceStack.remove_at(0)
	lastSentenceStack.append(text)


# uichat.py:362 OnIMEReturn
func OnIMEReturn():
	var text = GetText()
	var textLen = len(text)
	__PushLastSentenceStack(text)
	var textSpaceCount = text.count(" ")

	if textLen > 0 and textLen != textSpaceCount:
		if "#" == text[0]:
			__SendPartyChatPacket(text)
		elif "%" == text[0]:
			__SendGuildChatPacket(text)
		elif "!" == text[0]:
			__SendShoutChatPacket(text)
		else:
			__SendTalkingChatPacket(text)
	else:
		__ClearChat()
		if eventReturn != null:
			eventReturn.call()
	return true


# uichat.py:387 OnPressEscapeKey
func OnPressEscapeKey():
	__ClearChat()
	if eventEscape != null:
		eventEscape.call()
	return true


# uichat.py:392 RunCloseEvent
func RunCloseEvent():
	if eventEscape != null:
		eventEscape.call()


# uichat.py:395 BindInterface
func BindInterface(pInterface):
	interface = pInterface


# uichat.py:398 OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var hyperlink = ui.GetHyperlink()
	if hyperlink:
		if app.IsPressed(app.DIK_LALT):
			var link = chat.GetLinkFromHyperlink(hyperlink)
			ime.PasteString(link)
		else:
			interface.MakeHyperlinkTooltip(hyperlink)
	else:
		super.OnMouseLeftButtonDown()
