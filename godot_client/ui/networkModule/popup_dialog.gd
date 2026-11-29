# Port of `client/root/networkmodule.py` class `PopupDialog` (line 21).
extends "res://ui/ui/script_window.gd"

var CloseEvent


# networkmodule.py:23 PopupDialog.__init__
func _init():
	print("NEW POPUP DIALOG ----------------------------------------------------------------------------")
	super()
	self.CloseEvent = 0


# networkmodule.py:28 PopupDialog.__del__ (Window's _notification destroys the window).
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		print("---------------------------------------------------------------------------- DELETE POPUP DIALOG ")


# networkmodule.py:32 PopupDialog.LoadDialog
func LoadDialog():
	var PythonScriptLoader = ui.PythonScriptLoader.new()
	PythonScriptLoader.LoadScriptFile(self, "UIScript/PopupDialog.py")


# networkmodule.py:36 PopupDialog.Open. The default button name is localeInfo.UI_CANCEL as it
# was when the module was imported (a Python default is evaluated once); null stands for it.
func Open(Message, event = 0, ButtonName = null):
	if ButtonName == null:
		ButtonName = localeInfo.Get("UI_CANCEL")

	if ui._py.eq(true, self.IsShow()):
		self.Close()

	self.Lock()
	self.SetTop()
	self.CloseEvent = event

	var AcceptButton = self.GetChild("accept")
	AcceptButton.SetText(ButtonName)
	AcceptButton.SetEvent(self.Close)

	self.GetChild("message").SetText(Message)
	self.Show()


# networkmodule.py:52 PopupDialog.Close.
# Defect (fixed, ADR-0008): the original calls `self.CloseEvent()` whenever it is not 0. Its
# callers also pass None (introLogin `__Connect`: `Open(LOGIN_CONNETING, None, UI_CANCEL)`) and
# strings (introLogin `loginFailureFuncDict` maps WRONGPWD and WRONGMAT to locale texts), so
# Close raised TypeError: on the handshake, `OnHandShake`'s Close of the "connecting" popup
# raised before the LOGIN_CONNECT_SUCCESS popup opened and before constInfo.ACCOUNT_NAME was
# set, and confirming a wrong-password popup raised. The port calls only a Callable and treats
# any other value as no event.
func Close():
	if ui._py.eq(false, self.IsShow()):
		self.CloseEvent = 0
		return

	self.Unlock()
	self.Hide()

	if not ui._py.eq(0, self.CloseEvent):
		var event = self.CloseEvent
		if typeof(event) == TYPE_CALLABLE and (event as Callable).is_valid():
			(event as Callable).call()
		self.CloseEvent = 0


# networkmodule.py:65 PopupDialog.Destroy
func Destroy():
	self.Close()
	self.ClearDictionary()


# networkmodule.py:69 PopupDialog.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# networkmodule.py:73 PopupDialog.OnIMEReturn
func OnIMEReturn():
	self.Close()
	return true
