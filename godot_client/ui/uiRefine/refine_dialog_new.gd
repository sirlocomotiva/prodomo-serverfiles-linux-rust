# Port of `client/root/uirefine.py` class `RefineDialogNew` (line 188).
extends "res://ui/ui/script_window.gd"


var isLoaded: bool = false
var wndInventory = null
var dlgQuestion = null
var children: Array = []
var vnum: int = 0
var targetItemPos: int = 0
var dialogHeight: int = 0
var cost: int = 0
var percentage: int = 0
var type: int = 0
var lockedItem: Array = [-1, -1]
var xRefineStart = 0
var yRefineStart = 0

var board = null
var titleBar = null
var probText = null
var costText = null
var successPercentage = null
var toolTip = null
var slotList: Array = []
var itemImage = null
var checkBox = null


# uirefine.py:190 RefineDialogNew.__init__
func _init() -> void:
	super()
	self.__Initialize()
	self.isLoaded = false
	if app.WJ_ENABLE_TRADABLE_ICON:
		self.wndInventory = null


# uirefine.py:197 RefineDialogNew.__Initialize
func __Initialize() -> void:
	self.dlgQuestion = null
	self.children = []
	self.vnum = 0
	self.targetItemPos = 0
	self.dialogHeight = 0
	self.cost = 0
	self.percentage = 0
	self.type = 0
	if app.WJ_ENABLE_TRADABLE_ICON:
		self.lockedItem = [-1, -1]


# uirefine.py:209 RefineDialogNew.__LoadScript
func __LoadScript() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/refinedialog.py")

	self.board = self.GetChild("Board")
	self.titleBar = self.GetChild("TitleBar")
	self.probText = self.GetChild("SuccessPercentage")
	self.costText = self.GetChild("Cost")
	self.successPercentage = self.GetChild("SuccessPercentage")
	self.GetChild("AcceptButton").SetEvent(self.OpenQuestionDialog)
	self.GetChild("CancelButton").SetEvent(self.CancelRefine)

	if constInfo.ENABLE_REFINE_PCT:
		self.successPercentage.Show()
	else:
		self.successPercentage.Show()

	var tt = uiToolTip.ItemToolTip.new()
	tt.SetParent(self)
	tt.SetFollow(false)
	tt.SetPosition(15, 38)
	tt.Show()
	self.toolTip = tt

	self.slotList = []
	for i in range(3):
		var slot = self.__MakeSlot()
		slot.SetParent(tt)
		slot.SetWindowVerticalAlignCenter()
		self.slotList.append(slot)

	var img = self.__MakeItemImage()
	img.SetParent(tt)
	img.SetWindowVerticalAlignCenter()
	img.SetPosition(-35, 0)
	self.itemImage = img

	self.titleBar.SetCloseEvent(self.CancelRefine)
	if app.ENABLE_REFINE_RENEWAL:
		self.checkBox = ui.CheckBox_.new()
		self.checkBox.SetParent(self)
		self.checkBox.SetPosition(-5, 90)
		self.checkBox.SetWindowHorizontalAlignCenter()
		self.checkBox.SetWindowVerticalAlignBottom()
		self.checkBox.SetEvent(self.AutoRefine, "ON_CHECK", true)
		self.checkBox.SetEvent(self.AutoRefine, "ON_UNCKECK", false)
		self.checkBox.SetCheckStatus(constInfo.IS_AUTO_REFINE)
		self.checkBox.SetTextInfo("Pastreaza fereastra deschisa")
		self.checkBox.Show()
	self.isLoaded = true


# uirefine.py:272 RefineDialogNew.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uirefine.py:275 RefineDialogNew.__MakeSlot
func __MakeSlot():
	var slot = ui.ImageBox.new()
	slot.LoadImage("d:/ymir work/ui/public/slot_base.sub")
	slot.Show()
	self.children.append(slot)
	return slot


# uirefine.py:282 RefineDialogNew.__MakeItemImage
func __MakeItemImage():
	var img = ui.ImageBox.new()
	img.Show()
	self.children.append(img)
	return img


