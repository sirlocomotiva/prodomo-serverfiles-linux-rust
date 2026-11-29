extends SceneTree
## Headless end-to-end wire-level tests for G5 Quests, Events, Minigames, Dungeon Track, and Rankings UI modules.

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
	_test_quest_dialog()
	_test_event_and_eveniment()
	_test_minigame_and_fish()
	_test_cards()
	_test_dungeon_track()
	_test_dragon_lair_and_ranking()
	_test_world_boss()

	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 else 1)


func _test_quest_dialog() -> void:
	var s := _reset_stream()
	# Verify all 6 classes exist on uiQuest
	_check(uiQuest.ToolTipImageBox != null, "uiQuest.ToolTipImageBox exists")
	_check(uiQuest.QuestCurtain != null, "uiQuest.QuestCurtain exists")
	_check(uiQuest.EventCurtain != null, "uiQuest.EventCurtain exists")
	_check(uiQuest.BarButton != null, "uiQuest.BarButton exists")
	_check(uiQuest.DescriptionWindow != null, "uiQuest.DescriptionWindow exists")
	_check(uiQuest.QuestDialog != null, "uiQuest.QuestDialog exists")

	var idx: int = event.RegisterEventSetFromString("Hello adventurer[WAIT]")
	var dlg = uiQuest.QuestDialog.new(1, idx)
	_check(dlg.skin == 1, "QuestDialog stores skin")
	_check(dlg.board != null, "QuestDialog loads questdialog.py board")

	dlg.MakeQuestion(2)
	dlg.AppendQuestion("Accept", 0)
	dlg.AppendQuestion("Decline", 1)
	_check(dlg.btnAnswer.size() == 2, "QuestDialog creates 2 answer buttons")
	_clear_send(s)
	dlg.ClickAnswerEvent(0)
	var sent := _sent(s)
	_check(sent.size() == Packet.SizeOf("TPacketCGScriptAnswer") and sent[0] == Packet.HEADER_CG_SCRIPT_ANSWER and sent[1] == 0,
		"QuestDialog.ClickAnswerEvent sends CG_SCRIPT_ANSWER(0)")


func _test_event_and_eveniment() -> void:
	var s := _reset_stream()
	_check(uiEvent.KingdomWarScoreBoard != null, "uiEvent.KingdomWarScoreBoard exists")
	_check(uiEvent.EventRewardList != null, "uiEvent.EventRewardList exists")
	_check(uiEvent.EventOverview != null, "uiEvent.EventOverview exists")
	_check(uieveniment.Eveniment != null, "uieveniment.Eveniment exists")

	var ev_wnd = uieveniment.Eveniment.new()
	_clear_send(s)
	ev_wnd.TakeReward()
	_check(_chat_payloads(_sent(s)).has("/give_reward"), "Eveniment.TakeReward sends /give_reward")
	ev_wnd.Close()
	ev_wnd.Destroy()

	var ov = uiEvent.EventOverview.new()
	ov.KingdomWarScore(10, 20, 30)
	_check(ov.wndKingdomWarScoreBoard != null and ov.wndKingdomWarScoreBoard.IsShow(),
		"EventOverview.KingdomWarScore shows KingdomWarScoreBoard")
	ov.Close()
	ov.Destroy()


func _test_minigame_and_fish() -> void:
	_check(uiMiniGame.MiniGameDialog != null, "uiMiniGame.MiniGameDialog exists")
	_check(uiMiniGame.MiniGameWindow != null, "uiMiniGame.MiniGameWindow exists")
	_check(uiMiniGameFishEvent.FishEventGameWaitingPage != null, "FishEventGameWaitingPage exists")
	_check(uiMiniGameFishEvent.FishEventGamePage != null, "FishEventGamePage exists")
	_check(uiMiniGameFishEvent.MiniGameFish != null, "MiniGameFish exists")

	var mg = uiMiniGame.MiniGameWindow.new()
	mg.IntegrationMiniGame(true)
	_check(mg.miniGameDialog != null, "MiniGameWindow creates MiniGameDialog")
	_check(mg.miniGameDialog.buttonDict.has("World Boss"), "MiniGameDialog appends World Boss button")
	mg.Close()
	mg.Destroy()


