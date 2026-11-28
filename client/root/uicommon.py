import ui
import localeInfo
import app
import ime
import uiScriptLocale
import wndMgr
import uiToolTip
if app.ENABLE_PREMIUM_PRIVATE_SHOP:
	import player
	import uiToolTip

class PopupDialog(ui.ScriptWindow):

	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.__LoadDialog()
		self.acceptEvent = lambda *arg: None

	def __del__(self):
		ui.ScriptWindow.__del__(self)

	def __LoadDialog(self):
		try:
			PythonScriptLoader = ui.PythonScriptLoader()
			PythonScriptLoader.LoadScriptFile(self, "UIScript/PopupDialog.py")

			self.board = self.GetChild("board")
			self.message = self.GetChild("message")
			self.accceptButton = self.GetChild("accept")
			self.accceptButton.SetEvent(ui.__mem_func__(self.Close))

		except:
			import exception
			exception.Abort("PopupDialog.LoadDialog.BindObject")

	def Open(self):
		self.SetCenterPosition()
		self.SetTop()
		self.Show()

	def Close(self):
		self.Hide()
		self.acceptEvent()

	def Destroy(self):
		self.Close()
		self.ClearDictionary()

	def SetWidth(self, width):
		height = self.GetHeight()
		self.SetSize(width, height)
		self.board.SetSize(width, height)
		self.SetCenterPosition()
		self.UpdateRect()

	def SetText(self, text):
		self.message.SetText(text)

	def SetAcceptEvent(self, event):
		self.acceptEvent = event

	def SetButtonName(self, name):
		self.accceptButton.SetText(name)

	def OnPressEscapeKey(self):
		self.Close()
		return TRUE

	def OnIMEReturn(self):
		self.Close()
		return TRUE
	if app.ENABLE_EXTEND_INVEN_SYSTEM:
		def GetTextSize(self):
			if self.message:
				return self.message.GetTextSize()			
			return (0,0)		
		def GetLineHeight(self):
			if self.message:
				return self.message.GetLineHeight()			
			return 0			
		def SetLineHeight(self, Height):
			self.message.SetLineHeight(Height)			
		def GetTextLineCount(self):
			return self.message.GetTextLineCount()


class InputDialog(ui.ScriptWindow):

	def __init__(self):
		ui.ScriptWindow.__init__(self)

		self.__CreateDialog()

	def __del__(self):
		ui.ScriptWindow.__del__(self)

	def __CreateDialog(self):

		pyScrLoader = ui.PythonScriptLoader()
		pyScrLoader.LoadScriptFile(self, "uiscript/inputdialog.py")

		getObject = self.GetChild
		self.board = getObject("Board")
		self.acceptButton = getObject("AcceptButton")
		self.cancelButton = getObject("CancelButton")
		self.inputSlot = getObject("InputSlot")
		self.inputValue = getObject("InputValue")

	def Open(self):
		self.inputValue.SetFocus()
		self.SetCenterPosition()
		self.SetTop()
		self.Show()

	def Close(self):
		self.ClearDictionary()
		self.board = None
		self.acceptButton = None
		self.cancelButton = None
		self.inputSlot = None
		self.inputValue = None
		self.Hide()

	def SetTitle(self, name):
		self.board.SetTitleName(name)

	def SetNumberMode(self):
		self.inputValue.SetNumberMode()

	def SetSecretMode(self):
		self.inputValue.SetSecret()

	def SetFocus(self):
		self.inputValue.SetFocus()

	def SetMaxLength(self, length):
		width = length * 6 + 10
		self.SetBoardWidth(max(width + 50, 160))
		self.SetSlotWidth(width)
		self.inputValue.SetMax(length)

	def SetSlotWidth(self, width):
		self.inputSlot.SetSize(width, self.inputSlot.GetHeight())
		self.inputValue.SetSize(width, self.inputValue.GetHeight())
		if self.IsRTL():
			self.inputValue.SetPosition(self.inputValue.GetWidth(), 0)

	def SetBoardWidth(self, width):
		self.SetSize(max(width + 50, 160), self.GetHeight())
		self.board.SetSize(max(width + 50, 160), self.GetHeight())	
		if self.IsRTL():
			self.board.SetPosition(self.board.GetWidth(), 0)
		self.UpdateRect()

	def SetAcceptEvent(self, event):
		self.acceptButton.SetEvent(event)
		self.inputValue.OnIMEReturn = event

	def SetCancelEvent(self, event):
		self.board.SetCloseEvent(event)
		self.cancelButton.SetEvent(event)
		self.inputValue.OnPressEscapeKey = event

	def GetText(self):
		return self.inputValue.GetText()

