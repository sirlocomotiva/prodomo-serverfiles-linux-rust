# Port of `client/root/uiparty.py` class `PartyMemberInfoBoard` (line 11).
extends "res://ui/ui/script_window.gd"


static var BOARD_WIDTH = 106
static var BOARD_COLOR = 0
static var GAUGE_OUT_LINE_COLOR = 0
static var LINK_COLOR = 0
static var UNLINK_COLOR = 0

const PARTY_AFFECT_EXPERIENCE = 0
const PARTY_AFFECT_ATTACKER = 1
const PARTY_AFFECT_TANKER = 2
const PARTY_AFFECT_BUFFER = 3
const PARTY_AFFECT_SKILL_MASTER = 4
const PARTY_AFFECT_BERSERKER = 5
const PARTY_AFFECT_DEFENDER = 6
const PARTY_AFFECT_INCREASE_AREA_150 = 7
const PARTY_AFFECT_INCREASE_AREA_200 = 8

static var AFFECT_STRING_DICT = {}

const PARTY_SKILL_HEAL = 1
const PARTY_SKILL_WARP = 2
const MEMBER_BUTTON_NORMAL = 10
const MEMBER_BUTTON_WARP = 11
const MEMBER_BUTTON_EXPEL = 12
const MEMBER_BUTTON_PATH = "d:/ymir work/ui/game/windows/"

static var MEMBER_BUTTON_IMAGE_FILE_NAME_DICT = {}
static var STATE_NAME_DICT = {}
static var _statics_ready = false

var pid = null
var vid = null
var partyAffectImageList = []
var stateButtonDict = {}
var affectValueDict = {}
var state = -1
var isShowStateButton = false

var nameTextLine = null
var gauge = null
var stateButton = null
var affectToolTip = null
var leaderButton = null
var attackerButton = null
var tankerButton = null


static func _ensure_statics():
	if _statics_ready:
		return
	_statics_ready = true
	BOARD_WIDTH = 130 if localeInfo.IsJAPAN() else 106
	BOARD_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 0.5)
	GAUGE_OUT_LINE_COLOR = grp.GenerateColor(1.0, 1.0, 1.0, 0.3)
	LINK_COLOR = grp.GenerateColor(0.7607, 0.7607, 0.7607, 1.0)
	UNLINK_COLOR = grp.GenerateColor(0.5, 0.5, 0.5, 1.0)
	AFFECT_STRING_DICT = {
		PARTY_AFFECT_EXPERIENCE: localeInfo.Get("PARTY_BONUS_EXP"),
		PARTY_AFFECT_ATTACKER: localeInfo.Get("PARTY_BONUS_ATTACKER"),
		PARTY_AFFECT_TANKER: localeInfo.Get("PARTY_BONUS_TANKER"),
		PARTY_AFFECT_BUFFER: localeInfo.Get("PARTY_BONUS_BUFFER"),
		PARTY_AFFECT_SKILL_MASTER: localeInfo.Get("PARTY_BONUS_SKILL_MASTER"),
		PARTY_AFFECT_BERSERKER: localeInfo.Get("PARTY_BONUS_BERSERKER"),
		PARTY_AFFECT_DEFENDER: localeInfo.Get("PARTY_BONUS_DEFENDER"),
		PARTY_AFFECT_INCREASE_AREA_150: localeInfo.Get("PARTY_INCREASE_AREA_150"),
		PARTY_AFFECT_INCREASE_AREA_200: localeInfo.Get("PARTY_INCREASE_AREA_200"),
	}
	MEMBER_BUTTON_IMAGE_FILE_NAME_DICT = {
		player.PARTY_STATE_LEADER: "party_state_leader",
		player.PARTY_STATE_ATTACKER: "party_state_attacker",
		player.PARTY_STATE_BERSERKER: "party_state_berserker",
		player.PARTY_STATE_TANKER: "party_state_tanker",
		player.PARTY_STATE_DEFENDER: "party_state_defender",
		player.PARTY_STATE_BUFFER: "party_state_buffer",
		player.PARTY_STATE_SKILL_MASTER: "party_state_skill_master",
		MEMBER_BUTTON_NORMAL: "party_state_normal",
		MEMBER_BUTTON_WARP: "party_skill_warp",
		MEMBER_BUTTON_EXPEL: "party_expel",
	}
	STATE_NAME_DICT = {
		player.PARTY_STATE_ATTACKER: localeInfo.Get("PARTY_SET_ATTACKER"),
		player.PARTY_STATE_BERSERKER: localeInfo.Get("PARTY_SET_BERSERKER"),
		player.PARTY_STATE_TANKER: localeInfo.Get("PARTY_SET_TANKER"),
		player.PARTY_STATE_DEFENDER: localeInfo.Get("PARTY_SET_DEFENDER"),
		player.PARTY_STATE_BUFFER: localeInfo.Get("PARTY_SET_BUFFER"),
		player.PARTY_STATE_SKILL_MASTER: localeInfo.Get("PARTY_SET_SKILL_MASTER"),
	}


