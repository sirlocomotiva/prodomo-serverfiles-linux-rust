# Port of `client/root/game.py` class `GameWindow` (godot_client/PORTING.md).
extends "res://ui/ui/script_window.gd"

static func _len(x) -> int:
	if x is Array:
		return (x as Array).size()
	if x is Dictionary:
		return (x as Dictionary).size()
	if x is String:
		return (x as String).length()
	return 0

static func _filter(fn: Callable, arr: Array) -> Array:
	var res := []
	for item_ in arr:
		if fn.call(item_):
			res.append(item_)
	return res


static func _map(fn: Callable, arr: Array) -> Array:
	var res := []
	for item_ in arr:
		res.append(fn.call(item_))
	return res

var BOOM_DATA_LIST
var FrameRate
var ObjectNum
var PickingCharacterIndex
var PickingItemIndex
var Pitch
var PrintCoord
var PrintMousePos
var ShowNameFlag
var Splat
var TextureNum
var ViewDistance
var affectShower
var allyTargetBoard
var buttonMiniMap
var confirmDialog
var console
var consoleEnable
var cubeInformation
var currentCubeNPC
var curtain
var enableXMasBoom
var guildInviteQuestionDialog
var guildNameBoard
var guildWarQuestionDialog
var indexXMasBoom
var interface
var isShowDebugInfo
var is_warping_close
var itemDropQuestionDialog
var lastPKModeSendedTime
var litere_event
var mapNameShower
var messengerAddFriendQuestion
var onClickKeyDict
var onPressKeyDict
var partyInviteQuestionDialog
var partyRequestQuestionDialog
var pkModeNameDict
var playerGauge
var pressNumber
var quickSlotPageIndex
var serverCommander
var startTimeXMasBoom
var stream
var targetBoard
var testAlignment
var testPKMode
var wndMarbleShop

# game.py:75 GameWindow.__init__
func _init(stream):
	super._init("GAME")
	self.stream = stream
	self.SetWindowName("game")
	net.SetPhaseWindow(net.PHASE_WINDOW_GAME, self)
	player.SetGameWindow(self)
	self.__Initialize()
	self.__LoadingGamePhase()


# game.py:85 GameWindow.__Initialize
func __Initialize():
	self.is_warping_close = false
	self.quickSlotPageIndex = 0
	self.lastPKModeSendedTime = 0
	self.pressNumber = null
	self.guildWarQuestionDialog = null
	self.interface = null
	if app.ENABLE_SHIP_DEFENSE:
		self.allyTargetBoard = null
	self.targetBoard = null
	self.console = null
	self.mapNameShower = null
	self.affectShower = null
	self.playerGauge = null
	self.curtain = null
	self.wndMarbleShop = null


# game.py:103 GameWindow.__LoadingGamePhase
func __LoadingGamePhase():
	if not self.interface:
		self.interface = interfaceModule.Interface.new(self)
		interfaceModule.SetInstance(self.interface)
		constInfo.SetInterfaceInstance(self.interface)
		self.interface.MakeInterface()
		self.interface.ShowDefaultWindows()
	if not self.curtain:
		self.curtain = uiPhaseCurtain.PhaseCurtain.new()
		self.curtain.speed = 0.03
		self.curtain.Hide()
	constInfo.SetInterfaceInstance(self.interface)
	if not self.targetBoard:
		self.targetBoard = uiTarget.TargetBoard.new()
		self.targetBoard.SetWhisperEvent(self.interface.OpenWhisperDialog)
		self.targetBoard.Hide()
	if app.ENABLE_SHIP_DEFENSE:
		self.allyTargetBoard = uiTarget.AllianceTargetBoard.new()
		self.allyTargetBoard.Hide()
		self.interface.SetAllianceTargetBoard(self.allyTargetBoard)
	if not self.mapNameShower:
		self.mapNameShower = uiMapNameShower.MapNameShower.new()
	if not self.affectShower:
		self.affectShower = uiAffectShower.AffectShower.new()
	if not self.playerGauge:
		self.playerGauge = uiPlayerGauge.PlayerGauge.new(self)
		self.playerGauge.Hide()
	self.itemDropQuestionDialog = null
	self.__SetQuickSlotMode()
	self.__ServerCommand_Build()
	self.__ProcessPreservedServerCommand()
	self.is_warping_close = false


# game.py:149 GameWindow.BINARY_OpenInGameEvent
func BINARY_OpenInGameEvent():
	self.interface.OpenInGameEvent()


# game.py:151 GameWindow.BINARY_CloseInGameEvent
func BINARY_CloseInGameEvent():
	self.interface.CloseInGameEvent()


# game.py:153 GameWindow.BINARY_KingdomWarScore
func BINARY_KingdomWarScore(score_shinsoo, score_chunjo, score_jinno):
	self.interface.KingdomWarScore(score_shinsoo, score_chunjo, score_jinno)


# game.py:155 GameWindow.OpenDragonSoulAttrChange
func OpenDragonSoulAttrChange():
	self.interface.OpenChangeAttrWindow()
	return


# game.py:158 GameWindow.DS_PLUS_ChangeAttr_Success
func DS_PLUS_ChangeAttr_Success():
	self.interface.DS_PLUS_AttrSuccess()


# game.py:160 GameWindow.DS_PLUS_ChangeAttr_Fail
func DS_PLUS_ChangeAttr_Fail():
	self.interface.DS_PLUS_AttrFail()


# game.py:162 GameWindow.AuraWindowOpen
func AuraWindowOpen(type):
	self.interface.AuraWindowOpen(type)


# game.py:164 GameWindow.AuraWindowClose
func AuraWindowClose():
	self.interface.AuraWindowClose()


# game.py:166 GameWindow.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	player.SetGameWindow(0)
	net.ClearPhaseWindow(net.PHASE_WINDOW_GAME, self)
	pass


# game.py:171 GameWindow.Open
func Open():
	self.__LoadingGamePhase()
	app.SetFrameSkip(1)
	self.SetSize(wndMgr.GetScreenWidth(), wndMgr.GetScreenHeight())
	self.quickSlotPageIndex = 0
	self.PickingCharacterIndex = -1
	self.PickingItemIndex = -1
	self.consoleEnable = false
	self.isShowDebugInfo = false
	self.ShowNameFlag = false
	self.litere_event = ui.Button_.new()
	self.litere_event.SetParent(self)
	self.litere_event.SetPosition(wndMgr.GetScreenWidth()-290,20)
	self.litere_event.SetUpVisual("d:/ymir work/eventlitere/status_letters.tga")
	self.litere_event.SetOverVisual("d:/ymir work/eventlitere/status_letters.tga")
	self.litere_event.SetDownVisual("d:/ymir work/eventlitere/status_letters.tga")
	self.litere_event.SetToolTipText("Open Event")
	self.litere_event.SetEvent(func(): net.SendChatPacket("/letters_open"))
	self.enableXMasBoom = false
	self.startTimeXMasBoom = 0.0
	self.indexXMasBoom = 0
	app.SetCamera(game.cameraDistance, game.cameraPitch, game.cameraRotation, game.cameraHeight)
	constInfo.SET_DEFAULT_CAMERA_MAX_DISTANCE()
	constInfo.SET_DEFAULT_CHRNAME_COLOR()
	constInfo.SET_DEFAULT_FOG_LEVEL()
	constInfo.SET_DEFAULT_CONVERT_EMPIRE_LANGUAGE_ENABLE()
	constInfo.SET_DEFAULT_USE_ITEM_WEAPON_TABLE_ATTACK_BONUS()
	constInfo.SET_DEFAULT_USE_SKILL_EFFECT_ENABLE()
	constInfo.SET_TWO_HANDED_WEAPON_ATT_SPEED_DECREASE_VALUE()
	event.SetLeftTimeString(localeInfo.Get("UI_LEFT_TIME"))
	textTail.EnablePKTitle(constInfo.PVPMODE_ENABLE)
	if constInfo.PVPMODE_TEST_ENABLE:
		self.testPKMode = ui.TextLine_.new()
		self.testPKMode.SetFontName(localeInfo.Get("UI_DEF_FONT"))
		self.testPKMode.SetPosition(0, 15)
		self.testPKMode.SetWindowHorizontalAlignCenter()
		self.testPKMode.SetHorizontalAlignCenter()
		self.testPKMode.SetFeather()
		self.testPKMode.SetOutline()
		self.testPKMode.Show()
		self.testAlignment = ui.TextLine_.new()
		self.testAlignment.SetFontName(localeInfo.Get("UI_DEF_FONT"))
		self.testAlignment.SetPosition(0, 35)
		self.testAlignment.SetWindowHorizontalAlignCenter()
		self.testAlignment.SetHorizontalAlignCenter()
		self.testAlignment.SetFeather()
		self.testAlignment.SetOutline()
		self.testAlignment.Show()
	self.__BuildKeyDict()
	self.__BuildDebugInfo()
	uiPrivateShopBuilder.Clear()
	exchange.InitTrading()
	self.__SetQuickSlotMode()
	self.__SelectQuickPage(self.quickSlotPageIndex)
	self.SetFocus()
	self.Show()
	app.ShowCursor()
	net.SendEnterGamePacket()
	self.buttonMiniMap = self.interface.wndMiniMap.GetChild("butonbio")
	self.buttonMiniMap.SetEvent(self.OpenNewBiolog)
	self.buttonMiniMap = self.interface.wndMiniMap.GetChild("butondaily")
	self.buttonMiniMap.SetEvent(self.interface.ToggleDailyGiftWindow)
	self.StartGame()
	self.cubeInformation = {}
	self.currentCubeNPC = 0
	if systemSetting.GetAmbianceMode() == 1:
		background.RegisterEnvironmentData(1, constInfo.ALCHEMY_SKYBOX_03)
		background.SetEnvironmentData(1)
	elif systemSetting.GetAmbianceMode() == 2:
		background.RegisterEnvironmentData(1, constInfo.ALCHEMY_SKYBOX_12)
		background.SetEnvironmentData(1)
	else:
		background.SetEnvironmentData(0)


# game.py:288 GameWindow.Close
func Close(warpingClose = false):
	self.is_warping_close = warpingClose
	if not self.is_warping_close:
		self.Hide()
	var _tup_295 = app.GetCamera()
	game.cameraDistance = _tup_295[0]
	game.cameraPitch = _tup_295[1]
	game.cameraRotation = _tup_295[2]
	game.cameraHeight = _tup_295[3]
	if musicInfo.fieldMusic != "":
		snd.FadeOutMusic("BGM/"+ musicInfo.fieldMusic)
	self.onPressKeyDict = null
	self.onClickKeyDict = null
	chat.Close()
	snd.StopAllSound()
	grp.InitScreenEffect()
	chr.Destroy()
	textTail.Clear()
	quest.Clear()
	background.Destroy()
	guild.Destroy()
	messenger.Destroy()
	skill.ClearSkillData()
	wndMgr.Unlock()
	uiPrivateShopBuilder.Clear()
	mouseModule.mouseController.DeattachObject()
	if self.guildWarQuestionDialog:
		self.guildWarQuestionDialog.Close()
	self.guildNameBoard = null
	self.partyRequestQuestionDialog = null
	self.partyInviteQuestionDialog = null
	self.guildInviteQuestionDialog = null
	self.guildWarQuestionDialog = null
	self.messengerAddFriendQuestion = null
	self.itemDropQuestionDialog = null
	self.confirmDialog = null
	self.PrintCoord = null
	self.FrameRate = null
	self.Pitch = null
	self.Splat = null
	self.TextureNum = null
	self.ObjectNum = null
	self.ViewDistance = null
	self.PrintMousePos = null
	self.ClearDictionary()
	self.playerGauge = null
	self.mapNameShower = null
	self.affectShower = null
	self.buttonMiniMap = null
	if app.ENABLE_SHIP_DEFENSE:
		if self.allyTargetBoard:
			self.allyTargetBoard.Destroy()
			self.allyTargetBoard = null
	if self.targetBoard:
		self.targetBoard.Destroy()
		self.targetBoard = null
	if self.wndMarbleShop:
		self.wndMarbleShop.Hide()
	if self.interface:
		self.interface.HideAllWindows()
		self.interface.Close()
		self.interface=null
	interfaceModule.SetInstance(null)
	player.ClearSkillDict()
	player.ResetCameraRotation()
	self.KillFocus()
	app.HideCursor()
	constInfo.SetInterfaceInstance(null)
	if app.ENABLE_MULTIFARM_BLOCK:
		app.SetMultiFarmExeIcon(0)
	print("---------------------------------------------------------------------------- CLOSE GAME WINDOW")