# uirefine.py:288 RefineDialogNew.__MakeThinBoard
func __MakeThinBoard():
	var thinBoard = ui.ThinBoard.new()
	thinBoard.SetParent(self)
	thinBoard.Show()
	self.children.append(thinBoard)
	return thinBoard


# uirefine.py:295 RefineDialogNew.Destroy
func Destroy() -> void:
	self.ClearDictionary()
	self.dlgQuestion = null
	self.board = 0
	self.probText = 0
	self.costText = 0
	self.titleBar = 0
	self.toolTip = 0
	self.successPercentage = null
	self.slotList = []
	self.children = []
	if app.WJ_ENABLE_TRADABLE_ICON:
		self.wndInventory = null
		self.lockedItem = [-1, -1]


# uirefine.py:311 RefineDialogNew.__InitializeOpen (ENABLE_REFINE_RENEWAL)
func __InitializeOpen() -> void:
	self.children = []
	self.vnum = 0
	self.targetItemPos = 0
	self.dialogHeight = 0
	self.cost = 0
	self.percentage = 0
	self.type = 0
	self.xRefineStart = 0
	self.yRefineStart = 0


# uirefine.py:322 RefineDialogNew.Open
func Open(targetPos: int, nextGradeItemVnum: int, refineCost: int, prob: int, refineType: int) -> void:
	if false == self.isLoaded:
		self.__LoadScript()

	if app.ENABLE_REFINE_RENEWAL:
		self.__InitializeOpen()
	else:
		self.__Initialize()

	self.targetItemPos = targetPos
	self.vnum = nextGradeItemVnum
	self.cost = refineCost
	self.percentage = prob
	self.type = refineType

	self.probText.SetText(str(localeInfo.Get("REFINE_SUCCESS_PROBALITY")) % [self.percentage])
	self.costText.SetText(str(localeInfo.Get("REFINE_COST")) % [self.cost])

	if player.GetMoney() < refineCost:
		self.costText.SetPackedFontColor(0xffFF0000)
	else:
		self.costText.SetPackedFontColor(0xffdddddd)

	if app.WJ_ENABLE_TRADABLE_ICON:
		self.SetCantMouseEventSlot(targetPos)

	self.toolTip.ClearToolTip()
	var metinSlot: Array = []
	for i in range(player.METIN_SOCKET_MAX_NUM):
		metinSlot.append(player.GetItemMetinSocket(targetPos, i))

	var attrSlot: Array = []
	for i in range(player.ATTRIBUTE_SLOT_MAX_NUM):
		attrSlot.append(player.GetItemAttribute(targetPos, i))

	if app.ENABLE_REFINE_ELEMENT:
		self.toolTip.AddRefineItemData(nextGradeItemVnum, metinSlot, attrSlot, player.GetItemRefineElement(targetPos))
	else:
		self.toolTip.AddRefineItemData(nextGradeItemVnum, metinSlot, attrSlot)

	item.SelectItem(nextGradeItemVnum)
	self.itemImage.LoadImage(item.GetIconImageFileName())
	var sz = item.GetItemSize()
	var ySlotCount: int = int(sz[1])
	for slot in self.slotList:
		slot.Hide()
	for i in range(mini(3, ySlotCount)):
		self.slotList[i].SetPosition(-35, i * 32 - (ySlotCount - 1) * 16)
		self.slotList[i].Show()

	self.dialogHeight = int(self.toolTip.GetHeight()) + 46
	self.UpdateDialog()

	self.SetTop()
	self.Show()


# uirefine.py:378 RefineDialogNew.Close
func Close() -> void:
	if self.dlgQuestion:
		self.dlgQuestion.Close()

	self.dlgQuestion = null
	self.Hide()

	if app.WJ_ENABLE_TRADABLE_ICON:
		self.lockedItem = [-1, -1]
		self.SetCanMouseEventSlot(self.targetItemPos)


