# Port of `client/root/introcreate.py` class `CreateCharacterWindow` (line 23).
#
# The 3D calls (chr.Refresh, chr.Update, chr.Deform, chr.Render, app.SetCamera and the grp calls
# of CharacterRenderer.OnRender) are made by their original names; they belong to the 3D engine
# port, and while one is missing the call fails where Python would raise.
extends "res://ui/ui/window.gd"

@warning_ignore("shadowed_global_identifier")
static var net = PyModules.find("net")
@warning_ignore("shadowed_global_identifier")
static var systemSetting = PyModules.find("systemSetting")

const MAN = 0 # introcreate.py:17
const WOMAN = 1
const SHAPE0 = 0
const SHAPE1 = 1
const SLOT_START = 3 # introcreate.py:22

## The children Open binds; a layout without one went to exception.Abort.
const BOUND_CHILDREN = ["create_button", "cancel_button", "gender_button_01", "gender_button_02",
	"shape_button_01", "shape_button_02", "WarriorButton", "NinjaButton", "SuraButton",
	"ShamanButton", "character_name_value", "ParentWindow"]


# introcreate.py:25 CreateCharacterWindow.CharacterRenderer
class CharacterRenderer extends "res://ui/ui/window.gd":
	# introcreate.py:26 CharacterRenderer.OnRender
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
var reservingRaceIndex
var reservingShapeIndex
var reservingStartTime
var __Characters
var SelectedCharacter
var ActualInstance
var ActualShape
var ActualGender
var btnCreate
var btnCancel
var genderButtonList
var shapeButtonList
var characterButtonList
var editCharacterName
var backGround
var dlgBoard
var chrRenderer


# introcreate.py:53 CreateCharacterWindow.__init__
func _init(stream_):
	super()
	net.SetPhaseWindow(net.PHASE_WINDOW_CREATE, self)
	self.stream = stream_


# introcreate.py:58 CreateCharacterWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		net.SetPhaseWindow(net.PHASE_WINDOW_CREATE, 0)


# introcreate.py:62 CreateCharacterWindow.Open
func Open():
	#playerSettingModule.LoadGameData("INIT")

	self.reservingRaceIndex = -1
	self.reservingShapeIndex = -1
	self.reservingStartTime = 0

	self.__Characters = {
		SLOT_START + 0: playerSettingModule.RACE_WARRIOR_M,
		SLOT_START + 1: playerSettingModule.RACE_ASSASSIN_M,
		SLOT_START + 2: playerSettingModule.RACE_SURA_M,
		SLOT_START + 3: playerSettingModule.RACE_SHAMAN_M,
		SLOT_START + 4: playerSettingModule.RACE_WARRIOR_W,
		SLOT_START + 5: playerSettingModule.RACE_ASSASSIN_W,
		SLOT_START + 6: playerSettingModule.RACE_SURA_W,
		SLOT_START + 7: playerSettingModule.RACE_SHAMAN_W,
	}

	self.SelectedCharacter = 0
	self.ActualInstance = 0
	self.ActualShape = 0
	self.ActualGender = 0

	var dlgBoard_ = ui.ScriptWindow.new()
	var pythonScriptLoader = ui.PythonScriptLoader.new()
	pythonScriptLoader.LoadScriptFile(dlgBoard_, "UIScript/createcharacterwindow.py")

	for name in BOUND_CHILDREN:
		if not dlgBoard_.IsChild(name):
			exception.Abort("CreateCharacterWindow.Open.BindObject")
			return
	var getChild = dlgBoard_.GetChild

	self.btnCreate = getChild.call("create_button")
	self.btnCancel = getChild.call("cancel_button")

	self.genderButtonList = []
	self.genderButtonList.append(getChild.call("gender_button_01"))
	self.genderButtonList.append(getChild.call("gender_button_02"))

	self.shapeButtonList = []
	self.shapeButtonList.append(getChild.call("shape_button_01"))
	self.shapeButtonList.append(getChild.call("shape_button_02"))

	self.characterButtonList = []
	self.characterButtonList.append(getChild.call("WarriorButton"))
	self.characterButtonList.append(getChild.call("NinjaButton"))
	self.characterButtonList.append(getChild.call("SuraButton"))
	self.characterButtonList.append(getChild.call("ShamanButton"))

	self.editCharacterName = getChild.call("character_name_value")
	self.backGround = getChild.call("ParentWindow")

	self.btnCreate.SetEvent(self.CreateCharacter)
	self.btnCancel.SetEvent(self.CancelCreate)

	self.genderButtonList[0].SetEvent(self.__SelectGender, MAN)
	self.genderButtonList[1].SetEvent(self.__SelectGender, WOMAN)

	self.shapeButtonList[0].SetEvent(self.__SelectShape, SHAPE0)
	self.shapeButtonList[1].SetEvent(self.__SelectShape, SHAPE1)

	for i in range(len(self.characterButtonList)):
		self.characterButtonList[i].SetEvent(self.__SelectCharacter, i + SLOT_START)
	self.editCharacterName.SetReturnEvent(self.CreateCharacter)
	self.editCharacterName.SetEscapeEvent(self.CancelCreate)
	self.dlgBoard = dlgBoard_

	self.chrRenderer = CharacterRenderer.new()
	self.chrRenderer.SetParent(self.backGround)
	self.chrRenderer.Show()

	self.editCharacterName.SetText("")
	app.SetCamera(500.0, 10.0, 180.0, 95.0)

	for slot in self.__Characters:
		self.__MakeCharacter(slot, self.__Characters[slot])

	self.EnableWindow()

	self.dlgBoard.Show()
	self.Show()

	if musicInfo.createMusic != "":
		snd.SetMusicVolume(systemSetting.GetMusicVolume())
		snd.FadeInMusic("BGM/" + musicInfo.createMusic)

	app.ShowCursor()


