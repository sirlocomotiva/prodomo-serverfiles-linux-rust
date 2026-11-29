# Port of `client/root/uiguild.py` class `AcceptGuildWarDialog` (line 225).
extends "res://ui/ui/script_window.gd"

var type = 0
var guildName = ""
var warType = 0
var board = null
var typeButtonList = []
var acceptButton = null
var cancelButton = null
var inputSlot = null
var inputValue = null


# uiguild.py:227 AcceptGuildWarDialog.__init__
func _init():
	super._init()
	self.type = 0
	self.__CreateDialog()


# uiguild.py:237 AcceptGuildWarDialog.Open
func Open(g_name, w_type):
	self.guildName = g_name
	self.warType = w_type
	self.__ClickSelectedTypeRadioButton()
	self.inputValue.SetText(g_name)
	self.SetCenterPosition()
	self.SetTop()
	self.Show()


# uiguild.py:246 AcceptGuildWarDialog.GetGuildName
func GetGuildName():
	return self.guildName


# uiguild.py:249 AcceptGuildWarDialog.Close
func Close():
	self.ClearDictionary()
	self.board = null
	self.acceptButton = null
	self.cancelButton = null
	self.inputSlot = null
	self.inputValue = null
	self.Hide()


# uiguild.py:258 AcceptGuildWarDialog.__ClickSelectedTypeRadioButton
func __ClickSelectedTypeRadioButton():
	self.__ClickTypeRadioButton(self.warType)


# uiguild.py:261 AcceptGuildWarDialog.__CreateDialog
func __CreateDialog():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/acceptguildwardialog.py")

	self.board = self.GetChild("Board")
	self.typeButtonList = []
	self.typeButtonList.append(self.GetChild("NormalButton"))
	self.typeButtonList.append(self.GetChild("WarpButton"))
	self.typeButtonList.append(self.GetChild("CTFButton"))

	self.acceptButton = self.GetChild("AcceptButton")
	self.cancelButton = self.GetChild("CancelButton")
	self.inputSlot = self.GetChild("InputSlot")
	self.inputValue = self.GetChild("InputValue")

	var gameType = self.GetChild("GameType")
	if constInfo.GUILD_WAR_TYPE_SELECT_ENABLE == 0:
		gameType.Hide()

	self.typeButtonList[0].SAFE_SetEvent(self.__OnClickTypeButtonNormal)
	self.typeButtonList[1].SAFE_SetEvent(self.__OnClickTypeButtonWarp)
	self.typeButtonList[2].SAFE_SetEvent(self.__OnClickTypeButtonCTF)

	self.typeButtonList[0].SetToolTipWindow(self.__CreateGameTypeToolTip(localeInfo.Get("GUILDWAR_NORMAL_TITLE"), localeInfo.Get("GUILDWAR_NORMAL_DESCLIST")))
	self.typeButtonList[1].SetToolTipWindow(self.__CreateGameTypeToolTip(localeInfo.Get("GUILDWAR_WARP_TITLE"), localeInfo.Get("GUILDWAR_WARP_DESCLIST")))
	self.typeButtonList[2].SetToolTipWindow(self.__CreateGameTypeToolTip(localeInfo.Get("GUILDWAR_CTF_TITLE"), localeInfo.Get("GUILDWAR_CTF_DESCLIST")))

	self.__ClickRadioButton(self.typeButtonList, 0)


# uiguild.py:303 AcceptGuildWarDialog.__OnClickTypeButtonNormal
func __OnClickTypeButtonNormal():
	self.__ClickSelectedTypeRadioButton()


# uiguild.py:306 AcceptGuildWarDialog.__OnClickTypeButtonWarp
func __OnClickTypeButtonWarp():
	self.__ClickSelectedTypeRadioButton()


# uiguild.py:309 AcceptGuildWarDialog.__OnClickTypeButtonCTF
func __OnClickTypeButtonCTF():
	self.__ClickSelectedTypeRadioButton()


# uiguild.py:312 AcceptGuildWarDialog.__ClickTypeRadioButton
func __ClickTypeRadioButton(w_type):
	self.__ClickRadioButton(self.typeButtonList, w_type)
	self.type = w_type


# uiguild.py:316 AcceptGuildWarDialog.__ClickRadioButton
func __ClickRadioButton(buttonList, buttonIndex):
	if buttonIndex < 0 or buttonIndex >= len(buttonList):
		return
	var selButton = buttonList[buttonIndex]
	for eachButton in buttonList:
		eachButton.SetUp()
	selButton.Down()


# uiguild.py:327 AcceptGuildWarDialog.SetTitle
func SetTitle(title_name):
	self.board.SetTitleName(title_name)


# uiguild.py:330 AcceptGuildWarDialog.SetNumberMode
func SetNumberMode():
	self.inputValue.SetNumberMode()


# uiguild.py:333 AcceptGuildWarDialog.SetSecretMode
func SetSecretMode():
	self.inputValue.SetSecret()


# uiguild.py:336 AcceptGuildWarDialog.SetFocus
func SetFocus():
	self.inputValue.SetFocus()


# uiguild.py:339 AcceptGuildWarDialog.SetMaxLength
func SetMaxLength(length):
	var width = length * 6 + 10
	self.inputValue.SetMax(length)
	self.SetSlotWidth(width)
	self.SetBoardWidth(max(width + 50, 160))


# uiguild.py:345 AcceptGuildWarDialog.SetSlotWidth
func SetSlotWidth(width):
	self.inputSlot.SetSize(width, self.inputSlot.GetHeight())
	self.inputValue.SetSize(width, self.inputValue.GetHeight())


# uiguild.py:349 AcceptGuildWarDialog.SetBoardWidth
func SetBoardWidth(width):
	self.board.SetSize(max(width + 50, 160), self.GetHeight())
	self.SetSize(max(width + 50, 160), self.GetHeight())
	self.UpdateRect()


# uiguild.py:354 AcceptGuildWarDialog.SAFE_SetAcceptEvent
func SAFE_SetAcceptEvent(ev):
	self.SetAcceptEvent(ev)


# uiguild.py:357 AcceptGuildWarDialog.SAFE_SetCancelEvent
func SAFE_SetCancelEvent(ev):
	self.SetCancelEvent(ev)


# uiguild.py:360 AcceptGuildWarDialog.SetAcceptEvent
func SetAcceptEvent(ev):
	self.acceptButton.SetEvent(ev)
	self.inputValue.SetReturnEvent(ev)


# uiguild.py:364 AcceptGuildWarDialog.SetCancelEvent
func SetCancelEvent(ev):
	self.board.SetCloseEvent(ev)
	self.cancelButton.SetEvent(ev)
	self.inputValue.SetEscapeEvent(ev)


# uiguild.py:369 AcceptGuildWarDialog.GetType
func GetType():
	return self.type


# uiguild.py:372 AcceptGuildWarDialog.GetText
func GetText():
	return self.inputValue.GetText()


# uiguild.py:375 AcceptGuildWarDialog.__CreateGameTypeToolTip
func __CreateGameTypeToolTip(title, descList):
	var toolTip = uiToolTip.ToolTip.new()
	toolTip.SetTitle(title)
	toolTip.AppendSpace(5)
	if descList:
		for desc in descList:
			toolTip.AutoAppendTextLine(desc)
	toolTip.AlignHorizonalCenter()
	return toolTip
