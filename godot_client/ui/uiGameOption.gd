class_name uiGameOption
## Port of `client/root/uigameoption.py` (godot_client/PORTING.md).

static var blockMode: int = 0 # uigameoption.py:17
static var viewChatMode: int = 0 # uigameoption.py:18


# uigameoption.py:20 OptionDialog
class OptionDialog extends "res://ui/ui/script_window.gd":
	var titleBar = null
	var nameColorModeButtonList: Array = []
	var viewTargetBoardButtonList: Array = []
	var pvpModeButtonDict: Dictionary = {}
	var blockButtonList: Array = []
	var viewChatButtonList: Array = []
	var alwaysShowNameButtonList: Array = []
	var showDamageButtonList: Array = []
	var costumeButtonList: Array = []
	var AmbianceMode: int = 0
	var AmbianceButtonList: Array = []
	var showMobInfoButtonList: Array = []
	var privateShopTitleDistSlider = null
	var stoneScaleTextLine = null
	var stoneScaleSlider = null
	var bossScaleTextLine = null
	var bossScaleSlider = null
	var curtain = null
	var inputDialog = null
	var questionDialog = null
	var interface = null

	# uigameoption.py:22 OptionDialog.__init__
	func _init() -> void:
		super()
		self.__Initialize()
		self.__Load()
		self.RefreshViewChat()
		self.RefreshAlwaysShowName()
		self.RefreshShowDamage()
		if app.WJ_SHOW_MOB_INFO:
			self.RefreshShowMobInfo()

		self.curtain = uiPhaseCurtain.PhaseCurtain.new()
		self.curtain.speed = 0.03
		self.curtain.Hide()

	# uigameoption.py:40 OptionDialog.__Initialize
	func __Initialize() -> void:
		self.titleBar = null
		self.nameColorModeButtonList = []
		self.viewTargetBoardButtonList = []
		self.pvpModeButtonDict = {}
		self.blockButtonList = []
		self.viewChatButtonList = []
		self.alwaysShowNameButtonList = []
		self.showDamageButtonList = []
		self.costumeButtonList = []
		self.AmbianceMode = 0
		self.AmbianceButtonList = []
		if app.WJ_SHOW_MOB_INFO:
			self.showMobInfoButtonList = []

	# uigameoption.py:55 OptionDialog.Destroy
	func Destroy() -> void:
		self.ClearDictionary()
		self.__Initialize()

	# uigameoption.py:61 OptionDialog.__Load_LoadScript
	func __Load_LoadScript(fileName: String) -> void:
		var pyScriptLoader = ui.UILayoutLoader.new()
		pyScriptLoader.LoadScriptFile(self, fileName)

	# uigameoption.py:69 OptionDialog.__Load_BindObject
	func __Load_BindObject() -> void:
		var GetObject = self.GetChild
		var p = player
		self.titleBar = GetObject.call("titlebar")
		self.nameColorModeButtonList.append(GetObject.call("name_color_normal"))
		self.nameColorModeButtonList.append(GetObject.call("name_color_empire"))
		self.viewTargetBoardButtonList.append(GetObject.call("target_board_no_view"))
		self.viewTargetBoardButtonList.append(GetObject.call("target_board_view"))
		self.pvpModeButtonDict[p.PK_MODE_PEACE] = GetObject.call("pvp_peace")
		self.pvpModeButtonDict[p.PK_MODE_REVENGE] = GetObject.call("pvp_revenge")
		self.pvpModeButtonDict[p.PK_MODE_GUILD] = GetObject.call("pvp_guild")
		self.pvpModeButtonDict[p.PK_MODE_FREE] = GetObject.call("pvp_free")
		self.blockButtonList.append(GetObject.call("block_exchange_button"))
		self.blockButtonList.append(GetObject.call("block_party_button"))
		self.blockButtonList.append(GetObject.call("block_guild_button"))
		self.blockButtonList.append(GetObject.call("block_whisper_button"))
		self.blockButtonList.append(GetObject.call("block_friend_button"))
		self.blockButtonList.append(GetObject.call("block_party_request_button"))
		self.blockButtonList.append(GetObject.call("block_view_equipment_button"))
		self.viewChatButtonList.append(GetObject.call("view_chat_on_button"))
		self.viewChatButtonList.append(GetObject.call("view_chat_off_button"))
		self.alwaysShowNameButtonList.append(GetObject.call("always_show_name_on_button"))
		self.alwaysShowNameButtonList.append(GetObject.call("always_show_name_off_button"))
		self.showDamageButtonList.append(GetObject.call("show_damage_on_button"))
		self.showDamageButtonList.append(GetObject.call("show_damage_off_button"))
		self.AmbianceButtonList.append(GetObject.call("ambiance_option_0"))
		self.AmbianceButtonList.append(GetObject.call("ambiance_option_1"))
		self.AmbianceButtonList.append(GetObject.call("ambiance_option_2"))
		if app.WJ_SHOW_MOB_INFO:
			self.showMobInfoButtonList.append(GetObject.call("show_mob_level_button"))
			self.showMobInfoButtonList.append(GetObject.call("show_mob_AI_flag_button"))
		if app.ENABLE_PREMIUM_PRIVATE_SHOP:
			self.privateShopTitleDistSlider = GetObject.call("PrivateShopDistanceSlider")

	# uigameoption.py:109 OptionDialog.__Load
	func __Load() -> void:
		self.__Load_LoadScript("uiscript/gameoptiondialog.py")
		self.__Load_BindObject()
		self.SetCenterPosition()
		self.titleBar.SetCloseEvent(self.Close)

		self.nameColorModeButtonList[0].SAFE_SetEvent(self.__OnClickNameColorModeNormalButton)
		self.nameColorModeButtonList[1].SAFE_SetEvent(self.__OnClickNameColorModeEmpireButton)
		self.viewTargetBoardButtonList[0].SAFE_SetEvent(self.__OnClickTargetBoardViewButton)
		self.viewTargetBoardButtonList[1].SAFE_SetEvent(self.__OnClickTargetBoardNoViewButton)

		var p = player
		self.pvpModeButtonDict[p.PK_MODE_PEACE].SAFE_SetEvent(self.__OnClickPvPModePeaceButton)
		self.pvpModeButtonDict[p.PK_MODE_REVENGE].SAFE_SetEvent(self.__OnClickPvPModeRevengeButton)
		self.pvpModeButtonDict[p.PK_MODE_GUILD].SAFE_SetEvent(self.__OnClickPvPModeGuildButton)
		self.pvpModeButtonDict[p.PK_MODE_FREE].SAFE_SetEvent(self.__OnClickPvPModeFreeButton)

		self.blockButtonList[0].SetToggleUpEvent(self.__OnClickBlockExchangeButton)
		self.blockButtonList[1].SetToggleUpEvent(self.__OnClickBlockPartyButton)
		self.blockButtonList[2].SetToggleUpEvent(self.__OnClickBlockGuildButton)
		self.blockButtonList[3].SetToggleUpEvent(self.__OnClickBlockWhisperButton)
		self.blockButtonList[4].SetToggleUpEvent(self.__OnClickBlockFriendButton)
		self.blockButtonList[5].SetToggleUpEvent(self.__OnClickBlockPartyRequest)
		self.blockButtonList[6].SetToggleUpEvent(self.__OnClickBlockViewEquipmentButton)

		self.blockButtonList[0].SetToggleDownEvent(self.__OnClickBlockExchangeButton)
		self.blockButtonList[1].SetToggleDownEvent(self.__OnClickBlockPartyButton)
		self.blockButtonList[2].SetToggleDownEvent(self.__OnClickBlockGuildButton)
		self.blockButtonList[3].SetToggleDownEvent(self.__OnClickBlockWhisperButton)
		self.blockButtonList[4].SetToggleDownEvent(self.__OnClickBlockFriendButton)
		self.blockButtonList[5].SetToggleDownEvent(self.__OnClickBlockPartyRequest)
		self.blockButtonList[6].SetToggleDownEvent(self.__OnClickBlockViewEquipmentButton)

		self.viewChatButtonList[0].SAFE_SetEvent(self.__OnClickViewChatOnButton)
		self.viewChatButtonList[1].SAFE_SetEvent(self.__OnClickViewChatOffButton)
		self.alwaysShowNameButtonList[0].SAFE_SetEvent(self.__OnClickAlwaysShowNameOnButton)
		self.alwaysShowNameButtonList[1].SAFE_SetEvent(self.__OnClickAlwaysShowNameOffButton)
		self.showDamageButtonList[0].SAFE_SetEvent(self.__OnClickShowDamageOnButton)
		self.showDamageButtonList[1].SAFE_SetEvent(self.__OnClickShowDamageOffButton)

		if app.ENABLE_PREMIUM_PRIVATE_SHOP:
			self.privateShopTitleDistSlider.SetSliderPos(systemSetting.GetPrivateShopViewDistance())
			self.privateShopTitleDistSlider.SetEvent(self.OnChangePrivateShopViewDistance)

		self.__ClickRadioButton(self.AmbianceButtonList, systemSetting.GetAmbianceMode())
		self.AmbianceButtonList[0].SAFE_SetEvent(self.__OnClickDayModeButton)
		self.AmbianceButtonList[1].SAFE_SetEvent(self.__OnClickEveningModeButton)
		self.AmbianceButtonList[2].SAFE_SetEvent(self.__OnClickNightModeButton)

		if app.RENEW_SCALE:
			self.stoneScaleTextLine = ui.TextLine_.new()
			self.stoneScaleTextLine.SetParent(self)
			self.stoneScaleTextLine.SetPosition(30, 340)
			self.stoneScaleTextLine.SetText("Stone scale")
			self.stoneScaleTextLine.Show()

			self.stoneScaleSlider = ui.SliderBar.new()
			self.stoneScaleSlider.SetParent(self)
			self.stoneScaleSlider.SetPosition(110, 340)
			self.stoneScaleSlider.SetSliderPos(float(systemSetting.GetStoneScale()) / 2.0)
			self.stoneScaleSlider.SetEvent(self.OnChangeStoneScale)
			self.stoneScaleSlider.Show()

			self.bossScaleTextLine = ui.TextLine_.new()
			self.bossScaleTextLine.SetParent(self)
			self.bossScaleTextLine.SetPosition(30, 360)
			self.bossScaleTextLine.SetText("Boss scale")
			self.bossScaleTextLine.Show()

			self.bossScaleSlider = ui.SliderBar.new()
			self.bossScaleSlider.SetParent(self)
			self.bossScaleSlider.SetPosition(110, 360)
			self.bossScaleSlider.SetSliderPos(float(systemSetting.GetBossScale()) / 2.0)
			self.bossScaleSlider.SetEvent(self.OnChangeBossScale)
			self.bossScaleSlider.Show()

		if app.WJ_SHOW_MOB_INFO:
			self.showMobInfoButtonList[0].SetToggleUpEvent(self.__OnClickShowMobLevelButton)
			self.showMobInfoButtonList[0].SetToggleDownEvent(self.__OnClickShowMobLevelButton)
			self.showMobInfoButtonList[1].SetToggleUpEvent(self.__OnClickShowMobAIFlagButton)
			self.showMobInfoButtonList[1].SetToggleDownEvent(self.__OnClickShowMobAIFlagButton)

		self.__ClickRadioButton(self.nameColorModeButtonList, constInfo.GET_CHRNAME_COLOR_INDEX())
		self.__ClickRadioButton(self.viewTargetBoardButtonList, constInfo.GET_VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD())
		self.__SetPeacePKMode()

	# uigameoption.py:205 OptionDialog.OnChangePrivateShopViewDistance
	func OnChangePrivateShopViewDistance() -> void:
		var pos = self.privateShopTitleDistSlider.GetSliderPos()
		systemSetting.SetPrivateShopViewDistance(pos)

	# uigameoption.py:210 OptionDialog.__ClickRadioButton
	func __ClickRadioButton(buttonList: Array, buttonIndex: int) -> void:
		if buttonIndex < 0 or buttonIndex >= buttonList.size():
			return
		var selButton = buttonList[buttonIndex]
		for eachButton in buttonList:
			eachButton.SetUp()
		selButton.Down()

	# uigameoption.py:221 OptionDialog.HasFlag
	func HasFlag(flag: int, bit: int) -> int:
		return flag & bit

	# uigameoption.py:227 OptionDialog.OnChangeStoneScale (app.RENEW_SCALE)
	func OnChangeStoneScale() -> void:
		var value = self.MinMax(0.5, self.stoneScaleSlider.GetSliderPos() * 2.0, 2.0)
		systemSetting.SetStoneScale(value)

	# uigameoption.py:231 OptionDialog.OnChangeBossScale (app.RENEW_SCALE)
	func OnChangeBossScale() -> void:
		var value = self.MinMax(0.5, self.bossScaleSlider.GetSliderPos() * 2.0, 2.0)
		systemSetting.SetBossScale(value)

	# uigameoption.py:235 OptionDialog.MinMax (app.RENEW_SCALE)
	func MinMax(min_val, value, max_val):
		var temp = min_val if min_val > value else value
		return max_val if max_val < temp else temp

	# uigameoption.py:253 OptionDialog.__SetNameColorMode
	func __SetNameColorMode(index: int) -> void:
		constInfo.SET_CHRNAME_COLOR_INDEX(index)
		self.__ClickRadioButton(self.nameColorModeButtonList, index)

	# uigameoption.py:257 OptionDialog.__SetTargetBoardViewMode
	func __SetTargetBoardViewMode(flag: int) -> void:
		constInfo.SET_VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD(flag)
		self.__ClickRadioButton(self.viewTargetBoardButtonList, flag)

	# uigameoption.py:261 OptionDialog.__OnClickNameColorModeNormalButton
	func __OnClickNameColorModeNormalButton() -> void:
		self.__SetNameColorMode(0)

	# uigameoption.py:264 OptionDialog.__OnClickNameColorModeEmpireButton
	func __OnClickNameColorModeEmpireButton() -> void:
		self.__SetNameColorMode(1)

	# uigameoption.py:267 OptionDialog.__OnClickTargetBoardViewButton
	func __OnClickTargetBoardViewButton() -> void:
		self.__SetTargetBoardViewMode(0)

	# uigameoption.py:270 OptionDialog.__OnClickTargetBoardNoViewButton
	func __OnClickTargetBoardNoViewButton() -> void:
		self.__SetTargetBoardViewMode(1)

	# uigameoption.py:288-315 Block button handlers
	func __OnClickBlockExchangeButton() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiGameOption.blockMode ^ player.BLOCK_EXCHANGE))

	func __OnClickBlockPartyButton() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiGameOption.blockMode ^ player.BLOCK_PARTY))

	func __OnClickBlockGuildButton() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiGameOption.blockMode ^ player.BLOCK_GUILD))

	func __OnClickBlockWhisperButton() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiGameOption.blockMode ^ player.BLOCK_WHISPER))

	func __OnClickBlockFriendButton() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiGameOption.blockMode ^ player.BLOCK_FRIEND))

	func __OnClickBlockPartyRequest() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiGameOption.blockMode ^ player.BLOCK_PARTY_REQUEST))

	func __OnClickBlockViewEquipmentButton() -> void:
		self.RefreshBlock()
		net.SendChatPacket("/setblockmode " + str(uiGameOption.blockMode ^ player.BLOCK_VIEW_EQUIPMENT))

	# uigameoption.py:317-342 View chat / name / damage
	func __OnClickViewChatOnButton() -> void:
		uiGameOption.viewChatMode = 1
		systemSetting.SetViewChatFlag(uiGameOption.viewChatMode)
		self.RefreshViewChat()

	func __OnClickViewChatOffButton() -> void:
		uiGameOption.viewChatMode = 0
		systemSetting.SetViewChatFlag(uiGameOption.viewChatMode)
		self.RefreshViewChat()

	func __OnClickAlwaysShowNameOnButton() -> void:
		systemSetting.SetAlwaysShowNameFlag(true)
		self.RefreshAlwaysShowName()

	func __OnClickAlwaysShowNameOffButton() -> void:
		systemSetting.SetAlwaysShowNameFlag(false)
		self.RefreshAlwaysShowName()

	func __OnClickShowDamageOnButton() -> void:
		systemSetting.SetShowDamageFlag(true)
		self.RefreshShowDamage()

	func __OnClickShowDamageOffButton() -> void:
		systemSetting.SetShowDamageFlag(false)
		self.RefreshShowDamage()

	# uigameoption.py:346-351 (app.WJ_SHOW_MOB_INFO)
	func __OnClickShowMobLevelButton() -> void:
		systemSetting.SetShowMobLevel(not systemSetting.IsShowMobLevel())
		self.RefreshShowMobInfo()

	func __OnClickShowMobAIFlagButton() -> void:
		systemSetting.SetShowMobAIFlag(not systemSetting.IsShowMobAIFlag())
		self.RefreshShowMobInfo()

	# uigameoption.py:353 OptionDialog.__CheckPvPProtectedLevelPlayer
	func __CheckPvPProtectedLevelPlayer() -> int:
		if player.GetStatus(player.LEVEL) < constInfo.PVPMODE_PROTECTED_LEVEL:
			self.__SetPeacePKMode()
			chat.AppendChat(
				chat.CHAT_TYPE_INFO,
				str(localeInfo.Get("OPTION_PVPMODE_PROTECT")) % constInfo.PVPMODE_PROTECTED_LEVEL,
			)
			return 1
		return 0

	# uigameoption.py:361 OptionDialog.__SetPKMode
	func __SetPKMode(mode) -> void:
		for btn in self.pvpModeButtonDict.values():
			btn.SetUp()
		if self.pvpModeButtonDict.has(mode):
			self.pvpModeButtonDict[mode].Down()

	# uigameoption.py:367 OptionDialog.__SetPeacePKMode
	func __SetPeacePKMode() -> void:
		self.__SetPKMode(player.PK_MODE_PEACE)

	# uigameoption.py:370 OptionDialog.__RefreshPVPButtonList
	func __RefreshPVPButtonList() -> void:
		self.__SetPKMode(player.GetPKMode())

	# uigameoption.py:374 OptionDialog.setMeleyMap (app.ENABLE_MELEY_LAIR_DUNGEON)
	func setMeleyMap() -> void:
		var mapName = background.GetCurrentMapName()
		if mapName == "metin2_map_n_flame_dragon":
			if player.GetGuildID() != 0 and player.GetPKMode() != player.PK_MODE_GUILD:
				for btn in self.pvpModeButtonDict.values():
					btn.SetUp()
				net.SendChatPacket("/pkmode 4", chat.CHAT_TYPE_TALKING)
				self.pvpModeButtonDict[player.PK_MODE_GUILD].Down()

	# uigameoption.py:384 OptionDialog.isMeleyMap (app.ENABLE_MELEY_LAIR_DUNGEON)
	func isMeleyMap(button) -> int:
		var mapName = background.GetCurrentMapName()
		if mapName == "metin2_map_n_flame_dragon":
			if self.pvpModeButtonDict.has(button) and self.pvpModeButtonDict[button]:
				self.pvpModeButtonDict[button].SetUp()
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("CANNOT_CHANGE_FIGHT_MODE")))
			return 1
		return 0

	# uigameoption.py:395-456 PvP mode click handlers
	func __OnClickPvPModePeaceButton() -> void:
		if app.ENABLE_MELEY_LAIR_DUNGEON and self.isMeleyMap(player.PK_MODE_PEACE):
			return
		if self.__CheckPvPProtectedLevelPlayer():
			return
		self.__RefreshPVPButtonList()
		if constInfo.PVPMODE_ENABLE:
			net.SendChatPacket("/pkmode 0", chat.CHAT_TYPE_TALKING)
		else:
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("OPTION_PVPMODE_NOT_SUPPORT")))

	func __OnClickPvPModeRevengeButton() -> void:
		if app.ENABLE_MELEY_LAIR_DUNGEON and self.isMeleyMap(player.PK_MODE_REVENGE):
			return
		if self.__CheckPvPProtectedLevelPlayer():
			return
		self.__RefreshPVPButtonList()
		if constInfo.PVPMODE_ENABLE:
			net.SendChatPacket("/pkmode 1", chat.CHAT_TYPE_TALKING)
		else:
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("OPTION_PVPMODE_NOT_SUPPORT")))

	func __OnClickPvPModeFreeButton() -> void:
		if app.ENABLE_MELEY_LAIR_DUNGEON and self.isMeleyMap(player.PK_MODE_FREE):
			return
		if self.__CheckPvPProtectedLevelPlayer():
			return
		self.__RefreshPVPButtonList()
		if constInfo.PVPMODE_ENABLE:
			net.SendChatPacket("/pkmode 2", chat.CHAT_TYPE_TALKING)
		else:
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("OPTION_PVPMODE_NOT_SUPPORT")))

	func __OnClickPvPModeGuildButton() -> void:
		if app.ENABLE_MELEY_LAIR_DUNGEON and self.isMeleyMap(player.PK_MODE_GUILD):
			return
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

	# uigameoption.py:458 OptionDialog.OnChangePKMode
	func OnChangePKMode() -> void:
		self.__RefreshPVPButtonList()

	# uigameoption.py:461 OptionDialog.OnCloseInputDialog
	func OnCloseInputDialog() -> bool:
		self.inputDialog.Close()
		self.inputDialog = null
		return true

	# uigameoption.py:466 OptionDialog.OnCloseQuestionDialog
	func OnCloseQuestionDialog() -> bool:
		self.questionDialog.Close()
		self.questionDialog = null
		return true

	# uigameoption.py:471 OptionDialog.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		self.Close()
		return true

	# uigameoption.py:475 OptionDialog.RefreshBlock
	func RefreshBlock() -> void:
		for i in range(self.blockButtonList.size()):
			if 0 != (uiGameOption.blockMode & (1 << i)):
				self.blockButtonList[i].Down()
			else:
				self.blockButtonList[i].SetUp()

	# uigameoption.py:483 OptionDialog.RefreshViewChat
	func RefreshViewChat() -> void:
		if systemSetting.IsViewChat():
			self.viewChatButtonList[0].Down()
			self.viewChatButtonList[1].SetUp()
		else:
			self.viewChatButtonList[0].SetUp()
			self.viewChatButtonList[1].Down()

	# uigameoption.py:491 OptionDialog.RefreshAlwaysShowName
	func RefreshAlwaysShowName() -> void:
		if systemSetting.IsAlwaysShowName():
			self.alwaysShowNameButtonList[0].Down()
			self.alwaysShowNameButtonList[1].SetUp()
		else:
			self.alwaysShowNameButtonList[0].SetUp()
			self.alwaysShowNameButtonList[1].Down()

	# uigameoption.py:499 OptionDialog.RefreshShowDamage
	func RefreshShowDamage() -> void:
		if systemSetting.IsShowDamage():
			self.showDamageButtonList[0].Down()
			self.showDamageButtonList[1].SetUp()
		else:
			self.showDamageButtonList[0].SetUp()
			self.showDamageButtonList[1].Down()

	# uigameoption.py:509 OptionDialog.RefreshShowMobInfo (app.WJ_SHOW_MOB_INFO)
	func RefreshShowMobInfo() -> void:
		if systemSetting.IsShowMobLevel():
			self.showMobInfoButtonList[0].Down()
		else:
			self.showMobInfoButtonList[0].SetUp()
		if systemSetting.IsShowMobAIFlag():
			self.showMobInfoButtonList[1].Down()
		else:
			self.showMobInfoButtonList[1].SetUp()

	# uigameoption.py:519 OptionDialog.__OnClickLootingSystemButton
	func __OnClickLootingSystemButton() -> void:
		if self.interface:
			self.interface.OpenLootingSystemWindow()

	# uigameoption.py:523-557 Ambiance / skybox handlers
	func __SetAmbianceMode(index: int) -> void:
		self.__ClickRadioButton(self.AmbianceButtonList, index)
		self.AmbianceMode = index

	func __OnClickDayModeButton() -> void:
		if self.curtain:
			self.curtain.SAFE_FadeOut(self.__OnClickShowDayButton)
		else:
			self.__OnClickShowDayButton()

	func __OnClickEveningModeButton() -> void:
		if self.curtain:
			self.curtain.SAFE_FadeOut(self.__OnClickShowEveningButton)
		else:
			self.__OnClickShowEveningButton()

	func __OnClickNightModeButton() -> void:
		if self.curtain:
			self.curtain.SAFE_FadeOut(self.__OnClickShowNightButton)
		else:
			self.__OnClickShowNightButton()

	func __OnClickShowDayButton() -> void:
		systemSetting.SetAmbianceMode(0)
		background.SetEnvironmentData(0)
		systemSetting.SaveConfig()
		if self.curtain:
			self.curtain.FadeIn()
		self.__SetAmbianceMode(0)

	func __OnClickShowEveningButton() -> void:
		background.RegisterEnvironmentData(1, constInfo.ALCHEMY_SKYBOX_03)
		systemSetting.SetAmbianceMode(1)
		background.SetEnvironmentData(1)
		systemSetting.SaveConfig()
		if self.curtain:
			self.curtain.FadeIn()
		self.__SetAmbianceMode(1)

	func __OnClickShowNightButton() -> void:
		background.RegisterEnvironmentData(1, constInfo.ALCHEMY_SKYBOX_12)
		systemSetting.SetAmbianceMode(2)
		background.SetEnvironmentData(1)
		systemSetting.SaveConfig()
		if self.curtain:
			self.curtain.FadeIn()
		self.__SetAmbianceMode(2)

	# uigameoption.py:559 OptionDialog.OnBlockMode
	func OnBlockMode(mode: int) -> void:
		uiGameOption.blockMode = mode
		self.RefreshBlock()

	# uigameoption.py:564 OptionDialog.Show
	func Show() -> void:
		self.RefreshBlock()
		super.Show()
		if app.ENABLE_MELEY_LAIR_DUNGEON:
			self.setMeleyMap()

	# uigameoption.py:570 OptionDialog.Close
	func Close() -> void:
		self.Hide()
