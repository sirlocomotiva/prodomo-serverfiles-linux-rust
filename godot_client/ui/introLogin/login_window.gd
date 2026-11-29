# Port of `client/root/intrologin.py` class `LoginWindow` (line 208).
#
# Python's `except KeyError` around a missing child (a layout without one of the buttons) has no
# GDScript counterpart; GetChild on a missing name stops the method, as the uncaught KeyError
# stopped __LoadScript.
extends "res://ui/ui/script_window.gd"

@warning_ignore("shadowed_global_identifier")
static var net = PyModules.find("net")
@warning_ignore("shadowed_global_identifier")
static var ServerStateChecker = PyModules.find("ServerStateChecker")
@warning_ignore("shadowed_global_identifier")
static var systemSetting = PyModules.find("systemSetting")

var ChannelButtons
var SelectedChannel
var ActualPage
var Accounts
var stream
var Background
var LoginButton
var LoginInput
var PasswordInput
var ExitButton
var NextPage
var PrevPage
var ActualPageText
var ActualChannel
var CreateButton
var langDropDown
var loginFailureMsgDict
var loginFailureFuncDict


# intrologin.py:209 LoginWindow.__init__. `proxy(stream)` is the stream itself
# (godot_client/PORTING.md).
func _init(stream_):
	super()
	net.SetPhaseWindow(net.PHASE_WINDOW_LOGIN, self)
	net.SetAccountConnectorHandler(self)
	self.ChannelButtons = []
	self.SelectedChannel = 0
	self.ActualPage = 0
	self.Accounts = {"loadButton": [], "deleteButton": [], "name": []}
	self.stream = stream_


# intrologin.py:219 LoginWindow.__del__. Kept as written: the window that replaced this one
# may already have registered itself, and the clear of the connector handler then clears the
# newer one's too (net.ClearPhaseWindow checks the window; SetAccountConnectorHandler(0) does
# not).
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		net.ClearPhaseWindow(net.PHASE_WINDOW_LOGIN, self)
		net.SetAccountConnectorHandler(0)


# intrologin.py:224 LoginWindow.Open
func Open():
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


# intrologin.py:241 LoginWindow.Close. The original passes `self` to Initialize, which takes no
# argument and ignores it (PythonServerStateChecker.cpp).
func Close():
	ServerStateChecker.Initialize(self)
	if len(musicInfo.loginMusic) != 0 and len(musicInfo.selectMusic) != 0:
		snd.FadeOutMusic("BGM/" + musicInfo.loginMusic)

	if self.stream.popupWindow:
		self.stream.popupWindow.Close()

	if self.langDropDown:
		self.langDropDown.Close()

	self.ChannelButtons = []
	self.SelectedChannel = 0
	self.Accounts = {}

	self.ClearDictionary()

	self.Hide()
	app.HideCursor()
	ime.ClearExceptKey()


# intrologin.py:262 LoginWindow.OnPressExitKey
func OnPressExitKey():
	self.stream.SetPhaseWindow(0)
	return true


# intrologin.py:266 LoginWindow.OnHandShake
func OnHandShake():
	snd.PlaySound("sound/ui/loginok.wav")
	self.PopupDisplayMessage(localeInfo.Get("LOGIN_CONNECT_SUCCESS"))
	constInfo.ACCOUNT_NAME = str(self.LoginInput.GetText())


# intrologin.py:271 LoginWindow.OnLoginStart
func OnLoginStart():
	self.PopupDisplayMessage(localeInfo.Get("LOGIN_PROCESSING"))


# intrologin.py:274 LoginWindow.OnConnectFailure
func OnConnectFailure():
	snd.PlaySound("sound/ui/loginfail.wav")
	self.PopupNotifyMessage(localeInfo.Get("LOGIN_CONNECT_FAILURE"), func(): pass)


