# Port of `client/root/uicharacterdetails.py` class `CharacterDetailsUI` (line 9).
extends "res://ui/ui/script_window.gd"


var uiCharacterStatus = null
var toolTip = null
var Width: int = 250
var scrollBar = null
var UI_MAX_COUNT: int = 13
var UI_MAX_VIEW_COUNT: int = 6
var INFO_TEXT: int = 0
var INFO_TOOLTIP: int = 1
var INFO_VALUE: int = 2
var CATEGORY_STARTLINE: int = -1
var CATEGORY_ENDLINE: int = -2
var labelList: Array = []
var labelValueList: Array = []
var labelTextList: Array = []
var horizonBarList: Array = []
var horizonBarNameList: Array = []
var InfoList: Array = []
var Diff: int = 0
var ScollPos: int = 0
var LabelLineCount: int = 0
var StartAndEndLine: int = 0

# uicharacterdetails.py:10 CharacterDetailsUI.__init__
func _init(parent):
	self.uiCharacterStatus = parent
	super._init()
	self.toolTip = uiToolTip.ToolTip.new()
	self.__LoadScript()

# uicharacterdetails.py:17 CharacterDetailsUI.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uicharacterdetails.py:22 CharacterDetailsUI.__LoadScript
func __LoadScript():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/CharacterDetailsWindow.py")

	self.Width = 253 - 3
	self.GetChild("TitleBar").CloseButtonHide()
	self.scrollBar = self.GetChild("ScrollBar")
	self.scrollBar.SetScrollEvent(Callable(self, "OnScroll"))

	self.UI_MAX_COUNT = 13
	self.UI_MAX_VIEW_COUNT = 6

	self.INFO_TEXT = 0
	self.INFO_TOOLTIP = 1
	self.INFO_VALUE = 2
	self.CATEGORY_STARTLINE = -1
	self.CATEGORY_ENDLINE = -2

	self.labelList = []
	self.labelValueList = []
	self.labelTextList = []
	self.horizonBarList = []
	self.horizonBarNameList = []

	for i in range(self.UI_MAX_COUNT):
		self.labelList.append(self.GetChild("label%s" % i))
		self.labelValueList.append(self.GetChild("labelvalue%s" % i))
		self.labelTextList.append(self.GetChild("labelname%s" % i))
		self.horizonBarList.append(self.GetChild("horizontalbar%s" % i))
		self.horizonBarNameList.append(self.GetChild("horizontalbarName%s" % i))

	for i in range(self.UI_MAX_COUNT):
		self.labelTextList[i].SetOverEvent(Callable(self, "__ButtonOverIn"), i)
		self.labelTextList[i].SetOverOutEvent(Callable(self, "__ButtonOverOut"), i)
		if localeInfo.IsARABIC():
			var ltPos = self.labelTextList[i].GetLocalPosition()
			self.labelTextList[i].SetPosition(85, ltPos[1])
			var lPos = self.labelList[i].GetLocalPosition()
			self.labelList[i].SetPosition(14, lPos[1])

	self.__Initialize()

