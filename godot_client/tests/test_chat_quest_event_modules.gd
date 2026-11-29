## Headless test suite for chat, quest, event, eventMgr, cfg, pack, profiler, udp, absData, and CInsultChecker.
extends SceneTree

var _failures: int = 0


class _MockEventHandler extends RefCounted:
	var events: Array = []

	func MakeNextButton(btn_type: int) -> void:
		events.append(["MakeNextButton", btn_type])

	func DoneEvent() -> void:
		events.append(["DoneEvent"])

	func MakeQuestion(count: int) -> void:
		events.append(["MakeQuestion", count])

	func AppendQuestion(text: String, idx: int) -> void:
		events.append(["AppendQuestion", text, idx])

	func OnLeftImage(src: String) -> void:
		events.append(["OnLeftImage", src])

	func OnTopImage(src: String) -> void:
		events.append(["OnTopImage", src])

	func OnBackgroundImage(src: String) -> void:
		events.append(["OnBackgroundImage", src])

	func OnImage(x: int, y: int, src: String) -> void:
		events.append(["OnImage", x, y, src])

	func OnSize(w: int, h: int) -> void:
		events.append(["OnSize", w, h])

	func OnInput() -> void:
		events.append(["OnInput"])

	func FadeOut(speed: float) -> void:
		events.append(["FadeOut", speed])


class _MockInterface extends RefCounted:
	var calls: Array = []

	func RecvQuest(idx: int, qname: String) -> void:
		calls.append(["RecvQuest", idx, qname])

	func BINARY_ClearQuest(idx: int) -> void:
		calls.append(["BINARY_ClearQuest", idx])

	func MakeWhisperButton(char_name: String) -> void:
		calls.append(["MakeWhisperButton", char_name])


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		push_error("FAIL: " + msg)
		_failures += 1


func _run() -> void:
	_test_chat()
	_test_quest()
	_test_event()
	_test_event_mgr()
	_test_cfg()
	_test_pack()
	_test_profiler()
	_test_udp()
	_test_abs_data()
	_test_insult_checker()
	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _test_chat() -> void:
	chat.Clear()
	var set_id: int = chat.CreateChatSet(chat.CHAT_SET_CHAT_WINDOW)
	_check(set_id == chat.CHAT_SET_CHAT_WINDOW, "chat.CreateChatSet returned id")
	chat.SetPosition(set_id, 10, 400)
	chat.SetHeight(set_id, 100)
	chat.SetStep(set_id, 15)
	_check(chat.GetLineStep(set_id) == 15, "chat.GetLineStep == 15")
	chat.SetChatColor(chat.CHAT_TYPE_TALKING, 255, 128, 64)
	chat.SetBoardState(set_id, chat.BOARD_STATE_EDIT)

	chat.AppendChat(chat.CHAT_TYPE_TALKING, "Hello world")
	chat.AppendChat(chat.CHAT_TYPE_INFO, "System info")
	chat.AppendChatWithDelay(chat.CHAT_TYPE_NOTICE, "Delayed notice", 0)
	chat.Update(set_id)
	_check(chat.GetLineCount(set_id) == 3, "chat.GetLineCount == 3 after delayed update")
	_check(chat.GetVisibleLineCount(set_id) >= 1, "chat.GetVisibleLineCount >= 1")

	chat.DisableChatMode(set_id, chat.CHAT_TYPE_INFO)
	_check(chat.GetLineCount(set_id) == 2, "chat.DisableChatMode filters CHAT_TYPE_INFO")
	chat.EnableChatMode(set_id, chat.CHAT_TYPE_INFO)
	_check(chat.GetLineCount(set_id) == 3, "chat.EnableChatMode restores CHAT_TYPE_INFO")
	chat.ToggleChatMode(set_id, chat.CHAT_TYPE_NOTICE)
	_check(chat.GetLineCount(set_id) == 2, "chat.ToggleChatMode toggles CHAT_TYPE_NOTICE")

	var mode_res: Array = chat.GetChatMode(set_id)
	_check(mode_res.size() == 2 and int(mode_res[0]) == 1, "chat.GetChatMode returns [1, bitmask]")

	chat.SetEndPos(set_id, 0.5)
	chat.ArrangeShowingChat(set_id)
	chat.Render(set_id)

	chat.IgnoreCharacter("Spammer")
	_check(chat.IsIgnoreCharacter("Spammer") == 1, "chat.IsIgnoreCharacter == 1 after IgnoreCharacter")
	chat.IgnoreCharacter("Spammer")
	_check(chat.IsIgnoreCharacter("Spammer") == 0, "chat.IsIgnoreCharacter == 0 after toggle")

	chat.CreateWhisper("Alice")
	chat.SetWhisperBoxSize("Alice", 200.0, 100.0)
	chat.SetWhisperPosition("Alice", 1.0)
	chat.AppendWhisper(chat.WHISPER_TYPE_CHAT, "Alice", "Hey there!")
	chat.RenderWhisper("Alice", 50.0, 50.0)
	var mock_iface: _MockInterface = _MockInterface.new()
	chat.InitWhisper(mock_iface)
	_check(mock_iface.calls.size() == 1 and str(mock_iface.calls[0][1]) == "Alice", "chat.InitWhisper calls MakeWhisperButton")
	chat.ClearWhisper("Alice")

	var link_str: String = chat.GetLinkFromHyperlink("link:example.com")
	_check(link_str == "|cffc9c0f1|H|hexample.com|h|r", "chat.GetLinkFromHyperlink formats link")

	chat.Close()
	chat.Clear()


