extends "res://ui/ui/script_window.gd"
## Port of `WhisperDialog` from `client/root/uiwhisper.py:38`.



# uiwhisper.py:40 TextRenderer
class TextRenderer extends "res://ui/ui/window.gd":
	var targetName = ""

	func SetTargetName(tName):
		targetName = tName

	func OnRender():
		var pos = GetGlobalPosition()
		chat.RenderWhisper(targetName, pos[0], pos[1])


# uiwhisper.py:48 ResizeButton
class ResizeButton extends "res://ui/ui/drag_button.gd":

	func _init() -> void:
		super._init()

	func OnMouseOverIn():
		app.SetCursor(app.HVSIZE)

	func OnMouseOverOut():
		app.SetCursor(app.NORMAL)


var targetName = ""
var eventMinimize = null
var eventClose = null
var eventAcceptTarget = null
var countryID = 0
var countryFlag = null

var titleName = null
var titleNameEdit = null
var closeButton = null
var scrollBar = null
var chatLine = null
var minimizeButton = null
var ignoreButton = null
var reportViolentWhisperButton = null
var acceptButton = null
var sendButton = null
var board = null
var editBar = null
var gamemasterMark = null
var textRenderer = null
var resizeButton = null
var friendButton = null
var interface = null


# uiwhisper.py:62 __init__
func _init(pEventMinimize = null, pEventClose = null) -> void:
	super._init()
	targetName = ""
	eventMinimize = pEventMinimize
	eventClose = pEventClose
	eventAcceptTarget = null
	if app.ENABLE_MULTI_LANGUAGE_SYSTEM and app.ENABLE_EXTENDED_WHISPER_DETAILS:
		countryID = 0


# uiwhisper.py:75 LoadDialog
func LoadDialog():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/WhisperDialog.py")

	titleName = GetChild("titlename")
	titleNameEdit = GetChild("titlename_edit")
	closeButton = GetChild("closebutton")
	scrollBar = GetChild("scrollbar")
	chatLine = GetChild("chatline")
	minimizeButton = GetChild("minimizebutton")
	ignoreButton = GetChild("ignorebutton")
	reportViolentWhisperButton = GetChild("reportviolentwhisperbutton")
	acceptButton = GetChild("acceptbutton")
	sendButton = GetChild("sendbutton")
	board = GetChild("board")
	editBar = GetChild("editbar")
	gamemasterMark = GetChild("gamemastermark")

	gamemasterMark.Hide()
	titleName.SetText("")
	titleNameEdit.SetText("")
	minimizeButton.SetEvent(Callable(self, "Minimize"))
	closeButton.SetEvent(Callable(self, "Close"))
	scrollBar.SetPos(1.0)
	scrollBar.SetScrollEvent(Callable(self, "OnScroll"))
	chatLine.SetReturnEvent(Callable(self, "SendWhisper"))
	chatLine.SetEscapeEvent(Callable(self, "Minimize"))
	chatLine.SetMultiLine()
	sendButton.SetEvent(Callable(self, "SendWhisper"))
	titleNameEdit.SetReturnEvent(Callable(self, "AcceptTarget"))
	titleNameEdit.SetEscapeEvent(Callable(self, "Close"))
	ignoreButton.SetToggleDownEvent(Callable(self, "IgnoreTarget"))
	ignoreButton.SetToggleUpEvent(Callable(self, "IgnoreTarget"))
	reportViolentWhisperButton.SetEvent(Callable(self, "ReportViolentWhisper"))
	acceptButton.SetEvent(Callable(self, "AcceptTarget"))

	if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
		countryFlag = ui.ExpandedImageBox.new()
		countryFlag.SetParent(board)
		countryFlag.SetPosition(130, 28)
		countryFlag.Show()

	textRenderer = TextRenderer.new()
	textRenderer.SetParent(self)
	textRenderer.SetPosition(20, 28)
	textRenderer.SetTargetName("")
	textRenderer.Show()

	resizeButton = ResizeButton.new()
	resizeButton.SetParent(self)
	resizeButton.SetSize(20, 20)
	resizeButton.SetPosition(280, 180)
	resizeButton.SetMoveEvent(Callable(self, "ResizeWhisperDialog"))
	resizeButton.Show()

	ResizeWhisperDialog()


# uiwhisper.py:141 Destroy
func Destroy():
	eventMinimize = null
	eventClose = null
	eventAcceptTarget = null

	ClearDictionary()
	if scrollBar != null:
		scrollBar.Destroy()
	titleName = null
	titleNameEdit = null
	closeButton = null
	scrollBar = null
	chatLine = null
	sendButton = null
	ignoreButton = null
	reportViolentWhisperButton = null
	acceptButton = null
	minimizeButton = null
	textRenderer = null
	board = null
	editBar = null
	resizeButton = null
	if app.ENABLE_MULTI_LANGUAGE_SYSTEM and app.ENABLE_EXTENDED_WHISPER_DETAILS:
		countryFlag = null
		countryID = 0