func _test_cards() -> void:
	var s := _reset_stream()
	_check(uiCards.CardsInfoWindow != null, "uiCards.CardsInfoWindow exists")
	_check(uiCards.CardsWindow != null, "uiCards.CardsWindow exists")
	_check(uiCards.IngameWindow != null, "uiCards.IngameWindow exists")

	var cw = uiCards.CardsWindow.new()
	cw.LoadWindow()
	cw.UpdateCardsInfo(1, 5, 2, 3, 0, 0, 0, 0, 0, 0, 12, 150)
	_check(cw.cards_count.GetText() == "12", "CardsWindow updates cards_count")
	_check(cw.total_points.GetText() == "150", "CardsWindow updates total_points")
	_clear_send(s)
	cw.SetSelectItemSlotEvent(0)
	_check(_chat_payloads(_sent(s)).has("/cards a 0"), "CardsWindow sends /cards a 0")
	cw.Close()
	cw.Destroy()


func _test_dungeon_track() -> void:
	_check(uiDungeonTrack.DungeonManager != null, "uiDungeonTrack.DungeonManager exists")
	_check(uiDungeonTrack.DungeonTrack != null, "uiDungeonTrack.DungeonTrack exists")
	_check(uiDungeonTrack.Dungeon != null, "uiDungeonTrack.Dungeon exists")
	_check(uiDungeonTrack.ScrollBarSpecial != null, "uiDungeonTrack.ScrollBarSpecial exists")
	_check(uiDungeonTrack.MultiTextLine != null, "uiDungeonTrack.MultiTextLine exists")
	_check(uiDungeonTrack.LogWindow != null, "uiDungeonTrack.LogWindow exists")

	_check(uiDungeonTrack.FormatTime(3661) == "01:01:01", "uiDungeonTrack.FormatTime formats HH:MM:SS")
	_check(uiDungeonTrack.NumberToDecimalString(1234567) == "1.234.567", "uiDungeonTrack.NumberToDecimalString formats thousands")

	var dt = uiDungeonTrack.DungeonTrack.new()
	_check(dt.GetCurrentSelectedDungeon() != -1, "DungeonTrack has a selected dungeon")
	dt.Close()
	dt.Destroy()


func _test_dragon_lair_and_ranking() -> void:
	var s := _reset_stream()
	_check(uidragonlairranking.Window_ != null, "uidragonlairranking.Window_ exists")
	var dl = uidragonlairranking.Window_.new()
	dl.LoadWindow()
	dl.Open()
	dl.AddRank(0, "TestGuild", 8, "05:12")
	_check(dl.rankData["NAME"][0].GetText() == "TestGuild", "DragonLairRanking.AddRank sets guild name")
	dl.Close()
	dl.Destroy()

	_check(uiRanking.Rank != null, "uiRanking.Rank exists")
	var rk = uiRanking.Rank.new()
	_clear_send(s)
	rk.Show()
	_check(_chat_payloads(_sent(s)).has("/open_global_rank"), "uiRanking.Rank.Show sends /open_global_rank")
	rk.Close()
	rk.Destroy()


func _test_world_boss() -> void:
	var s := _reset_stream()
	_check(uiWorldBoss.WorldBossRanking != null, "uiWorldBoss.WorldBossRanking exists")
	_check(uiWorldBoss.WorldBoss != null, "uiWorldBoss.WorldBoss exists")
	_check(uiWorldBoss.SecondToColonTypeHMS(3661) == "01:01:01", "uiWorldBoss.SecondToColonTypeHMS formats HH:MM:SS")

	var wb = uiWorldBoss.WorldBoss.new()
	_clear_send(s)
	wb.ClickRewardButton()
	var p := _sent(s)
	_check(p.size() == Packet.SizeOf("TPacketCGWorldBoss") and p[0] == Packet.HEADER_CG_WORLD_BOSS and p[1] == 1,
		"WorldBoss.ClickRewardButton sends CG_WORLD_BOSS reward subheader (1)")
	wb.Close()
	wb.Destroy()
