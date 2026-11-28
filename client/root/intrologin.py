import app, ime, ui, net, time, snd, systemSetting, localeInfo, musicInfo, uiCommon, ServerStateChecker, constInfo, wndMgr
import webbrowser
from _weakref import proxy

CONNECTION_DATA = {
	"ip": "188.212.103.4",
	"auth" : 30001,
	"guildmark" : 30003,
	"name" : "LoT2",
	"channels" : (30003, 30007, 30011, 30015),
	"max_saved_account" : 8,
	"max_show_account" : 4,
	"max_account_pages" : 2,
	"register_url" : "https://prodomo.to/register"
}

def GetIP():
	return CONNECTION_DATA["ip"]

def GetAuthPort():
	return CONNECTION_DATA["auth"]

def GetGuildMarkPort():
	return CONNECTION_DATA["guildmark"]
	
def GetServerName():
	return CONNECTION_DATA["name"]

def GetPortByChannel(index):
	return CONNECTION_DATA["channels"][index]
	
def GetChannelsLength():
	return len(CONNECTION_DATA["channels"])

def GetMaxAccounts():
	return CONNECTION_DATA.get("max_saved_account")

def GetMaxShowAccounts():
	return CONNECTION_DATA.get("max_show_account")

def GetMaxAccountPages():
	return CONNECTION_DATA.get("max_account_pages")

def GetCreateAccountUrl():
	return CONNECTION_DATA.get("register_url")

LOGIN_PATH_PRODOMO = "d:/ymir work/ui/login/"

