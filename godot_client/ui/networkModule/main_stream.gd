# Port of `client/root/networkmodule.py` class `MainStream` (line 80).
#
# The network stream (`CPythonNetworkStream`) keeps this object as its handler and calls the
# phase methods on it (SetLoginPhase, SetSelectEmpirePhase, SetSelectCharacterPhase,
# HandleLoadingPhase, HandleLoadingData, SetGamePhase, CleanGamePhase, ...). The stream keeps
# only a weak reference (`net.SetHandler`), as the C++ keeps a borrowed pointer; whoever creates
# the MainStream holds it (the original's `prodomo.py` held it in a local for the whole run).
#
# `constInfo.DETECT_LEAKING_WINDOWS` is false (constinfo.py:25), so the leak-counting branches
# of SetPhaseWindow and the Set*Phase methods are dead and not ported.
extends RefCounted

@warning_ignore("shadowed_global_identifier")
static var app = PyModules.find("app")
@warning_ignore("shadowed_global_identifier")
static var dbg = PyModules.find("dbg")
@warning_ignore("shadowed_global_identifier")
static var net = PyModules.find("net")
## Reached through a variable so that a test can stand in for `LoadLocaleData`, whose
## `app.LoadLocaleData` is the game-data port's (see localeInfo.LoadLocaleData).
@warning_ignore("shadowed_global_identifier")
static var localeInfo = PyModules.find("localeInfo")

var isChrData = 0 # networkmodule.py:81

var id
var pwd
var addr
var port
var account_addr
var account_port
var slot
var isAutoSelect
var isAutoLogin
var curtain
var curPhaseWindow
var newPhaseWindow
var warpLoadingAnimation
var gamePhase
var popupWindow


# networkmodule.py:83 MainStream.__init__
func _init():
	print("NEWMAIN STREAM ----------------------------------------------------------------------------")
	net.SetHandler(self)
	net.SetTCPRecvBufferSize(128 * 1024)
	net.SetTCPSendBufferSize(4096)
	net.SetUDPRecvBufferSize(4096)

	self.id = ""
	self.pwd = ""
	self.addr = ""
	self.port = 0
	self.account_addr = 0
	self.account_port = 0
	self.slot = 0
	self.isAutoSelect = 0
	self.isAutoLogin = 0

	self.curtain = 0
	self.curPhaseWindow = 0
	self.newPhaseWindow = 0

	self.warpLoadingAnimation = null
	self.gamePhase = null


# networkmodule.py:107 MainStream.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		print("---------------------------------------------------------------------------- DELETE MAIN STREAM ")


# networkmodule.py:110 MainStream.Destroy
func Destroy():
	if self.curPhaseWindow:
		self.curPhaseWindow.Close()
		self.curPhaseWindow = 0

	if self.newPhaseWindow:
		self.newPhaseWindow.Close()
		self.newPhaseWindow = 0

	self.popupWindow.Destroy()
	self.popupWindow = 0

	self.curtain = 0

	self.warpLoadingAnimation = null
	self.gamePhase = null


# networkmodule.py:127 MainStream.Create
func Create():
	self.CreatePopupDialog()

	self.curtain = uiPhaseCurtain.PhaseCurtain.new()


# networkmodule.py:132 MainStream.SetPhaseWindow
func SetPhaseWindow(newPhaseWindow_):
	if self.newPhaseWindow:
		# already switching to a new window: switch now
		self.__ChangePhaseWindow()

	self.newPhaseWindow = newPhaseWindow_

	if self.curPhaseWindow:
		# switch when the curtain has faded out
		self.curtain.FadeOut(self.__ChangePhaseWindow)
	else:
		# no current window: switch at once
		self.__ChangePhaseWindow()


# networkmodule.py:146 MainStream.__ChangePhaseWindow (DETECT_LEAKING_WINDOWS false: the else
# branch at :195).
func __ChangePhaseWindow():
	var oldPhaseWindow = self.curPhaseWindow
	var newPhaseWindow_ = self.newPhaseWindow
	self.curPhaseWindow = 0
	self.newPhaseWindow = 0

	if oldPhaseWindow:
		oldPhaseWindow.Close()

	if newPhaseWindow_:
		newPhaseWindow_.Open()

	self.curPhaseWindow = newPhaseWindow_

	if self.curPhaseWindow:
		self.curtain.FadeIn()
	else:
		app.Exit()


