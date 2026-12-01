extends "res://ui/ui/script_window.gd"
## Port of `TaskBar` from `client/root/uitaskbar.py:267`.


const BUTTON_CHARACTER = 0
const BUTTON_INVENTORY = 1
const BUTTON_MESSENGER = 2
const BUTTON_SYSTEM = 3
const BUTTON_CHAT = 4
const BUTTON_EXPAND = 4
const BUTTON_EXPAND_MONEY = 5

static var IS_EXPANDED = false

const MOUSE_BUTTON_LEFT = 0
const MOUSE_BUTTON_RIGHT = 1
const NONE = 255

const EVENT_MOVE = 0
const EVENT_ATTACK = 1
const EVENT_MOVE_AND_ATTACK = 2
const EVENT_CAMERA = 3
const EVENT_SKILL = 4
const EVENT_AUTO = 5

const GAUGE_WIDTH = 95
const GAUGE_HEIGHT = 13

const QUICKPAGE_NUMBER_FILENAME = [
	"d:/ymir work/ui/game/taskbar/1.sub",
	"d:/ymir work/ui/game/taskbar/2.sub",
	"d:/ymir work/ui/game/taskbar/3.sub",
	"d:/ymir work/ui/game/taskbar/4.sub",
]


# uitaskbar.py:300 TextToolTip
class TextToolTip extends "res://ui/ui/window.gd":

	var textLine = null

	func _init() -> void:
		super._init("TOP_MOST")
		textLine = ui.TextLine_.new()
		textLine.SetParent(self)
		textLine.SetHorizontalAlignCenter()
		textLine.SetOutline()
		textLine.Show()

	func SetText(text):
		textLine.SetText(text)

	func OnRender():
		var mpos = wndMgr.GetMousePosition()
		textLine.SetPosition(mpos[0], mpos[1] - 15)


# uitaskbar.py:321 SkillButton
class SkillButton extends "res://ui/ui/slot_window.gd":

	var event = null
	var arg = 0
	var slotIndex = 0
	var skillIndex = 0
	var tooltipSkill = null

	func _init() -> void:
		super._init()
		event = null
		arg = 0
		slotIndex = 0
		skillIndex = 0
		tooltipSkill = null

		var sIdx = 0
		wndMgr.SetSlotBaseImage(hWnd, "d:/ymir work/ui/public/slot_base.sub", 1.0, 1.0, 1.0, 1.0)
		wndMgr.AppendSlot(hWnd, sIdx, 0, 0, 32, 32)
		SetCoverButton(
			sIdx,
			"d:/ymir work/ui/public/slot_cover_button_01.sub",
			"d:/ymir work/ui/public/slot_cover_button_02.sub",
			"d:/ymir work/ui/public/slot_cover_button_03.sub",
			"d:/ymir work/ui/public/slot_cover_button_04.sub",
			true,
			false
		)
		SetSize(32, 32)

	func Destroy():
		if tooltipSkill != null and not UiUtil.eq(0, tooltipSkill):
			tooltipSkill.HideToolTip()

	func RefreshSkill():
		if 0 != slotIndex:
			SetSkill(slotIndex)

	func SetSkillToolTip(tooltip):
		tooltipSkill = tooltip

	func SetSkill(skillSlotNumber):
		var slotNumber = 0
		var sIdx = player.GetSkillIndex(skillSlotNumber)
		var skillGrade = player.GetSkillGrade(skillSlotNumber)
		var skillLevel = player.GetSkillLevel(skillSlotNumber)
		skillIndex = sIdx
		if 0 == skillIndex:
			ClearSlot(slotNumber)
			return

		slotIndex = skillSlotNumber
		SetSkillSlotNew(slotNumber, skillIndex, skillGrade, skillLevel)
		SetSlotCountNew(slotNumber, skillGrade, skillLevel)

		if player.IsSkillCoolTime(skillSlotNumber):
			var ct = player.GetSkillCoolTime(skillSlotNumber)
			SetSlotCoolTime(slotNumber, ct[0], ct[1])

		if player.IsSkillActive(skillSlotNumber):
			ActivateSlot(slotNumber)

	func SetSkillEvent(pEvent, pArg = 0):
		event = pEvent
		arg = pArg

	func GetSkillIndex():
		return skillIndex

	func GetSlotIndex():
		return slotIndex

	func Activate(coolTime):
		SetSlotCoolTime(0, coolTime)
		if skill.IsToggleSkill(skillIndex):
			ActivateSlot(0)

	func Deactivate():
		if skill.IsToggleSkill(skillIndex):
			DeactivateSlot(0)

	func OnOverInItem(_dummy, _bufNumber = 0, _ad = 0):
		if tooltipSkill != null and not UiUtil.eq(0, tooltipSkill):
			tooltipSkill.SetSkill(skillIndex)

	func OnOverOutItem():
		if tooltipSkill != null and not UiUtil.eq(0, tooltipSkill):
			tooltipSkill.HideToolTip()

	func OnSelectItemSlot(_dummy):
		if event != null and not UiUtil.eq(0, event):
			if not UiUtil.eq(0, arg):
				event.call(arg)
			else:
				event.call()


