# Port of `client/root/uimessenger.py` class `MessengerGuildGroup` (line 306).
extends "res://ui/uiMessenger/messenger_group_item.gd"

const MessengerGuildItem = preload("res://ui/uiMessenger/messenger_guild_item.gd")


# uimessenger.py:308 MessengerGuildGroup.__init__
func _init(parent_event):
	super._init(parent_event)
	self.SetName(localeInfo.Get("MESSENGER_GUILD"))
	self.AddFlag("float")


# uimessenger.py:313 MessengerGuildGroup.AppendMember
func AppendMember(member_key, member_name = null, _unused = null):
	var member = MessengerGuildItem.new(self.getParentEvent)
	return super.AppendMember(member, member_key, member_name)
