# Port of `client/root/uicharacter.py` class `CharacterWindow` (line 93).
extends "res://ui/ui/script_window.gd"

const ACTIVE_PAGE_SLOT_COUNT: int = 8
const SUPPORT_PAGE_SLOT_COUNT: int = 12
const PAGE_SLOT_COUNT: int = 12
const PAGE_HORSE: int = 2
const MAX_QUEST_PAGE_HEIGHT: float = 293.5

var SKILL_GROUP_NAME_DICT: Dictionary = {}
var STAT_DESCRIPTION: Dictionary = {}
var IMAGE_DESCRIPTION: Dictionary = {
	"MSPD": "Viteza de miscare",
	"ASPD": "Viteza de atac",
	"CSPD": "Viteza farmecului",
	"MATT": "Valoare de atac magic",
	"MDEF": "Aparare magica",
	"ER": "Creste atacul si evadarea",
	"DEX": "DEX: Creste atacul si evadarea",
	"STR": "STR: Creste valoarea atacului si daunele",
	"INT": "INT: Creste PM, atac magic si aparare",
	"HTH": "VIT: Creste PV si aparare",
	"DEF": "Aparare",
	"ATT": "Valoarea Atacului",
	"SP": "PM",
	"HEL": "Creste PV si apararea",
}
var TAB_DESC: Dictionary = {
	"STATUS": "Caracter",
	"SKILL": "Abilitati",
	"EMOTICON": "Emotii",
	"QUEST": "Misiuni",
}
var NEWBUTTONS_DESC: Dictionary = {
	"STAT": "Valori",
	"POINTS_ACTIVE": "Puncte",
	"POINTS_SUPPORT": "Puncte",
	"POINTS_STATUS": "Puncte",
}
var STAT_MINUS_DESCRIPTION: String = ""

var state: String = "STATUS"
var isLoaded: int = 0
var toolTipSkill = null
var chDetailsWnd = null
var isOpenedDetailsWnd: bool = false
var isQuestCategoryLoad: bool = false

var statusPlusCommandDict: Dictionary = {}
var statusMinusCommandDict: Dictionary = {}
var statusConquerorPlusCommandDict: Dictionary = {}

var refreshToolTip = null
var curSelectedSkillGroup: int = 0
var canUseHorseSkill: int = -1
var toolTip = null
var toolTipJob = null
var toolTipAlignment = null
var toolTipSkillName = null
var toolTipGuild = null

var titleBarDict: Dictionary = {}
var tabDict: Dictionary = {}
var tabButtonDict: Dictionary = {}
var pageDict: Dictionary = {}
var statusPlusButtonDict: Dictionary = {}
var statusMinusButtonDict: Dictionary = {}
var statusConquerorPlusButtonDict: Dictionary = {}
var statusGaugeDict: Dictionary = {}
var statusValueDict: Dictionary = {}
var skillPageDict: Dictionary = {}
var skillPageStatDict: Dictionary = {}
var skillGroupButton: Array = []
var activeSlot = null
var activeSkillPointValue = null
var supportSkillPointValue = null
var skillGroupButton1 = null
var skillGroupButton2 = null
var activeSkillGroupName = null
var guildNameSlot = null
var guildNameValue = null
var characterNameSlot = null
var characterNameValue = null
var emotionToolTip = null
var soloEmotionSlot = null
var dualEmotionSlot = null
var faceImage = null
var statusPlusValue = null
var statusMinusValue = null
var expGauge = null
var levelType: int = 0
var tabLevelInfoButtonDict: Dictionary = {}
var tabLevelInfoPageDict: Dictionary = {}
var expandBtn = null
var minBtn = null

# Quest renewal state
var questPage = null
var questScrollBar = null
var questCategoryList: Array = []
var questOpenedCategories: Array = []
var questMaxOpenedCategories: int = 1
var questSlotList: Array = []
var questCategoryRenderPos: Array = []
var questSlideWnd: Array = []
var questSlideWndNewKey: int = 0
var questLastScrollPosition: float = 0.0
var displayY: float = 0.0
var baseCutY: float = 0.0
var questShowingStartIndex: int = 0
var questColorList: Dictionary = {
	"default_title": 0xFFFFE3AD,
	"blue": 0xFF70B8FF,
	"green": 0xFF70FF70,
	"golden": 0xFFFFD700,
}

# uicharacter.py:163 CharacterWindow.__init__
func _init():
	super._init()
	self.SKILL_GROUP_NAME_DICT = {
		playerSettingModule.JOB_WARRIOR: {1: localeInfo.Get("SKILL_GROUP_WARRIOR_1"), 2: localeInfo.Get("SKILL_GROUP_WARRIOR_2")},
		playerSettingModule.JOB_ASSASSIN: {1: localeInfo.Get("SKILL_GROUP_ASSASSIN_1"), 2: localeInfo.Get("SKILL_GROUP_ASSASSIN_2")},
		playerSettingModule.JOB_SURA: {1: localeInfo.Get("SKILL_GROUP_SURA_1"), 2: localeInfo.Get("SKILL_GROUP_SURA_2")},
		playerSettingModule.JOB_SHAMAN: {1: localeInfo.Get("SKILL_GROUP_SHAMAN_1"), 2: localeInfo.Get("SKILL_GROUP_SHAMAN_2")},
	}
	self.STAT_DESCRIPTION = {
		"HTH": localeInfo.Get("STAT_TOOLTIP_CON"),
		"INT": localeInfo.Get("STAT_TOOLTIP_INT"),
		"STR": localeInfo.Get("STAT_TOOLTIP_STR"),
		"DEX": localeInfo.Get("STAT_TOOLTIP_DEX"),
	}
	if app.ENABLE_CONQUEROR_LEVEL:
		self.STAT_DESCRIPTION["SSTR"] = localeInfo.Get("STAT_TOOLTIP_SUNGMA_STR")
		self.STAT_DESCRIPTION["SHP"] = localeInfo.Get("STAT_TOOLTIP_SUNGMA_HP")
		self.STAT_DESCRIPTION["SMOVE"] = localeInfo.Get("STAT_TOOLTIP_SUNGMA_MOVE")
		self.STAT_DESCRIPTION["SIMMUNE"] = localeInfo.Get("STAT_TOOLTIP_SUNGMA_IMMUNE")
	self.STAT_MINUS_DESCRIPTION = str(localeInfo.Get("STAT_MINUS_DESCRIPTION"))

	if app.ENABLE_QUEST_RENEWAL:
		self.isQuestCategoryLoad = false
	if app.ENABLE_DETALII_RESCRISE:
		self.chDetailsWnd = null
		self.isOpenedDetailsWnd = false

	self.state = "STATUS"
	self.isLoaded = 0
	self.toolTipSkill = null

	self.__Initialize()
	self.__LoadWindow()

	self.statusPlusCommandDict = {
		"HTH": "/stat_val ht ",
		"INT": "/stat_val iq ",
		"STR": "/stat_val st ",
		"DEX": "/stat_val dx ",
	}
	self.statusMinusCommandDict = {
		"HTH-": "/stat- ht",
		"INT-": "/stat- iq",
		"STR-": "/stat- st",
		"DEX-": "/stat- dx",
	}
	if app.ENABLE_CONQUEROR_LEVEL:
		self.statusConquerorPlusCommandDict = {
			"SSTR": "/conqueror_point sstr",
			"SHP": "/conqueror_point shp",
			"SMOVE": "/conqueror_point smove",
			"SIMMUNE": "/conqueror_point simmune",
		}

