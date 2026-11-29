class_name uiSystemOption
## Port of `client/root/uisystemoption.py` (godot_client/PORTING.md).

const MUSIC_FILENAME_MAX_LEN = 25 # uisystemoption.py:17
const GRAPHIC_LEVEL_MAX_NUM = 5 # uisystemoption.py:20 (app.ENABLE_GRAPHIC_ON_OFF)

static var blockMode: int = 0 # uisystemoption.py:63

## uisystemoption.py:47 LOCALE_LANG_DICT: app.LOCALE_* -> name, locale, code page.
## Built lazily on first read so uiScriptLocale runs after VFS is mounted (matches Python import order).
static var _locale_lang_dict: Dictionary = {}
static var LOCALE_LANG_DICT: Dictionary:
	get:
		if _locale_lang_dict.is_empty():
			_locale_lang_dict = _BuildLocaleLangDict()
		return _locale_lang_dict
	set(v):
		_locale_lang_dict = v


# uisystemoption.py:29 ReloadModule (app.ENABLE_MULTI_LANGUAGE_SYSTEM)
static func ReloadModule(name: String) -> void:
	if name == "localeInfo":
		localeInfo.reload()
	elif name == "uiScriptLocale":
		uiScriptLocale.reload()
		_locale_lang_dict = {}


# uisystemoption.py:47-59
static func _BuildLocaleLangDict() -> Dictionary:
	var rows := [
		[app.LOCALE_EN, "LANGUAGE_EN", "en", 1252],
		[app.LOCALE_PT, "LANGUAGE_PT", "pt", 1252],
		[app.LOCALE_ES, "LANGUAGE_ES", "es", 1252],
		[app.LOCALE_FR, "LANGUAGE_FR", "fr", 1252],
		[app.LOCALE_DE, "LANGUAGE_DE", "de", 1252],
		[app.LOCALE_RO, "LANGUAGE_RO", "ro", 1250],
		[app.LOCALE_PL, "LANGUAGE_PL", "pl", 1250],
		[app.LOCALE_IT, "LANGUAGE_IT", "it", 1252],
		[app.LOCALE_CZ, "LANGUAGE_CZ", "cz", 1250],
		[app.LOCALE_HU, "LANGUAGE_HU", "hu", 1250],
		[app.LOCALE_TR, "LANGUAGE_TR", "tr", 1254],
	]
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var d := {}
	for row: Array in rows:
		d[row[0]] = {"name": uiScriptLocale.Get(row[1]), "locale": row[2], "code_page": row[3]}
	return d


