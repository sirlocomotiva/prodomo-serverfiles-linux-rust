# Port of `client/root/uicommon.py` class `InputDialogWithDescription2` (line 201).
extends "res://ui/uiCommon/input_dialog.gd"

var description1 = null
var description2 = null


# uicommon.py:203 InputDialogWithDescription2.__init__
func _init() -> void:
	super(false)
	self.__CreateDialog()


# uicommon.py:211 InputDialogWithDescription2.__CreateDialog
func __CreateDialog() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/inputdialogwithdescription2.py")

	var getObject = self.GetChild
	self.board = getObject.call("Board")
	self.acceptButton = getObject.call("AcceptButton")
	self.cancelButton = getObject.call("CancelButton")
	self.inputSlot = getObject.call("InputSlot")
	self.inputValue = getObject.call("InputValue")
	self.description1 = getObject.call("Description1")
	self.description2 = getObject.call("Description2")


# uicommon.py:230 InputDialogWithDescription2.SetDescription1
func SetDescription1(text: String) -> void:
	self.description1.SetText(text)


# uicommon.py:233 InputDialogWithDescription2.SetDescription2
func SetDescription2(text: String) -> void:
	self.description2.SetText(text)
