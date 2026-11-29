# Port of `client/root/uimessenger.py` class `MessengerTeamGroup` (line 296, app.ENABLE_MESSENGER_TEAM).
extends "res://ui/uiMessenger/messenger_group_item.gd"

const MessengerTeamItem = preload("res://ui/uiMessenger/messenger_team_item.gd")


# uimessenger.py:298 MessengerTeamGroup.__init__
func _init(parent_event):
	super._init(parent_event)
	self.SetName(localeInfo.Get("MESSENGER_TEAM"))


# uimessenger.py:302 MessengerTeamGroup.AppendMember
func AppendMember(member_key, member_name = null, _unused = null):
	var member = MessengerTeamItem.new(self.getParentEvent)
	return super.AppendMember(member, member_key, member_name)
