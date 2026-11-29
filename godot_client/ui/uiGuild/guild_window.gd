# Port of `client/root/uiguild.py` class `GuildWindow` (line 696).
extends "res://ui/ui/script_window.gd"

const EditableTextSlot = preload("res://ui/uiGuild/editable_text_slot.gd")
const CheckBox_ = preload("res://ui/uiGuild/check_box.gd")
const ChangeGradeNameDialog = preload("res://ui/uiGuild/change_grade_name_dialog.gd")
const CommentSlot = preload("res://ui/uiGuild/comment_slot.gd")
const DeclareGuildWarDialog = preload("res://ui/uiGuild/declare_guild_war_dialog.gd")

const GUILD_SKILL_PASSIVE_SLOT = 0
const GUILD_SKILL_ACTIVE_SLOT = 1
const GUILD_SKILL_AFFECT_SLOT = 2

const GRADE_SLOT_NAME = 0
const GRADE_ADD_MEMBER_AUTHORITY = 1
const GRADE_REMOVE_MEMBER_AUTHORITY = 2
const GRADE_NOTICE_AUTHORITY = 3
const GRADE_SKILL_AUTHORITY = 4

const MEMBER_LINE_COUNT = 13

static var JOB_NAME = {}
static var _statics_ready = false

var isLoaded = 0
var board = null
var pageName = null
var tabDict = null
var tabButtonDict = null
var pickDialog = null
var questionDialog = null
var offerDialog = null
var popupDialog = null
var moneyDialog = null
var changeGradeNameDialog = null
var popup = null
var inputDialog = null
var markSelectDialog = null
var symbolSelectDialog = null

var popupMessage = null
var commentSlot = null
var largeMarkBox = null

var pageWindow = null
var tooltipSkill = null

var memberLinePos = 0
var enemyGuildNameList = []
var BOARD_LINE_MAX_NUM = 12
var CAN_CHANGE_GRADE_COUNT = 14
var _healGSP = 0


# uiguild.py:717 GuildWindow.PageWindow
class PageWindow extends "res://ui/ui/script_window.gd":
	var filename = ""
	# Info page
	var nameSlot = null
	var masterNameSlot = null
	var guildLevelSlot = null
	var curExpSlot = null
	var lastExpSlot = null
	var memberCountSlot = null
	var levelAverageSlot = null
	var uploadMarkButton = null
	var uploadSymbolButton = null
	var declareWarButton = null
	var guildMoneySlot = null
	# Board page
	var boardDict = {}
	# Member page
	var memberDict = {}
	var scrollBar = null
	# Base info page
	var buildingDataDict = {}
	# Skill page
	var skillPoint = null
	var passiveSlot = null
	var activeSlot = null
	var affectSlot = null
	var gpGauge = null
	var gpValue = null
	var btnHealGSP = null
	# Grade page
	var gradeDict = {}

	func _init(parent, fname):
		super._init()
		self.SetParent(parent)
		self.filename = fname

	func GetScriptFileName():
		return self.filename


static func _ensure_statics():
	if _statics_ready:
		return
	_statics_ready = true
	JOB_NAME = {
		0: localeInfo.Get("JOB_WARRIOR"),
		1: localeInfo.Get("JOB_ASSASSIN"),
		2: localeInfo.Get("JOB_SURA"),
		3: localeInfo.Get("JOB_SHAMAN"),
	}


# uiguild.py:725 GuildWindow.__init__
func _init():
	_ensure_statics()
	super._init()
	self.isLoaded = 0
	self.__Initialize()


# uiguild.py:735 GuildWindow.__Initialize
func __Initialize():
	self.board = null
	self.pageName = null
	self.tabDict = null
	self.tabButtonDict = null
	self.pickDialog = null
	self.questionDialog = null
	self.offerDialog = null
	self.popupDialog = null
	self.moneyDialog = null
	self.changeGradeNameDialog = null
	self.popup = null

	self.popupMessage = null
	self.commentSlot = null

	self.pageWindow = null
	self.tooltipSkill = null

	self.memberLinePos = 0
	self.enemyGuildNameList = []


# uiguild.py:797 GuildWindow.Show
func Show():
	if self.isLoaded == 0:
		self.isLoaded = 1
		self.__LoadWindow()

	self.RefreshGuildInfoPage()
	self.RefreshGuildBoardPage()
	self.RefreshGuildMemberPage()
	self.RefreshGuildSkillPage()
	self.RefreshGuildGradePage()

	super.Show()