class InputDialogWithDescription(InputDialog):

	def __init__(self):
		ui.ScriptWindow.__init__(self)

		self.__CreateDialog()

	def __del__(self):
		InputDialog.__del__(self)

	def __CreateDialog(self):

		pyScrLoader = ui.PythonScriptLoader()
		if localeInfo.IsARABIC() :
			pyScrLoader.LoadScriptFile(self, uiScriptLocale.LOCALE_UISCRIPT_PATH + "inputdialogwithdescription.py")
		else:
			pyScrLoader.LoadScriptFile(self, "uiscript/inputdialogwithdescription.py")

		try:
			getObject = self.GetChild
			self.board = getObject("Board")
			self.acceptButton = getObject("AcceptButton")
			self.cancelButton = getObject("CancelButton")
			self.inputSlot = getObject("InputSlot")
			self.inputValue = getObject("InputValue")
			self.description = getObject("Description")

		except:
			import exception
			exception.Abort("InputDialogWithDescription.LoadBoardDialog.BindObject")

	def SetDescription(self, text):
		self.description.SetText(text)

class InputDialogWithDescription2(InputDialog):

	def __init__(self):
		ui.ScriptWindow.__init__(self)

		self.__CreateDialog()

	def __del__(self):
		InputDialog.__del__(self)

	def __CreateDialog(self):

		pyScrLoader = ui.PythonScriptLoader()
		pyScrLoader.LoadScriptFile(self, "uiscript/inputdialogwithdescription2.py")

		try:
			getObject = self.GetChild
			self.board = getObject("Board")
			self.acceptButton = getObject("AcceptButton")
			self.cancelButton = getObject("CancelButton")
			self.inputSlot = getObject("InputSlot")
			self.inputValue = getObject("InputValue")
			self.description1 = getObject("Description1")
			self.description2 = getObject("Description2")

		except:
			import exception
			exception.Abort("InputDialogWithDescription.LoadBoardDialog.BindObject")

	def SetDescription1(self, text):
		self.description1.SetText(text)

	def SetDescription2(self, text):
		self.description2.SetText(text)

class QuestionDialog(ui.ScriptWindow):

	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.__CreateDialog()

	def __del__(self):
		ui.ScriptWindow.__del__(self)

	def __CreateDialog(self):
		pyScrLoader = ui.PythonScriptLoader()
		pyScrLoader.LoadScriptFile(self, "uiscript/questiondialog.py")

		self.board = self.GetChild("board")
		self.textLine = self.GetChild("message")
		self.acceptButton = self.GetChild("accept")
		self.cancelButton = self.GetChild("cancel")

	def Open(self):
		self.SetCenterPosition()
		self.SetTop()
		self.Show()

	def Close(self):
		self.Hide()

	def SetWidth(self, width):
		height = self.GetHeight()
		self.SetSize(width, height)
		self.board.SetSize(width, height)
		self.SetCenterPosition()
		self.UpdateRect()

	def SAFE_SetAcceptEvent(self, event):
		self.acceptButton.SAFE_SetEvent(event)

	def SAFE_SetCancelEvent(self, event):
		self.cancelButton.SAFE_SetEvent(event)

	def SetAcceptEvent(self, event):
		self.acceptButton.SetEvent(event)

	def SetCancelEvent(self, event):
		self.cancelButton.SetEvent(event)

	def SetText(self, text):
		self.textLine.SetText(text)

	def SetAcceptText(self, text):
		self.acceptButton.SetText(text)

	def SetCancelText(self, text):
		self.cancelButton.SetText(text)

	def OnPressEscapeKey(self):
		self.Close()
		return TRUE

	if app.ENABLE_EXTEND_INVEN_SYSTEM:
		def GetTextSize(self):
			if self.textLine:
				return self.textLine.GetTextSize()	
			return (0,0)		
		def GetLineHeight(self):
			if self.textLine:
				return self.textLine.GetLineHeight()			
			return 0			
		def SetLineHeight(self, Height):
			self.textLine.SetLineHeight(Height)		
		def GetTextLineCount(self):
			return self.textLine.GetTextLineCount()

