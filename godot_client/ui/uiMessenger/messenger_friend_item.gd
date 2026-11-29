# Port of `client/root/uimessenger.py` class `MessengerFriendItem` (line 232).
extends "res://ui/uiMessenger/messenger_member_item.gd"


# uimessenger.py:234 MessengerFriendItem.__init__
func _init(parent_event):
	super._init(parent_event)


# uimessenger.py:237 MessengerFriendItem.CanRemove
func CanRemove():
	return true


# uimessenger.py:240 MessengerFriendItem.OnRemove
func OnRemove():
	messenger.RemoveFriend(self.key)
	net.SendMessengerRemovePacket(self.key, self.name)
	return true