# game.py:385 GameWindow.__BuildKeyDict
func __BuildKeyDict():
	var onPressKeyDict = {}
	onPressKeyDict[app.DIK_1]	= func(): return self.__PressNumKey(1)
	onPressKeyDict[app.DIK_2]	= func(): return self.__PressNumKey(2)
	onPressKeyDict[app.DIK_3]	= func(): return self.__PressNumKey(3)
	onPressKeyDict[app.DIK_4]	= func(): return self.__PressNumKey(4)
	onPressKeyDict[app.DIK_5]	= func(): return self.__PressNumKey(5)
	onPressKeyDict[app.DIK_6]	= func(): return self.__PressNumKey(6)
	onPressKeyDict[app.DIK_7]	= func(): return self.__PressNumKey(7)
	onPressKeyDict[app.DIK_8]	= func(): return self.__PressNumKey(8)
	onPressKeyDict[app.DIK_9]	= func(): return self.__PressNumKey(9)
	onPressKeyDict[app.DIK_F1]	= func(): return self.__PressQuickSlot(4)
	onPressKeyDict[app.DIK_F2]	= func(): return self.__PressQuickSlot(5)
	onPressKeyDict[app.DIK_F3]	= func(): return self.__PressQuickSlot(6)
	onPressKeyDict[app.DIK_F4]	= func(): return self.__PressQuickSlot(7)
	onPressKeyDict[app.DIK_F5]	= func(): return self.interface.ToggleSwitchbotWindow()
	onPressKeyDict[app.DIK_F7]	= func(): return self.interface.BuffNPCOpenWindow()
	onPressKeyDict[app.DIK_F8]	= func(): return self.interface.ToggleBattlePass()
	onPressKeyDict[app.DIK_F11]	= func(): return self.interface.OpenEventCalendar()
	if app.ENABLE_REWARD_SYSTEM:
		onPressKeyDict[app.DIK_F6]	= func(): return self.interface.OpenRewardWindow()
	onPressKeyDict[app.DIK_F12]	= func(): return self.OpenSwitch()
	onPressKeyDict[app.DIK_U]	= func(): return self.interface.ToggleCustomInventoryWindow()
	onPressKeyDict[app.DIK_F9]	= func(): return self.OpenNewBiolog()
	if app.ENABLE_SHAMAN_SYSTEM:
		onPressKeyDict[app.DIK_F10] = func(): return self.interface.ToggleShaman()
	onPressKeyDict[app.DIK_P]	= func(): return self.interface.ToggleDailyGiftWindow()
	onPressKeyDict[app.DIK_LALT]		= func(): return self.ShowName()
	onPressKeyDict[app.DIK_LCONTROL]	= func(): return self.ShowMouseImage()
	onPressKeyDict[app.DIK_SYSRQ]		= func(): return self.SaveScreen()
	onPressKeyDict[app.DIK_SPACE]		= func(): return self.StartAttack()
	onPressKeyDict[app.DIK_UP]			= func(): return self.MoveUp()
	onPressKeyDict[app.DIK_DOWN]		= func(): return self.MoveDown()
	onPressKeyDict[app.DIK_LEFT]		= func(): return self.MoveLeft()
	onPressKeyDict[app.DIK_RIGHT]		= func(): return self.MoveRight()
	onPressKeyDict[app.DIK_W]			= func(): return self.MoveUp()
	onPressKeyDict[app.DIK_S]			= func(): return self.MoveDown()
	onPressKeyDict[app.DIK_A]			= func(): return self.MoveLeft()
	onPressKeyDict[app.DIK_D]			= func(): return self.MoveRight()
	onPressKeyDict[app.DIK_E]			= func(): return app.RotateCamera(app.CAMERA_TO_POSITIVE)
	onPressKeyDict[app.DIK_R]			= func(): return app.ZoomCamera(app.CAMERA_TO_NEGATIVE)
	onPressKeyDict[app.DIK_T]			= func(): return app.PitchCamera(app.CAMERA_TO_NEGATIVE)
	onPressKeyDict[app.DIK_G]			= self.__PressGKey
	onPressKeyDict[app.DIK_Q]			= self.__PressQKey
	onPressKeyDict[app.DIK_NUMPAD9]		= func(): return app.MovieResetCamera()
	onPressKeyDict[app.DIK_NUMPAD4]		= func(): return app.MovieRotateCamera(app.CAMERA_TO_NEGATIVE)
	onPressKeyDict[app.DIK_NUMPAD6]		= func(): return app.MovieRotateCamera(app.CAMERA_TO_POSITIVE)
	onPressKeyDict[app.DIK_PGUP]		= func(): return app.MovieZoomCamera(app.CAMERA_TO_NEGATIVE)
	onPressKeyDict[app.DIK_PGDN]		= func(): return app.MovieZoomCamera(app.CAMERA_TO_POSITIVE)
	onPressKeyDict[app.DIK_NUMPAD8]		= func(): return app.MoviePitchCamera(app.CAMERA_TO_NEGATIVE)
	onPressKeyDict[app.DIK_NUMPAD2]		= func(): return app.MoviePitchCamera(app.CAMERA_TO_POSITIVE)
	onPressKeyDict[app.DIK_GRAVE]		= func(): return self.PickUpItem()
	onPressKeyDict[app.DIK_Z]			= func(): return self.PickUpItem()
	onPressKeyDict[app.DIK_X]			= func(): return self.interface.ActXOnExtend()
	onPressKeyDict[app.DIK_C]			= func(state = "STATUS"): return self.interface.ToggleCharacterWindow(state)
	onPressKeyDict[app.DIK_V]			= func(state = "SKILL"): return self.interface.ToggleCharacterWindow(state)
	onPressKeyDict[app.DIK_N]			= func(state = "QUEST"): return self.interface.ToggleCharacterWindow(state)
	onPressKeyDict[app.DIK_I]			= func(): return self.interface.ToggleInventoryWindow()
	onPressKeyDict[app.DIK_O]			= func(): return self.interface.ToggleDragonSoulWindowWithNoInfo()
	onPressKeyDict[app.DIK_M]			= func(): return self.interface.PressMKey()
	onPressKeyDict[app.DIK_ADD]			= func(): return self.interface.MiniMapScaleUp()
	onPressKeyDict[app.DIK_SUBTRACT]	= func(): return self.interface.MiniMapScaleDown()
	onPressKeyDict[app.DIK_L]			= func(): return self.interface.ToggleChatLogWindow()
	onPressKeyDict[app.DIK_COMMA]		= func(): return self.ShowConsole()
	onPressKeyDict[app.DIK_LSHIFT]		= func(): return self.__SetQuickPageMode()
	onPressKeyDict[app.DIK_J]			= func(): return self.__PressJKey()
	onPressKeyDict[app.DIK_H]			= func(): return self.__PressHKey()
	onPressKeyDict[app.DIK_B]			= func(): return self.__PressBKey()
	onPressKeyDict[app.DIK_F]			= func(): return self.__PressFKey()
	onPressKeyDict[app.DIK_K]			= func(): return self.interface.TogglePrivateShopPanelWindow()
	self.onPressKeyDict = onPressKeyDict
	var onClickKeyDict = {}
	onClickKeyDict[app.DIK_UP] = func(): return self.StopUp()
	onClickKeyDict[app.DIK_DOWN] = func(): return self.StopDown()
	onClickKeyDict[app.DIK_LEFT] = func(): return self.StopLeft()
	onClickKeyDict[app.DIK_RIGHT] = func(): return self.StopRight()
	onClickKeyDict[app.DIK_SPACE] = func(): return self.EndAttack()
	onClickKeyDict[app.DIK_W] = func(): return self.StopUp()
	onClickKeyDict[app.DIK_S] = func(): return self.StopDown()
	onClickKeyDict[app.DIK_A] = func(): return self.StopLeft()
	onClickKeyDict[app.DIK_D] = func(): return self.StopRight()
	onClickKeyDict[app.DIK_Q] = func(): return app.RotateCamera(app.CAMERA_STOP)
	onClickKeyDict[app.DIK_E] = func(): return app.RotateCamera(app.CAMERA_STOP)
	onClickKeyDict[app.DIK_R] = func(): return app.ZoomCamera(app.CAMERA_STOP)
	onClickKeyDict[app.DIK_F] = func(): return app.ZoomCamera(app.CAMERA_STOP)
	onClickKeyDict[app.DIK_T] = func(): return app.PitchCamera(app.CAMERA_STOP)
	onClickKeyDict[app.DIK_G] = func(): return self.__ReleaseGKey()
	onClickKeyDict[app.DIK_NUMPAD4] = func(): return app.MovieRotateCamera(app.CAMERA_STOP)
	onClickKeyDict[app.DIK_NUMPAD6] = func(): return app.MovieRotateCamera(app.CAMERA_STOP)
	onClickKeyDict[app.DIK_PGUP] = func(): return app.MovieZoomCamera(app.CAMERA_STOP)
	onClickKeyDict[app.DIK_PGDN] = func(): return app.MovieZoomCamera(app.CAMERA_STOP)
	onClickKeyDict[app.DIK_NUMPAD8] = func(): return app.MoviePitchCamera(app.CAMERA_STOP)
	onClickKeyDict[app.DIK_NUMPAD2] = func(): return app.MoviePitchCamera(app.CAMERA_STOP)
	onClickKeyDict[app.DIK_LALT] = func(): return self.HideName()
	onClickKeyDict[app.DIK_LCONTROL] = func(): return self.HideMouseImage()
	onClickKeyDict[app.DIK_LSHIFT] = func(): return self.__SetQuickSlotMode()
	if constInfo.PVPMODE_ACCELKEY_ENABLE:
		onClickKeyDict[app.DIK_B] = func(): return self.ChangePKMode()
	self.onClickKeyDict=onClickKeyDict


# game.py:515 GameWindow.__PressNumKey
func __PressNumKey(num):
	if app.IsPressed(app.DIK_LCONTROL) or app.IsPressed(app.DIK_RCONTROL):
		if num >= 1 and num <= 9:
			if(chrmgr.IsPossibleEmoticon(-1)):
				chrmgr.SetEmoticon(-1,int(num)-1)
				net.SendEmoticon(int(num)-1)
	else:
		if num >= 1 and num <= 4:
			self.pressNumber.call(num-1)


# game.py:527 GameWindow.OpenSwitch
func OpenSwitch():
	# Defect (ADR-0008): client/root/game.py:539 calls nonexistent net.SBOpen() before toggling switchbot; removed so F12 toggles switchbot cleanly.
	if self.wndSwitchBot.IsShow():
		self.wndSwitchBot.Close()
	else:
		self.wndSwitchBot.Open()


# game.py:534 GameWindow.__ClickBKey
func __ClickBKey():
	if app.IsPressed(app.DIK_LCONTROL) or app.IsPressed(app.DIK_RCONTROL):
		return
	else:
		if constInfo.PVPMODE_ACCELKEY_ENABLE:
			self.ChangePKMode()


# game.py:542 GameWindow.__PressJKey
func __PressJKey():
	if app.IsPressed(app.DIK_LCONTROL) or app.IsPressed(app.DIK_RCONTROL):
		if player.IsMountingHorse():
			net.SendChatPacket("/unmount")
		else:
			if not uiPrivateShopBuilder.IsBuildingPrivateShop():
				for i in range(player.INVENTORY_PAGE_SIZE*player.INVENTORY_PAGE_COUNT):
					if player.GetItemIndex(i) in [71114, 71116, 71118, 71120]:
						net.SendItemUsePacket(i)
						break


# game.py:553 GameWindow.__PressHKey
func __PressHKey():
	if app.IsPressed(app.DIK_LCONTROL) or app.IsPressed(app.DIK_RCONTROL):
		net.SendChatPacket("/user_horse_ride")
	else:
		self.interface.OpenHelpWindow()


# game.py:559 GameWindow.__PressBKey
func __PressBKey():
	var state
	if app.IsPressed(app.DIK_LCONTROL) or app.IsPressed(app.DIK_RCONTROL):
		net.SendChatPacket("/user_horse_back")
	else:
		state = "EMOTICON"
		self.interface.ToggleCharacterWindow(state)


# game.py:566 GameWindow.__PressFKey
func __PressFKey():
	if app.IsPressed(app.DIK_LCONTROL) or app.IsPressed(app.DIK_RCONTROL):
		net.SendChatPacket("/user_horse_feed")
	else:
		app.ZoomCamera(app.CAMERA_TO_POSITIVE)


# game.py:572 GameWindow.__PressGKey
func __PressGKey():
	if app.IsPressed(app.DIK_LCONTROL) or app.IsPressed(app.DIK_RCONTROL):
		net.SendChatPacket("/ride")
	else:
		if self.ShowNameFlag:
			self.interface.ToggleGuildWindow()
		else:
			app.PitchCamera(app.CAMERA_TO_POSITIVE)


# game.py:581 GameWindow.__ReleaseGKey
func __ReleaseGKey():
	app.PitchCamera(app.CAMERA_STOP)


# game.py:584 GameWindow.__PressQKey
func __PressQKey():
	if app.IsPressed(app.DIK_LCONTROL) or app.IsPressed(app.DIK_RCONTROL):
		if 0==interfaceModule.IsQBHide:
			interfaceModule.IsQBHide = 1
			self.interface.HideAllQuestButton()
		else:
			interfaceModule.IsQBHide = 0
			self.interface.ShowAllQuestButton()
	else:
		app.RotateCamera(app.CAMERA_TO_NEGATIVE)


# game.py:595 GameWindow.__SetQuickSlotMode
func __SetQuickSlotMode():
	self.pressNumber=self.__PressQuickSlot


# game.py:598 GameWindow.__SetQuickPageMode
func __SetQuickPageMode():
	self.pressNumber=self.__SelectQuickPage


# game.py:601 GameWindow.__PressQuickSlot
func __PressQuickSlot(localSlotIndex):
	if localeInfo.IsARABIC():
		if 0 <= localSlotIndex and localSlotIndex < 4:
			player.RequestUseLocalQuickSlot(3-localSlotIndex)
		else:
			player.RequestUseLocalQuickSlot(11-localSlotIndex)
	else:
		player.RequestUseLocalQuickSlot(localSlotIndex)


# game.py:610 GameWindow.__SelectQuickPage
func __SelectQuickPage(pageIndex):
	self.quickSlotPageIndex = pageIndex
	player.SetQuickPage(pageIndex)


# game.py:614 GameWindow.ToggleDebugInfo
func ToggleDebugInfo():
	self.isShowDebugInfo = not self.isShowDebugInfo
	if self.isShowDebugInfo:
		self.PrintCoord.Show()
		self.FrameRate.Show()
		self.Pitch.Show()
		self.Splat.Show()
		self.TextureNum.Show()
		self.ObjectNum.Show()
		self.ViewDistance.Show()
		self.PrintMousePos.Show()
	else:
		self.PrintCoord.Hide()
		self.FrameRate.Hide()
		self.Pitch.Hide()
		self.Splat.Hide()
		self.TextureNum.Hide()
		self.ObjectNum.Hide()
		self.ViewDistance.Hide()
		self.PrintMousePos.Hide()


# game.py:636 GameWindow.__BuildDebugInfo
func __BuildDebugInfo():
	self.PrintCoord = ui.TextLine_.new()
	self.PrintCoord.SetFontName(localeInfo.Get("UI_DEF_FONT"))
	self.PrintCoord.SetPosition(wndMgr.GetScreenWidth() - 270, 0)
	self.FrameRate = ui.TextLine_.new()
	self.FrameRate.SetFontName(localeInfo.Get("UI_DEF_FONT"))
	self.FrameRate.SetPosition(wndMgr.GetScreenWidth() - 270, 20)
	self.Pitch = ui.TextLine_.new()
	self.Pitch.SetFontName(localeInfo.Get("UI_DEF_FONT"))
	self.Pitch.SetPosition(wndMgr.GetScreenWidth() - 270, 40)
	self.Splat = ui.TextLine_.new()
	self.Splat.SetFontName(localeInfo.Get("UI_DEF_FONT"))
	self.Splat.SetPosition(wndMgr.GetScreenWidth() - 270, 60)
	self.PrintMousePos = ui.TextLine_.new()
	self.PrintMousePos.SetFontName(localeInfo.Get("UI_DEF_FONT"))
	self.PrintMousePos.SetPosition(wndMgr.GetScreenWidth() - 270, 80)
	self.TextureNum = ui.TextLine_.new()
	self.TextureNum.SetFontName(localeInfo.Get("UI_DEF_FONT"))
	self.TextureNum.SetPosition(wndMgr.GetScreenWidth() - 270, 100)
	self.ObjectNum = ui.TextLine_.new()
	self.ObjectNum.SetFontName(localeInfo.Get("UI_DEF_FONT"))
	self.ObjectNum.SetPosition(wndMgr.GetScreenWidth() - 270, 120)
	self.ViewDistance = ui.TextLine_.new()
	self.ViewDistance.SetFontName(localeInfo.Get("UI_DEF_FONT"))
	self.ViewDistance.SetPosition(0, 0)


# game.py:677 GameWindow.__NotifyError
func __NotifyError(msg):
	chat.AppendChat(chat.CHAT_TYPE_INFO, msg)


# game.py:680 GameWindow.ChangePKMode
func ChangePKMode():
	if not app.IsPressed(app.DIK_LCONTROL):
		return
	if player.GetStatus(player.LEVEL)<constInfo.PVPMODE_PROTECTED_LEVEL:
		self.__NotifyError(localeInfo.Get("OPTION_PVPMODE_PROTECT") % [constInfo.PVPMODE_PROTECTED_LEVEL])
		return
	var curTime = app.GetTime()
	if curTime - self.lastPKModeSendedTime < constInfo.PVPMODE_ACCELKEY_DELAY:
		return
	self.lastPKModeSendedTime = curTime
	var curPKMode = player.GetPKMode()
	var nextPKMode = curPKMode + 1
	if nextPKMode == player.PK_MODE_PROTECT:
		if 0 == player.GetGuildID():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("OPTION_PVPMODE_CANNOT_SET_GUILD_MODE"))
			nextPKMode = 0
		else:
			nextPKMode = player.PK_MODE_GUILD
	elif nextPKMode == player.PK_MODE_MAX_NUM:
		nextPKMode = 0
	net.SendChatPacket("/PKMode " + str(nextPKMode))
	print("/PKMode " + str(nextPKMode))


# game.py:710 GameWindow.OnChangePKMode
func OnChangePKMode():
	var curPKMode
	var _tup_721
	var alignment
	var grade
	self.interface.OnChangePKMode()
	self.__NotifyError(localeInfo.Get("OPTION_PVPMODE_MESSAGE_DICT")[player.GetPKMode()])
	if constInfo.PVPMODE_TEST_ENABLE:
		curPKMode = player.GetPKMode()
		_tup_721 = chr.testGetPKData()
		alignment = _tup_721[0]
		grade = _tup_721[1]
		self.pkModeNameDict = { 0 : "PEACE", 1 : "REVENGE", 2 : "FREE", 3 : "PROTECT", }
		self.testPKMode.SetText("Current PK Mode : " + self.pkModeNameDict.get(curPKMode, "UNKNOWN"))
		self.testAlignment.SetText("Current Alignment : " + str(alignment) + " (" + localeInfo.Get("TITLE_NAME_LIST")[grade] + ")")


# game.py:731 GameWindow.StartGame
func StartGame():
	self.RefreshInventory()
	self.RefreshEquipment()
	self.RefreshCharacter()
	self.RefreshSkill()


# game.py:738 GameWindow.CheckGameButton
func CheckGameButton():
	if self.interface:
		self.interface.CheckGameButton()


# game.py:742 GameWindow.RefreshAlignment
func RefreshAlignment():
	self.interface.RefreshAlignment()


# game.py:745 GameWindow.RefreshStatus
func RefreshStatus():
	self.CheckGameButton()
	if self.interface:
		self.interface.RefreshStatus()
	if self.playerGauge:
		self.playerGauge.RefreshGauge()


# game.py:754 GameWindow.RefreshStamina
func RefreshStamina():
	self.interface.RefreshStamina()


# game.py:757 GameWindow.RefreshSkill
func RefreshSkill():
	self.CheckGameButton()
	if self.interface:
		self.interface.RefreshSkill()


# game.py:762 GameWindow.RefreshQuest
func RefreshQuest():
	self.interface.RefreshQuest()


# game.py:765 GameWindow.RefreshMessenger
func RefreshMessenger():
	self.interface.RefreshMessenger()