# uicharacter.py:201 CharacterWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uicharacter.py:204 CharacterWindow.__Initialize
func __Initialize():
	self.refreshToolTip = null
	self.curSelectedSkillGroup = 0
	self.canUseHorseSkill = -1

	self.toolTip = null
	self.toolTipJob = null
	self.toolTipAlignment = null
	self.toolTipSkillName = null
	self.toolTipGuild = null

	self.faceImage = null
	self.statusPlusValue = null
	self.statusMinusValue = null
	self.activeSlot = null
	self.tabDict = {}
	self.tabButtonDict = {}
	self.pageDict = {}
	self.titleBarDict = {}
	self.statusPlusButtonDict = {}
	self.statusMinusButtonDict = {}
	self.statusConquerorPlusButtonDict = {}
	self.skillPageDict = {}
	self.skillPageStatDict = {}
	self.skillGroupButton = []
	self.questShowingStartIndex = 0
	self.questOpenedCategories = []
	self.questSlotList = []
	self.questCategoryList = []
	self.questCategoryRenderPos = []
	self.questSlideWnd = []
	self.questSlideWndNewKey = 0

# uicharacter.py:297 CharacterWindow.Show
func Show():
	self.__LoadWindow()
	if app.ENABLE_DETALII_RESCRISE:
		self.__InitCharacterDetailsUIButton()
		if self.chDetailsWnd and self.isOpenedDetailsWnd:
			self.chDetailsWnd.Show()
	super.Show()

# uicharacter.py:310 CharacterWindow.__LoadScript
func __LoadScript(fileName: String):
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, fileName)

# uicharacter.py:314 CharacterWindow.__BindObject
func __BindObject():
	self.toolTip = uiToolTip.ToolTip.new()
	self.toolTipJob = uiToolTip.ToolTip.new()
	self.toolTipAlignment = uiToolTip.ToolTip.new()
	self.toolTipGuild = uiToolTip.ToolTip.new()

	self.faceImage = self.GetChild("Face_Image")
	var faceSlot = self.GetChild("Face_Slot")
	if faceSlot and localeInfo.IsARABIC():
		faceSlot.SetPosition(self.GetWidth() - 15 - 32, 30)

	self.characterNameValue = self.GetChild("Character_Name")
	self.guildNameValue = self.GetChild("Guild_Name")
	self.characterNameSlot = self.GetChild("Character_Name_Slot")
	self.guildNameSlot = self.GetChild("Guild_Name_Slot")

	self.tabDict = {
		"STATUS": self.GetChild("Tab_01"),
		"SKILL": self.GetChild("Tab_02"),
		"EMOTICON": self.GetChild("Tab_03"),
		"QUEST": self.GetChild("Tab_04"),
	}
	self.tabButtonDict = {
		"STATUS": self.GetChild("Tab_Button_01"),
		"SKILL": self.GetChild("Tab_Button_02"),
		"EMOTICON": self.GetChild("Tab_Button_03"),
		"QUEST": self.GetChild("Tab_Button_04"),
	}
	self.pageDict = {
		"STATUS": self.GetChild("Character_Page"),
		"SKILL": self.GetChild("Skill_Page"),
		"EMOTICON": self.GetChild("Emoticon_Page"),
		"QUEST": self.GetChild("Quest_Page"),
	}
	self.titleBarDict = {
		"STATUS": self.GetChild("Character_TitleBar"),
		"SKILL": self.GetChild("Skill_TitleBar"),
		"EMOTICON": self.GetChild("Emoticon_TitleBar"),
		"QUEST": self.GetChild("Quest_TitleBar"),
	}
	self.statusPlusButtonDict = {
		"HTH": self.GetChild("HTH_Plus"),
		"INT": self.GetChild("INT_Plus"),
		"STR": self.GetChild("STR_Plus"),
		"DEX": self.GetChild("DEX_Plus"),
	}
	self.statusMinusButtonDict = {
		"HTH-": self.GetChild("HTH_Minus"),
		"INT-": self.GetChild("INT_Minus"),
		"STR-": self.GetChild("STR_Minus"),
		"DEX-": self.GetChild("DEX_Minus"),
	}

	self.statusPlusValue = self.GetChild2("Status_Plus_Value")
	self.statusMinusValue = self.GetChild2("Status_Minus_Value")
	self.skillPageDict = {
		"ACTIVE": self.GetChild("Skill_Active_Slot"),
		"SUPPORT": self.GetChild("Skill_ETC_Slot"),
		"HORSE": self.GetChild("Skill_Active_Slot"),
	}
	self.skillPageStatDict = {
		"SUPPORT": player.SKILL_SUPPORT,
		"ACTIVE": player.SKILL_ACTIVE,
		"HORSE": player.SKILL_HORSE,
	}
	self.skillGroupButton = [
		self.GetChild("Skill_Group_Button_1"),
		self.GetChild("Skill_Group_Button_2"),
	]
	self.activeSkillPointValue = self.GetChild("Active_Skill_Point_Value")
	self.supportSkillPointValue = self.GetChild("Support_Skill_Point_Value")
	self.activeSkillGroupName = self.GetChild2("Skill_Group_Name")
	self.soloEmotionSlot = self.GetChild("SoloEmotionSlot")
	self.dualEmotionSlot = self.GetChild("DualEmotionSlot")

	if app.ENABLE_CONQUEROR_LEVEL:
		self.tabLevelInfoButtonDict = {
			player.LEVEL_TYPE_BASE: self.GetChild("change_base_button"),
			player.LEVEL_TYPE_CONQUEROR: self.GetChild("change_conqueror_button"),
		}
		self.tabLevelInfoPageDict = {
			player.LEVEL_TYPE_BASE: self.GetChild("base_info"),
			player.LEVEL_TYPE_CONQUEROR: self.GetChild("sungma_info"),
		}
		self.statusConquerorPlusButtonDict = {
			"SSTR": self.GetChild("sungma_str_plus"),
			"SHP": self.GetChild("sungma_hp_plus"),
			"SMOVE": self.GetChild("sungma_move_plus"),
			"SIMMUNE": self.GetChild("sungma_immune_plus"),
		}

	if app.ENABLE_DETALII_RESCRISE:
		self.expandBtn = self.GetChild2("ExpandButton")
		self.minBtn = self.GetChild2("MinimizeButton")
		if self.expandBtn:
			self.expandBtn.SetEvent(Callable(self, "__ClickExpandButton"))
		if self.minBtn:
			self.minBtn.SetEvent(Callable(self, "__ClickMinimizeButton"))

	if app.ENABLE_QUEST_RENEWAL:
		self.questPage = self.GetChild("Quest_Page")
		self.questScrollBar = self.GetChild("Quest_ScrollBar")
		if self.questScrollBar:
			self.questScrollBar.SetScrollEvent(Callable(self, "__OnScrollQuest"))
		self.questCategoryList = []
		self.questCategoryRenderPos = []
		for i in range(int(quest.QUEST_CATEGORY_MAX_NUM)):
			var cat = self.GetChild2("Quest_Category_0%d" % i)
			if cat:
				cat.SetEvent(Callable(self, "ToggleCategory"), i)
				self.questCategoryList.append(cat)
			self.questCategoryRenderPos.append(0)

	self.__SetSkillSlotEvent()
	self.__SetEmotionSlot()

# uicharacter.py:630 CharacterWindow.__SetSkillSlotEvent
func __SetSkillSlotEvent():
	for skillPageValue in self.skillPageDict.values():
		if not skillPageValue:
			continue
		skillPageValue.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
		skillPageValue.SetSelectItemSlotEvent(Callable(self, "SelectSkill"))
		skillPageValue.SetSelectEmptySlotEvent(Callable(self, "SelectEmptySlot"))
		skillPageValue.SetUnselectItemSlotEvent(Callable(self, "ClickSkillSlot"))
		skillPageValue.SetUseSlotEvent(Callable(self, "ClickSkillSlot"))
		skillPageValue.SetOverInItemEvent(Callable(self, "OverInItem"))
		skillPageValue.SetOverOutItemEvent(Callable(self, "OverOutItem"))
		skillPageValue.SetPressedSlotButtonEvent(Callable(self, "OnPressedSlotButton"))
		skillPageValue.AppendSlotButton("d:/ymir work/ui/game/windows/btn_plus_up.sub",
			"d:/ymir work/ui/game/windows/btn_plus_over.sub",
			"d:/ymir work/ui/game/windows/btn_plus_down.sub")