# intrologin.py:278 LoginWindow.OnLoginFailure
func OnLoginFailure(error):
	var loginFailureMsg
	if self.loginFailureMsgDict.has(error):
		loginFailureMsg = self.loginFailureMsgDict[error]
	else:
		loginFailureMsg = str(localeInfo.Get("LOGIN_FAILURE_UNKNOWN")) + error

	var loginFailureFunc = self.loginFailureFuncDict.get(error, func(): pass)
	self.PopupNotifyMessage(loginFailureMsg, loginFailureFunc)
	snd.PlaySound("sound/ui/loginfail.wav")


# intrologin.py:288 LoginWindow.__LoadScript
func __LoadScript():
	var pyScrLoader = ui.PythonScriptLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/LoginWindow.py")
	self.Background = self.GetChild("Background")
	self.LoginButton = self.GetChild("LoginButton")
	self.LoginButton.SetEvent(self.__OnLogin)

	self.LoginInput = self.GetChild("LoginEditline")
	self.PasswordInput = self.GetChild("PasswordEditline")

	self.LoginInput.SetReturnEvent(self.PasswordInput.SetFocus)
	self.LoginInput.SetTabEvent(self.PasswordInput.SetFocus)

	self.PasswordInput.SetReturnEvent(self.__OnLogin)
	self.PasswordInput.SetTabEvent(self.LoginInput.SetFocus)

	self.ExitButton = self.GetChild("ExitButton")
	self.ExitButton.SetEvent(self.__Exit)

	self.NextPage = self.GetChild("NextButton")
	self.PrevPage = self.GetChild("PrevButton")
	self.ActualPageText = self.GetChild("ActualPage")

	self.NextPage.SetEvent(self.__NextAccounts)
	self.PrevPage.SetEvent(self.__PrevAccounts)

	self.ActualChannel = self.GetChild("ActualChannel")

	self.CreateButton = self.GetChild("CreateButton")
	self.CreateButton.SetEvent(self.__RedirectWebsite)

	for i in range(introLogin.GetChannelsLength()):
		var btn = self.GetChild("Channel%d" % (i + 1))
		btn.SetEvent(self.__SetChannelData, i)
		self.ChannelButtons.append(btn)

	for i in range(introLogin.GetMaxAccounts()):
		var loadButton = self.GetChild("SaveButton%d" % (i + 1))
		var deleteButton = self.GetChild("DeleteButton%d" % (i + 1))
		var name = self.GetChild("SavedAccount%d" % (i + 1))

		loadButton.SetEvent(self.__LoadAccount, i)
		deleteButton.SetEvent(self.__DeleteAccount, i)

		self.Accounts["loadButton"].append(loadButton)
		self.Accounts["deleteButton"].append(deleteButton)
		self.Accounts["name"].append(name)

	if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
		self.langDropDown = introLogin.LangDropDown.new()
		self.langDropDown.SetParent(self)
		self.langDropDown.SetEvent(self.__SetLanguage)
		self.langDropDown.SetPosition(wndMgr.GetScreenWidth() - 96 - 10, 40)
		self.langDropDown.Show()

	self.__SetChannelData(0)
	self.__GenerateAccounts()
	self.LoginInput.SetFocus()


# intrologin.py:348 LoginWindow.__SetLanguage (app.ENABLE_MULTI_LANGUAGE_SYSTEM).
# Defect (latent): `app.SetLang` and `app.SetCP` are defined nowhere in the client's C++ (no
# `SetLang` or `SetCP` entry in PythonApplicationModule.cpp), so the first line raises
# AttributeError and choosing a language does nothing: locale.cfg is never written and the
# client never exits. Kept as written (godot_client/PORTING.md); the call fails here the same
# way. The rest is ported for the day the functions exist: locale.cfg, which the original wrote
# beside the client, goes to user://locale.cfg.
func __SetLanguage(index):
	var arg = localeInfo.Get("lang_tab")[index]
	app.SetLang(arg) # Defect (latent): app.SetLang is not a C++ function.
	app.SetCP(int(localeInfo.Get("lang_code_tab")[arg])) # Defect (latent): app.SetCP is not a C++ function.

	var f := FileAccess.open("user://locale.cfg", FileAccess.WRITE)
	if f != null:
		var codepage = localeInfo.Get("lang_code_tab")[arg]
		if arg == "ro":
			f.store_string("10022 %s %s" % [codepage, arg])
		elif arg == "cz":
			f.store_string("10019 %s %s" % [codepage, arg])
		elif arg == "gr":
			f.store_string("0 %s %s" % [codepage, arg])
		elif arg == "pt":
			f.store_string("10010 %s %s" % [codepage, arg])
		elif arg == "fr":
			f.store_string("10000 %s %s" % [codepage, arg])
		else:
			f.store_string("10012 %s %s" % [codepage, arg])
		f.close()
	#app.ShellExecute("Metin2Client.exe")
	app.Exit()


