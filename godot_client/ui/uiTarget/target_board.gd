extends "res://ui/ui/thin_board.gd"
## Port of `TargetBoard` from `client/root/uitarget.py:25`.


const InfoBoard = preload("res://ui/uiTarget/info_board.gd")
const ELEMENT_IMAGE_DIC = {1: "elect", 2: "fire", 3: "ice", 4: "wind", 5: "earth", 6: "dark"}
const EXCHANGE_LIMIT_RANGE = 3000

var BUTTON_NAME_LIST = []
var GRADE_NAME = {}

var buttonDict = {}
var showingButtonList = []
var name = null
var hpGauge = null
var hpDecimal = null
var infoButton = null
var infoBoard = null
var vnum = 0
var closeButton = null
var nameString = ""
var nameLength = 0
var vid = 0
var eventWhisper = null
var isShowButton = false
var elementImage = null


# uitarget.py:494 __init__
func _init() -> void:
	super._init()
	BUTTON_NAME_LIST = [
		localeInfo.Get("TARGET_BUTTON_WHISPER"),
		localeInfo.Get("TARGET_BUTTON_EXCHANGE"),
		localeInfo.Get("TARGET_BUTTON_FIGHT"),
		localeInfo.Get("TARGET_BUTTON_ACCEPT_FIGHT"),
		localeInfo.Get("TARGET_BUTTON_AVENGE"),
		localeInfo.Get("TARGET_BUTTON_FRIEND"),
		localeInfo.Get("TARGET_BUTTON_INVITE_PARTY"),
		localeInfo.Get("TARGET_BUTTON_LEAVE_PARTY"),
		localeInfo.Get("TARGET_BUTTON_EXCLUDE"),
		localeInfo.Get("TARGET_BUTTON_INVITE_GUILD"),
		localeInfo.Get("TARGET_BUTTON_DISMOUNT"),
		localeInfo.Get("TARGET_BUTTON_EXIT_OBSERVER"),
		localeInfo.Get("TARGET_BUTTON_VIEW_EQUIPMENT"),
		localeInfo.Get("TARGET_BUTTON_REQUEST_ENTER_PARTY"),
		localeInfo.Get("TARGET_BUTTON_BUILDING_DESTROY"),
		localeInfo.Get("TARGET_BUTTON_EMOTION_ALLOW"),
		"VOTE_BLOCK_CHAT",
	]
	GRADE_NAME = {
		nonplayer.PAWN: localeInfo.Get("TARGET_LEVEL_PAWN"),
		nonplayer.S_PAWN: localeInfo.Get("TARGET_LEVEL_S_PAWN"),
		nonplayer.KNIGHT: localeInfo.Get("TARGET_LEVEL_KNIGHT"),
		nonplayer.S_KNIGHT: localeInfo.Get("TARGET_LEVEL_S_KNIGHT"),
		nonplayer.BOSS: localeInfo.Get("TARGET_LEVEL_BOSS"),
		nonplayer.KING: localeInfo.Get("TARGET_LEVEL_KING"),
	}

	name = ui.TextLine_.new()
	name.SetParent(self)
	name.SetDefaultFontName()
	name.SetOutline()
	name.Show()

	hpGauge = ui.DynamicGauge.new()
	hpGauge.SetParent(self)
	hpGauge.MakeGauge(130, "red", "blue")
	hpGauge.Hide()

	if app.ENABLE_VIEW_TARGET_DECIMAL_HP:
		hpDecimal = ui.TextLine_.new()
		hpDecimal.SetParent(hpGauge)
		hpDecimal.SetDefaultFontName()
		hpDecimal.SetPosition(5, 5)
		hpDecimal.SetOutline()
		hpDecimal.Hide()

	closeButton = ui.Button_.new()
	closeButton.SetParent(self)
	closeButton.SetUpVisual("d:/ymir work/ui/public/close_button_01.sub")
	closeButton.SetOverVisual("d:/ymir work/ui/public/close_button_02.sub")
	closeButton.SetDownVisual("d:/ymir work/ui/public/close_button_03.sub")
	closeButton.SetPosition(30, 13)

	if localeInfo.IsARABIC():
		hpGauge.SetPosition(55, 17)
		hpGauge.SetWindowHorizontalAlignLeft()
		closeButton.SetWindowHorizontalAlignLeft()
	else:
		hpGauge.SetPosition(175, 17)
		hpGauge.SetWindowHorizontalAlignRight()
		closeButton.SetWindowHorizontalAlignRight()

	if app.ENABLE_SEND_TARGET_INFO:
		infoButton = ui.Button_.new()
		infoButton.SetParent(self)
		infoButton.SetUpVisual("d:/ymir work/ui/pattern/q_mark_01.tga")
		infoButton.SetOverVisual("d:/ymir work/ui/pattern/q_mark_02.tga")
		infoButton.SetDownVisual("d:/ymir work/ui/pattern/q_mark_01.tga")
		infoButton.SetEvent(Callable(self, "OnPressedInfoButton"))
		infoButton.Hide()

		infoBoard = InfoBoard.new()
		infoBoard.Hide()

	closeButton.SetEvent(Callable(self, "OnPressedCloseButton"))
	closeButton.Show()

	buttonDict = {}
	showingButtonList = []
	for buttonName in BUTTON_NAME_LIST:
		var button = ui.Button_.new()
		button.SetParent(self)
		if localeInfo.IsARABIC():
			button.SetUpVisual("d:/ymir work/ui/public/Small_Button_01.sub")
			button.SetOverVisual("d:/ymir work/ui/public/Small_Button_02.sub")
			button.SetDownVisual("d:/ymir work/ui/public/Small_Button_03.sub")
		else:
			button.SetUpVisual("d:/ymir work/ui/public/small_thin_button_01.sub")
			button.SetOverVisual("d:/ymir work/ui/public/small_thin_button_02.sub")
			button.SetDownVisual("d:/ymir work/ui/public/small_thin_button_03.sub")
		button.SetWindowHorizontalAlignCenter()
		button.SetText(buttonName)
		button.Hide()
		buttonDict[buttonName] = button
		showingButtonList.append(button)

	buttonDict[localeInfo.Get("TARGET_BUTTON_WHISPER")].SetEvent(Callable(self, "OnWhisper"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_EXCHANGE")].SetEvent(Callable(self, "OnExchange"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_FIGHT")].SetEvent(Callable(self, "OnPVP"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_ACCEPT_FIGHT")].SetEvent(Callable(self, "OnPVP"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_AVENGE")].SetEvent(Callable(self, "OnPVP"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_FRIEND")].SetEvent(Callable(self, "OnAppendToMessenger"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_INVITE_PARTY")].SetEvent(Callable(self, "OnPartyInvite"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_LEAVE_PARTY")].SetEvent(Callable(self, "OnPartyExit"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_EXCLUDE")].SetEvent(Callable(self, "OnPartyRemove"))

	buttonDict[localeInfo.Get("TARGET_BUTTON_INVITE_GUILD")].SAFE_SetEvent(Callable(self, "__OnGuildAddMember"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_DISMOUNT")].SAFE_SetEvent(Callable(self, "__OnDismount"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_EXIT_OBSERVER")].SAFE_SetEvent(Callable(self, "__OnExitObserver"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_VIEW_EQUIPMENT")].SAFE_SetEvent(Callable(self, "__OnViewEquipment"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_REQUEST_ENTER_PARTY")].SAFE_SetEvent(Callable(self, "__OnRequestParty"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_BUILDING_DESTROY")].SAFE_SetEvent(Callable(self, "__OnDestroyBuilding"))
	buttonDict[localeInfo.Get("TARGET_BUTTON_EMOTION_ALLOW")].SAFE_SetEvent(Callable(self, "__OnEmotionAllow"))
	buttonDict["VOTE_BLOCK_CHAT"].SetEvent(Callable(self, "__OnVoteBlockChat"))

	__Initialize()
	ResetTargetBoard()


# uitarget.py:614 __Initialize
func __Initialize():
	nameString = ""
	nameLength = 0
	vid = 0
	if app.ENABLE_SEND_TARGET_INFO:
		vnum = 0
	isShowButton = false


# uitarget.py:622 Destroy
func Destroy():
	eventWhisper = null
	if app.ENABLE_SEND_TARGET_INFO:
		infoButton = null
		infoBoard = null
	closeButton = null
	showingButtonList = []
	buttonDict = {}
	name = null
	hpGauge = null
	if app.ENABLE_VIEW_TARGET_DECIMAL_HP:
		hpDecimal = null
	if app.ENABLE_VIEW_ELEMENT:
		elementImage = null
	__Initialize()


# uitarget.py:639 SetElementImage
func SetElementImage(elementId):
	if elementId > 0 and ELEMENT_IMAGE_DIC.has(elementId):
		elementImage = ui.ImageBox.new()
		elementImage.SetParent(name)
		elementImage.SetPosition(-60, -12)
		elementImage.LoadImage("d:/ymir work/ui/game/12zi/element/%s.sub" % ELEMENT_IMAGE_DIC[elementId])
		elementImage.Show()


# uitarget.py:652 RefreshMonsterInfoBoard
func RefreshMonsterInfoBoard():
	if infoBoard == null or not infoBoard.IsShow():
		return
	infoBoard.Refresh()


# uitarget.py:658 OnPressedInfoButton
func OnPressedInfoButton():
	net.SendTargetInfoLoad(player.GetTargetVID())
	if infoBoard.IsShow():
		infoBoard.Close()
	elif vnum != 0:
		infoBoard.Open(self, vnum)


# uitarget.py:665 OnPressedCloseButton
func OnPressedCloseButton():
	player.ClearTarget()
	Close()


# uitarget.py:669 Close
func Close():
	__Initialize()
	if app.ENABLE_SEND_TARGET_INFO and infoBoard != null:
		infoBoard.Close()
	Hide()


# uitarget.py:675 Open
func Open(pVid, pName):
	if pVid:
		if not constInfo.GET_VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD():
			if not player.IsSameEmpire(pVid):
				Hide()
				return

		if pVid != GetTargetVID():
			ResetTargetBoard()
			SetTargetVID(pVid)
			SetTargetName(pName)

		if player.IsMainCharacterIndex(pVid):
			__ShowMainCharacterMenu()
		elif chr.INSTANCE_TYPE_BUILDING == chr.GetInstanceType(vid):
			Hide()
		else:
			RefreshButton()
			Show()
	else:
		HideAllButton()
		__ShowButton(localeInfo.Get("TARGET_BUTTON_WHISPER"))
		__ShowButton("VOTE_BLOCK_CHAT")
		__ArrangeButtonPosition()
		SetTargetName(pName)
		Show()


# uitarget.py:702 Refresh
func Refresh():
	if IsShow():
		if IsShowButton():
			RefreshButton()


# uitarget.py:707 RefreshByVID
func RefreshByVID(pVid):
	if pVid == GetTargetVID():
		Refresh()


# uitarget.py:711 RefreshByName
func RefreshByName(pName):
	if pName == GetTargetName():
		Refresh()


# uitarget.py:715 __ShowMainCharacterMenu
func __ShowMainCharacterMenu():
	var canShow = 0
	HideAllButton()
	if player.IsMountingHorse():
		__ShowButton(localeInfo.Get("TARGET_BUTTON_DISMOUNT"))
		canShow = 1
	if player.IsObserverMode():
		__ShowButton(localeInfo.Get("TARGET_BUTTON_EXIT_OBSERVER"))
		canShow = 1
	if canShow:
		__ArrangeButtonPosition()
		Show()
	else:
		Hide()


# uitarget.py:734 __ShowNameOnlyMenu
func __ShowNameOnlyMenu():
	HideAllButton()


# uitarget.py:737 SetWhisperEvent
func SetWhisperEvent(ev):
	eventWhisper = ev


# uitarget.py:740 UpdatePosition
func UpdatePosition():
	SetPosition(wndMgr.GetScreenWidth() / 2 - GetWidth() / 2, 10)


# uitarget.py:743 ResetTargetBoard
func ResetTargetBoard():
	for btn in buttonDict.values():
		btn.Hide()
	__Initialize()
	name.SetPosition(0, 13)
	name.SetHorizontalAlignCenter()
	name.SetWindowHorizontalAlignCenter()
	hpGauge.Hide()
	if app.ENABLE_VIEW_ELEMENT and elementImage != null:
		elementImage = null
	if app.ENABLE_VIEW_TARGET_DECIMAL_HP and hpDecimal != null:
		hpDecimal.Hide()
	if app.ENABLE_SEND_TARGET_INFO and infoButton != null:
		infoButton.Hide()
		if infoBoard != null:
			infoBoard.Close()
	SetSize(250, 40)


# uitarget.py:763 SetTargetVID
func SetTargetVID(pVid):
	vid = pVid
	if app.ENABLE_SEND_TARGET_INFO:
		vnum = 0


# uitarget.py:768 SetEnemyVID
func SetEnemyVID(pVid):
	SetTargetVID(pVid)
	var eName = chr.GetNameByVID(pVid)
	var eVnum = 0
	if app.ENABLE_SEND_TARGET_INFO:
		eVnum = nonplayer.GetRaceNumByVID(pVid)
	var level = nonplayer.GetLevelByVID(pVid)
	var grade = nonplayer.GetGradeByVID(pVid)

	var nameFront = ""
	if -1 != level:
		nameFront += "Lv." + str(level) + " "
	if GRADE_NAME.has(grade):
		nameFront += "(" + str(GRADE_NAME[grade]) + ") "
	SetTargetName(nameFront + eName)

	if app.ENABLE_SEND_TARGET_INFO and infoButton != null:
		var tsz = name.GetTextSize()
		infoButton.SetPosition(tsz[0] + 25, 12)
		infoButton.SetWindowHorizontalAlignLeft()
		vnum = eVnum
		if chr.GetInstanceType(vid) == chr.INSTANCE_TYPE_PLAYER:
			infoButton.Hide()
		else:
			infoButton.Show()


# uitarget.py:797 GetTargetVID
func GetTargetVID():
	return vid


# uitarget.py:800 GetTargetName
func GetTargetName():
	return nameString


# uitarget.py:803 SetTargetName
func SetTargetName(pName):
	nameString = pName
	nameLength = len(pName)
	name.SetText(pName)


func _format_hp_dots(val) -> String:
	var s = str(val)
	var parts = []
	var rem = len(s) % 3
	if rem > 0:
		parts.append(s.substr(0, rem))
	var i = rem
	while i < len(s):
		parts.append(s.substr(i, 3))
		i += 3
	return ".".join(parts)


# uitarget.py:809 SetHP
func SetHP(hpPercentage, iMinHP = 0, iMaxHP = 0):
	if not hpGauge.IsShow():
		if app.ENABLE_VIEW_TARGET_PLAYER_HP:
			var showingButtonCount = len(showingButtonList)
			if showingButtonCount > 0 and chr.GetInstanceType(vid) == chr.INSTANCE_TYPE_PLAYER:
				SetSize(maxi(150 + 75 * 3, showingButtonCount * 75), GetHeight())
			else:
				SetSize(200 + 7 * nameLength, GetHeight())
		else:
			SetSize(200 + 7 * nameLength, GetHeight())

		if localeInfo.IsARABIC():
			name.SetPosition(GetWidth() - 23, 13)
		else:
			name.SetPosition(23, 13)
		name.SetWindowHorizontalAlignLeft()
		name.SetHorizontalAlignLeft()
		hpGauge.Show()
		UpdatePosition()

	hpGauge.SetPercentage(hpPercentage, 100)
	if app.ENABLE_VIEW_TARGET_DECIMAL_HP and hpDecimal != null:
		var iMinHPText = _format_hp_dots(iMinHP)
		var iMaxHPText = _format_hp_dots(iMaxHP)
		hpDecimal.SetText(iMinHPText + "/" + iMaxHPText)
		var tsz = hpDecimal.GetTextSize()
		if localeInfo.IsARABIC():
			hpDecimal.SetPosition(120 / 2 + tsz[0] / 2, -13)
		else:
			hpDecimal.SetPosition(130 / 2 - tsz[0] / 2, -13)
		hpDecimal.Show()


# uitarget.py:873 ShowDefaultButton
func ShowDefaultButton():
	isShowButton = true
	showingButtonList.append(buttonDict[localeInfo.Get("TARGET_BUTTON_WHISPER")])
	showingButtonList.append(buttonDict[localeInfo.Get("TARGET_BUTTON_EXCHANGE")])
	showingButtonList.append(buttonDict[localeInfo.Get("TARGET_BUTTON_FIGHT")])
	showingButtonList.append(buttonDict[localeInfo.Get("TARGET_BUTTON_VIEW_EQUIPMENT")])
	showingButtonList.append(buttonDict[localeInfo.Get("TARGET_BUTTON_EMOTION_ALLOW")])
	for button in showingButtonList:
		button.Show()


# uitarget.py:884 HideAllButton
func HideAllButton():
	isShowButton = false
	for button in showingButtonList:
		button.Hide()
	showingButtonList = []


# uitarget.py:890 __ShowButton
func __ShowButton(bName):
	if not buttonDict.has(bName):
		return
	buttonDict[bName].Show()
	showingButtonList.append(buttonDict[bName])


# uitarget.py:898 __HideButton
func __HideButton(bName):
	if not buttonDict.has(bName):
		return
	var button = buttonDict[bName]
	button.Hide()
	var idx = showingButtonList.find(button)
	if idx != -1:
		showingButtonList.remove_at(idx)


# uitarget.py:911 OnWhisper
func OnWhisper():
	if eventWhisper != null:
		eventWhisper.call(nameString)


# uitarget.py:915 OnExchange
func OnExchange():
	net.SendExchangeStartPacket(vid)


# uitarget.py:918 OnPVP
func OnPVP():
	net.SendChatPacket("/pvp %d" % vid)


# uitarget.py:921 OnAppendToMessenger
func OnAppendToMessenger():
	net.SendMessengerAddByVIDPacket(vid)


# uitarget.py:924 OnPartyInvite
func OnPartyInvite():
	net.SendPartyInvitePacket(vid)


# uitarget.py:927 OnPartyExit
func OnPartyExit():
	net.SendPartyExitPacket()


# uitarget.py:930 OnPartyRemove
func OnPartyRemove():
	net.SendPartyRemovePacketVID(vid)


# uitarget.py:933 __OnGuildAddMember
func __OnGuildAddMember():
	net.SendGuildAddMemberPacket(vid)


# uitarget.py:936 __OnDismount
func __OnDismount():
	net.SendChatPacket("/unmount")


# uitarget.py:939 __OnExitObserver
func __OnExitObserver():
	net.SendChatPacket("/observer_exit")


# uitarget.py:942 __OnViewEquipment
func __OnViewEquipment():
	net.SendChatPacket("/view_equip " + str(vid))


# uitarget.py:945 __OnRequestParty
func __OnRequestParty():
	net.SendChatPacket("/party_request " + str(vid))


# uitarget.py:948 __OnDestroyBuilding
func __OnDestroyBuilding():
	net.SendChatPacket("/build d %d" % vid)


# uitarget.py:951 __OnEmotionAllow
func __OnEmotionAllow():
	net.SendChatPacket("/emotion_allow %d" % vid)


# uitarget.py:954 __OnVoteBlockChat
func __OnVoteBlockChat():
	net.SendChatPacket("/vote_block_chat %s" % nameString)


# uitarget.py:958 OnPressEscapeKey
func OnPressEscapeKey():
	OnPressedCloseButton()
	return true


# uitarget.py:962 IsShowButton
func IsShowButton():
	return isShowButton


# uitarget.py:965 RefreshButton
func RefreshButton():
	HideAllButton()

	if chr.INSTANCE_TYPE_BUILDING == chr.GetInstanceType(vid):
		return

	if player.IsPVPInstance(vid) or player.IsObserverMode():
		SetSize(200 + 7 * nameLength, 40)
		UpdatePosition()
		return

	ShowDefaultButton()

	if guild.MainPlayerHasAuthority(guild.AUTH_ADD_MEMBER):
		if not guild.IsMemberByName(nameString):
			if 0 == chr.GetGuildID(vid):
				__ShowButton(localeInfo.Get("TARGET_BUTTON_INVITE_GUILD"))

	if not messenger.IsFriendByName(nameString):
		__ShowButton(localeInfo.Get("TARGET_BUTTON_FRIEND"))

	if player.IsPartyMember(vid):
		__HideButton(localeInfo.Get("TARGET_BUTTON_FIGHT"))
		if player.IsPartyLeader(vid):
			__ShowButton(localeInfo.Get("TARGET_BUTTON_LEAVE_PARTY"))
		elif player.IsPartyLeader(player.GetMainCharacterIndex()):
			__ShowButton(localeInfo.Get("TARGET_BUTTON_EXCLUDE"))
	else:
		if player.IsPartyMember(player.GetMainCharacterIndex()):
			if player.IsPartyLeader(player.GetMainCharacterIndex()):
				__ShowButton(localeInfo.Get("TARGET_BUTTON_INVITE_PARTY"))
		else:
			if chr.IsPartyMember(vid):
				__ShowButton(localeInfo.Get("TARGET_BUTTON_REQUEST_ENTER_PARTY"))
			else:
				__ShowButton(localeInfo.Get("TARGET_BUTTON_INVITE_PARTY"))

		if player.IsRevengeInstance(vid):
			__HideButton(localeInfo.Get("TARGET_BUTTON_FIGHT"))
			__ShowButton(localeInfo.Get("TARGET_BUTTON_AVENGE"))
		elif player.IsChallengeInstance(vid):
			__HideButton(localeInfo.Get("TARGET_BUTTON_FIGHT"))
			__ShowButton(localeInfo.Get("TARGET_BUTTON_ACCEPT_FIGHT"))
		elif player.IsCantFightInstance(vid):
			__HideButton(localeInfo.Get("TARGET_BUTTON_FIGHT"))

		if not player.IsSameEmpire(vid):
			__HideButton(localeInfo.Get("TARGET_BUTTON_INVITE_PARTY"))
			__HideButton(localeInfo.Get("TARGET_BUTTON_FRIEND"))
			__HideButton(localeInfo.Get("TARGET_BUTTON_FIGHT"))

	var distance = player.GetCharacterDistance(vid)
	if distance > EXCHANGE_LIMIT_RANGE:
		__HideButton(localeInfo.Get("TARGET_BUTTON_EXCHANGE"))
		__ArrangeButtonPosition()

	__ArrangeButtonPosition()


# uitarget.py:1031 __ArrangeButtonPosition
func __ArrangeButtonPosition():
	var showingButtonCount = len(showingButtonList)
	var pos = -(showingButtonCount / 2) * 68
	if 0 == showingButtonCount % 2:
		pos += 34

	for button in showingButtonList:
		button.SetPosition(pos, 33)
		pos += 68

	if app.ENABLE_VIEW_TARGET_PLAYER_HP:
		if showingButtonCount <= 2:
			SetSize(maxi(150 + 125, showingButtonCount * 75), 65)
		else:
			SetSize(maxi(150, showingButtonCount * 75), 65)
	else:
		SetSize(maxi(150, showingButtonCount * 75), 65)

	UpdatePosition()


# uitarget.py:1051 OnUpdate
func OnUpdate():
	if isShowButton:
		var exchangeButton = buttonDict[localeInfo.Get("TARGET_BUTTON_EXCHANGE")]
		var distance = player.GetCharacterDistance(vid)
		if distance < 0:
			return
		if exchangeButton.IsShow():
			if distance > EXCHANGE_LIMIT_RANGE:
				RefreshButton()
		else:
			if distance < EXCHANGE_LIMIT_RANGE:
				RefreshButton()
