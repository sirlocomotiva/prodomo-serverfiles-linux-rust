# Port of `client/root/uicommon.py` class `QuestionDialog2` (line 370).
extends "res://ui/uiCommon/question_dialog.gd"

var textLine1 = null
var textLine2 = null


# uicommon.py:372 QuestionDialog2.__init__
func _init(createDialog = true) -> void:
	super(false)
	if createDialog:
		self.__CreateDialog()


# uicommon.py:379 QuestionDialog2.__CreateDialog
func __CreateDialog() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/questiondialog2.py")

	self.board = self.GetChild("board")
	self.textLine1 = self.GetChild("message1")
	self.textLine2 = self.GetChild("message2")
	self.acceptButton = self.GetChild("accept")
	self.cancelButton = self.GetChild("cancel")


# uicommon.py:389 QuestionDialog2.SetText1
func SetText1(text: String) -> void:
	self.textLine1.SetText(text)


# uicommon.py:392 QuestionDialog2.SetText2
func SetText2(text: String) -> void:
	self.textLine2.SetText(text)
