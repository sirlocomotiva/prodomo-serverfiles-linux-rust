extends SceneTree
## Headless end-to-end wire-level tests for G5 Prodomo Custom UI systems (10 modules).

var _failed: int = 0


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failed += 1
		printerr("FAIL: %s" % msg)


func _reset_stream() -> CPythonNetworkStream:
	var s := CPythonNetworkStream.Instance()
	s.SetSendBufferSize(64 * 1024)
	s.SetSecurityMode(false, PackedByteArray())
	s.m_sendBufInputPos = 0
	s.m_sendBufOutputPos = 0
	return s


func _sent(s: CPythonNetworkStream) -> PackedByteArray:
	return s.m_sendBuf.slice(s.m_sendBufOutputPos, s.m_sendBufInputPos)


func _clear_send(s: CPythonNetworkStream) -> void:
	s.m_sendBufInputPos = 0
	s.m_sendBufOutputPos = 0


func _chat_payloads(raw: PackedByteArray) -> Array:
	var out: Array = []
	var at := 0
	var hdr_sz := Packet.SizeOf("TPacketCGChat")
	while at + hdr_sz <= raw.size():
		if raw[at] != Packet.HEADER_CG_CHAT:
			break
		var pkt_len := raw.decode_u16(at + 1)
		if pkt_len < hdr_sz or at + pkt_len > raw.size():
			break
		out.append(Packet.CString(raw.slice(at + hdr_sz, at + pkt_len)))
		at += pkt_len
	return out

func _run() -> void:
	localeInfo.LoadLocaleData()
	_test_shaman_system()
	_test_casket()
	_test_biologist()
	_test_gift()
	_test_premium_players()
	_test_daily_gift()
	_test_spin_wheel()
	_test_battle_pass()
	_test_reward()
	_test_custom_inventory()

	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 else 1)


func _test_shaman_system() -> void:
	var wnd = uiShamanSystem.ShamanSystemWindow.new()
	wnd.UpdateData("94|25,95|35,111|40")
	wnd.SetPremium(false)
	wnd.SetPremium(true)
	wnd.Show()
	_check(wnd.IsShow(), "ShamanSystemWindow should show")
	_check(wnd.OnPressEscapeKey() == true, "ShamanSystemWindow ESC returns true")
	_check(not wnd.IsShow(), "ShamanSystemWindow closes on ESC")
	wnd.Destroy()


func _test_casket() -> void:
	var s := _reset_stream()
	uiCasket.CHEST_ITEMS.clear()

	var dlg = uiCasket.CasketDialog.new()
	_clear_send(s)
	dlg.LoadItemByVnum(50011)
	_check(_chat_payloads(_sent(s)).has("/fetch_casket_items 50011"), "CasketDialog fetches uncached casket")

	for i in range(6):
		dlg.AddItem(50011, 19 + i, i + 1)
	dlg.LoadItemByVnum(50011)
	_check(dlg.IsShow(), "CasketDialog shows when items cached")
	dlg.__PageForward()
	_check(dlg.__GetCurrentPage() == 4, "CasketDialog advances page by MAX_SHOW")
	dlg.__PageBack()
	_check(dlg.__GetCurrentPage() == 0, "CasketDialog goes back to page 0")
	dlg.Destroy()


func _test_biologist() -> void:
	var s := _reset_stream()
	var bio := CPythonBiologist.Instance()
	bio.Clear()
	bio.SetElements("Orc Tooth", 30, 30006, 10, 71035, 71036)
	bio.SetRewardPoints(1, 2, 3, 10, 20, 30)
	bio.SetTime(120)

	var wnd = uiBiologistRenewal.BiologistWindow.new()
	wnd.Open()
	_check(wnd.IsShow(), "BiologistWindow opens")
	wnd.CreateSelectiveAffect(1)
	wnd.CreateSelectiveAffect(0)
	_clear_send(s)
	wnd.__OnClickAcceptButton()
	var sent := _sent(s)
	_check(sent.size() >= 2 and sent[0] == Packet.HEADER_CG_BIOLOGIST and sent[1] == 1,
		"BiologistWindow sends CG_BIOLOGIST provide material packet")
	# Defect fix: toggling time control iterates 2-element buttonFlowers without OOB
	wnd.__OnClickTimeButtonButton()
	_check(wnd.boardTimeControl.IsShow(), "BiologistWindow shows time control")
	wnd.__OnClickTimeButtonButton()
	_check(not wnd.boardTimeControl.IsShow(), "BiologistWindow hides time control")
	wnd.OnUpdate()
	wnd.Close()
	wnd.Destroy()


