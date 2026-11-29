# Port of `client/root/introselect.py` class `SelectCharacterWindow` (line 26).
#
# The 3D calls (chr.Refresh, chr.Update, chr.Deform, chr.Render, app.SetCamera and the grp calls
# of CharacterRenderer.OnRender) are made by their original names; they belong to the 3D engine
# port, and while one is missing the call fails where Python would raise.
extends "res://ui/ui/window.gd"

@warning_ignore("shadowed_global_identifier")
static var net = PyModules.find("net")
@warning_ignore("shadowed_global_identifier")
static var systemSetting = PyModules.find("systemSetting")

const SLOT_COUNT = 4 # introselect.py:27
const TEXT_COLOR = 0xffd19f9f
const CHARACTER_TYPE_COUNT = 4
const GRAPHIC_PATH = "d:/ymir work/ui/character_select/" # introselect.py:24

const FACE_IMAGE_DICT = { # introselect.py:31
	playerSettingModule.RACE_WARRIOR_M: GRAPHIC_PATH + "icon_warrior_m.tga",
	playerSettingModule.RACE_WARRIOR_W: GRAPHIC_PATH + "icon_warrior_w.tga",
	playerSettingModule.RACE_ASSASSIN_M: GRAPHIC_PATH + "icon_ninja_m.tga",
	playerSettingModule.RACE_ASSASSIN_W: GRAPHIC_PATH + "icon_ninja_w.tga",
	playerSettingModule.RACE_SURA_M: GRAPHIC_PATH + "icon_sura_m.tga",
	playerSettingModule.RACE_SURA_W: GRAPHIC_PATH + "icon_sura_w.tga",
	playerSettingModule.RACE_SHAMAN_M: GRAPHIC_PATH + "icon_shaman_m.tga",
	playerSettingModule.RACE_SHAMAN_W: GRAPHIC_PATH + "icon_shaman_w.tga",
}

## The children __LoadBoardDialog binds; a layout without one went to exception.Abort.
const BOARD_CHILDREN = ["RenderParent", "start_button", "DeleteButton01", "DeleteButton02",
	"DeleteButton03", "DeleteButton04", "CreateButton01", "CreateButton02", "CreateButton03",
	"CreateButton04", "NameText", "LevelText", "GuildText", "PlaytimeText", "exit_button",
	"CharacterSlot_0", "CharacterFace_0", "CharacterSlot_1", "CharacterFace_1",
	"CharacterSlot_2", "CharacterFace_2", "CharacterSlot_3", "CharacterFace_3", "hth_value",
	"int_value", "str_value", "dex_value", "HPGaugeFull", "INTGaugeFull", "STRGaugeFull",
	"DEXGaugeFull"]
const QUESTION_CHILDREN = ["message", "accept", "cancel"]


# introselect.py:42 SelectCharacterWindow.CharacterRenderer
class CharacterRenderer extends "res://ui/ui/window.gd":
	# introselect.py:43 CharacterRenderer.OnRender
	func OnRender():
		grp.ClearDepthBuffer()
		grp.SetGameRenderState()
		grp.PushState()
		grp.SetOmniLight()

		var screenWidth = wndMgr.GetScreenWidth()
		var screenHeight = wndMgr.GetScreenHeight()
		var newScreenWidth = float(screenWidth)
		var newScreenHeight = float(screenHeight)

		grp.SetViewport(screenWidth, 0.0, newScreenWidth / screenWidth, newScreenHeight / screenHeight)

		app.SetCenterPosition(0.0, 0.0, 0.0)
		app.SetCamera(1550.0, 15.0, 180.0, 125.0)
		grp.SetPerspective(15.0, newScreenWidth / newScreenHeight, 1000.0, 3000.0)

		var cursor = app.GetCursorPosition()
		grp.SetCursorPosition(cursor[0], cursor[1])

		chr.Deform()
		chr.Render()

		grp.RestoreViewport()
		grp.PopState()
		grp.SetInterfaceRenderState()


var stream
var slot
var openLoadingFlag
var startIndex
var startReservingTime
var curGauge
var destGauge
var dlgBoard
var isLoad
var dlgQuestion
var dlgQuestionText
var dlgQuestionAcceptButton
var dlgQuestionCancelButton
var renderParent
var btnStart
var btnDeletes
var btnCreates
var NameText
var LevelText
var GuildText
var PlayTimeText
var btnExit
var CharacterSlots
var CharacterFaces
var CharacterLevels
var CharacterNames
var CharacterHTH
var CharacterINT
var CharacterSTR
var CharacterDEX
var GaugeList
var chrRenderer
var privateInputBoard