# game.py:768 GameWindow.RefreshGuildInfoPage
func RefreshGuildInfoPage():
	self.interface.RefreshGuildInfoPage()


# game.py:771 GameWindow.RefreshGuildBoardPage
func RefreshGuildBoardPage():
	self.interface.RefreshGuildBoardPage()


# game.py:774 GameWindow.RefreshGuildMemberPage
func RefreshGuildMemberPage():
	self.interface.RefreshGuildMemberPage()


# game.py:777 GameWindow.RefreshGuildMemberPageGradeComboBox
func RefreshGuildMemberPageGradeComboBox():
	self.interface.RefreshGuildMemberPageGradeComboBox()


# game.py:780 GameWindow.RefreshGuildSkillPage
func RefreshGuildSkillPage():
	self.interface.RefreshGuildSkillPage()


# game.py:783 GameWindow.RefreshGuildGradePage
func RefreshGuildGradePage():
	self.interface.RefreshGuildGradePage()


# game.py:786 GameWindow.OnBlockMode
func OnBlockMode(mode):
	self.interface.OnBlockMode(mode)


# game.py:789 GameWindow.SetBodyCostumeHidden
func SetBodyCostumeHidden(hidden):
	constInfo.HIDDEN_BODY_COSTUME = int(hidden)
	self.interface.RefreshVisibleCostume()


# game.py:792 GameWindow.SetHairCostumeHidden
func SetHairCostumeHidden(hidden):
	constInfo.HIDDEN_HAIR_COSTUME = int(hidden)
	self.interface.RefreshVisibleCostume()


# game.py:795 GameWindow.SetSashCostumeHidden
func SetSashCostumeHidden(hidden):
	if app.ENABLE_SASH_SYSTEM:
		constInfo.HIDDEN_SASH_COSTUME = int(hidden)
		self.interface.RefreshVisibleCostume()
	else:
		pass


# game.py:801 GameWindow.SetAuraCostumeHidden
func SetAuraCostumeHidden(hidden):
	if app.ENABLE_AURA_SYSTEM:
		constInfo.HIDDEN_AURA_COSTUME = int(hidden)
		self.interface.RefreshVisibleCostume()
	else:
		pass


# game.py:807 GameWindow.SetWeaponCostumeHidden
func SetWeaponCostumeHidden(hidden):
	if app.ENABLE_WEAPON_COSTUME_SYSTEM:
		constInfo.HIDDEN_WEAPON_COSTUME = int(hidden)
		self.interface.RefreshVisibleCostume()
	else:
		pass


# game.py:813 GameWindow.OpenQuestWindow
func OpenQuestWindow(skin, idx):
	if constInfo.INPUT_IGNORE == 1:
		return
	else:
		self.interface.OpenQuestWindow(skin, idx)


# game.py:819 GameWindow.AskGuildName
func AskGuildName():
	var guildNameBoard = uiCommon.InputDialog.new()
	guildNameBoard.SetTitle(localeInfo.Get("GUILD_NAME"))
	guildNameBoard.SetAcceptEvent(self.ConfirmGuildName)
	guildNameBoard.SetCancelEvent(self.CancelGuildName)
	guildNameBoard.Open()
	self.guildNameBoard = guildNameBoard


# game.py:829 GameWindow.ConfirmGuildName
func ConfirmGuildName():
	var guildName = self.guildNameBoard.GetText()
	if not guildName:
		return
	if net.IsInsultIn(guildName):
		self.PopupMessage(localeInfo.Get("GUILD_CREATE_ERROR_INSULT_NAME"))
		return
	net.SendAnswerMakeGuildPacket(guildName)
	self.guildNameBoard.Close()
	self.guildNameBoard = null
	return true


# game.py:843 GameWindow.CancelGuildName
func CancelGuildName():
	self.guildNameBoard.Close()
	self.guildNameBoard = null
	return true


# game.py:849 GameWindow.PopupMessage
func PopupMessage(msg):
	self.stream.popupWindow.Close()
	self.stream.popupWindow.Open(msg, 0, localeInfo.Get("UI_OK"))


# game.py:853 GameWindow.BINARY_PopupMessage
func BINARY_PopupMessage(msg):
	msg = str(msg).replace("_", " ")
	self.stream.popupWindow.Close()
	self.stream.popupWindow.Open(msg, 0, localeInfo.Get("UI_OK"))


# game.py:859 GameWindow.OpenRefineDialog
func OpenRefineDialog(targetItemPos, nextGradeItemVnum, cost, prob, type = 0):
	self.interface.OpenRefineDialog(targetItemPos, nextGradeItemVnum, cost, prob, type)


# game.py:862 GameWindow.AppendMaterialToRefineDialog
func AppendMaterialToRefineDialog(vnum, count):
	self.interface.AppendMaterialToRefineDialog(vnum, count)


# game.py:865 GameWindow.RunUseSkillEvent
func RunUseSkillEvent(slotIndex, coolTime):
	self.interface.OnUseSkill(slotIndex, coolTime)


# game.py:868 GameWindow.ClearAffects
func ClearAffects():
	self.affectShower.ClearAffects()


# game.py:871 GameWindow.SetAffect
func SetAffect(affect):
	self.affectShower.SetAffect(affect)


# game.py:874 GameWindow.ResetAffect
func ResetAffect(affect):
	self.affectShower.ResetAffect(affect)


# game.py:878 GameWindow.BINARY_NEW_AddAffect
func BINARY_NEW_AddAffect(type, pointIdx, value, duration):
	self.affectShower.BINARY_NEW_AddAffect(type, pointIdx, value, duration)
	if chr.NEW_AFFECT_DRAGON_SOUL_DECK1 == type or chr.NEW_AFFECT_DRAGON_SOUL_DECK2 == type:
		self.interface.DragonSoulActivate(type - chr.NEW_AFFECT_DRAGON_SOUL_DECK1)
	elif chr.NEW_AFFECT_DRAGON_SOUL_QUALIFIED == type:
		self.BINARY_DragonSoulGiveQuilification()


# game.py:885 GameWindow.BINARY_NEW_RemoveAffect
func BINARY_NEW_RemoveAffect(type, pointIdx):
	self.affectShower.BINARY_NEW_RemoveAffect(type, pointIdx)
	if chr.NEW_AFFECT_DRAGON_SOUL_DECK1 == type or chr.NEW_AFFECT_DRAGON_SOUL_DECK2 == type:
		self.interface.DragonSoulDeactivate()


# game.py:892 GameWindow.ActivateSkillSlot
func ActivateSkillSlot(slotIndex):
	if self.interface:
		self.interface.OnActivateSkill(slotIndex)


# game.py:896 GameWindow.DeactivateSkillSlot
func DeactivateSkillSlot(slotIndex):
	if self.interface:
		self.interface.OnDeactivateSkill(slotIndex)


# game.py:900 GameWindow.RefreshEquipment
func RefreshEquipment():
	if self.interface:
		self.interface.RefreshInventory()


# game.py:904 GameWindow.RefreshInventory
func RefreshInventory():
	if self.interface:
		self.interface.RefreshInventory()
	# Reference game.py:926-927 calls unconditionally. A live select-to-reenter run reaches
	# here with the Close-nulled shower (Close nulls it while PHASE_WINDOW_GAME still
	# references the window); the exact caller chain is unconfirmed (single-frame trace).
	# Guard like self.interface above; behavior with a live shower is unchanged.
	if app.__NEW_SET_BONUS__ and self.affectShower:
		self.affectShower.CheckSetBonus()


# game.py:912 GameWindow.RefreshCharacter
func RefreshCharacter():
	if self.interface:
		self.interface.RefreshCharacter()


# game.py:916 GameWindow.OnGameOver
func OnGameOver():
	self.CloseTargetBoard()
	self.OpenRestartDialog()


# game.py:920 GameWindow.OpenRestartDialog
func OpenRestartDialog():
	self.interface.OpenRestartDialog()


# game.py:923 GameWindow.ChangeCurrentSkill
func ChangeCurrentSkill(skillSlotNumber):
	self.interface.OnChangeCurrentSkill(skillSlotNumber)


# game.py:927 GameWindow.SetPCTargetBoard
func SetPCTargetBoard(vid, name):
	self.targetBoard.Open(vid, name)
	if app.IsPressed(app.DIK_LCONTROL):
		if not player.IsSameEmpire(vid):
			return
		if player.IsMainCharacterIndex(vid):
			return
		elif chr.INSTANCE_TYPE_BUILDING == chr.GetInstanceType(vid):
			return
		self.interface.OpenWhisperDialog(name)


# game.py:943 GameWindow.RefreshTargetBoardByVID
func RefreshTargetBoardByVID(vid):
	self.targetBoard.RefreshByVID(vid)


# game.py:946 GameWindow.RefreshTargetBoardByName
func RefreshTargetBoardByName(name):
	self.targetBoard.RefreshByName(name)


# game.py:949 GameWindow.__RefreshTargetBoard
func __RefreshTargetBoard():
	self.targetBoard.Refresh()


# game.py:952 GameWindow.SetHPTargetBoard
func SetHPTargetBoard(vid, hpPercentage, iMinHP, iMaxHP, bElement):
	if vid != self.targetBoard.GetTargetVID():
		self.targetBoard.ResetTargetBoard()
		self.targetBoard.SetEnemyVID(vid)
	self.targetBoard.SetHP(hpPercentage, iMinHP, iMaxHP)
	self.targetBoard.SetElementImage(bElement)
	self.targetBoard.Show()


# game.py:959 GameWindow.SetHPAllianceTargetBoard
func SetHPAllianceTargetBoard(vid, hp, hpMax):
	if not vid:
		self.allyTargetBoard.Close()
		return
	if vid != self.allyTargetBoard.GetTargetVID():
		self.allyTargetBoard.ResetTargetBoard()
		self.allyTargetBoard.SetTarget(vid)
	self.allyTargetBoard.SetHP(hp, hpMax)
	self.allyTargetBoard.Show()


# game.py:968 GameWindow.CloseTargetBoardIfDifferent
func CloseTargetBoardIfDifferent(vid):
	if vid != self.targetBoard.GetTargetVID():
		self.targetBoard.Close()


# game.py:972 GameWindow.CloseTargetBoard
func CloseTargetBoard():
	self.targetBoard.Close()


# game.py:976 GameWindow.OpenEquipmentDialog
func OpenEquipmentDialog(vid):
	self.interface.OpenEquipmentDialog(vid)


# game.py:979 GameWindow.SetEquipmentDialogItem
func SetEquipmentDialogItem(vid, slotIndex, vnum, count, transmutation = 0, elementrefine = 0):
	self.interface.SetEquipmentDialogItem(vid, slotIndex, vnum, count, transmutation, elementrefine)


# game.py:982 GameWindow.SetEquipmentDialogSocket
func SetEquipmentDialogSocket(vid, slotIndex, socketIndex, value):
	self.interface.SetEquipmentDialogSocket(vid, slotIndex, socketIndex, value)


# game.py:985 GameWindow.SetEquipmentDialogAttr
func SetEquipmentDialogAttr(vid, slotIndex, attrIndex, type, value):
	self.interface.SetEquipmentDialogAttr(vid, slotIndex, attrIndex, type, value)


# game.py:989 GameWindow.ShowMapName
func ShowMapName(mapName, x, y):
	if self.mapNameShower:
		self.mapNameShower.ShowMapName(mapName, x, y)
	if self.interface:
		self.interface.SetMapName(mapName)


# game.py:1001 GameWindow.BINARY_OpenAtlasWindow
func BINARY_OpenAtlasWindow():
	self.interface.BINARY_OpenAtlasWindow()


# game.py:1005 GameWindow.OnRecvWhisper
func OnRecvWhisper(mode, name, line):
	if mode == chat.WHISPER_TYPE_GM:
		self.interface.RegisterGameMasterName(name)
	chat.AppendWhisper(mode, name, line)
	self.interface.RecvWhisper(name)


# game.py:1011 GameWindow.OnRecvWhisperSystemMessage
func OnRecvWhisperSystemMessage(mode, name, line):
	chat.AppendWhisper(chat.WHISPER_TYPE_SYSTEM, name, line)
	self.interface.RecvWhisper(name)


# game.py:1015 GameWindow.OnRecvWhisperError
func OnRecvWhisperError(mode, name, line):
	if localeInfo.Get("WHISPER_ERROR").has(mode):
		chat.AppendWhisper(chat.WHISPER_TYPE_SYSTEM, name, localeInfo.Get("WHISPER_ERROR")[mode].call(name))
	else:
		chat.AppendWhisper(chat.WHISPER_TYPE_SYSTEM, name, "Whisper Unknown Error(mode=%d, name=%s)" % [mode, name])
	self.interface.RecvWhisper(name)


# game.py:1022 GameWindow.RecvWhisper
func RecvWhisper(name):
	self.interface.RecvWhisper(name)


# game.py:1025 GameWindow.OnPickMoney
func OnPickMoney(money):
	chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("GAME_PICK_MONEY") % [money])


# game.py:1028 GameWindow.__LoadChannelInfo
func __LoadChannelInfo():
	var tokens
	var selServerID
	var selChannelID
	var regionID
	var _f := FileAccess.open("user://channel.inf", FileAccess.READ)
	var lines = _f.get_as_text().split("\n") if _f != null else []
	if _len(lines) > 0:
		tokens = lines[0].split()
		selServerID = int(tokens[0])
		selChannelID = int(tokens[1])
		if _len(tokens) == 3:
			regionID = int(tokens[2])
		return [regionID, selServerID, selChannelID]


# game.py:1042 GameWindow.__SeverInfo
func __SeverInfo(channelNumber, mapIndex):
	var _chNum = int(channelNumber.strip_edges())
	var _mapIdx = int(mapIndex.strip_edges())
	if _chNum == 99 or _mapIdx >= 10000:
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("MOVE_CHANNEL_NOTICE") % 0)
	else:
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("MOVE_CHANNEL_NOTICE") % _chNum)
	net.SetChannelNumber(_chNum)
	net.SetMapIndex(_mapIdx)
	var _tup_1052 = self.__LoadChannelInfo()
	var loadRegionID = _tup_1052[0]
	var loadServerID = _tup_1052[1]
	var loadChannelID = _tup_1052[2]
	var _svName = serverInfo.REGION_DICT[loadRegionID][loadServerID]["name"]
	var _chName = serverInfo.REGION_DICT[loadRegionID][loadServerID]["channel"]
	net.SetServerInfo(("%s, %s " % [_svName, "CH99" if _chNum == 99 else _chName[_chNum]["name"]]).strip_edges())
	self.interface.RefreshServerInfo()


# game.py:1057 GameWindow.OnShopError
func OnShopError(type):
	self.PopupMessage(localeInfo.Get("SHOP_ERROR_DICT")[type])


# game.py:1063 GameWindow.OnSafeBoxError
func OnSafeBoxError():
	self.PopupMessage(localeInfo.Get("SAFEBOX_ERROR"))


# game.py:1066 GameWindow.OnFishingSuccess
func OnFishingSuccess(isFish, fishName):
	chat.AppendChatWithDelay(chat.CHAT_TYPE_INFO, localeInfo.FISHING_SUCCESS(isFish, fishName), 2000)


# game.py:1070 GameWindow.OnFishingNotifyUnknown
func OnFishingNotifyUnknown():
	chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("FISHING_UNKNOWN"))


# game.py:1073 GameWindow.OnFishingWrongPlace
func OnFishingWrongPlace():
	chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("FISHING_WRONG_PLACE"))


# game.py:1077 GameWindow.OnFishingNotify
func OnFishingNotify(isFish, fishName):
	chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.FISHING_NOTIFY(isFish, fishName))


# game.py:1080 GameWindow.OnFishingFailure
func OnFishingFailure():
	chat.AppendChatWithDelay(chat.CHAT_TYPE_INFO, localeInfo.Get("FISHING_FAILURE"), 2000)


# game.py:1083 GameWindow.OnCannotPickItem
func OnCannotPickItem():
	chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("GAME_CANNOT_PICK_ITEM"))


# game.py:1087 GameWindow.OnCannotMining
func OnCannotMining():
	chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("GAME_CANNOT_MINING"))


# game.py:1091 GameWindow.OnCannotUseSkill
func OnCannotUseSkill(vid, type):
	if localeInfo.Get("USE_SKILL_ERROR_TAIL_DICT").has(type):
		textTail.RegisterInfoTail(vid, localeInfo.Get("USE_SKILL_ERROR_TAIL_DICT")[type])
	if localeInfo.Get("USE_SKILL_ERROR_CHAT_DICT").has(type):
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("USE_SKILL_ERROR_CHAT_DICT")[type])


