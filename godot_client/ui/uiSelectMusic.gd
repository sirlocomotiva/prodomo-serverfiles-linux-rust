class_name uiSelectMusic
## Port of `client/root/uiselectmusic.py` (godot_client/PORTING.md).

const FILE_NAME_LEN = 20 # uiselectmusic.py:6
static var _default_thema: String = ""
static var DEFAULT_THEMA: String: # uiselectmusic.py:7
	get:
		if _default_thema.is_empty():
			_default_thema = str(localeInfo.Get("MUSIC_METIN2_DEFAULT_THEMA"))
		return _default_thema
	set(v):
		_default_thema = v

# uiselectmusic.py:9 Item
class Item extends "res://ui/ui/list_box_ex.gd".Item:
	var canLoad: int = 0
	var text: String = ""
	var textLine = null

	# uiselectmusic.py:10 Item.__init__
	func _init(fileName: String) -> void:
		super()
		self.canLoad = 0
		self.text = fileName
		self.textLine = self.__CreateTextLine(fileName.substr(0, FILE_NAME_LEN))

	# uiselectmusic.py:19 Item.GetText
	func GetText() -> String:
		return self.text

	# uiselectmusic.py:22 Item.SetSize
	func SetSize(_width, height) -> void:
		super.SetSize(6 * self.textLine.GetText().length() + 4, height)

	# uiselectmusic.py:25 Item.__CreateTextLine
	func __CreateTextLine(fileName: String):
		var line = ui.TextLine_.new()
		line.SetParent(self)
		if localeInfo.IsARABIC():
			line.SetPosition(6 * fileName.length() + 6, 0)
		else:
			line.SetPosition(0, 0)
		line.SetText(fileName)
		line.Show()
		return line


# uiselectmusic.py:38 PopupDialog
class PopupDialog extends "res://ui/ui/script_window.gd":
	var textLine = null
	var okButton = null

	# uiselectmusic.py:39 PopupDialog.__init__
	func _init(_parent = null) -> void:
		super()
		self.__Load()
		self.__Bind()

	# uiselectmusic.py:50 PopupDialog.__Load
	func __Load() -> void:
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "UIScript/PopupDialog.py")

	# uiselectmusic.py:58 PopupDialog.__Bind
	func __Bind() -> void:
		self.textLine = self.GetChild("message")
		self.okButton = self.GetChild("accept")
		self.okButton.SAFE_SetEvent(self.__OnOK)

	# uiselectmusic.py:68 PopupDialog.Open
	func Open(msg: String) -> void:
		self.textLine.SetText(msg)
		self.SetCenterPosition()
		self.Show()
		self.SetTop()

	# uiselectmusic.py:74 PopupDialog.__OnOK
	func __OnOK() -> void:
		self.Hide()


