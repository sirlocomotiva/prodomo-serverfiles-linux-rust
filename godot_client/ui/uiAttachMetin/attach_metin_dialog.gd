# Port of `client/root/uiattachmetin.py` class `AttachMetinDialog` (line 11).
extends "res://ui/ui/script_window.gd"

var metinItemPos: int = 0
var targetItemPos: int = 0
var wndInventory = null
var lockedItems: Dictionary = {}
var board = null
var titleBar = null
var metinImage = null
var oldToolTip = null
var newToolTip = null
var toolTip = null

# uiattachmetin.py:13 AttachMetinDialog.__init__ (app.WJ_ENABLE_TRADABLE_ICON = 1)
func _init(p_wndInventory = null):
	super._init()
	self.__LoadScript()
	self.metinItemPos = 0
	self.targetItemPos = 0
	self.wndInventory = p_wndInventory
	self.lockedItems = {0: [-1, -1], 1: [-1, -1]}

# uiattachmetin.py:29 AttachMetinDialog.__LoadScript
func __LoadScript():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/attachstonedialog.py")

	self.board = self.GetChild("Board")
	self.titleBar = self.GetChild("TitleBar")
	self.metinImage = self.GetChild("MetinImage")
	self.GetChild("AcceptButton").SetEvent(Callable(self, "Accept"))
	self.GetChild("CancelButton").SetEvent(Callable(self, "Close"))

	var oldTT = uiToolTip.ItemToolTip.new()
	oldTT.SetParent(self)
	oldTT.SetPosition(15, 38)
	oldTT.SetFollow(false)
	oldTT.Show()
	self.oldToolTip = oldTT

	var newTT = uiToolTip.ItemToolTip.new()
	newTT.SetParent(self)
	newTT.SetPosition(230 + 20, 38)
	newTT.SetFollow(false)
	newTT.Show()
	self.newToolTip = newTT

	self.titleBar.SetCloseEvent(Callable(self, "Close"))

# uiattachmetin.py:64 AttachMetinDialog.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uiattachmetin.py:67 AttachMetinDialog.Destroy
func Destroy():
	self.ClearDictionary()
	self.board = null
	self.titleBar = null
	self.metinImage = null
	self.toolTip = null
	if app.WJ_ENABLE_TRADABLE_ICON:
		self.wndInventory = null

# uiattachmetin.py:76 AttachMetinDialog.CanAttachMetin
func CanAttachMetin(slot, metin):
	if UiUtil.eq(item.METIN_NORMAL, metin):
		if UiUtil.eq(player.METIN_SOCKET_TYPE_SILVER, slot) or UiUtil.eq(player.METIN_SOCKET_TYPE_GOLD, slot):
			return true
	elif UiUtil.eq(item.METIN_GOLD, metin):
		if UiUtil.eq(player.METIN_SOCKET_TYPE_GOLD, slot):
			return true
	return false

# uiattachmetin.py:85 AttachMetinDialog.Open
func Open(p_metinItemPos: int, p_targetItemPos: int):
	self.metinItemPos = p_metinItemPos
	self.targetItemPos = p_targetItemPos

	var metinIndex: int = int(player.GetItemIndex(p_metinItemPos))
	var itemIndex: int = int(player.GetItemIndex(p_targetItemPos))
	self.oldToolTip.ClearToolTip()
	self.newToolTip.ClearToolTip()

	item.SelectItem(metinIndex)
	var metinSubType = item.GetItemSubType()

	var iconFile = item.GetIconImageFileName()
	if iconFile:
		self.metinImage.LoadImage(iconFile)

	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(player.GetItemMetinSocket(p_targetItemPos, i))
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		var slotData = metinSlot[i]
		if self.CanAttachMetin(slotData, metinSubType):
			metinSlot[i] = metinIndex
			break
	self.newToolTip.AddItemData(itemIndex, metinSlot)

	item.SelectItem(metinIndex)
	metinSlot = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(player.GetItemMetinSocket(p_targetItemPos, i))
	self.oldToolTip.ResizeToolTipWidth(self.newToolTip.GetWidth())
	self.oldToolTip.AddItemData(itemIndex, metinSlot)

	self.UpdateDialog()
	self.SetTop()
	self.Show()
	if app.WJ_ENABLE_TRADABLE_ICON:
		self.SetCantMouseEventSlot(0, self.metinItemPos)
		self.SetCantMouseEventSlot(1, self.targetItemPos)

# uiattachmetin.py:129 AttachMetinDialog.UpdateDialog
func UpdateDialog():
	var newWidth: int = int(self.newToolTip.GetWidth()) + 230 + 15 + 20
	var newHeight: int = int(self.newToolTip.GetHeight()) + 98

	if localeInfo.IsARABIC():
		self.board.SetPosition(newWidth, 0)
		var tbPos = self.titleBar.GetLocalPosition()
		self.titleBar.SetPosition(newWidth - 15, tbPos[1])

	self.board.SetSize(newWidth, newHeight)
	self.titleBar.SetWidth(newWidth - 15)
	self.SetSize(newWidth, newHeight)

	var pos = self.GetLocalPosition()
	self.SetPosition(pos[0], pos[1])

# uiattachmetin.py:146 AttachMetinDialog.Accept
func Accept():
	net.SendItemUseToItemPacket(self.metinItemPos, self.targetItemPos)
	snd.PlaySound("sound/ui/metinstone_insert.wav")
	self.Close()

# uiattachmetin.py:151 AttachMetinDialog.Close
func Close():
	self.Hide()
	if app.WJ_ENABLE_TRADABLE_ICON:
		self.SetCanMouseEventSlot(0, self.metinItemPos)
		self.SetCanMouseEventSlot(1, self.targetItemPos)

# uiattachmetin.py:158 AttachMetinDialog.SetCanMouseEventSlot
func SetCanMouseEventSlot(what: int, slotIndex: int):
	var pageSize: int = int(player.INVENTORY_PAGE_SIZE)
	var itemInvenPage: int = int(UiUtil.div(slotIndex, pageSize))
	var localSlotPos: int = slotIndex - (itemInvenPage * pageSize)
	self.lockedItems[what] = [-1, -1]

	if self.wndInventory and itemInvenPage == int(self.wndInventory.GetInventoryPageIndex()):
		self.wndInventory.wndItem.SetCanMouseEventSlot(localSlotPos)

# uiattachmetin.py:166 AttachMetinDialog.SetCantMouseEventSlot
func SetCantMouseEventSlot(what: int, slotIndex: int):
	var pageSize: int = int(player.INVENTORY_PAGE_SIZE)
	var itemInvenPage: int = int(UiUtil.div(slotIndex, pageSize))
	var localSlotPos: int = slotIndex - (itemInvenPage * pageSize)
	self.lockedItems[what] = [itemInvenPage, localSlotPos]

	if self.wndInventory and itemInvenPage == int(self.wndInventory.GetInventoryPageIndex()):
		self.wndInventory.wndItem.SetCantMouseEventSlot(localSlotPos)

# uiattachmetin.py:174 AttachMetinDialog.RefreshLockedSlot
func RefreshLockedSlot():
	if self.wndInventory:
		for what in self.lockedItems:
			var pair = self.lockedItems[what]
			var itemInvenPage: int = int(pair[0])
			var itemSlotPos: int = int(pair[1])
			if int(self.wndInventory.GetInventoryPageIndex()) == itemInvenPage:
				self.wndInventory.wndItem.SetCantMouseEventSlot(itemSlotPos)
		self.wndInventory.wndItem.RefreshSlot()
