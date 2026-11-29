# Port of `client/root/uiguild.py` class `DeclareGuildWarDialog` (line 55).
extends "res://ui/ui/script_window.gd"

var type = 0
var board = null
var typeButtonList = []
var acceptButton = null
var cancelButton = null
var inputSlot = null
var inputValue = null


# uiguild.py:57 DeclareGuildWarDialog.__init__
func _init():
	super._init()
	self.type = 0
	self.__CreateDialog()


# uiguild.py:66 DeclareGuildWarDialog.Open
func Open():
	self.inputValue.SetFocus()
	self.SetCenterPosition()
	self.SetTop()
	self.Show()


# uiguild.py:72 DeclareGuildWarDialog.Close
func Close():
	self.ClearDictionary()
	self.board = null
	self.acceptButton = null
	self.cancelButton = null
	self.inputSlot = null
	self.inputValue = null
	self.Hide()


# uiguild.py:81 DeclareGuildWarDialog.__CreateDialog
func __CreateDialog():
	var pyScrLoader = ui.UILayoutLoader.new()
	if localeInfo.IsVIETNAM():
		pyScrLoader.LoadScriptFile(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "declareguildwardialog.py")
	else:
		pyScrLoader.LoadScriptFile(self, "uiscript/declareguildwardialog.py")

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

	self.SetAcceptEvent(self.__OnOK)
	self.SetCancelEvent(self.__OnCancel)


# uiguild.py:131 DeclareGuildWarDialog.__OnOK
func __OnOK():
	var text = self.GetText()
	var war_type = self.GetType()
	if "" == text:
		return
	net.SendChatPacket("/war %s %d" % [text, war_type])
	self.Close()
	return 1


# uiguild.py:143 DeclareGuildWarDialog.__OnCancel
func __OnCancel():
	self.Close()
	return 1


# uiguild.py:147 DeclareGuildWarDialog.__OnClickTypeButtonNormal
func __OnClickTypeButtonNormal():
	self.__ClickTypeRadioButton(0)


# uiguild.py:150 DeclareGuildWarDialog.__OnClickTypeButtonWarp
func __OnClickTypeButtonWarp():
	self.__ClickTypeRadioButton(1)


# uiguild.py:153 DeclareGuildWarDialog.__OnClickTypeButtonCTF
func __OnClickTypeButtonCTF():
	self.__ClickTypeRadioButton(2)


# uiguild.py:156 DeclareGuildWarDialog.__ClickTypeRadioButton
func __ClickTypeRadioButton(war_type):
	self.__ClickRadioButton(self.typeButtonList, war_type)
	self.type = war_type


# uiguild.py:160 DeclareGuildWarDialog.__ClickRadioButton
func __ClickRadioButton(buttonList, buttonIndex):
	if buttonIndex < 0 or buttonIndex >= len(buttonList):
		return
	var selButton = buttonList[buttonIndex]
	for eachButton in buttonList:
		eachButton.SetUp()
	selButton.Down()


# uiguild.py:171 DeclareGuildWarDialog.SetTitle
func SetTitle(title_name):
	self.board.SetTitleName(title_name)


# uiguild.py:174 DeclareGuildWarDialog.SetNumberMode
func SetNumberMode():
	self.inputValue.SetNumberMode()


# uiguild.py:177 DeclareGuildWarDialog.SetSecretMode
func SetSecretMode():
	self.inputValue.SetSecret()


# uiguild.py:180 DeclareGuildWarDialog.SetFocus
func SetFocus():
	self.inputValue.SetFocus()


# uiguild.py:183 DeclareGuildWarDialog.SetMaxLength
func SetMaxLength(length):
	var width = length * 6 + 10
	self.inputValue.SetMax(length)
	self.SetSlotWidth(width)
	self.SetBoardWidth(max(width + 50, 160))


# uiguild.py:189 DeclareGuildWarDialog.SetSlotWidth
func SetSlotWidth(width):
	self.inputSlot.SetSize(width, self.inputSlot.GetHeight())
	self.inputValue.SetSize(width, self.inputValue.GetHeight())


# uiguild.py:193 DeclareGuildWarDialog.SetBoardWidth
func SetBoardWidth(width):
	self.board.SetSize(max(width + 50, 160), self.GetHeight())
	self.SetSize(max(width + 50, 160), self.GetHeight())
	self.UpdateRect()


# uiguild.py:198 DeclareGuildWarDialog.SetAcceptEvent
func SetAcceptEvent(ev):
	self.acceptButton.SetEvent(ev)
	self.inputValue.SetReturnEvent(ev)


# uiguild.py:202 DeclareGuildWarDialog.SetCancelEvent
func SetCancelEvent(ev):
	self.board.SetCloseEvent(ev)
	self.cancelButton.SetEvent(ev)
	self.inputValue.SetEscapeEvent(ev)


# uiguild.py:207 DeclareGuildWarDialog.GetType
func GetType():
	return self.type


# uiguild.py:210 DeclareGuildWarDialog.GetText
func GetText():
	return self.inputValue.GetText()


# uiguild.py:213 DeclareGuildWarDialog.__CreateGameTypeToolTip
func __CreateGameTypeToolTip(title, descList):
	var toolTip = uiToolTip.ToolTip.new()
	toolTip.SetTitle(title)
	toolTip.AppendSpace(5)
	if descList:
		for desc in descList:
			toolTip.AutoAppendTextLine(desc)
	toolTip.AlignHorizonalCenter()
	return toolTip