class QuestionDialogItem(ui.ScriptWindow):

	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.__CreateDialog()

	def __del__(self):
		ui.ScriptWindow.__del__(self)

	def __CreateDialog(self):
		pyScrLoader = ui.PythonScriptLoader()
		pyScrLoader.LoadScriptFile(self, "uiscript/questiondialogitem.py")

		self.board = self.GetChild("board")
		self.textLine = self.GetChild("message")
		self.acceptButton = self.GetChild("accept")
		self.destroyButton = self.GetChild("destroy")
		self.cancelButton = self.GetChild("cancel")

	def Open(self):
		self.SetCenterPosition()
		self.SetTop()
		self.Show()

	def Close(self):
		self.Hide()

	def SetWidth(self, width):
		height = self.GetHeight()
		self.SetSize(width, height)
		self.board.SetSize(width, height)
		self.SetCenterPosition()
		self.UpdateRect()

	def SAFE_SetAcceptEvent(self, event):
		self.acceptButton.SAFE_SetEvent(event)

	def SAFE_SetCancelEvent(self, event):
		self.cancelButton.SAFE_SetEvent(event)

	def SetAcceptEvent(self, event):
		self.acceptButton.SetEvent(event)

	def SetDestroyEvent(self, event):
		self.destroyButton.SetEvent(event)

	def SetCancelEvent(self, event):
		self.cancelButton.SetEvent(event)

	def SetText(self, text):
		self.textLine.SetText(text)

	def SetAcceptText(self, text):
		self.acceptButton.SetText(text)

	def SetCancelText(self, text):
		self.cancelButton.SetText(text)

	def OnPressEscapeKey(self):
		self.Close()
		return TRUE

class QuestionDialog2(QuestionDialog):

	def __init__(self):
		QuestionDialog.__init__(self)
		self.__CreateDialog()

	def __del__(self):
		QuestionDialog.__del__(self)

	def __CreateDialog(self):
		pyScrLoader = ui.PythonScriptLoader()
		pyScrLoader.LoadScriptFile(self, "uiscript/questiondialog2.py")

		self.board = self.GetChild("board")
		self.textLine1 = self.GetChild("message1")
		self.textLine2 = self.GetChild("message2")
		self.acceptButton = self.GetChild("accept")
		self.cancelButton = self.GetChild("cancel")

	def SetText1(self, text):
		self.textLine1.SetText(text)

	def SetText2(self, text):
		self.textLine2.SetText(text)

class QuestionDialogWithTimeLimit(QuestionDialog2):

	def __init__(self):
		ui.ScriptWindow.__init__(self)

		self.__CreateDialog()
		self.endTime = 0

	def __del__(self):
		QuestionDialog2.__del__(self)

	def __CreateDialog(self):
		pyScrLoader = ui.PythonScriptLoader()
		pyScrLoader.LoadScriptFile(self, "uiscript/questiondialog2.py")

		self.board = self.GetChild("board")
		self.textLine1 = self.GetChild("message1")
		self.textLine2 = self.GetChild("message2")
		self.acceptButton = self.GetChild("accept")
		self.cancelButton = self.GetChild("cancel")

	def Open(self, msg, timeout):
		self.SetCenterPosition()
		self.SetTop()
		self.Show()

		self.SetText1(msg)
		self.endTime = app.GetTime() + timeout

	def OnUpdate(self):
		leftTime = max(0, self.endTime - app.GetTime())
		self.SetText2(localeInfo.UI_LEFT_TIME % (leftTime))