# uiparty.py:68 PartyMemberInfoBoard.__init__
func _init():
	_ensure_statics()
	super._init()

	self.pid = null
	self.vid = null
	self.partyAffectImageList = []
	self.stateButtonDict = {}
	self.affectValueDict = {}
	self.state = -1
	self.isShowStateButton = false

	self.__LoadBoard()
	self.__CreateAffectToolTip()
	self.__CreateStateButton()
	self.Show()


# uiparty.py:89 PartyMemberInfoBoard.__LoadBoard
func __LoadBoard():
	var pyScrLoader = ui.UILayoutLoader.new()
	if localeInfo.IsJAPAN():
		pyScrLoader.LoadScriptFile(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "PartyMemberInfoBoard.py")
	else:
		pyScrLoader.LoadScriptFile(self, "UIScript/PartyMemberInfoBoard.py")

	self.nameTextLine = self.GetChild("NamePrint")
	self.gauge = self.GetChild("Gauge")
	self.stateButton = self.GetChild("StateButton")
	self.partyAffectImageList.append(self.GetChild("ExperienceImage"))
	self.partyAffectImageList.append(self.GetChild("AttackerImage"))
	self.partyAffectImageList.append(self.GetChild("DefenderImage"))
	self.partyAffectImageList.append(self.GetChild("BufferImage"))
	self.partyAffectImageList.append(self.GetChild("SkillMasterImage"))
	self.partyAffectImageList.append(self.GetChild("TimeBonusImage"))
	self.partyAffectImageList.append(self.GetChild("RegenBonus"))
	self.partyAffectImageList.append(self.GetChild("IncreaseArea150"))
	self.partyAffectImageList.append(self.GetChild("IncreaseArea200"))
	self.stateButton.SetEvent(self.OnMouseLeftButtonDown)

	self.__SetAffectsMouseEvent()
	self.__HideAllAffects()


# uiparty.py:121 PartyMemberInfoBoard.Destroy
func Destroy():
	self.ClearDictionary()
	self.nameTextLine = null
	self.gauge = null
	self.stateButton = null
	self.partyAffectImageList = []
	self.stateButtonDict = {}

	self.leaderButton = null
	self.attackerButton = null
	self.tankerButton = null

	self.Hide()


# uiparty.py:135 PartyMemberInfoBoard.__SetAffectsMouseEvent
func __SetAffectsMouseEvent():
	for i in range(len(self.partyAffectImageList)):
		self.partyAffectImageList[i].SAFE_SetStringEvent("MOUSE_OVER_IN", self.OnAffectOverIn, i)
		self.partyAffectImageList[i].SAFE_SetStringEvent("MOUSE_OVER_OUT", self.OnAffectOverOut, i)


# uiparty.py:141 PartyMemberInfoBoard.__HideAllAffects
func __HideAllAffects():
	for img in self.partyAffectImageList:
		img.Hide()


# uiparty.py:145 PartyMemberInfoBoard.__CreateAffectToolTip
func __CreateAffectToolTip():
	var tip = uiToolTip.ToolTip.new(220)
	tip.Hide()
	self.affectToolTip = tip


# uiparty.py:150 PartyMemberInfoBoard.__CreateStateButton
func __CreateStateButton():
	for key in MEMBER_BUTTON_IMAGE_FILE_NAME_DICT:
		if key == player.PARTY_STATE_LEADER:
			continue
		var img_name = MEMBER_BUTTON_IMAGE_FILE_NAME_DICT[key]
		var button = ui.Button_.new()
		button.SetUpVisual(MEMBER_BUTTON_PATH + img_name + "_01.sub")
		button.SetOverVisual(MEMBER_BUTTON_PATH + img_name + "_02.sub")
		button.SetDownVisual(MEMBER_BUTTON_PATH + img_name + "_03.sub")
		button.Hide()
		self.stateButtonDict[key] = button

	for st in STATE_NAME_DICT:
		var st_name = STATE_NAME_DICT[st]
		var button = self.stateButtonDict[st]
		button.SetToolTipText(st_name)
		button.SetEvent(self.OnSelectState, st)

	self.stateButtonDict[MEMBER_BUTTON_NORMAL].SetEvent(self.OnSelectState, -1)
	self.stateButtonDict[MEMBER_BUTTON_NORMAL].SetToolTipText(localeInfo.Get("PARTY_SET_NORMAL"))
	self.stateButtonDict[MEMBER_BUTTON_WARP].SetEvent(self.OnWarp)
	self.stateButtonDict[MEMBER_BUTTON_WARP].SetToolTipText(localeInfo.Get("PARTY_RECALL_MEMBER"))
	self.stateButtonDict[MEMBER_BUTTON_EXPEL].SetToolTipText(localeInfo.Get("TARGET_BUTTON_EXCLUDE"))
	self.stateButtonDict[MEMBER_BUTTON_EXPEL].SetEvent(self.OnExpel)


