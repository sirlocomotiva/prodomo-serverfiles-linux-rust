# Port of `client/root/uimessenger.py` class `MessengerTeamItem` (line 246, app.ENABLE_MESSENGER_TEAM).
extends "res://ui/uiMessenger/messenger_member_item.gd"


# uimessenger.py:248 MessengerTeamItem.__init__
func _init(parent_event):
	super._init(parent_event)


# uimessenger.py:251 MessengerTeamItem.CanRemove
func CanRemove():
	return false


# uimessenger.py:254 MessengerTeamItem.OnRemove
# Defect: Reference client had typo `FASLE` instead of `False`.
func OnRemove():
	return false
