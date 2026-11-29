class_name uiSystem
## Port of `client/root/uisystem.py` (godot_client/PORTING.md).

const SYSTEM_MENU_FOR_PORTAL = false # uisystem.py:16


# uisystem.py:20 SystemDialog
class SystemDialog extends "res://ui/ui/script_window.gd":
	var eventOpenHelpWindow = null
	var systemOptionDlg = null
	var gameOptionDlg = null
	var moveChannelDlg = null
	var popup = null

	# uisystem.py:22 SystemDialog.__init__
	func _init() -> void:
		super()
		self.__Initialize()

	# uisystem.py:26 SystemDialog.__Initialize
	func __Initialize() -> void:
		self.eventOpenHelpWindow = null
		self.systemOptionDlg = null
		self.gameOptionDlg = null
		if app.ENABLE_MOVE_CHANNEL:
			self.moveChannelDlg = null

	# uisystem.py:33 SystemDialog.LoadDialog
	func LoadDialog() -> void:
		if uiSystem.SYSTEM_MENU_FOR_PORTAL:
			self.__LoadSystemMenu_ForPortal()
		else:
			self.__LoadSystemMenu_Default()

	# uisystem.py:39 SystemDialog.__LoadSystemMenu_Default
	func __LoadSystemMenu_Default() -> void:
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "SystemDialog.py")

		if app.ENABLE_MOVE_CHANNEL:
			self.GetChild("movechannel_button").SAFE_SetEvent(self.__ClickMoveChannelButton)

		self.GetChild("system_option_button").SAFE_SetEvent(self.__ClickSystemOptionButton)
		self.GetChild("game_option_button").SAFE_SetEvent(self.__ClickGameOptionButton)
		self.GetChild("change_button").SAFE_SetEvent(self.__ClickChangeCharacterButton)
		self.GetChild("logout_button").SAFE_SetEvent(self.__ClickLogOutButton)
		self.GetChild("exit_button").SAFE_SetEvent(self.__ClickExitButton)
		self.GetChild("help_button").SAFE_SetEvent(self.__ClickHelpButton)
		self.GetChild("cancel_button").SAFE_SetEvent(self.Close)

	# uisystem.py:58 SystemDialog.__LoadSystemMenu_ForPortal
	func __LoadSystemMenu_ForPortal() -> void:
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "uiscript/systemdialog_forportal.py")

		if app.ENABLE_MOVE_CHANNEL:
			self.GetChild("movechannel_button").SAFE_SetEvent(self.__ClickMoveChannelButton)
		self.GetChild("system_option_button").SAFE_SetEvent(self.__ClickSystemOptionButton)
		self.GetChild("game_option_button").SAFE_SetEvent(self.__ClickGameOptionButton)
		self.GetChild("change_button").SAFE_SetEvent(self.__ClickChangeCharacterButton)
		self.GetChild("exit_button").SAFE_SetEvent(self.__ClickExitButton)
		self.GetChild("help_button").SAFE_SetEvent(self.__ClickHelpButton)
		self.GetChild("cancel_button").SAFE_SetEvent(self.Close)

	# uisystem.py:72 SystemDialog.Destroy
	func Destroy() -> void:
		self.ClearDictionary()
		if self.gameOptionDlg:
			self.gameOptionDlg.Destroy()
		if self.systemOptionDlg:
			self.systemOptionDlg.Destroy()
		self.__Initialize()

	# uisystem.py:83 SystemDialog.SetOpenHelpWindowEvent
	func SetOpenHelpWindowEvent(cb) -> void:
		self.eventOpenHelpWindow = cb

	# uisystem.py:86 SystemDialog.OpenDialog
	func OpenDialog() -> void:
		self.Show()

	# uisystem.py:89 SystemDialog.__ClickChangeCharacterButton
	func __ClickChangeCharacterButton() -> void:
		self.Close()
		net.ExitGame()

	# uisystem.py:94 SystemDialog.__OnClosePopupDialog
	func __OnClosePopupDialog() -> void:
		self.popup = null

	# uisystem.py:97 SystemDialog.__ClickLogOutButton
	func __ClickLogOutButton() -> void:
		self.Close()
		net.LogOutGame()

	# uisystem.py:110 SystemDialog.__ClickExitButton
	func __ClickExitButton() -> void:
		app.Exit()

	# uisystem.py:114 SystemDialog.__ClickSystemOptionButton
	func __ClickSystemOptionButton() -> void:
		self.Close()
		if not self.systemOptionDlg:
			self.systemOptionDlg = uiSystemOption.OptionDialog.new()
		if self.systemOptionDlg:
			self.systemOptionDlg.Show()

	# uisystem.py:122 SystemDialog.__ClickGameOptionButton
	func __ClickGameOptionButton() -> void:
		self.Close()
		if not self.gameOptionDlg:
			self.gameOptionDlg = uiGameOption.OptionDialog.new()
		if self.gameOptionDlg:
			self.gameOptionDlg.Show()

	# uisystem.py:130 SystemDialog.__ClickHelpButton
	func __ClickHelpButton() -> void:
		self.Close()
		if self.eventOpenHelpWindow is Callable and self.eventOpenHelpWindow.is_valid():
			self.eventOpenHelpWindow.call()

	# uisystem.py:136 SystemDialog.__ClickInGameShopButton
	func __ClickInGameShopButton() -> void:
		self.Close()
		net.SendChatPacket("/in_game_mall")

	# uisystem.py:144 SystemDialog.Close
	func Close() -> bool:
		self.Hide()
		return true

	# uisystem.py:148 SystemDialog.OnBlockMode
	func OnBlockMode(mode: int) -> void:
		uiGameOption.blockMode = mode
		if self.gameOptionDlg:
			self.gameOptionDlg.OnBlockMode(mode)

	# uisystem.py:154 SystemDialog.OnChangePKMode
	func OnChangePKMode() -> void:
		if self.gameOptionDlg:
			self.gameOptionDlg.OnChangePKMode()

	# uisystem.py:159 SystemDialog.OnPressExitKey
	func OnPressExitKey() -> bool:
		self.Close()
		return true

	# uisystem.py:163 SystemDialog.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		self.Close()
		return true

	# uisystem.py:168 SystemDialog.__ClickMoveChannelButton (app.ENABLE_MOVE_CHANNEL)
	func __ClickMoveChannelButton() -> void:
		if net.GetChannelNumber() == 99:
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("MOVE_CHANNEL_NOT_MOVE")))
			return
		elif net.GetMapIndex() >= 10000:
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("MOVE_CHANNEL_NOT_MOVE")))
			return
		if self.moveChannelDlg:
			self.moveChannelDlg.Show()
		else:
			var dlg = MoveChannelDialog.new()
			dlg.Show()
			self.moveChannelDlg = dlg
		self.Close()