# introcreate.py:157 CreateCharacterWindow.Close
func Close():
	print("---------------------------------------------------------------------------- CLOSE CREATE WINDOW")

	self.editCharacterName.Enable()
	self.dlgBoard.ClearDictionary()
	self.stream = 0
	self.shapeButtonList = []
	self.genderButtonList = []
	self.btnCreate = 0
	self.btnCancel = 0
	self.editCharacterName = 0
	self.backGround = null

	if musicInfo.createMusic != "":
		snd.FadeOutMusic("BGM/" + musicInfo.createMusic)

	for slot in self.__Characters:
		chr.DeleteInstance(slot)

	self.dlgBoard.Hide()
	self.Hide()

	app.HideCursor()


# introcreate.py:181 CreateCharacterWindow.EnableWindow
func EnableWindow():
	self.reservingRaceIndex = -1
	self.reservingShapeIndex = -1

	self.btnCreate.Enable()
	self.btnCancel.Enable()

	self.editCharacterName.SetFocus()
	self.editCharacterName.Enable()

	self.__SelectCharacter(SLOT_START)
	self.__SelectGender(app.GetRandom(MAN, WOMAN))
	self.__SelectShape(0)

	for slot in self.__Characters:
		chr.SelectInstance(slot)
		chr.BlendLoopMotion(chr.MOTION_INTRO_WAIT, 0.1)


# introcreate.py:199 CreateCharacterWindow.DisableWindow
func DisableWindow():
	self.btnCreate.Disable()
	self.btnCancel.Disable()
	self.editCharacterName.Disable()
	self.btnCreate.SetUp()


# introcreate.py:205 CreateCharacterWindow.__MakeCharacter
func __MakeCharacter(slot, race):
	chr.CreateInstance(slot)
	chr.SelectInstance(slot)
	chr.SetVirtualID(slot)

	chr.SetRace(race)
	chr.SetArmor(0)
	chr.SetHair(0)

	chr.Refresh()
	chr.SetMotionMode(chr.MOTION_MODE_GENERAL)
	chr.SetLoopMotion(chr.MOTION_INTRO_WAIT)

	chr.SetRotation(0.0)
	chr.Hide()


# introcreate.py:221 CreateCharacterWindow.__SelectCharacter
func __SelectCharacter(index):
	for button in self.characterButtonList:
		button.SetUp()

	self.SelectedCharacter = index
	self.characterButtonList[index - SLOT_START].Down()
	chr.SelectInstance(self.ActualInstance)
	chr.Hide()

	self.ActualInstance = index
	if self.ActualGender == WOMAN:
		self.ActualInstance += 4

	chr.SelectInstance(self.ActualInstance)
	chr.Show()