# uiguild.py:811 GuildWindow.__LoadWindow
func __LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()

	if localeInfo.IsARABIC():
		pyScrLoader.LoadScriptFile(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "guildwindow.py")
	else:
		pyScrLoader.LoadScriptFile(self, "uiscript/guildwindow.py")

	self.popupDialog = ui.ScriptWindow.new()
	pyScrLoader.LoadScriptFile(self.popupDialog, "UIScript/PopupDialog.py")

	self.changeGradeNameDialog = ChangeGradeNameDialog.new()
	pyScrLoader.LoadScriptFile(self.changeGradeNameDialog, "uiscript/changegradenamedialog.py")

	if localeInfo.IsARABIC():
		self.pageWindow = {
			"GUILD_INFO": PageWindow.new(self, "uiscript/guildwindow_guildinfopage_eu.py"),
			"BOARD": PageWindow.new(self, "uiscript/guildwindow_boardpage.py"),
			"MEMBER": PageWindow.new(self, "uiscript/guildwindow_memberpage.py"),
			"BASE_INFO": PageWindow.new(self, "uiscript/guildwindow_baseinfopage.py"),
			"SKILL": PageWindow.new(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "guildwindow_guildskillpage.py"),
			"GRADE": PageWindow.new(self, "uiscript/guildwindow_gradepage.py"),
		}
	elif localeInfo.IsJAPAN():
		self.pageWindow = {
			"GUILD_INFO": PageWindow.new(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "guildwindow_guildinfopage.py"),
			"BOARD": PageWindow.new(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "guildwindow_boardpage.py"),
			"MEMBER": PageWindow.new(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "guildwindow_memberpage.py"),
			"BASE_INFO": PageWindow.new(self, "uiscript/guildwindow_baseinfopage.py"),
			"SKILL": PageWindow.new(self, "uiscript/guildwindow_guildskillpage.py"),
			"GRADE": PageWindow.new(self, "uiscript/guildwindow_gradepage.py"),
		}
	elif localeInfo.IsVIETNAM():
		self.pageWindow = {
			"GUILD_INFO": PageWindow.new(self, "uiscript/guildwindow_guildinfopage_eu.py"),
			"BOARD": PageWindow.new(self, "uiscript/guildwindow_boardpage.py"),
			"MEMBER": PageWindow.new(self, "uiscript/guildwindow_memberpage.py"),
			"BASE_INFO": PageWindow.new(self, "uiscript/guildwindow_baseinfopage.py"),
			"SKILL": PageWindow.new(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "guildwindow_guildskillpage.py"),
			"GRADE": PageWindow.new(self, "uiscript/guildwindow_gradepage.py"),
		}
	elif localeInfo.IsEUROPE() and app.GetLocalePath() != "locale/ca":
		self.pageWindow = {
			"GUILD_INFO": PageWindow.new(self, "uiscript/guildwindow_guildinfopage_eu.py"),
			"BOARD": PageWindow.new(self, "uiscript/guildwindow_boardpage.py"),
			"MEMBER": PageWindow.new(self, "uiscript/guildwindow_memberpage.py"),
			"BASE_INFO": PageWindow.new(self, "uiscript/guildwindow_baseinfopage.py"),
			"SKILL": PageWindow.new(self, "uiscript/guildwindow_guildskillpage.py"),
			"GRADE": PageWindow.new(self, "uiscript/guildwindow_gradepage.py"),
		}
	else:
		self.pageWindow = {
			"GUILD_INFO": PageWindow.new(self, "uiscript/guildwindow_guildinfopage.py"),
			"BOARD": PageWindow.new(self, "uiscript/guildwindow_boardpage.py"),
			"MEMBER": PageWindow.new(self, "uiscript/guildwindow_memberpage.py"),
			"BASE_INFO": PageWindow.new(self, "uiscript/guildwindow_baseinfopage.py"),
			"SKILL": PageWindow.new(self, "uiscript/guildwindow_guildskillpage.py"),
			"GRADE": PageWindow.new(self, "uiscript/guildwindow_gradepage.py"),
		}

	for window in self.pageWindow.values():
		pyScrLoader.LoadScriptFile(window, window.GetScriptFileName())

	self.board = self.GetChild("Board")
	self.pageName = {
		"GUILD_INFO": localeInfo.Get("GUILD_TILE_INFO"),
		"BOARD": localeInfo.Get("GUILD_TILE_BOARD"),
		"MEMBER": localeInfo.Get("GUILD_TILE_MEMBER"),
		"BASE_INFO": localeInfo.Get("GUILD_TILE_BASEINFO"),
		"SKILL": localeInfo.Get("GUILD_TILE_SKILL"),
		"GRADE": localeInfo.Get("GUILD_TILE_GRADE"),
	}

	self.tabDict = {
		"GUILD_INFO": self.GetChild("Tab_01"),
		"BOARD": self.GetChild("Tab_02"),
		"MEMBER": self.GetChild("Tab_03"),
		"BASE_INFO": self.GetChild("Tab_04"),
		"SKILL": self.GetChild("Tab_05"),
		"GRADE": self.GetChild("Tab_06"),
	}
	self.tabButtonDict = {
		"GUILD_INFO": self.GetChild("Tab_Button_01"),
		"BOARD": self.GetChild("Tab_Button_02"),
		"MEMBER": self.GetChild("Tab_Button_03"),
		"BASE_INFO": self.GetChild("Tab_Button_04"),
		"SKILL": self.GetChild("Tab_Button_05"),
		"GRADE": self.GetChild("Tab_Button_06"),
	}

	self.popupMessage = self.popupDialog.GetChild("message")
	self.popupDialog.GetChild("accept").SetEvent(self.popupDialog.Hide)

	self.changeGradeNameDialog.GetChild("AcceptButton").SetEvent(self.OnChangeGradeName)
	self.changeGradeNameDialog.GetChild("CancelButton").SetEvent(self.changeGradeNameDialog.Hide)
	self.changeGradeNameDialog.GetChild("Board").SetCloseEvent(self.changeGradeNameDialog.Hide)
	self.changeGradeNameDialog.gradeNameSlot = self.changeGradeNameDialog.GetChild("GradeNameValue")
	self.changeGradeNameDialog.gradeNameSlot.SetReturnEvent(self.OnChangeGradeName)
	self.changeGradeNameDialog.gradeNameSlot.SetEscapeEvent(self.changeGradeNameDialog.Close)

	self.commentSlot = self.pageWindow["BOARD"].GetChild("CommentValue")
	self.commentSlot.SetReturnEvent(self.OnPostComment)

	self.pageWindow["BOARD"].GetChild("RefreshButton").SetEvent(self.OnRefreshComments)

	var scrollBar = self.pageWindow["MEMBER"].GetChild("ScrollBar")
	scrollBar.SetScrollEvent(self.OnScrollMemberLine)
	self.pageWindow["MEMBER"].scrollBar = scrollBar

	self.__MakeInfoPage()
	self.__MakeBoardPage()
	self.__MakeMemberPage()
	self.__MakeBaseInfoPage()
	self.__MakeSkillPage()
	self.__MakeGradePage()

	for page in self.pageWindow.values():
		page.UpdateRect()

	for key in self.tabButtonDict:
		var btn = self.tabButtonDict[key]
		btn.SetEvent(self.SelectPage, key)

	self.tabButtonDict["BASE_INFO"].Disable()

	if uiGuild.DISABLE_GUILD_SKILL:
		self.tabButtonDict["SKILL"].Disable()

	self.board.SetCloseEvent(self.Close)
	self.board.SetTitleColor(0xffffffff)
	self.SelectPage("GUILD_INFO")

	self.offerDialog = uiPickMoney.PickMoneyDialog.new()
	self.offerDialog.LoadDialog()
	self.offerDialog.SetMax(9)
	self.offerDialog.SetTitleName(localeInfo.Get("GUILD_OFFER_EXP"))
	self.offerDialog.SetAcceptEvent(self.OnOffer)


# uiguild.py:968 GuildWindow.__MakeInfoPage
func __MakeInfoPage():
	var page = self.pageWindow["GUILD_INFO"]

	page.nameSlot = page.GetChild("GuildNameValue")
	page.masterNameSlot = page.GetChild("GuildMasterNameValue")
	page.guildLevelSlot = page.GetChild("GuildLevelValue")
	page.curExpSlot = page.GetChild("CurrentExperienceValue")
	page.lastExpSlot = page.GetChild("LastExperienceValue")
	page.memberCountSlot = page.GetChild("GuildMemberCountValue")
	page.levelAverageSlot = page.GetChild("GuildMemberLevelAverageValue")
	page.uploadMarkButton = page.GetChild("UploadGuildMarkButton")
	page.uploadSymbolButton = page.GetChild("UploadGuildSymbolButton")
	page.declareWarButton = page.GetChild("DeclareWarButton")

	page.guildMoneySlot = page.ElementDictionary.get("GuildMoneyValue", null)

	if page.ElementDictionary.has("DepositButton"):
		page.GetChild("DepositButton").SetEvent(self.__OnClickDepositButton)
	if page.ElementDictionary.has("WithdrawButton"):
		page.GetChild("WithdrawButton").SetEvent(self.__OnClickWithdrawButton)

	page.uploadMarkButton.SetEvent(self.__OnClickSelectGuildMarkButton)
	page.uploadSymbolButton.SetEvent(self.__OnClickSelectGuildSymbolButton)
	page.declareWarButton.SetEvent(self.__OnClickDeclareWarButton)
	page.GetChild("OfferButton").SetEvent(self.__OnClickOfferButton)
	page.GetChild("EnemyGuildCancel1").Hide()
	page.GetChild("EnemyGuildCancel2").Hide()
	page.GetChild("EnemyGuildCancel3").Hide()
	page.GetChild("EnemyGuildCancel4").Hide()
	page.GetChild("EnemyGuildCancel5").Hide()
	page.GetChild("EnemyGuildCancel6").Hide()

	self.enemyGuildNameList.append(page.GetChild("EnemyGuildName1"))
	self.enemyGuildNameList.append(page.GetChild("EnemyGuildName2"))
	self.enemyGuildNameList.append(page.GetChild("EnemyGuildName3"))
	self.enemyGuildNameList.append(page.GetChild("EnemyGuildName4"))
	self.enemyGuildNameList.append(page.GetChild("EnemyGuildName5"))
	self.enemyGuildNameList.append(page.GetChild("EnemyGuildName6"))

	self.largeMarkBox = page.GetChild("LargeGuildMark")
	self.largeMarkBox.AddFlag("not_pick")

	self.markSelectDialog = uiUploadMark.MarkSelectDialog.new()
	self.markSelectDialog.SAFE_SetSelectEvent(self.__OnSelectMark)

	self.symbolSelectDialog = uiUploadMark.SymbolSelectDialog.new()
	self.symbolSelectDialog.SAFE_SetSelectEvent(self.__OnSelectSymbol)


