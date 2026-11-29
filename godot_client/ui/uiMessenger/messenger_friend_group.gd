# Port of `client/root/uimessenger.py` class `MessengerFriendGroup` (line 285).
extends "res://ui/uiMessenger/messenger_group_item.gd"

const MessengerFriendItem = preload("res://ui/uiMessenger/messenger_friend_item.gd")


# uimessenger.py:287 MessengerFriendGroup.__init__
func _init(parent_event):
	super._init(parent_event)
	self.SetName(localeInfo.Get("MESSENGER_FRIEND"))


# uimessenger.py:291 MessengerFriendGroup.AppendMember
func AppendMember(member_key, member_name = null, _unused = null):
	var member = MessengerFriendItem.new(self.getParentEvent)
	return super.AppendMember(member, member_key, member_name)