# uiselectmusic.py:77 FileListDialog
class FileListDialog extends "res://ui/ui/script_window.gd":
	var isLoaded: int = 0
	var selectEvent = null
	var fileListBox = null
	var popupDialog = null
	var board = null
	var okButton = null
	var cancelButton = null
	var refreshButton = null
	var popupText = null

	# uiselectmusic.py:78 FileListDialog.__init__
	func _init() -> void:
		super()
		self.isLoaded = 0
		self.selectEvent = null
		self.fileListBox = null

	# uiselectmusic.py:90 FileListDialog.Show
	func Show() -> void:
		if self.isLoaded == 0:
			self.isLoaded = 1
			self.__Load()
		super.Show()

	# uiselectmusic.py:98 FileListDialog.Open
	func Open() -> void:
		self.Show()
		self.SetCenterPosition()
		self.SetTop()
		if self.fileListBox.IsEmpty():
			self.__PopupMessage(str(localeInfo.Get("MUSIC_EMPTY_MUSIC_LIST")))

	# uiselectmusic.py:107 FileListDialog.Close
	func Close() -> void:
		if self.popupDialog:
			self.popupDialog.Hide()
		self.Hide()

	# uiselectmusic.py:111 FileListDialog.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		self.Close()
		return true

	# uiselectmusic.py:115 FileListDialog.SAFE_SetSelectEvent
	func SAFE_SetSelectEvent(cb) -> void:
		self.selectEvent = cb

	# uiselectmusic.py:118 FileListDialog.__CreateFileListBox
	func __CreateFileListBox():
		var listBox = ui.ListBoxEx.new()
		listBox.SetParent(self)
		if localeInfo.IsARABIC():
			listBox.SetPosition(self.GetWidth() - listBox.GetWidth() - 10, 50)
		else:
			listBox.SetPosition(15, 50)
		listBox.Show()
		return listBox

	# uiselectmusic.py:130 FileListDialog.__Load
	func __Load() -> void:
		self.popupDialog = PopupDialog.new(self)
		if localeInfo.IsARABIC():
			self.__Load_LoadScript(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "MusicListWindow.py")
		else:
			self.__Load_LoadScript("UIScript/MusicListWindow.py")
		self.__Load_BindObject()

		self.refreshButton.SAFE_SetEvent(self.__OnRefresh)
		self.cancelButton.SAFE_SetEvent(self.__OnCancel)
		self.okButton.SAFE_SetEvent(self.__OnOK)
		self.board.SetCloseEvent(self.__OnCancel)
		self.UpdateRect()
		self.__RefreshFileList()

	# uiselectmusic.py:148 FileListDialog.__Load_LoadScript
	func __Load_LoadScript(fileName: String) -> void:
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, fileName)

	# uiselectmusic.py:156 FileListDialog.__Load_BindObject
	func __Load_BindObject() -> void:
		self.fileListBox = self.__CreateFileListBox()
		self.fileListBox.SetScrollBar(self.GetChild("ScrollBar"))
		self.board = self.GetChild("board")
		self.okButton = self.GetChild("ok")
		self.cancelButton = self.GetChild("cancel")
		self.refreshButton = self.GetChild("refresh")
		self.popupText = self.popupDialog.GetChild("message")

	# uiselectmusic.py:172 FileListDialog.__PopupMessage
	func __PopupMessage(msg: String) -> void:
		self.popupDialog.Open(msg)

	# uiselectmusic.py:175 FileListDialog.__OnOK
	func __OnOK() -> void:
		var selItem = self.fileListBox.GetSelectedItem()
		if selItem:
			if self.selectEvent is Callable and self.selectEvent.is_valid():
				self.selectEvent.call(selItem.GetText())
			self.Hide()
		else:
			self.__PopupMessage(str(localeInfo.Get("MUSIC_NOT_SELECT_MUSIC")))

	# uiselectmusic.py:184 FileListDialog.__OnCancel
	func __OnCancel() -> void:
		self.Hide()

	# uiselectmusic.py:187 FileListDialog.__OnRefresh
	func __OnRefresh() -> void:
		self.__RefreshFileList()

	# uiselectmusic.py:190 FileListDialog.__RefreshFileList
	func __RefreshFileList() -> void:
		self.__ClearFileList()
		self.__AppendFile(uiSelectMusic.DEFAULT_THEMA)
		self.__AppendFileList("mp3")

	# uiselectmusic.py:195 FileListDialog.__ClearFileList
	func __ClearFileList() -> void:
		self.fileListBox.RemoveAllItems()

	# uiselectmusic.py:198 FileListDialog.__AppendFileList
	func __AppendFileList(file_filter: String) -> void:
		var fileNameList = app.GetFileList("BGM/*." + file_filter)
		for fileName in fileNameList:
			self.__AppendFile(fileName)

	# uiselectmusic.py:203 FileListDialog.__AppendFile
	func __AppendFile(fileName: String) -> void:
		self.fileListBox.AppendItem(Item.new(fileName))