func _test_quest() -> void:
	quest.Clear()
	_check(quest.GetQuestCount() == 0, "quest.GetQuestCount == 0 after Clear")
	quest.Add(42, 99, "Slay Wolves", "Time", 120, "Wolves", 5, "wolf.tga")
	_check(quest.GetQuestCount() == 1, "quest.GetQuestCount == 1 after Add")
	_check(quest.GetQuestIndex(0) == 42, "quest.GetQuestIndex(0) == 42")

	var data: Array = quest.GetQuestData(0)
	_check(data.size() == 6, "quest.GetQuestData returns 6-element array")
	_check(int(data[0]) == 42, "quest data dwIndex == 42")
	_check(str(data[1]) == "Slay Wolves", "quest data title matches")
	_check(int(data[2]) == 6, "quest data category 99 remaps to 6")
	_check(str(data[4]) == "Wolves" and int(data[5]) == 5, "quest data counter matches")

	var last_time: Array = quest.GetQuestLastTime(0)
	_check(last_time.size() == 2 and str(last_time[0]) == "Time" and int(last_time[1]) >= 115, "quest.GetQuestLastTime returns clock name and remaining time")

	quest.Clear()
	_check(quest.GetQuestCount() == 0, "quest.Clear empties quests")


func _test_event() -> void:
	event.Destroy()
	var handler: _MockEventHandler = _MockEventHandler.new()
	var iface: _MockInterface = _MockInterface.new()
	event.SetInterfaceWindow(iface)
	event.SetLeftTimeString("Left: %d")

	var script_str: String = "[COLOR256 r;255|g;0|b;0]Hello[ENTER][/COLOR256][QUESTION Yes|No][WAIT][NEXT][DONE]"
	var idx: int = event.RegisterEventSetFromString(script_str)
	_check(idx >= 0, "event.RegisterEventSetFromString returns valid index")
	event.SetEventHandler(idx, handler)
	event.SetEventSetWidth(idx, 300)
	event.SetRestrictedCount(idx, 30)
	event.SetVisibleLineCount(idx, 10)
	event.SetFontColor(idx, 1.0, 1.0, 1.0, 1.0)

	for _step in 25:
		event.UpdateEventSet(idx, 10, 20)
	_check(event.IsWait(idx) == 1, "event.IsWait == 1 at [WAIT]")
	_check(event.GetLineCount(idx) >= 1, "event.GetLineCount >= 1")
	_check(event.GetTotalLineCount(idx) >= 1, "event.GetTotalLineCount >= 1")

	var saw_question: bool = false
	for ev in handler.events:
		if str(ev[0]) == "MakeQuestion" and int(ev[1]) == 2:
			saw_question = true
	_check(saw_question, "event [QUESTION Yes|No] invoked MakeQuestion(2)")

	event.Skip(idx)
	_check(event.IsWait(idx) == 0, "event.Skip clears wait lock")
	for _step in 10:
		event.UpdateEventSet(idx, 10, 20)

	var saw_done: bool = false
	for ev in handler.events:
		if str(ev[0]) == "DoneEvent":
			saw_done = true
	_check(saw_done, "event [DONE] invoked DoneEvent")

	event.InsertText(idx, "Extra line")
	event.InsertTextInline(idx, "Inline", 40)
	var y_before: int = event.GetEventSetLocalYPosition(idx)
	event.AddEventSetLocalYPosition(idx, 20)
	_check(event.GetEventSetLocalYPosition(idx) == y_before + 20, "event.AddEventSetLocalYPosition adds offset")

	event.SetVisibleStartLine(idx, 1)
	_check(event.GetVisibleStartLine(idx) == 1, "event.GetVisibleStartLine == 1")
	event.RenderEventSet(idx)
	event.EndEventProcess(idx)
	event.SelectAnswer(idx, 0)
	event.QuestButtonClick(1)
	event.ClearEventSet(idx)
	event.Destroy()