# game.py:1098 GameWindow.OnCannotShotError
func OnCannotShotError(vid, type):
	textTail.RegisterInfoTail(vid, localeInfo.Get("SHOT_ERROR_TAIL_DICT").get(type, localeInfo.Get("SHOT_ERROR_UNKNOWN") % [type]))


# game.py:1102 GameWindow.StartPointReset
func StartPointReset():
	self.interface.OpenPointResetDialog()


# game.py:1106 GameWindow.StartShop
func StartShop(vid):
	self.interface.OpenShopDialog(vid)


# game.py:1109 GameWindow.EndShop
func EndShop():
	self.interface.CloseShopDialog()


# game.py:1112 GameWindow.RefreshShop
func RefreshShop():
	self.interface.RefreshShopDialog()


# game.py:1115 GameWindow.SetShopSellingPrice
func SetShopSellingPrice(Price):
	pass


# game.py:1119 GameWindow.StartExchange
func StartExchange():
	self.interface.StartExchange()


# game.py:1122 GameWindow.EndExchange
func EndExchange():
	self.interface.EndExchange()


# game.py:1125 GameWindow.RefreshExchange
func RefreshExchange():
	self.interface.RefreshExchange()


# game.py:1129 GameWindow.RecvPartyInviteQuestion
func RecvPartyInviteQuestion(leaderVID, leaderName):
	var partyInviteQuestionDialog = uiCommon.QuestionDialog.new()
	partyInviteQuestionDialog.SetText(leaderName + localeInfo.Get("PARTY_DO_YOU_JOIN"))
	partyInviteQuestionDialog.SetAcceptEvent(func(arg=true): return self.AnswerPartyInvite(arg))
	partyInviteQuestionDialog.SetCancelEvent(func(arg=false): return self.AnswerPartyInvite(arg))
	partyInviteQuestionDialog.Open()
	partyInviteQuestionDialog.partyLeaderVID = leaderVID
	self.partyInviteQuestionDialog = partyInviteQuestionDialog


# game.py:1138 GameWindow.AnswerPartyInvite
func AnswerPartyInvite(answer):
	if not self.partyInviteQuestionDialog:
		return
	var partyLeaderVID = self.partyInviteQuestionDialog.partyLeaderVID
	var distance = player.GetCharacterDistance(partyLeaderVID)
	if distance < 0.0 or distance > 5000:
		answer = false
	net.SendPartyInviteAnswerPacket(partyLeaderVID, answer)
	self.partyInviteQuestionDialog.Close()
	self.partyInviteQuestionDialog = null


# game.py:1154 GameWindow.AddPartyMember
func AddPartyMember(pid, name):
	self.interface.AddPartyMember(pid, name)


# game.py:1157 GameWindow.UpdatePartyMemberInfo
func UpdatePartyMemberInfo(pid):
	self.interface.UpdatePartyMemberInfo(pid)


# game.py:1160 GameWindow.RemovePartyMember
func RemovePartyMember(pid):
	self.interface.RemovePartyMember(pid)
	self.__RefreshTargetBoard()


# game.py:1164 GameWindow.LinkPartyMember
func LinkPartyMember(pid, vid):
	self.interface.LinkPartyMember(pid, vid)


# game.py:1167 GameWindow.UnlinkPartyMember
func UnlinkPartyMember(pid):
	self.interface.UnlinkPartyMember(pid)


# game.py:1170 GameWindow.UnlinkAllPartyMember
func UnlinkAllPartyMember():
	self.interface.UnlinkAllPartyMember()


# game.py:1173 GameWindow.ExitParty
func ExitParty():
	self.interface.ExitParty()
	self.RefreshTargetBoardByVID(self.targetBoard.GetTargetVID())


# game.py:1177 GameWindow.ChangePartyParameter
func ChangePartyParameter(distributionMode):
	self.interface.ChangePartyParameter(distributionMode)


# game.py:1181 GameWindow.OnMessengerAddFriendQuestion
func OnMessengerAddFriendQuestion(name):
	var messengerAddFriendQuestion = uiCommon.QuestionDialog2.new()
	messengerAddFriendQuestion.SetText1(localeInfo.Get("MESSENGER_DO_YOU_ACCEPT_ADD_FRIEND_1") % [name])
	messengerAddFriendQuestion.SetText2(localeInfo.Get("MESSENGER_DO_YOU_ACCEPT_ADD_FRIEND_2"))
	messengerAddFriendQuestion.SetAcceptEvent(self.OnAcceptAddFriend)
	messengerAddFriendQuestion.SetCancelEvent(self.OnDenyAddFriend)
	messengerAddFriendQuestion.Open()
	messengerAddFriendQuestion.name = name
	self.messengerAddFriendQuestion = messengerAddFriendQuestion


# game.py:1191 GameWindow.OnAcceptAddFriend
func OnAcceptAddFriend():
	var name = self.messengerAddFriendQuestion.name
	net.SendChatPacket("/messenger_auth y " + name)
	self.OnCloseAddFriendQuestionDialog()
	return true


# game.py:1197 GameWindow.OnDenyAddFriend
func OnDenyAddFriend():
	var name = self.messengerAddFriendQuestion.name
	net.SendChatPacket("/messenger_auth n " + name)
	self.OnCloseAddFriendQuestionDialog()
	return true


# game.py:1203 GameWindow.OnCloseAddFriendQuestionDialog
func OnCloseAddFriendQuestionDialog():
	self.messengerAddFriendQuestion.Close()
	self.messengerAddFriendQuestion = null
	return true


# game.py:1209 GameWindow.OpenSafeboxWindow
func OpenSafeboxWindow(size):
	self.interface.OpenSafeboxWindow(size)


# game.py:1212 GameWindow.RefreshSafebox
func RefreshSafebox():
	self.interface.RefreshSafebox()


# game.py:1215 GameWindow.RefreshSafeboxMoney
func RefreshSafeboxMoney():
	self.interface.RefreshSafeboxMoney()


# game.py:1219 GameWindow.OpenMallWindow
func OpenMallWindow(size):
	self.interface.OpenMallWindow(size)


# game.py:1222 GameWindow.RefreshMall
func RefreshMall():
	self.interface.RefreshMall()


# game.py:1227 GameWindow.RecvGuildInviteQuestion
func RecvGuildInviteQuestion(guildID, guildName):
	var guildInviteQuestionDialog = uiCommon.QuestionDialog.new()
	guildInviteQuestionDialog.SetText(guildName + localeInfo.Get("GUILD_DO_YOU_JOIN"))
	guildInviteQuestionDialog.SetAcceptEvent(func(arg=true): return self.AnswerGuildInvite(arg))
	guildInviteQuestionDialog.SetCancelEvent(func(arg=false): return self.AnswerGuildInvite(arg))
	guildInviteQuestionDialog.Open()
	guildInviteQuestionDialog.guildID = guildID
	self.guildInviteQuestionDialog = guildInviteQuestionDialog


# game.py:1236 GameWindow.AnswerGuildInvite
func AnswerGuildInvite(answer):
	if not self.guildInviteQuestionDialog:
		return
	var guildLeaderVID = self.guildInviteQuestionDialog.guildID
	net.SendGuildInviteAnswerPacket(guildLeaderVID, answer)
	self.guildInviteQuestionDialog.Close()
	self.guildInviteQuestionDialog = null


# game.py:1248 GameWindow.DeleteGuild
func DeleteGuild():
	self.interface.DeleteGuild()


# game.py:1252 GameWindow.ShowClock
func ShowClock(second):
	self.interface.ShowClock(second)


# game.py:1255 GameWindow.HideClock
func HideClock():
	self.interface.HideClock()


# game.py:1259 GameWindow.BINARY_ActEmotion
func BINARY_ActEmotion(emotionIndex):
	if self.interface.wndCharacter:
		self.interface.wndCharacter.ActEmotion(emotionIndex)


# game.py:1267 GameWindow.CheckFocus
func CheckFocus():
	if not self.IsFocus():
		if self.interface.IsOpenChat():
			self.interface.ToggleChat()
		self.SetFocus()


# game.py:1274 GameWindow.SaveScreen
func SaveScreen():
	var _tup_1282
	var succeeded
	var name
	var _tup_1284
	var _tup_1286
	print("save screen")
	if game.SCREENSHOT_CWDSAVE:
		var _ss_dir := ProjectSettings.globalize_path("user://screenshot/")
		if not DirAccess.dir_exists_absolute(_ss_dir):
			DirAccess.make_dir_recursive_absolute(_ss_dir)
		_tup_1282 = grp.SaveScreenShotToPath(_ss_dir)
		succeeded = _tup_1282[0]
		name = _tup_1282[1]
	elif game.SCREENSHOT_DIR:
		_tup_1284 = grp.SaveScreenShot(game.SCREENSHOT_DIR)
		succeeded = _tup_1284[0]
		name = _tup_1284[1]
	else:
		_tup_1286 = grp.SaveScreenShot()
		succeeded = _tup_1286[0]
		name = _tup_1286[1]
	if succeeded:
		pass
		"""
		chat.AppendChat(chat.CHAT_TYPE_INFO, name + localeInfo.Get("SCREENSHOT_SAVE1"))
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("SCREENSHOT_SAVE2"))
		"""
	else:
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("SCREENSHOT_SAVE_FAILURE"))


# game.py:1298 GameWindow.ShowConsole
func ShowConsole():
	if debugInfo.IsDebugMode() or true == self.consoleEnable:
		player.EndKeyWalkingImmediately()
		if self.console != null:
			self.console.OpenWindow()


# game.py:1303 GameWindow.ShowName
func ShowName():
	self.ShowNameFlag = true
	self.playerGauge.EnableShowAlways()
	player.SetQuickPage(self.quickSlotPageIndex+1)


# game.py:1309 GameWindow.__IsShowName
func __IsShowName():
	if systemSetting.IsAlwaysShowName():
		return true
	if self.ShowNameFlag:
		return true
	return false


# game.py:1320 GameWindow.HideName
func HideName():
	self.ShowNameFlag = false
	self.playerGauge.DisableShowAlways()
	player.SetQuickPage(self.quickSlotPageIndex)


# game.py:1325 GameWindow.ShowMouseImage
func ShowMouseImage():
	self.interface.ShowMouseImage()


# game.py:1328 GameWindow.HideMouseImage
func HideMouseImage():
	self.interface.HideMouseImage()


# game.py:1331 GameWindow.StartAttack
func StartAttack():
	player.SetAttackKeyState(true)


# game.py:1334 GameWindow.EndAttack
func EndAttack():
	player.SetAttackKeyState(false)


# game.py:1337 GameWindow.MoveUp
func MoveUp():
	player.SetSingleDIKKeyState(app.DIK_UP, true)


# game.py:1340 GameWindow.MoveDown
func MoveDown():
	player.SetSingleDIKKeyState(app.DIK_DOWN, true)


# game.py:1343 GameWindow.MoveLeft
func MoveLeft():
	player.SetSingleDIKKeyState(app.DIK_LEFT, true)


# game.py:1346 GameWindow.MoveRight
func MoveRight():
	player.SetSingleDIKKeyState(app.DIK_RIGHT, true)


# game.py:1349 GameWindow.StopUp
func StopUp():
	player.SetSingleDIKKeyState(app.DIK_UP, false)


# game.py:1352 GameWindow.StopDown
func StopDown():
	player.SetSingleDIKKeyState(app.DIK_DOWN, false)


# game.py:1355 GameWindow.StopLeft
func StopLeft():
	player.SetSingleDIKKeyState(app.DIK_LEFT, false)


# game.py:1358 GameWindow.StopRight
func StopRight():
	player.SetSingleDIKKeyState(app.DIK_RIGHT, false)


# game.py:1361 GameWindow.PickUpItem
func PickUpItem():
	player.PickCloseItemVector()


# game.py:1368 GameWindow.OnKeyDown
func OnKeyDown(key):
	if self.interface.wndWeb and self.interface.wndWeb.IsShow():
		return
	if key == app.DIK_ESC:
		self.RequestDropItem(false)
		constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(0)
	if self.onPressKeyDict.has(key):
		self.onPressKeyDict[key].call()
	return true


# game.py:1382 GameWindow.OnKeyUp
func OnKeyUp(key):
	if self.onClickKeyDict.has(key):
		self.onClickKeyDict[key].call()
	return true


# game.py:1392 GameWindow.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var hyperlink
	if self.interface.BUILD_OnMouseLeftButtonDown():
		return
	if mouseModule.mouseController.isAttached():
		self.CheckFocus()
	else:
		hyperlink = ui.GetHyperlink()
		if hyperlink:
			return
		else:
			self.CheckFocus()
			player.SetMouseState(player.MBT_LEFT, player.MBS_PRESS);
	return true


# game.py:1408 GameWindow.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	var attachedType
	var attachedItemIndex
	var attachedItemSlotPos
	var attachedItemCount
	var hyperlink
	var link
	if self.interface and self.interface.BUILD_OnMouseLeftButtonUp():
		return
	if mouseModule.mouseController.isAttached():
		attachedType = mouseModule.mouseController.GetAttachedType()
		attachedItemIndex = mouseModule.mouseController.GetAttachedItemIndex()
		attachedItemSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		attachedItemCount = mouseModule.mouseController.GetAttachedItemCount()
		if player.SLOT_TYPE_QUICK_SLOT == attachedType:
			player.RequestDeleteGlobalQuickSlot(attachedItemSlotPos)
		elif player.SLOT_TYPE_INVENTORY == attachedType:
			if player.ITEM_MONEY == attachedItemIndex:
				self.__PutMoney(attachedType, attachedItemCount, self.PickingCharacterIndex)
			else:
				self.__PutItem(attachedType, attachedItemIndex, attachedItemSlotPos, attachedItemCount, self.PickingCharacterIndex)
		elif player.SLOT_TYPE_DRAGON_SOUL_INVENTORY == attachedType:
			self.__PutItem(attachedType, attachedItemIndex, attachedItemSlotPos, attachedItemCount, self.PickingCharacterIndex)
		elif app.ENABLE_AURA_SYSTEM and player.SLOT_TYPE_AURA == attachedType:
			self.__PutItem(attachedType, attachedItemIndex, attachedItemSlotPos, attachedItemCount, self.PickingCharacterIndex)
		mouseModule.mouseController.DeattachObject()
	else:
		hyperlink = ui.GetHyperlink()
		if hyperlink:
			if app.IsPressed(app.DIK_LALT):
				link = chat.GetLinkFromHyperlink(hyperlink)
				ime.PasteString(link)
			else:
				self.interface.MakeHyperlinkTooltip(hyperlink)
			return
		else:
			player.SetMouseState(player.MBT_LEFT, player.MBS_CLICK)
	return true


# game.py:1456 GameWindow.__PutItem
func __PutItem(attachedType, attachedItemIndex, attachedItemSlotPos, attachedItemCount, dstChrID):
	var attachedInvenType
	if player.SLOT_TYPE_INVENTORY == attachedType or player.SLOT_TYPE_DRAGON_SOUL_INVENTORY == attachedType:
		attachedInvenType = player.SlotTypeToInvenType(attachedType)
		if chr.HasInstance(self.PickingCharacterIndex) and player.GetMainCharacterIndex() != dstChrID:
			if player.IsEquipmentSlot(attachedItemSlotPos) and player.SLOT_TYPE_DRAGON_SOUL_INVENTORY != attachedType:
				self.stream.popupWindow.Close()
				self.stream.popupWindow.Open(localeInfo.Get("EXCHANGE_FAILURE_EQUIP_ITEM"), 0, localeInfo.Get("UI_OK"))
			else:
				if chr.IsNPC(dstChrID):
					net.SendGiveItemPacket(dstChrID, attachedInvenType, attachedItemSlotPos, attachedItemCount)
					constInfo.AUTO_REFINE_TYPE = 2
					constInfo.AUTO_REFINE_DATA["NPC"][0] = dstChrID
					constInfo.AUTO_REFINE_DATA["NPC"][1] = attachedInvenType
					constInfo.AUTO_REFINE_DATA["NPC"][2] = attachedItemSlotPos
					constInfo.AUTO_REFINE_DATA["NPC"][3] = attachedItemCount
				elif chr.IsStone(dstChrID):
					net.SendGiveItemPacket(dstChrID, attachedInvenType, attachedItemSlotPos, attachedItemCount)
				else:
					net.SendExchangeStartPacket(dstChrID)
					net.SendExchangeItemAddPacket(attachedInvenType, attachedItemSlotPos, 0)
		else:
			self.__DropItem(attachedType, attachedItemIndex, attachedItemSlotPos, attachedItemCount)
	if app.ENABLE_AURA_SYSTEM and player.SLOT_TYPE_AURA == attachedType:
		self.__DropItem(attachedType, attachedItemIndex, attachedItemSlotPos, attachedItemCount)


