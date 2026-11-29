extends SceneTree
## Headless behavioral tests for G5 Social UI modules:
## uiParty, uiGuild, uiUploadMark, uiMessenger.

var _failed: int = 0


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failed += 1
		push_error("FAIL: " + msg)
		print("FAIL: " + msg)


func _run() -> void:
	wndMgr.SetScreenSize(800, 600)
	CWindowManager.Instance().SetResolution(800, 600)
	localeInfo.LoadLocaleData()
	_test_upload_mark()
	_test_party()
	_test_messenger()
	_test_guild()
	messenger.SetMessengerHandler(null)
	var snd: Node = root.get_node_or_null("SoundMgr")
	if snd != null and snd.has_method(&"_exit_tree"):
		snd.call(&"_exit_tree")
	await process_frame
	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 else 1)


func _test_upload_mark() -> void:
	_check(uiUploadMark.MarkItem != null, "uiUploadMark.MarkItem exists")
	_check(uiUploadMark.SymbolItem != null, "uiUploadMark.SymbolItem exists")
	_check(uiUploadMark.PopupDialog != null, "uiUploadMark.PopupDialog exists")
	_check(uiUploadMark.MarkSelectDialog != null, "uiUploadMark.MarkSelectDialog exists")
	_check(uiUploadMark.SymbolSelectDialog != null, "uiUploadMark.SymbolSelectDialog exists")

	var mark_dlg = uiUploadMark.MarkSelectDialog.new()
	var selected = []
	mark_dlg.SAFE_SetSelectEvent(func(fn): selected.append(fn))
	_check(mark_dlg.selectEvent != null, "MarkSelectDialog.SAFE_SetSelectEvent stores callable")
	mark_dlg.Close()

	var sym_dlg = uiUploadMark.SymbolSelectDialog.new()
	sym_dlg.SAFE_SetSelectEvent(func(fn): selected.append(fn))
	_check(sym_dlg.selectEvent != null, "SymbolSelectDialog.SAFE_SetSelectEvent stores callable")
	sym_dlg.Close()


func _test_party() -> void:
	_check(uiParty.PartyMemberInfoBoard != null, "uiParty.PartyMemberInfoBoard exists")
	_check(uiParty.PartyMenu != null, "uiParty.PartyMenu exists")
	_check(uiParty.PartyWindow != null, "uiParty.PartyWindow exists")

	var pw = uiParty.PartyWindow.new()
	_check(pw.partyMenu != null, "PartyWindow creates PartyMenu")
	_check(pw.partyMenuButton != null, "PartyWindow creates partyMenuButton")

	# Toggle party menu
	_check(not pw.partyMenu.IsShow(), "PartyMenu starts hidden")
	pw.OnTogglePartyMenu()
	_check(pw.partyMenu.IsShow(), "PartyMenu shows on toggle")
	pw.OnTogglePartyMenu()
	_check(not pw.partyMenu.IsShow(), "PartyMenu hides on second toggle")

	# Add/link/update/unlink/exit party member
	pw.AddPartyMember(101, "Alice")
	_check(len(pw.partyMemberInfoBoardList) == 1, "AddPartyMember appends board")
	var board = pw.partyMemberInfoBoardList[0]
	_check(board.GetCharacterName() == "Alice", "PartyMemberInfoBoard stores name")
	_check(board.GetCharacterPID() == 101, "PartyMemberInfoBoard stores pid")

	pw.LinkPartyMember(101, 5001)
	_check(board.GetCharacterVID() == 5001, "LinkPartyMember sets vid")
	board.SetCharacterHP(75)
	board.SetAffect(0, 15)
	_check(board.affectValueDict.get(0) == 15, "SetAffect records affect value")
	board.SetCharacterState(uiParty.PartyMemberInfoBoard.MEMBER_BUTTON_NORMAL)

	pw.UnlinkPartyMember(101)
	_check(board.GetCharacterVID() == null, "UnlinkPartyMember clears vid")

	pw.ChangePartyParameter(0)
	pw.ExitParty()
	_check(len(pw.partyMemberInfoBoardList) == 0, "ExitParty clears member boards")
	pw.Destroy()