# intrologin.py:370 LoginWindow.__RedirectWebsite: webbrowser.open.
func __RedirectWebsite():
	OS.shell_open(introLogin.GetCreateAccountUrl())


# intrologin.py:373 LoginWindow.__NextAccounts
func __NextAccounts():
	self.ActualPage = 1
	self.__RefreshAccounts()


# intrologin.py:377 LoginWindow.__PrevAccounts
func __PrevAccounts():
	self.ActualPage = 0
	self.__RefreshAccounts()


# intrologin.py:381 LoginWindow.__RefreshAccounts
func __RefreshAccounts():
	for i in range(introLogin.GetMaxAccounts()):
		self.Accounts["loadButton"][i].Hide()
		self.Accounts["deleteButton"][i].Hide()
		self.Accounts["name"][i].Hide()

		if self.ActualPage == 0:
			if i < introLogin.GetMaxShowAccounts():
				self.Accounts["loadButton"][i].Show()
				self.Accounts["deleteButton"][i].Show()
				self.Accounts["name"][i].Show()

		if self.ActualPage == 1:
			if i >= introLogin.GetMaxShowAccounts():
				self.Accounts["loadButton"][i].Show()
				self.Accounts["deleteButton"][i].Show()
				self.Accounts["name"][i].Show()

	self.ActualPageText.SetText(_Format("INTRO_LOGIN_PAGE", [self.ActualPage + 1, introLogin.GetMaxAccountPages()]))


# intrologin.py:402 LoginWindow.__CanSave
func __CanSave():
	var myLogin = self.LoginInput.GetText()
	var myPwd = self.PasswordInput.GetText()
	if len(myLogin) == 0 or len(myPwd) == 0:
		return false

	return true


# intrologin.py:410 LoginWindow.__GenerateAccounts
func __GenerateAccounts():
	for i in range(introLogin.GetMaxAccounts()):
		var retValue = introLogin.GetRegistryKey("account_%d_login" % i, "")
		if retValue == "":
			retValue = "Empty"
			self.Accounts["loadButton"][i].SetUpVisual(introLogin.LOGIN_PATH_PRODOMO + "save_button_real_01.tga")
			self.Accounts["loadButton"][i].SetOverVisual(introLogin.LOGIN_PATH_PRODOMO + "save_button_real_02.tga")
			self.Accounts["loadButton"][i].SetDownVisual(introLogin.LOGIN_PATH_PRODOMO + "save_button_real_01.tga")
			self.Accounts["name"][i].SetText(_Format("INTRO_LOGIN_EMPTY_ACCOUNT", [i + 1]))
			continue

		self.Accounts["loadButton"][i].SetUpVisual(introLogin.LOGIN_PATH_PRODOMO + "save_button01.tga")
		self.Accounts["loadButton"][i].SetOverVisual(introLogin.LOGIN_PATH_PRODOMO + "save_button02.tga")
		self.Accounts["loadButton"][i].SetDownVisual(introLogin.LOGIN_PATH_PRODOMO + "save_button01.tga")
		self.Accounts["name"][i].SetText(_Format("INTRO_LOGIN_FILLED_ACCOUNT", [i + 1, retValue]))

	self.__RefreshAccounts()