func _test_gift() -> void:
	var s := _reset_stream()
	var dlg = uiGift.GiftDialog.new()
	_clear_send(s)
	dlg.Open()
	_check(_chat_payloads(_sent(s)).has("/gift_refresh 1"), "GiftDialog sends /gift_refresh 1")

	constInfo.gift_items = {
		0: {"id": 42, "vnum": 19, "count": 1, "give": "GM", "reason": "Event", "sockets": [0, 0, 0], "attrs": [[0, 0]]},
	}
	dlg.Refresh()
	_check(dlg.GetItemID(0) == 19, "GiftDialog GetItemID returns 19")
	_clear_send(s)
	dlg.OnGet("42")
	_check(_chat_payloads(_sent(s)).has("/gift_get 42"), "GiftDialog sends /gift_get 42")

	var e2 = uiGift.Edit2.new(dlg, "Search", 0, 0, 80, 20)
	_check(e2.GetText() == "Search", "Edit2 initial text")
	e2.OnSetFocus()
	_check(e2.GetText() == "", "Edit2 clears placeholder on focus")
	e2.OnKillFocus()
	_check(e2.GetText() == "Search", "Edit2 restores placeholder on blur")


func _test_premium_players() -> void:
	var wnd = uiPremiumPlayers.PremiumPlayersWindow.new()
	wnd.LoadWindow()
	wnd.Open()
	_check(wnd.IsShow(), "PremiumPlayersWindow opens")
	wnd.__OnClickActivateButton()
	_check(wnd.activateBoard.IsShow(), "PremiumPlayersWindow toggles activateBoard")
	wnd.OnUpdate()

	var rank = uiPremiumPlayers.Ranking.new()
	rank.LoadWindow()
	rank.BindInterfaceClass(wnd)
	constInfo.PREMIUM_PLAYERS_RANKING_LIST = []
	rank.AddRank(1, "Hero")
	rank.Open()
	_check(rank.IsShow(), "PremiumPlayers Ranking opens")
	rank.Close()
	wnd.Close()
	rank.Destroy()
	wnd.Destroy()


func _test_daily_gift() -> void:
	var s := _reset_stream()
	var wnd = uidailygift.DailyGiftWindow.new()
	_clear_send(s)
	wnd.Open()
	var p1 := _sent(s)
	_check(p1.size() >= 2 and p1[0] == Packet.HEADER_CG_DAILY_GIFT and p1[1] == uidailygift.DAILY_GIFT_OPEN,
		"DailyGiftWindow sends CG_DAILY_GIFT OPEN")
	wnd.SetCash(10000)
	wnd.AddItem(1, 1, 19, 1, 0, 0, uidailygift.GIFT_STATUS_COLLECT)
	wnd.AddItem(2, 1, 29, 1, 0, 500, uidailygift.GIFT_STATUS_LOCKED)
	wnd.OnSelectItemSlot(0)
	_clear_send(s)
	wnd.OnCollectItem(0)
	var p2 := _sent(s)
	_check(p2.size() >= 2 and p2[0] == Packet.HEADER_CG_DAILY_GIFT and p2[1] == uidailygift.DAILY_GIFT_COLLECT,
		"DailyGiftWindow sends CG_DAILY_GIFT COLLECT")
	wnd.Close()


func _test_spin_wheel() -> void:
	var s := _reset_stream()
	var wnd = uiSpinWheel.Window_.new()
	wnd.Open()
	wnd.SetSpinData(5)
	_clear_send(s)
	wnd.__ClickSpin()
	_check(_sent(s).is_empty(), "SpinWheel blocks spin when count < 15")
	wnd.SetSpinData(15)
	_clear_send(s)
	wnd.__ClickSpin()
	_check(_chat_payloads(_sent(s)).has("/spin_wheel spin"), "SpinWheel sends /spin_wheel spin at 15")
	wnd.SetSpinReward(50300, 2, "0|50300|2?1|51502|2")

	var info = uiSpinWheel.InfoWindow.new()
	info.Open()
	info.SetPage(1)
	_check(info.IsShow(), "SpinWheel InfoWindow opens")
	info.Close()
	wnd.Destroy()