# game.py:1484 GameWindow.__PutMoney
func __PutMoney(attachedType, attachedMoney, dstChrID):
	if chr.HasInstance(dstChrID) and player.GetMainCharacterIndex() != dstChrID:
		net.SendExchangeStartPacket(dstChrID)
		net.SendExchangeElkAddPacket(attachedMoney)
	else:
		self.__DropMoney(attachedType, attachedMoney)


# game.py:1491 GameWindow.__DropMoney
func __DropMoney(attachedType, attachedMoney):
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("DROP_ITEM_FAILURE_PRIVATE_SHOP"))
		return
	if attachedMoney>=1000:
		self.stream.popupWindow.Close()
		self.stream.popupWindow.Open(localeInfo.Get("DROP_MONEY_FAILURE_1000_OVER"), 0, localeInfo.Get("UI_OK"))
		return
	var itemDropQuestionDialog = uiCommon.QuestionDialog.new()
	itemDropQuestionDialog.SetText(localeInfo.Get("DO_YOU_DROP_MONEY") % [attachedMoney])
	itemDropQuestionDialog.SetAcceptEvent(func(arg=true): return self.RequestDropItem(arg))
	itemDropQuestionDialog.SetCancelEvent(func(arg=false): return self.RequestDropItem(arg))
	itemDropQuestionDialog.Open()
	itemDropQuestionDialog.dropType = attachedType
	itemDropQuestionDialog.dropCount = attachedMoney
	itemDropQuestionDialog.dropNumber = player.ITEM_MONEY
	self.itemDropQuestionDialog = itemDropQuestionDialog


# game.py:1513 GameWindow.__DropItem
func __DropItem(attachedType, attachedItemIndex, attachedItemSlotPos, attachedItemCount):
	var dropItemIndex
	var dropItemName
	var questionText
	var itemDropQuestionDialog
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("DROP_ITEM_FAILURE_PRIVATE_SHOP"))
		return
	if player.SLOT_TYPE_INVENTORY == attachedType and player.IsEquipmentSlot(attachedItemSlotPos):
		self.stream.popupWindow.Close()
		self.stream.popupWindow.Open(localeInfo.Get("DROP_ITEM_FAILURE_EQUIP_ITEM"), 0, localeInfo.Get("UI_OK"))
	else:
		if player.SLOT_TYPE_INVENTORY == attachedType:
			dropItemIndex = player.GetItemIndex(attachedItemSlotPos)
			item.SelectItem(dropItemIndex)
			dropItemName = item.GetItemName()
			questionText = localeInfo.HOW_MANY_ITEM_DO_YOU_DROP(dropItemName, attachedItemCount)
			itemDropQuestionDialog = uiCommon.QuestionDialogItem.new()
			itemDropQuestionDialog.SetText(questionText)
			itemDropQuestionDialog.SetAcceptEvent(func(arg=true): return self.RequestDropItem(arg))
			itemDropQuestionDialog.SetDestroyEvent(func(arg=true): return self.RequestDestroyItem(arg))
			itemDropQuestionDialog.SetCancelEvent(func(arg=false): return self.RequestDropItem(arg))
			itemDropQuestionDialog.Open()
			itemDropQuestionDialog.dropType = attachedType
			itemDropQuestionDialog.dropNumber = attachedItemSlotPos
			itemDropQuestionDialog.dropCount = attachedItemCount
			self.itemDropQuestionDialog = itemDropQuestionDialog
			constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)
		elif player.SLOT_TYPE_DRAGON_SOUL_INVENTORY == attachedType:
			dropItemIndex = player.GetItemIndex(player.DRAGON_SOUL_INVENTORY, attachedItemSlotPos)
			item.SelectItem(dropItemIndex)
			dropItemName = item.GetItemName()
			questionText = localeInfo.HOW_MANY_ITEM_DO_YOU_DROP(dropItemName, attachedItemCount)
			itemDropQuestionDialog = uiCommon.QuestionDialog.new()
			itemDropQuestionDialog.SetText(questionText)
			itemDropQuestionDialog.SetAcceptEvent(func(arg=true): return self.RequestDropItem(arg))
			itemDropQuestionDialog.SetCancelEvent(func(arg=false): return self.RequestDropItem(arg))
			itemDropQuestionDialog.Open()
			itemDropQuestionDialog.dropType = attachedType
			itemDropQuestionDialog.dropNumber = attachedItemSlotPos
			itemDropQuestionDialog.dropCount = attachedItemCount
			self.itemDropQuestionDialog = itemDropQuestionDialog
			constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)
		if app.ENABLE_AURA_SYSTEM and player.SLOT_TYPE_AURA == attachedType:
			net.SendAuraRefineCheckOut(attachedItemSlotPos, player.GetAuraRefineWindowType())


# game.py:1574 GameWindow.RequestDropItem
func RequestDropItem(answer):
	var dropType
	var dropCount
	var dropNumber
	if not self.itemDropQuestionDialog:
		return
	if answer:
		dropType = self.itemDropQuestionDialog.dropType
		dropCount = self.itemDropQuestionDialog.dropCount
		dropNumber = self.itemDropQuestionDialog.dropNumber
		if player.SLOT_TYPE_INVENTORY == dropType:
			if dropNumber == player.ITEM_MONEY:
				net.SendGoldDropPacketNew(dropCount)
				snd.PlaySound("sound/ui/money.wav")
			else:
				self.__SendDropItemPacket(dropNumber, dropCount)
		elif player.SLOT_TYPE_DRAGON_SOUL_INVENTORY == dropType:
				self.__SendDropItemPacket(dropNumber, dropCount, player.DRAGON_SOUL_INVENTORY)
	self.itemDropQuestionDialog.Close()
	self.itemDropQuestionDialog = null
	constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(0)


# game.py:1602 GameWindow.RequestDestroyItem
func RequestDestroyItem(answer):
	var dropType
	var dropNumber
	if not self.itemDropQuestionDialog:
		return
	if answer:
		dropType = self.itemDropQuestionDialog.dropType
		dropNumber = self.itemDropQuestionDialog.dropNumber
		if player.SLOT_TYPE_INVENTORY == dropType:
			if dropNumber == player.ITEM_MONEY:
				return
			else:
				self.__SendDestroyItemPacket(dropNumber)
	self.itemDropQuestionDialog.Close()
	self.itemDropQuestionDialog = null
	constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(0)


# game.py:1619 GameWindow.__SendDropItemPacket
func __SendDropItemPacket(itemVNum, itemCount, itemInvenType = player.INVENTORY):
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("DROP_ITEM_FAILURE_PRIVATE_SHOP"))
		return
	net.SendItemDropPacketNew(itemInvenType, itemVNum, itemCount)


# game.py:1627 GameWindow.__SendDestroyItemPacket
func __SendDestroyItemPacket(itemVNum, itemInvenType = player.INVENTORY):
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("DROP_ITEM_FAILURE_PRIVATE_SHOP"))
		return
	net.SendItemDestroyPacket(itemVNum)


# game.py:1633 GameWindow.OnMouseRightButtonDown
func OnMouseRightButtonDown():
	self.CheckFocus()
	if mouseModule.mouseController.isAttached():
		mouseModule.mouseController.DeattachObject()
	else:
		player.SetMouseState(player.MBT_RIGHT, player.MBS_PRESS)
	return true


# game.py:1645 GameWindow.OnMouseRightButtonUp
func OnMouseRightButtonUp():
	if mouseModule.mouseController.isAttached():
		return true
	player.SetMouseState(player.MBT_RIGHT, player.MBS_CLICK)
	return true


# game.py:1652 GameWindow.OnMouseMiddleButtonDown
func OnMouseMiddleButtonDown():
	player.SetMouseMiddleButtonState(player.MBS_PRESS)


# game.py:1655 GameWindow.OnMouseMiddleButtonUp
func OnMouseMiddleButtonUp():
	player.SetMouseMiddleButtonState(player.MBS_CLICK)


# game.py:1658 GameWindow.OnUpdate
func OnUpdate():
	app.UpdateGame()
	if self.is_warping_close:
		return
	if 1 == constInfo.ENABLE_PICKUP:
		self.PickUpItem()
	if self.mapNameShower.IsShow():
		self.mapNameShower.Update()
	if self.isShowDebugInfo:
		self.UpdateDebugInfo()
	if self.enableXMasBoom:
		self.__XMasBoom_Update()
	self.litere_event.Hide()
	self.interface.BUILD_OnUpdate()
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		uiPrivateShop.UpdateTitleBoard()


# game.py:1688 GameWindow.UpdateDebugInfo
func UpdateDebugInfo():
	var _tup_1691 = player.GetMainCharacterPosition()
	var x = _tup_1691[0]
	var y = _tup_1691[1]
	var z = _tup_1691[2]
	var nUpdateTime = app.GetUpdateTime()
	var nUpdateFPS = app.GetUpdateFPS()
	var nRenderFPS = app.GetRenderFPS()
	var nFaceCount = app.GetFaceCount()
	var fFaceSpeed = app.GetFaceSpeed()
	var nST = background.GetRenderShadowTime()
	var _tup_1698 = app.GetRenderTime()
	var fAveRT = _tup_1698[0]
	var nCurRT = _tup_1698[1]
	var _tup_1699 = background.GetDistanceSetInfo()
	var iNum = _tup_1699[0]
	var fFogStart = _tup_1699[1]
	var fFogEnd = _tup_1699[2]
	var fFarCilp = _tup_1699[3]
	var _tup_1700 = background.GetRenderedSplatNum()
	var iPatch = _tup_1700[0]
	var iSplat = _tup_1700[1]
	var fSplatRatio = _tup_1700[2]
	var sTextureNum = _tup_1700[3]
	if iPatch == 0:
		iPatch = 1
	self.PrintCoord.SetText("Coordinate: %.2f %.2f %.2f ATM: %d" % [x, y, z, app.GetAvailableTextureMemory()/(1024*1024)])
	var _tup_1707 = wndMgr.GetMousePosition()
	var xMouse = _tup_1707[0]
	var yMouse = _tup_1707[1]
	self.PrintMousePos.SetText("MousePosition: %d %d" % [xMouse, yMouse])
	self.FrameRate.SetText("UFPS: %3d UT: %3d FS %.2f" % [nUpdateFPS, nUpdateTime, fFaceSpeed])
	if fAveRT>1.0:
		self.Pitch.SetText("RFPS: %3d RT:%.2f(%3d) FC: %d(%.2f) " % [nRenderFPS, fAveRT, nCurRT, nFaceCount, nFaceCount/fAveRT])
	self.Splat.SetText("PATCH: %d SPLAT: %d BAD(%.2f)" % [iPatch, iSplat, fSplatRatio])
	self.ViewDistance.SetText("Num : %d, FS : %f, FE : %f, FC : %f" % [iNum, fFogStart, fFogEnd, fFarCilp])


# game.py:1721 GameWindow.OnRender
func OnRender():
	app.RenderGame()
	if self.is_warping_close:
		return
	var _tup_1727 = app.GetCursorPosition()
	var x = _tup_1727[0]
	var y = _tup_1727[1]
	textTail.UpdateAllTextTail()
	if wndMgr.IsPickedWindow(self.hWnd):
		self.PickingCharacterIndex = chr.Pick()
		if -1 != self.PickingCharacterIndex:
			textTail.ShowCharacterTextTail(self.PickingCharacterIndex)
		if 0 != self.targetBoard.GetTargetVID():
			textTail.ShowCharacterTextTail(self.targetBoard.GetTargetVID())
		if not self.__IsShowName():
			self.PickingItemIndex = item.Pick()
			if -1 != self.PickingItemIndex:
				textTail.ShowItemTextTail(self.PickingItemIndex)
	if self.__IsShowName():
		textTail.ShowAllTextTail()
		self.PickingItemIndex = textTail.Pick(x, y)
	textTail.UpdateShowingTextTail()
	textTail.ArrangeTextTail()
	if -1 != self.PickingItemIndex:
		textTail.SelectItemName(self.PickingItemIndex)
	grp.PopState()
	grp.SetInterfaceRenderState()
	textTail.Render()
	textTail.HideAllTextTail()


# game.py:1769 GameWindow.OnPressEscapeKey
func OnPressEscapeKey():
	if app.TARGET == app.GetCursor():
		app.SetCursor(app.NORMAL)
	elif mouseModule.mouseController.isAttached():
		mouseModule.mouseController.DeattachObject()
	else:
		self.interface.OpenSystemDialog()
	return true


# game.py:1781 GameWindow.OnIMEReturn
func OnIMEReturn():
	if self.interface == null:
		return true
	if app.IsPressed(app.DIK_LSHIFT):
		self.interface.OpenWhisperDialogWithoutTarget()
	else:
		self.interface.ToggleChat()
	return true


# game.py:1788 GameWindow.OnPressExitKey
func OnPressExitKey():
	self.interface.ToggleSystemDialog()
	return true


# game.py:1796 GameWindow.BINARY_AddItemToExchange
func BINARY_AddItemToExchange(inven_type, inven_pos, display_pos):
	if inven_type == player.INVENTORY:
		self.interface.CantTradableItemExchange(display_pos, inven_pos)


# game.py:1802 GameWindow.BINARY_LoverInfo
func BINARY_LoverInfo(name, lovePoint):
	if self.interface.wndMessenger:
		self.interface.wndMessenger.OnAddLover(name, lovePoint)
	if self.affectShower:
		self.affectShower.SetLoverInfo(name, lovePoint)


# game.py:1808 GameWindow.BINARY_UpdateLovePoint
func BINARY_UpdateLovePoint(lovePoint):
	if self.interface.wndMessenger:
		self.interface.wndMessenger.OnUpdateLovePoint(lovePoint)
	if self.affectShower:
		self.affectShower.OnUpdateLovePoint(lovePoint)


# game.py:1815 GameWindow.BINARY_AddTargetMonsterDropInfo
func BINARY_AddTargetMonsterDropInfo(raceNum, itemVnum, itemCount, rarity = 0):
	var baseVnum
	if not raceNum in uiTarget.MONSTER_INFO_DATA:
		uiTarget.MONSTER_INFO_DATA[raceNum] = {"items": []}
	var curList = uiTarget.MONSTER_INFO_DATA[raceNum]["items"]
	var isUpgradeable = false
	var isMetin = false
	item.SelectItem(itemVnum)
	if item.GetItemType() == item.ITEM_TYPE_WEAPON or item.GetItemType() == item.ITEM_TYPE_ARMOR:
		isUpgradeable = true
	elif item.GetItemType() == item.ITEM_TYPE_METIN:
		isMetin = true
	for curItem in curList:
		if isUpgradeable:
			if curItem.has("vnum_list") and curItem["vnum_list"][0] / 10 * 10 == itemVnum / 10 * 10:
				if not (itemVnum in curItem["vnum_list"]):
					curItem["vnum_list"].append(itemVnum)
				return
		elif isMetin:
			if curItem.has("vnum_list"):
				baseVnum = curItem["vnum_list"][0]
			if curItem.has("vnum_list") and (baseVnum - baseVnum%1000) == (itemVnum - itemVnum%1000):
				if not (itemVnum in curItem["vnum_list"]):
					curItem["vnum_list"].append(itemVnum)
				return
		else:
			if curItem.has("vnum") and curItem["vnum"] == itemVnum and curItem["count"] == itemCount:
				return
	if isUpgradeable or isMetin:
		curList.append({"vnum_list":[itemVnum], "count":itemCount, "rarity":rarity})
	else:
		curList.append({"vnum":itemVnum, "count":itemCount, "rarity":rarity})


# game.py:1847 GameWindow.BINARY_RefreshTargetMonsterDropInfo
func BINARY_RefreshTargetMonsterDropInfo(raceNum):
	self.targetBoard.RefreshMonsterInfoBoard()