# intrologin.py:428 LoginWindow.__LoadAccount. Defect (vulnerability, ADR-0008): the original
# saved the password beside the login as plain text (intrologin.py:432) and logged in with it on
# load. The port saves the login only; a load fills it and puts the keys in an empty password
# field, and the player types the password.
func __LoadAccount(index):
	if introLogin.GetRegistryKey("account_%d_login" % index, "") == "":
		if self.__CanSave():
			introLogin.AddRegistryKey("account_%d_login" % index, self.LoginInput.GetText())
			self.PopupNotifyMessage(localeInfo.Get("INTRO_LOGIN_ACCOUNT_SAVED"))
			self.__GenerateAccounts()
		else:
			self.PopupNotifyMessage(localeInfo.Get("INTRO_LOGIN_ACCOUNT_CANNOT_BE_SAVED"))

		return

	self.LoginInput.SetText(introLogin.GetRegistryKey("account_%d_login" % index, ""))
	self.PasswordInput.SetText("")
	self.PasswordInput.SetFocus()


# intrologin.py:445 LoginWindow.__DeleteAccount
func __DeleteAccount(index):
	if introLogin.GetRegistryKey("account_%d_login" % index, "") == "":
		self.PopupNotifyMessage(localeInfo.Get("INTRO_LOGIN_CANNOT_DELETE_EMPTY"))
		return false

	introLogin.AddRegistryKey("account_%d_login" % index, "")
	introLogin.AddRegistryKey("account_%d_password" % index, "")
	self.PopupNotifyMessage(localeInfo.Get("INTRO_LOGIN_DELETED_SUCESSFULLY"))
	self.__GenerateAccounts()


# intrologin.py:455 LoginWindow.__SetChannelData
func __SetChannelData(index):
	self.ChannelButtons[self.SelectedChannel].SetUp()
	self.SelectedChannel = index
	self.ChannelButtons[self.SelectedChannel].Down()

	self.ActualChannel.SetText(_Format("INTRO_LOGIN_ACTUAL_CHANNEL", [self.SelectedChannel + 1]))
	self.stream.SetConnectInfo(introLogin.GetIP(), introLogin.GetPortByChannel(index), introLogin.GetIP(), introLogin.GetAuthPort())
	net.SetMarkServer(introLogin.GetIP(), introLogin.GetGuildMarkPort())
	app.SetGuildMarkPath("10.tga")
	app.SetGuildSymbolPath("10")
	net.SetServerInfo(introLogin.GetServerName() + " - CH%d" % (index + 1))


# intrologin.py:467 LoginWindow.__Connect. The popup opens with a None event; see
# PopupDialog.Close for the Defect that made the next Close raise.
func __Connect(id, pwd):
	var localeName = app.GetLoca()
	for i in uiSystemOption.LOCALE_LANG_DICT:
		if String(uiSystemOption.LOCALE_LANG_DICT[i]["locale"]).contains(localeName):
			net.SetLanguage(i)
			break

	self.stream.popupWindow.Close()
	self.stream.popupWindow.Open(localeInfo.Get("LOGIN_CONNETING"), null, localeInfo.Get("UI_CANCEL"))
	self.stream.SetLoginInfo(id, pwd)
	self.stream.Connect()


# intrologin.py:481 LoginWindow.__OnLogin
func __OnLogin():
	var id = self.LoginInput.GetText()
	var pwd = self.PasswordInput.GetText()
	if len(id) == 0:
		self.PopupNotifyMessage(localeInfo.Get("LOGIN_INPUT_ID"), func(): pass)
		return

	if len(pwd) == 0:
		self.PopupNotifyMessage(localeInfo.Get("LOGIN_INPUT_PASSWORD"), func(): pass)
		return

	self.__Connect(id, pwd)


# intrologin.py:494 LoginWindow.__Exit
func __Exit():
	app.Exit()