class LangDropDown(ui.Window):
	class State:
		EXPANDED = 0
		COLLAPSED = 1
		
	def __init__(self):
		ui.Window.__init__(self)
		self.__dropItem = []
		self.__state = self.State.COLLAPSED
		self.event = None
		self.__LoadWindow()
		
	def __del__(self):
		ui.Window.__del__(self)
		
	def __LoadWindow(self):
		self.slot = ui.BoxedBoard()
		self.slot.SetParent(self)
		self.slot.SetSize(105, 26)
		self.slot.Show()

		self.text = ui.TextLine()
		self.text.SetParent(self.slot)
		self.text.SetFontName(localeInfo.UI_DEF_FONT_LARGE)
		self.text.SetPosition(24, 0)
		self.text.SetVerticalAlignCenter()
		self.text.SetWindowVerticalAlignCenter()
		self.text.SetText("curr")
		self.text.SetOutline()
		self.text.Show()
		
		self.langFlag = ui.ImageBox()
		self.langFlag.SetParent(self.slot)
		self.langFlag.SetPosition(3, 9)
		self.langFlag.Show()
		
		self.leftButtonImg = ui.ImageBox()
		self.leftButtonImg.SetParent(self.slot)
		self.leftButtonImg.LoadImage("icon/emoji/key_lclick.tga")
		self.leftButtonImg.SetPosition(20, 5)
		self.leftButtonImg.SetWindowHorizontalAlignRight()
		self.leftButtonImg.Show()
		
		self.badgeText = ui.TextLine()
		self.badgeText.SetParent(self.slot)
		self.badgeText.SetFontName(localeInfo.UI_DEF_FONT_LARGE)
		self.badgeText.SetPosition(-58, 5)
		self.badgeText.SetOutline()
		self.badgeText.SetText("Language: ")
		self.badgeText.Show()
		
		self.OnMouseLeftButtonDown = self.ChangeState
		self.slot.OnMouseLeftButtonDown = self.ChangeState
		self.text.OnMouseLeftButtonDown = self.ChangeState

		lang_name = {
			"hu" : "Hungary",
			"pl" : "Polonia",
			"cz" : "Cehia",
			"de" : "Germania",
			"ro" : "Romania",
			"tr" : "Turkey",
			"es" : "Spania",
			"en" : "England",
			"pt" : "Portugal",
			"it" : "Italy",
		}
		
		langKeys = list(lang_name.keys())
		
		for i in xrange(len(localeInfo.lang_tab)):
			lang = localeInfo.lang_tab[i]
			slot = ui.BoxedBoard()
			slot.SetParent(self)
			slot.SetSize(105, 26)
			slot.Hide()

			text = ui.TextLine()
			text.SetParent(slot)
			text.SetFontName(localeInfo.UI_DEF_FONT_LARGE)
			text.SetPosition(24, 0)
			text.SetVerticalAlignCenter()
			text.SetWindowVerticalAlignCenter()
			text.SetText(lang_name[lang])
			text.SetOutline()
			text.Hide()
			
			langFlag = ui.ImageBox()
			langFlag.SetParent(slot)
			langFlag.SetPosition(3, 9)
			langFlag.LoadImage("d:/ymir work/ui/game/flag/%s.tga" % str(lang))
			langFlag.Hide()
		
			slot.OnMouseLeftButtonDown = lambda arg=i: self.__OnClickSlot(arg)
			text.OnMouseLeftButtonDown = lambda arg=i: self.__OnClickSlot(arg)

			self.__dropItem.append([slot, text, langFlag])
		self.text.SetText(lang_name[app.GetLoca()])
		self.langFlag.LoadImage("d:/ymir work/ui/game/flag/%s.tga" % str(app.GetLoca()))
		self.ChangeState(onLoad=True)

	def ChangeState(self, onLoad=False):
		if self.__state == self.State.EXPANDED or onLoad:
			for item in self.__dropItem:
				item[0].Hide()
				item[1].Hide()
				item[2].Hide()
			self.SetSize(self.slot.GetWidth(), self.slot.GetHeight())
			self.__state = self.State.COLLAPSED
		elif self.__state == self.State.COLLAPSED:
			height = self.slot.GetHeight()
			for item in self.__dropItem:
				item[0].Show()
				item[0].SetPosition(0, height)
				item[1].Show()
				item[2].Show()
				height += item[0].GetHeight()
			self.SetSize(self.slot.GetWidth(), height)
			self.__state = self.State.EXPANDED

	def SetEvent(self, event):
		self.event = event

	def __OnClickSlot(self, index):
		if self.event:
			self.event(index)

	def Close(self):
		self.text.SetText = ""
		self.badgeText.SetText = ""
		ui.Window.Hide(self)
		self.slot.Hide()
		self.text.Hide()
		self.badgeText.Hide()
		for item in self.__dropItem:
			item[0].Hide()
			item[1].Hide()

import _winreg
REGISTRY_PATH = r"SOFTWARE\ProdomoV5"
def AddRegistryKey(name, value):
	try:
		_winreg.CreateKey(_winreg.HKEY_CURRENT_USER, REGISTRY_PATH)
		registry_key = _winreg.OpenKey(_winreg.HKEY_CURRENT_USER, REGISTRY_PATH, 0, _winreg.KEY_WRITE)
		_winreg.SetValueEx(registry_key, name, 0, _winreg.REG_SZ, value)
		_winreg.CloseKey(registry_key)
		return True
	except WindowsError:
		return False

def GetRegistryKey(name, default=None):
	try:
		registry_key = _winreg.OpenKey(_winreg.HKEY_CURRENT_USER, REGISTRY_PATH, 0, _winreg.KEY_READ)
		value, regtype = _winreg.QueryValueEx(registry_key, name)
		_winreg.CloseKey(registry_key)
		return str(value)
	except WindowsError:
		return default
		
