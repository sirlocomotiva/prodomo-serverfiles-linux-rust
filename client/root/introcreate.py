import chr
import grp
import app
import net
import snd
import wndMgr
import systemSetting
import localeInfo

import ui
import networkModule
import snd
import musicInfo
import playerSettingModule
import uiScriptLocale

MAN			= 0
WOMAN		= 1
SHAPE0		= 0
SHAPE1		= 1

SLOT_START = 3
class CreateCharacterWindow(ui.Window):

	class CharacterRenderer(ui.Window):
		def OnRender(self):
			grp.ClearDepthBuffer()
			grp.SetGameRenderState()
			grp.PushState()
			grp.SetOmniLight()

			screenWidth = wndMgr.GetScreenWidth()
			screenHeight = wndMgr.GetScreenHeight()
			newScreenWidth = float(screenWidth)
			newScreenHeight = float(screenHeight)

			grp.SetViewport(screenWidth, 0.0, newScreenWidth/screenWidth, newScreenHeight/screenHeight)

			app.SetCenterPosition(0.0, 0.0, 0.0)
			app.SetCamera(1550.0, 15.0, 180.0, 125.0)
			grp.SetPerspective(15.0, newScreenWidth/newScreenHeight, 1000.0, 3000.0)

			(x, y) = app.GetCursorPosition()
			grp.SetCursorPosition(x, y)

			chr.Deform()
			chr.Render()

			grp.RestoreViewport()
			grp.PopState()
			grp.SetInterfaceRenderState()

	def __init__(self, stream):
		ui.Window.__init__(self)
		net.SetPhaseWindow(net.PHASE_WINDOW_CREATE, self)
		self.stream=stream

	def __del__(self):
		net.SetPhaseWindow(net.PHASE_WINDOW_CREATE, 0)
		ui.Window.__del__(self)

	def Open(self):
		#playerSettingModule.LoadGameData("INIT")
		
		self.reservingRaceIndex = -1
		self.reservingShapeIndex = -1
		self.reservingStartTime = 0
		
		self.__Characters = {
			SLOT_START+0 : playerSettingModule.RACE_WARRIOR_M,
			SLOT_START+1 : playerSettingModule.RACE_ASSASSIN_M,
			SLOT_START+2 : playerSettingModule.RACE_SURA_M,
			SLOT_START+3 : playerSettingModule.RACE_SHAMAN_M,
			SLOT_START+4 : playerSettingModule.RACE_WARRIOR_W,
			SLOT_START+5 : playerSettingModule.RACE_ASSASSIN_W,
			SLOT_START+6 : playerSettingModule.RACE_SURA_W,
			SLOT_START+7 : playerSettingModule.RACE_SHAMAN_W
		}
		
		self.SelectedCharacter = 0
		self.ActualInstance = 0
		self.ActualShape = 0
		self.ActualGender = 0
		
		try:
			dlgBoard = ui.ScriptWindow()
			pythonScriptLoader = ui.PythonScriptLoader()
			pythonScriptLoader.LoadScriptFile(dlgBoard, "UIScript/createcharacterwindow.py")

		except:
			import exception
			exception.Abort("CreateCharacterWindow.Open.LoadObject")

		try:
			getChild = dlgBoard.GetChild

			self.btnCreate = getChild("create_button")
			self.btnCancel = getChild("cancel_button")

			self.genderButtonList = []
			self.genderButtonList.append(getChild("gender_button_01"))
			self.genderButtonList.append(getChild("gender_button_02"))

			self.shapeButtonList = []
			self.shapeButtonList.append(getChild("shape_button_01"))
			self.shapeButtonList.append(getChild("shape_button_02"))
			
			self.characterButtonList = []
			self.characterButtonList.append(getChild("WarriorButton"))
			self.characterButtonList.append(getChild("NinjaButton"))
			self.characterButtonList.append(getChild("SuraButton"))
			self.characterButtonList.append(getChild("ShamanButton"))
			
			self.editCharacterName = getChild("character_name_value")
			self.backGround = getChild("ParentWindow")

		except:
			import exception
			exception.Abort("CreateCharacterWindow.Open.BindObject")

		self.btnCreate.SetEvent(ui.__mem_func__(self.CreateCharacter))
		self.btnCancel.SetEvent(ui.__mem_func__(self.CancelCreate))

		self.genderButtonList[0].SetEvent(ui.__mem_func__(self.__SelectGender), MAN)
		self.genderButtonList[1].SetEvent(ui.__mem_func__(self.__SelectGender), WOMAN)

		self.shapeButtonList[0].SetEvent(ui.__mem_func__(self.__SelectShape), SHAPE0)
		self.shapeButtonList[1].SetEvent(ui.__mem_func__(self.__SelectShape), SHAPE1)
		
		for i in xrange(len(self.characterButtonList)):
			self.characterButtonList[i].SetEvent(ui.__mem_func__(self.__SelectCharacter), i+SLOT_START)
		self.editCharacterName.SetReturnEvent(ui.__mem_func__(self.CreateCharacter))
		self.editCharacterName.SetEscapeEvent(ui.__mem_func__(self.CancelCreate))
		self.dlgBoard = dlgBoard

		self.chrRenderer = self.CharacterRenderer()
		self.chrRenderer.SetParent(self.backGround)
		self.chrRenderer.Show()

		self.editCharacterName.SetText("")
		app.SetCamera(500.0, 10.0, 180.0, 95.0)
		
		for slot, race in self.__Characters.items():
			self.__MakeCharacter(slot, race)
		
		self.EnableWindow()

		self.dlgBoard.Show()
		self.Show()

		if musicInfo.createMusic != "":
			snd.SetMusicVolume(systemSetting.GetMusicVolume())
			snd.FadeInMusic("BGM/"+musicInfo.createMusic)

		app.ShowCursor()

	def Close(self):
		print "---------------------------------------------------------------------------- CLOSE CREATE WINDOW"

		self.editCharacterName.Enable()
		self.dlgBoard.ClearDictionary()
		self.stream=0
		self.shapeButtonList = []
		self.genderButtonList = []
		self.btnCreate = 0
		self.btnCancel = 0
		self.editCharacterName = 0
		self.backGround = None

		if musicInfo.createMusic != "":
			snd.FadeOutMusic("BGM/"+musicInfo.createMusic)

		for slot, race in self.__Characters.items():
			chr.DeleteInstance(slot)

		self.dlgBoard.Hide()
		self.Hide()

		app.HideCursor()

	def EnableWindow(self):
		self.reservingRaceIndex = -1
		self.reservingShapeIndex = -1
		
		self.btnCreate.Enable()
		self.btnCancel.Enable()

		self.editCharacterName.SetFocus()
		self.editCharacterName.Enable()
		
		self.__SelectCharacter(SLOT_START)
		self.__SelectGender(app.GetRandom(MAN, WOMAN))
		self.__SelectShape(0)
		
		for slot, race in self.__Characters.items():
			chr.SelectInstance(slot)
			chr.BlendLoopMotion(chr.MOTION_INTRO_WAIT, 0.1)
		
	def DisableWindow(self):
		self.btnCreate.Disable()
		self.btnCancel.Disable()
		self.editCharacterName.Disable()
		self.btnCreate.SetUp()

	def __MakeCharacter(self, slot, race):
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
	
	def __SelectCharacter(self, index):
		for button in self.characterButtonList:
			button.SetUp()
		
		self.SelectedCharacter = index
		self.characterButtonList[index-SLOT_START].Down()
		chr.SelectInstance(self.ActualInstance)
		chr.Hide()
		
		self.ActualInstance = index
		if self.ActualGender == WOMAN:
			self.ActualInstance += 4
		
		chr.SelectInstance(self.ActualInstance)
		chr.Show()
		
	def __SelectGender(self, gender):		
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

	def __SelectShape(self, shape):
		for button in self.shapeButtonList:
			button.SetUp()
			
		self.ActualShape = shape
		self.shapeButtonList[shape].Down()
		
		chr.SelectInstance(self.ActualInstance)
		chr.ChangeShape(shape)
		chr.SetMotionMode(chr.MOTION_MODE_GENERAL)
		chr.SetLoopMotion(chr.MOTION_INTRO_WAIT)

	def CreateCharacter(self):
		name = self.editCharacterName.GetText()
		if False == self.__CheckCreateCharacter(name):
			return

		if musicInfo.selectMusic != "":
			snd.FadeLimitOutMusic("BGM/"+musicInfo.selectMusic, systemSetting.GetMusicVolume()*0.05)

		self.DisableWindow()

		chr.SelectInstance(self.ActualInstance)
		chr.PushOnceMotion(chr.MOTION_INTRO_SELECTED)
		net.SendCreateCharacterPacket(self.stream.GetCharacterSlot(), name, self.__Characters[self.ActualInstance], self.ActualShape, 0, 0, 0, 0)
	
	def CreateCharacter(self):
		if -1 != self.reservingRaceIndex:
			return
		
		textName = self.editCharacterName.GetText()
		if self.__CheckCreateCharacter(textName) == False:
			return
		
		if musicInfo.selectMusic != "":
			snd.FadeLimitOutMusic("BGM/"+musicInfo.selectMusic, systemSetting.GetMusicVolume()*0.05)
		
		self.DisableWindow()
		chr.SelectInstance(self.ActualInstance)
		self.reservingRaceIndex = chr.GetRace()
		self.reservingShapeIndex = self.ActualShape
		self.reservingStartTime = app.GetTime()
		
		chr.PushOnceMotion(chr.MOTION_INTRO_SELECTED)
		
	def CancelCreate(self):
		self.stream.SetSelectCharacterPhase()

	def __CheckCreateCharacter(self, name):
		if len(name) == 0:
			self.PopupMessage(localeInfo.CREATE_INPUT_NAME, self.EnableWindow)
			return False

		if name.find(localeInfo.CREATE_GM_NAME)!=-1:
			self.PopupMessage(localeInfo.CREATE_ERROR_GM_NAME, self.EnableWindow)
			return False

		if net.IsInsultIn(name):
			self.PopupMessage(localeInfo.CREATE_ERROR_INSULT_NAME, self.EnableWindow)
			return False

		return True		
	
	def OnUpdate(self):
		chr.Update()
		if -1 != self.reservingRaceIndex:
			if app.GetTime() - self.reservingStartTime >= 1.5:
				chrSlot = self.stream.GetCharacterSlot()
				textName = self.editCharacterName.GetText()
				raceIndex = self.reservingRaceIndex
				shapeIndex = self.reservingShapeIndex
				net.SendCreateCharacterPacket(chrSlot, textName, raceIndex, shapeIndex, 0, 0, 0, 0)
				self.reservingRaceIndex = -1
	## Event
	def OnCreateSuccess(self):
		self.stream.SetSelectCharacterPhase()

	def OnCreateFailure(self, type):
		if 1 == type:
			self.PopupMessage(localeInfo.CREATE_EXIST_SAME_NAME, self.EnableWindow)
		else:
			self.PopupMessage(localeInfo.CREATE_FAILURE, self.EnableWindow)

	def EmptyFunc(self):
		pass

	def PopupMessage(self, msg, func=0):
		if not func:
			func=self.EmptyFunc

		self.stream.popupWindow.Close()
		self.stream.popupWindow.Open(msg, func, localeInfo.UI_OK)

	def OnPressExitKey(self):
		self.CancelCreate()
		return True