# intrologin.py:497 LoginWindow.__GenerateErrorMsg. `loginFailureFuncDict` maps WRONGPWD and
# WRONGMAT to texts, not functions: the Defect PopupDialog.Close fixes.
func __GenerateErrorMsg():
	self.loginFailureMsgDict = {
		"ALREADY": localeInfo.Get("LOGIN_FAILURE_ALREAY"),
		"NOID": localeInfo.Get("LOGIN_FAILURE_NOT_EXIST_ID"),
		"WRONGPWD": localeInfo.Get("LOGIN_FAILURE_WRONG_PASSWORD"),
		"FULL": localeInfo.Get("LOGIN_FAILURE_TOO_MANY_USER"),
		"SHUTDOWN": localeInfo.Get("LOGIN_FAILURE_SHUTDOWN"),
		"REPAIR": localeInfo.Get("LOGIN_FAILURE_REPAIR_ID"),
		"BLOCK": localeInfo.Get("LOGIN_FAILURE_BLOCK_ID"),
		"WRONGMAT": localeInfo.Get("LOGIN_FAILURE_WRONG_MATRIX_CARD_NUMBER"),
		"QUIT": localeInfo.Get("LOGIN_FAILURE_WRONG_MATRIX_CARD_NUMBER_TRIPLE"),
		"BESAMEKEY": localeInfo.Get("LOGIN_FAILURE_BE_SAME_KEY"),
		"NOTAVAIL": localeInfo.Get("LOGIN_FAILURE_NOT_AVAIL"),
		"NOBILL": localeInfo.Get("LOGIN_FAILURE_NOBILL"),
		"BLKLOGIN": localeInfo.Get("LOGIN_FAILURE_BLOCK_LOGIN"),
		"WEBBLK": localeInfo.Get("LOGIN_FAILURE_WEB_BLOCK"),
		"HARDBAN": localeInfo.Get("LOGIN_FAILURE_HARDWAREBAN"),
	}

	self.loginFailureFuncDict = {
		"WRONGPWD": localeInfo.Get("LOGIN_FAILURE_WRONG_PASSWORD"),
		"WRONGMAT": localeInfo.Get("LOGIN_FAILURE_WRONG_MATRIX_CARD_NUMBER"),
		"QUIT": app.Exit,
	}


# intrologin.py:522 LoginWindow.ClientUpdateRequired
func ClientUpdateRequired():
	self.PopupNotifyMessage("Your client is outdated!")


# intrologin.py:525 LoginWindow.PopupDisplayMessage
func PopupDisplayMessage(msg):
	if not self.stream.popupWindow:
		return false

	self.stream.popupWindow.Close()
	self.stream.popupWindow.Open(msg)


# intrologin.py:532 LoginWindow.PopupNotifyMessage; null stands for the default
# `lambda *args: None`.
func PopupNotifyMessage(msg, func_ = null):
	if func_ == null:
		func_ = func(): pass
	if not self.stream.popupWindow:
		return false

	self.stream.popupWindow.Close()
	self.stream.popupWindow.Open(msg, func_, localeInfo.Get("UI_OK"))


# intrologin.py:539 LoginWindow.__CreateServerStateChecker
func __CreateServerStateChecker():
	ServerStateChecker.Initialize()
	ServerStateChecker.Create(self)
	for i in range(introLogin.GetChannelsLength()):
		ServerStateChecker.AddChannel(i + 1, introLogin.GetIP(), introLogin.GetPortByChannel(i))

	ServerStateChecker.Request()


# intrologin.py:547 LoginWindow.OnUpdate
func OnUpdate():
	ServerStateChecker.Update()


# `localeInfo.<name>.format(*args)`; a format error is written and the text kept.
static func _Format(name: String, args: Array) -> String:
	var r := py.format(str(localeInfo.Get(name)), args)
	if not r[0]:
		push_error("%s.format: %s" % [name, r[1]])
		return str(localeInfo.Get(name))
	return r[1]