class MoneyInputDialog(ui.ScriptWindow):

	def __init__(self):
		ui.ScriptWindow.__init__(self)

		self.moneyHeaderText = localeInfo.MONEY_INPUT_DIALOG_SELLPRICE
		self.__CreateDialog()
		self.SetMaxLength(20)

	def __del__(self):
		ui.ScriptWindow.__del__(self)

	def __CreateDialog(self):

		pyScrLoader = ui.PythonScriptLoader()
		pyScrLoader.LoadScriptFile(self, "uiscript/moneyinputdialog.py")

		getObject = self.GetChild
		self.board = self.GetChild("board")
		self.acceptButton = getObject("AcceptButton")
		self.cancelButton = getObject("CancelButton")
		self.inputValue = getObject("InputValue")
		self.inputValue.SetNumberMode()
		self.inputValue.OnIMEUpdate = ui.__mem_func__(self.__OnValueUpdate)
		self.moneyText = getObject("MoneyValue")

	def Open(self):
		self.inputValue.SetText("")
		self.inputValue.SetFocus()
		self.__OnValueUpdate()
		self.SetCenterPosition()
		self.SetTop()
		self.Show()

	def Close(self):
		self.ClearDictionary()
		self.board = None
		self.acceptButton = None
		self.cancelButton = None
		self.inputValue = None
		self.Hide()

	def SetTitle(self, name):
		self.board.SetTitleName(name)

	def SetFocus(self):
		self.inputValue.SetFocus()

	def SetMaxLength(self, length):
		length = min(13, length)
		self.inputValue.SetMax(length)

	def SetMoneyHeaderText(self, text):
		self.moneyHeaderText = text

	def SetAcceptEvent(self, event):
		self.acceptButton.SetEvent(event)
		self.inputValue.OnIMEReturn = event

	def SetCancelEvent(self, event):
		self.board.SetCloseEvent(event)
		self.cancelButton.SetEvent(event)
		self.inputValue.OnPressEscapeKey = event

	def SetValue(self, value):
		value=str(value)
		self.inputValue.SetText(value)
		self.__OnValueUpdate()
		ime.SetCursorPosition(len(value))		


	def GetText(self):
		return self.inputValue.GetText()

	def __OnValueUpdate(self):
		ui.EditLine.OnIMEUpdate(self.inputValue)

		text = self.inputValue.GetText()

		money = 0
		if text and text.isdigit():
			try:
				money = long(text)
			except ValueError:
				money = 9999999999999

		self.moneyText.SetText(self.moneyHeaderText + localeInfo.NumberToMoneyString(money))
        
class OnlinePopup(ui.BorderB):
	def __init__(self):
		ui.BorderB.__init__(self)
		
		self.isActiveSlide = False
		self.isActiveSlideOut = False
		self.endTime = 0
		self.wndWidth = 0

		self.textLine = ui.TextLine()
		self.textLine.SetParent(self)
		self.textLine.SetWindowHorizontalAlignCenter()
		self.textLine.SetWindowVerticalAlignCenter()
		self.textLine.SetHorizontalAlignCenter()
		self.textLine.SetVerticalAlignCenter()
		self.textLine.SetPosition(13, 0)
		self.textLine.Show()
		
		self.onlineImage = ui.ImageBox()
		self.onlineImage.SetParent(self)
		self.onlineImage.SetPosition(8, 8)
		self.onlineImage.LoadImage("d:/ymir work/ui/game/windows/messenger_list_online.sub")
		self.onlineImage.Show()
		
	def __del__(self):
		ui.BorderB.__del__(self)

	def SlideIn(self):
		self.SetTop()
		self.Show()
		
		self.isActiveSlide = True
		self.endTime = app.GetGlobalTimeStamp() + 5

	def Close(self):
		self.Hide()

	def Destroy(self):
		self.Close()

	def SetUserName(self, name):
		self.textLine.SetText("Player %s is online" % str(name))
		
		self.wndWidth = self.textLine.GetTextSize()[0] + 40
		self.SetSize(self.wndWidth, 25)
		self.SetPosition(-self.wndWidth, wndMgr.GetScreenHeight() - 200)
		
	def OnUpdate(self):
		if self.isActiveSlide and self.isActiveSlide == True:
			x, y = self.GetLocalPosition()
			if x < 0:
				self.SetPosition(x + 4, y)
				
		if self.endTime - app.GetGlobalTimeStamp() <= 0 and self.isActiveSlideOut == False and self.isActiveSlide == True:
			self.isActiveSlide = False
			self.isActiveSlideOut = True
				
		if self.isActiveSlideOut and self.isActiveSlideOut == True:
			x, y = self.GetLocalPosition()
			if x > -(self.wndWidth):
				self.SetPosition(x - 4, y)
				
			if x <= -(self.wndWidth):
				self.isActiveSlideOut = False
				self.Close()