func _test_battle_pass() -> void:
	var s := _reset_stream()
	var bp := CPythonBattlePass.Instance()
	bp.Destroy()
	var free_arr: Array = []
	var prem_arr: Array = []
	for _i in range(30):
		free_arr.append([19, 2])
		prem_arr.append([29, 1])
	bp.battlePassSettings = {
		"maxDailyMissions": 2,
		"maxWeeklyMissions": 2,
		"endTime": 9999999,
		"rewardsFree": free_arr,
		"rewardsPremium": prem_arr,
	}
	bp.missionMap[1] = {"id": 1, "missionType": 0, "missionSpecific": 0, "maxProgress": 10, "timeInfo": 0, "pointsReward": 500, "name": "Mission 1"}
	bp.missionMap[2] = {"id": 2, "missionType": 1, "missionSpecific": 0, "maxProgress": 10, "timeInfo": 1, "pointsReward": 500, "name": "Mission 2"}
	bp.UpdateBattlePass({"missionID": 1, "progress": 5, "endTime": 0, "type": 0})
	bp.UpdateBattlePass({"missionID": 2, "progress": 5, "endTime": 0, "type": 1})
	bp.SetPoints(15000)
	bp.SetPremium(false)

	var wnd = uiBattlePass.BattlePassWindow.new()
	wnd.SetState(uiBattlePass.BATTLE_PASS_PAGE_MISSIONS)
	wnd.SetState(uiBattlePass.BATTLE_PASS_PAGE_MAIN)
	wnd.SetMainPageIndex(1)
	_check(wnd.mainIndex == 1, "BattlePassWindow switches main page")
	wnd.OnContentButtonUnlock()
	_clear_send(s)
	wnd.__AnswerSelectIncrease(true)
	_check(_chat_payloads(_sent(s)).has("/battle_pass premium 1"), "BattlePassWindow sends premium activation")
	wnd.OnUpdate()
	wnd.Close()
	wnd.Destroy()


func _test_reward() -> void:
	var s := _reset_stream()
	var wnd = uiReward.RewardWindow.new()
	_clear_send(s)
	wnd.Open()
	_check(_chat_payloads(_sent(s)).has("/reward_system update"), "RewardWindow sends /reward_system update")
	wnd.RewardData(true, true, "0?Alice#1?Bob")
	_check(uiReward.global_reward_info[0]["player_name"] == "Alice", "RewardWindow updates global reward player")
	wnd.__SetPage("", 1)
	wnd.RewardData(false, true, "0?1#1?25")
	_check(uiReward.solo_reward_info[1]["value"] == 25, "RewardWindow updates solo reward progress")

	var g = uiReward.Grid.new(3, 2)
	var pos = g.find_blank(1, 2)
	_check(pos == 0 and g.put(pos, 1, 2), "Reward Grid allocates blank slot")

	wnd.Close()
	wnd.Destroy()


func _test_custom_inventory() -> void:
	var s := _reset_stream()
	var wnd = uiCustomInventory.CustomInventoryWindow.new()
	wnd.Show()
	_check(wnd.GetCustomInventoryCatIndex() == 4, "CustomInventoryWindow defaults to category 4")
	wnd.SelectCategory(1)
	_check(wnd.GetCustomInventoryCatIndex() == 1, "CustomInventoryWindow switches to category 1")
	wnd.SetInventoryPage(2)
	_check(wnd.GetInventoryPageIndex() == 2, "CustomInventoryWindow switches to page 2")
	_clear_send(s)
	wnd.SelectCategory(6)
	_check(_chat_payloads(_sent(s)).has("/click_safebox"), "CustomInventoryWindow category 6 requests safebox")
	_clear_send(s)
	wnd.SelectCategory(7)
	_check(_chat_payloads(_sent(s)).has("/click_mall"), "CustomInventoryWindow category 7 requests mall")
	_clear_send(s)
	wnd.SetItems()
	_check(_chat_payloads(_sent(s)).has("/click_sort_special_storage 1"), "CustomInventoryWindow sorts current category")
	wnd.Close()
	wnd.Destroy()
