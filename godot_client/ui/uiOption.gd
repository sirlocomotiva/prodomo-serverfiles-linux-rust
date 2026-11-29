class_name uiOption
## Port of `client/root/uioption.py` (godot_client/PORTING.md).

static var blockMode: int = 0 # uioption.py:12


# uioption.py:14 OptionDialog
class OptionDialog extends "res://ui/ui/script_window.gd":
	var titleBar = null
	var ctrlMusicVolume = null
	var ctrlSoundVolume = null
	var nameColorModeButtonList: Array = []
	var viewTargetBoardButtonList: Array = []
	var cameraModeButtonList: Array = []
	var pvpModeButtonDict: Dictionary = {}
	var fogModeButtonList: Array = []
	var blockButtonList: Array = []
	var inputDialog = null
	var questionDialog = null

	# uioption.py:16 OptionDialog.__init__
	func _init() -> void:
		super()
		self.__Initialize()
		self.__LoadDialog()

	# uioption.py:25 OptionDialog.__Initialize
	func __Initialize() -> void:
		self.titleBar = null
		self.ctrlMusicVolume = null
		self.ctrlSoundVolume = null
		self.nameColorModeButtonList = []
		self.viewTargetBoardButtonList = []
		self.cameraModeButtonList = []
		self.pvpModeButtonDict = {}
		self.fogModeButtonList = []
		self.blockButtonList = []

	# uioption.py:36 OptionDialog.Destroy
	func Destroy() -> void:
		self.ClearDictionary()
		self.__Initialize()

	# uioption.py:42 OptionDialog.__LoadDialog
	func __LoadDialog() -> void:
		var pyScriptLoader = ui.UILayoutLoader.new()
		pyScriptLoader.LoadScriptFile(self, "uiscript/optiondialog.py")

		var GetObject = self.GetChild
		var p = player
		self.titleBar = GetObject.call("titlebar")
		self.ctrlMusicVolume = GetObject.call("music_volume_controller")
		self.ctrlSoundVolume = GetObject.call("sound_volume_controller")
		self.nameColorModeButtonList.append(GetObject.call("name_color_normal"))
		self.nameColorModeButtonList.append(GetObject.call("name_color_empire"))
		self.viewTargetBoardButtonList.append(GetObject.call("target_board_no_view"))
		self.viewTargetBoardButtonList.append(GetObject.call("target_board_view"))
		self.cameraModeButtonList.append(GetObject.call("camera_short"))
		self.cameraModeButtonList.append(GetObject.call("camera_long"))
		self.fogModeButtonList.append(GetObject.call("fog_level0"))
		self.fogModeButtonList.append(GetObject.call("fog_level1"))
		self.fogModeButtonList.append(GetObject.call("fog_level2"))
		self.pvpModeButtonDict[p.PK_MODE_PEACE] = GetObject.call("pvp_peace")
		self.pvpModeButtonDict[p.PK_MODE_REVENGE] = GetObject.call("pvp_revenge")
		self.pvpModeButtonDict[p.PK_MODE_GUILD] = GetObject.call("pvp_guild")
		self.pvpModeButtonDict[p.PK_MODE_FREE] = GetObject.call("pvp_free")
		self.blockButtonList.append(GetObject.call("block_exchange_button"))
		self.blockButtonList.append(GetObject.call("block_party_button"))
		self.blockButtonList.append(GetObject.call("block_guild_button"))
		self.blockButtonList.append(GetObject.call("block_whisper_button"))
		self.blockButtonList.append(GetObject.call("block_friend_button"))

		self.SetCenterPosition()
		self.ctrlMusicVolume.SetSliderPos(float(systemSetting.GetMusicVolume()))
		self.ctrlSoundVolume.SetSliderPos(float(systemSetting.GetSoundVolume()) / 5.0)

		self.titleBar.SetCloseEvent(self.Close)
		self.ctrlMusicVolume.SetEvent(self.OnChangeMusicVolume)
		self.ctrlSoundVolume.SetEvent(self.OnChangeSoundVolume)

		self.nameColorModeButtonList[0].SAFE_SetEvent(self.__OnClickNameColorModeNormalButton)
		self.nameColorModeButtonList[1].SAFE_SetEvent(self.__OnClickNameColorModeEmpireButton)
		self.viewTargetBoardButtonList[0].SAFE_SetEvent(self.__OnClickTargetBoardViewButton)
		self.viewTargetBoardButtonList[1].SAFE_SetEvent(self.__OnClickTargetBoardNoViewButton)
		self.cameraModeButtonList[0].SAFE_SetEvent(self.__OnClickCameraModeShortButton)
		self.cameraModeButtonList[1].SAFE_SetEvent(self.__OnClickCameraModeLongButton)

		self.pvpModeButtonDict[p.PK_MODE_PEACE].SAFE_SetEvent(self.__OnClickPvPModePeaceButton)
		self.pvpModeButtonDict[p.PK_MODE_REVENGE].SAFE_SetEvent(self.__OnClickPvPModeRevengeButton)
		self.pvpModeButtonDict[p.PK_MODE_GUILD].SAFE_SetEvent(self.__OnClickPvPModeGuildButton)
		self.pvpModeButtonDict[p.PK_MODE_FREE].SAFE_SetEvent(self.__OnClickPvPModeFreeButton)

		self.fogModeButtonList[0].SAFE_SetEvent(self.__OnClickFogModeLevel0Button)
		self.fogModeButtonList[1].SAFE_SetEvent(self.__OnClickFogModeLevel1Button)
		self.fogModeButtonList[2].SAFE_SetEvent(self.__OnClickFogModeLevel2Button)

		self.blockButtonList[0].SetToggleUpEvent(self.__OnClickBlockExchangeButton)
		self.blockButtonList[1].SetToggleUpEvent(self.__OnClickBlockPartyButton)
		self.blockButtonList[2].SetToggleUpEvent(self.__OnClickBlockGuildButton)
		self.blockButtonList[3].SetToggleUpEvent(self.__OnClickBlockWhisperButton)
		self.blockButtonList[4].SetToggleUpEvent(self.__OnClickBlockFriendButton)
		self.blockButtonList[0].SetToggleDownEvent(self.__OnClickBlockExchangeButton)
		self.blockButtonList[1].SetToggleDownEvent(self.__OnClickBlockPartyButton)
		self.blockButtonList[2].SetToggleDownEvent(self.__OnClickBlockGuildButton)
		self.blockButtonList[3].SetToggleDownEvent(self.__OnClickBlockWhisperButton)
		self.blockButtonList[4].SetToggleDownEvent(self.__OnClickBlockFriendButton)

		self.__ClickRadioButton(self.fogModeButtonList, constInfo.GET_FOG_LEVEL_INDEX())
		self.__ClickRadioButton(self.cameraModeButtonList, constInfo.GET_CAMERA_MAX_DISTANCE_INDEX())
		self.__ClickRadioButton(self.nameColorModeButtonList, constInfo.GET_CHRNAME_COLOR_INDEX())
		self.__ClickRadioButton(self.viewTargetBoardButtonList, constInfo.GET_VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD())
		self.__SetPeacePKMode()

	# uioption.py:124 OptionDialog.__ClickRadioButton
	func __ClickRadioButton(buttonList: Array, buttonIndex: int) -> void:
		if buttonIndex < 0 or buttonIndex >= buttonList.size():
			return
		var selButton = buttonList[buttonIndex]
		for eachButton in buttonList:
			eachButton.SetUp()
		selButton.Down()

	# uioption.py:135-177 Option setters & handlers
	func __SetNameColorMode(index: int) -> void:
		constInfo.SET_CHRNAME_COLOR_INDEX(index)
		self.__ClickRadioButton(self.nameColorModeButtonList, index)

	func __SetTargetBoardViewMode(flag: int) -> void:
		constInfo.SET_VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD(flag)
		self.__ClickRadioButton(self.viewTargetBoardButtonList, flag)

	func __SetCameraMode(index: int) -> void:
		constInfo.SET_CAMERA_MAX_DISTANCE_INDEX(index)
		self.__ClickRadioButton(self.cameraModeButtonList, index)

	func __SetFogLevel(index: int) -> void:
		constInfo.SET_FOG_LEVEL_INDEX(index)
		self.__ClickRadioButton(self.fogModeButtonList, index)

	func __OnClickNameColorModeNormalButton() -> void:
		self.__SetNameColorMode(0)

	func __OnClickNameColorModeEmpireButton() -> void:
		self.__SetNameColorMode(1)

	func __OnClickTargetBoardViewButton() -> void:
		self.__SetTargetBoardViewMode(0)

	func __OnClickTargetBoardNoViewButton() -> void:
		self.__SetTargetBoardViewMode(1)

	func __OnClickCameraModeShortButton() -> void:
		self.__SetCameraMode(0)

	func __OnClickCameraModeLongButton() -> void:
		self.__SetCameraMode(1)

	func __OnClickFogModeLevel0Button() -> void:
		self.__SetFogLevel(0)

	func __OnClickFogModeLevel1Button() -> void:
		self.__SetFogLevel(1)

	func __OnClickFogModeLevel2Button() -> void:
		self.__SetFogLevel(2)

	# uioption.py:178-197 Block button handlers
	func __OnClickBlockExchangeButton() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiOption.blockMode ^ player.BLOCK_EXCHANGE))

	func __OnClickBlockPartyButton() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiOption.blockMode ^ player.BLOCK_PARTY))

	func __OnClickBlockGuildButton() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiOption.blockMode ^ player.BLOCK_GUILD))

	func __OnClickBlockWhisperButton() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiOption.blockMode ^ player.BLOCK_WHISPER))

	func __OnClickBlockFriendButton() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiOption.blockMode ^ player.BLOCK_FRIEND))

	# uioption.py:199 OptionDialog.__CheckPvPProtectedLevelPlayer
	func __CheckPvPProtectedLevelPlayer() -> int:
		if player.GetStatus(player.LEVEL) < constInfo.PVPMODE_PROTECTED_LEVEL:
			self.__SetPeacePKMode()
			chat.AppendChat(
				chat.CHAT_TYPE_INFO,
				str(localeInfo.Get("OPTION_PVPMODE_PROTECT")) % constInfo.PVPMODE_PROTECTED_LEVEL,
			)
			return 1
		return 0

	# uioption.py:207 OptionDialog.__SetPKMode
	func __SetPKMode(mode) -> void:
		for btn in self.pvpModeButtonDict.values():
			btn.SetUp()
		if self.pvpModeButtonDict.has(mode):
			self.pvpModeButtonDict[mode].Down()

	# uioption.py:213 OptionDialog.__SetPeacePKMode
	func __SetPeacePKMode() -> void:
		self.__SetPKMode(player.PK_MODE_PEACE)

	# uioption.py:216 OptionDialog.__RefreshPVPButtonList
	func __RefreshPVPButtonList() -> void:
		self.__SetPKMode(player.GetPKMode())

	# uioption.py:219-265 PvP mode click handlers
	func __OnClickPvPModePeaceButton() -> void:
		if self.__CheckPvPProtectedLevelPlayer():
			return
		self.__RefreshPVPButtonList()
		if constInfo.PVPMODE_ENABLE:
			net.SendChatPacket("/pkmode 0", chat.CHAT_TYPE_TALKING)
		else:
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("OPTION_PVPMODE_NOT_SUPPORT")))

	func __OnClickPvPModeRevengeButton() -> void:
		if self.__CheckPvPProtectedLevelPlayer():
			return
		self.__RefreshPVPButtonList()
		if constInfo.PVPMODE_ENABLE:
			net.SendChatPacket("/pkmode 1", chat.CHAT_TYPE_TALKING)
		else:
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("OPTION_PVPMODE_NOT_SUPPORT")))

	func __OnClickPvPModeFreeButton() -> void:
		if self.__CheckPvPProtectedLevelPlayer():
			return
		self.__RefreshPVPButtonList()
		if constInfo.PVPMODE_ENABLE:
			net.SendChatPacket("/pkmode 2", chat.CHAT_TYPE_TALKING)
		else:
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("OPTION_PVPMODE_NOT_SUPPORT")))

	func __OnClickPvPModeGuildButton() -> void:
		if self.__CheckPvPProtectedLevelPlayer():
			return
		self.__RefreshPVPButtonList()
		if 0 == player.GetGuildID():
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("OPTION_PVPMODE_CANNOT_SET_GUILD_MODE")))
			return
		if constInfo.PVPMODE_ENABLE:
			net.SendChatPacket("/pkmode 4", chat.CHAT_TYPE_TALKING)
		else:
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("OPTION_PVPMODE_NOT_SUPPORT")))

	# uioption.py:267 OptionDialog.OnChangePKMode
	func OnChangePKMode() -> void:
		self.__RefreshPVPButtonList()

	# uioption.py:270 OptionDialog.OnChangeMusicVolume
	func OnChangeMusicVolume() -> void:
		var pos = self.ctrlMusicVolume.GetSliderPos()
		snd.SetMusicVolume(pos * net.GetFieldMusicVolume())
		systemSetting.SetMusicVolume(pos)

	# uioption.py:275 OptionDialog.OnChangeSoundVolume
	func OnChangeSoundVolume() -> void:
		var pos = self.ctrlSoundVolume.GetSliderPos()
		snd.SetSoundVolumef(pos)
		systemSetting.SetSoundVolumef(pos)

	# uioption.py:280 OptionDialog.OnCloseInputDialog
	func OnCloseInputDialog() -> bool:
		self.inputDialog.Close()
		self.inputDialog = null
		return true

	# uioption.py:285 OptionDialog.OnCloseQuestionDialog
	func OnCloseQuestionDialog() -> bool:
		self.questionDialog.Close()
		self.questionDialog = null
		return true

	# uioption.py:290 OptionDialog.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		self.Close()
		return true

	# uioption.py:294 OptionDialog.RefreshBlock
	func RefreshBlock() -> void:
		for i in range(self.blockButtonList.size()):
			if 0 != (uiOption.blockMode & (1 << i)):
				self.blockButtonList[i].Down()
			else:
				self.blockButtonList[i].SetUp()

	# uioption.py:302 OptionDialog.OnBlockMode
	func OnBlockMode(mode: int) -> void:
		uiOption.blockMode = mode
		self.RefreshBlock()

	# uioption.py:307 OptionDialog.Show
	func Show() -> void:
		self.RefreshBlock()
		super.Show()

	# uioption.py:311 OptionDialog.Close
	func Close() -> void:
		self.Hide()
