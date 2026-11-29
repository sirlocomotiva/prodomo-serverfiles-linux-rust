class_name uiPremiumPlayers
## Port of `client/root/uipremiumplayers.py` (godot_client/PORTING.md).

const PATH = "d:/ymir work/ui/premium_prodomo/" # uipremiumplayers.py:3
const reqDict = [80015, 80015] # uipremiumplayers.py:18

const PremiumPlayersWindow = preload("res://ui/uiPremiumPlayers/premium_players_window.gd") # uipremiumplayers.py:20
const Ranking = preload("res://ui/uiPremiumPlayers/ranking.gd") # uipremiumplayers.py:203


# uipremiumplayers.py:5 IsPremium
static func IsPremium():
	if player.IsPremium():
		return true
	else:
		return false


# uipremiumplayers.py:11 TimeFormat
static func TimeFormat(seconds):
	var sec = int(seconds)
	var m = sec / 60
	var s = sec % 60
	var h = m / 60
	m = m % 60
	var d = h / 24
	h = h % 24
	return "%dd %dh %dm %ds" % [d, h, m, s]