# uiwhisper.py:167 ResizeWhisperDialog
func ResizeWhisperDialog():
	var pos = resizeButton.GetLocalPosition()
	var xPos = pos[0]
	var yPos = pos[1]
	if xPos < 280:
		resizeButton.SetPosition(280, yPos)
		return
	if yPos < 150:
		resizeButton.SetPosition(xPos, 150)
		return
	SetWhisperDialogSize(xPos + 20, yPos + 20)


# uiwhisper.py:177 SetWhisperDialogSize
func SetWhisperDialogSize(width, height):
	var maxLen = int((width - 90) / 6) * 3 - 6

	board.SetSize(width, height)
	scrollBar.SetPosition(width - 25, 35)
	scrollBar.SetScrollBarSize(height - 100)
	scrollBar.SetPos(1.0)
	editBar.SetSize(width - 18, 50)
	chatLine.SetSize(width - 90, 40)
	chatLine.SetLimitWidth(width - 90)
	SetSize(width, height)

	if not UiUtil.eq(0, targetName):
		chat.SetWhisperBoxSize(targetName, width - 50, height - 90)

	if localeInfo.IsARABIC():
		textRenderer.SetPosition(width - 20, 28)
		scrollBar.SetPosition(width - 25 + scrollBar.GetWidth(), 35)
		editBar.SetPosition(10 + editBar.GetWidth(), height - 60)
		sendButton.SetPosition(width - 80 + sendButton.GetWidth(), 10)
		minimizeButton.SetPosition(width - 42 + minimizeButton.GetWidth(), 12)
		closeButton.SetPosition(width - 24 + closeButton.GetWidth(), 12)
		chatLine.SetPosition(5 + chatLine.GetWidth(), 5)
		board.SetPosition(board.GetWidth(), 0)
	else:
		textRenderer.SetPosition(20, 28)
		scrollBar.SetPosition(width - 25, 35)
		editBar.SetPosition(10, height - 60)
		sendButton.SetPosition(width - 80, 10)
		minimizeButton.SetPosition(width - 42, 12)
		closeButton.SetPosition(width - 24, 12)

	SetChatLineMax(maxLen)


# uiwhisper.py:219 RequestCountryFlag
func RequestCountryFlag(tName):
	if tName:
		net.SendWhisperDetails(tName)
	if countryFlag != null:
		var fixedWidth = 280
		countryFlag.SetPosition(fixedWidth - 159, 13.5)


# uiwhisper.py:230 SetCountryFlag
func SetCountryFlag(pCountryID):
	countryID = pCountryID
	if countryID != 0:
		countryFlag.LoadImage("d:/ymir work/ui/game/flag/%s.tga" % uiSystemOption.LOCALE_LANG_DICT[countryID]["locale"])
		countryFlag.Show()
	else:
		countryFlag.Hide()


# uiwhisper.py:240 SetChatLineMax
func SetChatLineMax(maxLen):
	chatLine.SetMax(maxLen)
	var text = chatLine.GetText()
	if text:
		chatLine.SetText(grpText.GetSplitingTextLine(text, maxLen, 0))


# uiwhisper.py:249 OpenWithTarget
func OpenWithTarget(tName):
	chat.CreateWhisper(tName)
	chat.SetWhisperBoxSize(tName, GetWidth() - 60, GetHeight() - 90)
	chatLine.SetFocus()
	titleName.SetText(tName)
	targetName = tName
	textRenderer.SetTargetName(tName)
	titleNameEdit.Hide()
	ignoreButton.Hide()
	if app.ENABLE_MULTI_LANGUAGE_SYSTEM and app.ENABLE_EXTENDED_WHISPER_DETAILS:
		RequestCountryFlag(tName)
		countryFlag.Hide()
	if app.IsDevStage():
		reportViolentWhisperButton.Show()
	else:
		reportViolentWhisperButton.Hide()
	acceptButton.Hide()
	gamemasterMark.Hide()
	minimizeButton.Show()

	if not messenger.IsFriendByName(targetName):
		friendButton = ui.Button_.new()
		friendButton.SetParent(board)
		friendButton.SetPosition(139, 10)
		friendButton.SetUpVisual("d:/ymir work/ui/game/windows/messenger_add_friend_01.sub")
		friendButton.SetOverVisual("d:/ymir work/ui/game/windows/messenger_add_friend_02.sub")
		friendButton.SetDownVisual("d:/ymir work/ui/game/windows/messenger_add_friend_03.sub")
		friendButton.SetText("")
		friendButton.SetEvent(Callable(self, "AddFrind"))
		friendButton.Show()