# introcreate.py:237 CreateCharacterWindow.__SelectGender
func __SelectGender(gender):
	for button in self.genderButtonList:
		button.SetUp()

	self.genderButtonList[gender].Down()

	chr.SelectInstance(self.ActualInstance)
	chr.Hide()
	if self.ActualGender == WOMAN and gender == MAN:
		self.ActualInstance -= 4

	if self.ActualGender == MAN and gender == WOMAN:
		self.ActualInstance += 4

	self.ActualGender = gender

	chr.SelectInstance(self.ActualInstance)
	chr.Show()


# introcreate.py:256 CreateCharacterWindow.__SelectShape
func __SelectShape(shape):
	for button in self.shapeButtonList:
		button.SetUp()

	self.ActualShape = shape
	self.shapeButtonList[shape].Down()

	chr.SelectInstance(self.ActualInstance)
	chr.ChangeShape(shape)
	chr.SetMotionMode(chr.MOTION_MODE_GENERAL)
	chr.SetLoopMotion(chr.MOTION_INTRO_WAIT)


# introcreate.py:268 CreateCharacterWindow.CreateCharacter. The class defines CreateCharacter
# twice; Python keeps the second (introcreate.py:282), the one that reserves the race and sends
# the create packet from OnUpdate 1.5 seconds later. The first (:268, which sent at once and
# looked the race up by instance number) is dead and not ported.
func CreateCharacter():
	if -1 != self.reservingRaceIndex:
		return

	var textName = self.editCharacterName.GetText()
	if self.__CheckCreateCharacter(textName) == false:
		return

	if musicInfo.selectMusic != "":
		snd.FadeLimitOutMusic("BGM/" + musicInfo.selectMusic, systemSetting.GetMusicVolume() * 0.05)

	self.DisableWindow()
	chr.SelectInstance(self.ActualInstance)
	self.reservingRaceIndex = chr.GetRace()
	self.reservingShapeIndex = self.ActualShape
	self.reservingStartTime = app.GetTime()

	chr.PushOnceMotion(chr.MOTION_INTRO_SELECTED)


# introcreate.py:301 CreateCharacterWindow.CancelCreate
func CancelCreate():
	self.stream.SetSelectCharacterPhase()


# introcreate.py:304 CreateCharacterWindow.__CheckCreateCharacter
func __CheckCreateCharacter(name):
	if len(name) == 0:
		self.PopupMessage(localeInfo.Get("CREATE_INPUT_NAME"), self.EnableWindow)
		return false

	if name.find(localeInfo.Get("CREATE_GM_NAME")) != -1:
		self.PopupMessage(localeInfo.Get("CREATE_ERROR_GM_NAME"), self.EnableWindow)
		return false

	if net.IsInsultIn(name):
		self.PopupMessage(localeInfo.Get("CREATE_ERROR_INSULT_NAME"), self.EnableWindow)
		return false

	return true


# introcreate.py:319 CreateCharacterWindow.OnUpdate
func OnUpdate():
	chr.Update()
	if -1 != self.reservingRaceIndex:
		if app.GetTime() - self.reservingStartTime >= 1.5:
			var chrSlot = self.stream.GetCharacterSlot()
			var textName = self.editCharacterName.GetText()
			var raceIndex = self.reservingRaceIndex
			var shapeIndex = self.reservingShapeIndex
			net.SendCreateCharacterPacket(chrSlot, textName, raceIndex, shapeIndex, 0, 0, 0, 0)
			self.reservingRaceIndex = -1


## Event
# introcreate.py:330 CreateCharacterWindow.OnCreateSuccess
func OnCreateSuccess():
	self.stream.SetSelectCharacterPhase()


# introcreate.py:333 CreateCharacterWindow.OnCreateFailure
func OnCreateFailure(type):
	if 1 == type:
		self.PopupMessage(localeInfo.Get("CREATE_EXIST_SAME_NAME"), self.EnableWindow)
	else:
		self.PopupMessage(localeInfo.Get("CREATE_FAILURE"), self.EnableWindow)


# introcreate.py:339 CreateCharacterWindow.EmptyFunc
func EmptyFunc():
	pass


# introcreate.py:342 CreateCharacterWindow.PopupMessage
func PopupMessage(msg, func_ = 0):
	if not func_:
		func_ = self.EmptyFunc

	self.stream.popupWindow.Close()
	self.stream.popupWindow.Open(msg, func_, localeInfo.Get("UI_OK"))


# introcreate.py:349 CreateCharacterWindow.OnPressExitKey
func OnPressExitKey():
	self.CancelCreate()
	return true
