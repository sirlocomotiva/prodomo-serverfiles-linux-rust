# Port of `client/root/uicards.py` class `IngameWindow` (line 344).
extends "res://ui/ui/script_window.gd"

const CardsInfoWindow = preload("res://ui/uiCards/cards_info_window.gd")

var gameButton = null
var window = null


# uicards.py:345 IngameWindow.__init__
func _init():
	super._init()


# uicards.py:348 IngameWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uicards.py:351 IngameWindow.LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/minigamewindowcards.py")

	self.gameButton = self.GetChild("minigame_rumi_button")
	self.gameButton.SetEvent(Callable(self, "__OnClickGame"))


# uicards.py:368 IngameWindow.__OnClickGame
func __OnClickGame():
	self.window = CardsInfoWindow.new()
	self.window.Open()


# uicards.py:372 IngameWindow.Destroy
func Destroy():
	self.ClearDictionary()
