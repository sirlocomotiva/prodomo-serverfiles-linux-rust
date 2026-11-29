# Port of `client/root/uispinwheel.py` class `SpinItem` (line 125).
extends "res://ui/ui/expanded_image_box.gd"


var itemData
var itemImg
var itemCount


# uispinwheel.py:126 SpinItem.__init__
func _init(rarityType, itemIdx, p_itemCount):
	super._init()
	self.__Load(rarityType, itemIdx, p_itemCount)


# uispinwheel.py:129 SpinItem.__Load
func __Load(rarityType, itemIdx, p_itemCount):
	var rarityImages = ["rarity_blue.png", "rarity_pink.png", "rarity_red.png", "jackpot_slot.png"]
	if rarityType >= 0 and rarityType < rarityImages.size():
		self.LoadImage(uiSpinWheel.IMG_DIR + rarityImages[rarityType])
	else:
		self.LoadImage(uiSpinWheel.IMG_DIR + rarityImages[0])

	if itemIdx < 0:
		return

	item.SelectItem(itemIdx)

	self.itemData = [itemIdx, p_itemCount]

	self.itemImg = uiSpinWheel.CreateWindow(ui.ExpandedImageBox.new(), self, [6, 5], item.GetIconImageFileName())
	self.itemImg.SAFE_SetStringEvent("MOUSE_OVER_IN", Callable(self, "__OverInItem"), itemIdx)
	self.itemImg.SAFE_SetStringEvent("MOUSE_OVER_OUT", Callable(self, "__OverOutItem"))
	if p_itemCount > 1:
		self.itemCount = uiSpinWheel.CreateWindow(ui.NumberLine.new(), self, [5 + 25, 5 + 20], str(p_itemCount))


# uispinwheel.py:149 SpinItem.SetAlpha
func SetAlpha(alpha):
	if self.itemImg:
		self.itemImg.SetAlpha(alpha)
	super.SetAlpha(alpha)


# uispinwheel.py:153 SpinItem.__OverOutItem
func __OverOutItem():
	var iface = constInfo.GetInterfaceInstance()
	if iface:
		if iface.tooltipItem:
			iface.tooltipItem.HideToolTip()


# uispinwheel.py:159 SpinItem.__OverInItem
func __OverInItem(itemIdx):
	var iface = constInfo.GetInterfaceInstance()
	if iface:
		if iface.tooltipItem:
			iface.tooltipItem.SetItemToolTip(itemIdx)
