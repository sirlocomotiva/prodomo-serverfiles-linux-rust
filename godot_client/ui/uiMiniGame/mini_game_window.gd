# Port of `client/root/uiminigame.py` class `MiniGameWindow` (line 109).
extends "res://ui/ui/script_window.gd"

const MiniGameDialog = preload("res://ui/uiMiniGame/mini_game_dialog.gd")

var isLoaded: int = 0
var miniGameDialog = null
var fishGame = null
var tooltipItem = null
var wndInterface = null
var wndInventory = null
var interface = null
var eventBannerButton = null


# uiminigame.py:110 MiniGameWindow.__init__
func _init():
	self.isLoaded = 0

	self.miniGameDialog = null

	if app.ENABLE_FISH_EVENT:
		self.fishGame = null
		self.tooltipItem = null
		self.wndInterface = null
		self.wndInventory = null

	self.interface = null

	super._init()

	self.__LoadWindow()


# uiminigame.py:127 MiniGameWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiminigame.py:130 MiniGameWindow.Show
func Show():
	self.__LoadWindow()
	super.Show()


# uiminigame.py:137 MiniGameWindow.Close
func Close():
	self.Hide()


# uiminigame.py:140 MiniGameWindow.Hide
func Hide():
	if self.miniGameDialog:
		self.miniGameDialog.Hide()

	wndMgr.Hide(self.hWnd)


# uiminigame.py:146 MiniGameWindow.Destroy
func Destroy():
	self.isLoaded = 0

	if self.miniGameDialog:
		self.miniGameDialog.Destroy()
		self.miniGameDialog = null

	if app.ENABLE_FISH_EVENT:
		if self.fishGame:
			self.fishGame.Destroy()
			self.fishGame = null

		self.tooltipItem = null
		self.wndInterface = null
		self.wndInventory = null

	self.interface = null


# uiminigame.py:164 MiniGameWindow.__LoadWindow
func __LoadWindow():
	if self.isLoaded == 1:
		return

	self.isLoaded = 1

	self.__LoadScript("UIScript/MiniGameWindow.py")

	self.eventBannerButton = ui.Button_.new()
	self.eventBannerButton.SetParent(self.GetChild("mini_game_window"))
	self.eventBannerButton.SetPosition(0, 0)
	self.eventBannerButton.SetUpVisual("d:/ymir work/ui/minigame/banner.sub")
	self.eventBannerButton.SetOverVisual("d:/ymir work/ui/minigame/banner.sub")
	self.eventBannerButton.SetDownVisual("d:/ymir work/ui/minigame/banner.sub")
	self.eventBannerButton.SetEvent(Callable(self, "__ClickIntegrationEventBannerButton"))
	self.eventBannerButton.Hide()

	self.miniGameDialog = MiniGameDialog.new()
	self.miniGameDialog.Hide()

	self.Show()


# uiminigame.py:198 MiniGameWindow.__LoadScript
func __LoadScript(fileName):
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, fileName)


# uiminigame.py:202 MiniGameWindow.__ClickIntegrationEventBannerButton
func __ClickIntegrationEventBannerButton():
	if not self.miniGameDialog:
		return

	if self.miniGameDialog.IsShow():
		self.miniGameDialog.Close()
	else:
		self.miniGameDialog.Show()


# uiminigame.py:211 MiniGameWindow.IntegrationMiniGame
func IntegrationMiniGame(enable):
	enable = true
	if enable:
		self.eventBannerButton.Show()
	else:
		self.eventBannerButton.Hide()

	if app.ENABLE_FISH_EVENT:
		if self.fishGame:
			self.fishGame.Destroy()
			self.fishGame = null

	if self.miniGameDialog:
		self.miniGameDialog.DeleteAllButton()

		if UiUtil.eq(false, enable):
			self.miniGameDialog.Hide()
		else:
			if app.ENABLE_FISH_EVENT:
				if not self.fishGame:
					self.fishGame = uiMiniGameFishEvent.MiniGameFish.new()

					if self.tooltipItem:
						self.fishGame.SetItemToolTip(self.tooltipItem)

					if self.wndInterface:
						self.fishGame.BindInterface(self.wndInterface)

					if self.wndInventory:
						self.fishGame.BindInventory(self.wndInventory)

				if constInfo.JIGSAW_EVENT == 1:
					self.miniGameDialog.AppendButton("Jigsaw Fishing", Callable(self, "__ClickFishEventButton"))

			if constInfo.CARDS_EVENT == 1:
				self.miniGameDialog.AppendButton("Okey Card", Callable(self, "PressCardBtn"))

			if constInfo.LETTERS_EVENT == 1:
				self.miniGameDialog.AppendButton("Letters Event", Callable(self, "PressLettersBtn"))

			self.miniGameDialog.AppendButton("World Boss", Callable(self, "PressWorldBossInfo"))

		self.miniGameDialog.RefreshDialog()


