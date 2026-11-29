# Port of `client/root/uimessenger.py` class `MessengerWindow` (line 338).
extends "res://ui/ui/script_window.gd"

const MessengerItem = preload("res://ui/uiMessenger/messenger_item.gd")
const MessengerFriendGroup = preload("res://ui/uiMessenger/messenger_friend_group.gd")
const MessengerTeamGroup = preload("res://ui/uiMessenger/messenger_team_group.gd")
const MessengerGuildGroup = preload("res://ui/uiMessenger/messenger_guild_group.gd")
const MessengerFamilyGroup = preload("res://ui/uiMessenger/messenger_family_group.gd")

const FRIEND = 0
const GUILD = 1
const TEAM = 2
const START_POSITION = 40

var board = null
var scrollBar = null
var whisperButton = null
var removeButton = null
var addFriendButton = null
var guildButton = null
var resizeButton = null

var groupList = []
var showingItemList = []
var selectedItem = null
var whisperButtonEvent = null
var familyGroup = null
var guildButtonEvent = null
var friendNameBoard = null
var questionDialog = null
var popupDialog = null
var inputDialog = null
var onlinePopup = null

var showingPageSize = 0
var startLine = 0
var isLoaded = 0


# uimessenger.py:342 MessengerWindow.ResizeButton
class ResizeButton extends "res://ui/ui/drag_button.gd":

	func OnMouseOverIn():
		app.SetCursor(app.VSIZE)

	func OnMouseOverOut():
		app.SetCursor(app.NORMAL)


# uimessenger.py:350 MessengerWindow.__init__
func _init():
	super._init()
	messenger.SetMessengerHandler(self)

	self.board = null
	self.groupList = []
	self.showingItemList = []
	self.selectedItem = null
	self.whisperButtonEvent = func(_arg = null): return null
	self.familyGroup = null
	self.guildButtonEvent = null

	self.showingPageSize = 0
	self.startLine = 0
	self.isLoaded = 0

	self.__AddGroup()
	messenger.RefreshGuildMember()


# uimessenger.py:426 MessengerWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uimessenger.py:371 MessengerWindow.Show
func Show():
	if self.isLoaded == 0:
		self.isLoaded = 1
		self.__LoadWindow()
		self.OnRefreshList()
		self.OnResizeDialog()
	super.Show()


# uimessenger.py:381 MessengerWindow.__LoadWindow
func __LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/MessengerWindow.py")

	self.board = self.GetChild("board")
	self.scrollBar = self.GetChild("ScrollBar")
	self.whisperButton = self.GetChild("WhisperButton")
	self.removeButton = self.GetChild("RemoveButton")
	self.addFriendButton = self.GetChild("AddFriendButton")
	self.guildButton = self.GetChild("GuildButton")

	self.board.SetCloseEvent(self.Close)
	self.scrollBar.SetScrollEvent(self.OnScroll)
	self.whisperButton.SetEvent(self.OnPressWhisperButton)
	self.removeButton.SetEvent(self.OnPressRemoveButton)
	self.addFriendButton.SetEvent(self.OnPressAddFriendButton)
	self.guildButton.SetEvent(self.OnPressGuildButton)

	self.addFriendButton.SetPosition(-60, 30)
	self.whisperButton.SetPosition(-20, 30)
	self.removeButton.SetPosition(20, 30)
	self.guildButton.SetPosition(60, 30)

	self.whisperButton.Disable()
	self.removeButton.Disable()

	var rb = ResizeButton.new()
	rb.AddFlag("restrict_x")
	rb.SetParent(self)
	rb.SetSize(self.GetWidth(), 10)
	rb.SetWindowVerticalAlignBottom()
	rb.SetPosition(0, 0)
	rb.Show()
	self.resizeButton = rb
	self.resizeButton.SetMoveEvent(self.OnResizeDialog)
	self.resizeButton.SetPosition(0, 300)

	for grp_item in self.groupList:
		grp_item.SetTop()


