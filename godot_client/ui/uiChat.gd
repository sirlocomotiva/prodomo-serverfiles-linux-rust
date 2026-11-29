class_name uiChat
## Port of `client/root/uichat.py` (godot_client/PORTING.md).

const ChatModeButton = preload("res://ui/uiChat/chat_mode_button.gd") # uichat.py:39
const ChatLine = preload("res://ui/uiChat/chat_line.gd") # uichat.py:114
const ChatInputSet = preload("res://ui/uiChat/chat_input_set.gd") # uichat.py:409
const ChatWindow = preload("res://ui/uiChat/chat_window.gd") # uichat.py:522
const ChatLogWindow = preload("res://ui/uiChat/chat_log_window.gd") # uichat.py:871

static var ENABLE_CHAT_COMMAND = true # uichat.py:14
static var ENABLE_LAST_SENTENCE_STACK = true # uichat.py:15
static var ENABLE_INSULT_CHECK = true # uichat.py:16
static var chatInputSetList = [] # uichat.py:27


static func _static_init() -> void:
	if localeInfo.IsHONGKONG():
		ENABLE_LAST_SENTENCE_STACK = true
	if localeInfo.IsEUROPE():
		ENABLE_CHAT_COMMAND = false
	if localeInfo.IsCANADA():
		ENABLE_LAST_SENTENCE_STACK = false


# uichat.py:28 InsertChatInputSetWindow
static func InsertChatInputSetWindow(wnd):
	chatInputSetList.append(wnd)


# uichat.py:31 RefreshChatMode
static func RefreshChatMode():
	for wnd in chatInputSetList:
		wnd.OnRefreshChatMode()


# uichat.py:34 DestroyChatInputSetWindow
static func DestroyChatInputSetWindow():
	chatInputSetList = []