# networkmodule.py:209 MainStream.CreatePopupDialog
func CreatePopupDialog():
	self.popupWindow = networkModule.PopupDialog.new()
	self.popupWindow.LoadDialog()
	self.popupWindow.SetCenterPosition()
	self.popupWindow.Hide()


## SelectPhase
##########################################################################################
# networkmodule.py:218 MainStream.SetLogoPhase. Its `constInfo.DETECT_LEAKING_WINDOWS` branch is
# dead (constinfo.py:25 sets it False, and nothing changes it).
func SetLogoPhase():
	net.Disconnect()

	self.SetPhaseWindow(introLogo.LogoWindow.new(self))


# networkmodule.py:225 MainStream.SetLoginPhase
func SetLoginPhase():
	self.ForceCloseWarpingPhase(true)

	net.Disconnect()
	if constInfo.ENABLE_UI_DEBUG_WINDOW:
		self.SetPhaseWindow(networkModule.DebugWindow.new(self))
	else:
		self.SetPhaseWindow(introLogin.LoginWindow.new(self))


# networkmodule.py:238 MainStream.SetSelectEmpirePhase
func SetSelectEmpirePhase():
	self.SetPhaseWindow(introEmpire.SelectEmpireWindow.new(self))


# networkmodule.py:249 MainStream.SetReselectEmpirePhase
func SetReselectEmpirePhase():
	self.SetPhaseWindow(introEmpire.ReselectEmpireWindow.new(self))


# networkmodule.py:259 MainStream.SetSelectCharacterPhase. An error in the try block went to
# exception.Abort; the one the port can see is LoadLocaleData's.
func SetSelectCharacterPhase():
	if not localeInfo.LoadLocaleData():
		exception.Abort("networkModule.SetSelectCharacterPhase")
		return
	self.popupWindow.Close()
	self.SetPhaseWindow(introSelect.SelectCharacterWindow.new(self))


# networkmodule.py:271 MainStream.SetCreateCharacterPhase
func SetCreateCharacterPhase():
	self.SetPhaseWindow(introCreate.CreateCharacterWindow.new(self))


# networkmodule.py:281 MainStream.SetTestGamePhase
func SetTestGamePhase(x, y):
	var loadingPhaseWindow = introLoading.LoadingWindow.new(self)
	loadingPhaseWindow.LoadData(x, y)
	self.SetPhaseWindow(loadingPhaseWindow)


# networkmodule.py:295 MainStream.SetLoadingPhase. LoadingWindow() raised when its dummy_load
# could not import uiGuild, and the except went to exception.Abort; the port's LoadingWindow
# records that failure (see introLoading) and the game goes on, with the error written.
func SetLoadingPhase():
	self.SetPhaseWindow(introLoading.LoadingWindow.new(self))


# networkmodule.py:305 MainStream.SetGamePhase. `import game` happens here; its `except:
# raise` hands an import error to the C++ caller, which writes it: the port writes it with
# dbg.TraceError and returns.
func SetGamePhase():
	var found := PyModules.getattr("game", "GameWindow")
	if not found[0]:
		dbg.TraceError("networkModule.SetGamePhase: %s" % found[1])
		return
	self.popupWindow.Close()

	self.CloseWarpingPhase()

	if net.GameAlreadyLoaded() and self.gamePhase:
		#@Fix changing phases olding the old phase alive
		if not ui._py.eq(self.gamePhase, self.curPhaseWindow):
			self.curPhaseWindow.Close()
			self.curPhaseWindow = null

		self.gamePhase.Open()

		if self.gamePhase:
			if self.gamePhase.interface and self.gamePhase.interface.wndCharacter:
				self.gamePhase.interface.wndCharacter.RefreshCharacter()
	else:
		self.gamePhase = (found[1] as Script).new(self)
		self.SetPhaseWindow(self.gamePhase)


