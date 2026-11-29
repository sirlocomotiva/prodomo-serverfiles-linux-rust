# Port of `client/root/uicommon.py` class `InputDialogWithDescription` (line 170).
extends "res://ui/uiCommon/input_dialog.gd"

var description


# uicommon.py:172 InputDialogWithDescription.__init__: ScriptWindow.__init__ and this class's
# own __CreateDialog (Python's name mangling keeps InputDialog's out).
func _init():
	super(false)
	self.__CreateDescriptionDialog()


# uicommon.py:180 InputDialogWithDescription.__CreateDialog (renamed: GDScript would dispatch
# InputDialog's call to an override of the same name).
func __CreateDescriptionDialog():
	var pyScrLoader = ui.PythonScriptLoader.new()
	if localeInfo.IsARABIC():
		pyScrLoader.LoadScriptFile(self, str(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH")) + "inputdialogwithdescription.py")
	else:
		pyScrLoader.LoadScriptFile(self, "uiscript/inputdialogwithdescription.py")

	for name in ["Board", "AcceptButton", "CancelButton", "InputSlot", "InputValue", "Description"]:
		if not self.IsChild(name):
			exception.Abort("InputDialogWithDescription.LoadBoardDialog.BindObject")
			return
	var getObject = self.GetChild
	self.board = getObject.call("Board")
	self.acceptButton = getObject.call("AcceptButton")
	self.cancelButton = getObject.call("CancelButton")
	self.inputSlot = getObject.call("InputSlot")
	self.inputValue = getObject.call("InputValue")
	self.description = getObject.call("Description")


# uicommon.py:198 InputDialogWithDescription.SetDescription
func SetDescription(text):
	self.description.SetText(text)
