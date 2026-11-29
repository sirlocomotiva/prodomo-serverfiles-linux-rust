# Port of `client/root/uimessenger.py` class `MessengerGroupItem` (line 170).
extends "res://ui/uiMessenger/messenger_item.gd"

const IMAGE_FILE_NAME = {
	"OPEN": "d:/ymir work/ui/game/windows/messenger_list_open.sub",
	"CLOSE": "d:/ymir work/ui/game/windows/messenger_list_close.sub",
}

var isOpen = false
var memberList = []


# uimessenger.py:175 MessengerGroupItem.__init__
func _init(parent_event):
	self.isOpen = false
	self.memberList = []
	super._init(parent_event)


# uimessenger.py:181 MessengerGroupItem.AppendMember
func AppendMember(member, member_key = null, member_name = null):
	member.SetKey(member_key)
	member.SetName(member_name)
	self.memberList.append(member)
	return member


# uimessenger.py:187 MessengerGroupItem.RemoveMember
func RemoveMember(member_item):
	for i in range(len(self.memberList)):
		if member_item == self.memberList[i]:
			self.memberList.remove_at(i)
			return


# uimessenger.py:193 MessengerGroupItem.ClearMember
func ClearMember():
	self.memberList = []


# uimessenger.py:196 MessengerGroupItem.FindMember
func FindMember(member_key):
	for member in self.memberList:
		if member.IsSameKey(member_key):
			return member
	return null


# uimessenger.py:203 MessengerGroupItem.GetLoginMemberList
func GetLoginMemberList():
	var res = []
	for member in self.memberList:
		if member.IsOnline():
			res.append(member)
	return res


# uimessenger.py:206 MessengerGroupItem.GetLogoutMemberList
func GetLogoutMemberList():
	var res = []
	for member in self.memberList:
		if not member.IsOnline():
			res.append(member)
	return res


# uimessenger.py:209 MessengerGroupItem.IsOpen
func IsOpen():
	return self.isOpen


# uimessenger.py:212 MessengerGroupItem.Open
func Open():
	self.image.LoadImage(IMAGE_FILE_NAME["OPEN"])
	self.isOpen = true


# uimessenger.py:216 MessengerGroupItem.Close
func Close():
	self.image.LoadImage(IMAGE_FILE_NAME["CLOSE"])
	self.isOpen = false
	for member in self.memberList:
		member.Hide()


# uimessenger.py:222 MessengerGroupItem.Select
func Select():
	if self.IsOpen():
		self.Close()
	else:
		self.Open()

	super.Select()
	self.getParentEvent.call().OnRefreshList()
