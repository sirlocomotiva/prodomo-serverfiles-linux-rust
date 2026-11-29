# Port of `client/root/uiuploadmark.py` class `SymbolSelectDialog` (line 236).
extends "res://ui/ui/script_window.gd"

const SymbolItem = preload("res://ui/uiUploadMark/symbol_item.gd")
const PopupDialog = preload("res://ui/uiUploadMark/popup_dialog.gd")


var selectEvent = null
var isLoaded = 0
var popupDialog = null
var symbolListBox = null
var popupText = null
var board = null
var okButton = null
var cancelButton = null
var refreshButton = null


# uiuploadmark.py:237 SymbolSelectDialog.__init__
func _init():
	super._init()
	self.selectEvent = null
	self.isLoaded = 0


# uiuploadmark.py:248 SymbolSelectDialog.Show
func Show():
	if self.isLoaded == 0:
		self.isLoaded = 1
		self.__Load()
	super.Show()


# uiuploadmark.py:256 SymbolSelectDialog.Open
func Open():
	self.Show()
	self.SetCenterPosition()
	self.SetTop()

	if self.symbolListBox.IsEmpty():
		self.__PopupMessage(localeInfo.Get("GUILDMARK_UPLOADER_ERROR_PATH"))


# uiuploadmark.py:265 SymbolSelectDialog.Close
func Close():
	if self.popupDialog:
		self.popupDialog.Hide()
	self.Hide()


# uiuploadmark.py:269 SymbolSelectDialog.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uiuploadmark.py:273 SymbolSelectDialog.SAFE_SetSelectEvent
func SAFE_SetSelectEvent(ev):
	self.selectEvent = ev


# uiuploadmark.py:276 SymbolSelectDialog.__CreateSymbolListBox
func __CreateSymbolListBox():
	var lb = ui.ListBoxEx.new()
	lb.SetParent(self)
	lb.SetPosition(15, 50)
	lb.Show()
	return lb


# uiuploadmark.py:283 SymbolSelectDialog.__Load
func __Load():
	self.popupDialog = PopupDialog.new(self)

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/MarkListWindow.py")

	self.symbolListBox = self.__CreateSymbolListBox()
	self.symbolListBox.SetScrollBar(self.GetChild("ScrollBar"))

	self.popupText = self.popupDialog.GetChild("message")
	self.popupDialog.GetChild("accept").SetEvent(self.popupDialog.Hide)

	self.board = self.GetChild("board")
	self.okButton = self.GetChild("ok")
	self.cancelButton = self.GetChild("cancel")
	self.refreshButton = self.GetChild("refresh")

	self.refreshButton.SetEvent(self.__OnRefresh)
	self.cancelButton.SetEvent(self.__OnCancel)
	self.okButton.SetEvent(self.__OnOK)
	self.board.SetCloseEvent(self.__OnCancel)
	self.board.SetTitleName(localeInfo.Get("SYMBOLLIST_TITLE"))
	self.UpdateRect()

	self.__RefreshFileList()


# uiuploadmark.py:318 SymbolSelectDialog.__PopupMessage
func __PopupMessage(msg):
	self.popupDialog.Open(msg)


# uiuploadmark.py:321 SymbolSelectDialog.__OnOK
func __OnOK():
	var selItem = self.symbolListBox.GetSelectedItem()
	if selItem:
		if selItem.canLoad != 1:
			self.__PopupMessage(localeInfo.Get("GUILDMARK_UPLOADER_ERROR_FILE_FORMAT"))
		elif selItem.imgWidth != 64:
			self.__PopupMessage(localeInfo.Get("GUILDMARK_UPLOADER_ERROR_64_WIDTH"))
		elif selItem.imgHeight != 128:
			self.__PopupMessage(localeInfo.Get("GUILDMARK_UPLOADER_ERROR_128_HEIGHT"))
		else:
			if self.selectEvent:
				self.selectEvent.call(selItem.GetText())
			self.Hide()
	else:
		self.__PopupMessage(localeInfo.Get("GUILDMARK_UPLOADER_ERROR_SELECT"))


# uiuploadmark.py:336 SymbolSelectDialog.__OnCancel
func __OnCancel():
	self.Hide()


# uiuploadmark.py:339 SymbolSelectDialog.__OnRefresh
func __OnRefresh():
	self.__RefreshFileList()


# uiuploadmark.py:342 SymbolSelectDialog.__RefreshFileList
func __RefreshFileList():
	self.__ClearFileList()
	self.__AppendFileList("jpg")


# uiuploadmark.py:346 SymbolSelectDialog.__ClearFileList
func __ClearFileList():
	self.symbolListBox.RemoveAllItems()


# uiuploadmark.py:349 SymbolSelectDialog.__AppendFileList
func __AppendFileList(file_filter):
	var fileNameList = app.GetFileList("upload/*." + file_filter)
	for fileName in fileNameList:
		self.__AppendFile(fileName)


# uiuploadmark.py:354 SymbolSelectDialog.__AppendFile
func __AppendFile(fileName):
	self.symbolListBox.AppendItem(SymbolItem.new(fileName))