# introselect.py:70 SelectCharacterWindow.__init__
func _init(stream_):
	super()
	net.SetPhaseWindow(net.PHASE_WINDOW_SELECT, self)
	self.stream = stream_
	self.slot = self.stream.GetCharacterSlot()

	self.openLoadingFlag = false
	self.startIndex = -1
	self.startReservingTime = 0

	self.curGauge = [0.0, 0.0, 0.0, 0.0]
	self.destGauge = [0.0, 0.0, 0.0, 0.0]

	self.dlgBoard = 0

	self.startIndex = -1
	self.isLoad = 0


# introselect.py:88 SelectCharacterWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		net.SetPhaseWindow(net.PHASE_WINDOW_SELECT, 0)


# introselect.py:92 SelectCharacterWindow.Open.
# Defect (latent, fixed): introselect.py never imports `dbg`, so a board that failed to load
# raised NameError on the trace line instead of writing it; the port writes the trace.
func Open():
	if not self.__LoadBoardDialog("UIScript/selectcharacterwindow.py"):
		dbg.TraceError("SelectCharacterWindow.Open - __LoadScript Error")
		return

	if not self.__LoadQuestionDialog("uiscript/questiondialog.py"):
		return

	#playerSettingModule.LoadGameData("INIT")
	self.InitCharacterBoard()
	self.btnStart.Enable()
	self.btnExit.Enable()
	self.dlgBoard.Show()
	self.SetWindowName("SelectCharacterWindow")
	self.Show()

	if self.slot >= 0:
		self.SelectSlot(self.slot)

	if musicInfo.selectMusic != "":
		snd.SetMusicVolume(systemSetting.GetMusicVolume())
		snd.FadeInMusic("BGM/" + musicInfo.selectMusic)

	app.SetCenterPosition(0.0, 0.0, 0.0)
	app.SetCamera(1600.0, 15.0, 190.0, 110.0)

	self.isLoad = 1
	self.Refresh()
	if self.stream.isAutoSelect:
		var chrSlot = self.stream.GetCharacterSlot()
		self.SelectSlot(chrSlot)
		self.StartGame()

	self.SetEmpire(net.GetEmpireID())
	app.ShowCursor()


# introselect.py:128 SelectCharacterWindow.Close
func Close():
	if musicInfo.selectMusic != "":
		snd.FadeOutMusic("BGM/" + musicInfo.selectMusic)

	self.stream.popupWindow.Close()
	if self.dlgBoard:
		self.dlgBoard.ClearDictionary()

	self.dlgBoard = null
	self.btnStart = null
	self.btnExit = null
	self.renderParent = null
	self.dlgQuestion.ClearDictionary()
	self.dlgQuestion = null
	self.dlgQuestionText = null
	self.dlgQuestionAcceptButton = null
	self.dlgQuestionCancelButton = null
	self.privateInputBoard = null
	chr.DeleteInstance(self.slot)

	self.Hide()
	self.KillFocus()
	app.HideCursor()


# introselect.py:152 SelectCharacterWindow.SetEmpire
func SetEmpire(_id):
	self.chrRenderer = CharacterRenderer.new()
	self.chrRenderer.SetParent(self.renderParent)
	self.chrRenderer.Show()