# uiguild.py:1026 GuildWindow.__MakeBoardPage
func __MakeBoardPage():
	var lineStep = 20
	var page = self.pageWindow["BOARD"]
	page.boardDict = {}

	for i in range(12):
		var yPos = 25 + i * lineStep

		var noticeMarkImage
		if localeInfo.IsJAPAN():
			noticeMarkImage = ui.MakeImageBox(page, "d:/ymir work/ui/game/guild/notice_mark.sub", 15, yPos + 3)
		else:
			noticeMarkImage = ui.MakeImageBox(page, "d:/ymir work/ui/game/guild/notice_mark.sub", 5, yPos + 3)
		noticeMarkImage.Hide()
		page.Children.append(noticeMarkImage)

		var nameSlotImage
		if localeInfo.IsJAPAN():
			nameSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_100x18.sub", 9, yPos)
		elif localeInfo.IsARABIC():
			nameSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_03.sub", 255, yPos)
		else:
			nameSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_03.sub", 15, yPos)
		var nameSlot = ui.MakeTextLine(nameSlotImage)
		page.Children.append(nameSlotImage)
		page.Children.append(nameSlot)

		var deleteButton
		if localeInfo.IsARABIC():
			deleteButton = ui.MakeButton(page, 3, yPos + 3, localeInfo.Get("GUILD_DELETE"), "d:/ymir work/ui/public/", "close_button_01.sub", "close_button_02.sub", "close_button_03.sub")
		else:
			deleteButton = ui.MakeButton(page, 340, yPos + 3, localeInfo.Get("GUILD_DELETE"), "d:/ymir work/ui/public/", "close_button_01.sub", "close_button_02.sub", "close_button_03.sub")
		deleteButton.SetEvent(self.OnDeleteComment, i)
		page.Children.append(deleteButton)

		var cSlot = CommentSlot.new()
		cSlot.SetParent(page)
		if localeInfo.IsARABIC():
			cSlot.SetPosition(25, yPos)
		else:
			cSlot.SetPosition(114, yPos)
		cSlot.Show()
		page.Children.append(cSlot)

		page.boardDict[i] = [noticeMarkImage, nameSlot, cSlot]

	var postCommentButton
	if localeInfo.IsARABIC():
		postCommentButton = ui.MakeButton(page, 3, 273, localeInfo.Get("GUILD_COMMENT"), "d:/ymir work/ui/game/taskbar/", "Send_Chat_Button_01.sub", "Send_Chat_Button_02.sub", "Send_Chat_Button_03.sub")
	else:
		postCommentButton = ui.MakeButton(page, 337, 273, localeInfo.Get("GUILD_COMMENT"), "d:/ymir work/ui/game/taskbar/", "Send_Chat_Button_01.sub", "Send_Chat_Button_02.sub", "Send_Chat_Button_03.sub")
	postCommentButton.SetEvent(self.OnPostComment)
	page.Children.append(postCommentButton)


# uiguild.py:1092 GuildWindow.__MakeMemberPage
func __MakeMemberPage():
	var page = self.pageWindow["MEMBER"]
	var lineStep = 20
	page.memberDict = {}

	for i in range(MEMBER_LINE_COUNT):
		var inverseLineIndex = MEMBER_LINE_COUNT - i - 1
		var yPos = 28 + inverseLineIndex * lineStep

		var nameSlotImage
		if localeInfo.IsJAPAN():
			nameSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_100x18.sub", 15, yPos)
		elif localeInfo.IsARABIC():
			nameSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_100x18.sub", 255, yPos)
		else:
			nameSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_03.sub", 10, yPos)
		var nameSlot = ui.MakeTextLine(nameSlotImage)
		page.Children.append(nameSlotImage)
		page.Children.append(nameSlot)

		var gradeSlot = ui.ComboBox.new()
		gradeSlot.SetParent(page)
		if localeInfo.IsJAPAN():
			gradeSlot.SetPosition(117, yPos - 1)
		elif localeInfo.IsARABIC():
			gradeSlot.SetPosition(192, yPos - 1)
		else:
			gradeSlot.SetPosition(101, yPos - 1)
		gradeSlot.SetSize(61, 18)
		gradeSlot.SetEvent(func(gradeNumber): self.OnChangeMemberGrade(inverseLineIndex, gradeNumber))
		gradeSlot.Show()
		page.Children.append(gradeSlot)

		var jobSlotImage
		if localeInfo.IsJAPAN():
			jobSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_00.sub", 181, yPos)
		elif localeInfo.IsARABIC():
			jobSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_00.sub", 145, yPos)
		else:
			jobSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_00.sub", 170, yPos)
		var jobSlot = ui.MakeTextLine(jobSlotImage)
		page.Children.append(jobSlotImage)
		page.Children.append(jobSlot)

		var levelSlotImage
		if localeInfo.IsJAPAN():
			levelSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_00.sub", 221, yPos)
		elif localeInfo.IsARABIC():
			levelSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_00.sub", 106, yPos)
		else:
			levelSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_00.sub", 210, yPos)
		var levelSlot = ui.MakeTextLine(levelSlotImage)
		page.Children.append(levelSlotImage)
		page.Children.append(levelSlot)

		var offerSlotImage
		if localeInfo.IsJAPAN():
			offerSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_00.sub", 261, yPos)
		elif localeInfo.IsARABIC():
			offerSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_00.sub", 66, yPos)
		else:
			offerSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_00.sub", 250, yPos)
		var offerSlot = ui.MakeTextLine(offerSlotImage)
		page.Children.append(offerSlotImage)
		page.Children.append(offerSlot)

		var gen_event = func(): self.OnEnableGeneral(inverseLineIndex)
		var generalEnableCheckBox
		if localeInfo.IsJAPAN():
			generalEnableCheckBox = CheckBox_.new(page, 307, yPos, gen_event, "d:/ymir work/ui/public/Parameter_Slot_00.sub")
		elif localeInfo.IsARABIC():
			generalEnableCheckBox = CheckBox_.new(page, 22, yPos, gen_event, "d:/ymir work/ui/public/Parameter_Slot_00.sub")
		else:
			generalEnableCheckBox = CheckBox_.new(page, 297, yPos, gen_event, "d:/ymir work/ui/public/Parameter_Slot_00.sub")
		page.Children.append(generalEnableCheckBox)

		page.memberDict[inverseLineIndex] = [nameSlot, gradeSlot, jobSlot, levelSlot, offerSlot, generalEnableCheckBox]


