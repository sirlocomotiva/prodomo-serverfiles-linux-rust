# Port of `client/root/uirefineelement.py` class `RefineElementChangeDialog` (line 146).
extends "res://ui/ui/script_window.gd"


var board = null
var acceptButton = null
var cancelButton = null
var costText = null
var elementButtonDict: Dictionary = {}
var changeElementType: int = 255
var currentElementType: int = -1


# uirefineelement.py:147 RefineElementChangeDialog.__init__
func _init() -> void:
	super()
	self.Initialize()


# uirefineelement.py:151 RefineElementChangeDialog.Initialize
func Initialize() -> void:
	self.board = null
	self.acceptButton = null
	self.cancelButton = null
	self.costText = null
	self.elementButtonDict = {}
	self.changeElementType = 255
	self.currentElementType = -1


# uirefineelement.py:161 RefineElementChangeDialog.LoadWindow
func LoadWindow() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/RefineElementChange.py")

	self.board = self.GetChild("board")
	self.acceptButton = self.GetChild("AcceptButton")
	self.cancelButton = self.GetChild("CancelButton")
	self.costText = self.GetChild("Cost")

	self.elementButtonDict[chrmgr.REFINE_ELEMENT_CATEGORY_ELECT] = self.GetChild("ElectButton")
	self.elementButtonDict[chrmgr.REFINE_ELEMENT_CATEGORY_FIRE] = self.GetChild("FireButton")
	self.elementButtonDict[chrmgr.REFINE_ELEMENT_CATEGORY_ICE] = self.GetChild("IceButton")
	self.elementButtonDict[chrmgr.REFINE_ELEMENT_CATEGORY_WIND] = self.GetChild("WindButton")
	self.elementButtonDict[chrmgr.REFINE_ELEMENT_CATEGORY_EARTH] = self.GetChild("EarthButton")
	self.elementButtonDict[chrmgr.REFINE_ELEMENT_CATEGORY_DARK] = self.GetChild("DarkButton")

	self.board.SetCloseEvent(self.CancelRefine)
	self.acceptButton.SetEvent(self.AcceptRefine)
	self.cancelButton.SetEvent(self.CancelRefine)

	for key in self.elementButtonDict:
		self.elementButtonDict[key].SetEvent(self.SelectElementType, key)


# uirefineelement.py:193 RefineElementChangeDialog.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uirefineelement.py:196 RefineElementChangeDialog.Destroy
func Destroy() -> void:
	self.ClearDictionary()
	self.Initialize()


# uirefineelement.py:200 RefineElementChangeDialog.Open
func Open(_srcCell: int, dstCell: int) -> void:
	for key in self.elementButtonDict:
		var value = self.elementButtonDict[key]
		value.Enable()
		value.SetUp()

	self.costText.SetText(localeInfo.NumberToMoneyString(item.REFINE_ELEMENT_CHANGE_YANG))

	var currentElementRefine = player.GetItemRefineElement(dstCell)
	if currentElementRefine:
		var elementType: int = int(int(currentElementRefine) / 100000000) - 1
		self.currentElementType = elementType
		if self.elementButtonDict.has(elementType):
			self.elementButtonDict[elementType].Disable()

	self.SetTop()
	self.SetFocus()
	self.Show()


# uirefineelement.py:218 RefineElementChangeDialog.SelectElementType
func SelectElementType(elementType: int) -> void:
	self.changeElementType = elementType + 1
	for key in self.elementButtonDict:
		var value = self.elementButtonDict[key]
		if key == elementType:
			value.Down()
		else:
			if key != self.currentElementType:
				value.SetUp()


# uirefineelement.py:227 RefineElementChangeDialog.AcceptRefine
func AcceptRefine() -> void:
	net.SendRefineElementPacket(self.changeElementType)
	self.Close()


# uirefineelement.py:231 RefineElementChangeDialog.CancelRefine
func CancelRefine() -> void:
	net.SendRefineElementPacket(255)
	self.Close()


# uirefineelement.py:235 RefineElementChangeDialog.Close
func Close() -> void:
	self.Hide()


# uirefineelement.py:238 RefineElementChangeDialog.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.CancelRefine()
	return true