func _test_messenger() -> void:
	_check(uiMessenger.MessengerItem != null, "uiMessenger.MessengerItem exists")
	_check(uiMessenger.MessengerMemberItem != null, "uiMessenger.MessengerMemberItem exists")
	_check(uiMessenger.MessengerGroupItem != null, "uiMessenger.MessengerGroupItem exists")
	_check(uiMessenger.MessengerFriendItem != null, "uiMessenger.MessengerFriendItem exists")
	_check(uiMessenger.MessengerGuildItem != null, "uiMessenger.MessengerGuildItem exists")
	_check(uiMessenger.MessengerFriendGroup != null, "uiMessenger.MessengerFriendGroup exists")
	_check(uiMessenger.MessengerGuildGroup != null, "uiMessenger.MessengerGuildGroup exists")
	_check(uiMessenger.MessengerFamilyGroup != null, "uiMessenger.MessengerFamilyGroup exists")
	_check(uiMessenger.MessengerWindow != null, "uiMessenger.MessengerWindow exists")

	var mw = uiMessenger.MessengerWindow.new()
	var whispers = []
	mw.SetWhisperButtonEvent(func(target): whispers.append(target))

	# Friend online/offline and whisper
	mw.OnLogin(uiMessenger.FRIEND, "Bob", "Bob")
	var friend_grp = mw.groupList[uiMessenger.FRIEND]
	var bob = friend_grp.FindMember("Bob")
	_check(bob != null and bob.IsOnline(), "Friend Bob is online after OnLogin")
	mw.OnSelectItem(bob)
	mw.OnPressWhisperButton()
	_check(whispers == ["Bob"], "Whisper button invokes whisperButtonEvent with Bob")

	mw.OnLogout(uiMessenger.FRIEND, "Bob", "Bob")
	_check(not bob.IsOnline(), "Friend Bob is offline after OnLogout")
	mw.OnRemoveList(uiMessenger.FRIEND, "Bob")
	_check(friend_grp.FindMember("Bob") == null, "Friend Bob removed by OnRemoveList")

	# Guild online/offline
	mw.OnLogin(uiMessenger.GUILD, 42, "GuildMate")
	var guild_grp = mw.groupList[uiMessenger.GUILD]
	var gm = guild_grp.FindMember(42)
	_check(gm != null and gm.IsOnline(), "GuildMate online after OnLogin")
	mw.OnLogout(uiMessenger.GUILD, 42, "GuildMate")
	_check(not gm.IsOnline(), "GuildMate offline after OnLogout")

	# Lover
	mw.OnAddLover("Juliet", 80)
	_check(mw.familyGroup != null and mw.familyGroup.GetLover() != null, "OnAddLover creates familyGroup and lover")
	mw.OnLoginLover()
	_check(mw.familyGroup.GetLover().IsOnline(), "OnLoginLover sets lover online")
	mw.OnLogoutLover()
	_check(not mw.familyGroup.GetLover().IsOnline(), "OnLogoutLover sets lover offline")
	mw.ClearLoverInfo()
	_check(mw.familyGroup == null, "ClearLoverInfo clears familyGroup")
	mw.Destroy()


func _test_guild() -> void:
	_check(uiGuild.DeclareGuildWarDialog != null, "uiGuild.DeclareGuildWarDialog exists")
	_check(uiGuild.AcceptGuildWarDialog != null, "uiGuild.AcceptGuildWarDialog exists")
	_check(uiGuild.GuildWarScoreBoard != null, "uiGuild.GuildWarScoreBoard exists")
	_check(uiGuild.MouseReflector != null, "uiGuild.MouseReflector exists")
	_check(uiGuild.EditableTextSlot != null, "uiGuild.EditableTextSlot exists")
	_check(uiGuild.CheckBox_ != null, "uiGuild.CheckBox_ exists")
	_check(uiGuild.ChangeGradeNameDialog != null, "uiGuild.ChangeGradeNameDialog exists")
	_check(uiGuild.CommentSlot != null, "uiGuild.CommentSlot exists")
	_check(uiGuild.GuildWindow != null, "uiGuild.GuildWindow exists")
	_check(uiGuild.BuildGuildBuildingWindow != null, "uiGuild.BuildGuildBuildingWindow exists")

	# Utility functions
	_check(uiGuild.GetGVGKey(10, 5) == 5010, "GetGVGKey orders min*1000+max")
	_check(uiGuild.unsigned32(-1) == 0xFFFFFFFF, "unsigned32 masks to 32-bit")

	# GuildWarScoreBoard
	var sb = uiGuild.GuildWarScoreBoard.new()
	sb.Open(1, 2)
	sb.SetScore(1, 2, 15)
	sb.UpdateMemberCount(1, 8, 2, 7)
	_check(sb.allyDataDict["SCORE"] == 15, "GuildWarScoreBoard updates ally score")
	_check(sb.enemyDataDict["MEMBER_COUNT"] == 7, "GuildWarScoreBoard updates enemy member count")

	# GuildWindow lifecycle
	var gw = uiGuild.GuildWindow.new()
	_check(gw.isLoaded == 0, "GuildWindow starts unloaded")
	gw.Destroy()