# uiwhisper.py:280 AddFrind
func AddFrind():
	net.SendMessengerAddByNamePacket(targetName)
	if friendButton != null:
		friendButton.Hide()


# uiwhisper.py:284 OpenWithoutTarget
func OpenWithoutTarget(ev):
	eventAcceptTarget = ev
	titleName.SetText("")
	titleNameEdit.SetText("")
	titleNameEdit.SetFocus()
	targetName = 0
	titleNameEdit.Show()
	ignoreButton.Hide()
	if app.ENABLE_MULTI_LANGUAGE_SYSTEM and app.ENABLE_EXTENDED_WHISPER_DETAILS:
		if countryFlag != null:
			countryFlag.Hide()
	reportViolentWhisperButton.Hide()
	acceptButton.Show()
	minimizeButton.Hide()
	gamemasterMark.Hide()


# uiwhisper.py:299 SetGameMasterLook
func SetGameMasterLook():
	gamemasterMark.Show()
	reportViolentWhisperButton.Hide()


# uiwhisper.py:303 Minimize
func Minimize():
	titleNameEdit.KillFocus()
	chatLine.KillFocus()
	Hide()
	if eventMinimize != null:
		eventMinimize.call(targetName)


# uiwhisper.py:311 Close
func Close():
	chat.ClearWhisper(targetName)
	titleNameEdit.KillFocus()
	chatLine.KillFocus()
	Hide()
	if eventClose != null:
		eventClose.call(targetName)


# uiwhisper.py:320 ReportViolentWhisper
func ReportViolentWhisper():
	net.SendChatPacket("/reportviolentwhisper " + str(targetName))


# uiwhisper.py:323 IgnoreTarget
func IgnoreTarget():
	net.SendChatPacket("/ignore " + str(targetName))


# uiwhisper.py:326 AcceptTarget
func AcceptTarget():
	var tName = titleNameEdit.GetText()
	if len(tName) <= 0:
		Close()
		return
	if eventAcceptTarget != null:
		titleNameEdit.KillFocus()
		eventAcceptTarget.call(tName)
		if app.ENABLE_MULTI_LANGUAGE_SYSTEM and app.ENABLE_EXTENDED_WHISPER_DETAILS:
			RequestCountryFlag(tName)


# uiwhisper.py:338 OnScroll
func OnScroll():
	chat.SetWhisperPosition(targetName, scrollBar.GetPos())


# uiwhisper.py:341 SendWhisper
func SendWhisper():
	var text = chatLine.GetText()
	var textLength = len(text)
	if textLength > 0:
		if app.LINK_IN_CHAT:
			var link = GetLink(text)
			if link != "":
				if not chr.IsGameMaster():
					text = text.replace(link, "|cFF00C0FC|h|Hweb:" + link.replace("://", "XxX") + "|h" + link + "|h|r")
				else:
					text = text.replace(link, "|cFF00C0FC|h|Hsysweb:" + link.replace("://", "XxX") + "|h" + link + "|h|r")

		if net.IsInsultIn(text):
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("CHAT_INSULT_STRING"))
			return

		var dt = Time.get_time_dict_from_system()
		var saat = "%02d:%02d:%02d" % [dt["hour"], dt["minute"], dt["second"]]
		var lvl = str(player.GetStatus(player.LEVEL))
		net.SendWhisperPacket(targetName, ": (Lv. " + lvl + ") (Hour " + saat + "): " + text)
		chatLine.SetText("")
		chat.AppendWhisper(chat.WHISPER_TYPE_CHAT, targetName, player.GetName() + ": (Lv. " + lvl + ") (Hour " + saat + "): " + text)


# uiwhisper.py:366 OnTop
func OnTop():
	chatLine.SetFocus()


# uiwhisper.py:369 BindInterface
func BindInterface(pInterface):
	interface = pInterface


# uiwhisper.py:372 OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var hyperlink = ui.GetHyperlink()
	if hyperlink:
		if app.IsPressed(app.DIK_LALT):
			var link = chat.GetLinkFromHyperlink(hyperlink)
			ime.PasteString(link)
		else:
			interface.MakeHyperlinkTooltip(hyperlink)


# uiwhisper.py:382 GetLink
func GetLink(text):
	var start = text.find("http://")
	if start == -1:
		start = text.find("https://")
	if start == -1:
		return ""
	return text.substr(start).split(" ")[0]