# uiguild.py:1181 GuildWindow.__MakeBaseInfoPage
func __MakeBaseInfoPage():
	var page = self.pageWindow["BASE_INFO"]
	page.buildingDataDict = {}

	var lineStep = 20
	const GUILD_BUILDING_MAX_NUM = 7
	var yPos = 95 + 35

	for i in range(GUILD_BUILDING_MAX_NUM):
		var nameSlotImage = ui.MakeSlotBar(page, 15, yPos, 78, 17)
		var nameSlot = ui.MakeTextLine(nameSlotImage)
		page.Children.append(nameSlotImage)
		page.Children.append(nameSlot)
		nameSlot.SetText(localeInfo.Get("GUILD_BUILDING_NAME"))

		var gradeSlotImage = ui.MakeSlotBar(page, 99, yPos, 26, 17)
		var gradeSlot = ui.MakeTextLine(gradeSlotImage)
		page.Children.append(gradeSlotImage)
		page.Children.append(gradeSlot)
		gradeSlot.SetText(localeInfo.Get("GUILD_BUILDING_GRADE"))

		const RESOURCE_MAX_NUM = 6
		for j in range(RESOURCE_MAX_NUM):
			var resourceSlotImage = ui.MakeSlotBar(page, 131 + 29 * j, yPos, 26, 17)
			var resourceSlot = ui.MakeTextLine(resourceSlotImage)
			page.Children.append(resourceSlotImage)
			page.Children.append(resourceSlot)
			resourceSlot.SetText(localeInfo.Get("GUILD_GEM"))

		var noop = func(): return null
		var powerSlot = CheckBox_.new(page, 308, yPos, noop, "d:/ymir work/ui/public/Parameter_Slot_00.sub")
		page.Children.append(powerSlot)

		yPos += lineStep


# uiguild.py:1220 GuildWindow.__MakeSkillPage
func __MakeSkillPage():
	var page = self.pageWindow["SKILL"]

	page.skillPoint = page.GetChild("Skill_Plus_Value")
	page.passiveSlot = page.GetChild("Passive_Skill_Slot_Table")
	page.activeSlot = page.GetChild("Active_Skill_Slot_Table")
	page.affectSlot = page.GetChild("Affect_Slot_Table")
	page.gpGauge = page.GetChild("Dragon_God_Power_Gauge")
	page.gpValue = page.GetChild("Dragon_God_Power_Value")
	page.btnHealGSP = page.GetChild("Heal_GSP_Button")

	page.activeSlot.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
	page.activeSlot.SetOverInItemEvent(func(slotNumber): self.OverInItem(slotNumber, GUILD_SKILL_ACTIVE_SLOT))
	page.activeSlot.SetOverOutItemEvent(self.OverOutItem)
	page.activeSlot.SetSelectItemSlotEvent(func(slotNumber): self.OnPickUpGuildSkill(slotNumber, GUILD_SKILL_ACTIVE_SLOT))
	page.activeSlot.SetUnselectItemSlotEvent(func(slotNumber): self.OnUseGuildSkill(slotNumber, GUILD_SKILL_ACTIVE_SLOT))
	page.activeSlot.SetPressedSlotButtonEvent(func(slotNumber): self.OnUpGuildSkill(slotNumber, GUILD_SKILL_ACTIVE_SLOT))
	page.activeSlot.AppendSlotButton(
		"d:/ymir work/ui/game/windows/btn_plus_up.sub",
		"d:/ymir work/ui/game/windows/btn_plus_over.sub",
		"d:/ymir work/ui/game/windows/btn_plus_down.sub"
	)
	page.passiveSlot.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
	page.passiveSlot.SetOverInItemEvent(func(slotNumber): self.OverInItem(slotNumber, GUILD_SKILL_PASSIVE_SLOT))
	page.passiveSlot.SetOverOutItemEvent(self.OverOutItem)
	page.passiveSlot.SetPressedSlotButtonEvent(func(slotNumber): self.OnUpGuildSkill(slotNumber, GUILD_SKILL_PASSIVE_SLOT))
	page.passiveSlot.AppendSlotButton(
		"d:/ymir work/ui/game/windows/btn_plus_up.sub",
		"d:/ymir work/ui/game/windows/btn_plus_over.sub",
		"d:/ymir work/ui/game/windows/btn_plus_down.sub"
	)
	page.affectSlot.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
	page.affectSlot.SetOverInItemEvent(func(slotNumber): self.OverInItem(slotNumber, GUILD_SKILL_AFFECT_SLOT))
	page.affectSlot.SetOverOutItemEvent(self.OverOutItem)
	page.btnHealGSP.SetEvent(self.__OnOpenHealGSPBoard)

	var active_list = playerSettingModule.ACTIVE_GUILD_SKILL_INDEX_LIST
	var passive_len = len(playerSettingModule.PASSIVE_GUILD_SKILL_INDEX_LIST)
	for i in range(len(active_list)):
		var slotIndex = page.activeSlot.GetStartIndex() + i
		var skillIndex = active_list[i]
		page.activeSlot.SetSkillSlot(slotIndex, skillIndex, 0)
		page.activeSlot.SetCoverButton(slotIndex)
		page.activeSlot.RefreshSlot()
		guild.SetSkillIndex(slotIndex, passive_len + i)


# uiguild.py:1276 GuildWindow.__MakeGradePage
func __MakeGradePage():
	var lineStep = 18
	var page = self.pageWindow["GRADE"]
	page.gradeDict = {}

	for i in range(15):
		var yPos = 22 + i * lineStep
		var index = i + 1

		var gradeNumberSlotImage
		if localeInfo.IsARABIC():
			gradeNumberSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_00.sub", 310, yPos)
		else:
			gradeNumberSlotImage = ui.MakeImageBox(page, "d:/ymir work/ui/public/Parameter_Slot_00.sub", 14, yPos)
		var gradeNumberSlot = ui.MakeTextLine(gradeNumberSlotImage)
		gradeNumberSlot.SetText(str(i + 1))
		page.Children.append(gradeNumberSlotImage)
		page.Children.append(gradeNumberSlot)

		var gradeNameSlot
		if localeInfo.IsARABIC():
			gradeNameSlot = EditableTextSlot.new(page, 242, yPos)
		else:
			gradeNameSlot = EditableTextSlot.new(page, 58, yPos)
		gradeNameSlot.SetEvent(self.OnOpenChangeGradeName, index)
		page.Children.append(gradeNameSlot)

		var invite_ev = func(): self.OnCheckAuthority(index, 1 << 0)
		var inviteAuthorityCheckBox
		if localeInfo.IsARABIC():
			inviteAuthorityCheckBox = CheckBox_.new(page, 185, yPos, invite_ev)
		else:
			inviteAuthorityCheckBox = CheckBox_.new(page, 124, yPos, invite_ev)
		page.Children.append(inviteAuthorityCheckBox)

		var driveout_ev = func(): self.OnCheckAuthority(index, 1 << 1)
		var driveoutAuthorityCheckBox
		if localeInfo.IsARABIC():
			driveoutAuthorityCheckBox = CheckBox_.new(page, 128, yPos, driveout_ev)
		else:
			driveoutAuthorityCheckBox = CheckBox_.new(page, 181, yPos, driveout_ev)
		page.Children.append(driveoutAuthorityCheckBox)

		var notice_ev = func(): self.OnCheckAuthority(index, 1 << 2)
		var noticeAuthorityCheckBox
		if localeInfo.IsARABIC():
			noticeAuthorityCheckBox = CheckBox_.new(page, 71, yPos, notice_ev)
		else:
			noticeAuthorityCheckBox = CheckBox_.new(page, 238, yPos, notice_ev)
		page.Children.append(noticeAuthorityCheckBox)

		var skill_ev = func(): self.OnCheckAuthority(index, 1 << 3)
		var skillAuthorityCheckBox
		if localeInfo.IsARABIC():
			skillAuthorityCheckBox = CheckBox_.new(page, 14, yPos, skill_ev)
		else:
			skillAuthorityCheckBox = CheckBox_.new(page, 295, yPos, skill_ev)
		page.Children.append(skillAuthorityCheckBox)

		page.gradeDict[index] = [
			gradeNameSlot,
			inviteAuthorityCheckBox,
			driveoutAuthorityCheckBox,
			noticeAuthorityCheckBox,
			skillAuthorityCheckBox,
		]

	var masterSlotList = page.gradeDict[1]
	for slot in masterSlotList:
		slot.Disable()