# uiparty.py:173 PartyMemberInfoBoard.__GetPartySkillLevel
func __GetPartySkillLevel():
	var slotIndex = player.GetSkillSlotIndex(player.SKILL_INDEX_TONGSOL)
	var skillGrade = player.GetSkillGrade(slotIndex)
	var skillLevel = player.GetSkillLevel(slotIndex)
	return skillLevel + skillGrade * 20


# uiparty.py:179 PartyMemberInfoBoard.__AppendStateButton
func __AppendStateButton(x, y, st):
	var button
	if st == self.state:
		button = self.stateButtonDict[MEMBER_BUTTON_NORMAL]
	else:
		button = self.stateButtonDict[st]
	button.SetPosition(x, y)
	button.Show()


# uiparty.py:188 PartyMemberInfoBoard.__ShowStateButton
func __ShowStateButton():
	self.isShowStateButton = true

	var pos = self.GetGlobalPosition()
	var xPos = pos[0] + 110
	var y = pos[1]

	var skillLevel = self.__GetPartySkillLevel()

	if skillLevel >= 10:
		self.__AppendStateButton(xPos, y, player.PARTY_STATE_ATTACKER)
		xPos += 23
	if skillLevel >= 20:
		self.__AppendStateButton(xPos, y, player.PARTY_STATE_BERSERKER)
		xPos += 23
	if skillLevel >= 20:
		self.__AppendStateButton(xPos, y, player.PARTY_STATE_TANKER)
		xPos += 23
	if skillLevel >= 25:
		self.__AppendStateButton(xPos, y, player.PARTY_STATE_BUFFER)
		xPos += 23
	if skillLevel >= 35:
		self.__AppendStateButton(xPos, y, player.PARTY_STATE_SKILL_MASTER)
		xPos += 23
	if skillLevel >= 40:
		self.__AppendStateButton(xPos, y, player.PARTY_STATE_DEFENDER)
		xPos += 23

	if self.stateButtonDict.has(MEMBER_BUTTON_EXPEL):
		var button = self.stateButtonDict[MEMBER_BUTTON_EXPEL]
		button.SetPosition(xPos, y)
		button.Show()
		xPos += 23


# uiparty.py:241 PartyMemberInfoBoard.__HideStateButton
func __HideStateButton():
	self.isShowStateButton = false
	for button in self.stateButtonDict.values():
		button.Hide()


# uiparty.py:246 PartyMemberInfoBoard.__GetAffectNumber
# Defect: Reference client passed list instead of len(list) to xrange.
func __GetAffectNumber(img):
	for i in range(len(self.partyAffectImageList)):
		if img == self.partyAffectImageList[i]:
			return i
	return -1


# uiparty.py:253 PartyMemberInfoBoard.SetCharacterName
func SetCharacterName(char_name):
	self.nameTextLine.SetText(char_name)


# uiparty.py:256 PartyMemberInfoBoard.GetCharacterName
func GetCharacterName():
	return self.nameTextLine.GetText()


# uiparty.py:259 PartyMemberInfoBoard.SetCharacterPID
func SetCharacterPID(new_pid):
	self.pid = new_pid


# uiparty.py:262 PartyMemberInfoBoard.SetCharacterVID
func SetCharacterVID(new_vid):
	self.vid = new_vid


# uiparty.py:265 PartyMemberInfoBoard.GetCharacterPID
func GetCharacterPID():
	return self.pid


# uiparty.py:268 PartyMemberInfoBoard.GetCharacterVID
func GetCharacterVID():
	return self.vid


# uiparty.py:271 PartyMemberInfoBoard.SetCharacterHP
func SetCharacterHP(hpPercentage):
	hpPercentage = max(0, hpPercentage)
	self.gauge.SetPercentage(hpPercentage, 100)