# uisystemoption.py:65 OptionDialog
class OptionDialog extends "res://ui/ui/script_window.gd":
	var tilingMode: int = 0
	var titleBar = null
	var changeMusicButton = null
	var selectMusicFile = null
	var ctrlMusicVolume = null
	var ctrlSoundVolume = null
	var musicListDlg = null
	var tilingApplyButton = null
	var cameraModeButtonList: Array = []
	var fogModeButtonList: Array = []
	var tilingModeButtonList: Array = []
	var changeFOV = null
	var ctrlShadowQuality = null

	var language_change_window = null
	var language_select_button = null
	var language_change_button = null
	var cur_language_text = null
	var cur_language_text_window = null
	var language_button_dict: Dictionary = {}
	var language_select_list_open: bool = false
	var language_select_window_height: int = 0
	var language_select_window_pos: Array = [0, 0]
	var language_select_window_bar = null
	var mouse_over_image = null
	var selected_language: int = 0

	var effectLevel: int = 0
	var effectLevelApplyButton = null
	var effectLevelButtonList: Array = []
	var dropItemLevel: int = 0
	var dropItemLevelApplyButton = null
	var dropItemLevelButtonList: Array = []

	var inputDialog = null
	var questionDialog = null
	var popUpTimer = null

	# uisystemoption.py:67 OptionDialog.__init__
	func _init() -> void:
		super()
		self.__Initialize()
		self.__Load()
		if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
			self.__CreateLanguageSelectWindow()

	# uisystemoption.py:80 OptionDialog.__Initialize
	func __Initialize() -> void:
		self.tilingMode = 0
		self.titleBar = null
		self.changeMusicButton = null
		self.selectMusicFile = null
		self.ctrlMusicVolume = null
		self.ctrlSoundVolume = null
		self.musicListDlg = null
		self.tilingApplyButton = null
		self.cameraModeButtonList = []
		self.fogModeButtonList = []
		self.tilingModeButtonList = []
		if app.ENABLE_FOV_OPTION:
			self.changeFOV = null
		self.ctrlShadowQuality = null

		if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
			self.language_change_window = null
			self.language_select_button = null
			self.language_change_button = null
			self.cur_language_text = null
			self.cur_language_text_window = null
			self.language_button_dict = {}
			self.language_select_list_open = false
			self.language_select_window_height = 0
			self.language_select_window_pos = [
				UiUtil.div(int(wndMgr.GetScreenWidth()), 2) - 153,
				UiUtil.div(int(wndMgr.GetScreenHeight()), 2) - 231 - 32,
			]
			self.language_select_window_bar = null
			self.mouse_over_image = null
			self.selected_language = 0

		if app.ENABLE_GRAPHIC_ON_OFF:
			self.effectLevel = 0
			self.effectLevelApplyButton = null
			self.effectLevelButtonList = []
			self.dropItemLevel = 0
			self.dropItemLevelApplyButton = null
			self.dropItemLevelButtonList = []

	# uisystemoption.py:128 OptionDialog.Destroy
	func Destroy() -> void:
		self.ClearDictionary()
		self.__Initialize()

	# uisystemoption.py:134 OptionDialog.__Load_LoadScript
	func __Load_LoadScript(fileName: String) -> void:
		var pyScriptLoader = ui.UILayoutLoader.new()
		pyScriptLoader.LoadScriptFile(self, fileName)

	# uisystemoption.py:142 OptionDialog.__Load_BindObject
	func __Load_BindObject() -> void:
		var GetObject = self.GetChild
		self.titleBar = GetObject.call("titlebar")
		self.selectMusicFile = GetObject.call("bgm_file")
		self.changeMusicButton = GetObject.call("bgm_button")
		self.ctrlMusicVolume = GetObject.call("music_volume_controller")
		self.ctrlSoundVolume = GetObject.call("sound_volume_controller")
		self.cameraModeButtonList.append(GetObject.call("camera_short"))
		self.cameraModeButtonList.append(GetObject.call("camera_long"))

		if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
			self.language_select_button = self.GetChild("language_select_button")
			self.language_change_window = self.GetChild("language_change_window")
			self.cur_language_text = self.GetChild("cur_language_text")
			self.cur_language_text_window = self.GetChild("cur_language_text_window")
			self.language_change_button = self.GetChild("language_change_button")

		self.fogModeButtonList.append(GetObject.call("fog_level0"))
		self.fogModeButtonList.append(GetObject.call("fog_level1"))
		self.fogModeButtonList.append(GetObject.call("fog_level2"))
		self.tilingModeButtonList.append(GetObject.call("tiling_cpu"))
		self.tilingModeButtonList.append(GetObject.call("tiling_gpu"))
		self.tilingApplyButton = GetObject.call("tiling_apply")

		if app.ENABLE_GRAPHIC_ON_OFF:
			for i in range(1, uiSystemOption.GRAPHIC_LEVEL_MAX_NUM + 1):
				self.effectLevelButtonList.append(GetObject.call("effect_level%d" % i))
				self.dropItemLevelButtonList.append(GetObject.call("dropItem_level%d" % i))
			self.effectLevelApplyButton = GetObject.call("effect_apply")
			self.dropItemLevelApplyButton = GetObject.call("dropItem_apply")

		if app.ENABLE_FOV_OPTION:
			self.changeFOV = GetObject.call("fov_bar")

	# uisystemoption.py:180 OptionDialog.__Load
	func __Load() -> void:
		self.__Load_LoadScript("uiscript/systemoptiondialog.py")
		self.__Load_BindObject()
		self.SetCenterPosition()

		self.titleBar.SetCloseEvent(self.Close)
		self.ctrlMusicVolume.SetSliderPos(float(systemSetting.GetMusicVolume()))
		self.ctrlMusicVolume.SetEvent(self.OnChangeMusicVolume)

		self.ctrlSoundVolume.SetSliderPos(float(systemSetting.GetSoundVolume()) / 5.0)
		self.ctrlSoundVolume.SetEvent(self.OnChangeSoundVolume)

		if app.ENABLE_FOV_OPTION:
			self.changeFOV.SetSliderPos(float(systemSetting.GetFOVLevel()) / 120.0)
			self.changeFOV.SetEvent(self.OnChangeFOV)

		self.changeMusicButton.SAFE_SetEvent(self.__OnClickChangeMusicButton)
		self.cameraModeButtonList[0].SAFE_SetEvent(self.__OnClickCameraModeShortButton)
		self.cameraModeButtonList[1].SAFE_SetEvent(self.__OnClickCameraModeLongButton)

		self.fogModeButtonList[0].SAFE_SetEvent(self.__OnClickFogModeLevel0Button)
		self.fogModeButtonList[1].SAFE_SetEvent(self.__OnClickFogModeLevel1Button)
		self.fogModeButtonList[2].SAFE_SetEvent(self.__OnClickFogModeLevel2Button)

		self.tilingModeButtonList[0].SAFE_SetEvent(self.__OnClickTilingModeCPUButton)
		self.tilingModeButtonList[1].SAFE_SetEvent(self.__OnClickTilingModeGPUButton)
		self.tilingApplyButton.SAFE_SetEvent(self.__OnClickTilingApplyButton)

		if app.ENABLE_GRAPHIC_ON_OFF:
			for i in range(uiSystemOption.GRAPHIC_LEVEL_MAX_NUM):
				self.effectLevelButtonList[i].SAFE_SetEvent(self.__OnClickEffectLevelButton, i)
				self.dropItemLevelButtonList[i].SAFE_SetEvent(self.__OnClickDropItemLevelButton, i)
			self.effectLevelApplyButton.SAFE_SetEvent(self.__OnClickEffectApplyButton)
			self.dropItemLevelApplyButton.SAFE_SetEvent(self.__OnClickDropItemApplyButton)

		self.__SetCurTilingMode()
		self.__ClickRadioButton(self.fogModeButtonList, constInfo.GET_FOG_LEVEL_INDEX())
		self.__ClickRadioButton(self.cameraModeButtonList, constInfo.GET_CAMERA_MAX_DISTANCE_INDEX())

		if app.ENABLE_GRAPHIC_ON_OFF:
			self.__ClickRadioButton(self.effectLevelButtonList, systemSetting.GetEffectLevel())
			self.__ClickRadioButton(self.dropItemLevelButtonList, systemSetting.GetDropItemLevel())

		if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
			if self.language_select_button:
				self.language_select_button.SetEvent(self.__OnClickLanguageSelectButton)
				self.cur_language_text_window.SetOnMouseLeftButtonUpEvent(self.__OnClickLanguageSelectButton)
			if self.language_change_button:
				self.language_change_button.SetEvent(self.__OnClickLanguageChangeButton)
			self.mouse_over_image = self.GetChild("mouse_over_image")
			self.mouse_over_image.Hide()

		if musicInfo.fieldMusic == musicInfo.METIN2THEMA:
			self.selectMusicFile.SetText(uiSelectMusic.DEFAULT_THEMA)
		else:
			self.selectMusicFile.SetText(str(musicInfo.fieldMusic).substr(0, uiSystemOption.MUSIC_FILENAME_MAX_LEN))

	# uisystemoption.py:250 OptionDialog.__OnClickTilingModeCPUButton
	func __OnClickTilingModeCPUButton() -> void:
		self.__NotifyChatLine(str(localeInfo.Get("SYSTEM_OPTION_CPU_TILING_1")))
		self.__NotifyChatLine(str(localeInfo.Get("SYSTEM_OPTION_CPU_TILING_2")))
		self.__NotifyChatLine(str(localeInfo.Get("SYSTEM_OPTION_CPU_TILING_3")))
		self.__SetTilingMode(0)

	# uisystemoption.py:256 OptionDialog.__OnClickTilingModeGPUButton
	func __OnClickTilingModeGPUButton() -> void:
		self.__NotifyChatLine(str(localeInfo.Get("SYSTEM_OPTION_GPU_TILING_1")))
		self.__NotifyChatLine(str(localeInfo.Get("SYSTEM_OPTION_GPU_TILING_2")))
		self.__NotifyChatLine(str(localeInfo.Get("SYSTEM_OPTION_GPU_TILING_3")))
		self.__SetTilingMode(1)

	# uisystemoption.py:262 OptionDialog.__OnClickTilingApplyButton
	func __OnClickTilingApplyButton() -> void:
		self.__NotifyChatLine(str(localeInfo.Get("SYSTEM_OPTION_TILING_EXIT")))
		if 0 == self.tilingMode:
			background.EnableSoftwareTiling(1)
		else:
			background.EnableSoftwareTiling(0)
		net.ExitGame()

	# uisystemoption.py:271 OptionDialog.__OnClickChangeMusicButton
	func __OnClickChangeMusicButton() -> void:
		if not self.musicListDlg:
			self.musicListDlg = uiSelectMusic.FileListDialog.new()
			self.musicListDlg.SAFE_SetSelectEvent(self.__OnChangeMusic)
		if self.musicListDlg:
			self.musicListDlg.Open()

	# uisystemoption.py:280 OptionDialog.__ClickRadioButton
	func __ClickRadioButton(buttonList: Array, buttonIndex: int) -> void:
		if buttonIndex < 0 or buttonIndex >= buttonList.size():
			return
		var selButton = buttonList[buttonIndex]
		for eachButton in buttonList:
			eachButton.SetUp()
		selButton.Down()

	# uisystemoption.py:292 OptionDialog.__SetTilingMode
	func __SetTilingMode(index: int) -> void:
		self.__ClickRadioButton(self.tilingModeButtonList, index)
		self.tilingMode = index

	# uisystemoption.py:296 OptionDialog.__SetCameraMode
	func __SetCameraMode(index: int) -> void:
		constInfo.SET_CAMERA_MAX_DISTANCE_INDEX(index)
		self.__ClickRadioButton(self.cameraModeButtonList, index)

	# uisystemoption.py:300 OptionDialog.__SetFogLevel
	func __SetFogLevel(index: int) -> void:
		constInfo.SET_FOG_LEVEL_INDEX(index)
		self.__ClickRadioButton(self.fogModeButtonList, index)

	# uisystemoption.py:304 OptionDialog.__OnClickCameraModeShortButton
	func __OnClickCameraModeShortButton() -> void:
		self.__SetCameraMode(0)

	# uisystemoption.py:307 OptionDialog.__OnClickCameraModeLongButton
	func __OnClickCameraModeLongButton() -> void:
		self.__SetCameraMode(1)

	# uisystemoption.py:310 OptionDialog.__OnClickFogModeLevel0Button
	func __OnClickFogModeLevel0Button() -> void:
		self.__SetFogLevel(0)

	# uisystemoption.py:313 OptionDialog.__OnClickFogModeLevel1Button
	func __OnClickFogModeLevel1Button() -> void:
		self.__SetFogLevel(1)

	# uisystemoption.py:316 OptionDialog.__OnClickFogModeLevel2Button
	func __OnClickFogModeLevel2Button() -> void:
		self.__SetFogLevel(2)

	# uisystemoption.py:319 OptionDialog.__OnChangeMusic
	func __OnChangeMusic(fileName: String) -> void:
		self.selectMusicFile.SetText(fileName.substr(0, uiSystemOption.MUSIC_FILENAME_MAX_LEN))
		if musicInfo.fieldMusic != "":
			snd.FadeOutMusic("BGM/" + str(musicInfo.fieldMusic))
		if fileName == uiSelectMusic.DEFAULT_THEMA:
			musicInfo.fieldMusic = musicInfo.METIN2THEMA
		else:
			musicInfo.fieldMusic = fileName
		musicInfo.SaveLastPlayFieldMusic()
		if musicInfo.fieldMusic != "":
			snd.FadeInMusic("BGM/" + str(musicInfo.fieldMusic))

	# uisystemoption.py:335 OptionDialog.OnChangeMusicVolume
	func OnChangeMusicVolume() -> void:
		var pos = self.ctrlMusicVolume.GetSliderPos()
		snd.SetMusicVolume(pos * net.GetFieldMusicVolume())
		systemSetting.SetMusicVolume(pos)

	# uisystemoption.py:340 OptionDialog.OnChangeSoundVolume
	func OnChangeSoundVolume() -> void:
		var pos = self.ctrlSoundVolume.GetSliderPos()
		snd.SetSoundVolumef(pos)
		systemSetting.SetSoundVolumef(pos)

	# uisystemoption.py:346 OptionDialog.OnChangeFOV (app.ENABLE_FOV_OPTION)
	func OnChangeFOV() -> void:
		var pos = self.changeFOV.GetSliderPos()
		systemSetting.SetFOVLevel(int(pos / 0.008))

	# uisystemoption.py:350 OptionDialog.OnChangeShadowQuality
	func OnChangeShadowQuality() -> void:
		var pos = self.ctrlShadowQuality.GetSliderPos()
		systemSetting.SetShadowLevel(int(pos / 0.2))

	# uisystemoption.py:363 OptionDialog.__OnClickEffectLevelButton (app.ENABLE_GRAPHIC_ON_OFF)
	func __OnClickEffectLevelButton(index: int) -> void:
		self.__ClickRadioButton(self.effectLevelButtonList, index)
		self.effectLevel = index

	# uisystemoption.py:367 OptionDialog.__OnClickEffectApplyButton (app.ENABLE_GRAPHIC_ON_OFF)
	func __OnClickEffectApplyButton() -> void:
		systemSetting.SetEffectLevel(self.effectLevel)

	# uisystemoption.py:371 OptionDialog.__OnClickDropItemLevelButton (app.ENABLE_GRAPHIC_ON_OFF)
	func __OnClickDropItemLevelButton(index: int) -> void:
		self.__ClickRadioButton(self.dropItemLevelButtonList, index)
		self.dropItemLevel = index

	# uisystemoption.py:375 OptionDialog.__OnClickDropItemApplyButton (app.ENABLE_GRAPHIC_ON_OFF)
	func __OnClickDropItemApplyButton() -> void:
		systemSetting.SetDropItemLevel(self.dropItemLevel)

	# uisystemoption.py:380 OptionDialog.OnCloseInputDialog
	func OnCloseInputDialog() -> bool:
		self.inputDialog.Close()
		self.inputDialog = null
		return true

	# uisystemoption.py:385 OptionDialog.OnCloseQuestionDialog
	func OnCloseQuestionDialog() -> bool:
		self.questionDialog.Close()
		self.questionDialog = null
		return true

	# uisystemoption.py:390 OptionDialog.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		self.Close()
		return true

	# uisystemoption.py:394 OptionDialog.Show
	func Show() -> void:
		super.Show()

	# uisystemoption.py:397 OptionDialog.Close
	func Close() -> void:
		self.__SetCurTilingMode()
		self.Hide()
		if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
			self.__LanguageSelectShowHide(false)

	# uisystemoption.py:404 OptionDialog.__SetCurTilingMode
	func __SetCurTilingMode() -> void:
		if background.IsSoftwareTiling():
			self.__SetTilingMode(0)
		else:
			self.__SetTilingMode(1)

	# uisystemoption.py:410 OptionDialog.__NotifyChatLine
	func __NotifyChatLine(text: String) -> void:
		chat.AppendChat(chat.CHAT_TYPE_INFO, text)

	# uisystemoption.py:417 OptionDialog.LanguageChange
	func LanguageChange() -> void:
		if self.selected_language != 0:
			var locale_name: String = uiSystemOption.LOCALE_LANG_DICT[self.selected_language]["locale"]
			var code_page: int = uiSystemOption.LOCALE_LANG_DICT[self.selected_language]["code_page"]
			if self.__SaveLoca(code_page, locale_name):
				uiSystemOption.ReloadModule("localeInfo")
				uiSystemOption.ReloadModule("uiScriptLocale")
				net.SendChangeLanguagePacket(self.selected_language)
				net.ExitGame()

	# uisystemoption.py:441 OptionDialog.__AdjustLanguageSelectWindowPosition
	func __AdjustLanguageSelectWindowPosition() -> void:
		var x = self.language_select_window_pos[0]
		var y = self.language_select_window_pos[1]
		var lpos = self.language_change_window.GetLocalPosition()
		if self.language_select_window_bar:
			self.language_select_window_bar.SetPosition(x + lpos[0] + 30, y + lpos[1] + 36)

	# uisystemoption.py:448 OptionDialog.__CreateLanguageSelectWindow
	func __CreateLanguageSelectWindow() -> void:
		if not self.language_button_dict.is_empty():
			return
		var languageList: Dictionary = uiSystemOption.LOCALE_LANG_DICT
		if languageList.is_empty():
			return
		var cur_key = self.__GetCurLanguageKey()
		if cur_key != null and languageList.has(cur_key):
			self.cur_language_text.SetText(languageList[cur_key]["name"])

		var button_height := 16
		var dict_len := languageList.size()
		self.language_select_window_height = dict_len * button_height

		self.language_select_window_bar = ui.Bar.new("TOP_MOST")
		self.language_select_window_bar.SetSize(210, self.language_select_window_height)
		self.language_select_window_bar.Hide()

		var index := 0
		for key in languageList:
			var button = ui.Button_.new()
			button.SetParent(self.language_select_window_bar)
			button.SetPosition(0, button_height * index)
			if dict_len == 1 or index == 0 or index < dict_len - 1:
				button.SetUpVisual("d:/ymir work/ui/quest_re/button_middle.sub")
				button.SetDownVisual("d:/ymir work/ui/quest_re/button_middle.sub")
				button.SetOverVisual("d:/ymir work/ui/quest_re/button_middle.sub")
			else:
				button.SetUpVisual("d:/ymir work/ui/quest_re/button_bottom.sub")
				button.SetDownVisual("d:/ymir work/ui/quest_re/button_bottom.sub")
				button.SetOverVisual("d:/ymir work/ui/quest_re/button_bottom.sub")
			button.SetEvent(self.__OnClickLanguageSelect, key)
			button.SetOverEvent(self.__OnClickLanguageButtonOver, key)
			button.SetOverOutEvent(self.__OnClickLanguageButtonOverOut, key)
			button.SetText(languageList[key]["name"])
			button.Hide()
			self.language_button_dict[key] = button
			index += 1

		self.mouse_over_image.SetParent(self.language_select_window_bar)
		self.__AdjustLanguageSelectWindowPosition()

	# uisystemoption.py:500 OptionDialog.__GetCurLanguageKey
	func __GetCurLanguageKey():
		var cur_locale = app.GetLocaleName()
		for key in uiSystemOption.LOCALE_LANG_DICT:
			if cur_locale == uiSystemOption.LOCALE_LANG_DICT[key]["locale"]:
				return key
		return null

	# uisystemoption.py:506 OptionDialog.__GetStringCurLanguage
	func __GetStringCurLanguage():
		var cur_locale = app.GetLocaleName()
		for key in uiSystemOption.LOCALE_LANG_DICT:
			if cur_locale == uiSystemOption.LOCALE_LANG_DICT[key]["locale"]:
				return cur_locale
		return null

	# uisystemoption.py:512 OptionDialog.__LanguageSelectShowHide
	func __LanguageSelectShowHide(is_show: bool) -> void:
		if is_show:
			self.language_select_list_open = true
			if self.language_select_window_bar:
				self.language_select_window_bar.SetSize(210, self.language_select_window_height)
				self.language_select_window_bar.Show()
			for button in self.language_button_dict.values():
				button.Show()
		else:
			self.language_select_list_open = false
			if self.language_select_window_bar:
				self.language_select_window_bar.SetSize(210, 0)
			for button in self.language_button_dict.values():
				button.Hide()

	# uisystemoption.py:531 OptionDialog.__OnClickLanguageButtonOver
	func __OnClickLanguageButtonOver(index) -> void:
		if not self.mouse_over_image:
			return
		var button = self.language_button_dict.get(index, null)
		if button == null:
			return
		var bpos = button.GetLocalPosition()
		self.mouse_over_image.SetPosition(bpos[0], bpos[1])
		self.mouse_over_image.Show()

	# uisystemoption.py:543 OptionDialog.__OnClickLanguageButtonOverOut
	func __OnClickLanguageButtonOverOut(_index) -> void:
		if self.mouse_over_image:
			self.mouse_over_image.Hide()

	# uisystemoption.py:549 OptionDialog.__OnClickLanguageChangeButton
	func __OnClickLanguageChangeButton() -> void:
		if self.__GetCurLanguageKey() == self.selected_language:
			return
		if self.selected_language != 0:
			if constInfo.MULTI_LANGUAGE_NEED_RESTART_CLIENT:
				self.ConfirmLanguageChange()
			else:
				self.LanguageChange()

	# uisystemoption.py:559 OptionDialog.__OnClickLanguageSelect
	func __OnClickLanguageSelect(index) -> void:
		for button in self.language_button_dict.values():
			button.Hide()
		self.__LanguageSelectShowHide(false)
		self.selected_language = index
		if self.cur_language_text:
			self.cur_language_text.SetText(uiSystemOption.LOCALE_LANG_DICT[index]["name"])

	# uisystemoption.py:570 OptionDialog.__OnClickLanguageSelectButton
	func __OnClickLanguageSelectButton() -> void:
		self.__CreateLanguageSelectWindow()
		if self.language_select_list_open:
			self.__LanguageSelectShowHide(false)
		else:
			self.__LanguageSelectShowHide(true)

	# uisystemoption.py:578 OptionDialog.__OnLanguageSelectScroll
	func __OnLanguageSelectScroll() -> void:
		pass

	# uisystemoption.py:581 OptionDialog.__SaveLoca
	func __SaveLoca(code_page: int, locale_name: String) -> bool:
		return bool(app.SetLoca(code_page, locale_name))

	# uisystemoption.py:587 OptionDialog.OnTop
	func OnTop() -> void:
		if self.language_select_window_bar:
			self.language_select_window_bar.SetTop()

	# uisystemoption.py:591 OptionDialog.OnMoveWindow
	func OnMoveWindow(x, y) -> void:
		self.language_select_window_pos = [x, y]
		self.__AdjustLanguageSelectWindowPosition()

	# uisystemoption.py:596 OptionDialog.ConfirmLanguageChange
	func ConfirmLanguageChange() -> void:
		var dlg = uiCommon.QuestionDialog2.new()
		dlg.SetText1(str(localeInfo.Get("RESTART_CLIENT_DO_YOU_ACCEPT_1")))
		dlg.SetText2(str(localeInfo.Get("RESTART_CLIENT_DO_YOU_ACCEPT_2")))
		dlg.SetAcceptEvent(self.OnAcceptLanguageChange)
		dlg.SetCancelEvent(self.OnCloseQuestionDialog)
		dlg.SetWidth(450)
		dlg.Open()
		self.questionDialog = dlg

	# uisystemoption.py:606 OptionDialog.OnEndCountDown
	func OnEndCountDown() -> void:
		net.Disconnect()
		app.Exit()

	# uisystemoption.py:610 OptionDialog.OnPressExitKey
	func OnPressExitKey() -> void:
		pass

	# uisystemoption.py:613 OptionDialog.OnAcceptLanguageChange
	func OnAcceptLanguageChange() -> void:
		self.OnCloseQuestionDialog()
		if self.selected_language != 0:
			var locale_name: String = uiSystemOption.LOCALE_LANG_DICT[self.selected_language]["locale"]
			var code_page: int = uiSystemOption.LOCALE_LANG_DICT[self.selected_language]["code_page"]
			if self.__SaveLoca(code_page, locale_name):
				net.SendChangeLanguagePacket(self.selected_language)
				# Defect (latent): `introLogin.ConnectingDialog` is undefined in Reference client (uisystemoption.py:620).
				self.popUpTimer = uiCommon.PopupDialog.new()
				self.popUpTimer.SetText(str(localeInfo.Get("LEFT_TIME")))
				self.popUpTimer.Open()
				self.OnEndCountDown()
