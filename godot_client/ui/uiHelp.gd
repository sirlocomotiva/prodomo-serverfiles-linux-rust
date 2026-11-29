class_name uiHelp
## Port of `client/root/uihelp.py` (godot_client/PORTING.md).

const ENABLE_HELP_MULTIPAGE = 0 # uihelp.py:6


# uihelp.py:8 HelpWindow
class HelpWindow extends "res://ui/ui/script_window.gd":
	var eventClose = null
	var btnClose = null
	var closeButton = null
	var pages: Dictionary = {}
	var btnPages: Dictionary = {}

	# uihelp.py:9 HelpWindow.__init__
	func _init() -> void:
		super("TOP_MOST")
		self.eventClose = null

	# uihelp.py:15 HelpWindow.LoadDialog
	func LoadDialog() -> void:
		if ENABLE_HELP_MULTIPAGE:
			self.LoadDialogMultiPage()
		else:
			self.LoadDialogSinglePage()

	# uihelp.py:21 HelpWindow.LoadDialogSinglePage
	func LoadDialogSinglePage() -> void:
		var pyScrLoader = ui.UILayoutLoader.new()
		if localeInfo.IsARABIC():
			pyScrLoader.LoadScriptFile(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "HelpWindow.py")
		else:
			pyScrLoader.LoadScriptFile(self, "UIScript/HelpWindow.py")
		self.btnClose = self.GetChild("close_button")

	# uihelp.py:41 HelpWindow.LoadDialogMultiPage
	func LoadDialogMultiPage() -> void:
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "UIScript/HelpWindow2.py")

		var GetObject = self.GetChild
		self.btnClose = GetObject.call("close_button")
		self.pages = {}
		self.btnPages = {}
		self.pages[0] = GetObject.call("page_1")
		self.pages[1] = GetObject.call("page_2")
		self.btnPages[0] = GetObject.call("page_1_button")
		self.btnPages[1] = GetObject.call("page_2_button")
		self.btnPages[0].SAFE_SetEvent(self.__OnClickPage1)
		self.btnPages[1].SAFE_SetEvent(self.__OnClickPage2)
		self.__SelectPage(0)

	# uihelp.py:67 HelpWindow.__OnClickPage1
	func __OnClickPage1() -> void:
		self.__SelectPage(0)

	# uihelp.py:70 HelpWindow.__OnClickPage2
	func __OnClickPage2() -> void:
		self.__SelectPage(1)

	# uihelp.py:73 HelpWindow.Destroy
	func Destroy() -> void:
		self.eventClose = null
		self.closeButton = null
		self.btnClose = null
		self.pages = {}
		self.btnPages = {}

	# uihelp.py:79 HelpWindow.SetCloseEvent
	func SetCloseEvent(cb) -> void:
		self.eventClose = cb
		self.btnClose.SetEvent(cb)

	# uihelp.py:83 HelpWindow.Open
	func Open() -> void:
		self.Lock()
		self.Show()

	# uihelp.py:87 HelpWindow.Close
	func Close() -> void:
		self.Unlock()
		self.Hide()

	# uihelp.py:91 HelpWindow.OnKeyDown
	func OnKeyDown(key) -> bool:
		if app.DIK_H == key and self.eventClose is Callable and self.eventClose.is_valid():
			self.eventClose.call()
		return true

	# uihelp.py:97 HelpWindow.OnIMEReturn
	func OnIMEReturn() -> bool:
		return true

	# uihelp.py:100 HelpWindow.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		if self.eventClose is Callable and self.eventClose.is_valid():
			self.eventClose.call()
		return true

	# uihelp.py:105 HelpWindow.OnPressExitKey
	func OnPressExitKey() -> bool:
		if self.eventClose is Callable and self.eventClose.is_valid():
			self.eventClose.call()
		return true

	# uihelp.py:110 HelpWindow.__SelectPage
	func __SelectPage(pageIndex: int) -> void:
		for page in self.pages.values():
			page.Hide()
		for btn in self.btnPages.values():
			btn.SetUp()
		self.pages[pageIndex].Show()
		self.btnPages[pageIndex].Down()