var quickPageNumImageBox = null
var tooltipItem = null
var tooltipSkill = null
var mouseModeButtonList = []
var tooltipHP = null
var tooltipSP = null
var tooltipST = null
var tooltipEXP = null
var skillCategoryNameList = ["ACTIVE_1", "ACTIVE_2", "ACTIVE_3"]
var skillPageStartSlotIndexDict = {
	"ACTIVE_1": 1,
	"ACTIVE_2": 21,
	"ACTIVE_3": 41,
}
var selectSkillButtonList = []
var IsActive = []
var lastUpdateQuickSlot = 0

var quickslot = []
var toggleButtonDict = {}
var expGauge = []
var newExpGauge = []
var curMouseModeButton = []
var curSkillButton = null
var mouseImage = null
var rampageGauge1 = null
var rampageGauge2 = null
var hpGauge = null
var mpGauge = null
var stGauge = null
var hpRecoveryGaugeBar = null
var spRecoveryGaugeBar = null
var hpGaugeBoard = null
var mpGaugeBoard = null
var stGaugeBoard = null
var expGaugeBoard = null
var wndGiftBox = null


# uitaskbar.py:414 __init__
func _init() -> void:
	super._init("TOP_MOST")
	quickPageNumImageBox = null
	tooltipItem = null
	tooltipSkill = null
	mouseModeButtonList = [ui.ScriptWindow.new("TOP_MOST"), ui.ScriptWindow.new("TOP_MOST")]

	tooltipHP = TextToolTip.new()
	tooltipHP.Show()
	tooltipSP = TextToolTip.new()
	tooltipSP.Show()
	tooltipST = TextToolTip.new()
	tooltipST.Show()
	tooltipEXP = TextToolTip.new()
	tooltipEXP.Show()

	selectSkillButtonList = []
	IsActive = []
	lastUpdateQuickSlot = 0
	SetWindowName("TaskBar")