# uisystem.py:188 MoveChannelDialog (app.ENABLE_MOVE_CHANNEL)
class MoveChannelDialog extends "res://ui/ui/script_window.gd":
	var _is_show: bool = false
	var ParentBoard = null
	var ChildBoard = null
	var ChannelList: Array = []
	var DlgWidht: int = 190
	var BlackBoardHeight: int = 0
	var DlgHeight: int = 0
	var AcceptBtn = null
	var CloseBtn = null
	var ChangeChannelNumber: int = 1
	var StartChannelNumber: int = 1

	# uisystem.py:189 MoveChannelDialog.__init__
	func _init() -> void:
		super()
		self.__LoadDialog()
		self._is_show = false

	# uisystem.py:197 MoveChannelDialog.__LoadDialog
	func __LoadDialog() -> void:
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "UIScript/MoveChannelDialog.py")

		self.ParentBoard = self.GetChild("MoveChannelBoard")
		self.ChildBoard = self.GetChild("BlackBoard")
		self.GetChild("MoveChannelTitle").SetCloseEvent(self.Close)

		self.ChannelList = []
		var cnt: int = self.GetChannelCount()

		self.DlgWidht = 190
		self.BlackBoardHeight = 23 * cnt + 5 * (cnt - 1) + 13
		self.DlgHeight = self.BlackBoardHeight + 75

		self.AcceptBtn = ui.MakeButton(self.ParentBoard, 13, self.DlgHeight - 33, "", "d:/ymir work/ui/public/", "acceptbutton00.sub", "acceptbutton01.sub", "acceptbutton02.sub")
		self.AcceptBtn.SetEvent(self.AcceptButton)
		self.CloseBtn = ui.MakeButton(self.ParentBoard, self.DlgWidht - 73, self.DlgHeight - 33, "", "d:/ymir work/ui/public/", "canclebutton00.sub", "canclebutton01.sub", "canclebutton02.sub")
		self.CloseBtn.SetEvent(self.Close)

		for i in range(cnt):
			var btn = ui.MakeButton(self.ChildBoard, 8, 6 + i * 28, "", "d:/ymir work/ui/game/myshop_deco/", "select_btn_01.sub", "select_btn_02.sub", "select_btn_03.sub")
			btn.SetText(self.GetChannelName(i + 1))
			btn.SetEvent(self.__SelectChannel, i + 1)
			self.ChannelList.append(btn)

		self.ParentBoard.SetSize(self.DlgWidht, self.DlgHeight)
		self.ChildBoard.SetSize(self.DlgWidht - 26, self.BlackBoardHeight)
		self.SetSize(self.DlgWidht, self.DlgHeight)
		self.UpdateRect()

	# uisystem.py:235 MoveChannelDialog.__SelectChannel
	func __SelectChannel(idx: int) -> void:
		self.ChangeChannelNumber = idx
		for btn in self.ChannelList:
			btn.SetUp()
			btn.Enable()
		if idx - 1 >= 0 and idx - 1 < self.ChannelList.size():
			self.ChannelList[idx - 1].Down()
			self.ChannelList[idx - 1].Disable()

	# uisystem.py:245 MoveChannelDialog.AcceptButton
	func AcceptButton() -> void:
		net.SendChatPacket("/move_channel %d" % self.ChangeChannelNumber)
		self.__SaveChannelInfo()
		self.StartChannelNumber = self.ChangeChannelNumber
		self.Close()

	# uisystem.py:255 MoveChannelDialog.Show
	func Show() -> void:
		super.Show()
		self.StartChannelNumber = net.GetChannelNumber()
		self.__SelectChannel(self.StartChannelNumber)
		self._is_show = true

	# uisystem.py:263 MoveChannelDialog.Close
	func Close() -> void:
		self.Hide()
		self._is_show = false

	# uisystem.py:267 MoveChannelDialog.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		self.Close()
		return true

	# uisystem.py:271 MoveChannelDialog.IsShowWindow
	func IsShowWindow() -> bool:
		return self._is_show

	# uisystem.py:274 MoveChannelDialog.__SaveChannelInfo
	func __SaveChannelInfo() -> void:
		var info: Array = self.__LoadChannelInfo()
		var loadRegionID: int = info[0]
		var loadServerID: int = info[1]
		var f := FileAccess.open("user://channel.inf", FileAccess.WRITE)
		if f != null:
			f.store_string("%d %d %d" % [loadServerID, self.ChangeChannelNumber, loadRegionID])
			f.close()

	# uisystem.py:282 MoveChannelDialog.__LoadChannelInfo
	func __LoadChannelInfo() -> Array:
		var f := FileAccess.open("user://channel.inf", FileAccess.READ)
		if f == null:
			return [-1, -1, -1]
		var line := f.get_line()
		f.close()
		var tokens := line.strip_edges().split(" ", false)
		if tokens.size() >= 2:
			var selServerID := int(tokens[0])
			var selChannelID := int(tokens[1])
			var regionID := int(tokens[2]) if tokens.size() >= 3 else 0
			return [regionID, selServerID, selChannelID]
		return [-1, -1, -1]

	# uisystem.py:301 MoveChannelDialog.GetChannelName
	func GetChannelName(idx: int) -> String:
		return "CH %d" % idx

	# uisystem.py:304 MoveChannelDialog.GetChannelCount
	func GetChannelCount() -> int:
		var info: Array = self.__LoadChannelInfo()
		var loadRegionID: int = info[0]
		var loadServerID: int = info[1]
		if serverInfo.REGION_DICT.has(loadRegionID) and serverInfo.REGION_DICT[loadRegionID].has(loadServerID):
			return serverInfo.REGION_DICT[loadRegionID][loadServerID]["channel"].size()
		return 1

	# uisystem.py:310 MoveChannelDialog.GetChannelNumber
	func GetChannelNumber() -> int:
		var info: Array = self.__LoadChannelInfo()
		return info[2]
