class_name uiWeb
## Port of `client/root/uiweb.py` (godot_client/PORTING.md).


# uiweb.py:9 WebWindow
class WebWindow extends "res://ui/ui/script_window.gd":
	var oldPos = null
	var titleBar = null

	# uiweb.py:10 WebWindow.__init__
	func _init() -> void:
		super("TOP_MOST")
		self.oldPos = null

	# uiweb.py:18 WebWindow.LoadWindow
	func LoadWindow() -> void:
		var pyScrLoader = ui.UILayoutLoader.new()
		if constInfo.IN_GAME_SHOP_ENABLE:
			pyScrLoader.LoadScriptFile(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "WebWindow.py")
		else:
			pyScrLoader.LoadScriptFile(self, "UIScript/WebWindow.py")
		self.titleBar = self.GetChild("TitleBar")
		self.titleBar.SetCloseEvent(self.__OnCloseButtonClick)

	# uiweb.py:39 WebWindow.Destroy
	func Destroy() -> void:
		app.HideWebPage()
		self.ClearDictionary()
		self.titleBar = null

	# uiweb.py:44 WebWindow.Open
	func Open(url: String) -> void:
		self.Refresh()
		self.Show()
		self.SetCenterPosition()

		var gpos = self.GetGlobalPosition()
		var sx = gpos[0] + 10
		var sy = gpos[1] + 30
		var ex = sx + self.GetWidth() - 20
		var ey = sy + self.GetHeight() - 40
		app.ShowWebPage(url, [sx, sy, ex, ey])

	# uiweb.py:56 WebWindow.Close
	func Close() -> void:
		app.HideWebPage()
		self.Hide()

	# uiweb.py:60 WebWindow.Clear
	func Clear() -> void:
		self.Refresh()

	# uiweb.py:63 WebWindow.Refresh
	func Refresh() -> void:
		pass

	# uiweb.py:66 WebWindow.__OnCloseButtonClick
	func __OnCloseButtonClick() -> void:
		print("close_web:click_close_button")
		self.Close()

	# uiweb.py:70 WebWindow.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		print("close_web:esc_key")
		self.Close()
		return true

	# uiweb.py:75 WebWindow.OnUpdate
	func OnUpdate() -> void:
		var newPos = self.GetGlobalPosition()
		if newPos == self.oldPos:
			return
		self.oldPos = newPos
		var sx = newPos[0] + 10
		var sy = newPos[1] + 30
		var ex = sx + self.GetWidth() - 20
		var ey = sy + self.GetHeight() - 40
		app.MoveWebPage([sx, sy, ex, ey])