class InputPinCodeDialog(ui.ScriptWindow):
	PIN_CODE_TOOLTIP = [
		localeInfo.PIN_CODE_TOOLTIP_LINE1,
		localeInfo.PIN_CODE_TOOLTIP_LINE2,
		localeInfo.PIN_CODE_TOOLTIP_LINE3,
		localeInfo.PIN_CODE_TOOLTIP_LINE4,
		localeInfo.PIN_CODE_TOOLTIP_LINE5
	]

	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.__CreateDialog()

	def __del__(self):
		ui.ScriptWindow.__del__(self)

	def __CreateDialog(self):
		pyScrLoader = ui.PythonScriptLoader()
		pyScrLoader.LoadScriptFile(self, "UIScript/InputPinCodeDialog.py")

		getObject = self.GetChild
		self.board = getObject("Board")
		self.pinCodeSlot = getObject("PinCodeSlot")
		self.pinCodeValue = getObject("PinCodeValue")
		self.acceptButton = getObject("AcceptButton")
		self.savePinButton = getObject("SavePinButton")
		self.cancelButton = getObject("CancelButton")
		self.toolTipButton = getObject("ToolTipButton")
		self.toolTip = self.CreateToolTip(localeInfo.INPUT_PIN_CODE_DIALOG_TITLE, self.PIN_CODE_TOOLTIP)
		self.toolTip.SetTop()
		self.toolTipButton.SetToolTipWindow(self.toolTip)

	def CreateToolTip(self, title, descList):
		toolTip = uiToolTip.ToolTip()
		toolTip.SetTitle(title)
		toolTip.AppendSpace(7)

		for desc in descList:
			toolTip.AutoAppendTextLine(desc)

		toolTip.AlignHorizonalCenter()
		toolTip.SetTop()
		return toolTip

	def Open(self):
		self.pinCodeValue.SetFocus()
		self.SetCenterPosition()
		self.SetTop()
		self.Show()

	def Close(self):
		self.ClearDictionary()
		self.board = None
		self.toolTipButton = None
		self.toolTip = None
		self.acceptButton = None
		self.savePinButton = None
		self.cancelButton = None
		self.pinCodeSlot = None
		self.pinCodeValue = None
		self.Hide()

	def SetTitle(self, name):
		self.board.SetTitleName(name)

	def SetNumberMode(self):
		self.pinCodeValue.SetNumberMode()

	def SetUseCodePage(self, bUse = True):
		self.pinCodeValue.SetUseCodePage(bUse)

	def SetSecretMode(self):
		self.pinCodeValue.SetSecret()

	def SetFocus(self):
		self.pinCodeValue.SetFocus()

	def SetAcceptEvent(self, event):
		self.acceptButton.SetEvent(event)
		self.pinCodeValue.OnIMEReturn = event

	def SetSavePinEvent(self, event):
		self.savePinButton.SetEvent(event)

	def SetCancelEvent(self, event):
		self.board.SetCloseEvent(event)
		self.cancelButton.SetEvent(event)
		self.pinCodeValue.OnPressEscapeKey = event

	def GetText(self):
		return self.pinCodeValue.GetText()