# introselect.py:157 SelectCharacterWindow.Refresh.
# Defect (latent, harmless): the first loop passes the module global `index` (always 0), not
# the slot `i`, to MakeCharacter, so it builds instance 0; SelectSlot(i) on the next line
# deletes instances 0 to 3 and builds slot i's, so a player sees the right character. Kept.
func Refresh():
	if not self.isLoad:
		return

	for i in range(SLOT_COUNT):
		var id = net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_ID)
		var race = net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_RACE)
		var form = net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_FORM)
		var name = net.GetAccountCharacterSlotDataString(i, net.ACCOUNT_CHARACTER_SLOT_NAME)
		var hair = net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_HAIR)
		var sash = net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_SASH)
		if id != 0:
			self.MakeCharacter(introSelect.index, id, name, race, form, hair, sash)
			self.SelectSlot(i)
			break

	for i in range(SLOT_COUNT):
		self.CharacterFaces[i].Hide()
		self.CharacterSlots[i].Hide()
		self.CharacterNames[i].Hide()
		self.CharacterLevels[i].Hide()

	for i in range(SLOT_COUNT):
		var id = net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_ID)
		var race = net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_RACE)
		var name = net.GetAccountCharacterSlotDataString(i, net.ACCOUNT_CHARACTER_SLOT_NAME)
		var level = net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_LEVEL)
		if id != 0:
			self.CharacterFaces[i].LoadImage(FACE_IMAGE_DICT[race])
			self.CharacterNames[i].SetText(name)
			self.CharacterLevels[i].SetText(_Format("SELECT_CHARACTER_LEVEL", [level]))

			self.CharacterSlots[i].Show()
			self.CharacterFaces[i].Show()
			self.CharacterNames[i].Show()
			self.CharacterLevels[i].Show()


# introselect.py:195 SelectCharacterWindow.GetCharacterSlotID
func GetCharacterSlotID(slotIndex):
	return net.GetAccountCharacterSlotDataInteger(slotIndex, net.ACCOUNT_CHARACTER_SLOT_ID)


# introselect.py:198 SelectCharacterWindow.__LoadQuestionDialog
func __LoadQuestionDialog(fileName):
	self.dlgQuestion = ui.ScriptWindow.new()

	var pyScrLoader = ui.PythonScriptLoader.new()
	pyScrLoader.LoadScriptFile(self.dlgQuestion, fileName)

	for name in QUESTION_CHILDREN:
		if not self.dlgQuestion.IsChild(name):
			exception.Abort("SelectCharacterWindow.LoadQuestionDialog.BindObject")
			return 0
	var GetObject = self.dlgQuestion.GetChild
	self.dlgQuestionText = GetObject.call("message")
	self.dlgQuestionAcceptButton = GetObject.call("accept")
	self.dlgQuestionCancelButton = GetObject.call("cancel")

	self.dlgQuestionText.SetText(localeInfo.Get("SELECT_DO_YOU_DELETE_REALLY"))
	self.dlgQuestionAcceptButton.SetEvent(self.RequestDeleteCharacter)
	self.dlgQuestionCancelButton.SetEvent(self.dlgQuestion.Hide)
	return 1


# introselect.py:222 SelectCharacterWindow.__LoadBoardDialog
func __LoadBoardDialog(fileName):
	self.dlgBoard = ui.ScriptWindow.new()
	var pyScrLoader = ui.PythonScriptLoader.new()
	pyScrLoader.LoadScriptFile(self.dlgBoard, fileName)

	for name in BOARD_CHILDREN:
		if not self.dlgBoard.IsChild(name):
			exception.Abort("SelectCharacterWindow.LoadBoardDialog.BindObject")
			return 0
	var GetObject = self.dlgBoard.GetChild
	self.renderParent = GetObject.call("RenderParent")

	self.btnStart = GetObject.call("start_button")
	self.btnDeletes = []
	for i in range(SLOT_COUNT):
		self.btnDeletes.append(GetObject.call("DeleteButton0%d" % (i + 1)))

	self.btnCreates = []
	for i in range(SLOT_COUNT):
		self.btnCreates.append(GetObject.call("CreateButton0%d" % (i + 1)))

	self.NameText = GetObject.call("NameText")
	self.LevelText = GetObject.call("LevelText")
	self.GuildText = GetObject.call("GuildText")
	self.PlayTimeText = GetObject.call("PlaytimeText")

	self.btnExit = GetObject.call("exit_button")

	self.CharacterSlots = []
	self.CharacterFaces = []
	self.CharacterLevels = []
	self.CharacterNames = []
	for i in range(SLOT_COUNT):
		self.CharacterSlots.append(GetObject.call("CharacterSlot_%d" % i))
		self.CharacterFaces.append(GetObject.call("CharacterFace_%d" % i))

		var txtLine = ui.TextLine_.new()
		txtLine.SetParent(self.CharacterSlots[i])
		txtLine.SetPosition(50, 12)
		txtLine.SetText("")
		txtLine.SetPackedFontColor(TEXT_COLOR)
		self.CharacterLevels.append(txtLine)

		var nametxtLine = ui.TextLine_.new()
		nametxtLine.SetParent(self.CharacterSlots[i])
		nametxtLine.SetPosition(100, 12)
		nametxtLine.SetText("")
		nametxtLine.SetPackedFontColor(TEXT_COLOR)
		self.CharacterNames.append(nametxtLine)

	self.CharacterHTH = GetObject.call("hth_value")
	self.CharacterINT = GetObject.call("int_value")
	self.CharacterSTR = GetObject.call("str_value")
	self.CharacterDEX = GetObject.call("dex_value")

	self.GaugeList = []
	self.GaugeList.append(GetObject.call("HPGaugeFull"))
	self.GaugeList.append(GetObject.call("INTGaugeFull"))
	self.GaugeList.append(GetObject.call("STRGaugeFull"))
	self.GaugeList.append(GetObject.call("DEXGaugeFull"))

	self.btnStart.SetEvent(self.StartGame)
	self.btnExit.SetEvent(self.ExitSelect)

	for i in range(len(self.CharacterSlots)):
		self.CharacterSlots[i].SetEvent(self.SelectSlot, i)

	for i in range(len(self.btnDeletes)):
		self.btnDeletes[i].SetEvent(self.InputPrivateCode, i)

	for i in range(len(self.btnCreates)):
		self.btnCreates[i].SetEvent(self.CreateCharacter)

	self.chrRenderer = CharacterRenderer.new()
	self.chrRenderer.SetParent(self.renderParent)
	self.chrRenderer.Show()

	return 1