# uimessenger.py:430 MessengerWindow.Destroy
func Destroy():
	messenger.SetMessengerHandler(null)
	self.board = null
	self.scrollBar = null
	self.resizeButton = null
	self.friendNameBoard = null
	self.questionDialog = null
	self.popupDialog = null
	self.inputDialog = null
	self.familyGroup = null
	self.whisperButton = null
	self.removeButton = null


# uimessenger.py:443 MessengerWindow.OnCloseQuestionDialog
func OnCloseQuestionDialog():
	if self.questionDialog:
		self.questionDialog.Close()
		self.questionDialog = null
	return true


# uimessenger.py:448 MessengerWindow.Close
func Close():
	self.questionDialog = null
	self.Hide()


# uimessenger.py:452 MessengerWindow.SetSize
func SetSize(width, height):
	super.SetSize(width, height)
	if self.board:
		self.board.SetSize(width, height)


# uimessenger.py:457 MessengerWindow.OnResizeDialog
func OnResizeDialog():
	var pos = self.resizeButton.GetLocalPosition()
	var x = pos[0]
	var y = pos[1]
	if y < 140:
		self.resizeButton.SetPosition(x, 140)
		return
	self.SetSize(self.GetWidth(), y + self.resizeButton.GetHeight())

	self.showingPageSize = y - (START_POSITION + 26)
	self.scrollBar.SetScrollBarSize(self.showingPageSize)

	self.__LocateMember()

	self.resizeButton.TurnOffCallBack()
	self.UpdateRect()
	self.resizeButton.TurnOnCallBack()


# uimessenger.py:473 MessengerWindow.__LocateMember
func __LocateMember():
	if self.isLoaded == 0:
		return

	if UiUtil.div(self.showingPageSize, 20) >= len(self.showingItemList):
		self.scrollBar.Hide()
		self.startLine = 0
	else:
		if len(self.showingItemList) > 0:
			self.scrollBar.SetMiddleBarSize(float(UiUtil.div(self.showingPageSize, 20)) / float(len(self.showingItemList)))
		self.scrollBar.Show()

	var yPos = START_POSITION
	var heightLimit = self.GetHeight() - (START_POSITION + 13)

	for m_item in self.showingItemList:
		m_item.Hide()

	for i in range(self.startLine, len(self.showingItemList)):
		var m_item = self.showingItemList[i]
		m_item.SetPosition(20 + m_item.GetStepWidth(), yPos)
		m_item.SetTop()
		m_item.Show()

		yPos += 20
		if yPos > heightLimit:
			break


# uimessenger.py:502 MessengerWindow.__AddGroup
func __AddGroup():
	var member = MessengerFriendGroup.new(self.GetSelf)
	member.Open()
	member.Show()
	self.groupList.append(member)

	member = MessengerGuildGroup.new(self.GetSelf)
	member.Open()
	member.Show()
	self.groupList.append(member)

	if app.ENABLE_MESSENGER_TEAM:
		member = MessengerTeamGroup.new(self.GetSelf)
		member.Open()
		member.Show()
		self.groupList.append(member)


# uimessenger.py:519 MessengerWindow.__AddFamilyGroup
func __AddFamilyGroup():
	var member = MessengerFamilyGroup.new(self.GetSelf)
	member.Open()
	member.Show()
	self.familyGroup = member


# uimessenger.py:526 MessengerWindow.ClearGuildMember
func ClearGuildMember():
	self.groupList[GUILD].ClearMember()


# uimessenger.py:529 MessengerWindow.SetWhisperButtonEvent
func SetWhisperButtonEvent(ev):
	self.whisperButtonEvent = ev


# uimessenger.py:532 MessengerWindow.SetGuildButtonEvent
func SetGuildButtonEvent(ev):
	self.guildButtonEvent = ev


# uimessenger.py:535 MessengerWindow.OnCloseInputDialog
func OnCloseInputDialog():
	if self.inputDialog:
		self.inputDialog.Close()
		self.inputDialog = null
	return true