# uirefine.py:389 RefineDialogNew.AppendMaterial
func AppendMaterial(matVnum: int, count: int) -> void:
	var slot = self.__MakeSlot()
	slot.SetParent(self)
	slot.SetPosition(15, self.dialogHeight)

	var img = self.__MakeItemImage()
	img.SetParent(slot)
	item.SelectItem(matVnum)
	img.LoadImage(item.GetIconImageFileName())

	var thinBoard = self.__MakeThinBoard()
	thinBoard.SetPosition(50, self.dialogHeight)
	thinBoard.SetSize(self.toolTip.GetWidth(), 20)

	var textLine = ui.TextLine_.new()
	textLine.SetParent(thinBoard)
	textLine.SetFontName(localeInfo.Get("UI_DEF_FONT"))
	if player.GetItemCountByVnum(matVnum) < count:
		textLine.SetPackedFontColor(0xffFF0000)
	else:
		textLine.SetPackedFontColor(0xff00ff00)

	textLine.SetText("%s -> %d/%d" % [item.GetItemName(), player.GetItemCountByVnum(matVnum), count])
	textLine.SetOutline()
	textLine.SetFeather(false)
	textLine.SetWindowVerticalAlignCenter()
	textLine.SetVerticalAlignCenter()

	if localeInfo.IsARABIC():
		var ts = textLine.GetTextSize()
		textLine.SetPosition(ts[0], 0)
	else:
		textLine.SetPosition(15, 0)

	textLine.Show()
	self.children.append(textLine)

	self.dialogHeight += 34
	self.UpdateDialog()


# uirefine.py:431 RefineDialogNew.UpdateDialog
func UpdateDialog() -> void:
	var newWidth: int = int(self.toolTip.GetWidth()) + 60
	var newHeight: int = self.dialogHeight + 75 + 30
	newHeight -= 8

	if localeInfo.IsARABIC():
		self.board.SetPosition(newWidth, 0)
		var tpos = self.titleBar.GetLocalPosition()
		self.titleBar.SetPosition(newWidth - 15, tpos[1])

	self.board.SetSize(newWidth, newHeight)
	self.toolTip.SetPosition(15 + 35, 38)
	self.titleBar.SetWidth(newWidth - 15)
	self.SetSize(newWidth, newHeight)

	var pos = self.GetLocalPosition()
	self.SetPosition(pos[0], pos[1])


# uirefine.py:453 RefineDialogNew.OpenQuestionDialog
func OpenQuestionDialog() -> void:
	if 100 == self.percentage:
		self.Accept()
		return

	if 5 == self.type:
		self.Accept()
		return

	var dlg = uiCommon.QuestionDialog2.new()
	dlg.SetText2(str(localeInfo.Get("REFINE_WARNING2")))
	dlg.SetAcceptEvent(self.Accept)
	dlg.SetCancelEvent(dlg.Close)

	if 3 == self.type:
		dlg.SetText1(str(localeInfo.Get("REFINE_DESTROY_WARNING_WITH_BONUS_PERCENT_1")))
		dlg.SetText2(str(localeInfo.Get("REFINE_DESTROY_WARNING_WITH_BONUS_PERCENT_2")))
	elif 2 == self.type:
		dlg.SetText1(str(localeInfo.Get("REFINE_DOWN_GRADE_WARNING")))
	else:
		dlg.SetText1(str(localeInfo.Get("REFINE_DESTROY_WARNING")))

	dlg.Open()
	self.dlgQuestion = dlg


# uirefine.py:479 RefineDialogNew.Accept
func Accept() -> void:
	if app.ENABLE_REFINE_RENEWAL:
		net.SendRefinePacket(self.targetItemPos, self.type)
	else:
		net.SendRefinePacket(self.targetItemPos, self.type)
		self.Close()


# uirefine.py:487 RefineDialogNew.AutoRefine (ENABLE_REFINE_RENEWAL)
func AutoRefine(_checkType, autoFlag) -> void:
	constInfo.IS_AUTO_REFINE = autoFlag