# introselect.py:306 SelectCharacterWindow.MakeCharacter
func MakeCharacter(index_, id, name, race, form, hair, sash = 0):
	if 0 == id:
		return

	chr.CreateInstance(index_)
	chr.SelectInstance(index_)
	chr.SetVirtualID(index_)
	chr.SetNameString(name)

	chr.SetRace(race)
	chr.SetArmor(form)
	chr.SetHair(hair)
	chr.SetSash(sash)
	chr.Refresh()
	chr.SetMotionMode(chr.MOTION_MODE_GENERAL)
	chr.SetLoopMotion(chr.MOTION_INTRO_WAIT)
	chr.SetRotation(0.0)


# introselect.py:324 SelectCharacterWindow.StartGame
func StartGame():
	if -1 != self.startIndex:
		return

	if musicInfo.selectMusic != "":
		snd.FadeLimitOutMusic("BGM/" + musicInfo.selectMusic, systemSetting.GetMusicVolume() * 0.05)

	self.btnStart.SetUp()
	self.btnExit.SetUp()

	self.btnStart.Disable()
	self.btnExit.Disable()
	self.dlgQuestion.Hide()

	self.stream.SetCharacterSlot(self.slot)
	self.startIndex = self.slot
	self.startReservingTime = app.GetTime()
	for i in range(SLOT_COUNT):
		if ui._py.eq(false, chr.HasInstance(i)):
			continue

		chr.SelectInstance(i)
		if i == self.slot:
			self.slot = self.slot
			chr.PushOnceMotion(chr.MOTION_INTRO_SELECTED, 0.1)
			continue

		chr.PushOnceMotion(chr.MOTION_INTRO_NOT_SELECTED, 0.1)


# introselect.py:353 SelectCharacterWindow.OnCreateFailure
func OnCreateFailure(type):
	if 0 == type:
		self.PopupMessage(localeInfo.Get("SELECT_CHANGE_FAILURE_STRANGE_NAME"))
	elif 1 == type:
		self.PopupMessage(localeInfo.Get("SELECT_CHANGE_FAILURE_ALREADY_EXIST_NAME"))
	elif 100 == type:
		self.PopupMessage(localeInfo.Get("SELECT_CHANGE_FAILURE_STRANGE_INDEX"))


# introselect.py:361 SelectCharacterWindow.CreateCharacter
func CreateCharacter():
	for i in range(SLOT_COUNT):
		var id = net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_ID)
		if id == 0:
			self.stream.SetCharacterSlot(i)
			const EMPIRE_MODE = 1
			if EMPIRE_MODE:
				if self.__AreAllSlotEmpty():
					self.stream.SetReselectEmpirePhase()
				else:
					self.stream.SetCreateCharacterPhase()
			else:
				self.stream.SetCreateCharacterPhase()

			break


# introselect.py:377 SelectCharacterWindow.__AreAllSlotEmpty
func __AreAllSlotEmpty():
	for iSlot in range(SLOT_COUNT):
		if 0 != net.GetAccountCharacterSlotDataInteger(iSlot, net.ACCOUNT_CHARACTER_SLOT_ID):
			return 0

	return 1


