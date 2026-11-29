class_name uiBiologistRenewal
## Port of `client/root/uibiologistrenewal.py` (godot_client/PORTING.md).

const dictFlowers = { # uibiologistrenewal.py:17
	0: 15,
	1: 45,
}


# uibiologistrenewal.py:22 CalculateTimeLeft
static func CalculateTimeLeft(seconds):
	var sec = int(seconds)
	var m = sec / 60
	var s = sec % 60
	var h = m / 60
	m = m % 60
	return "%dh %dm %ds" % [h, m, s]


# uibiologistrenewal.py:31 BiologistWindow
class BiologistWindow extends ui.ScriptWindow:
	var dialog_question
	var popup_dialog
	var tooltip_item
	var reward_value
	var buttonSlot
	var buttonFlowers
	var time_out
	var board
	var attachedBoard
	var wndItem
	var objectNameValue
	var rewardTitle
	var timeOutValue
	var attachedTimeControl
	var boardTimeControl
	var checkBoxChance
	var checkBoxBookTime

	# uibiologistrenewal.py:32 BiologistWindow.__init__
	func _init():
		super._init()
		self.dialog_question = uiCommon.QuestionDialog.new()
		self.popup_dialog = uiCommon.PopupDialog.new()
		self.tooltip_item = uiToolTip.ItemToolTip.new()
		if self.tooltip_item:
			self.tooltip_item.Hide()
		self.reward_value = []
		self.buttonSlot = []
		self.buttonFlowers = []

		self.time_out = 0
		self.LoadWindow()

	# uibiologistrenewal.py:45 BiologistWindow.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uibiologistrenewal.py:48 BiologistWindow.Destroy
	func Destroy():
		self.ClearDictionary()

	# uibiologistrenewal.py:51 BiologistWindow.LoadWindow
	func LoadWindow():
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "uiscript/biologistwindowrenewal.py")

		self.board = self.GetChild("board")
		self.attachedBoard = self.GetChild("AttachedBoard")
		self.wndItem = self.GetChild("ItemSlot")
		self.objectNameValue = self.GetChild("ObjectNameValue")
		self.rewardTitle = self.GetChild("RewardTitle")
		self.timeOutValue = self.GetChild("TimeOutValue")
		self.attachedTimeControl = self.GetChild("AttachedTimeControl")
		self.boardTimeControl = self.GetChild("BoardTimeControl")
		self.boardTimeControl.Hide()

		for i in range(3):
			self.reward_value.append(self.GetChild("RewardValue%d" % i))

		self.GetChild("board").SetCloseEvent(Callable(self, "Close"))
		self.GetChild("AcceptButton").SetEvent(Callable(self, "__OnClickAcceptButton"))
		self.GetChild("TimeButton").SetEvent(Callable(self, "__OnClickTimeButtonButton"))

		self.wndItem.SetOverInItemEvent(Callable(self, "__OnOverInItem"))
		self.wndItem.SetOverOutItemEvent(Callable(self, "__OnOverOutItem"))

		for i in range(0, 3):
			var yPos = 200 + i * 22
			var btnSlot = ui.MakeButton(self, 25, yPos, "", "d:/ymir work/ui/public/biologist_system/", "btn_reward_default.png", "btn_reward_over.png", "btn_reward_default.png")
			btnSlot.Hide()
			btnSlot.SetEvent(Callable(self, "__OnClickSelectAffect"), i)
			self.buttonSlot.append(btnSlot)

		for i in range(0, 2):
			var yPos = 59 + i * 61
			var btnFlower = ui.MakeButton(self.attachedTimeControl, 4, yPos, "", "d:/ymir work/ui/public/biologist_system/", "flowers_btn_01.png", "flowers_btn_02.png", "flowers_btn_01.png")
			btnFlower.Hide()
			btnFlower.SetEvent(Callable(self, "__OnClickFlowersButton"), i)
			self.buttonFlowers.append(btnFlower)

		self.checkBoxChance = ui.CheckBoxBiologist.new()
		self.checkBoxChance.SetParent(self.attachedBoard)
		self.checkBoxChance.SetPosition(89, 50)
		self.checkBoxChance.SetEvent(Callable(self, "__CheckBoxChance"), "ON_CHECK", true)
		self.checkBoxChance.SetEvent(Callable(self, "__CheckBoxChance"), "ON_UNCKECK", false)
		self.checkBoxChance.SetCheckStatus(constInfo.BIOLOGIST_CHECKBOX_ELIXIR)
		self.checkBoxChance.Show()

		self.checkBoxBookTime = ui.CheckBoxBiologist.new()
		self.checkBoxBookTime.SetParent(self.attachedBoard)
		self.checkBoxBookTime.SetPosition(143, 50)
		self.checkBoxBookTime.SetEvent(Callable(self, "__CheckBoxBookTime"), "ON_CHECK", true)
		self.checkBoxBookTime.SetEvent(Callable(self, "__CheckBoxBookTime"), "ON_UNCKECK", false)
		self.checkBoxBookTime.SetCheckStatus(constInfo.BIOLOGIST_CHECKBOX_BOOK_TIME)
		self.checkBoxBookTime.Show()

	# uibiologistrenewal.py:114 BiologistWindow.__CheckBoxChance
	func __CheckBoxChance(_checkType, autoFlag):
		constInfo.BIOLOGIST_CHECKBOX_ELIXIR = autoFlag

	# uibiologistrenewal.py:117 BiologistWindow.__CheckBoxBookTime
	func __CheckBoxBookTime(_checkType, autoFlag):
		constInfo.BIOLOGIST_CHECKBOX_BOOK_TIME = autoFlag

	# uibiologistrenewal.py:120 BiologistWindow.__OnClickFlowersButton
	func __OnClickFlowersButton(index):
		if self.dialog_question == null:
			return
		self.dialog_question.SetWidth(320)
		self.dialog_question.SetText(str(uiScriptLocale.Get("BIOLOGIST_REMOVE_TIME")) % uiBiologistRenewal.dictFlowers[index])
		self.dialog_question.SetAcceptEvent(Callable(self, "__OnAcceptFlowers").bind(index))
		self.dialog_question.SetCancelEvent(Callable(self, "__OnDeclineFlowers").bind(index))
		self.dialog_question.Open()

	# uibiologistrenewal.py:127 BiologistWindow.__OnAcceptFlowers
	func __OnAcceptFlowers(arg):
		biologist.SendDecreaseTimePacket(arg)
		if self.dialog_question:
			self.dialog_question.Hide()

	# uibiologistrenewal.py:132 BiologistWindow.__OnDeclineFlowers
	func __OnDeclineFlowers(_arg):
		if self.dialog_question:
			self.dialog_question.Hide()

	# uibiologistrenewal.py:136 BiologistWindow.__OnClickAcceptButton
	func __OnClickAcceptButton():
		biologist.SendProvidesMaterialRequest(constInfo.BIOLOGIST_CHECKBOX_ELIXIR, constInfo.BIOLOGIST_CHECKBOX_BOOK_TIME)

	# uibiologistrenewal.py:139 BiologistWindow.__OnClickTimeButtonButton
	func __OnClickTimeButtonButton():
		if UiUtil.eq(self.boardTimeControl.IsShow(), false):
			self.SetSize(330 + 84, 270 + 33)
			self.board.SetSize(330 + 84, 270 + 33)
			self.boardTimeControl.Show()
			# Defect: reference iterates xrange(3) over 2-element buttonFlowers.
			for i in range(self.buttonFlowers.size()):
				self.buttonFlowers[i].Show()
		else:
			self.SetSize(330, 270 + 33)
			self.board.SetSize(330, 270 + 33)
			self.boardTimeControl.Hide()
			# Defect: reference iterates xrange(3) over 2-element buttonFlowers.
			for i in range(self.buttonFlowers.size()):
				self.buttonFlowers[i].Hide()

	# uibiologistrenewal.py:153 BiologistWindow.__OnOverInItem
	func __OnOverInItem(slot_index):
		if self.tooltip_item == null:
			return
		self.tooltip_item.ClearToolTip()
		var elems = biologist.GetElements()
		var dwItemReq = elems[2]
		var dwItemIncreaseRate = elems[4]
		var dwItemForgetTime = elems[5]
		if slot_index == 0:
			self.tooltip_item.AddItemData(dwItemReq, 0, 0, 0, player.INVENTORY)
			self.tooltip_item.ResizeToolTip()
		elif slot_index == 1:
			self.tooltip_item.AddItemData(dwItemIncreaseRate, 0, 0, 0, player.INVENTORY)
		elif slot_index == 2:
			self.tooltip_item.AddItemData(dwItemForgetTime, 0, 0, 0, player.INVENTORY)

	# uibiologistrenewal.py:165 BiologistWindow.__OnOverOutItem
	func __OnOverOutItem():
		if self.tooltip_item:
			self.tooltip_item.Hide()

	# uibiologistrenewal.py:168 BiologistWindow.Open
	func Open():
		self.Show()
		self.SetCenterPosition()
		self.SetTop()
		self.Refresh()

	# uibiologistrenewal.py:174 BiologistWindow.CreateSelectiveAffect
	func CreateSelectiveAffect(arg):
		for i in range(3):
			if arg == 1:
				self.buttonSlot[i].Show()
				self.rewardTitle.SetText(str(uiScriptLocale.Get("BIOLOGIST_REWARD_TITLE_SELECT")))
			else:
				self.buttonSlot[i].Hide()
				self.rewardTitle.SetText(str(uiScriptLocale.Get("BIOLOGIST_REWARD_TITLE")))

	# uibiologistrenewal.py:183 BiologistWindow.__OnClickSelectAffect
	func __OnClickSelectAffect(index):
		if self.dialog_question == null:
			return
		self.dialog_question.SetWidth(320)
		self.dialog_question.SetText(str(uiScriptLocale.Get("BIOLOGIST_YOU_WILL_GET_THE_FOLLOWING_AFFECT")) % self.reward_value[index].GetText())
		self.dialog_question.SetAcceptEvent(Callable(self, "__OnAccept").bind(index))
		self.dialog_question.SetCancelEvent(Callable(self, "__OnDecline").bind(index))
		self.dialog_question.Open()

	# uibiologistrenewal.py:190 BiologistWindow.__OnAccept
	func __OnAccept(index):
		biologist.SendChosenAffectPacket(index)
		if self.dialog_question:
			self.dialog_question.Close()

	# uibiologistrenewal.py:195 BiologistWindow.__OnDecline
	func __OnDecline(_index):
		if self.dialog_question:
			self.dialog_question.Close()

	# uibiologistrenewal.py:199 BiologistWindow.Refresh
	func Refresh():
		var elems = biologist.GetElements()
		var szName = elems[0]
		var dwLevelLimit = elems[1]
		var dwItemReq = elems[2]
		var dwItemReqCount = elems[3]
		var dwItemIncreaseRate = elems[4]
		var dwItemForgetTime = elems[5]
		self.objectNameValue.SetText("%s (%s/%s)" % [str(szName), str(biologist.GetItemsTaken()), str(dwItemReqCount)])
		self.board.SetTitleName(str(uiScriptLocale.Get("BIOLOGIST_WINDOW_TITLE")) % dwLevelLimit)

		var pts = biologist.GetRewardPoints()
		var dwRewardBonusVnum0 = pts[0]
		var dwRewardBonusVnum1 = pts[1]
		var dwRewardBonusVnum2 = pts[2]
		var dwRewardBonusValue0 = pts[3]
		var dwRewardBonusValue1 = pts[4]
		var dwRewardBonusValue2 = pts[5]
		if self.tooltip_item:
			self.reward_value[0].SetText(str(self.tooltip_item.GetAffectString(dwRewardBonusVnum0, dwRewardBonusValue0)))
			self.reward_value[1].SetText(str(self.tooltip_item.GetAffectString(dwRewardBonusVnum1, dwRewardBonusValue1)))
			self.reward_value[2].SetText(str(self.tooltip_item.GetAffectString(dwRewardBonusVnum2, dwRewardBonusValue2)))

		self.wndItem.SetItemSlot(0, dwItemReq)
		self.wndItem.SetItemSlot(1, dwItemIncreaseRate)
		self.wndItem.SetItemSlot(2, dwItemForgetTime)

		self.time_out = biologist.GetTime() + app.GetGlobalTimeStamp()

	# uibiologistrenewal.py:215 BiologistWindow.__SetTime
	func __SetTime(p_time_out):
		var timeout = p_time_out - app.GetGlobalTimeStamp()
		if timeout <= 0:
			self.timeOutValue.SetText(str(uiScriptLocale.Get("BIOLOGIST_NO_LIMIT_TIME")))
		else:
			self.timeOutValue.SetText(str(uiScriptLocale.Get("BIOLOGIST_LIMIT_TIME")) % uiBiologistRenewal.CalculateTimeLeft(timeout))

	# uibiologistrenewal.py:222 BiologistWindow.ProvidesMaterialSuccesfully
	func ProvidesMaterialSuccesfully():
		if self.popup_dialog == null:
			return
		self.popup_dialog.SetText(str(uiScriptLocale.Get("BIOLOGIST_PROVIDES_MATERIAL_SUCCESFULLY")))
		self.popup_dialog.SetWidth(320)
		self.popup_dialog.SetButtonName("OK")
		self.popup_dialog.Open()

	# uibiologistrenewal.py:228 BiologistWindow.ProvidesMaterialFailed
	func ProvidesMaterialFailed():
		if self.popup_dialog == null:
			return
		self.popup_dialog.SetText(str(uiScriptLocale.Get("BIOLOGIST_PROVIDES_MATERIAL_FAILED")))
		self.popup_dialog.SetWidth(320)
		self.popup_dialog.SetButtonName("OK")
		self.popup_dialog.Open()

	# uibiologistrenewal.py:234 BiologistWindow.OnUpdate
	func OnUpdate():
		var elems = biologist.GetElements()
		var szName = elems[0]
		var dwItemReqCount = elems[3]
		self.objectNameValue.SetText("%s (%s/%s)" % [str(szName), str(biologist.GetItemsTaken()), str(dwItemReqCount)])
		self.__SetTime(self.time_out)

	# uibiologistrenewal.py:239 BiologistWindow.Close
	func Close():
		self.Hide()

	# uibiologistrenewal.py:242 BiologistWindow.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Close()
		return true