class InputNewPinCodeDialog(ui.ScriptWindow):
	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.__CreateDialog()

	def __del__(self):
		ui.ScriptWindow.__del__(self)

	def __CreateDialog(self):
		pyScrLoader = ui.PythonScriptLoader()
		pyScrLoader.LoadScriptFile(self, "UIScript/InputNewPinCodeDialog.py")

		getObject = self.GetChild
		self.board = getObject("Board")
		self.acceptButton = getObject("AcceptButton")
		self.cancelButton = getObject("CancelButton")
		self.pinCodeSlot = getObject("PinCodeSlot")
		self.pinCodeSlotCheck = getObject("PinCodeSlotCheck")
		self.pinCodeValue = getObject("PinCodeValue")
		self.pinCodeValueCheck = getObject("PinCodeValueCheck")

		self.pinCodeValue.SetTabEvent(lambda arg = 1: self.OnNextFocus(arg))
		self.pinCodeValueCheck.SetTabEvent(lambda arg = 2: self.OnNextFocus(arg))

	def OnNextFocus(self, arg):
		if 1 == arg:
			self.pinCodeValue.KillFocus()
			self.pinCodeValueCheck.SetFocus()
		elif 2 == arg:
			self.pinCodeValueCheck.KillFocus()
			self.pinCodeValue.SetFocus()

	def Open(self):
		self.pinCodeValue.SetFocus()
		self.SetCenterPosition()
		self.SetTop()
		self.Show()

	def Destroy(self):
		self.Close()

	def Close(self):
		self.ClearDictionary()
		self.board = None
		self.acceptButton = None
		self.cancelButton = None
		self.pinCodeSlot = None
		self.pinCodeSlotCheck = None
		self.pinCodeValue = None
		self.pinCodeValueCheck = None
		self.Hide()

	def SetTitle(self, name):
		self.board.SetTitleName(name)

	def SetNumberMode(self):
		self.pinCodeValue.SetNumberMode()
		self.pinCodeValueCheck.SetNumberMode()

	def SetUseCodePage(self, bUse = True):
		self.pinCodeValue.SetUseCodePage(bUse)
		self.pinCodeValueCheck.SetUseCodePage(bUse)

	def SetSecretMode(self):
		self.pinCodeValue.SetSecret()
		self.pinCodeValueCheck.SetSecret()

	def SetFocus(self):
		self.pinCodeValue.SetFocus()

	def SetAcceptEvent(self, event):
		self.acceptButton.SetEvent(event)
		self.pinCodeValueCheck.OnIMEReturn = event

	def SetCancelEvent(self, event):
		self.board.SetCloseEvent(event)
		self.cancelButton.SetEvent(event)
		self.pinCodeValue.OnPressEscapeKey = event
		self.pinCodeValueCheck.OnPressEscapeKey = event

	def GetText(self):
		return self.pinCodeValue.GetText()

	def GetTextCheck(self):
		return self.pinCodeValueCheck.GetText()
	
