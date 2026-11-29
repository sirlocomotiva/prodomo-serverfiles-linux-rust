# Port of `client/root/uimessenger.py` class `MessengerGuildItem` (line 257).
extends "res://ui/uiMessenger/messenger_member_item.gd"


# uimessenger.py:259 MessengerGuildItem.__init__
func _init(parent_event):
	super._init(parent_event)


# uimessenger.py:262 MessengerGuildItem.CanWarp
func CanWarp():
	if not self.IsOnline():
		return false
	return true


# uimessenger.py:267 MessengerGuildItem.OnWarp
func OnWarp():
	net.SendGuildUseSkillPacket(155, self.key)


# uimessenger.py:270 MessengerGuildItem.CanRemove
func CanRemove():
	for i in range(guild.ENEMY_GUILD_SLOT_MAX_COUNT):
		if guild.GetEnemyGuildName(i) != "":
			return false

	if guild.MainPlayerHasAuthority(guild.AUTH_REMOVE_MEMBER):
		if guild.IsMemberByName(self.name):
			return true

	return false


# uimessenger.py:281 MessengerGuildItem.OnRemove
func OnRemove():
	net.SendGuildRemoveMemberPacket(self.key)
	return true
