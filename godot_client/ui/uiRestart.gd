class_name uiRestart
## Port of `client/root/uirestart.py` (godot_client/PORTING.md).


# uirestart.py:9 RestartDialog
class RestartDialog extends "res://ui/ui/script_window.gd":
	var restartHereButton = null
	var restartTownButton = null
	var restartNowButton = null

	# uirestart.py:11 RestartDialog.__init__
	func _init() -> void:
		super()

	# uirestart.py:17 RestartDialog.LoadDialog
	func LoadDialog() -> int:
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "uiscript/restartdialog.py")

		self.restartHereButton = self.GetChild("restart_here_button")
		self.restartTownButton = self.GetChild("restart_town_button")
		self.restartNowButton = self.GetChild("restart_now_button")

		self.restartHereButton.SetEvent(self.RestartHere)
		self.restartTownButton.SetEvent(self.RestartTown)
		self.restartNowButton.SetEvent(self.RestartNow)
		return 1

	# uirestart.py:45 RestartDialog.Destroy
	func Destroy() -> void:
		self.restartHereButton = null
		self.restartTownButton = null
		self.restartNowButton = null
		self.ClearDictionary()

	# uirestart.py:51 RestartDialog.OpenDialog
	func OpenDialog() -> void:
		self.Show()

	# uirestart.py:54 RestartDialog.Close
	func Close() -> bool:
		self.Hide()
		return true

	# uirestart.py:58 RestartDialog.RestartHere
	func RestartHere() -> void:
		net.SendChatPacket("/restart_here")

	# uirestart.py:61 RestartDialog.RestartTown
	func RestartTown() -> void:
		net.SendChatPacket("/restart_town")

	# uirestart.py:64 RestartDialog.RestartNow
	func RestartNow() -> void:
		net.SendChatPacket("/restart_now")

	# uirestart.py:67 RestartDialog.OnPressExitKey
	func OnPressExitKey() -> bool:
		return true

	# uirestart.py:70 RestartDialog.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		return true