# uiparty.py:275 PartyMemberInfoBoard.SetCharacterState
func SetCharacterState(new_state):
	if self.state == new_state:
		return

	self.state = new_state
	self.stateButton.Show()

	var img_name = MEMBER_BUTTON_IMAGE_FILE_NAME_DICT[MEMBER_BUTTON_NORMAL]
	if MEMBER_BUTTON_IMAGE_FILE_NAME_DICT.has(new_state):
		img_name = MEMBER_BUTTON_IMAGE_FILE_NAME_DICT[new_state]

	self.stateButton.SetUpVisual(MEMBER_BUTTON_PATH + img_name + "_01.sub")
	self.stateButton.SetOverVisual(MEMBER_BUTTON_PATH + img_name + "_02.sub")
	self.stateButton.SetDownVisual(MEMBER_BUTTON_PATH + img_name + "_03.sub")


# uiparty.py:291 PartyMemberInfoBoard.SetAffect
func SetAffect(affectSlotIndex, affectValue):
	if affectSlotIndex >= len(self.partyAffectImageList):
		return

	if affectValue > 0:
		self.partyAffectImageList[affectSlotIndex].Show()
	else:
		self.partyAffectImageList[affectSlotIndex].Hide()

	self.affectValueDict[affectSlotIndex] = affectValue


# uiparty.py:303 PartyMemberInfoBoard.Link
func Link():
	self.nameTextLine.SetPackedFontColor(LINK_COLOR)
	self.gauge.Show()


# uiparty.py:307 PartyMemberInfoBoard.Unlink
func Unlink():
	self.vid = null
	self.nameTextLine.SetPackedFontColor(UNLINK_COLOR)
	self.gauge.Hide()
	self.__HideAllAffects()


# uiparty.py:313 PartyMemberInfoBoard.OnSelectState
func OnSelectState(new_state):
	self.__HideStateButton()
	if new_state <= 0:
		net.SendPartySetStatePacket(self.pid, self.state, false)
	else:
		if self.state <= 0:
			net.SendPartySetStatePacket(self.pid, new_state, true)
		else:
			net.SendPartySetStatePacket(self.pid, self.state, false)
			net.SendPartySetStatePacket(self.pid, new_state, true)


# uiparty.py:328 PartyMemberInfoBoard.OnWarp
func OnWarp():
	self.__HideStateButton()
	if self.vid:
		net.SendPartyUseSkillPacket(PARTY_SKILL_WARP, self.vid)


# uiparty.py:334 PartyMemberInfoBoard.OnExpel
func OnExpel():
	self.__HideStateButton()
	if not self.pid:
		return
	net.SendPartyRemovePacket(self.pid)


# uiparty.py:341 PartyMemberInfoBoard.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	if self.vid:
		player.SetTarget(self.vid)
		player.OpenCharacterMenu(self.vid)

		if mouseModule.mouseController.isAttached():
			var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
			net.SendExchangeStartPacket(self.vid)
			net.SendExchangeItemAddPacket(attachedSlotPos, 0)
			mouseModule.mouseController.DeattachObject()
			return

	if player.IsPartyLeader(player.GetMainCharacterIndex()):
		if player.PARTY_STATE_LEADER != self.state:
			if self.isShowStateButton:
				self.__HideStateButton()
			else:
				self.__ShowStateButton()


# uiparty.py:363 PartyMemberInfoBoard.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if self.vid:
		player.SetTarget(self.vid)
		player.OpenCharacterMenu(self.vid)

		if mouseModule.mouseController.isAttached():
			var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
			net.SendExchangeStartPacket(self.vid)
			net.SendExchangeItemAddPacket(attachedSlotPos, 0)
			mouseModule.mouseController.DeattachObject()


# uiparty.py:375 PartyMemberInfoBoard.OnMouseRightButtonDown
func OnMouseRightButtonDown():
	self.OnMouseLeftButtonDown()


# uiparty.py:378 PartyMemberInfoBoard.OnAffectOverIn
func OnAffectOverIn(index):
	if not AFFECT_STRING_DICT.has(index):
		return
	if not self.affectValueDict.has(index):
		return
	if not self.affectToolTip:
		return

	var pos = self.GetGlobalPosition()
	var fn = AFFECT_STRING_DICT[index]
	var title = fn.call(self.affectValueDict[index]) if fn is Callable else str(fn)
	self.affectToolTip.ClearToolTip()
	self.affectToolTip.SetTitle(title)
	self.affectToolTip.SetToolTipPosition(pos[0] + index * 12, pos[1] + 11)
	self.affectToolTip.ShowToolTip()


# uiparty.py:392 PartyMemberInfoBoard.OnAffectOverOut
func OnAffectOverOut(_index):
	if self.affectToolTip:
		self.affectToolTip.HideToolTip()
