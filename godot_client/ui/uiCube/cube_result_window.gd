# Port of `client/root/uicube.py` class `CubeResultWindow` (line 13).
extends "res://ui/ui/script_window.gd"

var titleBar = null
var btnClose = null
var cubeSlot = null
var tooltipItem = null
var itemVnum: int = 0
var eventClose = null


# uicube.py:14 CubeResultWindow.__init__
func _init() -> void:
	super()


# uicube.py:17 CubeResultWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uicube.py:20 CubeResultWindow.LoadWindow
func LoadWindow() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/CubeResultWindow.py")

	self.titleBar = self.GetChild("TitleBar")
	self.btnClose = self.GetChild("CloseButton")
	self.cubeSlot = self.GetChild("CubeSlot")

	self.cubeSlot.SetOverInItemEvent(self.__OnOverInItem)
	self.cubeSlot.SetOverOutItemEvent(self.__OnOverOutItem)
	self.titleBar.SetCloseEvent(self.__OnCloseButtonClick)
	self.btnClose.SetEvent(self.__OnCloseButtonClick)
	self.itemVnum = 0


# uicube.py:44 CubeResultWindow.Destroy
func Destroy() -> void:
	self.ClearDictionary()
	self.titleBar = null
	self.btnClose = null
	self.cubeSlot = null
	self.tooltipItem = null
	self.itemVnum = 0


# uicube.py:52 CubeResultWindow.SetItemToolTip
func SetItemToolTip(tt) -> void:
	self.tooltipItem = tt


# uicube.py:55 CubeResultWindow.SetCubeResultItem
func SetCubeResultItem(vnum: int, count: int) -> void:
	self.itemVnum = vnum
	if 0 == count:
		count = 1
	self.cubeSlot.SetItemSlot(0, vnum, count)


# uicube.py:63 CubeResultWindow.Open
func Open() -> void:
	self.Show()


# uicube.py:66 CubeResultWindow.Close
func Close() -> void:
	self.Hide()


# uicube.py:69 CubeResultWindow.__OnCloseButtonClick
func __OnCloseButtonClick() -> void:
	self.Close()


# uicube.py:72 CubeResultWindow.__OnOverInItem
func __OnOverInItem(_slotIndex: int) -> void:
	if self.tooltipItem:
		if 0 != self.itemVnum:
			self.tooltipItem.SetItemToolTip(self.itemVnum)


# uicube.py:77 CubeResultWindow.__OnOverOutItem
func __OnOverOutItem() -> void:
	if self.tooltipItem:
		self.tooltipItem.HideToolTip()


# uicube.py:81 CubeResultWindow.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	if self.eventClose:
		self.eventClose.call()
	return true