# game.py:1850 GameWindow.BINARY_OnQuestConfirm
func BINARY_OnQuestConfirm(msg, timeout, pid):
	var confirmDialog = uiCommon.QuestionDialogWithTimeLimit.new()
	confirmDialog.Open(msg, timeout)
	confirmDialog.SetAcceptEvent(func(answer=true, pid=pid): net.SendQuestConfirmPacket(int(answer), pid); self.confirmDialog.Hide())
	confirmDialog.SetCancelEvent(func(answer=false, pid=pid): net.SendQuestConfirmPacket(int(answer), pid); self.confirmDialog.Hide())
	self.confirmDialog = confirmDialog


# game.py:1859 GameWindow.BINARY_Cube_Open
func BINARY_Cube_Open(npcVNUM):
	var cubeInfoList
	var i
	var j
	var _tup_1877
	var itemVnum
	var itemCount
	self.currentCubeNPC = npcVNUM
	self.interface.OpenCubeWindow()
	if not (npcVNUM in self.cubeInformation):
		net.SendChatPacket("/cube r_info")
	else:
		cubeInfoList = self.cubeInformation[npcVNUM]
		i = 0
		for cubeInfo in cubeInfoList:
			self.interface.wndCube.AddCubeResultItem(cubeInfo["vnum"], cubeInfo["count"])
			j = 0
			for materialList in cubeInfo["materialList"]:
				for materialInfo in materialList:
					_tup_1877 = materialInfo
					itemVnum = _tup_1877[0]
					itemCount = _tup_1877[1]
					self.interface.wndCube.AddMaterialInfo(i, j, itemVnum, itemCount)
				j = j + 1
			i = i + 1
		self.interface.wndCube.Refresh()


# game.py:1885 GameWindow.BINARY_Cube_Close
func BINARY_Cube_Close():
	self.interface.CloseCubeWindow()


# game.py:1889 GameWindow.BINARY_Cube_UpdateInfo
func BINARY_Cube_UpdateInfo(gold, itemVnum, count):
	self.interface.UpdateCubeInfo(gold, itemVnum, count)


# game.py:1892 GameWindow.BINARY_Cube_Succeed
func BINARY_Cube_Succeed(itemVnum, count):
	print("ĹĄďż˝ďż˝ ďż˝ďż˝ďż˝ďż˝ ďż˝ďż˝ďż˝ďż˝")
	self.interface.SucceedCubeWork(itemVnum, count)
	pass


# game.py:1897 GameWindow.BINARY_Cube_Failed
func BINARY_Cube_Failed():
	print("ĹĄďż˝ďż˝ ďż˝ďż˝ďż˝ďż˝ ďż˝ďż˝ďż˝ďż˝")
	self.interface.FailedCubeWork()
	pass


# game.py:1902 GameWindow.BINARY_Cube_ResultList
func BINARY_Cube_ResultList(npcVNUM, listText):
	var eachInfo
	var itemVnum
	var itemCount
	if npcVNUM == 0:
		npcVNUM = self.currentCubeNPC
	self.cubeInformation[npcVNUM] = []
	for eachInfoText in listText.split("/"):
		eachInfo = eachInfoText.split(",")
		itemVnum = int(eachInfo[0])
		itemCount = int(eachInfo[1])
		self.cubeInformation[npcVNUM].append({"vnum": itemVnum, "count": itemCount})
		self.interface.wndCube.AddCubeResultItem(itemVnum, itemCount)
	var resultCount = _len(self.cubeInformation[npcVNUM])
	var requestCount = 7
	var modCount = resultCount % requestCount
	var splitCount = resultCount / requestCount
	for i in range(splitCount):
		net.SendChatPacket("/cube r_info %d %d" % [i * requestCount, requestCount])
	if 0 < modCount:
		net.SendChatPacket("/cube r_info %d %d" % [splitCount * requestCount, modCount])
	pass


# game.py:1938 GameWindow.BINARY_Cube_MaterialInfo
func BINARY_Cube_MaterialInfo(startIndex, listCount, listText):
	var materialList
	var gold
	var splitResult
	var eachMaterialList
	var i
	var complicatedList
	var _tup_1972
	var itemVnum
	var itemCount
	var _tup_1980
	if 3 > _len(listText):
		dbg.TraceError("Wrong Cube Material Infomation")
		return 0
	var eachResultList = listText.split("@")
	var cubeInfo = self.cubeInformation[self.currentCubeNPC]
	var itemIndex = 0
	for eachResultText in eachResultList:
		cubeInfo[startIndex + itemIndex]["materialList"] = [[], [], [], [], []]
		materialList = cubeInfo[startIndex + itemIndex]["materialList"]
		gold = 0
		splitResult = eachResultText.split("/")
		if 1 < _len(splitResult):
			gold = int(splitResult[1])
		eachMaterialList = splitResult[0].split("&")
		i = 0
		for eachMaterialText in eachMaterialList:
			complicatedList = eachMaterialText.split("|")
			if 0 < _len(complicatedList):
				for complicatedText in complicatedList:
					_tup_1972 = complicatedText.split(",")
					itemVnum = _tup_1972[0]
					itemCount = _tup_1972[1]
					itemVnum = int(itemVnum)
					itemCount = int(itemCount)
					self.interface.wndCube.AddMaterialInfo(itemIndex + startIndex, i, itemVnum, itemCount)
					materialList[i].append([itemVnum, itemCount])
			else:
				_tup_1980 = eachMaterialText.split(",")
				itemVnum = _tup_1980[0]
				itemCount = _tup_1980[1]
				itemVnum = int(itemVnum)
				itemCount = int(itemCount)
				self.interface.wndCube.AddMaterialInfo(itemIndex + startIndex, i, itemVnum, itemCount)
				materialList[i].append([itemVnum, itemCount])
			i = i + 1
		itemIndex = itemIndex + 1
	self.interface.wndCube.Refresh()
	pass


# game.py:2004 GameWindow.BINARY_Cards_UpdateInfo
func BINARY_Cards_UpdateInfo(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, hand_4, hand_4_v, hand_5, hand_5_v, cards_left, points):
	self.interface.UpdateCardsInfo(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, hand_4, hand_4_v, hand_5, hand_5_v, cards_left, points)


# game.py:2007 GameWindow.BINARY_Cards_FieldUpdateInfo
func BINARY_Cards_FieldUpdateInfo(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, points):
	self.interface.UpdateCardsFieldInfo(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, points)


# game.py:2010 GameWindow.BINARY_Cards_PutReward
func BINARY_Cards_PutReward(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, points):
	self.interface.CardsPutReward(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, points)


# game.py:2013 GameWindow.BINARY_Cards_ShowIcon
func BINARY_Cards_ShowIcon():
	pass


# game.py:2018 GameWindow.BINARY_Cards_Open
func BINARY_Cards_Open(safemode):
	self.interface.OpenCardsWindow(safemode)


# game.py:2022 GameWindow.BINARY_Highlight_Item
func BINARY_Highlight_Item(inven_type, inven_pos):
	if self.interface:
		self.interface.Highligt_Item(inven_type, inven_pos)


# game.py:2026 GameWindow.BINARY_DragonSoulGiveQuilification
func BINARY_DragonSoulGiveQuilification():
	self.interface.DragonSoulGiveQuilification()


# game.py:2029 GameWindow.BINARY_DragonSoulRefineWindow_Open
func BINARY_DragonSoulRefineWindow_Open():
	self.interface.OpenDragonSoulRefineWindow()


# game.py:2032 GameWindow.BINARY_DragonSoulRefineWindow_RefineFail
func BINARY_DragonSoulRefineWindow_RefineFail(reason, inven_type, inven_pos):
	self.interface.FailDragonSoulRefine(reason, inven_type, inven_pos)


# game.py:2035 GameWindow.BINARY_DragonSoulRefineWindow_RefineSucceed
func BINARY_DragonSoulRefineWindow_RefineSucceed(inven_type, inven_pos):
	self.interface.SucceedDragonSoulRefine(inven_type, inven_pos)


# game.py:2040 GameWindow.BINARY_SetBigMessage
func BINARY_SetBigMessage(message):
	self.interface.bigBoard.SetTip(message)


# game.py:2043 GameWindow.BINARY_SetTipMessage
func BINARY_SetTipMessage(message):
	self.interface.tipBoard.SetTip(message)


# game.py:2047 GameWindow.BINARY_RecieveWhisperDetails
func BINARY_RecieveWhisperDetails(name, country):
	if self.interface:
		self.interface.RecieveWhisperDetails(name, country)


# game.py:2050 GameWindow.BINARY_AppendNotifyMessage
func BINARY_AppendNotifyMessage(type):
	if not type in localeInfo.Get("NOTIFY_MESSAGE"):
		return
	chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("NOTIFY_MESSAGE")[type])


# game.py:2056 GameWindow.DailyGiftEvent
func DailyGiftEvent(flag):
	flag = int(flag)
	if flag:
		self.interface.ShowGift()
	else:
		self.interface.HideGift()
	constInfo.DAILY_GIFT_EVENT = flag


# game.py:2063 GameWindow.BINARY_ClearDailyGift
func BINARY_ClearDailyGift():
	if self.interface:
		self.interface.ClearDailyGift()


# game.py:2066 GameWindow.BINARY_DailyGiftCash
func BINARY_DailyGiftCash(cash):
	if self.interface:
		self.interface.SetDailyGiftCash(cash)


# game.py:2069 GameWindow.BINARY_RecieveDailyGift
func BINARY_RecieveDailyGift(day, week, itemVnum, itemCount, collectTime, itemCost, collectStatus):
	if self.interface:
		self.interface.AddDailyGift(day, week, itemVnum, itemCount, collectTime, itemCost, collectStatus)


# game.py:2072 GameWindow.BINARY_Guild_EnterGuildArea
func BINARY_Guild_EnterGuildArea(areaID):
	self.interface.BULID_EnterGuildArea(areaID)


# game.py:2075 GameWindow.BINARY_Guild_ExitGuildArea
func BINARY_Guild_ExitGuildArea(areaID):
	self.interface.BULID_ExitGuildArea(areaID)


# game.py:2078 GameWindow.BINARY_GuildWar_OnSendDeclare
func BINARY_GuildWar_OnSendDeclare(guildID):
	pass


# game.py:2081 GameWindow.BINARY_GuildWar_OnRecvDeclare
func BINARY_GuildWar_OnRecvDeclare(guildID, warType):
	var mainCharacterName = player.GetMainCharacterName()
	var masterName = guild.GetGuildMasterName()
	if mainCharacterName == masterName:
		self.__GuildWar_OpenAskDialog(guildID, warType)


# game.py:2087 GameWindow.BINARY_GuildWar_OnRecvPoint
func BINARY_GuildWar_OnRecvPoint(gainGuildID, opponentGuildID, point):
	self.interface.OnRecvGuildWarPoint(gainGuildID, opponentGuildID, point)


# game.py:2090 GameWindow.BINARY_GuildWar_OnStart
func BINARY_GuildWar_OnStart(guildSelf, guildOpp):
	self.interface.OnStartGuildWar(guildSelf, guildOpp)


# game.py:2093 GameWindow.BINARY_GuildWar_OnEnd
func BINARY_GuildWar_OnEnd(guildSelf, guildOpp):
	self.interface.OnEndGuildWar(guildSelf, guildOpp)


# game.py:2096 GameWindow.BINARY_BettingGuildWar_SetObserverMode
func BINARY_BettingGuildWar_SetObserverMode(isEnable):
	self.interface.BINARY_SetObserverMode(isEnable)


# game.py:2099 GameWindow.BINARY_BettingGuildWar_UpdateObserverCount
func BINARY_BettingGuildWar_UpdateObserverCount(observerCount):
	self.interface.wndMiniMap.UpdateObserverCount(observerCount)


# game.py:2102 GameWindow.__GuildWar_UpdateMemberCount
func __GuildWar_UpdateMemberCount(guildID1, memberCount1, guildID2, memberCount2, observerCount):
	guildID1 = int(guildID1)
	guildID2 = int(guildID2)
	memberCount1 = int(memberCount1)
	memberCount2 = int(memberCount2)
	observerCount = int(observerCount)
	self.interface.UpdateMemberCount(guildID1, memberCount1, guildID2, memberCount2)
	self.interface.wndMiniMap.UpdateObserverCount(observerCount)


# game.py:2112 GameWindow.__GuildWar_OpenAskDialog
func __GuildWar_OpenAskDialog(guildID, warType):
	var guildName = guild.GetGuildName(guildID)
	if "Noname" == guildName:
		return
	var questionDialog = uiGuild.AcceptGuildWarDialog.new()
	questionDialog.SAFE_SetAcceptEvent(self.__GuildWar_OnAccept)
	questionDialog.SAFE_SetCancelEvent(self.__GuildWar_OnDecline)
	questionDialog.Open(guildName, warType)
	self.guildWarQuestionDialog = questionDialog


# game.py:2129 GameWindow.__GuildWar_CloseAskDialog
func __GuildWar_CloseAskDialog():
	self.guildWarQuestionDialog.Close()
	self.guildWarQuestionDialog = null


# game.py:2133 GameWindow.__GuildWar_OnAccept
func __GuildWar_OnAccept():
	var guildName = self.guildWarQuestionDialog.GetGuildName()
	net.SendChatPacket("/war " + guildName)
	self.__GuildWar_CloseAskDialog()
	return 1


# game.py:2142 GameWindow.__GuildWar_OnDecline
func __GuildWar_OnDecline():
	var guildName = self.guildWarQuestionDialog.GetGuildName()
	net.SendChatPacket("/nowar " + guildName)
	self.__GuildWar_CloseAskDialog()
	return 1


# game.py:2153 GameWindow.__ServerCommand_Build
func __ServerCommand_Build():
	var serverCommandList = { "ConsoleEnable"			: self.__Console_Enable, "DayMode"				: self.__DayMode_Update, "PRESERVE_DayMode"		: self.__PRESERVE_DayMode_Update, "CloseRestartWindow"	: self.__RestartDialog_Close, "OpenPrivateShop"		: self.__PrivateShop_Open, "PartyHealReady"		: self.PartyHealReady, "ShowMeSafeboxPassword"	: self.AskSafeboxPassword, "CloseSafebox"			: self.CommandCloseSafebox, "CloseMall"				: self.CommandCloseMall, "ShowMeMallPassword"	: self.AskMallPassword, "item_mall"				: self.__ItemMall_Open, "RefineSuceeded"		: self.RefineSuceededMessage, "RefineFailed"			: self.RefineFailedMessage, "xmas_snow"				: self.__XMasSnow_Enable, "xmas_boom"				: self.__XMasBoom_Enable, "xmas_song"				: self.__XMasSong_Enable, "xmas_tree"				: self.__XMasTree_Enable, "newyear_boom"			: self.__XMasBoom_Enable, "PartyRequest"			: self.__PartyRequestQuestion, "PartyRequestDenied"	: self.__PartyRequestDenied, "horse_state"			: self.__Horse_UpdateState, "hide_horse_state"		: self.__Horse_HideState, "WarUC"					: self.__GuildWar_UpdateMemberCount, "test_server"			: self.__EnableTestServerFlag, "mall"			: self.__InGameShop_Show, "GlobalRankData" : self.__GlobalRankData, "GlobalRankDataItem" : self.__GlobalRankDataItem, "GlobalRankMyChar" : self.__GlobalRankMyChar, "GlobalRankRefresh" : self.__GlobalRankRefresh, "AddCasketItem" : self.__RecvCasketItem, "SortCasketWindow" : self.__RecvCasketBuild, "lover_login"			: self.__LoginLover, "lover_logout"			: self.__LogoutLover, "lover_near"			: self.__LoverNear, "lover_far"				: self.__LoverFar, "lover_divorce"			: self.__LoverDivorce, "PlayMusic"				: self.__PlayMusic, "MyShopPriceList"		: self.__PrivateShop_PriceList, "letters_event"	:self.send_status, "letters_drop"	:self.SDropLitere, "OpenLetterWindow"	:self.interface.ShowBoardEvent, "getinputbegin"			: self.__Inputget1, "getinputend"			: self.__Inputget2, "event_info" : self.EventInfo, "OpenGuiGaya"	: self.OpenGuiGaya, "GayaCheck"		: self.GayaCheck, "OpenGuiGayaMarket"	:self.OpenGuiGayaMarket, "GayaMarketSlotsDesblock" : self.GayaMarketSlotsDesblock, "GayaMarketItems" : self.GayaMarketItems, "GayaMarketClear" : self.GayaMarketClear, "GayaMarketTime" : self.GayaTimeMarket, }
	if app.ENABLE_MOVE_CHANNEL:
		serverCommandList.merge({ "server_info" : self.__SeverInfo }, true)
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		serverCommandList["SetPrivateShopPremiumBuild"] = self.SetPrivateShopPremiumBuild
	if app.ENABLE_MULTIFARM_BLOCK:
		serverCommandList["UpdateMultiFarmAffect"] = self.UpdateMultiFarmAffect
		serverCommandList["UpdateMultiFarmPlayer"] = self.UpdateMultiFarmPlayer
	if app.ENABLE_ATTR_6TH_7TH:
		serverCommandList["__OpenAttr67AddDlg"] = self.__OpenAttr67AddDlg
	if app.ENABLE_DAILY_GIFT_SYSTEM:
		serverCommandList["DailyGiftEvent"] = self.DailyGiftEvent
	if app.ENABLE_HIDE_COSTUME_SYSTEM:
		serverCommandList.merge({ "SetBodyCostumeHidden" : self.SetBodyCostumeHidden, "SetHairCostumeHidden" : self.SetHairCostumeHidden, "SetSashCostumeHidden" : self.SetSashCostumeHidden, "SetAuraCostumeHidden" : self.SetAuraCostumeHidden, "SetWeaponCostumeHidden" : self.SetWeaponCostumeHidden, }, true)
	if app.__DUNGEON_INFO__:
		serverCommandList.merge({ "dungeon_info_qid" : self.interface.DungeonInfoQuestIdx, "dungeon_info_cmd" : self.interface.DungeonInfoQuestCMD, "dungeon_info_cooldown" : self.interface.DungeonInfoCooldown, "dungeon_log_info" : self.interface.LoadServerData, }, true)
	if app.ENABLE_WORLD_BOSS_EVENT:
		serverCommandList["worldboss"] = self.__WorldBoss
	if app.ENABLE_SHAMAN_SYSTEM:
		serverCommandList.merge({ "RECV_ShamanSkills" : self.__RecvShamanSkills, "RECV_ShamanPremium" :self.__RecvShamanPremium, }, true)
	if app.ENABLE_REWARD_SYSTEM:
		serverCommandList.merge({"RewardData" : self.interface.RewardData}, true)
	self.serverCommander = stringCommander.Analyzer.new()
	for serverCommandKey in serverCommandList:
		if self.serverCommander != null:
			self.serverCommander.SAFE_RegisterCallBack(serverCommandKey, serverCommandList[serverCommandKey])
	if app.ENABLE_EXTEND_INVEN_SYSTEM:
		if self.serverCommander != null:
			self.serverCommander.SAFE_RegisterCallBack("ExInvenItemUseMsg", self.ExInvenItemUseMsg)
	if app.ENABLE_MELEY_LAIR_DUNGEON:
		if self.serverCommander != null:
			self.serverCommander.SAFE_RegisterCallBack("meley_open", self.OpenMeleyRanking)
		if self.serverCommander != null:
			self.serverCommander.SAFE_RegisterCallBack("meley_rank", self.AddRankMeleyRanking)
	if app.ENABLE_ADVANCE_SKILL_SELECT:
		if self.serverCommander != null:
			self.serverCommander.SAFE_RegisterCallBack("AdvanceSkillSelectWindow", self.__AdvanceSkillSelectWindow)