# uicharacterdetails.py:73 CharacterDetailsUI.__Initialize
func __Initialize():
	self.InfoList = []

	self.InfoList.append([localeInfo.Get("DETAILS_CATE_1"), "", self.CATEGORY_STARTLINE])
	self.InfoList.append([localeInfo.Get("DETAILS_1"), localeInfo.Get("DETAILS_TOOLTIP_1"), item.GetApplyPoint(item.APPLY_ATTBONUS_HUMAN)])
	self.InfoList.append([localeInfo.Get("DETAILS_3"), localeInfo.Get("DETAILS_TOOLTIP_3"), item.GetApplyPoint(item.APPLY_ATTBONUS_ORC)])
	self.InfoList.append([localeInfo.Get("DETAILS_4"), localeInfo.Get("DETAILS_TOOLTIP_4"), item.GetApplyPoint(item.APPLY_ATTBONUS_UNDEAD)])
	self.InfoList.append([localeInfo.Get("DETAILS_5"), localeInfo.Get("DETAILS_TOOLTIP_5"), item.GetApplyPoint(item.APPLY_ATTBONUS_MONSTER)])
	self.InfoList.append([localeInfo.Get("DETAILS_7"), localeInfo.Get("DETAILS_TOOLTIP_7"), item.GetApplyPoint(item.APPLY_ATTBONUS_ANIMAL)])
	self.InfoList.append([localeInfo.Get("DETAILS_8"), localeInfo.Get("DETAILS_TOOLTIP_8"), item.GetApplyPoint(item.APPLY_ATTBONUS_MILGYO)])
	self.InfoList.append([localeInfo.Get("DETAILS_9"), localeInfo.Get("DETAILS_TOOLTIP_9"), item.GetApplyPoint(item.APPLY_ATTBONUS_DEVIL)])
	self.InfoList.append([localeInfo.Get("DETAILS_12"), localeInfo.Get("DETAILS_TOOLTIP_12"), item.GetApplyPoint(item.APPLY_ATT_GRADE_BONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_13"), localeInfo.Get("DETAILS_TOOLTIP_13"), item.GetApplyPoint(item.APPLY_DEF_GRADE_BONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_14"), localeInfo.Get("DETAILS_TOOLTIP_14"), item.GetApplyPoint(item.APPLY_NORMAL_HIT_DAMAGE_BONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_15"), localeInfo.Get("DETAILS_TOOLTIP_15"), item.GetApplyPoint(item.APPLY_NORMAL_HIT_DEFEND_BONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_16"), localeInfo.Get("DETAILS_TOOLTIP_16"), item.GetApplyPoint(item.APPLY_SKILL_DAMAGE_BONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_17"), localeInfo.Get("DETAILS_TOOLTIP_17"), item.GetApplyPoint(item.APPLY_SKILL_DEFEND_BONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_18"), localeInfo.Get("DETAILS_TOOLTIP_18"), item.GetApplyPoint(item.APPLY_MELEE_MAGIC_ATTBONUS_PER)])
	self.InfoList.append([localeInfo.Get("DETAILS_19"), localeInfo.Get("DETAILS_TOOLTIP_19"), item.GetApplyPoint(item.APPLY_MAGIC_ATTBONUS_PER)])
	self.InfoList.append([localeInfo.Get("DETAILS_20"), localeInfo.Get("DETAILS_TOOLTIP_20"), item.GetApplyPoint(item.APPLY_CRITICAL_PCT)])
	self.InfoList.append([localeInfo.Get("DETAILS_21"), localeInfo.Get("DETAILS_TOOLTIP_21"), item.GetApplyPoint(item.APPLY_PENETRATE_PCT)])
	self.InfoList.append([localeInfo.Get("DETAILS_22"), localeInfo.Get("DETAILS_TOOLTIP_22"), item.GetApplyPoint(item.APPLY_ANTI_CRITICAL_PCT)])
	self.InfoList.append([localeInfo.Get("DETAILS_23"), localeInfo.Get("DETAILS_TOOLTIP_23"), item.GetApplyPoint(item.APPLY_ANTI_PENETRATE_PCT)])
	self.InfoList.append(["", "", self.CATEGORY_ENDLINE])

	self.InfoList.append([localeInfo.Get("DETAILS_CATE_2"), "", self.CATEGORY_STARTLINE])
	self.InfoList.append([localeInfo.Get("DETAILS_76"), localeInfo.Get("DETAILS_TOOLTIP_76"), item.GetApplyPoint(item.APPLY_RESIST_MAGIC)])
	self.InfoList.append([localeInfo.Get("DETAILS_24"), localeInfo.Get("DETAILS_TOOLTIP_24"), item.GetApplyPoint(item.APPLY_RESIST_ELEC)])
	self.InfoList.append([localeInfo.Get("DETAILS_25"), localeInfo.Get("DETAILS_TOOLTIP_25"), item.GetApplyPoint(item.APPLY_RESIST_ICE)])
	self.InfoList.append([localeInfo.Get("DETAILS_26"), localeInfo.Get("DETAILS_TOOLTIP_26"), item.GetApplyPoint(item.APPLY_RESIST_DARK)])
	self.InfoList.append([localeInfo.Get("DETAILS_27"), localeInfo.Get("DETAILS_TOOLTIP_27"), item.GetApplyPoint(item.APPLY_RESIST_FIRE)])
	self.InfoList.append([localeInfo.Get("DETAILS_28"), localeInfo.Get("DETAILS_TOOLTIP_28"), item.GetApplyPoint(item.APPLY_RESIST_WIND)])
	self.InfoList.append([localeInfo.Get("DETAILS_29"), localeInfo.Get("DETAILS_TOOLTIP_29"), item.GetApplyPoint(item.APPLY_RESIST_EARTH)])
	self.InfoList.append(["", "", self.CATEGORY_ENDLINE])

	self.InfoList.append([localeInfo.Get("DETAILS_CATE_3"), "", self.CATEGORY_STARTLINE])
	self.InfoList.append([localeInfo.Get("DETAILS_36"), localeInfo.Get("DETAILS_TOOLTIP_36"), item.GetApplyPoint(item.APPLY_ATTBONUS_WARRIOR)])
	self.InfoList.append([localeInfo.Get("DETAILS_37"), localeInfo.Get("DETAILS_TOOLTIP_37"), item.GetApplyPoint(item.APPLY_ATTBONUS_ASSASSIN)])
	self.InfoList.append([localeInfo.Get("DETAILS_38"), localeInfo.Get("DETAILS_TOOLTIP_38"), item.GetApplyPoint(item.APPLY_ATTBONUS_SURA)])
	self.InfoList.append([localeInfo.Get("DETAILS_39"), localeInfo.Get("DETAILS_TOOLTIP_39"), item.GetApplyPoint(item.APPLY_ATTBONUS_SHAMAN)])
	self.InfoList.append([localeInfo.Get("DETAILS_41"), localeInfo.Get("DETAILS_TOOLTIP_41"), item.GetApplyPoint(item.APPLY_RESIST_WARRIOR)])
	self.InfoList.append([localeInfo.Get("DETAILS_42"), localeInfo.Get("DETAILS_TOOLTIP_42"), item.GetApplyPoint(item.APPLY_RESIST_ASSASSIN)])
	self.InfoList.append([localeInfo.Get("DETAILS_43"), localeInfo.Get("DETAILS_TOOLTIP_43"), item.GetApplyPoint(item.APPLY_RESIST_SURA)])
	self.InfoList.append([localeInfo.Get("DETAILS_44"), localeInfo.Get("DETAILS_TOOLTIP_44"), item.GetApplyPoint(item.APPLY_RESIST_SHAMAN)])
	self.InfoList.append(["", "", self.CATEGORY_ENDLINE])

	self.InfoList.append([localeInfo.Get("DETAILS_CATE_4"), "", self.CATEGORY_STARTLINE])
	self.InfoList.append([localeInfo.Get("DETAILS_46"), localeInfo.Get("DETAILS_TOOLTIP_46"), item.GetApplyPoint(item.APPLY_RESIST_SWORD)])
	self.InfoList.append([localeInfo.Get("DETAILS_47"), localeInfo.Get("DETAILS_TOOLTIP_47"), item.GetApplyPoint(item.APPLY_RESIST_TWOHAND)])
	self.InfoList.append([localeInfo.Get("DETAILS_48"), localeInfo.Get("DETAILS_TOOLTIP_48"), item.GetApplyPoint(item.APPLY_RESIST_DAGGER)])
	self.InfoList.append([localeInfo.Get("DETAILS_50"), localeInfo.Get("DETAILS_TOOLTIP_50"), item.GetApplyPoint(item.APPLY_RESIST_BELL)])
	self.InfoList.append([localeInfo.Get("DETAILS_51"), localeInfo.Get("DETAILS_TOOLTIP_51"), item.GetApplyPoint(item.APPLY_RESIST_FAN)])
	self.InfoList.append([localeInfo.Get("DETAILS_52"), localeInfo.Get("DETAILS_TOOLTIP_52"), item.GetApplyPoint(item.APPLY_RESIST_BOW)])
	self.InfoList.append(["", "", self.CATEGORY_ENDLINE])

	self.InfoList.append([localeInfo.Get("DETAILS_CATE_5"), "", self.CATEGORY_STARTLINE])
	self.InfoList.append([localeInfo.Get("DETAILS_53"), localeInfo.Get("DETAILS_TOOLTIP_53"), item.GetApplyPoint(item.APPLY_STUN_PCT)])
	self.InfoList.append([localeInfo.Get("DETAILS_54"), localeInfo.Get("DETAILS_TOOLTIP_54"), item.GetApplyPoint(item.APPLY_SLOW_PCT)])
	self.InfoList.append([localeInfo.Get("DETAILS_55"), localeInfo.Get("DETAILS_TOOLTIP_55"), item.GetApplyPoint(item.APPLY_POISON_PCT)])
	self.InfoList.append([localeInfo.Get("DETAILS_56"), localeInfo.Get("DETAILS_TOOLTIP_56"), item.GetApplyPoint(item.APPLY_POISON_REDUCE)])
	self.InfoList.append([localeInfo.Get("DETAILS_59"), localeInfo.Get("DETAILS_TOOLTIP_59"), item.GetApplyPoint(item.APPLY_STEAL_HP)])
	self.InfoList.append([localeInfo.Get("DETAILS_60"), localeInfo.Get("DETAILS_TOOLTIP_60"), item.GetApplyPoint(item.APPLY_STEAL_SP)])
	self.InfoList.append([localeInfo.Get("DETAILS_61"), localeInfo.Get("DETAILS_TOOLTIP_61"), item.GetApplyPoint(item.APPLY_HP_REGEN)])
	self.InfoList.append([localeInfo.Get("DETAILS_62"), localeInfo.Get("DETAILS_TOOLTIP_62"), item.GetApplyPoint(item.APPLY_SP_REGEN)])
	self.InfoList.append([localeInfo.Get("DETAILS_63"), localeInfo.Get("DETAILS_TOOLTIP_63"), item.GetApplyPoint(item.APPLY_BLOCK)])
	self.InfoList.append([localeInfo.Get("DETAILS_64"), localeInfo.Get("DETAILS_TOOLTIP_64"), item.GetApplyPoint(item.APPLY_DODGE)])
	self.InfoList.append([localeInfo.Get("DETAILS_65"), localeInfo.Get("DETAILS_TOOLTIP_65"), item.GetApplyPoint(item.APPLY_REFLECT_MELEE)])
	self.InfoList.append([localeInfo.Get("DETAILS_66"), localeInfo.Get("DETAILS_TOOLTIP_66"), item.GetApplyPoint(item.APPLY_KILL_HP_RECOVER)])
	self.InfoList.append([localeInfo.Get("DETAILS_67"), localeInfo.Get("DETAILS_TOOLTIP_67"), item.GetApplyPoint(item.APPLY_KILL_SP_RECOVER)])
	self.InfoList.append([localeInfo.Get("DETAILS_68"), localeInfo.Get("DETAILS_TOOLTIP_68"), item.GetApplyPoint(item.APPLY_EXP_DOUBLE_BONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_69"), localeInfo.Get("DETAILS_TOOLTIP_69"), item.GetApplyPoint(item.APPLY_GOLD_DOUBLE_BONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_70"), localeInfo.Get("DETAILS_TOOLTIP_70"), item.GetApplyPoint(item.APPLY_ITEM_DROP_BONUS)])
	self.InfoList.append(["", "", self.CATEGORY_ENDLINE])

	self.InfoList.append([localeInfo.Get("DETAILS_CATE_6"), "", self.CATEGORY_STARTLINE])
	self.InfoList.append([localeInfo.Get("DETAILS_71"), localeInfo.Get("DETAILS_TOOLTIP_71"), item.GetApplyPoint(item.APPLY_MALL_ATTBONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_72"), localeInfo.Get("DETAILS_TOOLTIP_72"), item.GetApplyPoint(item.APPLY_MALL_DEFBONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_73"), localeInfo.Get("DETAILS_TOOLTIP_73"), item.GetApplyPoint(item.APPLY_MALL_EXPBONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_74"), localeInfo.Get("DETAILS_TOOLTIP_74"), item.GetApplyPoint(item.APPLY_MALL_ITEMBONUS)])
	self.InfoList.append([localeInfo.Get("DETAILS_75"), localeInfo.Get("DETAILS_TOOLTIP_75"), item.GetApplyPoint(item.APPLY_MALL_GOLDBONUS)])

	self.Diff = self.InfoList.size() - self.UI_MAX_COUNT
	if self.Diff > 0:
		var stepSize: float = 1.0 / float(self.Diff)
		self.scrollBar.SetScrollStep(stepSize)
	self.ScollPos = 0
	self.RefreshLabel()

# uicharacterdetails.py:209 CharacterDetailsUI.Show
func Show():
	super.Show()
	self.SetTop()

# uicharacterdetails.py:213 CharacterDetailsUI.Close
func Close():
	self.Hide()

# uicharacterdetails.py:216 CharacterDetailsUI.AdjustPosition
func AdjustPosition(x: int, y: int):
	self.SetPosition(x + self.Width, y)

# uicharacterdetails.py:219 CharacterDetailsUI.OnScroll
func OnScroll():
	self.RefreshLabel()

# uicharacterdetails.py:222 CharacterDetailsUI.OnRunMouseWheel
func OnRunMouseWheel(nLen: int):
	if nLen > 0:
		self.scrollBar.OnUp()
	else:
		self.scrollBar.OnDown()

# uicharacterdetails.py:228 CharacterDetailsUI.RefreshLabel
func RefreshLabel():
	self.ScollPos = int(float(self.scrollBar.GetPos()) * float(self.Diff))
	self.LabelLineCount = 0
	self.StartAndEndLine = 0

	for i in range(self.UI_MAX_COUNT):
		var idx: int = i + self.ScollPos
		if idx < self.InfoList.size():
			var text = self.InfoList[idx][self.INFO_TEXT]
			var infoType = self.InfoList[idx][self.INFO_VALUE]
			if infoType == self.CATEGORY_STARTLINE:
				self.__LabelTitleLine(i + self.LabelLineCount, text)
				self.StartAndEndLine += 1
			elif infoType == self.CATEGORY_ENDLINE:
				self.__EmptyLine(i + self.LabelLineCount)
				self.StartAndEndLine += 1
			else:
				var value = player.GetStatus(infoType)
				self.__LabelLine(i + self.LabelLineCount, text, value)
				if i + self.LabelLineCount < self.UI_MAX_COUNT:
					self.labelTextList[i + self.LabelLineCount].SetOverEvent(Callable(self, "__ButtonOverIn"), self.LabelLineCount + self.StartAndEndLine)
					self.labelTextList[i + self.LabelLineCount].SetOverOutEvent(Callable(self, "__ButtonOverOut"), self.LabelLineCount + self.StartAndEndLine)
				self.LabelLineCount += 1
		else:
			self.__EmptyLine(i + self.LabelLineCount)

# uicharacterdetails.py:256 CharacterDetailsUI.__LabelTitleLine
func __LabelTitleLine(idx: int, text):
	if idx < self.UI_MAX_COUNT:
		self.labelList[idx].Hide()
		self.labelTextList[idx].Hide()
		self.horizonBarList[idx].Show()
		self.horizonBarNameList[idx].SetText(text)

# uicharacterdetails.py:263 CharacterDetailsUI.__EmptyLine
func __EmptyLine(idx: int):
	if idx < self.UI_MAX_COUNT:
		self.labelList[idx].Hide()
		self.labelTextList[idx].Hide()
		self.horizonBarList[idx].Hide()

# uicharacterdetails.py:269 CharacterDetailsUI.__LabelLine
func __LabelLine(idx: int, text, value):
	if idx < self.UI_MAX_COUNT:
		self.labelTextList[idx].Show()
		self.horizonBarList[idx].Hide()
		self.labelList[idx].Hide()
		self.labelTextList[idx].SetText(text)

		if idx + 1 < self.UI_MAX_COUNT:
			self.labelList[idx + 1].Show()
			self.horizonBarList[idx + 1].Hide()
			self.labelTextList[idx + 1].Hide()
			self.labelValueList[idx + 1].SetText(str(value))

# uicharacterdetails.py:283 CharacterDetailsUI.__ButtonOverIn
func __ButtonOverIn(i: int):
	var idx: int = i + self.ScollPos
	var tooltip = self.InfoList[idx][self.INFO_TOOLTIP]
	var arglen: int = str(tooltip).length()
	var mpos = wndMgr.GetMousePosition()

	self.toolTip.ClearToolTip()
	self.toolTip.SetThinBoardSize(11 * arglen)
	self.toolTip.SetToolTipPosition(mpos[0] + 50, mpos[1] + 50)
	self.toolTip.AppendTextLine(tooltip, 0xffffff00)
	self.toolTip.Show()

# uicharacterdetails.py:296 CharacterDetailsUI.__ButtonOverOut
func __ButtonOverOut(_idx):
	self.toolTip.Hide()

# uicharacterdetails.py:299 CharacterDetailsUI.OnTop
func OnTop():
	if self.uiCharacterStatus:
		self.uiCharacterStatus.SetTop()
