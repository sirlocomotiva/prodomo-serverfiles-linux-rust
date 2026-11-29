# Port of `client/root/uievent.py` class `KingdomWarScoreBoard` (line 23).
extends "res://ui/ui/script_window.gd"

var ShinsooScoreText = null
var ChunjoScoreText = null
var JinnoScoreText = null


# uievent.py:25 KingdomWarScoreBoard.__init__
func _init():
	super._init()
	self.__LoadScript()


# uievent.py:29 KingdomWarScoreBoard.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uievent.py:32 KingdomWarScoreBoard.__LoadScript
func __LoadScript():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/KingdomWarScoreBoard.py")

	self.ShinsooScoreText = self.GetChild("ShinsooScoreText")
	self.ChunjoScoreText = self.GetChild("ChunjoScoreText")
	self.JinnoScoreText = self.GetChild("JinnoScoreText")


# uievent.py:45 KingdomWarScoreBoard.UpdateScore
func UpdateScore(score_shinsoo, score_chunjo, score_jinno):
	self.ShinsooScoreText.SetText(str(localeInfo.Get("EMPIRE_A")) + (":\t%d" % int(score_shinsoo)))
	self.ChunjoScoreText.SetText(str(localeInfo.Get("EMPIRE_B")) + (":\t%d" % int(score_chunjo)))
	self.JinnoScoreText.SetText(str(localeInfo.Get("EMPIRE_C")) + (":\t%d" % int(score_jinno)))
