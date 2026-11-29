# Port of `client/root/uicommon.py` class `QuestionDialogWithTimeLimit` (line 395).
extends "res://ui/uiCommon/question_dialog2.gd"


var endTime = 0


# uicommon.py:397 QuestionDialogWithTimeLimit.__init__
func _init() -> void:
	super(false)
	self.__CreateDialog()
	self.endTime = 0


# uicommon.py:406 QuestionDialogWithTimeLimit.__CreateDialog
func __CreateDialog() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/questiondialog2.py")

	self.board = self.GetChild("board")
	self.textLine1 = self.GetChild("message1")
	self.textLine2 = self.GetChild("message2")
	self.acceptButton = self.GetChild("accept")
	self.cancelButton = self.GetChild("cancel")


# uicommon.py:416 QuestionDialogWithTimeLimit.Open
func Open(msg: String = "", timeout = 0) -> void:
	self.SetCenterPosition()
	self.SetTop()
	self.Show()
	self.SetText1(msg)
	self.endTime = app.GetTime() + timeout


# uicommon.py:424 QuestionDialogWithTimeLimit.OnUpdate
func OnUpdate() -> void:
	var leftTime = max(0, self.endTime - app.GetTime())
	var fmt = str(localeInfo.Get("UI_LEFT_TIME"))
	self.SetText2(fmt % leftTime)
