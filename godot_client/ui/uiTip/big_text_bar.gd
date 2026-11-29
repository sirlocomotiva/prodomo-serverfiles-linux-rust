extends "res://ui/uiTip/text_bar.gd"
## Port of `BigTextBar` from `client/root/uitip.py:293`.


# uitip.py:294 __init__
func _init(width = 0, height = 0, fontSize = 18) -> void:
	super._init(0, 0)
	if width > 0 or height > 0:
		handle = grp.CreateBigTextBar(width, height, fontSize)