# uicharacter.py:644 CharacterWindow.__SetEmotionSlot
func __SetEmotionSlot():
	self.emotionToolTip = uiToolTip.ToolTip.new()
	for slot in [self.soloEmotionSlot, self.dualEmotionSlot]:
		if not slot:
			continue
		slot.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
		slot.SetSelectItemSlotEvent(Callable(self, "__SelectEmotion"))
		slot.SetUnselectItemSlotEvent(Callable(self, "__ClickEmotionSlot"))
		slot.SetUseSlotEvent(Callable(self, "__ClickEmotionSlot"))
		slot.SetOverInItemEvent(Callable(self, "__OverInEmotion"))
		slot.SetOverOutItemEvent(Callable(self, "__OverOutEmotion"))
		slot.AppendSlotButton("d:/ymir work/ui/game/windows/btn_plus_up.sub",
			"d:/ymir work/ui/game/windows/btn_plus_over.sub",
			"d:/ymir work/ui/game/windows/btn_plus_down.sub")

	if emotion.ICON_DICT != null:
		for key in emotion.ICON_DICT:
			var val = emotion.ICON_DICT[key]
			if self.soloEmotionSlot:
				self.soloEmotionSlot.SetEmotionSlot(key, key)
			if self.dualEmotionSlot:
				self.dualEmotionSlot.SetEmotionSlot(key, key)

# uicharacter.py:685 CharacterWindow.__SelectEmotion
func __SelectEmotion(slotIndex: int):
	if not slotIndex in emotion.ICON_DICT:
		return
	if app.IsPressed(app.DIK_LCONTROL):
		player.RequestAddToEmptyLocalQuickSlot(player.SLOT_TYPE_EMOTION, slotIndex)
		return
	mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_EMOTION, slotIndex, slotIndex)

# uicharacter.py:695 CharacterWindow.__ClickEmotionSlot
func __ClickEmotionSlot(slotIndex: int):
	if not emotion.ICON_DICT.has(slotIndex):
		return
	if mouseModule.mouseController.isAttached():
		return
	self.ActEmotion(slotIndex)

# uicharacter.py:731 CharacterWindow.ActEmotion
func ActEmotion(emotionIndex: int):
	self.__ClickEmotionSlot(emotionIndex)
	if emotion.EMOTION_DICT.has(emotionIndex):
		var cmd = emotion.EMOTION_DICT[emotionIndex]["command"]
		net.SendChatPacket(cmd)

# uicharacter.py:766 CharacterWindow.__OverInEmotion
func __OverInEmotion(slotIndex: int):
	if self.emotionToolTip and emotion.EMOTION_DICT.has(slotIndex):
		self.emotionToolTip.ClearToolTip()
		self.emotionToolTip.SetTitle(emotion.EMOTION_DICT[slotIndex]["name"])
		self.emotionToolTip.AlignHorizonalCenter()
		self.emotionToolTip.ShowToolTip()

# uicharacter.py:777 CharacterWindow.__OverOutEmotion
func __OverOutEmotion():
	if self.emotionToolTip:
		self.emotionToolTip.HideToolTip()

# uicharacter.py:781 CharacterWindow.__BindEvent
func __BindEvent():
	for i in range(self.skillGroupButton.size()):
		if self.skillGroupButton[i]:
			self.skillGroupButton[i].SetEvent(Callable(self, "__SelectSkillGroup"), i)

	self.RefreshQuest()
	self.__HideJobToolTip()

	for tabKey in self.tabButtonDict:
		if self.tabButtonDict[tabKey]:
			self.tabButtonDict[tabKey].SetEvent(Callable(self, "__OnClickTabButton"), tabKey)

	for statusKey in self.statusPlusButtonDict:
		if self.statusPlusButtonDict[statusKey]:
			self.statusPlusButtonDict[statusKey].SAFE_SetEvent(Callable(self, "__OnClickStatusPlusButton"), statusKey)
			self.statusPlusButtonDict[statusKey].ShowToolTip = Callable(self, "__OverInStatButton").bind(statusKey)
			self.statusPlusButtonDict[statusKey].HideToolTip = Callable(self, "__OverOutStatButton")

	for statusKey in self.statusMinusButtonDict:
		if self.statusMinusButtonDict[statusKey]:
			self.statusMinusButtonDict[statusKey].SAFE_SetEvent(Callable(self, "__OnClickStatusMinusButton"), statusKey)
			self.statusMinusButtonDict[statusKey].ShowToolTip = Callable(self, "__OverInStatMinusButton").bind(statusKey)
			self.statusMinusButtonDict[statusKey].HideToolTip = Callable(self, "__OverOutStatMinusButton")

	if app.ENABLE_CONQUEROR_LEVEL:
		for key in self.tabLevelInfoButtonDict:
			if self.tabLevelInfoButtonDict[key]:
				self.tabLevelInfoButtonDict[key].SetEvent(Callable(self, "__ChangeLevelInfoButton"), key)
		for statusKey in self.statusConquerorPlusButtonDict:
			if self.statusConquerorPlusButtonDict[statusKey]:
				self.statusConquerorPlusButtonDict[statusKey].SAFE_SetEvent(Callable(self, "__OnClickConquerorStatusPlusButton"), statusKey)
				self.statusConquerorPlusButtonDict[statusKey].ShowToolTip = Callable(self, "__OverInStatButton").bind(statusKey)
				self.statusConquerorPlusButtonDict[statusKey].HideToolTip = Callable(self, "__OverOutStatButton")

	for titleBarValue in self.titleBarDict.values():
		if titleBarValue:
			titleBarValue.SetCloseEvent(Callable(self, "Close"))