# networkmodule.py:341 MainStream.StartWarpingPhase
func StartWarpingPhase(playerX, playerY):
	if self.warpLoadingAnimation:
		self.warpLoadingAnimation = null

	self.warpLoadingAnimation = introLoading.WarpLoadingAnimation.new(self)
	self.warpLoadingAnimation.BindCoordinatesInformation(playerX, playerY)
	self.warpLoadingAnimation.Show()


# networkmodule.py:349 MainStream.UpdateWarpingPhase
func UpdateWarpingPhase():
	if not self.warpLoadingAnimation:
		dbg.TraceError("Cant update warping phase!")
		return

	if self.gamePhase:
		self.gamePhase.Close(true)

	#Send the data to server for reload our player
	var coordinates = self.warpLoadingAnimation.GetPlayerCoordinates()
	net.StartingLoadingWarpingPhase(self.GetCharacterSlot(),
		net.GetMainActorRace(), net.GetMainActorSkillGroup(), net.GetMainActorEmpire(),
		coordinates[0], coordinates[1])


# networkmodule.py:367 MainStream.CloseWarpingPhase
func CloseWarpingPhase():
	if self.warpLoadingAnimation and self.warpLoadingAnimation.IsShow():
		self.warpLoadingAnimation.Hide()


# networkmodule.py:371 MainStream.HandleLoadingPhase
func HandleLoadingPhase():
	var isWarpingPhase = (net.GameAlreadyLoaded() and ui._py.eq(self.gamePhase, self.curPhaseWindow))
	if isWarpingPhase:
		self.UpdateWarpingPhase()
	else:
		self.SetLoadingPhase()


# networkmodule.py:375 MainStream.HandleLoadingData
func HandleLoadingData(playerX, playerY):
	if net.GameAlreadyLoaded() and ui._py.eq(self.gamePhase, self.curPhaseWindow):
		playerSettingModule.RegisterSkill(net.GetMainActorRace(), net.GetMainActorSkillGroup(), net.GetMainActorEmpire())
		net.StartGame()
		return

	if self.curPhaseWindow:
		self.curPhaseWindow.LoadData(playerX, playerY)


# networkmodule.py:384 MainStream.CleanGamePhase
func CleanGamePhase():
	if net.GameAlreadyLoaded() and self.gamePhase:
		self.gamePhase = null


# networkmodule.py:388 MainStream.ForceCloseWarpingPhase
func ForceCloseWarpingPhase(calledByLoginPhase = false):
	if not calledByLoginPhase:
		app.SetFrameSkip(1)
	self.CloseWarpingPhase()
	self.CleanGamePhase()
	if not calledByLoginPhase:
		self.SetLoginPhase()
	return true


################################
# Functions used in python

## Login
# networkmodule.py:405 MainStream.Connect
func Connect():
	if constInfo.KEEP_ACCOUNT_CONNETION_ENABLE:
		net.ConnectToAccountServer(self.addr, self.port, self.account_addr, self.account_port)
	else:
		net.ConnectTCP(self.addr, self.port)

	#net.ConnectUDP(IP, Port)


# networkmodule.py:414 MainStream.SetConnectInfo
func SetConnectInfo(addr_, port_, account_addr_ = 0, account_port_ = 0):
	self.addr = addr_
	self.port = port_
	self.account_addr = account_addr_
	self.account_port = account_port_


# networkmodule.py:420 MainStream.GetConnectAddr
func GetConnectAddr():
	return self.addr


# networkmodule.py:423 MainStream.SetLoginInfo
func SetLoginInfo(id_, pwd_):
	self.id = id_
	self.pwd = pwd_
	net.SetLoginInfo(id_, pwd_)


# networkmodule.py:428 MainStream.CancelEnterGame
func CancelEnterGame():
	pass


## Select
# networkmodule.py:432 MainStream.SetCharacterSlot
func SetCharacterSlot(slot_):
	self.slot = slot_


# networkmodule.py:435 MainStream.GetCharacterSlot
func GetCharacterSlot():
	return self.slot


## Empty
# networkmodule.py:439 MainStream.EmptyFunction
func EmptyFunction():
	pass
