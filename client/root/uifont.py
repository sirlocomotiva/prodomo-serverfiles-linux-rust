import ui
import localeInfo
import constInfo

fontText = ["Verdana:12", "Tahoma:12", "Cambria:12", "Arial:12", "Georgia:12"]
SLIDER_STEP = 1
SLIDER_RANGE = [9, 18]


class FontDialog(ui.ScriptWindow):
	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.__defaultFont = localeInfo.UI_DEF_FONT
		self.__fontName = localeInfo.UI_DEF_FONT
		self.__lastValue = 0
		self.__event = None
		self.__LoadWindow()

	def __del__(self):
		ui.ScriptWindow.__del__(self)
		self.Destroy()

	def __LoadWindow(self):
		try:
			pyScrLoader = ui.PythonScriptLoader()
			pyScrLoader.LoadScriptFile(self, "uiscript/fontdialog.py")
		except:
			import exception
			exception.Abort("FontDialog.__LoadWindow.LoadObject")

		try:
			self.bar = self.GetChild("bar")
			self.listbox = self.GetChild("listbox")
			self.sliderBar = self.GetChild("sliderbar")
			self.fontSizeValue = self.GetChild("font_size_value")
			self.acceptButton = self.GetChild("accept_button")
			self.cancelButton = self.GetChild("cancel_button")
		except:
			import exception
			exception.Abort("__LoadWindow.__LoadWindow.BindObject")

		self.GetChild("board").SetCloseEvent(ui.__mem_func__(self.__OnClickCancelButton))

		self.listbox.SetEvent(ui.__mem_func__(self.__OnClickListBoxItem))
		self.sliderBar.SetEvent(ui.__mem_func__(self.__OnMoveSliderBar))

		for i, font in enumerate(fontText):
			self.listbox.InsertItem(i, font.split(":")[0])
			textLine = self.listbox.itemList[-1]
			textLine.SetFontName(font)
			textLine.DisableDynamicFont(True)

		self.acceptButton.SetEvent(ui.__mem_func__(self.__OnClickAcceptButton))
		self.cancelButton.SetEvent(ui.__mem_func__(self.__OnClickCancelButton))

		ui.ScriptWindow.SetCenterPosition(self)

	def __RefreshFont(self):
		name = self.__fontName
		size = int(self.__GetSliderPos())

		localeInfo.SetDefaultFont("%s:%d" % (name, size))

	def __OnClickListBoxItem(self, key, textLine):
		self.__fontName = textLine
		self.__event(textLine)
		self.__RefreshFont()

	def __OnMoveSliderBar(self):
		pos = self.__GetSliderPos()

		range_start = pos // SLIDER_STEP
		range_stop = range_start + SLIDER_STEP

		pos = range_start if range_stop - pos >= 0.5 else range_stop
		pos = (float(pos) - float(SLIDER_RANGE[0])) / (float(SLIDER_RANGE[1]) - float(SLIDER_RANGE[0]))

		self.sliderBar.SetSliderPos(pos)
		self.fontSizeValue.SetText(str(int(self.__GetSliderPos())))

		if self.__lastValue != pos:
			self.__RefreshFont()
			self.__lastValue = pos

	def __OnClickAcceptButton(self):
		name = self.__fontName
		size = int(self.__GetSliderPos())

		constInfo.set_reg("font", "%s:%d" % (name, size))
		self.Hide()

	def __OnClickCancelButton(self):
		localeInfo.SetDefaultFont(self.__defaultFont)
		constInfo.set_reg("font", self.__defaultFont)
		self.Hide()

	def __GetSliderPos(self):
		return SLIDER_RANGE[0] + (float(SLIDER_RANGE[1]) - float(SLIDER_RANGE[0])) * self.sliderBar.GetSliderPos()

	def Show(self):
		self.__defaultFont = localeInfo.UI_DEF_FONT
		temp = self.__defaultFont.split(":")
		name = temp[0]

		self.fontSizeValue.SetText(temp[1])

		self.sliderBar.SetSliderPos((float(temp[1]) - float(SLIDER_RANGE[0]))
									/ (float(SLIDER_RANGE[1]) - float(SLIDER_RANGE[0])))

		for i, textLine in enumerate(self.listbox.itemList):
			if textLine.GetText() == name:
				self.listbox.SelectItem(i)

		ui.ScriptWindow.Show(self)
		self.SetTop()

	def SetEvent(self, event):
		self.__event = event

	def Destroy(self):
		self.ClearDictionary()

		self.bar = None
		self.listbox = None
		self.sliderBar = None
		self.acceptButton = None
		self.cancelButton = None

	def OnPressEscapeKey(self):
		self.Hide()
		return True