# uiguild.py:1350 GuildWindow.CanOpen
func CanOpen():
	return guild.IsGuildEnable()


# uiguild.py:1353 GuildWindow.Open
func Open():
	self.Show()
	self.SetTop()

	var guildID = net.GetGuildID()
	self.largeMarkBox.SetIndex(guildID)
	self.largeMarkBox.SetScale(3)
	if localeInfo.IsARABIC():
		self.largeMarkBox.SetPosition(self.largeMarkBox.GetWidth() + 32, 1)


# uiguild.py:1364 GuildWindow.Close
func Close():
	if self.pageWindow:
		self.__CloseAllGuildMemberPageGradeComboBox()
	if self.offerDialog:
		self.offerDialog.Close()
	if self.popupDialog:
		self.popupDialog.Hide()
	if self.changeGradeNameDialog:
		self.changeGradeNameDialog.Hide()
	self.Hide()

	if self.tooltipSkill:
		self.tooltipSkill.Hide()

	self.pickDialog = null
	self.questionDialog = null
	self.moneyDialog = null


# uiguild.py:1378 GuildWindow.Destroy
func Destroy():
	self.ClearDictionary()
	self.board = null
	self.pageName = null
	self.tabDict = null
	self.tabButtonDict = null
	self.pickDialog = null
	self.questionDialog = null
	self.markSelectDialog = null
	self.symbolSelectDialog = null

	if self.offerDialog:
		self.offerDialog.Destroy()
		self.offerDialog = null

	if self.popupDialog:
		self.popupDialog.ClearDictionary()
		self.popupDialog = null

	if self.changeGradeNameDialog:
		self.changeGradeNameDialog.ClearDictionary()
		self.changeGradeNameDialog = null

	self.popupMessage = null
	self.commentSlot = null

	if self.pageWindow:
		for window in self.pageWindow.values():
			window.ClearDictionary()

	self.pageWindow = null
	self.tooltipSkill = null
	self.moneyDialog = null
	self.enemyGuildNameList = []


# uiguild.py:1414 GuildWindow.DeleteGuild
func DeleteGuild():
	self.RefreshGuildInfoPage()
	self.RefreshGuildBoardPage()
	self.RefreshGuildMemberPage()
	self.RefreshGuildSkillPage()
	self.RefreshGuildGradePage()
	self.Hide()


# uiguild.py:1422 GuildWindow.SetSkillToolTip
func SetSkillToolTip(tip):
	self.tooltipSkill = tip


# uiguild.py:1425 GuildWindow.SelectPage
func SelectPage(arg):
	if "BOARD" == arg:
		self.OnRefreshComments()

	for key in self.tabButtonDict:
		var btn = self.tabButtonDict[key]
		if arg != key:
			btn.SetUp()
	for key in self.tabDict:
		var img = self.tabDict[key]
		if arg == key:
			img.Show()
		else:
			img.Hide()
	for key in self.pageWindow:
		var page = self.pageWindow[key]
		if arg == key:
			page.Show()
		else:
			page.Hide()
	self.board.SetTitleName(self.pageName[arg])
	self.__CloseAllGuildMemberPageGradeComboBox()


# uiguild.py:1446 GuildWindow.__CloseAllGuildMemberPageGradeComboBox
func __CloseAllGuildMemberPageGradeComboBox():
	var page = self.pageWindow["MEMBER"]
	for slotList in page.memberDict.values():
		slotList[1].CloseListBox()


# uiguild.py:1452 GuildWindow.RefreshGuildInfoPage
func RefreshGuildInfoPage():
	if self.isLoaded == 0:
		return

	var disable_war = uiGuild.DISABLE_DECLARE_WAR

	var page = self.pageWindow["GUILD_INFO"]
	page.nameSlot.SetText(guild.GetGuildName())
	page.masterNameSlot.SetText(guild.GetGuildMasterName())
	page.guildLevelSlot.SetText(str(guild.GetGuildLevel()))
	if page.guildMoneySlot:
		page.guildMoneySlot.SetText(str(guild.GetGuildMoney()))

	var exp_tuple = guild.GetGuildExperience()
	var curExp = exp_tuple[0] * 100
	var lastExp = exp_tuple[1] * 100
	page.curExpSlot.SetText(str(curExp))
	page.lastExpSlot.SetText(str(lastExp))

	var cnt_tuple = guild.GetGuildMemberCount()
	var curMemberCount = cnt_tuple[0]
	var maxMemberCount = cnt_tuple[1]
	if maxMemberCount == 0xffff:
		page.memberCountSlot.SetText("%d / %s " % [curMemberCount, localeInfo.Get("GUILD_MEMBER_COUNT_INFINITY")])
	else:
		page.memberCountSlot.SetText("%d / %d" % [curMemberCount, maxMemberCount])

	page.levelAverageSlot.SetText(str(guild.GetGuildMemberLevelAverage()))

	var mainCharacterName = player.GetMainCharacterName()
	var masterName = guild.GetGuildMasterName()

	if mainCharacterName == masterName:
		page.uploadMarkButton.Show()

		if disable_war:
			page.declareWarButton.Hide()
		else:
			page.declareWarButton.Show()

		if guild.HasGuildLand():
			page.uploadSymbolButton.Show()
		else:
			page.uploadSymbolButton.Hide()
	else:
		page.uploadMarkButton.Hide()
		page.declareWarButton.Hide()
		page.uploadSymbolButton.Hide()

	for i in range(guild.ENEMY_GUILD_SLOT_MAX_COUNT):
		var g_name = guild.GetEnemyGuildName(i)
		var nameTextLine = self.enemyGuildNameList[i]
		if g_name:
			nameTextLine.SetText(g_name)
		else:
			nameTextLine.SetText(localeInfo.Get("GUILD_INFO_ENEMY_GUILD_EMPTY"))