# game.py:2289 GameWindow.EventInfo
func EventInfo(arg1, arg2, arg3):
	constInfo.LETTERS_EVENT = int(arg1)
	constInfo.CARDS_EVENT = int(arg2)
	constInfo.JIGSAW_EVENT = int(arg3)
	constInfo.UPDATE_BTN = 1


# game.py:2295 GameWindow.BINARY_CUBE_RENEWAL_OPEN
func BINARY_CUBE_RENEWAL_OPEN():
	if self.interface:
		self.interface.BINARY_CUBE_RENEWAL_OPEN()


# game.py:2298 GameWindow.BINARY_ServerCommand_Run
func BINARY_ServerCommand_Run(line):
	return self.serverCommander.Run(line)


# game.py:2307 GameWindow.__ProcessPreservedServerCommand
func __ProcessPreservedServerCommand():
	var command = net.GetPreservedServerCommand()
	while command:
		print(" __ProcessPreservedServerCommand", command)
		if self.serverCommander != null:
			self.serverCommander.Run(command)
		command = net.GetPreservedServerCommand()


# game.py:2318 GameWindow.PartyHealReady
func PartyHealReady():
	self.interface.PartyHealReady()


# game.py:2321 GameWindow.AskSafeboxPassword
func AskSafeboxPassword():
	self.interface.AskSafeboxPassword()


# game.py:2325 GameWindow.AskMallPassword
func AskMallPassword():
	self.interface.AskMallPassword()


# game.py:2328 GameWindow.__ItemMall_Open
func __ItemMall_Open():
	self.interface.OpenItemMall();


# game.py:2331 GameWindow.CommandCloseMall
func CommandCloseMall():
	self.interface.CommandCloseMall()


# game.py:2335 GameWindow.RefineSuceededMessage
func RefineSuceededMessage():
	self.PopupMessage(localeInfo.Get("REFINE_SUCCESS"))
	if app.ENABLE_REFINE_RENEWAL:
		self.interface.CheckRefineDialog(false)


# game.py:2340 GameWindow.RefineFailedMessage
func RefineFailedMessage():
	self.PopupMessage(localeInfo.Get("REFINE_FAILURE"))
	if app.ENABLE_REFINE_RENEWAL:
		self.interface.CheckRefineDialog(true)


# game.py:2345 GameWindow.CommandCloseSafebox
func CommandCloseSafebox():
	self.interface.CommandCloseSafebox()


# game.py:2349 GameWindow.__PrivateShop_PriceList
func __PrivateShop_PriceList(itemVNum, itemPrice):
	uiPrivateShopBuilder.SetPrivateShopItemPrice(itemVNum, itemPrice)


# game.py:2355 GameWindow.__Horse_HideState
func __Horse_HideState():
	self.affectShower.SetHorseState(0, 0, 0)


# game.py:2358 GameWindow.__Horse_UpdateState
func __Horse_UpdateState(level, health, battery):
	self.affectShower.SetHorseState(int(level), int(health), int(battery))


# game.py:2361 GameWindow.BINARY_SungMaAttr
func BINARY_SungMaAttr(str, hp, move, immune):
	self.affectShower.SetSungMaAffectImage(str, hp, move, immune)


# game.py:2363 GameWindow.__IsXMasMap
func __IsXMasMap():
	var mapDict = ["metin2_map_n_flame_01", "metin2_map_n_desert_01", "metin2_map_spiderdungeon", "metin2_map_deviltower1"]
	if background.GetCurrentMapName() in mapDict:
		return false
	return true


# game.py:2374 GameWindow.__XMasSnow_Enable
func __XMasSnow_Enable(mode):
	self.__XMasSong_Enable(mode)
	if "1"==mode:
		if not self.__IsXMasMap():
			return
		print("XMAS_SNOW ON")
		background.EnableSnow(1)
	else:
		print("XMAS_SNOW OFF")
		background.EnableSnow(0)


# game.py:2390 GameWindow.__XMasBoom_Enable
func __XMasBoom_Enable(mode):
	if "1"==mode:
		if not self.__IsXMasMap():
			return
		print("XMAS_BOOM ON")
		self.__DayMode_Update("dark")
		self.enableXMasBoom = true
		self.startTimeXMasBoom = app.GetTime()
	else:
		print("XMAS_BOOM OFF")
		self.__DayMode_Update("light")
		self.enableXMasBoom = false


# game.py:2405 GameWindow.__XMasTree_Enable
func __XMasTree_Enable(grade):
	print("XMAS_TREE ", grade)
	background.SetXMasTree(int(grade))


# game.py:2410 GameWindow.__XMasSong_Enable
func __XMasSong_Enable(mode):
	var XMAS_BGM
	if "1"==mode:
		print("XMAS_SONG ON")
		XMAS_BGM = "xmas.mp3"
		if app.IsExistFile("BGM/" + XMAS_BGM)==1:
			if musicInfo.fieldMusic != "":
				snd.FadeOutMusic("BGM/" + musicInfo.fieldMusic)
			musicInfo.fieldMusic=XMAS_BGM
			snd.FadeInMusic("BGM/" + musicInfo.fieldMusic)
	else:
		print("XMAS_SONG OFF")
		if musicInfo.fieldMusic != "":
			snd.FadeOutMusic("BGM/" + musicInfo.fieldMusic)
		musicInfo.fieldMusic=musicInfo.METIN2THEMA
		snd.FadeInMusic("BGM/" + musicInfo.fieldMusic)


# game.py:2432 GameWindow.__RestartDialog_Close
func __RestartDialog_Close():
	self.interface.CloseRestartDialog()


# game.py:2435 GameWindow.__Console_Enable
func __Console_Enable():
	constInfo.CONSOLE_ENABLE = true
	self.consoleEnable = true
	app.EnableSpecialCameraMode()
	ui.EnablePaste(true)


# game.py:2442 GameWindow.__PrivateShop_Open
func __PrivateShop_Open():
	self.interface.OpenPrivateShopInputNameDialog()


# game.py:2445 GameWindow.BINARY_PrivateShop_Appear
func BINARY_PrivateShop_Appear(vid, text):
	self.interface.AppearPrivateShop(vid, text)


# game.py:2448 GameWindow.BINARY_PrivateShop_Disappear
func BINARY_PrivateShop_Disappear(vid):
	self.interface.DisappearPrivateShop(vid)


# game.py:2452 GameWindow.__PRESERVE_DayMode_Update
func __PRESERVE_DayMode_Update(mode):
	if "light"==mode:
		background.SetEnvironmentData(0)
	elif "dark"==mode:
		if not self.__IsXMasMap():
			return
		background.RegisterEnvironmentData(1, constInfo.ENVIRONMENT_NIGHT)
		background.SetEnvironmentData(1)


# game.py:2463 GameWindow.__DayMode_Update
func __DayMode_Update(mode):
	if "light"==mode:
		self.curtain.SAFE_FadeOut(self.__DayMode_OnCompleteChangeToLight)
	elif "dark"==mode:
		if not self.__IsXMasMap():
			return
		self.curtain.SAFE_FadeOut(self.__DayMode_OnCompleteChangeToDark)


# game.py:2473 GameWindow.__DayMode_OnCompleteChangeToLight
func __DayMode_OnCompleteChangeToLight():
	background.SetEnvironmentData(0)
	self.curtain.FadeIn()


# game.py:2477 GameWindow.__DayMode_OnCompleteChangeToDark
func __DayMode_OnCompleteChangeToDark():
	background.RegisterEnvironmentData(1, constInfo.ENVIRONMENT_NIGHT)
	background.SetEnvironmentData(1)
	self.curtain.FadeIn()


# game.py:2483 GameWindow.__XMasBoom_Update
func __XMasBoom_Update():
	self.BOOM_DATA_LIST = [[2, 5], [5, 2], [7, 3], [10, 3], [20, 5]]
	if self.indexXMasBoom >= _len(self.BOOM_DATA_LIST):
		return
	var boomTime = self.BOOM_DATA_LIST[self.indexXMasBoom][0]
	var boomCount = self.BOOM_DATA_LIST[self.indexXMasBoom][1]
	if app.GetTime() - self.startTimeXMasBoom > boomTime:
		self.indexXMasBoom += 1
		for i in range(boomCount):
			self.__XMasBoom_Boom()


# game.py:2499 GameWindow.__XMasBoom_Boom
func __XMasBoom_Boom():
	var _tup_2500 = player.GetMainCharacterPosition()
	var x = _tup_2500[0]
	var y = _tup_2500[1]
	var z = _tup_2500[2]
	var randX = app.GetRandom(-150, 150)
	var randY = app.GetRandom(-150, 150)
	snd.PlaySound3D(x+randX, -y+randY, z, "sound/common/etc/salute.mp3")


# game.py:2506 GameWindow.__PartyRequestQuestion
func __PartyRequestQuestion(vid):
	vid = int(vid)
	var partyRequestQuestionDialog = uiCommon.QuestionDialog.new()
	partyRequestQuestionDialog.SetText(chr.GetNameByVID(vid) + localeInfo.Get("PARTY_DO_YOU_ACCEPT"))
	partyRequestQuestionDialog.SetAcceptText(localeInfo.Get("UI_ACCEPT"))
	partyRequestQuestionDialog.SetCancelText(localeInfo.Get("UI_DENY"))
	partyRequestQuestionDialog.SetAcceptEvent(func(arg=true): return self.__AnswerPartyRequest(arg))
	partyRequestQuestionDialog.SetCancelEvent(func(arg=false): return self.__AnswerPartyRequest(arg))
	partyRequestQuestionDialog.Open()
	partyRequestQuestionDialog.vid = vid
	self.partyRequestQuestionDialog = partyRequestQuestionDialog


# game.py:2518 GameWindow.__AnswerPartyRequest
func __AnswerPartyRequest(answer):
	if not self.partyRequestQuestionDialog:
		return
	var vid = self.partyRequestQuestionDialog.vid
	if answer:
		net.SendChatPacket("/party_request_accept " + str(vid))
	else:
		net.SendChatPacket("/party_request_deny " + str(vid))
	self.partyRequestQuestionDialog.Close()
	self.partyRequestQuestionDialog = null


# game.py:2532 GameWindow.__PartyRequestDenied
func __PartyRequestDenied():
	self.PopupMessage(localeInfo.Get("PARTY_REQUEST_DENIED"))


# game.py:2535 GameWindow.__EnableTestServerFlag
func __EnableTestServerFlag():
	app.EnableTestServerFlag()


# game.py:2538 GameWindow.__InGameShop_Show
func __InGameShop_Show(url):
	self.interface.OpenWebWindow(url)
	return


# game.py:2543 GameWindow.__LoginLover
func __LoginLover():
	if self.interface.wndMessenger:
		self.interface.wndMessenger.OnLoginLover()


# game.py:2547 GameWindow.__LogoutLover
func __LogoutLover():
	if self.interface.wndMessenger:
		self.interface.wndMessenger.OnLogoutLover()
	if self.affectShower:
		self.affectShower.HideLoverState()


# game.py:2553 GameWindow.__LoverNear
func __LoverNear():
	if self.affectShower:
		self.affectShower.ShowLoverState()


# game.py:2557 GameWindow.__LoverFar
func __LoverFar():
	if self.affectShower:
		self.affectShower.HideLoverState()


# game.py:2561 GameWindow.__LoverDivorce
func __LoverDivorce():
	if self.interface.wndMessenger:
		self.interface.wndMessenger.ClearLoverInfo()
	if self.affectShower:
		self.affectShower.ClearLoverState()


# game.py:2567 GameWindow.__PlayMusic
func __PlayMusic(flag, filename):
	flag = int(flag)
	if flag:
		snd.FadeOutAllMusic()
		musicInfo.SaveLastPlayFieldMusic()
		snd.FadeInMusic("BGM/" + filename)
	else:
		snd.FadeOutAllMusic()
		musicInfo.LoadLastPlayFieldMusic()
		snd.FadeInMusic("BGM/" + musicInfo.fieldMusic)


# game.py:2579 GameWindow.ActSash
func ActSash(iAct, bWindow):
	if self.interface:
		self.interface.ActSash(iAct, bWindow)


# game.py:2582 GameWindow.AlertSash
func AlertSash(bWindow):
	snd.PlaySound("sound/ui/make_soket.wav")
	if bWindow:
		self.PopupMessage(localeInfo.Get("SASH_DEL_SERVEITEM"))
	else:
		self.PopupMessage(localeInfo.Get("SASH_DEL_ABSORDITEM"))


# game.py:2588 GameWindow.ActChangeLook
func ActChangeLook(iAct):
	if self.interface:
		self.interface.ActChangeLook(iAct)


# game.py:2591 GameWindow.AlertChangeLook
func AlertChangeLook():
	self.PopupMessage(localeInfo.Get("CHANGE_LOOK_DEL_ITEM"))


# game.py:2595 GameWindow.OpenMarbleShop
func OpenMarbleShop():
	if self.wndMarbleShop.IsShow():
		self.wndMarbleShop.Hide()
	else:
		self.wndMarbleShop.Show()


# game.py:2602 GameWindow.gift_clear
func gift_clear():
	constInfo.gift_items={}
	self.interface.ClearGift()