# uimessenger.py:540 MessengerWindow.OnPressGuildButton
func OnPressGuildButton():
	if self.guildButtonEvent:
		self.guildButtonEvent.call()


# uimessenger.py:543 MessengerWindow.OnPressAddFriendButton
func OnPressAddFriendButton():
	var dlg = uiCommon.InputDialog.new()
	dlg.SetTitle(localeInfo.Get("MESSENGER_ADD_FRIEND"))
	dlg.SetAcceptEvent(self.OnAddFriend)
	dlg.SetCancelEvent(self.OnCancelAddFriend)
	dlg.Open()
	self.friendNameBoard = dlg


# uimessenger.py:551 MessengerWindow.OnAddFriend
func OnAddFriend():
	var text = self.friendNameBoard.GetText()
	if text:
		net.SendMessengerAddByNamePacket(text)
	self.friendNameBoard.Close()
	self.friendNameBoard = null
	return true


# uimessenger.py:559 MessengerWindow.OnCancelAddFriend
func OnCancelAddFriend():
	self.friendNameBoard.Close()
	self.friendNameBoard = null
	return true


# uimessenger.py:564 MessengerWindow.OnPressWhisperButton
func OnPressWhisperButton():
	if self.selectedItem:
		self.selectedItem.OnWhisper()


# uimessenger.py:568 MessengerWindow.OnPressRemoveButton
func OnPressRemoveButton():
	if self.selectedItem:
		if self.selectedItem.CanRemove():
			self.questionDialog = uiCommon.QuestionDialog.new()
			self.questionDialog.SetText(localeInfo.Get("MESSENGER_DO_YOU_DELETE"))
			self.questionDialog.SetAcceptEvent(self.OnRemove)
			self.questionDialog.SetCancelEvent(self.OnCloseQuestionDialog)
			self.questionDialog.Open()


# uimessenger.py:577 MessengerWindow.OnRemove
func OnRemove():
	if self.selectedItem:
		if self.selectedItem.CanRemove():
			for grp_item in self.groupList:
				grp_item.RemoveMember(self.selectedItem)
			self.selectedItem.OnRemove()
			self.selectedItem.UnSelect()
			self.selectedItem = null
			self.OnRefreshList()

	self.OnCloseQuestionDialog()


# uimessenger.py:588 MessengerWindow.OnScroll
func OnScroll():
	var scrollLineCount = len(self.showingItemList) - UiUtil.div(self.showingPageSize, 20)
	var new_startLine = int(scrollLineCount * self.scrollBar.GetPos())

	if new_startLine != self.startLine:
		self.startLine = new_startLine
		self.__LocateMember()


# uimessenger.py:596 MessengerWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uimessenger.py:601 MessengerWindow.OnSelectItem
func OnSelectItem(sel_item):
	if self.selectedItem:
		if sel_item != self.selectedItem:
			self.selectedItem.UnSelect()

	self.selectedItem = sel_item

	if self.selectedItem:
		self.selectedItem.Select()

		if self.whisperButton:
			if self.selectedItem.CanWhisper():
				self.whisperButton.Enable()
			else:
				self.whisperButton.Disable()

		if self.removeButton:
			if self.selectedItem.CanRemove():
				self.removeButton.Enable()
			else:
				self.removeButton.Disable()


# uimessenger.py:622 MessengerWindow.OnDoubleClickItem
func OnDoubleClickItem(_sel_item):
	if not self.selectedItem:
		return
	if self.selectedItem.IsOnline():
		self.OnPressWhisperButton()


# uimessenger.py:630 MessengerWindow.GetSelf
func GetSelf():
	return self


