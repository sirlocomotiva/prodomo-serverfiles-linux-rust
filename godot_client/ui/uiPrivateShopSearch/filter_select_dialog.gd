# Port of `client/root/uiprivateshopsearch.py` class `FilterSelectDialog` (line 182).
extends "res://ui/ui/script_window.gd"

const FilterSlot = preload("res://ui/uiPrivateShopSearch/filter_slot.gd")

var filterList: Array = []
var mainWindow = null
var board = null
var filterScrollBar = null
var filterSlotWindowMask = null


# uiprivateshopsearch.py:183 FilterSelectDialog.__init__
func _init(p_mainWindow):
	super._init()
	self.filterList = []
	self.mainWindow = p_mainWindow
	self.__LoadWindow()
	self.__LoadFilter()


# uiprivateshopsearch.py:194 FilterSelectDialog.__LoadWindow
func __LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/PrivateShopSearchFilterDialog.py")

	self.board = self.GetChild("Board")
	self.board.SetCloseEvent(Callable(self, "Close"))

	self.filterScrollBar = self.GetChild("FilterScrollBar")
	self.filterScrollBar.SetScrollEvent(Callable(self, "OnFilterScroll"))
	self.filterScrollBar.Hide()

	self.filterSlotWindowMask = self.GetChild("FilterSlotWindowMask")


# uiprivateshopsearch.py:216 FilterSelectDialog.Open
func Open():
	self.Show()


# uiprivateshopsearch.py:219 FilterSelectDialog.Close
func Close():
	self.Hide()


# uiprivateshopsearch.py:222 FilterSelectDialog.AppendFilter
func AppendFilter(filter_config, title, save = true):
	var fslot = FilterSlot.new(self, 10, 36 + (22 + 2) * self.filterList.size())
	fslot.SetConfiguration(filter_config)
	fslot.SetTitle(title)
	fslot.SetClippingMaskWindow(self.filterSlotWindowMask)
	fslot.Show()

	self.filterList.append(fslot)

	if save:
		self.__SaveFilter()
	self.RefreshFilter()


# uiprivateshopsearch.py:235 FilterSelectDialog.RemoveFilter
func RemoveFilter(p_filter):
	for i in range(self.filterList.size()):
		if self.filterList[i] == p_filter:
			for j in range(i + 1, self.filterList.size()):
				self.filterList[j].AdjustOriginalPosition(0, -self.filterList[j].GetHeight() - 2)
			self.filterList.remove_at(i)
			break

	self.RefreshFilter()
	self.__SaveFilter()


# uiprivateshopsearch.py:248 FilterSelectDialog.ApplyFilter
func ApplyFilter(config):
	if self.mainWindow:
		self.mainWindow.OnApplyFilter(config)


# uiprivateshopsearch.py:251 FilterSelectDialog.RefreshFilter
func RefreshFilter():
	var itemCount = self.filterList.size()
	var span = (22 + 3) * itemCount - 2
	if itemCount > 0 and span > self.filterSlotWindowMask.GetHeight():
		self.filterScrollBar.SetSpan((22 + 2) * itemCount - self.filterSlotWindowMask.GetHeight() - 2)
		self.filterScrollBar.SetScrollStep(1.0 / float(itemCount))
		self.filterScrollBar.SetSpan(span - self.filterScrollBar.GetHeight())
		self.filterScrollBar.SetMiddleBarSize(4.0 / float(itemCount))
		self.filterScrollBar.SetPos(self.filterScrollBar.GetPos())

		if not self.filterScrollBar.IsShow():
			self.filterScrollBar.SetPos(0.0)

		self.filterScrollBar.Show()

		for filterSlot in self.filterList:
			filterSlot.SetClippingMaskWindow(self.filterSlotWindowMask)

		self.OnFilterScroll()
	else:
		for filterSlot in self.filterList:
			filterSlot.SetClippingMaskWindow(self)
			filterSlot.AdjustPosition(7, 0)

		self.filterScrollBar.Hide()


# uiprivateshopsearch.py:278 FilterSelectDialog.OnFilterScroll
func OnFilterScroll():
	var pos = self.filterScrollBar.GetPos() * self.filterScrollBar.GetSpan()
	for filterSlot in self.filterList:
		filterSlot.AdjustPosition(0, -pos)


# uiprivateshopsearch.py:284 FilterSelectDialog.OnMouseWheel
func OnMouseWheel(nLen):
	if self.IsIn():
		if nLen > 0:
			self.filterScrollBar.OnUp()
			return true
		elif nLen < 0:
			self.filterScrollBar.OnDown()
			return true
	return false


# uiprivateshopsearch.py:296 FilterSelectDialog.__SaveFilter
func __SaveFilter():
	var filter_list: Array = []
	for f in self.filterList:
		filter_list.append([f.GetTitle(), f.GetConfiguration()])
	var file = FileAccess.open("user://filter.cfg", FileAccess.WRITE)
	if file != null:
		file.store_var(filter_list)
		file.close()


# uiprivateshopsearch.py:303 FilterSelectDialog.__LoadFilter
func __LoadFilter():
	if FileAccess.file_exists("user://filter.cfg"):
		var file = FileAccess.open("user://filter.cfg", FileAccess.READ)
		if file != null:
			var data = file.get_var()
			file.close()
			if data is Array:
				for entry in data:
					if entry is Array and entry.size() >= 2:
						self.AppendFilter(entry[1], entry[0], false)
