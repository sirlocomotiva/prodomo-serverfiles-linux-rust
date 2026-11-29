# Port of `client/root/uimessenger.py` class `MessengerMemberItem` (line 118).
extends "res://ui/uiMessenger/messenger_item.gd"

const STATE_OFFLINE = 0
const STATE_ONLINE = 1

const IMAGE_FILE_NAME = {
	"ONLINE": "d:/ymir work/ui/game/windows/messenger_list_online.sub",
	"OFFLINE": "d:/ymir work/ui/game/windows/messenger_list_offline.sub",
}

var key = null
var state = STATE_OFFLINE


# uimessenger.py:126 MessengerMemberItem.__init__
func _init(parent_event):
	super._init(parent_event)
	self.key = null
	self.state = STATE_OFFLINE
	self.Offline()


# uimessenger.py:132 MessengerMemberItem.GetStepWidth
func GetStepWidth():
	return 15


# uimessenger.py:135 MessengerMemberItem.SetKey
func SetKey(new_key):
	self.key = new_key


# uimessenger.py:138 MessengerMemberItem.IsSameKey
func IsSameKey(other_key):
	return UiUtil.eq(self.key, other_key)


# uimessenger.py:141 MessengerMemberItem.IsOnline
func IsOnline():
	if STATE_ONLINE == self.state:
		return true
	return false


# uimessenger.py:147 MessengerMemberItem.Online
func Online():
	self.image.LoadImage(IMAGE_FILE_NAME["ONLINE"])
	self.state = STATE_ONLINE


# uimessenger.py:151 MessengerMemberItem.Offline
func Offline():
	self.image.LoadImage(IMAGE_FILE_NAME["OFFLINE"])
	self.state = STATE_OFFLINE


# uimessenger.py:157 MessengerMemberItem.CanWhisper
func CanWhisper():
	if self.IsOnline():
		return true
	return false


# uimessenger.py:163 MessengerMemberItem.OnWhisper
func OnWhisper():
	if self.IsOnline():
		var ev = self.getParentEvent.call().whisperButtonEvent
		if ev:
			ev.call(self.GetName())


# uimessenger.py:167 MessengerMemberItem.Select
func Select():
	super.Select()