if app.ENABLE_PREMIUM_PRIVATE_SHOP:
	class PrivateShopPriceInputDialog(ui.ScriptWindow):

		def __init__(self):
			ui.ScriptWindow.__init__(self)
			self.toolTip = None
			self.cancelEvent = None
			self.itemVnum = -1
			self.itemCount = 1
			self.inputMarketPrice = False
			self.marketGoldValue = 0
			self.marketChequeValue = 0
			self.__CreateDialog()

		def __del__(self):
			ui.ScriptWindow.__del__(self)

		def __CreateDialog(self):

			pyScrLoader = ui.PythonScriptLoader()
			pyScrLoader.LoadScriptFile(self, "uiscript/privateshoppriceinputdialog.py")

			self.board = self.GetChild("board")
			self.acceptButton = self.GetChild("AcceptButton")
			self.cancelButton = self.GetChild("CancelButton")
			self.inputValue = self.GetChild("InputValue")
			self.inputMoneyText = self.GetChild("InputMoneyText")
			self.marketMoneyText = self.GetChild("MarketMoneyValue")
			self.priceHintButton = self.GetChild("PriceHintButton")
			self.marketPriceButton = self.GetChild("MarketPriceButton")

			self.inputValue.OnIMEUpdate = ui.__mem_func__(self.__OnValueUpdate)

			self.priceHintButton.SetShowToolTipEvent(ui.__mem_func__(self.__OnOverInButton), "PRICE_HINT")
			self.priceHintButton.SetHideToolTipEvent(ui.__mem_func__(self.__OnOverOutButton))

			self.marketPriceButton.SetEvent(ui.__mem_func__(self.__OnClickMarketPriceButton))
			self.marketPriceButton.SetShowToolTipEvent(ui.__mem_func__(self.__OnOverInButton), "AUTO_MARKET_PRICE_INPUT")
			self.marketPriceButton.SetHideToolTipEvent(ui.__mem_func__(self.__OnOverOutButton))
			
			if app.ENABLE_PRIVATE_SHOP_CHEQUE:
				self.inputChequeText = self.GetChild("InputChequeText")
				self.marketChequeText = self.GetChild("MarketChequeValue")
				self.inputChequeValue = self.GetChild("InputValue_Cheque")

				self.inputChequeValue.OnIMEUpdate = ui.__mem_func__(self.__OnValueUpdate)
				self.inputChequeValue.OnMouseLeftButtonDown = ui.__mem_func__(self.__ClickChequeEditLine)
				self.inputChequeValue.SetTabEvent(self.inputValue.SetFocus)
				self.inputValue.OnMouseLeftButtonDown = ui.__mem_func__(self.__ClickValueEditLine)
				self.inputValue.SetTabEvent(self.inputChequeValue.SetFocus)

			self.toolTip = uiToolTip.ToolTip()
			self.toolTip.HideToolTip()

		def Open(self):
			self.inputValue.SetFocus()
			self.__OnValueUpdate()
			self.SetCenterPosition()
			self.SetTop()
			self.Show()

		def Clear(self):
			self.itemVnum = -1
			self.itemCount = 1
			self.marketGoldValue = 0
			self.marketChequeValue = 0

			self.inputValue.SetText("")
			if app.ENABLE_PRIVATE_SHOP_CHEQUE:
				self.inputChequeValue.SetText("")

		def Close(self):
			self.Clear()
			self.cancelEvent()
			self.Hide()

		def SetItemVnum(self, vnum):
			self.itemVnum = vnum

		def GetItemVnum(self):
			return self.itemVnum
			
		def SetItemCount(self, count):
			self.itemCount = count

		def GetItemCount(self):
			return self.itemCount

		def SetTitle(self, name):
			self.board.SetTitleName(name)

		def SetFocus(self):
			self.inputValue.SetFocus()

		def KillFocus(self):
			if self.inputValue.IsFocus():
				self.inputValue.KillFocus()
			
			elif app.ENABLE_PRIVATE_SHOP_CHEQUE and self.inputChequeValue.IsFocus():
				self.inputChequeValue.KillFocus()

		def SetAcceptEvent(self, event):
			self.acceptButton.SetEvent(event)
			self.inputValue.SetReturnEvent(event)

			if app.ENABLE_PRIVATE_SHOP_CHEQUE:
				self.inputChequeValue.SetReturnEvent(event)

		def SetCancelEvent(self, event):
			self.cancelEvent = event

			self.board.SetCloseEvent(self.Close)
			self.cancelButton.SetEvent(self.Close)
			self.inputValue.SetEscapeEvent(self.Close)

			if app.ENABLE_PRIVATE_SHOP_CHEQUE:
				self.inputChequeValue.SetEscapeEvent(self.Close)

		def SetValue(self, value):
			value=str(value)
			self.inputValue.SetText(value)
			self.__OnValueUpdate()
			ime.SetCursorPosition(len(value)+1)		

		def GetText(self):
			if len(self.inputValue.GetText()) <= 0:
				return "0"

			return self.inputValue.GetText()
			
		def SetMarketValue(self, gold, cheque):
			self.marketGoldValue = gold * self.itemCount
			self.marketChequeValue = cheque * self.itemCount

			if gold:
				self.marketMoneyText.SetText(localeInfo.NumberToMoneyString(gold))
				
				if self.inputMarketPrice:
					self.InputMarketPrice()
			else:
				self.marketMoneyText.SetText(localeInfo.PREMIUM_PRIVATE_SHOP_MARKET_PRICE_NOT_AVAILABLE)
				
			if app.ENABLE_PRIVATE_SHOP_CHEQUE:
				if not gold and not cheque:
					self.marketChequeText.Hide()
				else:
					self.marketChequeText.SetText(localeInfo.NumberToMoneyStringNoUnit(cheque) + " " + localeInfo.CHEQUE_SYSTEM_UNIT_WON)
					self.marketChequeText.Show()

					if self.inputMarketPrice:
						self.InputMarketPrice()

		if app.ENABLE_PRIVATE_SHOP_CHEQUE:
			def SetCheque(self, cheque):
				cheque=str(cheque)
				self.inputChequeValue.SetText(cheque)
				self.__OnValueUpdate()
				ime.SetCursorPosition(len(cheque)+1)
			
			def __ClickChequeEditLine(self) :
				self.inputChequeValue.SetFocus()
				if len(self.inputChequeValue.GetText()) <= 0:
					self.inputChequeValue.SetText("")

			def __ClickValueEditLine(self) :
				self.inputValue.SetFocus()
				if len(self.inputValue.GetText()) <= 0:
					self.inputValue.SetText("")
							
			def GetCheque(self):
				if len(self.inputChequeValue.GetText()) <= 0:
					return "0"

				return self.inputChequeValue.GetText()
				
			def __OnValueUpdate(self):
				if self.inputValue.IsFocus() :
					ui.EditLine.OnIMEUpdate(self.inputValue)

					money = self.inputValue.GetText()
					if len(money) <= 0:
						money = "0"
					else:
						k_pos = money.find('K')
						if k_pos >= 0:
							money = money[:k_pos] + '000' * money.count('K')

					self.inputMoneyText.SetText(localeInfo.NumberToMoneyString(int(money)))

				elif self.inputChequeValue.IsFocus() :
					ui.EditLine.OnIMEUpdate(self.inputChequeValue)

					cheque = self.inputChequeValue.GetText()
					if len(cheque) <= 0:
						cheque = "0"

					self.inputChequeText.SetText(localeInfo.NumberToMoneyStringNoUnit(int(cheque)) + " " + localeInfo.CHEQUE_SYSTEM_UNIT_WON)
				else:
					pass
	
		else:
			def __OnValueUpdate(self):
				ui.EditLine.OnIMEUpdate(self.inputValue)

		def __OnClickMarketPriceButton(self):
			if self.inputMarketPrice:
				self.inputMarketPrice = False

				self.marketPriceButton.SetUpVisual("d:/ymir work/ui/game/premium_private_shop/mini_empty_button_default.sub")
				self.marketPriceButton.SetOverVisual("d:/ymir work/ui/game/premium_private_shop/mini_empty_button_over.sub")
				self.marketPriceButton.SetDownVisual("d:/ymir work/ui/game/premium_private_shop/mini_empty_button_down.sub")
			else:
				self.inputMarketPrice = True

				self.marketPriceButton.SetUpVisual("d:/ymir work/ui/game/premium_private_shop/mini_accept_button_default.sub")
				self.marketPriceButton.SetOverVisual("d:/ymir work/ui/game/premium_private_shop/mini_accept_button_over.sub")
				self.marketPriceButton.SetDownVisual("d:/ymir work/ui/game/premium_private_shop/mini_accept_button_down.sub")

				self.InputMarketPrice()

		def InputMarketPrice(self):
			if self.marketGoldValue > 0:
				self.SetValue(str(self.marketGoldValue))

			if app.ENABLE_PRIVATE_SHOP_CHEQUE:
				if self.marketChequeValue > 0:
					self.SetCheque(str(self.marketChequeValue))

		def __OnOverInButton(self, button):
			self.toolTip.ClearToolTip()

			if button == "PRICE_HINT":
				self.toolTip.SetThinBoardSize(len(localeInfo.PREMIUM_PRIVATE_SHOP_MARKET_PRICE_HINT_MSG) * 4 + 50, 10)
				self.toolTip.AppendTextLine(localeInfo.PREMIUM_PRIVATE_SHOP_MARKET_PRICE_HINT_MSG, self.toolTip.SPECIAL_TITLE_COLOR)

			elif button == "AUTO_MARKET_PRICE_INPUT":
				self.toolTip.SetThinBoardSize(len(localeInfo.PREMIUM_PRIVATE_SHOP_AUTO_MARKET_PRICE_INPUT_TOOLTIP) * 4 + 50, 10)
				self.toolTip.AppendTextLine(localeInfo.PREMIUM_PRIVATE_SHOP_AUTO_MARKET_PRICE_INPUT_TOOLTIP, self.toolTip.SPECIAL_TITLE_COLOR)

			self.toolTip.ShowToolTip()
				
			
		def __OnOverOutButton(self):
			if 0 != self.toolTip:
				self.toolTip.HideToolTip()

		def OnPressEscapeKey(self):
			self.Close()
			return True

