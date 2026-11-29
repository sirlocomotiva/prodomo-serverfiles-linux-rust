# Port of `client/root/uirefine.py` class `RefineDialog` (line 13).
extends "res://ui/ui/script_window.gd"


const makeSocketSuccessPercentage: Array = [100, 33, 20, 15, 10, 5, 0]
const upgradeStoneSuccessPercentage: Array = [30, 29, 28, 27, 26, 25, 24, 23, 22]
const upgradeArmorSuccessPercentage: Array = [99, 66, 33, 33, 33, 33, 33, 33, 33]
const upgradeAccessorySuccessPercentage: Array = [99, 88, 77, 66, 33, 33, 33, 33, 33]
const upgradeSuccessPercentage: Array = [99, 66, 33, 33, 33, 33, 33, 33, 33]

var scrollItemPos: int = 0
var targetItemPos: int = 0
var board = null
var titleBar = null
var successPercentage = null
var toolTip = null
var dlgQuestion = null


# uirefine.py:21 RefineDialog.__init__
func _init() -> void:
	super()
	self.__LoadScript()
	self.scrollItemPos = 0
	self.targetItemPos = 0


# uirefine.py:28 RefineDialog.__LoadScript
func __LoadScript() -> void:
	self.__LoadQuestionDialog()

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/refinedialog.py")

	self.board = self.GetChild("Board")
	self.titleBar = self.GetChild("TitleBar")
	self.successPercentage = self.GetChild("SuccessPercentage")
	self.GetChild("AcceptButton").SetEvent(self.OpenQuestionDialog)
	self.GetChild("CancelButton").SetEvent(self.Close)

	if constInfo.ENABLE_REFINE_PCT:
		self.successPercentage.Show()
	else:
		self.successPercentage.Show()

	var tt = uiToolTip.ItemToolTip.new()
	tt.SetParent(self)
	tt.SetPosition(15, 38)
	tt.SetFollow(false)
	tt.Show()
	self.toolTip = tt

	self.titleBar.SetCloseEvent(self.Close)


# uirefine.py:66 RefineDialog.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uirefine.py:69 RefineDialog.__LoadQuestionDialog
func __LoadQuestionDialog() -> void:
	self.dlgQuestion = ui.ScriptWindow.new()

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self.dlgQuestion, "uiscript/questiondialog2.py")

	self.dlgQuestion.GetChild("message1").SetText(str(localeInfo.Get("REFINE_DESTROY_WARNING")))
	self.dlgQuestion.GetChild("message2").SetText(str(localeInfo.Get("REFINE_WARNING2")))
	self.dlgQuestion.GetChild("accept").SetEvent(self.Accept)
	self.dlgQuestion.GetChild("cancel").SetEvent(self.dlgQuestion.Hide)


# uirefine.py:89 RefineDialog.Destroy
func Destroy() -> void:
	self.ClearDictionary()
	self.board = 0
	self.successPercentage = 0
	self.titleBar = 0
	self.toolTip = 0
	self.dlgQuestion = 0


# uirefine.py:97 RefineDialog.GetRefineSuccessPercentage
func GetRefineSuccessPercentage(scrollSlotIndex: int, itemSlotIndex: int) -> int:
	if -1 != scrollSlotIndex:
		if player.IsRefineGradeScroll(scrollSlotIndex):
			var curGrade: int = int(player.GetItemGrade(itemSlotIndex))
			var itemIndex = player.GetItemIndex(itemSlotIndex)

			item.SelectItem(itemIndex)
			var itemType = item.GetItemType()
			var itemSubType = item.GetItemSubType()

			if item.ITEM_TYPE_METIN == itemType:
				if curGrade >= self.upgradeStoneSuccessPercentage.size():
					return 0
				return self.upgradeStoneSuccessPercentage[curGrade]
			elif item.ITEM_TYPE_ARMOR == itemType:
				if item.ARMOR_BODY == itemSubType:
					if curGrade >= self.upgradeArmorSuccessPercentage.size():
						return 0
					return self.upgradeArmorSuccessPercentage[curGrade]
				else:
					if curGrade >= self.upgradeAccessorySuccessPercentage.size():
						return 0
					return self.upgradeAccessorySuccessPercentage[curGrade]
			else:
				if curGrade >= self.upgradeSuccessPercentage.size():
					return 0
				return self.upgradeSuccessPercentage[curGrade]

	var lastIdx: int = 0
	for i in range(player.METIN_SOCKET_MAX_NUM + 1):
		lastIdx = i
		if 0 == player.GetItemMetinSocket(itemSlotIndex, i):
			break

	return self.makeSocketSuccessPercentage[lastIdx]


# uirefine.py:137 RefineDialog.Open
func Open(scrollPos: int, targetPos: int) -> void:
	self.scrollItemPos = scrollPos
	self.targetItemPos = targetPos

	var percentage: int = self.GetRefineSuccessPercentage(scrollPos, targetPos)
	if 0 == percentage:
		return
	self.successPercentage.SetText(str(localeInfo.Get("REFINE_SUCCESS_PROBALITY")) % [percentage])

	var itemIndex = player.GetItemIndex(targetPos)
	self.toolTip.ClearToolTip()
	var metinSlot: Array = []
	for i in range(player.METIN_SOCKET_MAX_NUM):
		metinSlot.append(player.GetItemMetinSocket(targetPos, i))
	self.toolTip.AddItemData(itemIndex, metinSlot)

	self.UpdateDialog()
	self.SetTop()
	self.Show()


# uirefine.py:157 RefineDialog.UpdateDialog
func UpdateDialog() -> void:
	var newWidth: int = int(self.toolTip.GetWidth()) + 30
	var newHeight: int = int(self.toolTip.GetHeight()) + 98
	self.board.SetSize(newWidth, newHeight)
	self.titleBar.SetWidth(newWidth - 15)
	self.SetSize(newWidth, newHeight)

	var pos = self.GetLocalPosition()
	self.SetPosition(pos[0], pos[1])


# uirefine.py:167 RefineDialog.OpenQuestionDialog
func OpenQuestionDialog() -> void:
	var percentage: int = self.GetRefineSuccessPercentage(-1, self.targetItemPos)
	if 100 == percentage:
		self.Accept()
		return

	self.dlgQuestion.SetTop()
	self.dlgQuestion.Show()


# uirefine.py:176 RefineDialog.Accept
func Accept() -> void:
	net.SendItemUseToItemPacket(self.scrollItemPos, self.targetItemPos)
	self.Close()


# uirefine.py:180 RefineDialog.Close
func Close() -> void:
	self.dlgQuestion.Hide()
	self.Hide()


# uirefine.py:184 RefineDialog.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.Close()
	return true