# introselect.py:384 SelectCharacterWindow.PopupDeleteQuestion. Nothing calls it: the delete
# buttons open InputPrivateCode.
func PopupDeleteQuestion():
	var id = self.GetCharacterSlotID(self.slot)
	if 0 == id:
		return

	self.dlgQuestion.Show()
	self.dlgQuestion.SetTop()


# introselect.py:392 SelectCharacterWindow.RequestDeleteCharacter: the question dialog's accept
# button, which only the unused PopupDeleteQuestion shows. It sends the private code "1234567"
# whatever the player's is; the server checks it. Kept: no player reaches it.
func RequestDeleteCharacter():
	self.dlgQuestion.Hide()

	var id = self.GetCharacterSlotID(self.slot)
	if 0 == id:
		self.PopupMessage(localeInfo.Get("SELECT_EMPTY_SLOT"))
		return

	net.SendDestroyCharacterPacket(self.slot, "1234567")
	self.PopupMessage(localeInfo.Get("SELECT_DELEING"))


# introselect.py:403 SelectCharacterWindow.InputPrivateCode
func InputPrivateCode(deleteIndex):
	var privateInputBoard_ = uiCommon.InputDialogWithDescription.new()
	privateInputBoard_.SetTitle(localeInfo.Get("INPUT_PRIVATE_CODE_DIALOG_TITLE"))
	privateInputBoard_.SetAcceptEvent(self.AcceptInputPrivateCode.bind(deleteIndex))
	privateInputBoard_.SetCancelEvent(self.CancelInputPrivateCode)
	privateInputBoard_.SetNumberMode()

	privateInputBoard_.SetSecretMode()
	privateInputBoard_.SetMaxLength(7)
	privateInputBoard_.SetBoardWidth(250)
	privateInputBoard_.SetDescription(localeInfo.Get("INPUT_PRIVATE_CODE_DIALOG_DESCRIPTION"))
	privateInputBoard_.Open()
	self.privateInputBoard = privateInputBoard_


# introselect.py:418 SelectCharacterWindow.AcceptInputPrivateCode
func AcceptInputPrivateCode(deleteIndex):
	var privateCode = self.privateInputBoard.GetText()
	if not privateCode:
		return

	var id = self.GetCharacterSlotID(deleteIndex)
	if 0 == id:
		self.PopupMessage(localeInfo.Get("SELECT_EMPTY_SLOT"))
		return

	net.SendDestroyCharacterPacket(deleteIndex, privateCode)
	self.PopupMessage(localeInfo.Get("SELECT_DELEING"))

	self.CancelInputPrivateCode()
	return true


# introselect.py:434 SelectCharacterWindow.CancelInputPrivateCode
func CancelInputPrivateCode():
	self.privateInputBoard = null
	return true


# introselect.py:438 SelectCharacterWindow.OnDeleteSuccess
func OnDeleteSuccess(slot_):
	self.PopupMessage(localeInfo.Get("SELECT_DELETED"))
	self.DeleteCharacter(slot_)
	self.RefreshButtons()


# introselect.py:443 SelectCharacterWindow.OnDeleteFailure
func OnDeleteFailure():
	self.PopupMessage(localeInfo.Get("SELECT_CAN_NOT_DELETE"))


# introselect.py:446 SelectCharacterWindow.DeleteCharacter
func DeleteCharacter(index_):
	chr.DeleteInstance(index_)
	self.SelectSlot(self.slot)
	self.Refresh()


# introselect.py:451 SelectCharacterWindow.ExitSelect. LEAVE_BUTTON_FOR_POTAL is false, so the
# first branch is dead; in it `app.loggined` is no attribute of the C++ module and
# `self.stream.setloginphase()` no method of MainStream (Defect, latent: both raise).
func ExitSelect():
	self.dlgQuestion.Hide()
	if introSelect.LEAVE_BUTTON_FOR_POTAL:
		if app.loggined:
			self.stream.SetPhaseWindow(0)
		else:
			self.stream.setloginphase()
	else:
		self.stream.SetLoginPhase()

	self.Hide()


# introselect.py:463 SelectCharacterWindow.GetSlotIndex
func GetSlotIndex():
	return self.slot