# uiguild.py:1509 GuildWindow.__GetGuildBoardCommentData
func __GetGuildBoardCommentData(index):
	var data = guild.GetGuildBoardCommentData(index)
	var commentID = data[0]
	var chrName = data[1]
	var comment = data[2]
	if 0 == commentID:
		if "" == chrName:
			chrName = localeInfo.Get("UI_NONAME")
		if "" == comment:
			comment = localeInfo.Get("UI_NOCONTENTS")
	return [commentID, chrName, comment]


# uiguild.py:1519 GuildWindow.RefreshGuildBoardPage
func RefreshGuildBoardPage():
	if self.isLoaded == 0:
		return

	var page = self.pageWindow["BOARD"]
	self.BOARD_LINE_MAX_NUM = 12
	var lineIndex = 0

	var commentCount = guild.GetGuildBoardCommentCount()
	for i in range(commentCount):
		var data = self.__GetGuildBoardCommentData(i)
		var chrName = data[1]
		var comment = data[2]

		if not comment:
			continue

		var slotList = page.boardDict[lineIndex]
		if "!" == comment[0]:
			slotList[0].Show()
			slotList[1].SetText(chrName)
			slotList[2].SetText(comment.substr(1))
		else:
			slotList[0].Hide()
			slotList[1].SetText(chrName)
			slotList[2].SetText(comment)

		lineIndex += 1

	for i in range(self.BOARD_LINE_MAX_NUM - lineIndex):
		var slotList = page.boardDict[lineIndex + i]
		slotList[0].Hide()
		slotList[1].SetText("")
		slotList[2].SetText("")


# uiguild.py:1557 GuildWindow.RefreshGuildMemberPage
func RefreshGuildMemberPage():
	if self.isLoaded == 0:
		return

	var page = self.pageWindow["MEMBER"]
	var count = guild.GetMemberCount()
	if count > MEMBER_LINE_COUNT:
		page.scrollBar.SetMiddleBarSize(float(MEMBER_LINE_COUNT) / float(count))
		page.scrollBar.Show()
	else:
		page.scrollBar.Hide()
	self.RefreshGuildMemberPageGradeComboBox()
	self.RefreshGuildMemberPageMemberList()


# uiguild.py:1574 GuildWindow.RefreshGuildMemberPageMemberList
func RefreshGuildMemberPageMemberList():
	if self.isLoaded == 0:
		return

	var page = self.pageWindow["MEMBER"]
	for line in page.memberDict:
		var slotList = page.memberDict[line]
		var gradeComboBox = slotList[1]
		gradeComboBox.Disable()

		if not guild.IsMember(line):
			slotList[0].SetText("")
			slotList[2].SetText("")
			slotList[3].SetText("")
			slotList[4].SetText("")
			slotList[5].SetCheck(false)
			continue

		var mdata = self.GetMemberData(line)
		var pid = mdata[0]
		var m_name = mdata[1]
		var grade = mdata[2]
		var race = mdata[3]
		var level = mdata[4]
		var offer = mdata[5]
		var general = mdata[6]
		if pid < 0:
			continue

		var job = chr.RaceToJob(race)
		var guildExperienceSummary = guild.GetGuildExperienceSummary()
		var offerPercentage = 0
		if guildExperienceSummary > 0:
			offerPercentage = int(float(offer) / float(guildExperienceSummary) * 100.0)

		slotList[0].SetText(m_name)
		slotList[2].SetText(JOB_NAME.get(job, "?"))
		slotList[3].SetText(str(level))
		slotList[4].SetText(str(offerPercentage) + "%")
		slotList[5].SetCheck(general)
		if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
			if line > 0:
				gradeComboBox.SetCurrentItem(guild.GetGradeName(grade))
			else:
				gradeComboBox.SetCurrentItem(uiScriptLocale.Get("GUILD_INFO_MASTER_VALUE"))
		else:
			gradeComboBox.SetCurrentItem(guild.GetGradeName(grade))

		if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
			if guild.GetGradeName(grade) == "...":
				gradeComboBox.SetCurrentItem(uiScriptLocale.Get("GUILD_BANKINFO_NAME"))


# uiguild.py:1623 GuildWindow.RefreshGuildMemberPageGradeComboBox
func RefreshGuildMemberPageGradeComboBox():
	if self.isLoaded == 0:
		return

	var page = self.pageWindow["MEMBER"]
	self.CAN_CHANGE_GRADE_COUNT = 15 - 1
	for key in page.memberDict:
		var slotList = page.memberDict[key]
		var gradeComboBox = slotList[1]
		gradeComboBox.Disable()

		if not guild.IsMember(key):
			continue

		var mdata = self.GetMemberData(key)
		var pid = mdata[0]
		var grade = mdata[2]
		if pid < 0:
			continue

		gradeComboBox.ClearItem()
		for i in range(self.CAN_CHANGE_GRADE_COUNT):
			if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
				if guild.GetGradeName(i + 2) == "...":
					gradeComboBox.InsertItem(i + 2, uiScriptLocale.Get("GUILD_BANKINFO_NAME"))
				else:
					gradeComboBox.InsertItem(i + 2, guild.GetGradeName(i + 2))
			else:
				gradeComboBox.InsertItem(i + 2, guild.GetGradeName(i + 2))

		if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
			if guild.GetGradeName(grade) == "...":
				gradeComboBox.SetCurrentItem(uiScriptLocale.Get("GUILD_BANKINFO_NAME"))
			else:
				gradeComboBox.SetCurrentItem(guild.GetGradeName(grade))
		else:
			gradeComboBox.SetCurrentItem(guild.GetGradeName(grade))

		if 1 != grade:
			gradeComboBox.Enable()


# uiguild.py:1662 GuildWindow.RefreshGuildSkillPage
func RefreshGuildSkillPage():
	if self.isLoaded == 0:
		return

	var page = self.pageWindow["SKILL"]
	var dp = guild.GetDragonPowerPoint()
	var curPoint = dp[0]
	var maxPoint = max(dp[1], 1)
	page.gpValue.SetText(str(curPoint) + " / " + str(maxPoint))

	var percentage = (float(curPoint) / float(maxPoint) * 100.0) * (173.0 / 95.0)
	page.gpGauge.SetPercentage(int(percentage), 100)

	var skillPoint = guild.GetGuildSkillPoint()
	page.skillPoint.SetText(str(skillPoint))

	page.passiveSlot.HideAllSlotButton()
	page.activeSlot.HideAllSlotButton()

	var active_list = playerSettingModule.ACTIVE_GUILD_SKILL_INDEX_LIST
	for i in range(len(active_list)):
		var slotIndex = page.activeSlot.GetStartIndex() + i
		var skillIndex = active_list[i]
		var skillLevel = guild.GetSkillLevel(slotIndex)
		var skillMaxLevel = skill.GetSkillMaxLevel(skillIndex)

		page.activeSlot.SetSlotCount(slotIndex, skillLevel)

		if skillLevel <= 0:
			page.activeSlot.DisableCoverButton(slotIndex)
		else:
			page.activeSlot.EnableCoverButton(slotIndex)

			if skillPoint > 0:
				if skillLevel < skillMaxLevel:
					page.activeSlot.ShowSlotButton(slotIndex)


