# Port of `client/root/uiuploadmark.py` class `MarkSelectDialog` (line 111).
extends "res://ui/ui/script_window.gd"

const MarkItem = preload("res://ui/uiUploadMark/mark_item.gd")
const PopupDialog = preload("res://ui/uiUploadMark/popup_dialog.gd")


var selectEvent = null
var isLoaded = 0
var popupDialog = null
var markListBox = null
var popupText = null
var board = null
var okButton = null
var cancelButton = null
var refreshButton = null


# uiuploadmark.py:112 MarkSelectDialog.__init__
func _init():
	super._init()
	self.selectEvent = null
	self.isLoaded = 0


# uiuploadmark.py:123 MarkSelectDialog.Show
func Show():
	if self.isLoaded == 0:
		self.isLoaded = 1
		self.__Load()
	super.Show()


# uiuploadmark.py:131 MarkSelectDialog.Open
func Open():
	self.Show()
	self.SetCenterPosition()
	self.SetTop()

	if self.markListBox.IsEmpty():
		self.__PopupMessage(localeInfo.Get("GUILDMARK_UPLOADER_ERROR_PATH"))


# uiuploadmark.py:140 MarkSelectDialog.Close
func Close():
	if self.popupDialog:
		self.popupDialog.Hide()
	self.Hide()


# uiuploadmark.py:144 MarkSelectDialog.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uiuploadmark.py:148 MarkSelectDialog.SAFE_SetSelectEvent
func SAFE_SetSelectEvent(ev):
	self.selectEvent = ev


# uiuploadmark.py:151 MarkSelectDialog.__CreateMarkListBox
func __CreateMarkListBox():
	var lb = ui.ListBoxEx.new()
	lb.SetParent(self)
	lb.SetPosition(15, 50)
	lb.Show()
	return lb


# uiuploadmark.py:158 MarkSelectDialog.__Load
func __Load():
	self.popupDialog = PopupDialog.new(self)

	var pyScrLoader = ui.UILayoutLoader.new()
	if localeInfo.IsVIETNAM():
		pyScrLoader.LoadScriptFile(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "MarkListWindow.py")
	else:
		pyScrLoader.LoadScriptFile(self, "UIScript/MarkListWindow.py")

	self.markListBox = self.__CreateMarkListBox()
	self.markListBox.SetScrollBar(self.GetChild("ScrollBar"))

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
	self.UpdateRect()

	self.__RefreshFileList()


# uiuploadmark.py:195 MarkSelectDialog.__PopupMessage
func __PopupMessage(msg):
	self.popupDialog.Open(msg)


# uiuploadmark.py:198 MarkSelectDialog.__OnOK
func __OnOK():
	var selItem = self.markListBox.GetSelectedItem()
	if selItem:
		if selItem.canLoad != 1:
			self.__PopupMessage(localeInfo.Get("GUILDMARK_UPLOADER_ERROR_FILE_FORMAT"))
		elif selItem.imgWidth != 16:
			self.__PopupMessage(localeInfo.Get("GUILDMARK_UPLOADER_ERROR_16_WIDTH"))
		elif selItem.imgHeight != 12:
			self.__PopupMessage(localeInfo.Get("GUILDMARK_UPLOADER_ERROR_12_HEIGHT"))
		else:
			if self.selectEvent:
				self.selectEvent.call(selItem.GetText())
			self.Hide()
	else:
		self.__PopupMessage(localeInfo.Get("GUILDMARK_UPLOADER_ERROR_SELECT"))


# uiuploadmark.py:213 MarkSelectDialog.__OnCancel
func __OnCancel():
	self.Hide()


# uiuploadmark.py:216 MarkSelectDialog.__OnRefresh
func __OnRefresh():
	self.__RefreshFileList()


# uiuploadmark.py:219 MarkSelectDialog.__RefreshFileList
func __RefreshFileList():
	self.__ClearFileList()
	self.__AppendFileList("bmp")
	self.__AppendFileList("tga")
	self.__AppendFileList("jpg")


# uiuploadmark.py:225 MarkSelectDialog.__ClearFileList
func __ClearFileList():
	self.markListBox.RemoveAllItems()


# uiuploadmark.py:228 MarkSelectDialog.__AppendFileList
func __AppendFileList(file_filter):
	var fileNameList = app.GetFileList("upload/*." + file_filter)
	for fileName in fileNameList:
		self.__AppendFile(fileName)


# uiuploadmark.py:233 MarkSelectDialog.__AppendFile
func __AppendFile(fileName):
	self.markListBox.AppendItem(MarkItem.new(fileName))