# game.py:2606 GameWindow.gift_item
func gift_item(data):
	var d = data.split("#")
	var c = _GiftCounter.new()
	data = {}
	var cols = ["id", "vnum", "count", "look", "pos", "date_add"]
	for k in cols:
		data[k] = int(d[c.inc(k)])
	for k in [ "give", "reason"]:
		data[k] = d[c.inc(k)].replace("_"," ")
	var _sockets := []
	for _sx in d[c.inc("sockets")].split("|"):
		_sockets.append(int(_sx))
	data["sockets"] = _sockets
	var _attrs := []
	for _ax in d[c.inc("attrs")].split("|"):
		var _ay = _ax.split(",")
		_attrs.append([int(_ay[0]), int(_ay[1])])
	data["attrs"] = _attrs
	constInfo.gift_items[data["pos"]] = data


# game.py:2620 GameWindow.gift_load
func gift_load():
	self.interface.wndGiftBox.Refresh()


# game.py:2622 GameWindow.gift_show
func gift_show(pages):
	self.interface.wndGiftBox.pageNum=int(pages)
	self.interface.OpenGift()


# game.py:2628 GameWindow.SDropLitere
func SDropLitere(item_vnum, item_count, index, size):
	constInfo.drop_letters[int(index)]={"iVnum":int(item_vnum),"iCount":int(item_count)}
	constInfo.vnums_letters = int(size)


# game.py:2632 GameWindow.send_status
func send_status(status):
	constInfo.E_LITERE_STATUS = int(status)


# game.py:2635 GameWindow.MiniGameFishEvent
func MiniGameFishEvent(isEnable, lasUseCount):
	if not isEnable:
		isEnable = true
	if self.interface:
		self.interface.SetFishEventStatus(isEnable)
		self.interface.MiniGameFishCount(lasUseCount)
		self.interface.IntegrationEventBanner()


# game.py:2642 GameWindow.MiniGameFishUse
func MiniGameFishUse(shape, useCount):
	self.interface.MiniGameFishUse(shape, useCount)


# game.py:2644 GameWindow.MiniGameFishAdd
func MiniGameFishAdd(pos, shape):
	self.interface.MiniGameFishAdd(pos, shape)


# game.py:2646 GameWindow.MiniGameFishReward
func MiniGameFishReward(vnum):
	self.interface.MiniGameFishReward(vnum)


# game.py:2648 GameWindow.__Inputget1
func __Inputget1():
	constInfo.INPUT_IGNORE = 1


# game.py:2651 GameWindow.__Inputget2
func __Inputget2():
	constInfo.INPUT_IGNORE = 0


# game.py:2654 GameWindow.DeactivateSlot
func DeactivateSlot(slotindex, type):
	self.interface.DeactivateSlot(slotindex, type)


# game.py:2656 GameWindow.ActivateSlot
func ActivateSlot(slotindex, type):
	self.interface.ActivateSlot(slotindex, type)


# game.py:2658 GameWindow.BINARY_RefineElementProcess
func BINARY_RefineElementProcess(refineType, srcCell, dstCell):
	var elementRefine
	var dstVnum
	var elementType
	var itemName
	var elementNameByType
	if refineType == item.REFINE_ELEMENT_TYPE_UPGRADE_SUCCES:
		self.PopupMessage(localeInfo.Get("REFINE_ELEMENT_UPGRADE_SUCCESS_TEXT"))
	elif refineType == item.REFINE_ELEMENT_TYPE_UPGRADE_FAIL:
		self.PopupMessage(localeInfo.Get("REFINE_ELEMENT_UPGRADE_FAIL_TEXT"))
	elif refineType == item.REFINE_ELEMENT_TYPE_DOWNGRADE_SUCCES:
		self.PopupMessage(localeInfo.Get("REFINE_ELEMENT_DOWNGRADE_TEXT"))
	elif refineType == item.REFINE_ELEMENT_TYPE_CHANGE_SUCCES:
		elementRefine = player.GetItemRefineElement(dstCell)
		dstVnum = player.GetItemIndex(dstCell)
		elementType = -1
		itemName = ""
		if elementRefine:
			elementType = int(elementRefine / 100000000) - 1
		if dstVnum:
			item.SelectItem(dstVnum)
			itemName = item.GetItemName()
		elementNameByType = { chrmgr.REFINE_ELEMENT_CATEGORY_ELECT : uiScriptLocale.Get("REFINE_ELEMENT_CHANGE_ELECT"), chrmgr.REFINE_ELEMENT_CATEGORY_FIRE : uiScriptLocale.Get("REFINE_ELEMENT_CHANGE_FIRE"), chrmgr.REFINE_ELEMENT_CATEGORY_ICE : uiScriptLocale.Get("REFINE_ELEMENT_CHANGE_ICE"), chrmgr.REFINE_ELEMENT_CATEGORY_WIND : uiScriptLocale.Get("REFINE_ELEMENT_CHANGE_WIND"), chrmgr.REFINE_ELEMENT_CATEGORY_EARTH : uiScriptLocale.Get("REFINE_ELEMENT_CHANGE_EARTH"), chrmgr.REFINE_ELEMENT_CATEGORY_DARK : uiScriptLocale.Get("REFINE_ELEMENT_CHANGE_DARK"), }
		if itemName != "" and elementType != -1 and elementNameByType.has(elementType):
			self.PopupMessage(localeInfo.Get("REFINE_ELEMENT_CHANGE_TEXT") % [itemName, elementNameByType[elementType]])
	else:
		if self.interface:
			self.interface.RefineElementProcess(refineType, srcCell, dstCell)


# game.py:2688 GameWindow.__OpenAttr67AddDlg
func __OpenAttr67AddDlg():
	if self.interface:
		self.interface.OpenAttr67AddDlg()


# game.py:2691 GameWindow.UpdateMultiFarmPlayer
func UpdateMultiFarmPlayer(multiFarmPlayer):
	self.affectShower.SetMultiFarmPlayer(str(multiFarmPlayer))


# game.py:2693 GameWindow.UpdateMultiFarmAffect
func UpdateMultiFarmAffect(multiFarmStatus, isNewStatus):
	self.affectShower.SetMultiFarmInfo(int(multiFarmStatus))
	if int(isNewStatus) == 1:
		if int(multiFarmStatus) == 1:
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("MULTI_FARM_ACTIVE_CHAT"))
		else:
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("MULTI_FARM_DEACTIVE_CHAT"))
	app.SetMultiFarmExeIcon(int(multiFarmStatus))


# game.py:2701 GameWindow.BINARY_RefreshSkillLevelNew
func BINARY_RefreshSkillLevelNew():
	if not self.interface or (self.interface and not self.interface.wndCharacter):
		return
	self.interface.wndCharacter.RefreshCharacter()


# game.py:2708 GameWindow.__AdvanceSkillSelectWindow
func __AdvanceSkillSelectWindow(job):
	self.interface.OpenSkillSelectWindow(job)


# game.py:2710 GameWindow.BINARY_RecvPremiumPlayersOpenPacket
func BINARY_RecvPremiumPlayersOpenPacket():
	if self.interface:
		self.interface.OpenPremiumPlayers()


# game.py:2713 GameWindow.BINARY_RecvPremiumPlayersListPacket
func BINARY_RecvPremiumPlayersListPacket(byPos, szName):
	if self.interface:
		self.interface.ListPremiumPlayers(byPos, szName)


# game.py:2716 GameWindow.BINARY_RecvPremiumPlayersListOpenPacket
func BINARY_RecvPremiumPlayersListOpenPacket():
	if self.interface:
		self.interface.OpenPremiumPlayersRanking()


# game.py:2719 GameWindow.BINARY_RecvBiologistOpenPacket
func BINARY_RecvBiologistOpenPacket():
	if self.interface:
		self.interface.OpenBiologistWindow()


# game.py:2722 GameWindow.BINARY_RecvBiologistClosePacket
func BINARY_RecvBiologistClosePacket():
	if self.interface:
		self.interface.CloseBiologistWindow()


# game.py:2725 GameWindow.BINARY_RecvBiologistRefreshPacket
func BINARY_RecvBiologistRefreshPacket():
	if self.interface:
		self.interface.RefreshBiologistWindow()


# game.py:2728 GameWindow.BINARY_RecvBiologistSelectivePacket
func BINARY_RecvBiologistSelectivePacket(arg):
	if self.interface:
		self.interface.CreateSelectiveAffectWindow(arg)


# game.py:2731 GameWindow.BINARY_BiologistProvidesMaterialSuccesfully
func BINARY_BiologistProvidesMaterialSuccesfully():
	if self.interface:
		self.interface.BiologistProvidesMaterialSuccesfully()


# game.py:2734 GameWindow.BINARY_BiologistProvidesMaterialFailed
func BINARY_BiologistProvidesMaterialFailed():
	if self.interface:
		self.interface.BiologistProvidesMaterialFailed()


# game.py:2737 GameWindow.OpenNewBiolog
func OpenNewBiolog():
	if app.ENABLE_BIOLOGIST_RENEWAL_SYSTEM:
		biologist.SendOpenRequest()
	else:
		pass


# game.py:2744 GameWindow.ExInvenItemUseMsg
func ExInvenItemUseMsg(enough_count):
	if self.interface:
		self.interface.ExInvenItemUseMsg(enough_count)


# game.py:2747 GameWindow.OpenMeleyRanking
func OpenMeleyRanking():
	if self.interface:
		self.interface.OpenMeleyRanking()


# game.py:2750 GameWindow.AddRankMeleyRanking
func AddRankMeleyRanking(data):
	var line
	var name
	var members
	var seconds
	var minutes
	var time
	if self.interface:
		line = int(data.split("#")[1])
		name = str(data.split("#")[2])
		members = int(data.split("#")[3])
		seconds = int(data.split("#")[4])
		minutes = int(seconds / 60)
		seconds %= 60
		if seconds > 0:
			time = localeInfo.Get("TIME_MIN_SEC") % [minutes, seconds]
		else:
			time = localeInfo.Get("TIME_MIN") % [minutes]
		self.interface.RankMeleyRanking(line, name, members, time)


# game.py:2764 GameWindow.OpenGuiGaya
func OpenGuiGaya():
	self.interface.OpenGuiGaya()


# game.py:2767 GameWindow.GayaCheck
func GayaCheck():
	self.interface.GayaCheck()


# game.py:2770 GameWindow.OpenGuiGayaMarket
func OpenGuiGayaMarket():
	self.interface.OpenGuiGayaMarket()


# game.py:2773 GameWindow.GayaMarketItems
func GayaMarketItems(vnums, gaya, count):
	self.interface.GayaMarketItems(vnums,gaya,count)


# game.py:2776 GameWindow.GayaMarketSlotsDesblock
func GayaMarketSlotsDesblock(slot0, slot1, slot2, slot3, slot4, slot5):
	self.interface.GayaMarketSlotsDesblock(slot0,slot1,slot2,slot3,slot4,slot5)


# game.py:2779 GameWindow.GayaMarketClear
func GayaMarketClear():
	self.interface.GayaMarketClear()


# game.py:2782 GameWindow.GayaTimeMarket
func GayaTimeMarket(time):
	self.interface.GayaTime(time)


# game.py:2787 GameWindow.__GlobalRankData
func __GlobalRankData(arg):
	var dat = arg.split("|")
	if str(arg) == "clear_rank":
		constInfo.rank_tab = {}
		return
	elif str(dat[0]) == "ref_season":
		constInfo.rank_season = int(dat[1])+1
		return
	var type = int(dat[0])
	if not type in constInfo.rank_tab:
		constInfo.rank_tab[type] = []
	constInfo.rank_tab[type].append([str(dat[1]), str(dat[2]), str(dat[3]), str(dat[4])])


# game.py:2802 GameWindow.__GlobalRankDataItem
func __GlobalRankDataItem(arg):
	var dat = arg.split("|")
	if str(arg) == "clear_items":
		constInfo.rank_items = {}
		return
	var type = int(dat[0])
	if not type in constInfo.rank_items:
		constInfo.rank_items[type] = []
	constInfo.rank_items[type].append([int(dat[1]), int(dat[2]), int(dat[3])])


# game.py:2814 GameWindow.__GlobalRankMyChar
func __GlobalRankMyChar(arg):
	var dat = arg.split("|")
	if str(arg) == "clear":
		constInfo.rank_my_char = {}
		return
	var type = int(dat[0])
	if not type in constInfo.rank_items:
		constInfo.rank_my_char[type] = []
	constInfo.rank_my_char[type] = [str(dat[1]), str(dat[2]), str(dat[3]), str(dat[4]), str(dat[5])]


# game.py:2826 GameWindow.__GlobalRankRefresh
func __GlobalRankRefresh():
	self.interface.wndMiniMap.RankGlobalRefresh()


# game.py:2829 GameWindow.__RecvCasketItem
func __RecvCasketItem(base_vnum, vnum, count):
	if self.interface and self.interface.wndCasketPreview:
		self.interface.wndCasketPreview.AddItem(int(base_vnum), int(vnum), int(count))


# game.py:2833 GameWindow.__RecvCasketBuild
func __RecvCasketBuild():
	if self.interface and self.interface.wndCasketPreview:
		self.interface.wndCasketPreview.Build()


# game.py:2838 GameWindow.OpenPrivateShopPanel
func OpenPrivateShopPanel():
	if self.interface:
		self.interface.OpenPrivateShopPanel()


# game.py:2841 GameWindow.ClosePrivateShopPanel
func ClosePrivateShopPanel():
	if self.interface:
		self.interface.ClosePrivateShopPanel()


# game.py:2844 GameWindow.RefreshPrivateShopWindow
func RefreshPrivateShopWindow():
	if self.interface:
		self.interface.RefreshPrivateShopWindow()


# game.py:2847 GameWindow.OpenPrivateShopSearch
func OpenPrivateShopSearch(mode):
	self.interface.OpenPrivateShopSearch(mode)


# game.py:2849 GameWindow.PrivateShopSearchRefresh
func PrivateShopSearchRefresh():
	if self.interface:
		self.interface.PrivateShopSearchRefresh()


# game.py:2852 GameWindow.PrivateShopSearchUpdate
func PrivateShopSearchUpdate(index, state):
	if self.interface:
		self.interface.PrivateShopSearchUpdate(index, state)


# game.py:2855 GameWindow.AppendMarketItemPrice
func AppendMarketItemPrice(gold, cheque):
	if self.interface:
		self.interface.AppendMarketItemPrice(gold, cheque)


# game.py:2858 GameWindow.AddPrivateShopTitleBoard
func AddPrivateShopTitleBoard(vid, text, type):
	if self.interface:
		self.interface.AddPrivateShopTitleBoard(vid, text, type)


# game.py:2861 GameWindow.RemovePrivateShopTitleBoard
func RemovePrivateShopTitleBoard(vid):
	if self.interface:
		self.interface.RemovePrivateShopTitleBoard(vid)


# game.py:2864 GameWindow.SetPrivateShopPremiumBuild
func SetPrivateShopPremiumBuild():
	if self.interface:
		self.interface.SetPrivateShopPremiumBuild()


# game.py:2867 GameWindow.PrivateShopStateUpdate
func PrivateShopStateUpdate():
	if self.interface:
		self.interface.PrivateShopStateUpdate()


# game.py:2870 GameWindow.RefreshSwitchbotWindow
func RefreshSwitchbotWindow():
	self.interface.RefreshSwitchbotWindow()


# game.py:2872 GameWindow.RefreshSwitchbotItem
func RefreshSwitchbotItem(slot):
	self.interface.RefreshSwitchbotItem(slot)


# game.py:2874 GameWindow.__RecvShamanSkills
func __RecvShamanSkills(data):
	if self.interface:
		self.interface.UpdateShamanSkills(data)


# game.py:2877 GameWindow.__RecvShamanPremium
func __RecvShamanPremium(data):
	if self.interface:
		self.interface.UpdateShamanPremium(data)


# game.py:2880 GameWindow.OpenShamanGUI
func OpenShamanGUI():
	if self.interface:
		self.interface.ToggleShaman()


# game.py:2883 GameWindow.BINARY_BattlePassInit
func BINARY_BattlePassInit():
	self.interface.wndBattlePass.RefreshGlobal()


# game.py:2886 GameWindow.BINARY_BattlePassUpdate
func BINARY_BattlePassUpdate():
	self.interface.wndBattlePass.RefreshLocal()


# game.py:2889 GameWindow.__WorldBoss
func __WorldBoss(enable):
	player.SetWorldBossEnable(int(enable))
	if self.interface:
		self.interface.IntegrationEventBanner()


# game.py:2893 GameWindow.WorldBossProcess
func WorldBossProcess(type = null, data = null):
	if self.interface:
		self.interface.WorldBossProcess(type, data)
class _GiftCounter:
	extends RefCounted
	var _idx := 0
	func inc(_key = null) -> int:
		var v := _idx
		_idx += 1
		return v
