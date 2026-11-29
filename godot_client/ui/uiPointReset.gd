class_name uiPointReset
## Port of `client/root/uipointreset.py` (godot_client/PORTING.md).


# uipointreset.py:8 PointResetDialog
class PointResetDialog extends "res://ui/ui/script_window.gd":
	var ConfirmDialog = null
	var ConfirmText = null
	var ConfirmText2 = null
	var ConfirmAcceptButton = null
	var ConfirmCancelButton = null

	# uipointreset.py:10 PointResetDialog.__init__
	func _init() -> void:
		super()
		self.ConfirmDialog = ui.ScriptWindow.new()

	# uipointreset.py:14 PointResetDialog.LoadDialog
	func LoadDialog() -> void:
		var layoutLoader = ui.UILayoutLoader.new()
		layoutLoader.LoadScriptFile(self, "uiscript/questiondialog2.py")
		layoutLoader.LoadScriptFile(self.ConfirmDialog, "uiscript/questiondialog2.py")

		var GetObject = self.ConfirmDialog.GetChild
		self.ConfirmText = GetObject.call("message1")
		self.ConfirmText2 = GetObject.call("message2")
		self.ConfirmAcceptButton = GetObject.call("accept")
		self.ConfirmCancelButton = GetObject.call("cancel")

		self.GetChild("message1").SetText("Reset stat/skill points.")
		self.GetChild("message2").SetText("Cost is 500 Yang. Do you want to reset?")
		self.GetChild("accept").SetEvent(self.OpenConfirmDialog)
		self.GetChild("cancel").SetEvent(self.Close)

		self.ConfirmText.SetText("Current level experience will be lost.")
		self.ConfirmText.SetFontColor(1.0, 0.3, 0.3)
		self.ConfirmText2.SetText("Really reset?")
		self.ConfirmAcceptButton.SetEvent(self.ResetPoint)
		self.ConfirmCancelButton.SetEvent(self.Close)

	# uipointreset.py:45 PointResetDialog.Destroy
	func Destroy() -> void:
		self.ClearDictionary()
		if self.ConfirmDialog:
			self.ConfirmDialog.ClearDictionary()
		if self.ConfirmAcceptButton:
			self.ConfirmAcceptButton.SetEvent(null)
		if self.ConfirmCancelButton:
			self.ConfirmCancelButton.SetEvent(null)
		self.ConfirmDialog = null
		self.ConfirmText = null
		self.ConfirmText2 = null
		self.ConfirmAcceptButton = null
		self.ConfirmCancelButton = null

	# uipointreset.py:56 PointResetDialog.OpenDialog
	func OpenDialog() -> void:
		self.Show()

	# uipointreset.py:59 PointResetDialog.OpenConfirmDialog
	func OpenConfirmDialog() -> void:
		self.ConfirmDialog.Show()
		self.ConfirmDialog.SetTop()

	# uipointreset.py:63 PointResetDialog.ResetPoint
	func ResetPoint() -> void:
		net.SendChatPacket("/pointreset")
		self.Close()

	# uipointreset.py:67 PointResetDialog.Close
	func Close() -> bool:
		self.ConfirmDialog.Hide()
		self.Hide()
		return true

	# uipointreset.py:72 PointResetDialog.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		self.Close()
		return true