# uirefine.py:490 RefineDialogNew.CheckRefine (ENABLE_REFINE_RENEWAL)
func CheckRefine(isFail: bool) -> void:
	if constInfo.IS_AUTO_REFINE == true:
		if constInfo.AUTO_REFINE_TYPE == 1:
			if constInfo.AUTO_REFINE_DATA["ITEM"][0] != -1 and constInfo.AUTO_REFINE_DATA["ITEM"][1] != -1:
				var scrollIndex = player.GetItemIndex(constInfo.AUTO_REFINE_DATA["ITEM"][0])
				var itemIndex: int = int(player.GetItemIndex(constInfo.AUTO_REFINE_DATA["ITEM"][1]))
				chat.AppendChat(chat.CHAT_TYPE_INFO, "%d %d" % [itemIndex, int(itemIndex % 10)])
				if scrollIndex == 0 or (itemIndex % 10 == 8 and not isFail):
					self.Close()
				else:
					net.SendItemUseToItemPacket(constInfo.AUTO_REFINE_DATA["ITEM"][0], constInfo.AUTO_REFINE_DATA["ITEM"][1])
		elif constInfo.AUTO_REFINE_TYPE == 2:
			var npcData = constInfo.AUTO_REFINE_DATA["NPC"]
			if npcData[0] != 0 and npcData[1] != -1 and npcData[2] != -1 and npcData[3] != 0:
				var itemIndex: int = int(player.GetItemIndex(npcData[1], npcData[2]))
				if (itemIndex % 10 == 8 and not isFail) or isFail:
					self.Close()
				else:
					net.SendGiveItemPacket(npcData[0], npcData[1], npcData[2], npcData[3])
		else:
			self.Close()
	else:
		self.Close()


# uirefine.py:515 RefineDialogNew.CancelRefine
func CancelRefine() -> void:
	net.SendRefinePacket(255, 255)
	self.Close()

	if app.ENABLE_REFINE_RENEWAL:
		constInfo.AUTO_REFINE_TYPE = 0
		constInfo.AUTO_REFINE_DATA = {
			"ITEM": [-1, -1],
			"NPC": [0, -1, -1, 0],
		}


# uirefine.py:526 RefineDialogNew.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.CancelRefine()
	return true


func _get_inventory():
	if self.wndInventory is WeakRef:
		return self.wndInventory.get_ref()
	return self.wndInventory


# uirefine.py:531 RefineDialogNew.SetCanMouseEventSlot (WJ_ENABLE_TRADABLE_ICON)
func SetCanMouseEventSlot(slotIndex: int) -> void:
	var itemInvenPage: int = int(slotIndex / player.INVENTORY_PAGE_SIZE)
	var localSlotPos: int = slotIndex - (itemInvenPage * player.INVENTORY_PAGE_SIZE)
	self.lockedItem = [-1, -1]

	var inv = self._get_inventory()
	if inv and itemInvenPage == inv.GetInventoryPageIndex():
		inv.wndItem.SetCanMouseEventSlot(localSlotPos)


# uirefine.py:539 RefineDialogNew.SetCantMouseEventSlot (WJ_ENABLE_TRADABLE_ICON)
func SetCantMouseEventSlot(slotIndex: int) -> void:
	var itemInvenPage: int = int(slotIndex / player.INVENTORY_PAGE_SIZE)
	var localSlotPos: int = slotIndex - (itemInvenPage * player.INVENTORY_PAGE_SIZE)
	self.lockedItem = [itemInvenPage, localSlotPos]

	var inv = self._get_inventory()
	if inv and itemInvenPage == inv.GetInventoryPageIndex():
		inv.wndItem.SetCantMouseEventSlot(localSlotPos)


# uirefine.py:547 RefineDialogNew.SetInven (WJ_ENABLE_TRADABLE_ICON)
func SetInven(inv) -> void:
	self.wndInventory = weakref(inv) if inv != null else null


# uirefine.py:551 RefineDialogNew.RefreshLockedSlot (WJ_ENABLE_TRADABLE_ICON)
func RefreshLockedSlot() -> void:
	var inv = self._get_inventory()
	if inv:
		var itemInvenPage: int = self.lockedItem[0]
		var itemSlotPos: int = self.lockedItem[1]
		if inv.GetInventoryPageIndex() == itemInvenPage:
			inv.wndItem.SetCantMouseEventSlot(itemSlotPos)
		inv.wndItem.RefreshSlot()