func _test_event_mgr() -> void:
	var mgr: CPythonGameEventManager = CPythonGameEventManager.Instance()
	mgr.Clear()
	eventMgr.Update(100.0, 200.0, 0.0)
	eventMgr.SetRequestEventData(true)
	_check(eventMgr.GetRequestEventData() == true, "eventMgr.GetRequestEventData == true")

	var t: CPythonGameEventManager.TEventTable = CPythonGameEventManager.TEventTable.new()
	t.dwID = 7
	t.bType = eventMgr.EVENT_TYPE_EXPERIENCE
	t.startTime = 1704412800 # 2024-01-05 00:00:00 UTC -> day 5
	t.endTime = 1704499200
	t.iValue0 = 50
	t.iValue1 = 100
	t.bCompleted = false
	mgr.AddEventData([t])
	_check(eventMgr.GetDayEventCount(5) == 1, "eventMgr.GetDayEventCount(5) == 1")
	var ev_data: Array = eventMgr.GetEventData(0, 5)
	_check(ev_data.size() == 7 and int(ev_data[0]) == 7 and int(ev_data[1]) == eventMgr.EVENT_TYPE_EXPERIENCE, "eventMgr.GetEventData matches")

	mgr.AddEventReward(eventMgr.EVENT_TYPE_EXPERIENCE, 50011, 3)
	var rew: Array = eventMgr.GetEventRewardData(eventMgr.EVENT_TYPE_EXPERIENCE, 0)
	_check(rew.size() == 2 and int(rew[0]) == 50011 and int(rew[1]) == 3, "eventMgr.GetEventRewardData matches")
	mgr.Clear()


func _test_cfg() -> void:
	var test_file: String = "test_slice2b_cfg.ini"
	cfg.Init(test_file)
	cfg.Set(cfg.SAVE_GENERAL, "test_key", "hello")
	cfg.Set(cfg.SAVE_OPTION, "vol", 75)
	_check(cfg.Get(cfg.SAVE_GENERAL, "test_key", "") == "hello", "cfg.Get returns written string")
	_check(cfg.Get(cfg.SAVE_OPTION, "vol", "0") == "75", "cfg.Get returns written int as string")
	cfg.Remove(cfg.SAVE_GENERAL)
	_check(cfg.Get(cfg.SAVE_GENERAL, "test_key", "fallback") == "fallback", "cfg.Remove erases section")
	var full_path: String = CPythonConfig.Instance().GetFilePath()
	if not full_path.is_empty() and FileAccess.file_exists(full_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(full_path))


func _test_pack() -> void:
	_check(pack.Exist("nonexistent_file_xyz_12345.txt") == 0, "pack.Exist returns 0 for missing file")
	_check(pack.Get("nonexistent_file_xyz_12345.txt") == "", "pack.Get returns empty for missing file")


func _test_profiler() -> void:
	profiler.Clear()
	profiler.Push("test_scope")
	_check(profiler.GetStackDepth() == 1, "profiler.Push increments stack depth")
	profiler.Pop("test_scope")
	_check(profiler.GetStackDepth() == 0, "profiler.Pop decrements stack depth")
	_check(profiler.GetLastDurationUsec("test_scope") >= 0, "profiler records elapsed usec")
	profiler.Clear()


func _test_udp() -> void:
	udp.Enable()
	_check(CPythonNetworkDatagram.Instance().IsEnabled() == true, "udp.Enable enables datagram")
	udp.Disable()
	_check(CPythonNetworkDatagram.Instance().IsEnabled() == false, "udp.Disable disables datagram")
	var pkt: PackedByteArray = CPythonNetworkDatagram.Instance().SendCharacterStatePacket(101, 500, Vector3(1.0, 2.0, 3.0), -45.0, 1, 2)
	_check(pkt.size() == 24 and pkt[0] == CPythonNetworkDatagram.HEADER_CC_STATE_WALKING, "SendCharacterStatePacket builds 24-byte packet")
	CPythonNetworkDatagram.Instance().Destroy()


func _test_abs_data() -> void:
	absData.InitSkill(0, 1, 1)
	var applied: Dictionary = CAbstractData.GetLastAppliedSkills()
	_check(int(applied.get(1, 0)) == 1, "absData.InitSkill sets warrior group 1 slot 1 -> skill 1")
	_check(int(applied.get(101, 0)) == 122, "absData.InitSkill sets support skill slot 101 -> 122")
	_check(int(applied.get(200, 0)) == 151, "absData.InitSkill sets guild passive slot 200 -> 151")


func _test_insult_checker() -> void:
	var checker: CInsultChecker = CInsultChecker.GetSingleton()
	checker.Clear()
	checker.AppendInsult("badword")
	_check(checker.IsInsultIn("hello BADWORD world") == true, "CInsultChecker.IsInsultIn detects case-insensitive insult")
	_check(checker.IsInsultIn("hello clean world") == false, "CInsultChecker.IsInsultIn returns false on clean text")
	var filtered: String = checker.FilterInsult("hello BadWord world")
	_check(filtered == "hello ******* world", "CInsultChecker.FilterInsult masks insult with asterisks")
	checker.Clear()