# uiguild.py:1716 GuildWindow.RefreshGuildGradePage
func RefreshGuildGradePage():
	if self.isLoaded == 0:
		return

	var page = self.pageWindow["GRADE"]
	for key in page.gradeDict:
		var slotList = page.gradeDict[key]
		var gdata = guild.GetGradeData(int(key))
		var g_name = gdata[0]
		var authority = gdata[1]

		if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
			if key > 1:
				if g_name == "...":
					slotList[GRADE_SLOT_NAME].SetText(uiScriptLocale.Get("GUILD_BANKINFO_NAME"))
				else:
					slotList[GRADE_SLOT_NAME].SetText(g_name)
			else:
				slotList[GRADE_SLOT_NAME].SetText(uiScriptLocale.Get("GUILD_INFO_MASTER_VALUE"))
		else:
			slotList[GRADE_SLOT_NAME].SetText(g_name)

		slotList[GRADE_ADD_MEMBER_AUTHORITY].SetCheck(authority & guild.AUTH_ADD_MEMBER)
		slotList[GRADE_REMOVE_MEMBER_AUTHORITY].SetCheck(authority & guild.AUTH_REMOVE_MEMBER)
		slotList[GRADE_NOTICE_AUTHORITY].SetCheck(authority & guild.AUTH_NOTICE)
		slotList[GRADE_SKILL_AUTHORITY].SetCheck(authority & guild.AUTH_SKILL)


# uiguild.py:1743 GuildWindow.__PopupMessage
func __PopupMessage(msg):
	self.popupMessage.SetText(msg)
	self.popupDialog.SetTop()
	self.popupDialog.Show()


# uiguild.py:1748 GuildWindow.__OnClickSelectGuildMarkButton
func __OnClickSelectGuildMarkButton():
	if guild.GetGuildLevel() < int(localeInfo.Get("GUILD_MARK_MIN_LEVEL")):
		self.__PopupMessage(localeInfo.Get("GUILD_MARK_NOT_ENOUGH_LEVEL"))
	elif not guild.MainPlayerHasAuthority(guild.AUTH_NOTICE):
		self.__PopupMessage(localeInfo.Get("GUILD_NO_NOTICE_PERMISSION"))
	else:
		self.markSelectDialog.Open()


# uiguild.py:1756 GuildWindow.__OnClickSelectGuildSymbolButton
func __OnClickSelectGuildSymbolButton():
	if guild.MainPlayerHasAuthority(guild.AUTH_NOTICE):
		self.symbolSelectDialog.Open()
	else:
		self.__PopupMessage(localeInfo.Get("GUILD_NO_NOTICE_PERMISSION"))


# uiguild.py:1762 GuildWindow.__OnClickDeclareWarButton
func __OnClickDeclareWarButton():
	var dlg = DeclareGuildWarDialog.new()
	dlg.Open()
	self.inputDialog = dlg


# uiguild.py:1767 GuildWindow.__OnSelectMark
func __OnSelectMark(markFileName):
	var ret = net.UploadMark("upload/" + markFileName)
	if net.ERROR_MARK_UPLOAD_NEED_RECONNECT == ret:
		self.__PopupMessage(localeInfo.Get("UPLOAD_MARK_UPLOAD_NEED_RECONNECT"))
	return ret


# uiguild.py:1777 GuildWindow.__OnSelectSymbol
func __OnSelectSymbol(symbolFileName):
	net.UploadSymbol("upload/" + symbolFileName)


# uiguild.py:1780 GuildWindow.__OnClickOfferButton
func __OnClickOfferButton():
	var curEXP = int(player.GetStatus(player.EXP)) & 0xFFFFFFFF
	if curEXP <= 100:
		self.__PopupMessage(localeInfo.Get("GUILD_SHORT_EXP"))
		return
	if self.offerDialog:
		self.offerDialog.Open(curEXP, 100)


# uiguild.py:1790 GuildWindow.__OnClickDepositButton
func __OnClickDepositButton():
	var dlg = uiPickMoney.PickMoneyDialog.new()
	dlg.LoadDialog()
	dlg.SetMax(6)
	dlg.SetTitleName(localeInfo.Get("GUILD_DEPOSIT"))
	dlg.SetAcceptEvent(self.OnDeposit)
	dlg.Open(player.GetMoney())
	self.moneyDialog = dlg


# uiguild.py:1799 GuildWindow.__OnClickWithdrawButton
func __OnClickWithdrawButton():
	var dlg = uiPickMoney.PickMoneyDialog.new()
	dlg.LoadDialog()
	dlg.SetMax(6)
	dlg.SetTitleName(localeInfo.Get("GUILD_WITHDRAW"))
	dlg.SetAcceptEvent(self.OnWithdraw)
	dlg.Open(guild.GetGuildMoney())
	self.moneyDialog = dlg


# uiguild.py:1808 GuildWindow.__OnBlock
func __OnBlock():
	var p = uiCommon.PopupDialog.new()
	p.SetText(localeInfo.Get("NOT_YET_SUPPORT"))
	p.SetAcceptEvent(self.__OnClosePopupDialog)
	p.Open()
	self.popup = p


# uiguild.py:1815 GuildWindow.__OnClosePopupDialog
func __OnClosePopupDialog():
	self.popup = null


# uiguild.py:1818 GuildWindow.OnDeposit
func OnDeposit(money):
	net.SendGuildDepositMoneyPacket(money)


# uiguild.py:1821 GuildWindow.OnWithdraw
func OnWithdraw(money):
	net.SendGuildWithdrawMoneyPacket(money)


# uiguild.py:1824 GuildWindow.OnOffer
func OnOffer(exp_val):
	net.SendGuildOfferPacket(exp_val)


# uiguild.py:1828 GuildWindow.OnPostComment
func OnPostComment():
	var text = self.commentSlot.GetText()
	if not text:
		return false
	net.SendGuildPostCommentPacket(text.substr(0, 50))
	self.commentSlot.SetText("")
	return true


# uiguild.py:1838 GuildWindow.OnDeleteComment
func OnDeleteComment(index):
	var data = self.__GetGuildBoardCommentData(index)
	net.SendGuildDeleteCommentPacket(data[0])


# uiguild.py:1843 GuildWindow.OnRefreshComments
func OnRefreshComments():
	net.SendGuildRefreshCommentsPacket(0)


# uiguild.py:1846 GuildWindow.OnKeyDownInBoardPage
func OnKeyDownInBoardPage(key):
	if key == 63:
		self.OnRefreshComments()
	return true


# uiguild.py:1853 GuildWindow.OnChangeMemberGrade
func OnChangeMemberGrade(lineIndex, gradeNumber):
	var PID = guild.MemberIndexToPID(lineIndex + self.memberLinePos)
	net.SendGuildChangeMemberGradePacket(PID, gradeNumber)


# uiguild.py:1857 GuildWindow.OnEnableGeneral
func OnEnableGeneral(lineIndex):
	if not guild.IsMember(lineIndex):
		return
	var mdata = self.GetMemberData(lineIndex)
	var pid = mdata[0]
	var general = mdata[6]
	if pid < 0:
		return
	net.SendGuildChangeMemberGeneralPacket(pid, 1 - general)


