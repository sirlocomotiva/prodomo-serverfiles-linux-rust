extends "res://ui/ui/gauge.gd"
## Port of `PlayerGauge` from `client/root/uiplayergauge.py:6`.


var curHP = 0
var maxHP = 0
var showAlways = false


# uiplayergauge.py:8 __init__
func _init(parent = null) -> void:
	super._init()
	if parent != null:
		SetParent(parent)
	AddFlag("not_pick")
	MakeGauge(100, "red")
	curHP = 0
	maxHP = 0
	showAlways = false


# uiplayergauge.py:22 Hide
func Hide():
	SetPosition(-100, -100)
	super.Hide()


# uiplayergauge.py:26 OnUpdate
func OnUpdate():
	var playerIndex = player.GetMainCharacterIndex()
	var pos = textTail.GetPosition(playerIndex)
	var x = pos[0]
	var y = pos[1]
	var isChat = textTail.IsChat(playerIndex)
	super.SetPosition(int(x - GetWidth() / 2), int(y + 5) + isChat * 17)


# uiplayergauge.py:34 RefreshGauge
func RefreshGauge():
	curHP = player.GetStatus(player.HP)
	maxHP = player.GetStatus(player.MAX_HP)
	SetPercentage(curHP, maxHP)
	if showAlways:
		Show()
	else:
		if IsShow():
			if curHP > maxHP / 2:
				Hide()
		else:
			if curHP < maxHP / 2:
				OnUpdate()
				Show()


# uiplayergauge.py:54 EnableShowAlways
func EnableShowAlways():
	showAlways = true
	RefreshGauge()


# uiplayergauge.py:58 DisableShowAlways
func DisableShowAlways():
	showAlways = false
	RefreshGauge()
