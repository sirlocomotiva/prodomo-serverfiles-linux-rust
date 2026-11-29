class_name uiPickMoney
## Port of `client/root/uipickmoney.py` (godot_client/PORTING.md).


# uipickmoney.py:6 PickMoneyDialog
class PickMoneyDialog extends "res://ui/ui/script_window.gd":
	var unitValue = 1
	var maxValue = 0
	var eventAccept = null
	var board = null
	var maxValueTextLine = null
	var pickValueEditLine = null
	var acceptButton = null
	var cancelButton = null

	# uipickmoney.py:7 PickMoneyDialog.__init__
	func _init() -> void:
		super()
		self.unitValue = 1
		self.maxValue = 0
		self.eventAccept = null

	# uipickmoney.py:17 PickMoneyDialog.LoadDialog
	func LoadDialog() -> void:
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "UIScript/PickMoneyDialog.py")

		self.board = self.GetChild("board")
		self.maxValueTextLine = self.GetChild("max_value")
		self.pickValueEditLine = self.GetChild("money_value")
		self.acceptButton = self.GetChild("accept_button")
		self.cancelButton = self.GetChild("cancel_button")

		self.pickValueEditLine.SetReturnEvent(self.OnAccept)
		self.pickValueEditLine.SetEscapeEvent(self.Close)
		self.acceptButton.SetEvent(self.OnAccept)
		self.cancelButton.SetEvent(self.Close)
		self.board.SetCloseEvent(self.Close)

	# uipickmoney.py:41 PickMoneyDialog.Destroy
	func Destroy() -> void:
		self.ClearDictionary()
		self.eventAccept = null
		self.maxValue = 0
		self.pickValueEditLine = null
		self.acceptButton = null
		self.cancelButton = null
		self.board = null

	# uipickmoney.py:50 PickMoneyDialog.SetTitleName
	func SetTitleName(text: String) -> void:
		self.board.SetTitleName(text)

	# uipickmoney.py:53 PickMoneyDialog.SetAcceptEvent
	func SetAcceptEvent(cb) -> void:
		self.eventAccept = cb

	# uipickmoney.py:56 PickMoneyDialog.SetMax
	func SetMax(max_len: int) -> void:
		self.pickValueEditLine.SetMax(max_len)

	# uipickmoney.py:59 PickMoneyDialog.Open
	func Open(p_maxValue, p_unitValue = 1) -> void:
		if localeInfo.IsYMIR() or localeInfo.IsCHEONMA() or localeInfo.IsHONGKONG():
			p_unitValue = ""

		var width = self.GetWidth()
		var mpos = wndMgr.GetMousePosition()
		var mouseX = mpos[0]
		var mouseY = mpos[1]
		var xPos: int
		if mouseX + UiUtil.div(width, 2) > wndMgr.GetScreenWidth():
			xPos = wndMgr.GetScreenWidth() - width
		elif mouseX - UiUtil.div(width, 2) < 0:
			xPos = 0
		else:
			xPos = mouseX - UiUtil.div(width, 2)

		self.SetPosition(xPos, mouseY - self.GetHeight() - 20)

		if localeInfo.IsARABIC():
			self.maxValueTextLine.SetText("/" + str(p_maxValue))
		else:
			self.maxValueTextLine.SetText(" / " + str(p_maxValue))

		self.pickValueEditLine.SetText(str(p_unitValue))
		self.pickValueEditLine.SetFocus()

		ime.SetCursorPosition(1)

		self.unitValue = p_unitValue
		self.maxValue = p_maxValue
		self.Show()
		self.SetTop()

	# uipickmoney.py:91 PickMoneyDialog.Close
	func Close() -> void:
		self.pickValueEditLine.KillFocus()
		self.Hide()

	# uipickmoney.py:95 PickMoneyDialog.OnAccept
	func OnAccept() -> void:
		var text: String = str(self.pickValueEditLine.GetText())
		if text.length() > 0 and text.is_valid_int() and not text.begins_with("-") and not text.begins_with("+"):
			var money = mini(int(text), int(self.maxValue))
			if money > 0:
				if self.eventAccept is Callable and self.eventAccept.is_valid():
					self.eventAccept.call(money)
		self.Close()