# uiguild.py:1868 GuildWindow.OnOpenChangeGradeName
func OnOpenChangeGradeName(arg):
	self.changeGradeNameDialog.SetGradeNumber(arg)
	self.changeGradeNameDialog.Open()


# uiguild.py:1872 GuildWindow.OnChangeGradeName
func OnChangeGradeName():
	self.changeGradeNameDialog.Hide()
	var gradeNumber = self.changeGradeNameDialog.GetGradeNumber()
	var gradeName = self.changeGradeNameDialog.GetGradeName()

	if len(gradeName) == 0:
		gradeName = localeInfo.Get("GUILD_DEFAULT_GRADE")

	net.SendGuildChangeGradeNamePacket(gradeNumber, gradeName)
	return true


# uiguild.py:1883 GuildWindow.OnCheckAuthority
func OnCheckAuthority(argIndex, argAuthority):
	var gdata = guild.GetGradeData(argIndex)
	var authority = gdata[1]
	net.SendGuildChangeGradeAuthorityPacket(argIndex, authority ^ argAuthority)


# uiguild.py:1887 GuildWindow.OnScrollMemberLine
func OnScrollMemberLine():
	var scrollBar = self.pageWindow["MEMBER"].scrollBar
	var pos = scrollBar.GetPos()

	var count = guild.GetMemberCount()
	var newLinePos = int(float(count - MEMBER_LINE_COUNT) * pos)

	if newLinePos != self.memberLinePos:
		self.memberLinePos = newLinePos
		self.RefreshGuildMemberPageMemberList()
		self.__CloseAllGuildMemberPageGradeComboBox()


# uiguild.py:1899 GuildWindow.GetMemberData
func GetMemberData(localPos):
	return guild.GetMemberData(localPos + self.memberLinePos)


# uiguild.py:1903 GuildWindow.__OnOpenHealGSPBoard
func __OnOpenHealGSPBoard():
	var dp = guild.GetDragonPowerPoint()
	var curPoint = dp[0]
	var maxPoint = dp[1]

	if maxPoint - curPoint <= 0:
		self.__PopupMessage(localeInfo.Get("GUILD_CANNOT_HEAL_GSP_ANYMORE"))
		return

	var dlg = uiPickMoney.PickMoneyDialog.new()
	dlg.LoadDialog()
	dlg.SetMax(9)
	dlg.SetTitleName(localeInfo.Get("GUILD_HEAL_GSP"))
	dlg.SetAcceptEvent(self.__OnOpenHealGSPQuestionDialog)
	dlg.Open(maxPoint - curPoint, 1)
	self.pickDialog = dlg


# uiguild.py:1919 GuildWindow.__OnOpenHealGSPQuestionDialog
func __OnOpenHealGSPQuestionDialog(healGSP):
	var money = healGSP * constInfo.GUILD_MONEY_PER_GSP

	var dlg = uiCommon.QuestionDialog.new()
	dlg.SetText(localeInfo.Get("GUILD_DO_YOU_HEAL_GSP") % [money, healGSP])
	dlg.SetAcceptEvent(self.__OnHealGSP)
	dlg.SetCancelEvent(self.__OnCloseQuestionDialog)
	dlg.SetWidth(400)
	dlg.Open()
	self._healGSP = healGSP
	self.questionDialog = dlg


# uiguild.py:1932 GuildWindow.__OnHealGSP
func __OnHealGSP():
	net.SendGuildChargeGSPPacket(self._healGSP)
	self.__OnCloseQuestionDialog()


# uiguild.py:1936 GuildWindow.__OnCloseQuestionDialog
func __OnCloseQuestionDialog():
	if self.questionDialog:
		self.questionDialog.Close()
	self.questionDialog = null


# uiguild.py:1941 GuildWindow.OnPickUpGuildSkill
func OnPickUpGuildSkill(skillSlotIndex, _slot_type):
	var mouseController = mouseModule.mouseController
	if not mouseController.isAttached():
		var skillIndex = player.GetSkillIndex(skillSlotIndex)
		var skillLevel = guild.GetSkillLevel(skillSlotIndex)

		if skill.CanUseSkill(skillIndex) and skillLevel > 0:
			if app.IsPressed(app.DIK_LCONTROL):
				player.RequestAddToEmptyLocalQuickSlot(player.SLOT_TYPE_SKILL, skillSlotIndex)
				return
			mouseController.AttachObject(self, player.SLOT_TYPE_SKILL, skillSlotIndex, skillIndex)
	else:
		mouseController.DeattachObject()


# uiguild.py:1962 GuildWindow.OnUseGuildSkill
func OnUseGuildSkill(slotNumber, _slot_type):
	var skillLevel = guild.GetSkillLevel(slotNumber)
	if skillLevel <= 0:
		return
	player.UseGuildSkill(slotNumber)


# uiguild.py:1971 GuildWindow.OnUpGuildSkill
func OnUpGuildSkill(slotNumber, _slot_type):
	var skillIndex = player.GetSkillIndex(slotNumber)
	net.SendChatPacket("/gskillup " + str(skillIndex))


# uiguild.py:1975 GuildWindow.OnUseSkill
func OnUseSkill(slotNumber, coolTime):
	if self.isLoaded == 0:
		return
	var page = self.pageWindow["SKILL"]
	if page.activeSlot.HasSlot(slotNumber):
		page.activeSlot.SetSlotCoolTime(slotNumber, coolTime)


# uiguild.py:1985 GuildWindow.OnStartGuildWar
func OnStartGuildWar(guildSelf, guildOpp):
	if self.isLoaded == 0:
		return
	if guild.GetGuildID() != guildSelf:
		return
	var guildName = guild.GetGuildName(guildOpp)
	for guildNameTextLine in self.enemyGuildNameList:
		if localeInfo.Get("GUILD_INFO_ENEMY_GUILD_EMPTY") == guildNameTextLine.GetText():
			guildNameTextLine.SetText(guildName)
			return


# uiguild.py:1999 GuildWindow.OnEndGuildWar
func OnEndGuildWar(guildSelf, guildOpp):
	if self.isLoaded == 0:
		return
	if guild.GetGuildID() != guildSelf:
		return
	var guildName = guild.GetGuildName(guildOpp)
	for guildNameTextLine in self.enemyGuildNameList:
		if guildName == guildNameTextLine.GetText():
			guildNameTextLine.SetText(localeInfo.Get("GUILD_INFO_ENEMY_GUILD_EMPTY"))
			return


# uiguild.py:2014 GuildWindow.OverInItem
func OverInItem(slotNumber, _slot_type):
	if mouseModule.mouseController.isAttached():
		return
	if null != self.tooltipSkill:
		var skillIndex = player.GetSkillIndex(slotNumber)
		var skillLevel = guild.GetSkillLevel(slotNumber)
		self.tooltipSkill.SetSkill(skillIndex, skillLevel)


# uiguild.py:2025 GuildWindow.OverOutItem
func OverOutItem():
	if null != self.tooltipSkill:
		self.tooltipSkill.HideToolTip()


# uiguild.py:2029 GuildWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