# uicharacter.py:834 CharacterWindow.__LoadWindow
func __LoadWindow():
	if self.isLoaded == 1:
		return
	self.isLoaded = 1

	if localeInfo.IsARABIC() or localeInfo.IsVIETNAM() or localeInfo.IsJAPAN():
		self.__LoadScript(str(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH")) + "CharacterWindow.py")
	else:
		self.__LoadScript("UIScript/CharacterWindow.py")

	self.__BindObject()
	self.__BindEvent()

	self.SetState("STATUS")
	if app.ENABLE_CONQUEROR_LEVEL:
		self.__ChangeLevelInfoButton(player.LEVEL_TYPE_BASE)

# uicharacter.py:857 CharacterWindow.Destroy
func Destroy():
	self.ClearDictionary()
	if app.ENABLE_DETALII_RESCRISE and self.chDetailsWnd:
		self.chDetailsWnd.Destroy()
		self.chDetailsWnd = null
	self.__Initialize()

# uicharacter.py:862 CharacterWindow.Close
func Close():
	if self.toolTipSkill:
		self.toolTipSkill.Hide()
	if app.ENABLE_DETALII_RESCRISE:
		if self.chDetailsWnd and self.chDetailsWnd.IsShow():
			self.chDetailsWnd.Hide()
	if app.ENABLE_QUEST_RENEWAL:
		if self.questSlideWndNewKey > 0 and self.questSlideWndNewKey - 1 < self.questSlideWnd.size():
			if self.questSlideWnd[self.questSlideWndNewKey - 1] != null:
				self.questSlideWnd[self.questSlideWndNewKey - 1].CloseSelf()
	self.Hide()

# uicharacter.py:879 CharacterWindow.SetSkillToolTip
func SetSkillToolTip(p_toolTipSkill):
	self.toolTipSkill = p_toolTipSkill

# uicharacter.py:882 CharacterWindow.__OnClickStatusPlusButton
func __OnClickStatusPlusButton(statusKey: String):
	var cmd: String = self.statusPlusCommandDict[statusKey]
	if app.IsPressed(app.DIK_LCONTROL):
		cmd = cmd + "10"
	else:
		cmd = cmd + "1"
	net.SendChatPacket(cmd)

# uicharacter.py:892 CharacterWindow.__OnClickStatusMinusButton
func __OnClickStatusMinusButton(statusKey: String):
	if self.statusMinusCommandDict.has(statusKey):
		net.SendChatPacket(self.statusMinusCommandDict[statusKey])

# uicharacter.py:900 CharacterWindow.__OnClickConquerorStatusPlusButton
func __OnClickConquerorStatusPlusButton(statusKey: String):
	if self.statusConquerorPlusCommandDict.has(statusKey):
		net.SendChatPacket(self.statusConquerorPlusCommandDict[statusKey])

# uicharacter.py:907 CharacterWindow.__OnClickTabButton
func __OnClickTabButton(stateKey: String):
	self.SetState(stateKey)

# uicharacter.py:911 CharacterWindow.__ChangeLevelInfoButton
func __ChangeLevelInfoButton(key: int):
	self.levelType = key
	for tabKey in self.tabLevelInfoButtonDict:
		if key != tabKey and self.tabLevelInfoButtonDict[tabKey]:
			self.tabLevelInfoButtonDict[tabKey].SetUp()
	if self.tabLevelInfoButtonDict.has(key) and self.tabLevelInfoButtonDict[key]:
		self.tabLevelInfoButtonDict[key].Down()
	for tabPage in self.tabLevelInfoPageDict.values():
		if tabPage:
			tabPage.Hide()
	if self.tabLevelInfoPageDict.has(key) and self.tabLevelInfoPageDict[key]:
		self.tabLevelInfoPageDict[key].Show()
	self.RefreshStatus()

# uicharacter.py:928 CharacterWindow.SetState
func SetState(stateKey: String):
	self.state = stateKey
	if app.ENABLE_QUEST_RENEWAL:
		if stateKey != "QUEST":
			if self.questPage:
				self.questPage.Hide()
		else:
			self.__LoadQuestCategory()

	for tabKey in self.tabButtonDict:
		if stateKey != tabKey and self.tabButtonDict[tabKey]:
			self.tabButtonDict[tabKey].SetUp()
	for tabValue in self.tabDict.values():
		if tabValue:
			tabValue.Hide()
	for pageValue in self.pageDict.values():
		if pageValue:
			pageValue.Hide()
	for titleBarValue in self.titleBarDict.values():
		if titleBarValue:
			titleBarValue.Hide()

	if self.titleBarDict.has(stateKey) and self.titleBarDict[stateKey]:
		self.titleBarDict[stateKey].Show()
	if self.tabDict.has(stateKey) and self.tabDict[stateKey]:
		self.tabDict[stateKey].Show()
	if self.pageDict.has(stateKey) and self.pageDict[stateKey]:
		self.pageDict[stateKey].Show()

# uicharacter.py:959 CharacterWindow.GetState
func GetState() -> String:
	return self.state

# uicharacter.py:963 CharacterWindow.OnRunMouseWheel
func OnRunMouseWheel(nLen: int):
	if app.ENABLE_QUEST_RENEWAL and self.state == "QUEST" and self.questScrollBar and self.questScrollBar.IsShow():
		if nLen > 0:
			self.questScrollBar.OnUp()
		else:
			self.questScrollBar.OnDown()

# uicharacter.py:980 CharacterWindow.__GetTotalAtkText
func __GetTotalAtkText() -> String:
	var minAtk: int = int(player.GetStatus(player.ATT_MIN))
	var maxAtk: int = int(player.GetStatus(player.ATT_MAX))
	var atkBonus: int = int(player.GetStatus(player.ATT_BONUS))
	var attackerBonus: int = int(player.GetStatus(player.ATTACKER_BONUS))
	if minAtk == maxAtk:
		return "%d" % (minAtk + atkBonus + attackerBonus)
	else:
		return "%d-%d" % [minAtk + atkBonus + attackerBonus, maxAtk + atkBonus + attackerBonus]

# uicharacter.py:991 CharacterWindow.__GetTotalMagAtkText
func __GetTotalMagAtkText() -> String:
	var minMagAtk: int = int(player.GetStatus(player.MAG_ATT)) + int(player.GetStatus(player.MIN_MAGIC_WEP))
	var maxMagAtk: int = int(player.GetStatus(player.MAG_ATT)) + int(player.GetStatus(player.MAX_MAGIC_WEP))
	if minMagAtk == maxMagAtk:
		return "%d" % minMagAtk
	else:
		return "%d-%d" % [minMagAtk, maxMagAtk]

# uicharacter.py:1000 CharacterWindow.__GetTotalDefText
func __GetTotalDefText() -> String:
	var defValue: int = int(player.GetStatus(player.DEF_GRADE))
	if constInfo.ADD_DEF_BONUS_ENABLE:
		defValue += int(player.GetStatus(player.DEF_BONUS))
	return "%d" % defValue

# uicharacter.py:1009 CharacterWindow.RefreshStatus
func RefreshStatus():
	if self.isLoaded == 0:
		return

	var setText = func(childName: String, text: String):
		var c = self.GetChild(childName)
		if c:
			c.SetText(text)

	setText.call("Level_Value", str(player.GetStatus(player.LEVEL)))
	setText.call("Exp_Value", str(uiCharacter.unsigned32(int(player.GetEXP()))))
	setText.call("RestExp_Value", str(uiCharacter.unsigned32(int(player.GetStatus(player.NEXT_EXP))) - uiCharacter.unsigned32(int(player.GetStatus(player.EXP)))))
	setText.call("HP_Value", str(player.GetStatus(player.HP)) + "/" + str(player.GetStatus(player.MAX_HP)))
	setText.call("SP_Value", str(player.GetStatus(player.SP)) + "/" + str(player.GetStatus(player.MAX_SP)))

	setText.call("STR_Value", str(player.GetStatus(player.ST)))
	setText.call("DEX_Value", str(player.GetStatus(player.DX)))
	setText.call("HTH_Value", str(player.GetStatus(player.HT)))
	setText.call("INT_Value", str(player.GetStatus(player.IQ)))

	setText.call("ATT_Value", self.__GetTotalAtkText())
	setText.call("DEF_Value", self.__GetTotalDefText())

	setText.call("MATT_Value", self.__GetTotalMagAtkText())
	setText.call("MDEF_Value", str(player.GetStatus(player.MAG_DEF)))
	setText.call("ASPD_Value", str(player.GetStatus(player.ATT_SPEED)))
	setText.call("MSPD_Value", str(player.GetStatus(player.MOVING_SPEED)))
	setText.call("CSPD_Value", str(player.GetStatus(player.CASTING_SPEED)))
	setText.call("ER_Value", str(player.GetStatus(player.EVADE_RATE)))

	if app.ENABLE_CONQUEROR_LEVEL:
		# Disabled in Reference client (ENABLE_CONQUEROR_LEVEL == 0); SUNGMA_* constants not exported.
		pass

	self.__RefreshStatusPlusButtonList()
	self.__RefreshStatusMinusButtonList()
	self.RefreshAlignment()

	if self.refreshToolTip:
		self.refreshToolTip.call()
	if app.ENABLE_DETALII_RESCRISE and self.chDetailsWnd and self.chDetailsWnd.IsShow():
		self.chDetailsWnd.RefreshLabel()

# uicharacter.py:1078 CharacterWindow.__RefreshStatusPlusButtonList
func __RefreshStatusPlusButtonList():
	if self.isLoaded == 0:
		return
	var statusPlusPoint: int = int(player.GetStatus(player.STAT))
	if statusPlusPoint > 0:
		if self.statusPlusValue:
			self.statusPlusValue.SetText(str(statusPlusPoint))
		self.ShowStatusPlusButtonList()
	else:
		if self.statusPlusValue:
			self.statusPlusValue.SetText(str(0))
		self.HideStatusPlusButtonList()

# uicharacter.py:1110 CharacterWindow.__RefreshStatusMinusButtonList
func __RefreshStatusMinusButtonList():
	if self.isLoaded == 0:
		return
	var statusMinusPoint: int = self.__GetStatMinusPoint()
	if statusMinusPoint > 0:
		self.__ShowStatusMinusButtonList()
	else:
		self.__HideStatusMinusButtonList()

# uicharacter.py:1121 CharacterWindow.RefreshGuild
func RefreshGuild():
	if self.isLoaded == 0:
		return
	var guildName = player.GetGuildName()
	if self.guildNameValue:
		if guildName:
			self.guildNameValue.SetText(str(guildName))
		else:
			self.guildNameValue.SetText(str(localeInfo.Get("GUILD_NAME_NONE")))

# uicharacter.py:1169 CharacterWindow.RefreshAlignment
func RefreshAlignment():
	var pointPair = player.GetAlignmentData()
	var point: int = int(pointPair[0])
	var grade: int = int(pointPair[1])
	var colorList = colorInfo.TITLE_RGB_GOOD_4
	if self.toolTipAlignment:
		self.toolTipAlignment.ClearToolTip()
		self.toolTipAlignment.AutoAppendTextLine(str(localeInfo.Get("TITLE_NAME_LIST")[grade]) + " (" + str(point) + ")")
		self.toolTipAlignment.AlignHorizonalCenter()

# uicharacter.py:1213 CharacterWindow.__ShowStatusMinusButtonList
func __ShowStatusMinusButtonList():
	for btn in self.statusMinusButtonDict.values():
		if btn:
			btn.Show()

# uicharacter.py:1217 CharacterWindow.__HideStatusMinusButtonList
func __HideStatusMinusButtonList():
	for btn in self.statusMinusButtonDict.values():
		if btn:
			btn.Hide()

# uicharacter.py:1221 CharacterWindow.ShowStatusPlusButtonList
func ShowStatusPlusButtonList():
	for btn in self.statusPlusButtonDict.values():
		if btn:
			btn.Show()

# uicharacter.py:1225 CharacterWindow.HideStatusPlusButtonList
func HideStatusPlusButtonList():
	for btn in self.statusPlusButtonDict.values():
		if btn:
			btn.Hide()

# uicharacter.py:1238 CharacterWindow.SelectSkill
func SelectSkill(skillSlotIndex: int):
	var mouseController = mouseModule.mouseController

	if not mouseController.isAttached():
		var srcSlotIndex: int = self.__RealSkillSlotToSourceSlot(skillSlotIndex)
		var selectedSkillIndex: int = int(player.GetSkillIndex(srcSlotIndex))

		if skill.CanUseSkill(selectedSkillIndex):
			if app.IsPressed(app.DIK_LCONTROL):
				player.RequestAddToEmptyLocalQuickSlot(player.SLOT_TYPE_SKILL, srcSlotIndex)
				return
			mouseController.AttachObject(self, player.SLOT_TYPE_SKILL, srcSlotIndex, selectedSkillIndex)
	else:
		mouseController.DeattachObject()

# uicharacter.py:1260 CharacterWindow.SelectEmptySlot
func SelectEmptySlot(_SlotIndex: int):
	mouseModule.mouseController.DeattachObject()

# uicharacter.py:1296 CharacterWindow.OverInItem
func OverInItem(slotNumber: int):
	if mouseModule.mouseController.isAttached():
		return
	if not self.toolTipSkill:
		return

	var srcSlotIndex: int = self.__RealSkillSlotToSourceSlot(slotNumber)
	var skillIndex: int = int(player.GetSkillIndex(srcSlotIndex))
	var skillLevel: int = int(player.GetSkillLevel(srcSlotIndex))
	var skillGrade: int = int(player.GetSkillGrade(srcSlotIndex))

	self.toolTipSkill.SetSkillNew(srcSlotIndex, skillIndex, skillGrade, skillLevel)

# uicharacter.py:1324 CharacterWindow.OverOutItem
func OverOutItem():
	if self.toolTipSkill:
		self.toolTipSkill.HideToolTip()

# uicharacter.py:1329 CharacterWindow.__SelectQuest
func __SelectQuest(slotIndex: int):
	var questIndex = quest.GetQuestIndex(slotIndex)
	if not str(questIndex).begins_with("select"):
		event.QuestButtonClick(-2147483648 + questIndex)

# uicharacter.py:1341 CharacterWindow.RefreshQuest
func RefreshQuest():
	if self.isLoaded == 0:
		return
	if app.ENABLE_QUEST_RENEWAL:
		self.RefreshQuestCategory()

# uicharacter.py:1393 CharacterWindow.__UpdateQuestClock
func __UpdateQuestClock():
	pass

# uicharacter.py:1447 CharacterWindow.__GetStatMinusPoint
func __GetStatMinusPoint() -> int:
	var POINT_STAT_RESET_COUNT: int = 112
	return int(player.GetStatus(POINT_STAT_RESET_COUNT))

# uicharacter.py:1451 CharacterWindow.__OverInStatMinusButton
func __OverInStatMinusButton(stat: String):
	self.__ShowStatToolTip(self.STAT_MINUS_DESCRIPTION, stat)
	self.refreshToolTip = Callable(self, "__OverInStatMinusButton").bind(stat)

# uicharacter.py:1459 CharacterWindow.__OverOutStatMinusButton
func __OverOutStatMinusButton():
	self.__HideStatToolTip()
	self.refreshToolTip = null

# uicharacter.py:1463 CharacterWindow.__OverInStatButton
func __OverInStatButton(stat: String):
	if self.STAT_DESCRIPTION.has(stat):
		self.__ShowStatToolTip(str(self.STAT_DESCRIPTION[stat]))
	self.refreshToolTip = Callable(self, "__OverInStatButton").bind(stat)

# uicharacter.py:1469 CharacterWindow.__OverOutStatButton
func __OverOutStatButton():
	self.__HideStatToolTip()
	self.refreshToolTip = null

# uicharacter.py:1472 CharacterWindow.__ShowStatToolTip
func __ShowStatToolTip(statDesc: String, _statDesc2 = false, _arg2 = false):
	if self.toolTip:
		self.toolTip.ClearToolTip()
		self.toolTip.AppendTextLine(statDesc)
		self.toolTip.Show()

# uicharacter.py:1481 CharacterWindow.__HideStatToolTip
func __HideStatToolTip():
	if self.toolTip:
		self.toolTip.Hide()

# uicharacter.py:1483 CharacterWindow.__OverInImageFunc
func __OverInImageFunc(image: String):
	if self.IMAGE_DESCRIPTION.has(image):
		self.__ShowImageToolTip(self.IMAGE_DESCRIPTION[image])

# uicharacter.py:1489 CharacterWindow.__OverInNewButtonsFunc
func __OverInNewButtonsFunc(image: String):
	if self.NEWBUTTONS_DESC.has(image):
		self.__ShowImageToolTip(self.NEWBUTTONS_DESC[image])

# uicharacter.py:1495 CharacterWindow.__OverInTabFunc
func __OverInTabFunc(image: String):
	if self.TAB_DESC.has(image):
		self.__ShowImageToolTip(self.TAB_DESC[image])

# uicharacter.py:1501 CharacterWindow.__OverOutImageFunc
func __OverOutImageFunc():
	self.__HideImageToolTip()

# uicharacter.py:1504 CharacterWindow.__ShowImageToolTip
func __ShowImageToolTip(imageDesc: String):
	if self.toolTip:
		self.toolTip.ClearToolTip()
		self.toolTip.AppendTextLine(imageDesc)
		self.toolTip.Show()

# uicharacter.py:1510 CharacterWindow.__HideImageToolTip
func __HideImageToolTip():
	if self.toolTip:
		self.toolTip.Hide()

# uicharacter.py:1512 CharacterWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true

# uicharacter.py:1520 CharacterWindow.OnUpdate
func OnUpdate():
	self.__UpdateQuestClock()

# uicharacter.py:1524 CharacterWindow.__RefreshSkillPage
func __RefreshSkillPage(pageName: String, slotCount: int):
	var globalSlotNumber: int = 0
	var skillPage = self.skillPageDict.get(pageName)
	if not skillPage:
		return

	var startSlotIndex: int = int(skillPage.GetStartIndex())
	if "ACTIVE" == pageName:
		if self.PAGE_HORSE == self.curSelectedSkillGroup:
			startSlotIndex += self.ACTIVE_PAGE_SLOT_COUNT

	for i in range(slotCount):
		var slotIndex: int = i + startSlotIndex
		var skillIndex: int = int(player.GetSkillIndex(slotIndex))
		for j in range(int(skill.SKILL_GRADE_COUNT)):
			skillPage.ClearSlot(self.__GetRealSkillSlot(j, i))

		if 0 == skillIndex:
			continue

		var skillGrade: int = int(player.GetSkillGrade(slotIndex))
		var skillLevel: int = int(player.GetSkillLevel(slotIndex))
		if skillIndex == 0:
			continue

		if "SUPPORT" == pageName:
			if uiCharacter.BLOCK_SUPPORT_SKILL_LIST.has(skillIndex):
				continue
			if uiCharacter.SHOW_LIMIT_SUPPORT_SKILL_LIST.size() > 0 and not uiCharacter.SHOW_LIMIT_SUPPORT_SKILL_LIST.has(skillIndex):
				continue

		var realSlotIndex: int = slotIndex
		if "ACTIVE" == pageName:
			realSlotIndex = self.__GetRealSkillSlot(skillGrade, i)
		elif "HORSE" == pageName:
			realSlotIndex = self.__GetETCSkillRealSlotIndex(slotIndex)

		skillPage.SetSkillSlotNew(realSlotIndex, skillIndex, skillGrade, skillLevel)
		skillPage.SetSlotCountNew(realSlotIndex, skillGrade, skillLevel)

		if player.IsSkillCoolTime(slotIndex):
			var coolPair = player.GetSkillCoolTime(slotIndex)
			skillPage.SetSlotCoolTime(realSlotIndex, coolPair[0], coolPair[1])

		if player.IsSkillActive(slotIndex):
			skillPage.ActivateSlot(realSlotIndex)

	skillPage.RefreshSlot()

# uicharacter.py:1594 CharacterWindow.RefreshSkill
func RefreshSkill():
	if self.isLoaded == 0:
		return
	if self.__IsChangedHorseRidingSkillLevel():
		self.RefreshCharacter()
		return
	self.__RefreshSkillPage("ACTIVE", self.ACTIVE_PAGE_SLOT_COUNT)
	self.__RefreshSkillPage("SUPPORT", self.SUPPORT_PAGE_SLOT_COUNT)
	self.RefreshSkillPlusButtonList()

# uicharacter.py:1613 CharacterWindow.CanShowPlusButton
func CanShowPlusButton(skillIndex: int, skillLevel: int, _curStatPoint: int) -> bool:
	if 0 == skillIndex:
		return false
	if not skill.CanLevelUpSkill(skillIndex, skillLevel):
		return false
	return true

# uicharacter.py:1625 CharacterWindow.__RefreshSkillPlusButton
func __RefreshSkillPlusButton(pageName: String):
	if uiCharacter.HIDE_SUPPORT_SKILL_POINT and "SUPPORT" == pageName:
		return
	var slotWindow = self.skillPageDict.get(pageName)
	if not slotWindow:
		return
	slotWindow.HideAllSlotButton()

	var slotStatType: int = int(self.skillPageStatDict.get(pageName, 0))
	if 0 == slotStatType:
		return

	var statPoint: int = int(player.GetStatus(slotStatType))
	var startSlotIndex: int = int(slotWindow.GetStartIndex())
	if "HORSE" == pageName:
		startSlotIndex += self.ACTIVE_PAGE_SLOT_COUNT

	if statPoint > 0:
		for i in range(self.PAGE_SLOT_COUNT):
			var slotIndex: int = i + startSlotIndex
			var skillIndex: int = int(player.GetSkillIndex(slotIndex))
			var skillGrade: int = int(player.GetSkillGrade(slotIndex))
			var skillLevel: int = int(player.GetSkillLevel(slotIndex))

			if skillIndex == 0:
				continue
			if skillGrade != 0:
				continue

			if pageName == "HORSE":
				if int(player.GetStatus(player.LEVEL)) >= int(skill.GetSkillLevelLimit(skillIndex)):
					if skillLevel < 20:
						slotWindow.ShowSlotButton(self.__GetETCSkillRealSlotIndex(slotIndex))
			else:
				if "SUPPORT" == pageName:
					if uiCharacter.SHOW_LIMIT_SUPPORT_SKILL_LIST.is_empty() or uiCharacter.SHOW_LIMIT_SUPPORT_SKILL_LIST.has(skillIndex):
						if self.CanShowPlusButton(skillIndex, skillLevel, statPoint):
							slotWindow.ShowSlotButton(slotIndex)
				else:
					if self.CanShowPlusButton(skillIndex, skillLevel, statPoint):
						slotWindow.ShowSlotButton(slotIndex)

# uicharacter.py:1669 CharacterWindow.RefreshSkillPlusButtonList
func RefreshSkillPlusButtonList():
	if self.isLoaded == 0:
		return
	self.RefreshSkillPlusPointLabel()
	if not self.__CanUseSkillNow():
		return
	if self.PAGE_HORSE == self.curSelectedSkillGroup:
		self.__RefreshSkillPlusButton("HORSE")
	else:
		self.__RefreshSkillPlusButton("ACTIVE")
	self.__RefreshSkillPlusButton("SUPPORT")

# uicharacter.py:1691 CharacterWindow.RefreshSkillPlusPointLabel
func RefreshSkillPlusPointLabel():
	if self.isLoaded == 0:
		return
	var activeStatPoint: int
	if self.PAGE_HORSE == self.curSelectedSkillGroup:
		activeStatPoint = int(player.GetStatus(player.SKILL_HORSE))
	else:
		activeStatPoint = int(player.GetStatus(player.SKILL_ACTIVE))
	if self.activeSkillPointValue:
		self.activeSkillPointValue.SetText(str(activeStatPoint))

	var supportStatPoint: int = maxi(0, int(player.GetStatus(player.SKILL_SUPPORT)))
	if self.supportSkillPointValue:
		self.supportSkillPointValue.SetText(str(supportStatPoint))

# uicharacter.py:1707 CharacterWindow.OnPressedSlotButton
func OnPressedSlotButton(slotNumber: int):
	var srcSlotIndex: int = self.__RealSkillSlotToSourceSlot(slotNumber)
	var skillIndex: int = int(player.GetSkillIndex(srcSlotIndex))
	net.SendChatPacket("/skillup " + str(skillIndex))

# uicharacter.py:1717 CharacterWindow.ClickSkillSlot
func ClickSkillSlot(slotIndex: int):
	var srcSlotIndex: int = self.__RealSkillSlotToSourceSlot(slotIndex)
	var skillIndex: int = int(player.GetSkillIndex(srcSlotIndex))
	var skillType = skill.GetSkillType(skillIndex)

	if not self.__CanUseSkillNow():
		if UiUtil.eq(skill.SKILL_TYPE_ACTIVE, skillType):
			return

	for slotWindow in self.skillPageDict.values():
		if slotWindow and slotWindow.HasSlot(slotIndex):
			if skill.CanUseSkill(skillIndex):
				player.ClickSkillSlot(srcSlotIndex)
				return

	mouseModule.mouseController.DeattachObject()

# uicharacter.py:1737 CharacterWindow.OnUseSkill
func OnUseSkill(slotIndex: int, coolTime: float):
	var skillIndex: int = int(player.GetSkillIndex(slotIndex))
	var skillType = skill.GetSkillType(skillIndex)
	var targetSlot: int = slotIndex
	if UiUtil.eq(skill.SKILL_TYPE_ACTIVE, skillType):
		var skillGrade: int = int(player.GetSkillGrade(slotIndex))
		targetSlot = self.__GetRealSkillSlot(skillGrade, slotIndex)
	for slotWindow in self.skillPageDict.values():
		if slotWindow and slotWindow.HasSlot(targetSlot):
			slotWindow.SetSlotCoolTime(targetSlot, coolTime)
			return

# uicharacter.py:1755 CharacterWindow.OnActivateSkill
func OnActivateSkill(slotIndex: int):
	var skillGrade: int = int(player.GetSkillGrade(slotIndex))
	var realSlot: int = self.__GetRealSkillSlot(skillGrade, slotIndex)
	for slotWindow in self.skillPageDict.values():
		if slotWindow and slotWindow.HasSlot(realSlot):
			slotWindow.ActivateSlot(realSlot)
			return

# uicharacter.py:1767 CharacterWindow.OnDeactivateSkill
func OnDeactivateSkill(slotIndex: int):
	var skillGrade: int = int(player.GetSkillGrade(slotIndex))
	var realSlot: int = self.__GetRealSkillSlot(skillGrade, slotIndex)
	for slotWindow in self.skillPageDict.values():
		if slotWindow and slotWindow.HasSlot(realSlot):
			slotWindow.DeactivateSlot(realSlot)
			return

# uicharacter.py:1779 CharacterWindow.__ShowJobToolTip
func __ShowJobToolTip():
	if self.toolTipJob:
		self.toolTipJob.ShowToolTip()

# uicharacter.py:1782 CharacterWindow.__HideJobToolTip
func __HideJobToolTip():
	if self.toolTipJob:
		self.toolTipJob.HideToolTip()

# uicharacter.py:1785 CharacterWindow.__SetJobText
func __SetJobText(mainJob: int, subJob: int):
	if int(player.GetStatus(player.LEVEL)) < 5:
		subJob = 0
	if self.toolTipJob and self.SKILL_GROUP_NAME_DICT.has(mainJob):
		var subDict = self.SKILL_GROUP_NAME_DICT[mainJob]
		if subDict.has(subJob):
			self.toolTipJob.ClearToolTip()
			self.toolTipJob.AutoAppendTextLine(str(subDict[subJob]))
			self.toolTipJob.AlignHorizonalCenter()

# uicharacter.py:1807 CharacterWindow.__ShowGuildToolTip
func __ShowGuildToolTip():
	if self.toolTipGuild:
		self.toolTipGuild.ShowToolTip()

# uicharacter.py:1810 CharacterWindow.__HideGuildToolTip
func __HideGuildToolTip():
	if self.toolTipGuild:
		self.toolTipGuild.HideToolTip()

# uicharacter.py:1813 CharacterWindow.__ShowAlignmentToolTip
func __ShowAlignmentToolTip():
	if self.toolTipAlignment:
		self.toolTipAlignment.ShowToolTip()

# uicharacter.py:1816 CharacterWindow.__HideAlignmentToolTip
func __HideAlignmentToolTip():
	if self.toolTipAlignment:
		self.toolTipAlignment.HideToolTip()

# uicharacter.py:1819 CharacterWindow.RefreshCharacter
func RefreshCharacter():
	if self.isLoaded == 0:
		return
	var charName = player.GetName()
	if self.characterNameValue:
		self.characterNameValue.SetText(str(charName))

	var race: int = int(net.GetMainActorRace())
	var group: int = int(net.GetMainActorSkillGroup())
	var empire: int = int(net.GetMainActorEmpire())

	var job: int = int(chr.RaceToJob(race))
	self.__SetJobText(job, group)

	if self.faceImage and uiCharacter.FACE_IMAGE_DICT.has(race):
		self.faceImage.LoadImage(uiCharacter.FACE_IMAGE_DICT[race])

	self.__SetSkillGroupName(race, group)
	self.__SetSkillSlotData(race, group, empire)
	self.RefreshGuild()
	self.RefreshStatus()
	self.RefreshSkill()

# uicharacter.py:1881 CharacterWindow.__SetSkillGroupName
func __SetSkillGroupName(race: int, group: int):
	var job: int = int(chr.RaceToJob(race))
	if not self.SKILL_GROUP_NAME_DICT.has(job):
		return
	var nameList = self.SKILL_GROUP_NAME_DICT[job]
	if 0 == group:
		if self.skillGroupButton.size() >= 2:
			if self.skillGroupButton[0]:
				self.skillGroupButton[0].SetText(str(nameList[1]))
				self.skillGroupButton[0].Show()
			if self.skillGroupButton[1]:
				self.skillGroupButton[1].SetText(str(nameList[2]))
				self.skillGroupButton[1].Show()
		if self.activeSkillGroupName:
			self.activeSkillGroupName.Hide()
	else:
		if self.__CanUseHorseSkill():
			if self.activeSkillGroupName:
				self.activeSkillGroupName.Hide()
			if self.skillGroupButton.size() >= 2:
				if self.skillGroupButton[0]:
					self.skillGroupButton[0].SetText(str(nameList[group]))
					self.skillGroupButton[0].Show()
				if self.skillGroupButton[1]:
					self.skillGroupButton[1].SetText(str(localeInfo.Get("SKILL_GROUP_HORSE")))
					self.skillGroupButton[1].Show()
		else:
			if self.activeSkillGroupName:
				self.activeSkillGroupName.SetText(str(nameList[group]))
				self.activeSkillGroupName.Show()
			for btn in self.skillGroupButton:
				if btn:
					btn.Hide()

# uicharacter.py:1913 CharacterWindow.__SetSkillSlotData
func __SetSkillSlotData(race: int, group: int, empire: int = 0):
	playerSettingModule.RegisterSkill(race, group, empire)
	self.__SetSkillSlotEvent()
	self.RefreshSkill()

# uicharacter.py:1925 CharacterWindow.__SelectSkillGroup
func __SelectSkillGroup(index: int):
	for btn in self.skillGroupButton:
		if btn:
			btn.SetUp()
	if index < self.skillGroupButton.size() and self.skillGroupButton[index]:
		self.skillGroupButton[index].Down()

	if self.__CanUseHorseSkill():
		if 0 == index:
			index = int(net.GetMainActorSkillGroup()) - 1
		elif 1 == index:
			index = self.PAGE_HORSE

	self.curSelectedSkillGroup = index
	self.__SetSkillSlotData(int(net.GetMainActorRace()), index + 1, int(net.GetMainActorEmpire()))

# uicharacter.py:1939 CharacterWindow.__CanUseSkillNow
func __CanUseSkillNow() -> bool:
	if 0 == int(net.GetMainActorSkillGroup()):
		return false
	return true

# uicharacter.py:1945 CharacterWindow.__CanUseHorseSkill
func __CanUseHorseSkill() -> bool:
	var slotIndex = player.GetSkillSlotIndex(player.SKILL_INDEX_RIDING)
	if not slotIndex:
		return false
	var grade: int = int(player.GetSkillGrade(slotIndex))
	var level: int = int(player.GetSkillLevel(slotIndex))
	if level < 0:
		level *= -1
	if grade >= 1 and level >= 1:
		return true
	return false

# uicharacter.py:1961 CharacterWindow.__IsChangedHorseRidingSkillLevel
func __IsChangedHorseRidingSkillLevel() -> bool:
	var ret: bool = false
	if -1 == self.canUseHorseSkill:
		self.canUseHorseSkill = 1 if self.__CanUseHorseSkill() else 0
	var canUse: int = 1 if self.__CanUseHorseSkill() else 0
	if self.canUseHorseSkill != canUse:
		ret = true
	self.canUseHorseSkill = canUse
	return ret

# uicharacter.py:1973 CharacterWindow.__GetRealSkillSlot
func __GetRealSkillSlot(skillGrade: int, skillSlot: int) -> int:
	return skillSlot + mini(int(skill.SKILL_GRADE_COUNT) - 1, skillGrade) * int(skill.SKILL_GRADE_STEP_COUNT)

# uicharacter.py:1976 CharacterWindow.__GetETCSkillRealSlotIndex
func __GetETCSkillRealSlotIndex(skillSlot: int) -> int:
	if skillSlot > 100:
		return skillSlot
	return skillSlot % 100

# uicharacter.py:1981 CharacterWindow.__RealSkillSlotToSourceSlot
func __RealSkillSlotToSourceSlot(realSkillSlot: int) -> int:
	if realSkillSlot > 100:
		return realSkillSlot
	if self.PAGE_HORSE == self.curSelectedSkillGroup:
		return realSkillSlot + self.ACTIVE_PAGE_SLOT_COUNT
	return realSkillSlot % int(skill.SKILL_GRADE_STEP_COUNT)

# uicharacter.py:1988 CharacterWindow.__GetSkillGradeFromSlot
func __GetSkillGradeFromSlot(skillSlot: int) -> int:
	return int(UiUtil.div(skillSlot, int(skill.SKILL_GRADE_STEP_COUNT)))

# uicharacter.py:1991 CharacterWindow.SelectSkillGroup
func SelectSkillGroup(index: int):
	self.__SelectSkillGroup(index)

# uicharacter.py:1994 CharacterWindow.OnQuestScroll
func OnQuestScroll():
	pass

# uicharacter.py:2004 CharacterWindow.__OnScrollQuest (ENABLE_QUEST_RENEWAL)
func __OnScrollQuest():
	if self.state != "QUEST":
		return
	var curPos: float = float(self.questScrollBar.GetPos())
	if absf(curPos - self.questLastScrollPosition) >= 0.001:
		self.RerenderQuestPage()
		self.questLastScrollPosition = curPos

# uicharacter.py:2013 CharacterWindow.ResetQuestScroll
func ResetQuestScroll():
	if self.questScrollBar:
		self.questScrollBar.Hide()
		if float(self.questScrollBar.GetPos()) != 0.0:
			self.questScrollBar.SetPos(0.0)

# uicharacter.py:2019 CharacterWindow.RerenderQuestPage
func RerenderQuestPage():
	var overflowingY: float = self.displayY - self.MAX_QUEST_PAGE_HEIGHT
	if overflowingY < 0.0:
		overflowingY = 0.0
	self.baseCutY = ceilf(overflowingY * float(self.questScrollBar.GetPos())) if self.questScrollBar else 0.0
	self.displayY = 0.0
	self.RearrangeQuestCategories(range(int(quest.QUEST_CATEGORY_MAX_NUM)))
	self.RefreshQuestCategory()
	if overflowingY > 0.0:
		if self.questOpenedCategories.is_empty():
			self.ResetQuestScroll()
		elif self.questScrollBar:
			self.questScrollBar.Show()
	else:
		self.ResetQuestScroll()

# uicharacter.py:2037 CharacterWindow.__LoadQuestCategory
func __LoadQuestCategory():
	if self.questPage:
		self.questPage.Show()
	if self.isLoaded == 0:
		return
	for i in range(self.questCategoryList.size()):
		var category = self.questCategoryList[i]
		var categoryName = category.GetProperty("name")
		if not categoryName:
			category.SetProperty("name", category.GetText())
			categoryName = category.GetText()
		var questCount: int = self.GetQuestCountInCategory(i)
		category.SetTextAlignLeft(str(categoryName) + " (" + str(questCount) + ")")
		category.SetTextColor(self.GetQuestCategoryColor(i))
		category.Show()
	self.RefreshQuestCategory()
	if not self.isQuestCategoryLoad:
		if self.questScrollBar:
			self.questScrollBar.Hide()
	else:
		self.RerenderQuestPage()
	self.isQuestCategoryLoad = true

# uicharacter.py:2065 CharacterWindow.GetQuestCategoryColor
func GetQuestCategoryColor(_category: int) -> int:
	return int(self.questColorList["default_title"])

# uicharacter.py:2080 CharacterWindow.IsQuestCategoryOpen
func IsQuestCategoryOpen(category: int) -> bool:
	return self.questOpenedCategories.has(category)

# uicharacter.py:2083 CharacterWindow.ToggleCategory
func ToggleCategory(category: int):
	if self.IsQuestCategoryOpen(category):
		self.CloseQuestCategory(category)
	else:
		self.OpenQuestCategory(category)

# uicharacter.py:2089 CharacterWindow.RearrangeQuestCategories
func RearrangeQuestCategories(categoryRange):
	for i in categoryRange:
		if i >= self.questCategoryList.size():
			continue
		if (self.displayY - self.baseCutY) >= 0.0 and (self.displayY - self.baseCutY) < self.MAX_QUEST_PAGE_HEIGHT - 20.0:
			self.questCategoryList[i].SetPosition(13, int(self.displayY - self.baseCutY) + 10)
			self.questCategoryList[i].Show()
		else:
			self.questCategoryList[i].Hide()
		self.displayY += 20.0
		if i < self.questCategoryRenderPos.size():
			self.questCategoryRenderPos[i] = self.displayY

# uicharacter.py:2101 CharacterWindow.CloseQuestCategory
func CloseQuestCategory(category: int):
	if self.questOpenedCategories.has(category):
		self.questOpenedCategories.erase(category)
	for currentSlot in self.questSlotList:
		if currentSlot.GetProperty("category") == category:
			currentSlot.Hide()
			self.displayY -= float(currentSlot.GetHeight())
	self.RerenderQuestPage()

# uicharacter.py:2114 CharacterWindow.OpenQuestCategory
func OpenQuestCategory(category: int):
	if self.GetQuestCountInCategory(category) == 0:
		return
	while self.questOpenedCategories.size() >= self.questMaxOpenedCategories:
		var opened = self.questOpenedCategories.pop_back()
		self.CloseQuestCategory(opened)
	self.questOpenedCategories.append(category)
	self.RerenderQuestPage()

# uicharacter.py:2130 CharacterWindow.GetQuestCountInCategory
func GetQuestCountInCategory(category: int) -> int:
	var count := 0
	for i in range(quest.GetQuestCount()):
		var data = quest.GetQuestData(i)
		if data != null and data.size() > 2 and int(data[2]) == category:
			count += 1
	return count

# uicharacter.py:2140 CharacterWindow.RefreshQuestCategory
func RefreshQuestCategory():
	pass

# CharacterDetailsUI helpers (app.ENABLE_DETALII_RESCRISE)
func __InitCharacterDetailsUIButton():
	if not self.chDetailsWnd:
		self.chDetailsWnd = uiCharacterDetails.CharacterDetailsUI.new(self)
		self.chDetailsWnd.Hide()
	if self.expandBtn and self.minBtn:
		if self.isOpenedDetailsWnd:
			self.expandBtn.Hide()
			self.minBtn.Show()
		else:
			self.expandBtn.Show()
			self.minBtn.Hide()

func __ClickExpandButton():
	if not self.chDetailsWnd:
		self.__InitCharacterDetailsUIButton()
	if self.chDetailsWnd:
		var pos = self.GetGlobalPosition()
		self.chDetailsWnd.AdjustPosition(pos[0], pos[1])
		self.chDetailsWnd.Show()
	self.isOpenedDetailsWnd = true
	if self.expandBtn:
		self.expandBtn.Hide()
	if self.minBtn:
		self.minBtn.Show()

func __ClickMinimizeButton():
	if self.chDetailsWnd:
		self.chDetailsWnd.Close()
	self.isOpenedDetailsWnd = false
	if self.expandBtn:
		self.expandBtn.Show()
	if self.minBtn:
		self.minBtn.Hide()

func OnMoveWindow(x: int, y: int):
	if app.ENABLE_DETALII_RESCRISE and self.chDetailsWnd:
		self.chDetailsWnd.AdjustPosition(x, y)

func OnTop():
	if app.ENABLE_DETALII_RESCRISE and self.chDetailsWnd and self.chDetailsWnd.IsShow():
		self.chDetailsWnd.SetTop()
