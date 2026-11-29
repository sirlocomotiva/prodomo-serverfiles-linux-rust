# Port of `client/root/uimessenger.py` class `MessengerFamilyGroup` (line 317).
extends "res://ui/uiMessenger/messenger_group_item.gd"

const MessengerGuildItem = preload("res://ui/uiMessenger/messenger_guild_item.gd")

var lover = null


# uimessenger.py:319 MessengerFamilyGroup.__init__
func _init(parent_event):
	super._init(parent_event)
	self.SetName(localeInfo.Get("MESSENGER_FAMILY"))
	self.AddFlag("float")
	self.lover = null


# uimessenger.py:326 MessengerFamilyGroup.AppendMember
func AppendMember(member_key, member_name = null, _unused = null):
	var member = MessengerGuildItem.new(self.getParentEvent)
	self.lover = member
	return super.AppendMember(member, member_key, member_name)


# uimessenger.py:331 MessengerFamilyGroup.GetLover
func GetLover():
	return self.lover