# uiminigame.py:258 MiniGameWindow.OnUpdate
func OnUpdate():
	if constInfo.UPDATE_BTN == 1:
		if self.miniGameDialog:
			self.miniGameDialog.DeleteAllButton()

			if constInfo.JIGSAW_EVENT == 1:
				self.miniGameDialog.AppendButton("Jigsaw Fishing", Callable(self, "__ClickFishEventButton"))

			if constInfo.CARDS_EVENT == 1:
				self.miniGameDialog.AppendButton("Okey Card", Callable(self, "PressCardBtn"))

			if constInfo.LETTERS_EVENT == 1:
				self.miniGameDialog.AppendButton("Letters Event", Callable(self, "PressLettersBtn"))

			self.miniGameDialog.AppendButton("World Boss", Callable(self, "PressWorldBossInfo"))

			# uiminigame.py:272 refreshes outside the dialog guard; with no dialog that
			# raises every frame, so refresh inside it (a missing dialog skips one refresh).
			self.miniGameDialog.RefreshDialog()
		constInfo.UPDATE_BTN = 0


# uiminigame.py:277 MiniGameWindow.PressCardBtn
func PressCardBtn():
	if self.miniGameDialog:
		self.miniGameDialog.Close()

	if self.interface:
		self.interface.OpenCardsInfoWindow()


# uiminigame.py:284 MiniGameWindow.PressWorldBossInfo
func PressWorldBossInfo():
	if self.miniGameDialog:
		self.miniGameDialog.Close()

	if self.interface:
		self.interface.OpenWorldBossInfoWindow()


# uiminigame.py:291 MiniGameWindow.PressLettersBtn
func PressLettersBtn():
	if self.miniGameDialog:
		self.miniGameDialog.Close()

	net.SendChatPacket("/letters_open")


# uiminigame.py:298 MiniGameWindow.MiniGameFishUse (ENABLE_FISH_EVENT)
func MiniGameFishUse(shape, useCount):
	if self.fishGame:
		self.fishGame.MiniGameFishUse(shape, useCount)


# uiminigame.py:302 MiniGameWindow.MiniGameFishAdd (ENABLE_FISH_EVENT)
func MiniGameFishAdd(pos, shape):
	if self.fishGame:
		self.fishGame.MiniGameFishAdd(pos, shape)


# uiminigame.py:306 MiniGameWindow.MiniGameFishReward (ENABLE_FISH_EVENT)
func MiniGameFishReward(vnum):
	if self.fishGame:
		self.fishGame.MiniGameFishReward(vnum)


# uiminigame.py:310 MiniGameWindow.MiniGameFishCount (ENABLE_FISH_EVENT)
func MiniGameFishCount(count):
	if self.fishGame:
		self.fishGame.MiniGameFishCount(count)


# uiminigame.py:314 MiniGameWindow.__ClickFishEventButton (ENABLE_FISH_EVENT)
func __ClickFishEventButton():
	if self.miniGameDialog:
		self.miniGameDialog.Close()

	if self.fishGame:
		self.fishGame.Open()


# uiminigame.py:321 MiniGameWindow.SetItemToolTip (ENABLE_FISH_EVENT)
func SetItemToolTip(tooltip):
	self.tooltipItem = tooltip


# uiminigame.py:324 MiniGameWindow.BindInterface (ENABLE_FISH_EVENT)
func BindInterface(p_interface):
	self.interface = p_interface
	self.wndInterface = p_interface


# uiminigame.py:328 MiniGameWindow.BindInventory (ENABLE_FISH_EVENT)
func BindInventory(inventory):
	self.wndInventory = inventory


# uiminigame.py:331 MiniGameWindow.HideMiniGameDialog
func HideMiniGameDialog():
	if self.eventBannerButton:
		if self.eventBannerButton.IsShow():
			self.eventBannerButton.Hide()

	if self.miniGameDialog:
		if self.miniGameDialog.IsShow():
			self.miniGameDialog.Hide()


# uiminigame.py:339 MiniGameWindow.ShowMiniGameDialog
func ShowMiniGameDialog():
	if self.eventBannerButton:
		self.eventBannerButton.Show()
