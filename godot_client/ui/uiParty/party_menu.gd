# Port of `client/root/uiparty.py` class `PartyMenu` (line 395).
extends "res://ui/ui/thin_board.gd"

const PartyMemberInfoBoard = preload("res://ui/uiParty/party_member_info_board.gd")


var BUTTON_NAME = []
var buttonDict = {}
var distributionMode = 0
var isLeader = false
var showingButtonList = []
var modeButtonList = {}
var modeTitle = null


# uiparty.py:399 PartyMenu.__init__
func _init():
	super._init()
	self.BUTTON_NAME = [
		localeInfo.Get("PARTY_HEAL_ALL_MEMBER"),
		localeInfo.Get("PARTY_BREAK_UP"),
		localeInfo.Get("PARTY_LEAVE"),
	]
	self.buttonDict = {}
	self.distributionMode = 0
	self.isLeader = false
	self.showingButtonList = []
	self.modeButtonList = {}
	self.__CreateButtons()
	self.__CreateModeButtons()


# uiparty.py:411 PartyMenu.Destroy
func Destroy():
	self.buttonDict = {}
	self.showingButtonList = []
	self.modeButtonList = {}


# uiparty.py:416 PartyMenu.__CreateModeButtons
func __CreateModeButtons():
	self.modeTitle = ui.MakeTextLine(self)
	self.modeTitle.SetText(localeInfo.Get("PARTY_EXP_DISTRIBUTION_MODE"))

	self.modeButtonList = {}

	var level = ui.RadioButton.new()
	level.SetParent(self)
	level.SetWindowHorizontalAlignCenter()
	level.SetEvent(self.OnClickEXPLevel)
	level.SetUpVisual("d:/ymir work/ui/public/large_button_01.sub")
	level.SetOverVisual("d:/ymir work/ui/public/large_button_02.sub")
	level.SetDownVisual("d:/ymir work/ui/public/large_button_03.sub")
	level.SetText(localeInfo.Get("PARTY_EXP_DISTRIBUTION_MODE_LEVEL"))
	level.SetToolTipText(localeInfo.Get("PARTY_EXP_DISTRIBUTION_MODE_LEVEL_TOOLTIP"), 70)
	level.Show()
	self.modeButtonList[player.PARTY_EXP_NON_DISTRIBUTION] = level

	var parity = ui.RadioButton.new()
	parity.SetParent(self)
	parity.SetWindowHorizontalAlignCenter()
	parity.SetEvent(self.OnClickEXPDistributeParity)
	parity.SetUpVisual("d:/ymir work/ui/public/large_button_01.sub")
	parity.SetOverVisual("d:/ymir work/ui/public/large_button_02.sub")
	parity.SetDownVisual("d:/ymir work/ui/public/large_button_03.sub")
	parity.SetText(localeInfo.Get("PARTY_EXP_DISTRIBUTION_MODE_PARITY"))
	parity.SetToolTipText(localeInfo.Get("PARTY_EXP_DISTRIBUTION_MODE_PARITY_TOOLTIP"), 70)
	parity.Show()
	self.modeButtonList[player.PARTY_EXP_DISTRIBUTION_PARITY] = parity

	self.ChangePartyParameter(self.distributionMode)


# uiparty.py:449 PartyMenu.__CreateButtons
func __CreateButtons():
	for btn_name in self.BUTTON_NAME:
		var button = ui.Button_.new()
		button.SetParent(self)
		button.SetWindowHorizontalAlignCenter()
		button.SetToolTipText(btn_name)
		self.buttonDict[btn_name] = button

	var heal_key = localeInfo.Get("PARTY_HEAL_ALL_MEMBER")
	self.buttonDict[heal_key].SetEvent(self.OnPartyUseSkill)
	self.buttonDict[heal_key].SetUpVisual("d:/ymir work/ui/game/windows/Party_Skill_Heal_01.sub")
	self.buttonDict[heal_key].SetOverVisual("d:/ymir work/ui/game/windows/Party_Skill_Heal_02.sub")
	self.buttonDict[heal_key].SetDownVisual("d:/ymir work/ui/game/windows/Party_Skill_Heal_03.sub")

	var breakup_key = localeInfo.Get("PARTY_BREAK_UP")
	self.buttonDict[breakup_key].SetEvent(net.SendPartyExitPacket)
	self.buttonDict[breakup_key].SetUpVisual("d:/ymir work/ui/game/windows/Party_Disband_01.sub")
	self.buttonDict[breakup_key].SetOverVisual("d:/ymir work/ui/game/windows/Party_Disband_02.sub")
	self.buttonDict[breakup_key].SetDownVisual("d:/ymir work/ui/game/windows/Party_Disband_03.sub")

	var leave_key = localeInfo.Get("PARTY_LEAVE")
	self.buttonDict[leave_key].SetEvent(net.SendPartyExitPacket)
	self.buttonDict[leave_key].SetUpVisual("d:/ymir work/ui/game/windows/Party_Exit_01.sub")
	self.buttonDict[leave_key].SetOverVisual("d:/ymir work/ui/game/windows/Party_Exit_02.sub")
	self.buttonDict[leave_key].SetDownVisual("d:/ymir work/ui/game/windows/Party_Exit_03.sub")