# uimessenger.py:633 MessengerWindow.OnRefreshList
func OnRefreshList():
	self.showingItemList = []

	if self.familyGroup:
		self.showingItemList.append(self.familyGroup)
		if self.familyGroup.GetLover():
			self.showingItemList.append(self.familyGroup.GetLover())

	for group in self.groupList:
		self.showingItemList.append(group)

		if group.IsOpen():
			var loginMemberList = group.GetLoginMemberList()
			var logoutMemberList = group.GetLogoutMemberList()

			if len(loginMemberList) > 0 or len(logoutMemberList) > 0:
				for member in loginMemberList:
					self.showingItemList.append(member)
				for member in logoutMemberList:
					self.showingItemList.append(member)
			else:
				var empty_item = MessengerItem.new(self.GetSelf)
				empty_item.SetName(localeInfo.Get("MESSENGER_EMPTY_LIST"))
				self.showingItemList.append(empty_item)

	self.__LocateMember()


# uimessenger.py:663 MessengerWindow.RefreshMessenger
func RefreshMessenger():
	self.OnRefreshList()


# uimessenger.py:667 MessengerWindow.__AddList
func __AddList(groupIndex, member_key, member_name):
	var group = self.groupList[groupIndex]
	var member = group.FindMember(member_key)
	if not member:
		member = group.AppendMember(member_key, member_name)
		self.OnSelectItem(null)
	return member


# uimessenger.py:675 MessengerWindow.OnRemoveList
func OnRemoveList(groupIndex, member_key):
	var group = self.groupList[groupIndex]
	group.RemoveMember(group.FindMember(member_key))
	self.OnRefreshList()


# uimessenger.py:680 MessengerWindow.OnRemoveAllList
func OnRemoveAllList(groupIndex):
	var group = self.groupList[groupIndex]
	group.ClearMember()
	self.OnRefreshList()


# uimessenger.py:685 MessengerWindow.OnLogin
func OnLogin(groupIndex, member_key, member_name = null):
	if not member_name:
		member_name = member_key
	var member = self.__AddList(groupIndex, member_key, member_name)
	member.SetName(member_name)
	member.Online()
	self.OnRefreshList()
	if not (member_name in constInfo.ALREADY_NOTIFY_LIST):
		self.onlinePopup = uiCommon.OnlinePopup.new()
		self.onlinePopup.SetUserName(member_name)
		self.onlinePopup.SetEvent(self.OpenWhisper, "MOUSE_LEFT_BUTTON_UP", member_name)
		self.onlinePopup.SlideIn()
		constInfo.ALREADY_NOTIFY_LIST.append(member_name)


# uimessenger.py:701 MessengerWindow.OpenWhisper
func OpenWhisper(_eventType, userName):
	if self.whisperButtonEvent:
		self.whisperButtonEvent.call(userName)


# uimessenger.py:704 MessengerWindow.OnLogout
func OnLogout(groupIndex, member_key, member_name = null):
	var member = self.__AddList(groupIndex, member_key, member_name)
	if not member_name:
		member_name = member_key
	member.SetName(member_name)
	member.Offline()
	self.OnRefreshList()


# uimessenger.py:713 MessengerWindow.OnAddLover
func OnAddLover(lover_name, lovePoint):
	if not self.familyGroup:
		self.__AddFamilyGroup()

	var member = self.familyGroup.AppendMember(0, lover_name)
	member.SetName(lover_name)
	member.SetLovePoint(lovePoint)
	member.Offline()
	self.OnRefreshList()


# uimessenger.py:724 MessengerWindow.OnUpdateLovePoint
func OnUpdateLovePoint(lovePoint):
	if not self.familyGroup:
		return
	var lover = self.familyGroup.GetLover()
	if not lover:
		return
	lover.SetLovePoint(lovePoint)


# uimessenger.py:734 MessengerWindow.OnLoginLover
func OnLoginLover():
	if not self.familyGroup:
		return
	var lover = self.familyGroup.GetLover()
	if not lover:
		return
	lover.Online()


# uimessenger.py:744 MessengerWindow.OnLogoutLover
func OnLogoutLover():
	if not self.familyGroup:
		return
	var lover = self.familyGroup.GetLover()
	if not lover:
		return
	lover.Offline()


# uimessenger.py:754 MessengerWindow.ClearLoverInfo
func ClearLoverInfo():
	if not self.familyGroup:
		return
	self.familyGroup.ClearMember()
	self.familyGroup = null
	self.OnRefreshList()
