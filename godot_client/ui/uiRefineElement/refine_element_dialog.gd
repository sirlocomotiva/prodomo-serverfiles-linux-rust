# Port of `client/root/uirefineelement.py` class `RefineElementDialog` (line 15).
extends "res://ui/ui/script_window.gd"


var titleBar = null
var titleText = null
var board = null
var itemToolTip = null
var costText = null
var itemSlot = null
var acceptButton = null
var cancelButton = null


# uirefineelement.py:16 RefineElementDialog.__init__
func _init() -> void:
	super()
	self.Initialize()


# uirefineelement.py:20 RefineElementDialog.Initialize
func Initialize() -> void:
	self.titleBar = null
	self.titleText = null
	self.board = null
	self.itemToolTip = null
	self.costText = null
	self.itemSlot = null
	self.acceptButton = null
	self.cancelButton = null


# uirefineelement.py:30 RefineElementDialog.LoadWindow
func LoadWindow() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/RefineElementDialog.py")

	self.titleBar = self.GetChild("TitleBar")
	self.titleText = self.GetChild("TitleName")
	self.board = self.GetChild("Board")
	self.costText = self.GetChild("Cost")
	self.itemSlot = self.GetChild("ItemSlot")
	self.acceptButton = self.GetChild("AcceptButton")
	self.cancelButton = self.GetChild("CancelButton")

	self.titleBar.SetCloseEvent(self.CancelRefine)
	self.itemSlot.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)

	self.acceptButton.SetEvent(self.AcceptRefine)
	self.cancelButton.SetEvent(self.CancelRefine)

	var tt = uiToolTip.ItemToolTip.new()
	tt.SetParent(self)
	tt.SetFollow(false)
	tt.SetPosition(15, 38)
	tt.Show()
	self.itemToolTip = tt


# uirefineelement.py:63 RefineElementDialog.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uirefineelement.py:66 RefineElementDialog.Destroy
func Destroy() -> void:
	self.ClearDictionary()
	self.Initialize()


# uirefineelement.py:70 RefineElementDialog.OpenRefine
func OpenRefine(srcCell: int, dstCell: int, refineType: int) -> void:
	if refineType == item.REFINE_ELEMENT_TYPE_UPGRADE:
		self.titleText.SetText(str(uiScriptLocale.Get("REFINE_ELEMENT_UPGRADE_TITLE")))
	elif refineType == item.REFINE_ELEMENT_TYPE_DOWNGRADE:
		self.titleText.SetText(str(uiScriptLocale.Get("REFINE_ELEMENT_DOWNGRADE_TITLE")))

	var srcVnum = player.GetItemIndex(srcCell)
	var dstVnum = player.GetItemIndex(dstCell)
	var refineCost = item.REFINE_ELEMENT_UPGRADE_YANG if refineType == item.REFINE_ELEMENT_TYPE_UPGRADE else item.REFINE_ELEMENT_DOWNGRADE_YANG
	self.costText.SetText(str(localeInfo.Get("REFINE_COST")) % [refineCost])
	if player.GetMoney() < refineCost:
		self.costText.SetPackedFontColor(0xffff1c49)
	else:
		self.costText.SetPackedFontColor(0xffdddddd)

	self.itemToolTip.ClearToolTip()

	var metinSlot: Array = []
	for i in range(player.METIN_SOCKET_MAX_NUM):
		metinSlot.append(player.GetItemMetinSocket(dstCell, i))

	var attrSlot: Array = []
	for i in range(player.ATTRIBUTE_SLOT_MAX_NUM):
		attrSlot.append(player.GetItemAttribute(dstCell, i))

	item.SelectItem(srcVnum)
	self.itemToolTip.isRefineElement = refineType
	self.itemToolTip.bRefineElementType = item.GetValue(0)
	self.itemToolTip.AddRefineItemData(dstVnum, metinSlot, attrSlot, player.GetItemRefineElement(dstCell))

	item.SelectItem(dstVnum)
	var sz = item.GetItemSize()
	var ySlotCount: int = int(sz[1])
	for i in range(self.itemSlot.GetSlotCount()):
		if i < ySlotCount:
			self.itemSlot.ShowSlotBaseImage(i)
		else:
			self.itemSlot.HideSlotBaseImage(i)

	self.itemSlot.SetItemSlot(0, dstVnum)
	self.itemSlot.SetPosition(12, 38 + int((self.itemToolTip.GetHeight() - (32 * ySlotCount)) / 2))

	var newWidth: int = int(self.itemToolTip.GetWidth()) + 60
	var newHeight: int = int(self.itemToolTip.GetHeight()) + 100

	self.itemToolTip.SetPosition(50, 38)
	self.titleBar.SetWidth(newWidth - 15)
	self.SetSize(newWidth, newHeight)
	self.board.SetSize(newWidth, newHeight)

	var pos = self.GetLocalPosition()
	self.SetPosition(pos[0], pos[1])

	self.SetTop()
	self.SetFocus()
	self.Show()


# uirefineelement.py:127 RefineElementDialog.OnIMEReturn
func OnIMEReturn() -> bool:
	self.AcceptRefine()
	return true


# uirefineelement.py:131 RefineElementDialog.AcceptRefine
func AcceptRefine() -> void:
	net.SendRefineElementPacket(0)
	self.Close()


# uirefineelement.py:135 RefineElementDialog.CancelRefine
func CancelRefine() -> void:
	net.SendRefineElementPacket(255)
	self.Close()


# uirefineelement.py:139 RefineElementDialog.Close
func Close() -> void:
	self.Hide()


# uirefineelement.py:142 RefineElementDialog.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.CancelRefine()
	return true
