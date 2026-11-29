# Port of `client/root/uiparty.py` class `PartyWindow` (line 555).
extends "res://ui/ui/window.gd"

const PartyMemberInfoBoard = preload("res://ui/uiParty/party_member_info_board.gd")
const PartyMenu = preload("res://ui/uiParty/party_menu.gd")


var partyMemberInfoBoardList = []
var partyMenuButton = null
var partyMenu = null


# uiparty.py:557 PartyWindow.__init__
func _init():
	super._init()

	self.SetPosition(10, 52 + (10 * 3) + 15)
	self.partyMemberInfoBoardList = []

	self.__CreatePartyMenuButton()
	self.__CreatePartyMenu()


# uiparty.py:571 PartyWindow.Destroy
func Destroy():
	self.DestroyPartyMemberInfoBoard()
	if self.partyMenu:
		self.partyMenu.Destroy()
	self.partyMenuButton = null
	self.partyMenu = null


# uiparty.py:577 PartyWindow.DestroyPartyMemberInfoBoard
func DestroyPartyMemberInfoBoard():
	for board in self.partyMemberInfoBoardList:
		board.Destroy()
	self.partyMemberInfoBoardList = []


# uiparty.py:583 PartyWindow.__CreatePartyMenuButton
func __CreatePartyMenuButton():
	var btn = ui.Button_.new()
	btn.SetParent(self)
	btn.SetWindowHorizontalAlignCenter()
	btn.SetWindowVerticalAlignBottom()
	btn.SetPosition(0, 20)
	btn.SetUpVisual("d:/ymir work/ui/game/windows/Party_Menu_Open_01.sub")
	btn.SetOverVisual("d:/ymir work/ui/game/windows/Party_Menu_Open_02.sub")
	btn.SetDownVisual("d:/ymir work/ui/game/windows/Party_Menu_Open_03.sub")
	btn.SetEvent(self.OnTogglePartyMenu)
	btn.Show()
	self.partyMenuButton = btn


# uiparty.py:596 PartyWindow.__CreatePartyMenu
func __CreatePartyMenu():
	var menu = PartyMenu.new()
	menu.SetSize(106, 70 + 70)
	menu.Hide()
	self.partyMenu = menu


# uiparty.py:602 PartyWindow.AddPartyMember
func AddPartyMember(pid, member_name):
	var board = self.__FindPartyMemberInfoBoardByPID(pid)
	if null == board:
		board = PartyMemberInfoBoard.new()
		board.SetParent(self)
		board.SetCharacterPID(pid)

		self.partyMemberInfoBoardList.append(board)
		self.__ArrangePartyMemberInfoBoard()
		self.UpdateRect()

	if not member_name:
		member_name = localeInfo.Get("PARTY_MEMBER_OFFLINE")

	board.SetCharacterName(member_name)
	board.Unlink()

	self.Show()


# uiparty.py:624 PartyWindow.RemovePartyMember
func RemovePartyMember(pid):
	var board = self.__FindPartyMemberInfoBoardByPID(pid)
	if null == board:
		return

	var vid = board.GetCharacterVID()
	if null != vid and player.IsMainCharacterIndex(vid):
		self.ExitParty()
		player.ExitParty()
	else:
		board.Destroy()
		player.RemovePartyMember(pid)
		self.partyMemberInfoBoardList.erase(board)
		self.__ArrangePartyMemberInfoBoard()
		self.UpdateRect()


# uiparty.py:646 PartyWindow.UpdatePartyMemberInfo
func UpdatePartyMemberInfo(pid):
	var board = self.__FindPartyMemberInfoBoardByPID(pid)
	if null == board:
		return

	var st = player.GetPartyMemberState(pid)
	var hpPercentage = player.GetPartyMemberHPPercentage(pid)
	var affectsList = player.GetPartyMemberAffects(pid)

	board.SetCharacterState(st)
	board.SetCharacterHP(hpPercentage)
	for i in range(len(affectsList)):
		board.SetAffect(i, affectsList[i])

	var vid = board.GetCharacterVID()
	if null != vid:
		if player.IsMainCharacterIndex(vid):
			if player.PARTY_STATE_LEADER == player.GetPartyMemberState(pid):
				self.partyMenu.ShowLeaderButton()
			else:
				self.partyMenu.ShowMemberButton()


# uiparty.py:670 PartyWindow.LinkPartyMember
func LinkPartyMember(pid, vid):
	var board = self.__FindPartyMemberInfoBoardByPID(pid)
	if null == board:
		return
	board.Link()
	board.SetCharacterVID(vid)


# uiparty.py:680 PartyWindow.UnlinkPartyMember
func UnlinkPartyMember(pid):
	var board = self.__FindPartyMemberInfoBoardByPID(pid)
	if null == board:
		return
	board.Unlink()


# uiparty.py:689 PartyWindow.UnlinkAllPartyMember
func UnlinkAllPartyMember():
	for board in self.partyMemberInfoBoardList:
		board.Unlink()


# uiparty.py:693 PartyWindow.ExitParty
func ExitParty():
	self.partyMenu.Hide()
	self.DestroyPartyMemberInfoBoard()
	self.Hide()


# uiparty.py:698 PartyWindow.__ArrangePartyMemberInfoBoard
func __ArrangePartyMemberInfoBoard():
	var count = 0
	var newHeight = 20

	for board in self.partyMemberInfoBoardList:
		board.SetPosition(0, count * (board.GetHeight() + 2))
		count += 1
		newHeight += board.GetHeight() + 2

	self.SetSize(PartyMemberInfoBoard.BOARD_WIDTH, newHeight)

	var pos = self.GetGlobalPosition()
	self.partyMenu.SetPosition(10, pos[1] + newHeight + 2)


# uiparty.py:713 PartyWindow.__FindPartyMemberInfoBoardByVID
func __FindPartyMemberInfoBoardByVID(vid):
	for board in self.partyMemberInfoBoardList:
		if UiUtil.eq(vid, board.GetCharacterVID()):
			return board
	return null


# uiparty.py:720 PartyWindow.__FindPartyMemberInfoBoardByPID
func __FindPartyMemberInfoBoardByPID(pid):
	for board in self.partyMemberInfoBoardList:
		if UiUtil.eq(pid, board.GetCharacterPID()):
			return board
	return null


# uiparty.py:727 PartyWindow.PartyHealReady
func PartyHealReady():
	self.partyMenu.PartyHealReady()


# uiparty.py:730 PartyWindow.ChangePartyParameter
func ChangePartyParameter(distributionMode):
	self.partyMenu.ChangePartyParameter(distributionMode)


# uiparty.py:733 PartyWindow.OnTogglePartyMenu
func OnTogglePartyMenu():
	if self.partyMenu.IsShow():
		self.partyMenuButton.SetUpVisual("d:/ymir work/ui/game/windows/Party_Menu_Open_01.sub")
		self.partyMenuButton.SetOverVisual("d:/ymir work/ui/game/windows/Party_Menu_Open_02.sub")
		self.partyMenuButton.SetDownVisual("d:/ymir work/ui/game/windows/Party_Menu_Open_03.sub")
		self.partyMenu.Hide()
	else:
		self.partyMenuButton.SetUpVisual("d:/ymir work/ui/game/windows/Party_Menu_Close_01.sub")
		self.partyMenuButton.SetOverVisual("d:/ymir work/ui/game/windows/Party_Menu_Close_02.sub")
		self.partyMenuButton.SetDownVisual("d:/ymir work/ui/game/windows/Party_Menu_Close_03.sub")
		self.partyMenu.Show()
