# Port of `client/root/uicustominventory.py` class `CategoryButton` (line 29).
extends "res://ui/ui/radio_button.gd"


var itemImage


# uicustominventory.py:30 CategoryButton.__init__
func _init(itemVnum):
	super._init()
	self.SetSize(40, 29)

	item.SelectItem(itemVnum)

	self.itemImage = ui.ExpandedImageBox.new()
	self.itemImage.SetParent(self)
	self.itemImage.LoadImage(item.GetIconImageFileName())
	self.itemImage.SetWindowVerticalAlignCenter()
	self.itemImage.SetWindowHorizontalAlignCenter()
	self.itemImage.SetScale(0.75, 0.75)
	self.itemImage.SetPosition(0, 0)
	self.itemImage.AddFlag("not_pick")
	self.itemImage.Show()


# uicustominventory.py:46 CategoryButton.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		itemImage = null