class LoginWindow(ui.ScriptWindow):
	def __init__(self, stream):
		super(LoginWindow, self).__init__()
		net.SetPhaseWindow(net.PHASE_WINDOW_LOGIN, self)
		net.SetAccountConnectorHandler(self)
		self.ChannelButtons = list()
		self.SelectedChannel = 0
		self.ActualPage = 0
		self.Accounts = { "loadButton" : [], "deleteButton" : [], "name" : [] }
		self.stream = proxy(stream)

	def __del__(self):
		super(LoginWindow, self).__del__()
		net.ClearPhaseWindow(net.PHASE_WINDOW_LOGIN, self)
		net.SetAccountConnectorHandler(0)
	
	def Open(self):
		self.__LoadScript()
		self.__CreateServerStateChecker()
		self.__GenerateErrorMsg()
		
		if len(musicInfo.loginMusic) != 0:
			snd.SetMusicVolume(systemSetting.GetMusicVolume())
			snd.FadeInMusic("BGM/" + musicInfo.loginMusic)

		snd.SetSoundVolume(systemSetting.GetSoundVolume())
		
		ime.AddExceptKey(91)
		ime.AddExceptKey(93)
		
		self.Show()
		app.ShowCursor()
		
	def Close(self):
		ServerStateChecker.Initialize(self)
		if len(musicInfo.loginMusic) != 0 and len(musicInfo.selectMusic) != 0:
			snd.FadeOutMusic("BGM/" + musicInfo.loginMusic)
			
		if self.stream.popupWindow:
			self.stream.popupWindow.Close()
		
		if self.langDropDown:
			self.langDropDown.Close()
			
		self.ChannelButtons = list()
		self.SelectedChannel = 0
		self.Accounts = {}
		
		self.ClearDictionary()
		
		self.Hide()
		app.HideCursor()
		ime.ClearExceptKey()
	
	def OnPressExitKey(self):
		self.stream.SetPhaseWindow(0)
		return True
	
	def OnHandShake(self):
		snd.PlaySound("sound/ui/loginok.wav")
		self.PopupDisplayMessage(localeInfo.LOGIN_CONNECT_SUCCESS)
		constInfo.ACCOUNT_NAME = str(self.LoginInput.GetText())

	def OnLoginStart(self):
		self.PopupDisplayMessage(localeInfo.LOGIN_PROCESSING)
	
	def OnConnectFailure(self):
		snd.PlaySound("sound/ui/loginfail.wav")
		self.PopupNotifyMessage(localeInfo.LOGIN_CONNECT_FAILURE, lambda *args: None)
	
	def OnLoginFailure(self, error):
		try:
			loginFailureMsg = self.loginFailureMsgDict[error]
		except KeyError:
			loginFailureMsg = localeInfo.LOGIN_FAILURE_UNKNOWN + error

		loginFailureFunc = self.loginFailureFuncDict.get(error, lambda *args: None)
		self.PopupNotifyMessage(loginFailureMsg, loginFailureFunc)
		snd.PlaySound("sound/ui/loginfail.wav")
	
	def __LoadScript(self):
		pyScrLoader = ui.PythonScriptLoader()
		pyScrLoader.LoadScriptFile(self, "uiscript/LoginWindow.py")
		self.Background = self.GetChild("Background")
		self.LoginButton = self.GetChild("LoginButton")
		self.LoginButton.SetEvent(ui.__mem_func__(self.__OnLogin))
		
		self.LoginInput = self.GetChild("LoginEditline")
		self.PasswordInput = self.GetChild("PasswordEditline")
		
		self.LoginInput.SetReturnEvent(ui.__mem_func__(self.PasswordInput.SetFocus))
		self.LoginInput.SetTabEvent(ui.__mem_func__(self.PasswordInput.SetFocus))
		
		self.PasswordInput.SetReturnEvent(ui.__mem_func__(self.__OnLogin))
		self.PasswordInput.SetTabEvent(ui.__mem_func__(self.LoginInput.SetFocus))
		
		self.ExitButton = self.GetChild("ExitButton")
		self.ExitButton.SetEvent(ui.__mem_func__(self.__Exit))
		
		self.NextPage = self.GetChild("NextButton")
		self.PrevPage = self.GetChild("PrevButton")
		self.ActualPageText = self.GetChild("ActualPage")
		
		self.NextPage.SetEvent(ui.__mem_func__(self.__NextAccounts))
		self.PrevPage.SetEvent(ui.__mem_func__(self.__PrevAccounts))
		
		self.ActualChannel = self.GetChild("ActualChannel")
		
		self.CreateButton = self.GetChild("CreateButton")
		self.CreateButton.SetEvent(ui.__mem_func__(self.__RedirectWebsite))
		
		for i in xrange(GetChannelsLength()):
			btn = self.GetChild("Channel{}".format(i+1))
			btn.SetEvent(ui.__mem_func__(self.__SetChannelData), i)
			self.ChannelButtons.append(btn)
		
		for i in xrange(GetMaxAccounts()):
			loadButton = self.GetChild("SaveButton{}".format(i+1))
			deleteButton = self.GetChild("DeleteButton{}".format(i+1))
			name = self.GetChild("SavedAccount{}".format(i+1))
			
			loadButton.SetEvent(ui.__mem_func__(self.__LoadAccount), i)
			deleteButton.SetEvent(ui.__mem_func__(self.__DeleteAccount), i)
			
			self.Accounts["loadButton"].append(loadButton)
			self.Accounts["deleteButton"].append(deleteButton)
			self.Accounts["name"].append(name)
		
		if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
			self.langDropDown = LangDropDown()
			self.langDropDown.SetParent(self)
			self.langDropDown.SetEvent(self.__SetLanguage)
			self.langDropDown.SetPosition(wndMgr.GetScreenWidth() - 96 - 10, 40)
			self.langDropDown.Show()
				
		self.__SetChannelData(0)
		self.__GenerateAccounts()
		self.LoginInput.SetFocus()
	
	if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
		def __SetLanguage(self, index):
			arg = localeInfo.lang_tab[index]
			app.SetLang(arg)
			app.SetCP(int(localeInfo.lang_code_tab[arg]))

			with open("locale.cfg", "w") as f:
				if arg == "ro":
					f.write("10022 {codepage} {locale}".format(codepage=localeInfo.lang_code_tab[arg], locale=arg))
				elif arg == "cz":
					f.write("10019 {codepage} {locale}".format(codepage=localeInfo.lang_code_tab[arg], locale=arg))
				elif arg == "gr":
					f.write("0 {codepage} {locale}".format(codepage=localeInfo.lang_code_tab[arg], locale=arg))
				elif arg == "pt":
					f.write("10010 {codepage} {locale}".format(codepage=localeInfo.lang_code_tab[arg], locale=arg))
				elif arg == "fr":
					f.write("10000 {codepage} {locale}".format(codepage=localeInfo.lang_code_tab[arg], locale=arg))
				else:
					f.write("10012 {codepage} {locale}".format(codepage=localeInfo.lang_code_tab[arg], locale=arg))
			import dbg, sys, os
			#app.ShellExecute("Metin2Client.exe")
			app.Exit()
			
	def __RedirectWebsite(self):
		webbrowser.open(GetCreateAccountUrl())
		
	def __NextAccounts(self):
		self.ActualPage = 1
		self.__RefreshAccounts()
		
	def __PrevAccounts(self):
		self.ActualPage = 0
		self.__RefreshAccounts()
		
	def __RefreshAccounts(self):
		for i in xrange(GetMaxAccounts()):
			self.Accounts["loadButton"][i].Hide()
			self.Accounts["deleteButton"][i].Hide()
			self.Accounts["name"][i].Hide()
			
			# Ale kurwa hardcoding xd
			if self.ActualPage == 0:
				if i < GetMaxShowAccounts():
					self.Accounts["loadButton"][i].Show()
					self.Accounts["deleteButton"][i].Show()
					self.Accounts["name"][i].Show()
			
			if self.ActualPage == 1:
				if i >= GetMaxShowAccounts():
					self.Accounts["loadButton"][i].Show()
					self.Accounts["deleteButton"][i].Show()
					self.Accounts["name"][i].Show()
					
		self.ActualPageText.SetText(localeInfo.INTRO_LOGIN_PAGE.format(self.ActualPage+1, GetMaxAccountPages()))
	
	def __CanSave(self):
		myLogin = self.LoginInput.GetText()
		myPwd = self.PasswordInput.GetText()
		if len(myLogin) == 0 or len(myPwd) == 0:
			return False
		
		return True
	
	def __GenerateAccounts(self):
		for i in xrange(GetMaxAccounts()):
			retValue = GetRegistryKey("account_{}_login".format(i), "")
			if retValue == "":
				retValue = "Empty"
				self.Accounts["loadButton"][i].SetUpVisual(LOGIN_PATH_PRODOMO+"save_button_real_01.tga")
				self.Accounts["loadButton"][i].SetOverVisual(LOGIN_PATH_PRODOMO+"save_button_real_02.tga")
				self.Accounts["loadButton"][i].SetDownVisual(LOGIN_PATH_PRODOMO+"save_button_real_01.tga")
				self.Accounts["name"][i].SetText(localeInfo.INTRO_LOGIN_EMPTY_ACCOUNT.format(i+1))
				continue
				
			self.Accounts["loadButton"][i].SetUpVisual(LOGIN_PATH_PRODOMO+"save_button01.tga")
			self.Accounts["loadButton"][i].SetOverVisual(LOGIN_PATH_PRODOMO+"save_button02.tga")
			self.Accounts["loadButton"][i].SetDownVisual(LOGIN_PATH_PRODOMO+"save_button01.tga")
			self.Accounts["name"][i].SetText(localeInfo.INTRO_LOGIN_FILLED_ACCOUNT.format(i+1, retValue))
			
		self.__RefreshAccounts()
			
	def __LoadAccount(self, index):
		if GetRegistryKey("account_{}_login".format(index), "") == "":
			if self.__CanSave():
				AddRegistryKey("account_{}_login".format(index), self.LoginInput.GetText())
				AddRegistryKey("account_{}_password".format(index), self.PasswordInput.GetText())
				self.PopupNotifyMessage(localeInfo.INTRO_LOGIN_ACCOUNT_SAVED)
				self.__GenerateAccounts()
			else:
				self.PopupNotifyMessage(localeInfo.INTRO_LOGIN_ACCOUNT_CANNOT_BE_SAVED)
				
			return

		self.LoginInput.SetText(GetRegistryKey("account_{}_login".format(index), ""))
		self.PasswordInput.SetText(GetRegistryKey("account_{}_password".format(index), ""))
		
		self.__OnLogin()
		
	def __DeleteAccount(self, index):
		if GetRegistryKey("account_{}_login".format(index), "") == "":
			self.PopupNotifyMessage(localeInfo.INTRO_LOGIN_CANNOT_DELETE_EMPTY)
			return False
			
		AddRegistryKey("account_{}_login".format(index), "")
		AddRegistryKey("account_{}_password".format(index), "")
		self.PopupNotifyMessage(localeInfo.INTRO_LOGIN_DELETED_SUCESSFULLY)
		self.__GenerateAccounts()
		
	def __SetChannelData(self, index):
		self.ChannelButtons[self.SelectedChannel].SetUp()
		self.SelectedChannel = index
		self.ChannelButtons[self.SelectedChannel].Down()
		
		self.ActualChannel.SetText(localeInfo.INTRO_LOGIN_ACTUAL_CHANNEL.format(self.SelectedChannel+1))
		self.stream.SetConnectInfo(GetIP(), GetPortByChannel(index), GetIP(), GetAuthPort())
		net.SetMarkServer(GetIP(), GetGuildMarkPort())
		app.SetGuildMarkPath("10.tga")
		app.SetGuildSymbolPath("10")
		net.SetServerInfo(GetServerName()+" - CH{}".format(index+1))
		
	def __Connect(self, id, pwd):

		import uiSystemOption
		localeName = app.GetLoca()
		for i, k in uiSystemOption.LOCALE_LANG_DICT.items():
			if localeName in uiSystemOption.LOCALE_LANG_DICT[i]["locale"]:
				net.SetLanguage(i)
				break

		self.stream.popupWindow.Close()
		self.stream.popupWindow.Open(localeInfo.LOGIN_CONNETING, None, localeInfo.UI_CANCEL)
		self.stream.SetLoginInfo(id, pwd)
		self.stream.Connect()
		
	def __OnLogin(self):
		id = self.LoginInput.GetText()
		pwd = self.PasswordInput.GetText()
		if len(id) == 0:
			self.PopupNotifyMessage(localeInfo.LOGIN_INPUT_ID, lambda *args: None)
			return

		if len(pwd) == 0:
			self.PopupNotifyMessage(localeInfo.LOGIN_INPUT_PASSWORD, lambda *args: None)
			return
			
		self.__Connect(id, pwd)
	
	def __Exit(self):
		app.Exit()
		
	def __GenerateErrorMsg(self):
		self.loginFailureMsgDict = {
			"ALREADY"	: localeInfo.LOGIN_FAILURE_ALREAY,
			"NOID"		: localeInfo.LOGIN_FAILURE_NOT_EXIST_ID,
			"WRONGPWD"	: localeInfo.LOGIN_FAILURE_WRONG_PASSWORD,
			"FULL"		: localeInfo.LOGIN_FAILURE_TOO_MANY_USER,
			"SHUTDOWN"	: localeInfo.LOGIN_FAILURE_SHUTDOWN,
			"REPAIR"	: localeInfo.LOGIN_FAILURE_REPAIR_ID,
			"BLOCK"		: localeInfo.LOGIN_FAILURE_BLOCK_ID,
			"WRONGMAT"	: localeInfo.LOGIN_FAILURE_WRONG_MATRIX_CARD_NUMBER,
			"QUIT"		: localeInfo.LOGIN_FAILURE_WRONG_MATRIX_CARD_NUMBER_TRIPLE,
			"BESAMEKEY"	: localeInfo.LOGIN_FAILURE_BE_SAME_KEY,
			"NOTAVAIL"	: localeInfo.LOGIN_FAILURE_NOT_AVAIL,
			"NOBILL"	: localeInfo.LOGIN_FAILURE_NOBILL,
			"BLKLOGIN"	: localeInfo.LOGIN_FAILURE_BLOCK_LOGIN,
			"WEBBLK"	: localeInfo.LOGIN_FAILURE_WEB_BLOCK,
			"HARDBAN"	: localeInfo.LOGIN_FAILURE_HARDWAREBAN,
		}

		self.loginFailureFuncDict = {
			"WRONGPWD"	: localeInfo.LOGIN_FAILURE_WRONG_PASSWORD,
			"WRONGMAT"	: localeInfo.LOGIN_FAILURE_WRONG_MATRIX_CARD_NUMBER,
			"QUIT"		: app.Exit,
		}
	
	def ClientUpdateRequired(self):
		self.PopupNotifyMessage("Your client is outdated!")
		
	def PopupDisplayMessage(self, msg):
		if not self.stream.popupWindow:
			return False

		self.stream.popupWindow.Close()
		self.stream.popupWindow.Open(msg)
		
	def PopupNotifyMessage(self, msg, func = lambda *args: None):
		if not self.stream.popupWindow:
			return False
			
		self.stream.popupWindow.Close()
		self.stream.popupWindow.Open(msg, func, localeInfo.UI_OK)
			
	def __CreateServerStateChecker(self):
		ServerStateChecker.Initialize()
		ServerStateChecker.Create(self)
		for i in xrange(GetChannelsLength()):
			ServerStateChecker.AddChannel(i+1, GetIP(), GetPortByChannel(i))
			
		ServerStateChecker.Request()
		
	def OnUpdate(self):
		ServerStateChecker.Update()
