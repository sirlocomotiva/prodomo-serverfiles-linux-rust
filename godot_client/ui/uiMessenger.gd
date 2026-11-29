class_name uiMessenger
## Port of `client/root/uimessenger.py` (godot_client/PORTING.md).

const FRIEND = 0 # uimessenger.py:15
const GUILD = 1 # uimessenger.py:16
const TEAM = 2 # uimessenger.py:17

const MessengerItem = preload("res://ui/uiMessenger/messenger_item.gd") # uimessenger.py:19
const MessengerMemberItem = preload("res://ui/uiMessenger/messenger_member_item.gd") # uimessenger.py:118
const MessengerGroupItem = preload("res://ui/uiMessenger/messenger_group_item.gd") # uimessenger.py:170
const MessengerFriendItem = preload("res://ui/uiMessenger/messenger_friend_item.gd") # uimessenger.py:232
const MessengerTeamItem = preload("res://ui/uiMessenger/messenger_team_item.gd") # uimessenger.py:246 (app.ENABLE_MESSENGER_TEAM)
const MessengerGuildItem = preload("res://ui/uiMessenger/messenger_guild_item.gd") # uimessenger.py:257
const MessengerFriendGroup = preload("res://ui/uiMessenger/messenger_friend_group.gd") # uimessenger.py:285
const MessengerTeamGroup = preload("res://ui/uiMessenger/messenger_team_group.gd") # uimessenger.py:296 (app.ENABLE_MESSENGER_TEAM)
const MessengerGuildGroup = preload("res://ui/uiMessenger/messenger_guild_group.gd") # uimessenger.py:306
const MessengerFamilyGroup = preload("res://ui/uiMessenger/messenger_family_group.gd") # uimessenger.py:317
const MessengerWindow = preload("res://ui/uiMessenger/messenger_window.gd") # uimessenger.py:338