# uitaskbar.py:450 LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	if constInfo.IN_GAME_SHOP_ENABLE:
		pyScrLoader.LoadScriptFile(self, str(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH")) + "TaskBar.py")
	else:
		pyScrLoader.LoadScriptFile(self, "UIScript/TaskBar.py")
	pyScrLoader.LoadScriptFile(mouseModeButtonList[MOUSE_BUTTON_LEFT], "UIScript/MouseButtonWindow.py")
	pyScrLoader.LoadScriptFile(mouseModeButtonList[MOUSE_BUTTON_RIGHT], "UIScript/RightMouseButtonWindow.py")

	quickslot = [GetChild("quick_slot_1"), GetChild("quick_slot_2")]
	for slot in quickslot:
		slot.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
		slot.SetSelectEmptySlotEvent(Callable(self, "SelectEmptyQuickSlot"))
		slot.SetSelectItemSlotEvent(Callable(self, "SelectItemQuickSlot"))
		slot.SetUnselectItemSlotEvent(Callable(self, "UnselectItemQuickSlot"))
		slot.SetOverInItemEvent(Callable(self, "OverInItem"))
		slot.SetOverOutItemEvent(Callable(self, "OverOutItem"))

	toggleButtonDict = {}
	toggleButtonDict[BUTTON_CHARACTER] = GetChild("CharacterButton")
	toggleButtonDict[BUTTON_INVENTORY] = GetChild("InventoryButton")
	toggleButtonDict[BUTTON_MESSENGER] = GetChild("MessengerButton")
	toggleButtonDict[BUTTON_SYSTEM] = GetChild("SystemButton")
	if constInfo.ENABLE_EXPANDED_MONEY_TASKBAR:
		toggleButtonDict[BUTTON_EXPAND_MONEY] = GetChild("ExpandMoneyButton")

	if IsChild("ChatButton"):
		toggleButtonDict[BUTTON_CHAT] = GetChild("ChatButton")
	else:
		toggleButtonDict[BUTTON_EXPAND] = GetChild("ExpandButton")
		IS_EXPANDED = true

	if localeInfo.IsARABIC():
		var systemButton = toggleButtonDict[BUTTON_SYSTEM]
		if systemButton.ToolTipText != null:
			var tpos = systemButton.ToolTipText.GetLocalPosition()
			var tw = systemButton.ToolTipText.GetWidth()
			systemButton.ToolTipText.SetPosition(-tw / 2, tpos[1])

	expGauge = [
		GetChild("EXPGauge_01"),
		GetChild("EXPGauge_02"),
		GetChild("EXPGauge_03"),
		GetChild("EXPGauge_04"),
	]
	for exp in expGauge:
		exp.SetSize(0, 0)

	if app.ENABLE_CONQUEROR_LEVEL:
		newExpGauge = [
			GetChild("NewExpGauge_01"),
			GetChild("NewExpGauge_02"),
			GetChild("NewExpGauge_03"),
			GetChild("NewExpGauge_04"),
		]
		for newExp in newExpGauge:
			newExp.SetSize(0, 0)
			newExp.Hide()

	quickPageNumImageBox = GetChild("QuickPageNumber")
	GetChild("QuickPageUpButton").SetEvent(Callable(self, "__OnClickQuickPageUpButton"))
	GetChild("QuickPageDownButton").SetEvent(Callable(self, "__OnClickQuickPageDownButton"))

	var mouseLeftButtonModeButton = GetChild("LeftMouseButton")
	var mouseRightButtonModeButton = GetChild("RightMouseButton")
	mouseLeftButtonModeButton.SetEvent(Callable(self, "ToggleLeftMouseButtonModeWindow"))
	mouseRightButtonModeButton.SetEvent(Callable(self, "ToggleRightMouseButtonModeWindow"))
	curMouseModeButton = [mouseLeftButtonModeButton, mouseRightButtonModeButton]

	var localRight = mouseRightButtonModeButton.GetLocalPosition()
	curSkillButton = SkillButton.new()
	curSkillButton.SetParent(self)
	curSkillButton.SetPosition(localRight[0], 3)
	curSkillButton.SetSkillEvent(Callable(self, "ToggleRightMouseButtonModeWindow"))
	curSkillButton.Hide()

	var leftPos = mouseLeftButtonModeButton.GetGlobalPosition()
	var rightPos = mouseRightButtonModeButton.GetGlobalPosition()
	var leftModeButtonList = mouseModeButtonList[MOUSE_BUTTON_LEFT]
	leftModeButtonList.SetPosition(leftPos[0], leftPos[1] - leftModeButtonList.GetHeight() - 5)
	var rightModeButtonList = mouseModeButtonList[MOUSE_BUTTON_RIGHT]
	rightModeButtonList.SetPosition(rightPos[0] - rightModeButtonList.GetWidth() + 32, rightPos[1] - rightModeButtonList.GetHeight() - 5)
	rightModeButtonList.GetChild("button_skill").SetEvent(Callable(self, "SelectMouseButtonEvent").bind(MOUSE_BUTTON_RIGHT, EVENT_SKILL))
	rightModeButtonList.GetChild("button_skill").Hide()

	mouseImage = ui.ImageBox.new("TOP_MOST")
	mouseImage.AddFlag("float")
	mouseImage.LoadImage("d:/ymir work/ui/game/taskbar/mouse_button_camera_01.sub")
	mouseImage.SetPosition(rightPos[0], wndMgr.GetScreenHeight() - 34)
	mouseImage.Hide()

	var wndLeft = mouseModeButtonList[MOUSE_BUTTON_LEFT]
	wndLeft.GetChild("button_move_and_attack").SetEvent(Callable(self, "SelectMouseButtonEvent").bind(MOUSE_BUTTON_LEFT, EVENT_MOVE_AND_ATTACK))
	wndLeft.GetChild("button_auto_attack").SetEvent(Callable(self, "SelectMouseButtonEvent").bind(MOUSE_BUTTON_LEFT, EVENT_AUTO))
	wndLeft.GetChild("button_camera").SetEvent(Callable(self, "SelectMouseButtonEvent").bind(MOUSE_BUTTON_LEFT, EVENT_CAMERA))

	var wndRight = mouseModeButtonList[MOUSE_BUTTON_RIGHT]
	wndRight.GetChild("button_move_and_attack").SetEvent(Callable(self, "SelectMouseButtonEvent").bind(MOUSE_BUTTON_RIGHT, EVENT_MOVE_AND_ATTACK))
	wndRight.GetChild("button_camera").SetEvent(Callable(self, "SelectMouseButtonEvent").bind(MOUSE_BUTTON_RIGHT, EVENT_CAMERA))

	if constInfo.IN_GAME_SHOP_ENABLE:
		rampageGauge1 = GetChild("RampageGauge")
		rampageGauge1.SetMouseOverInEvent(Callable(self, "__RampageGauge_OverIn"))
		rampageGauge2 = GetChild("RampageGauge2")
		rampageGauge2.SetMouseOverOutEvent(Callable(self, "__RampageGauge_OverOut"))
		rampageGauge2.SetMouseLeftButtonUpEvent(Callable(self, "__RampageGauge_Click"))
		__RampageGauge_OverOut()

	hpGauge = GetChild("HPGauge")
	mpGauge = GetChild("SPGauge")
	stGauge = GetChild("STGauge")
	hpRecoveryGaugeBar = GetChild("HPRecoveryGaugeBar")
	spRecoveryGaugeBar = GetChild("SPRecoveryGaugeBar")

	hpGaugeBoard = GetChild("HPGauge_Board")
	mpGaugeBoard = GetChild("SPGauge_Board")
	stGaugeBoard = GetChild("STGauge_Board")
	expGaugeBoard = GetChild("EXP_Gauge_Board")

	__LoadMouseSettings()
	RefreshStatus()
	RefreshQuickSlot()


# uitaskbar.py:599 __RampageGauge_OverIn
func __RampageGauge_OverIn():
	rampageGauge2.Show()
	rampageGauge1.Hide()


# uitaskbar.py:604 __RampageGauge_OverOut
func __RampageGauge_OverOut():
	rampageGauge2.Hide()
	rampageGauge1.Show()


# uitaskbar.py:609 __RampageGauge_Click
func __RampageGauge_Click():
	net.SendChatPacket("/in_game_mall")
	# Defect: uitaskbar.py:612 called self.wndGiftBox.Hide() when wndGiftBox init was commented out
	if wndGiftBox != null:
		wndGiftBox.Hide()
	dbg.TraceError("ItemShop button: constInfo.ITEMSHOP undefined in Reference client (ADR-0008 Defect)")


# uitaskbar.py:617 __LoadMouseSettings
func __LoadMouseSettings():
	var ok = uiTaskBar.LoadMouseButtonSettings()
	var settings = uiTaskBar.GetMouseButtonSettings()
	if not ok or not __IsInSafeMouseButtonSettingRange(settings[0]) or not __IsInSafeMouseButtonSettingRange(settings[1]):
		uiTaskBar.InitMouseButtonSettings(EVENT_MOVE_AND_ATTACK, EVENT_CAMERA)
		settings = uiTaskBar.GetMouseButtonSettings()
	SelectMouseButtonEvent(MOUSE_BUTTON_LEFT, settings[0])
	SelectMouseButtonEvent(MOUSE_BUTTON_RIGHT, settings[1])


# uitaskbar.py:639 __IsInSafeMouseButtonSettingRange
func __IsInSafeMouseButtonSettingRange(arg):
	return arg >= EVENT_MOVE and arg <= EVENT_AUTO


# uitaskbar.py:642 Destroy
func Destroy():
	Hide()
	uiTaskBar.SaveMouseButtonSettings()
	ClearDictionary()
	if len(mouseModeButtonList) >= 2:
		mouseModeButtonList[0].ClearDictionary()
		mouseModeButtonList[1].ClearDictionary()
	mouseModeButtonList = []
	curMouseModeButton = []
	curSkillButton = null
	IsActive = []
	selectSkillButtonList = []

	expGauge = []
	if app.ENABLE_CONQUEROR_LEVEL:
		newExpGauge = []
	hpGauge = null
	mpGauge = null
	stGauge = null
	hpRecoveryGaugeBar = null
	spRecoveryGaugeBar = null

	tooltipItem = null
	tooltipSkill = null
	quickslot = []
	toggleButtonDict = {}
	hpGaugeBoard = null
	mpGaugeBoard = null
	stGaugeBoard = null
	expGaugeBoard = null
	tooltipHP = null
	tooltipSP = null
	tooltipST = null
	tooltipEXP = null
	mouseImage = null
	if hWnd != null:
		wndMgr.Destroy(hWnd)
		hWnd = null

# uitaskbar.py:682 __OnClickQuickPageUpButton
func __OnClickQuickPageUpButton():
	player.SetQuickPage(player.GetQuickPage() - 1)


# uitaskbar.py:685 __OnClickQuickPageDownButton
func __OnClickQuickPageDownButton():
	player.SetQuickPage(player.GetQuickPage() + 1)


# uitaskbar.py:688 SetToggleButtonEvent
func SetToggleButtonEvent(eButton, kEventFunc):
	toggleButtonDict[eButton].SetEvent(kEventFunc)


# uitaskbar.py:691 SetItemToolTip
func SetItemToolTip(pTooltipItem):
	tooltipItem = pTooltipItem


# uitaskbar.py:694 SetSkillToolTip
func SetSkillToolTip(pTooltipSkill):
	tooltipSkill = pTooltipSkill
	curSkillButton.SetSkillToolTip(tooltipSkill)


# uitaskbar.py:699 ShowMouseImage
func ShowMouseImage():
	mouseImage.SetTop()
	mouseImage.Show()


# uitaskbar.py:703 HideMouseImage
func HideMouseImage():
	player.SetQuickCameraMode(false)
	mouseImage.Hide()


# uitaskbar.py:708 RefreshStatus
func RefreshStatus():
	var curHP = player.GetStatus(player.HP)
	var maxHP = player.GetStatus(player.MAX_HP)
	var curSP = player.GetStatus(player.SP)
	var maxSP = player.GetStatus(player.MAX_SP)
	var curEXP
	var nextEXP
	if app.ENABLE_CONQUEROR_LEVEL and player.GetStatus(player.POINT_CONQUEROR_LEVEL) > 0:
		curEXP = int(player.GetStatus(player.POINT_CONQUEROR_EXP)) & 0xFFFFFFFF
		nextEXP = int(player.GetStatus(player.POINT_CONQUEROR_NEXT_EXP)) & 0xFFFFFFFF
	else:
		curEXP = int(player.GetStatus(player.EXP)) & 0xFFFFFFFF
		nextEXP = int(player.GetStatus(player.NEXT_EXP)) & 0xFFFFFFFF
	var recoveryHP = player.GetStatus(player.HP_RECOVERY)
	var recoverySP = player.GetStatus(player.SP_RECOVERY)

	RefreshStamina()
	SetHP(curHP, recoveryHP, maxHP)
	SetSP(curSP, recoverySP, maxSP)
	SetExperience(curEXP, nextEXP)


# uitaskbar.py:732 RefreshStamina
func RefreshStamina():
	var curST = player.GetStatus(player.STAMINA)
	var maxST = player.GetStatus(player.MAX_STAMINA)
	SetST(curST, maxST)


# uitaskbar.py:737 RefreshSkill
func RefreshSkill():
	curSkillButton.RefreshSkill()
	for button in selectSkillButtonList:
		button.RefreshSkill()


# uitaskbar.py:742 SetHP
func SetHP(curPoint, recoveryPoint, maxPoint):
	curPoint = mini(curPoint, maxPoint)
	if maxPoint > 0:
		hpGauge.SetPercentage(curPoint, maxPoint)
		tooltipHP.SetText("%s : %d / %d" % [localeInfo.Get("TASKBAR_HP"), curPoint, maxPoint])
		if 0 == recoveryPoint:
			hpRecoveryGaugeBar.Hide()
		else:
			var destPoint = mini(maxPoint, curPoint + recoveryPoint)
			var newWidth = int(GAUGE_WIDTH * (float(destPoint) / float(maxPoint)))
			hpRecoveryGaugeBar.SetSize(newWidth, GAUGE_HEIGHT)
			hpRecoveryGaugeBar.Show()


# uitaskbar.py:756 SetSP
func SetSP(curPoint, recoveryPoint, maxPoint):
	curPoint = mini(curPoint, maxPoint)
	if maxPoint > 0:
		mpGauge.SetPercentage(curPoint, maxPoint)
		tooltipSP.SetText("%s : %d / %d" % [localeInfo.Get("TASKBAR_SP"), curPoint, maxPoint])
		if 0 == recoveryPoint:
			spRecoveryGaugeBar.Hide()
		else:
			var destPoint = mini(maxPoint, curPoint + recoveryPoint)
			var newWidth = int(GAUGE_WIDTH * (float(destPoint) / float(maxPoint)))
			spRecoveryGaugeBar.SetSize(newWidth, GAUGE_HEIGHT)
			spRecoveryGaugeBar.Show()


# uitaskbar.py:770 SetST
func SetST(curPoint, maxPoint):
	curPoint = mini(curPoint, maxPoint)
	if maxPoint > 0:
		stGauge.SetPercentage(curPoint, maxPoint)
		tooltipST.SetText("%s : %d / %d" % [localeInfo.Get("TASKBAR_ST"), curPoint, maxPoint])


# uitaskbar.py:776 SetExperience
func SetExperience(curPoint, maxPoint):
	curPoint = mini(curPoint, maxPoint)
	curPoint = maxi(curPoint, 0)
	maxPoint = maxi(maxPoint, 0)

	var quarterPoint = maxPoint / 4
	var FullCount = 0
	if 0 != quarterPoint:
		FullCount = mini(4, curPoint / quarterPoint)

	if app.ENABLE_CONQUEROR_LEVEL:
		if player.GetStatus(player.POINT_CONQUEROR_LEVEL) > 0:
			for i in range(4):
				expGauge[i].Hide()
				newExpGauge[i].Hide()
			for i in range(FullCount):
				newExpGauge[i].SetRenderingRect(0.0, 0.0, 0.0, 0.0)
				newExpGauge[i].Show()
			if 0 != quarterPoint and FullCount < 4:
				var pct = float(curPoint % quarterPoint) / float(quarterPoint) - 1.0
				newExpGauge[FullCount].SetRenderingRect(0.0, pct, 0.0, 0.0)
				newExpGauge[FullCount].Show()
			tooltipEXP.SetText("%s : %.2f%%" % [localeInfo.Get("TASKBAR_EXP"), float(curPoint) / maxf(1.0, float(maxPoint)) * 100.0])
			return
		else:
			for i in range(4):
				newExpGauge[i].Hide()

	for i in range(4):
		expGauge[i].Hide()
	for i in range(FullCount):
		expGauge[i].SetRenderingRect(0.0, 0.0, 0.0, 0.0)
		expGauge[i].Show()
	if 0 != quarterPoint and FullCount < 4:
		var pct = float(curPoint % quarterPoint) / float(quarterPoint) - 1.0
		expGauge[FullCount].SetRenderingRect(0.0, pct, 0.0, 0.0)
		expGauge[FullCount].Show()

	tooltipEXP.SetText("%s : %.2f%%" % [localeInfo.Get("TASKBAR_EXP"), float(curPoint) / maxf(1.0, float(maxPoint)) * 100.0])


# uitaskbar.py:828 RefreshQuickSlot
func RefreshQuickSlot():
	var pageNum = player.GetQuickPage()
	if pageNum >= 0 and pageNum < len(QUICKPAGE_NUMBER_FILENAME):
		quickPageNumImageBox.LoadImage(QUICKPAGE_NUMBER_FILENAME[pageNum])

	var startNumber = 0
	for slot in quickslot:
		for i in range(4):
			var slotNumber = i + startNumber
			var qs = player.GetLocalQuickSlot(slotNumber)
			var qType = qs[0]
			var qPos = qs[1]

			if player.SLOT_TYPE_NONE == qType:
				slot.ClearSlot(slotNumber)
				continue

			if player.SLOT_TYPE_INVENTORY == qType:
				var itemIndex = player.GetItemIndex(qPos)
				var itemCount = player.GetItemCount(qPos)
				if itemCount <= 1:
					itemCount = 0

				if constInfo.IS_AUTO_POTION(itemIndex):
					var metin0 = player.GetItemMetinSocket(qPos, 0)
					if 0 != int(metin0):
						if not IsActive.has(slotNumber):
							slot.ActivateSlot(slotNumber)
							IsActive.append(slotNumber)
					else:
						slot.DeactivateSlot(slotNumber)
						IsActive.erase(slotNumber)
				else:
					IsActive.erase(slotNumber)

				slot.SetItemSlot(slotNumber, itemIndex, itemCount)

			elif player.SLOT_TYPE_SKILL == qType:
				var skillIndex = player.GetSkillIndex(qPos)
				if 0 == skillIndex:
					slot.ClearSlot(slotNumber)
					continue

				var skillType = skill.GetSkillType(skillIndex)
				var skillGrade = 0
				var skillLevel = 0
				if skill.SKILL_TYPE_GUILD == skillType:
					skillGrade = 0
					skillLevel = guild.GetSkillLevel(qPos)
				else:
					skillGrade = player.GetSkillGrade(qPos)
					skillLevel = player.GetSkillLevel(qPos)

				slot.SetSkillSlotNew(slotNumber, skillIndex, skillGrade, skillLevel)
				slot.SetSlotCountNew(slotNumber, skillGrade, skillLevel)
				slot.SetCoverButton(slotNumber)

				if player.IsSkillCoolTime(qPos):
					var ct = player.GetSkillCoolTime(qPos)
					slot.SetSlotCoolTime(slotNumber, ct[0], ct[1])

				if player.IsSkillActive(qPos):
					if not IsActive.has(slotNumber):
						slot.ActivateSlot(slotNumber)
						IsActive.append(slotNumber)
				else:
					if IsActive.has(slotNumber):
						slot.DeactivateSlot(slotNumber)
						IsActive.erase(slotNumber)

			elif player.SLOT_TYPE_EMOTION == qType:
				slot.SetEmotionSlot(slotNumber, qPos)
				slot.SetCoverButton(slotNumber)
				slot.SetSlotCount(slotNumber, 0)

		slot.RefreshSlot()
		startNumber += 4


# uitaskbar.py:920 canAddQuickSlot
func canAddQuickSlot(pType, slotNumber):
	if player.SLOT_TYPE_INVENTORY == pType:
		var itemIndex = player.GetItemIndex(slotNumber)
		return item.CanAddToQuickSlotItem(itemIndex)
	return true


# uitaskbar.py:929 AddQuickSlot
func AddQuickSlot(localSlotIndex):
	var mc = mouseModule.mouseController
	var AttachedSlotType = mc.GetAttachedType()
	var AttachedSlotNumber = mc.GetAttachedSlotNumber()
	var AttachedItemIndex = mc.GetAttachedItemIndex()

	if player.SLOT_TYPE_QUICK_SLOT == AttachedSlotType:
		player.RequestMoveGlobalQuickSlotToLocalQuickSlot(AttachedSlotNumber, localSlotIndex)
	elif player.SLOT_TYPE_EMOTION == AttachedSlotType:
		player.RequestAddLocalQuickSlot(localSlotIndex, AttachedSlotType, AttachedItemIndex)
	elif canAddQuickSlot(AttachedSlotType, AttachedSlotNumber):
		player.RequestAddLocalQuickSlot(localSlotIndex, AttachedSlotType, AttachedSlotNumber)

	mc.DeattachObject()
	RefreshQuickSlot()


# uitaskbar.py:949 SelectEmptyQuickSlot
func SelectEmptyQuickSlot(slotIndex):
	if mouseModule.mouseController.isAttached():
		AddQuickSlot(slotIndex)


# uitaskbar.py:954 SelectItemQuickSlot
func SelectItemQuickSlot(localQuickSlotIndex):
	var mc = mouseModule.mouseController
	if mc.isAttached():
		AddQuickSlot(localQuickSlotIndex)
	else:
		var globalQuickSlotIndex = player.LocalQuickSlotIndexToGlobalQuickSlotIndex(localQuickSlotIndex)
		mc.AttachObject(self, player.SLOT_TYPE_QUICK_SLOT, globalQuickSlotIndex, globalQuickSlotIndex)


# uitaskbar.py:963 UnselectItemQuickSlot
func UnselectItemQuickSlot(localSlotIndex):
	var mc = mouseModule.mouseController
	if not mc.isAttached():
		player.RequestUseLocalQuickSlot(localSlotIndex)
		return
	else:
		mc.DeattachObject()
		return


# uitaskbar.py:974 OnUseSkill
func OnUseSkill(usedSlotIndex, coolTime):
	var slotIndex = 0
	if usedSlotIndex == curSkillButton.GetSlotIndex():
		curSkillButton.Activate(coolTime)

	for slotWindow in quickslot:
		for i in range(4):
			var qs = player.GetLocalQuickSlot(slotIndex)
			if qs[0] == player.SLOT_TYPE_SKILL and usedSlotIndex == qs[1]:
				slotWindow.SetSlotCoolTime(slotIndex, coolTime)
				return
			slotIndex += 1


# uitaskbar.py:997 OnActivateSkill
func OnActivateSkill(usedSlotIndex):
	var slotIndex = 0
	if usedSlotIndex == curSkillButton.GetSlotIndex():
		curSkillButton.Deactivate()

	for slotWindow in quickslot:
		for i in range(4):
			var qs = player.GetLocalQuickSlot(slotIndex)
			if qs[0] == player.SLOT_TYPE_SKILL and usedSlotIndex == qs[1]:
				slotWindow.ActivateSlot(slotIndex)
				return
			slotIndex += 1


# uitaskbar.py:1018 OnDeactivateSkill
func OnDeactivateSkill(usedSlotIndex):
	var slotIndex = 0
	if usedSlotIndex == curSkillButton.GetSlotIndex():
		curSkillButton.Deactivate()

	for slotWindow in quickslot:
		for i in range(4):
			var qs = player.GetLocalQuickSlot(slotIndex)
			if qs[0] == player.SLOT_TYPE_SKILL and usedSlotIndex == qs[1]:
				slotWindow.DeactivateSlot(slotIndex)
				return
			slotIndex += 1


# uitaskbar.py:1040 OverInItem
func OverInItem(slotNumber):
	if mouseModule.mouseController.isAttached():
		return

	var qs = player.GetLocalQuickSlot(slotNumber)
	var qType = qs[0]
	var qPos = qs[1]

	if player.SLOT_TYPE_INVENTORY == qType:
		tooltipItem.SetInventoryItem(qPos)
		tooltipSkill.HideToolTip()
	elif player.SLOT_TYPE_SKILL == qType:
		var skillIndex = player.GetSkillIndex(qPos)
		var skillType = skill.GetSkillType(skillIndex)
		var skillGrade = 0
		var skillLevel = 0
		if skill.SKILL_TYPE_GUILD == skillType:
			skillGrade = 0
			skillLevel = guild.GetSkillLevel(qPos)
		else:
			skillGrade = player.GetSkillGrade(qPos)
			skillLevel = player.GetSkillLevel(qPos)
		tooltipSkill.SetSkillNew(qPos, skillIndex, skillGrade, skillLevel)
		tooltipItem.HideToolTip()


# uitaskbar.py:1067 OverOutItem
func OverOutItem():
	if tooltipItem != null and not UiUtil.eq(0, tooltipItem):
		tooltipItem.HideToolTip()
	if tooltipSkill != null and not UiUtil.eq(0, tooltipSkill):
		tooltipSkill.HideToolTip()


# uitaskbar.py:1073 OnUpdate
func OnUpdate():
	if app.GetGlobalTime() - lastUpdateQuickSlot > 500:
		lastUpdateQuickSlot = app.GetGlobalTime()
		RefreshQuickSlot()

	if hpGaugeBoard.IsIn():
		tooltipHP.Show()
	else:
		tooltipHP.Hide()

	if mpGaugeBoard.IsIn():
		tooltipSP.Show()
	else:
		tooltipSP.Hide()

	if stGaugeBoard.IsIn():
		tooltipST.Show()
	else:
		tooltipST.Hide()

	if expGaugeBoard.IsIn():
		tooltipEXP.Show()
	else:
		tooltipEXP.Hide()


# uitaskbar.py:1099 ToggleLeftMouseButtonModeWindow
func ToggleLeftMouseButtonModeWindow():
	var wndMouseButtonMode = mouseModeButtonList[MOUSE_BUTTON_LEFT]
	if wndMouseButtonMode.IsShow():
		wndMouseButtonMode.Hide()
	else:
		wndMouseButtonMode.Show()


# uitaskbar.py:1110 ToggleRightMouseButtonModeWindow
func ToggleRightMouseButtonModeWindow():
	var wndMouseButtonMode = mouseModeButtonList[MOUSE_BUTTON_RIGHT]
	if wndMouseButtonMode.IsShow():
		wndMouseButtonMode.Hide()
		CloseSelectSkill()
	else:
		wndMouseButtonMode.Show()
		OpenSelectSkill()


# uitaskbar.py:1123 OpenSelectSkill
func OpenSelectSkill():
	var PAGE_SLOT_COUNT = 6
	var sbPos = curSkillButton.GetGlobalPosition()
	var xSkillButton = sbPos[0]
	var y = sbPos[1] - (37 + 32 + 1)

	for key in skillCategoryNameList:
		var appendCount = 0
		var startNumber = skillPageStartSlotIndexDict[key]
		var x = xSkillButton
		for i in range(PAGE_SLOT_COUNT):
			var skillIndex = player.GetSkillIndex(startNumber + i)
			var skillLevel = player.GetSkillLevel(startNumber + i)
			if 0 == skillIndex or 0 == skillLevel:
				continue
			if skill.IsStandingSkill(skillIndex):
				continue

			var skillButton = SkillButton.new()
			skillButton.SetSkill(startNumber + i)
			skillButton.SetPosition(x, y)
			skillButton.SetSkillEvent(Callable(self, "CloseSelectSkill"), startNumber + i + 1)
			skillButton.SetSkillToolTip(tooltipSkill)
			skillButton.SetTop()
			skillButton.Show()
			selectSkillButtonList.append(skillButton)

			appendCount += 1
			x -= 32
		if appendCount > 0:
			y -= 32


# uitaskbar.py:1167 CloseSelectSkill
func CloseSelectSkill(slotIndex = -1):
	mouseModeButtonList[MOUSE_BUTTON_RIGHT].Hide()
	for button in selectSkillButtonList:
		button.Destroy()
	selectSkillButtonList = []

	if -1 != slotIndex:
		curSkillButton.Show()
		curMouseModeButton[MOUSE_BUTTON_RIGHT].Hide()
		player.SetMouseFunc(player.MBT_RIGHT, player.MBF_SKILL)
		player.ChangeCurrentSkillNumberOnly(slotIndex - 1)
	else:
		curSkillButton.Hide()
		curMouseModeButton[MOUSE_BUTTON_RIGHT].Show()


# uitaskbar.py:1184 SelectMouseButtonEvent
func SelectMouseButtonEvent(pDir, pEvent):
	uiTaskBar.SetMouseButtonSetting(pDir, pEvent)

	CloseSelectSkill()
	mouseModeButtonList[pDir].Hide()

	var btn = null
	var mType = NONE
	var mFunc = NONE
	var tooltip_text = ""

	if MOUSE_BUTTON_LEFT == pDir:
		mType = player.MBT_LEFT
	elif MOUSE_BUTTON_RIGHT == pDir:
		mType = player.MBT_RIGHT

	if EVENT_MOVE == pEvent:
		btn = mouseModeButtonList[pDir].GetChild("button_move")
		mFunc = player.MBF_MOVE
		tooltip_text = localeInfo.Get("TASKBAR_MOVE")
	elif EVENT_ATTACK == pEvent:
		btn = mouseModeButtonList[pDir].GetChild("button_attack")
		mFunc = player.MBF_ATTACK
		tooltip_text = localeInfo.Get("TASKBAR_ATTACK")
	elif EVENT_AUTO == pEvent:
		btn = mouseModeButtonList[pDir].GetChild("button_auto_attack")
		mFunc = player.MBF_AUTO
		tooltip_text = localeInfo.Get("TASKBAR_AUTO")
	elif EVENT_MOVE_AND_ATTACK == pEvent:
		btn = mouseModeButtonList[pDir].GetChild("button_move_and_attack")
		mFunc = player.MBF_SMART
		tooltip_text = localeInfo.Get("TASKBAR_ATTACK")
	elif EVENT_CAMERA == pEvent:
		btn = mouseModeButtonList[pDir].GetChild("button_camera")
		mFunc = player.MBF_CAMERA
		tooltip_text = localeInfo.Get("TASKBAR_CAMERA")
	elif EVENT_SKILL == pEvent:
		btn = mouseModeButtonList[pDir].GetChild("button_skill")
		mFunc = player.MBF_SKILL
		tooltip_text = localeInfo.Get("TASKBAR_SKILL")

	if btn != null:
		curMouseModeButton[pDir].SetToolTipText(tooltip_text, 0, -18)
		curMouseModeButton[pDir].SetUpVisual(btn.GetUpVisualFileName())
		curMouseModeButton[pDir].SetOverVisual(btn.GetOverVisualFileName())
		curMouseModeButton[pDir].SetDownVisual(btn.GetDownVisualFileName())
		curMouseModeButton[pDir].Show()

	player.SetMouseFunc(mType, mFunc)


# uitaskbar.py:1235 OnChangeCurrentSkill
func OnChangeCurrentSkill(skillSlotNumber):
	curSkillButton.SetSkill(skillSlotNumber)
	curSkillButton.Show()
	curMouseModeButton[MOUSE_BUTTON_RIGHT].Hide()