# introselect.py:466 SelectCharacterWindow.DecreaseSlotIndex
func DecreaseSlotIndex():
	var slotIndex = (self.GetSlotIndex() - 1 + SLOT_COUNT) % SLOT_COUNT
	self.SelectSlot(slotIndex)


# introselect.py:470 SelectCharacterWindow.IncreaseSlotIndex
func IncreaseSlotIndex():
	var slotIndex = (self.GetSlotIndex() + 1) % SLOT_COUNT
	self.SelectSlot(slotIndex)


# introselect.py:474 SelectCharacterWindow.SelectSlot
func SelectSlot(index_):
	if index_ < 0:
		return

	if index_ >= SLOT_COUNT:
		return

	snd.PlaySound("sound/ui/click.wav")
	chr.DeleteInstance(0)
	chr.DeleteInstance(1)
	chr.DeleteInstance(2)
	chr.DeleteInstance(3)
	var id = net.GetAccountCharacterSlotDataInteger(index_, net.ACCOUNT_CHARACTER_SLOT_ID)
	var race = net.GetAccountCharacterSlotDataInteger(index_, net.ACCOUNT_CHARACTER_SLOT_RACE)
	var form = net.GetAccountCharacterSlotDataInteger(index_, net.ACCOUNT_CHARACTER_SLOT_FORM)
	var name = net.GetAccountCharacterSlotDataString(index_, net.ACCOUNT_CHARACTER_SLOT_NAME)
	var hair = net.GetAccountCharacterSlotDataInteger(index_, net.ACCOUNT_CHARACTER_SLOT_HAIR)
	var sash = net.GetAccountCharacterSlotDataInteger(index_, net.ACCOUNT_CHARACTER_SLOT_SASH)
	if id != 0:
		self.MakeCharacter(index_, id, name, race, form, hair, sash)

	for i in range(len(self.CharacterSlots)):
		self.CharacterSlots[i].SetUp()

	self.CharacterSlots[index_].Down()
	self.CharacterFaces[index_].LoadImage(FACE_IMAGE_DICT[race])

	self.slot = index_
	chr.SelectInstance(self.slot)

	self.destGauge = [0.0, 0.0, 0.0, 0.0]
	id = net.GetAccountCharacterSlotDataInteger(self.slot, net.ACCOUNT_CHARACTER_SLOT_ID)
	if 0 != id:
		self.btnStart.Show()

		var playTime = net.GetAccountCharacterSlotDataInteger(self.slot, net.ACCOUNT_CHARACTER_SLOT_PLAYTIME)
		var level = net.GetAccountCharacterSlotDataInteger(self.slot, net.ACCOUNT_CHARACTER_SLOT_LEVEL)
		race = net.GetAccountCharacterSlotDataInteger(self.slot, net.ACCOUNT_CHARACTER_SLOT_RACE)
		var valueHTH = net.GetAccountCharacterSlotDataInteger(self.slot, net.ACCOUNT_CHARACTER_SLOT_HTH)
		var valueINT = net.GetAccountCharacterSlotDataInteger(self.slot, net.ACCOUNT_CHARACTER_SLOT_INT)
		var valueSTR = net.GetAccountCharacterSlotDataInteger(self.slot, net.ACCOUNT_CHARACTER_SLOT_STR)
		var valueDEX = net.GetAccountCharacterSlotDataInteger(self.slot, net.ACCOUNT_CHARACTER_SLOT_DEX)
		name = net.GetAccountCharacterSlotDataString(self.slot, net.ACCOUNT_CHARACTER_SLOT_NAME)
		var guildID = net.GetAccountCharacterSlotDataInteger(self.slot, net.ACCOUNT_CHARACTER_SLOT_GUILD_ID)
		var guildName = net.GetAccountCharacterSlotDataString(self.slot, net.ACCOUNT_CHARACTER_SLOT_GUILD_NAME)

		if guildID == 0:
			guildName = localeInfo.Get("GUILD_EMPTY")

		self.NameText.SetText(str(name))
		self.LevelText.SetText(str(level))
		self.GuildText.SetText(str(guildName))
		self.PlayTimeText.SetText(localeInfo.SecondToDHMS(playTime * 60))

		self.CharacterHTH.SetText(str(valueHTH))
		self.CharacterINT.SetText(str(valueINT))
		self.CharacterSTR.SetText(str(valueSTR))
		self.CharacterDEX.SetText(str(valueDEX))

		var statesSummary = float(valueHTH + valueINT + valueSTR + valueDEX)
		if statesSummary > 0.0:
			self.destGauge = [
				((float(valueHTH) * 10) / 90) / 10,
				((float(valueINT) * 10) / 90) / 10,
				((float(valueSTR) * 10) / 90) / 10,
				((float(valueDEX) * 10) / 90) / 10,
			]
	else:
		self.InitCharacterBoard()