# uiparty.py:473 PartyMenu.__ClearShowingButtons
func __ClearShowingButtons():
	self.showingButtonList = []


# uiparty.py:476 PartyMenu.__ArrangeButtons
func __ArrangeButtons():
	const STEP_SIZE = 37
	var showingButtonCount = len(self.showingButtonList)
	var xPos = (showingButtonCount - 1) * UiUtil.div(-STEP_SIZE, 2)
	for button in self.showingButtonList:
		button.SetPosition(xPos, 15)
		button.Show()
		xPos += 37

	var yPos = 85
	for button in self.modeButtonList.values():
		button.SetPosition(0, yPos)
		yPos += 25

	self.UpdateRect()


# uiparty.py:494 PartyMenu.__ShowButton
func __ShowButton(btn_name):
	if not self.buttonDict.has(btn_name):
		return
	self.showingButtonList.append(self.buttonDict[btn_name])
	self.__ArrangeButtons()


# uiparty.py:501 PartyMenu.__HideButton
func __HideButton(btn_name):
	if not self.buttonDict.has(btn_name):
		return
	var searchingButton = self.buttonDict[btn_name]
	searchingButton.Hide()
	self.showingButtonList.erase(searchingButton)
	self.__ArrangeButtons()


# uiparty.py:513 PartyMenu.ShowLeaderButton
func ShowLeaderButton():
	self.isLeader = true
	self.__ClearShowingButtons()
	self.__ShowButton(localeInfo.Get("PARTY_BREAK_UP"))


# uiparty.py:518 PartyMenu.ShowMemberButton
func ShowMemberButton():
	self.isLeader = false
	self.__ClearShowingButtons()
	self.__ShowButton(localeInfo.Get("PARTY_LEAVE"))


# uiparty.py:523 PartyMenu.OnPartyUseSkill
func OnPartyUseSkill():
	net.SendPartyUseSkillPacket(PartyMemberInfoBoard.PARTY_SKILL_HEAL, 0)
	self.__HideButton(localeInfo.Get("PARTY_HEAL_ALL_MEMBER"))


# uiparty.py:527 PartyMenu.PartyHealReady
func PartyHealReady():
	self.__ShowButton(localeInfo.Get("PARTY_HEAL_ALL_MEMBER"))


# uiparty.py:530 PartyMenu.__UpAllModeButtons
func __UpAllModeButtons():
	for button in self.modeButtonList.values():
		button.SetUp()


# uiparty.py:534 PartyMenu.__SetModeButton
func __SetModeButton(mode):
	self.__UpAllModeButtons()
	self.modeButtonList[mode].Down()
	self.distributionMode = mode


# uiparty.py:539 PartyMenu.OnClickEXPLevel
func OnClickEXPLevel():
	self.__SetModeButton(self.distributionMode)
	if self.isLeader:
		net.SendPartyParameterPacket(player.PARTY_EXP_NON_DISTRIBUTION)


# uiparty.py:544 PartyMenu.OnClickEXPDistributeParity
func OnClickEXPDistributeParity():
	self.__SetModeButton(self.distributionMode)
	if self.isLeader:
		net.SendPartyParameterPacket(player.PARTY_EXP_DISTRIBUTION_PARITY)


# uiparty.py:549 PartyMenu.ChangePartyParameter
func ChangePartyParameter(new_distributionMode):
	if self.modeButtonList.has(new_distributionMode):
		self.__SetModeButton(new_distributionMode)