# introselect.py:544 SelectCharacterWindow.InitCharacterBoard
func InitCharacterBoard():
	self.btnStart.Hide()

	self.CharacterHTH.SetText("")
	self.CharacterINT.SetText("")
	self.CharacterSTR.SetText("")
	self.CharacterDEX.SetText("")
	self.RefreshButtons()


# introselect.py:553 SelectCharacterWindow.RefreshButtons
func RefreshButtons():
	for i in range(SLOT_COUNT):
		var IsCreated = net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_ID)
		if IsCreated == 0:
			self.btnCreates[i].Show()
			self.btnDeletes[i].Hide()
		else:
			self.btnDeletes[i].Show()
			self.btnCreates[i].Hide()


## Event
# introselect.py:563 SelectCharacterWindow.OnKeyDown: the DirectInput key codes (1 Escape,
# 2-5 the digits 1-4, 28 Return, 203 left, 205 right).
func OnKeyDown(key):
	if 1 == key:
		self.ExitSelect()
	if 2 == key:
		self.SelectSlot(0)
	if 3 == key:
		self.SelectSlot(1)
	if 4 == key:
		self.SelectSlot(2)
	if 5 == key:
		self.SelectSlot(3)

	if 28 == key:
		var id = net.GetAccountCharacterSlotDataInteger(self.slot, net.ACCOUNT_CHARACTER_SLOT_ID)
		if 0 == id:
			self.CreateCharacter()
		else:
			self.StartGame()

	if 203 == key:
		self.slot = (self.GetSlotIndex() - 1 + SLOT_COUNT) % SLOT_COUNT
		self.SelectSlot(self.slot)
	if 205 == key:
		self.slot = (self.GetSlotIndex() + 1) % SLOT_COUNT
		self.SelectSlot(self.slot)

	return true


# introselect.py:591 SelectCharacterWindow.OnUpdate. `import chat` happens on the line that
# uses it; while `chat` is not ported the import fails after DirectEnter, as Python's raised.
func OnUpdate():
	chr.Update()

	for i in range(4):
		self.curGauge[i] += (self.destGauge[i] - self.curGauge[i]) / 10.0
		if abs(self.curGauge[i] - self.destGauge[i]) < 0.005:
			self.curGauge[i] = self.destGauge[i]

		self.GaugeList[i].SetPercentage(self.curGauge[i], 1.0)
	for i in range(SLOT_COUNT):
		if ui._py.eq(false, chr.HasInstance(i)):
			continue
	if -1 != self.startIndex:
		if app.GetTime() - self.startReservingTime > 3.0:
			if false == self.openLoadingFlag:
				var chrSlot = self.stream.GetCharacterSlot()
				net.DirectEnter(chrSlot)
				self.openLoadingFlag = true
				var cleared := PyModules.call_function("chat", "Clear")
				if not cleared[0]:
					dbg.TraceError("introSelect.OnUpdate: chat.Clear: %s" % cleared[1])


# introselect.py:612 SelectCharacterWindow.PopupMessage
func PopupMessage(msg, func_ = 0):
	if not func_:
		func_ = self.EmptyFunc

	self.stream.popupWindow.Close()
	self.stream.popupWindow.Open(msg, func_, localeInfo.Get("UI_OK"))


# introselect.py:619 SelectCharacterWindow.EmptyFunc
func EmptyFunc():
	pass


# introselect.py:622 SelectCharacterWindow.OnPressExitKey
func OnPressExitKey():
	self.ExitSelect()
	return true


# introselect.py:626 SelectCharacterWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.ExitSelect()
	return true


# `localeInfo.<name>.format(*args)`; a format error is written and the text kept.
static func _Format(name: String, args: Array) -> String:
	var r := py.format(str(localeInfo.Get(name)), args)
	if not r[0]:
		push_error("%s.format: %s" % [name, r[1]])
		return str(localeInfo.Get(name))
	return r[1]
