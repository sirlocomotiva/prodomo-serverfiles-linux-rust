extends SceneTree
## Headless behavioral parity tests for system UI windows & widgets (wave1_ui_sys, 92 rows).
## Run: /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot_client --script res://tests/test_ui_system_windows_parity.gd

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
	var at: int = 0
	var hdr_sz: int = Packet.SizeOf("TPacketCGChat")
	while at + hdr_sz <= raw.size():
		if raw[at] != Packet.HEADER_CG_CHAT:
			break
		var pkt_len: int = raw.decode_u16(at + 1)
		if pkt_len < hdr_sz or at + pkt_len > raw.size():
			break
		out.append(Packet.CString(raw.slice(at + hdr_sz, at + pkt_len)))
		at += pkt_len
	return out


func _settle_hide(wnd: Variant) -> void:
	if wnd != null and wnd.get("hWnd") != null and wnd.hWnd.get("m_sizeAnimation") != null:
		wnd.hWnd.m_sizeAnimation.step(200)


func _set_inv_item(slot: int, vnum: int, count: int = 1, attrs: Array = [], sockets: Array = [], window_type: int = -1) -> void:
	var wtype: int = player.INVENTORY if window_type < 0 else window_type
	var data: Dictionary = {"vnum": vnum, "count": count}
	if attrs.size() > 0:
		var formatted: Array = []
		for a in attrs:
			if a is Dictionary:
				formatted.append(a)
			elif a is Array and a.size() >= 2:
				formatted.append({"bType": int(a[0]), "sValue": int(a[1])})
		data["aAttr"] = formatted
	if sockets.size() > 0:
		data["alSockets"] = sockets
	CPythonPlayer.Instance().SetItemData({"window_type": wtype, "cell": slot}, data)

func _clear_inv_item(slot: int, window_type: int = -1) -> void:
	var wtype: int = player.INVENTORY if window_type < 0 else window_type
	CPythonPlayer.Instance().SetItemData({"window_type": wtype, "cell": slot}, {"vnum": 0, "count": 0})


func _ensure_item_proto_loaded() -> void:
	var im := CItemManager.Instance()
	if im.m_ItemMap.is_empty():
		var locale_path: String = app.GetLocalePath()
		im.LoadItemTable(locale_path + "/item_proto")


func _ensure_mouse_controller() -> void:
	if mouseModule.mouseController == null:
		mouseModule.mouseController = mouseModule.CMouseController.new()


func _run() -> void:
	await process_frame
	wndMgr.SetScreenSize(1024, 768)
	CWindowManager.Instance().SetResolution(1024, 768)
	localeInfo.LoadLocaleData()
	_ensure_item_proto_loaded()
	_ensure_mouse_controller()
	var cd := CInstanceBase.SCreateData.new()
	cd.m_dwVID = 1
	cd.m_dwRace = 0
	cd.m_isMain = true
	CPythonCharacterManager.Instance().CreateInstance(cd)
	CPythonPlayer.Instance().SetMainCharacterIndex(1)

	test_attr67_add()
	test_aura()
	test_biologist_renewal()
	test_cards()
	test_casket()
	test_changelook()
	test_cube()
	test_cube_renewal()
	test_dragon_lair_ranking()
	test_dragon_soul_refine()
	test_dungeon_track()
	test_equipment_dialog()
	test_eveniment()
	test_event_widgets()
	test_gift()
	test_guild_war_and_widgets()
	test_messenger_items_and_groups()
	test_minigame_fish_event()
	test_premium_players()
	test_private_shop_builder()
	test_private_shop_search()
	test_ranking()
	test_refine_element()
	test_sash()
	test_shaman_system()
	test_spin_wheel()
	test_system_gems()

	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 else 1)


# ---------------------------------------------------------------------------
# 1. uiattr67add (2 rows)
# ---------------------------------------------------------------------------
func test_attr67_add() -> void:
	var s := _reset_stream()
	_check(uiAttr67Add.MATERIAL_MAX_COUNT == 10, "uiAttr67Add.MATERIAL_MAX_COUNT == 10")
	_check(is_equal_approx(uiAttr67Add.SUCCESS_PER_MATERIAL, 2.0), "uiAttr67Add.SUCCESS_PER_MATERIAL == 2.0")
	_check(uiAttr67Add.SUPPORT_MAX_COUNT == 5, "uiAttr67Add.SUPPORT_MAX_COUNT == 5")
	_check(uiAttr67Add.ROOT_PATH.length() > 0, "uiAttr67Add.ROOT_PATH non-empty")

	# Prepare inventory: slot 0 = 5-attr weapon (eligible), slot 1 = 2-attr weapon (ineligible),
	# slot 2 = support item 72064 (count 3).
	var five_attrs: Array = [[1, 100], [2, 50], [3, 10], [4, 10], [5, 10], [0, 0], [0, 0]]
	var two_attrs: Array = [[1, 100], [2, 50], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0]]
	_set_inv_item(0, 19, 1, five_attrs)
	_set_inv_item(1, 19, 1, two_attrs)
	_set_inv_item(2, 72064, 3)

	var wnd = uiAttr67Add.Attr67AddWindow.new()
	_check(wnd.is_loaded, "Attr67AddWindow loads script in _init")
	_check(wnd.regist_slot != null and wnd.material_slot != null and wnd.support_slot != null,
		"Attr67AddWindow binds regist/material/support slots")
	_check(wnd.question_button_tooltip != null, "Attr67AddWindow builds question tooltip")

	_check(not wnd.CantAttachToAttrSlot(0), "Attr67AddWindow allows 5-attr item in regist slot")
	_check(wnd.CantAttachToAttrSlot(1), "Attr67AddWindow rejects 2-attr item in regist slot")

	_clear_send(s)
	wnd.Show()
	var p_open := _sent(s)
	_check(wnd.IsShow(), "Attr67AddWindow.Show shows window")
	_check(p_open.size() >= 2 and p_open[0] == Packet.HEADER_CG_ATTR67_ADD and p_open[1] == 1,
		"Attr67AddWindow.Show sends CG_ATTR67_ADD open")

	# Attach eligible item to regist slot via mouseController.
	mouseModule.mouseController.AttachObject(wnd, player.SLOT_TYPE_INVENTORY, 0, 19, 1)
	wnd.SelectEmptyRegistSlot(0)
	_check(wnd.regist_item_inven_pos == 0, "Attr67AddWindow.SelectEmptyRegistSlot stores slot 0")
	_check(not mouseModule.mouseController.isAttached(), "Attr67AddWindow deattaches mouse after regist")

	# Ensure player has material item for material count up/down.
	var mat_vnum: int = wnd.material_item_vnum
	if mat_vnum <= 0:
		mat_vnum = 39070
		wnd.material_item_vnum = mat_vnum
	_set_inv_item(3, mat_vnum, 5)
	wnd.ClickMaterialButton(true)
	wnd.ClickMaterialButton(true)
	_check(wnd.material_item_count == 2, "Attr67AddWindow.ClickMaterialButton increments count to 2")
	_check(is_equal_approx(wnd.total_success_per, 4.0), "Attr67AddWindow computes 4.0%% for 2 materials")
	_check(wnd.material_count_text.GetText() == "2", "Attr67AddWindow updates material_count_text")
	wnd.ClickMaterialButton(false)
	_check(wnd.material_item_count == 1, "Attr67AddWindow.ClickMaterialButton decrements count to 1")

	# Attach support item 72064 (range 72064..72068).
	mouseModule.mouseController.AttachObject(wnd, player.SLOT_TYPE_INVENTORY, 2, 72064, 3)
	wnd.SelectEmptySupportSlot(0)
	_check(wnd.support_item_inven_pos == 2 and wnd.support_item_vnum == 72064 and wnd.support_item_count == 1,
		"Attr67AddWindow.SelectEmptySupportSlot stores support item")
	wnd.ClickSuppotButton(true)
	_check(wnd.support_item_count == 2, "Attr67AddWindow.ClickSuppotButton increments support count")
	wnd.ClickSuppotButton(false)
	_check(wnd.support_item_count == 1, "Attr67AddWindow.ClickSuppotButton decrements support count")

	# Tooltip & question dialog & submit packet.
	wnd.OverInRegistSlot(0)
	wnd.OverInMaterialSlot(0)
	wnd.OverInSupportSlot(0)
	wnd.OverOutItem()
	_check(not wnd.item_tooltip.IsShow(), "Attr67AddWindow.OverOutItem hides tooltip")

	wnd.__ClickAttrAddButton()
	_check(wnd.attr_add_question_dlg.IsShow(), "Attr67AddWindow.__ClickAttrAddButton opens confirmation dialog")
	_clear_send(s)
	wnd.__SendAttr67AddPacket()
	var p_add := _sent(s)
	_check(p_add.size() >= 2 and p_add[0] == Packet.HEADER_CG_ATTR67_ADD,
		"Attr67AddWindow.__SendAttr67AddPacket sends CG_ATTR67_ADD")
	_check(not wnd.IsShow(), "Attr67AddWindow closes after submit")

	# Escape key close.
	wnd.Show()
	_check(wnd.OnPressEscapeKey() == true and not wnd.IsShow(), "Attr67AddWindow ESC closes window")
	wnd.Destroy()

	for slot in range(4):
		_clear_inv_item(slot)


# ---------------------------------------------------------------------------
# 2. uiaura (2 rows)
# ---------------------------------------------------------------------------
func test_aura() -> void:
	var s := _reset_stream()
	_check(uiAura.USE_AURA_WINDOW_LIMIT_RANGE == 1000, "uiAura.USE_AURA_WINDOW_LIMIT_RANGE == 1000")

	var cm := CPythonCharacterManager.Instance()
	var prev_main := cm.GetMainInstancePtr()
	var cd := CInstanceBase.SCreateData.new()
	cd.m_dwVID = 99201
	cd.m_dwRace = 0
	cd.m_stName = "AuraTester"
	cd.m_bType = CInstanceBase.TYPE_PC
	var main_inst: Variant = cm.CreateInstance(cd)
	cm.SetMainInstance(99201)

	var tt = uiToolTip.ItemToolTip.new()
	var wnd = uiAura.AuraWindow.new()
	wnd.SetItemToolTip(tt)
	_check(wnd.toolTipItem == tt, "AuraWindow.SetItemToolTip binds tooltip")

	# Open ABSORB window.
	wnd.Open(player.AURA_WINDOW_TYPE_ABSORB)
	_check(wnd.isLoaded == 1 and wnd.IsShow() and wnd.auraRefineWindowType == player.AURA_WINDOW_TYPE_ABSORB,
		"AuraWindow.Open(ABSORB) loads AuraAbsorbWindow.py")
	wnd.CloseWindow()
	_check(not wnd.IsShow() and wnd.isLoaded == 0, "AuraWindow.CloseWindow resets loaded state")

	# Open GROWTH window.
	wnd.Open(player.AURA_WINDOW_TYPE_GROWTH)
	_check(wnd.isLoaded == 1 and wnd.IsShow() and wnd.auraRefineWindowType == player.AURA_WINDOW_TYPE_GROWTH,
		"AuraWindow.Open(GROWTH) loads AuraRefineWindow.py")
	if wnd.AuraToolTip1 != null:
		wnd.AuraToolTip1.SetText("TestTip")
		wnd.ClearAuraLevelUpWindowToolTip()
		_check(wnd.AuraToolTip1.GetText() == "", "AuraWindow.ClearAuraLevelUpWindowToolTip clears tooltip text")

	wnd.OverInItem(0)
	wnd.OverOutItem()
	_check(not tt.IsShow(), "AuraWindow.OverOutItem hides tooltip")

	# Empty accept sends no CG_AURA packet; Cancel sends subheader 3.
	_clear_send(s)
	wnd.Accept()
	_check(_sent(s).is_empty(), "AuraWindow.Accept with empty slot sends no packet")

	_clear_send(s)
	wnd.Cancel()
	var p_cancel := _sent(s)
	_check(p_cancel.size() == Packet.SizeOf("TPacketCGAura") and p_cancel[0] == Packet.HEADER_CG_AURA and p_cancel[3] == 3,
		"AuraWindow.Cancel sends CG_AURA cancel subheader 3")

	wnd.CloseWindow()
	# Open EVOLVE window.
	wnd.Open(player.AURA_WINDOW_TYPE_EVOLVE)
	_check(wnd.isLoaded == 1 and wnd.auraRefineWindowType == player.AURA_WINDOW_TYPE_EVOLVE,
		"AuraWindow.Open(EVOLVE) opens evolve window")
	wnd.CloseWindow()
	wnd.Destroy()

	if main_inst != null:
		cm.DeleteInstance(99201)
	if prev_main != null:
		cm.SetMainInstance(prev_main.GetVirtualID())


# ---------------------------------------------------------------------------
# 3. uibiologistrenewal (2 rows)
# ---------------------------------------------------------------------------
func test_biologist_renewal() -> void:
	var s := _reset_stream()
	_check(uiBiologistRenewal.dictFlowers[0] == 15 and uiBiologistRenewal.dictFlowers[1] == 45,
		"uiBiologistRenewal.dictFlowers has 15 and 45")
	_check(uiBiologistRenewal.CalculateTimeLeft(3661) == "1h 1m 1s",
		"uiBiologistRenewal.CalculateTimeLeft formats 3661s")
	_check(uiBiologistRenewal.CalculateTimeLeft(0) == "0h 0m 0s",
		"uiBiologistRenewal.CalculateTimeLeft formats 0s")

	var prev_elixir = constInfo.BIOLOGIST_CHECKBOX_ELIXIR
	var prev_book = constInfo.BIOLOGIST_CHECKBOX_BOOK_TIME
	var bio := CPythonBiologist.Instance()
	bio.Clear()
	bio.SetElements("Orc Tooth", 30, 30006, 10, 71035, 71036)
	bio.SetRewardPoints(1, 2, 3, 10, 20, 30)
	bio.SetTime(120)

	var wnd = uiBiologistRenewal.BiologistWindow.new()
	wnd.Open()
	_check(wnd.IsShow(), "BiologistWindow.Open shows window")
	_check(wnd.objectNameValue.GetText().find("Orc Tooth") != -1,
		"BiologistWindow.Refresh sets mission item name")
	_check(wnd.buttonSlot.size() == 3 and wnd.buttonFlowers.size() == 2,
		"BiologistWindow creates 3 affect slots and 2 flower buttons")

	wnd.__CheckBoxChance("ON_CHECK", true)
	wnd.__CheckBoxBookTime("ON_CHECK", true)
	_check(constInfo.BIOLOGIST_CHECKBOX_ELIXIR == true and constInfo.BIOLOGIST_CHECKBOX_BOOK_TIME == true,
		"BiologistWindow checkboxes update constInfo flags")

	wnd.CreateSelectiveAffect(1)
	_check(wnd.buttonSlot[0].IsShow() and wnd.buttonSlot[2].IsShow(),
		"BiologistWindow.CreateSelectiveAffect(1) shows affect buttons")
	wnd.__OnClickSelectAffect(0)
	_check(wnd.dialog_question.IsShow(), "BiologistWindow.__OnClickSelectAffect opens question dialog")
	_clear_send(s)
	wnd.__OnAccept(0)
	_check(_sent(s).size() >= 2 and _sent(s)[0] == Packet.HEADER_CG_BIOLOGIST,
		"BiologistWindow.__OnAccept sends CG_BIOLOGIST chosen affect")
	_check(not wnd.dialog_question.IsShow(), "BiologistWindow.__OnAccept closes question dialog")
	wnd.CreateSelectiveAffect(0)
	_check(not wnd.buttonSlot[0].IsShow(), "BiologistWindow.CreateSelectiveAffect(0) hides affect buttons")

	wnd.__OnClickTimeButtonButton()
	_check(wnd.boardTimeControl.IsShow() and wnd.GetWidth() == 330 + 84,
		"BiologistWindow time button expands panel to 414px")
	wnd.__OnClickFlowersButton(0)
	_check(wnd.dialog_question.IsShow(), "BiologistWindow.__OnClickFlowersButton opens flower confirmation")
	_clear_send(s)
	wnd.__OnAcceptFlowers(0)
	_check(_sent(s).size() >= 2 and _sent(s)[0] == Packet.HEADER_CG_BIOLOGIST,
		"BiologistWindow.__OnAcceptFlowers sends CG_BIOLOGIST decrease time")
	wnd.__OnClickTimeButtonButton()
	_check(not wnd.boardTimeControl.IsShow() and wnd.GetWidth() == 330,
		"BiologistWindow second time button click collapses panel to 330px")

	_clear_send(s)
	wnd.__OnClickAcceptButton()
	_check(_sent(s).size() >= 2 and _sent(s)[0] == Packet.HEADER_CG_BIOLOGIST and _sent(s)[1] == 2,
		"BiologistWindow.__OnClickAcceptButton sends provide material packet")

	wnd.ProvidesMaterialSuccesfully()
	_check(wnd.popup_dialog.IsShow(), "BiologistWindow.ProvidesMaterialSuccesfully opens popup")
	wnd.popup_dialog.Close()
	wnd.ProvidesMaterialFailed()
	_check(wnd.popup_dialog.IsShow(), "BiologistWindow.ProvidesMaterialFailed opens popup")
	wnd.popup_dialog.Close()

	wnd.__OnOverInItem(0)
	wnd.__OnOverInItem(1)
	wnd.__OnOverInItem(2)
	wnd.__OnOverOutItem()
	_check(not wnd.tooltip_item.IsShow(), "BiologistWindow.__OnOverOutItem hides tooltip")
	wnd.OnUpdate()
	var bio_esc: bool = wnd.OnPressEscapeKey()
	_settle_hide(wnd)
	_check(bio_esc == true and not wnd.IsShow(), "BiologistWindow ESC closes window")
	wnd.Destroy()

	constInfo.BIOLOGIST_CHECKBOX_ELIXIR = prev_elixir
	constInfo.BIOLOGIST_CHECKBOX_BOOK_TIME = prev_book
	bio.Clear()


# ---------------------------------------------------------------------------
# 4. uicards (2 rows: CardsInfoWindow, IngameWindow)
# ---------------------------------------------------------------------------
func test_cards() -> void:
	var s := _reset_stream()
	var infoWnd = uiCards.CardsInfoWindow.new()
	_check(infoWnd.titleBar != null and infoWnd.scrollBar != null and infoWnd.startButton != null,
		"CardsInfoWindow loads minigamerumiwaitingpage.py children")
	infoWnd.Open()
	_check(infoWnd.IsShow() and infoWnd.descriptionBox != null, "CardsInfoWindow.Open shows window and DescriptionBox")
	_check(infoWnd.safemode == 1, "CardsInfoWindow starts with safemode=1")

	infoWnd.__OnSafeMode()
	_check(infoWnd.safemode == 0 and not infoWnd.checkButton.IsShow(),
		"CardsInfoWindow.__OnSafeMode toggles off")
	infoWnd.__OnSafeMode()
	_check(infoWnd.safemode == 1 and infoWnd.checkButton.IsShow(),
		"CardsInfoWindow.__OnSafeMode toggles back on")

	infoWnd.OnUpdate()
	infoWnd.OnScroll()
	infoWnd.__OnStartQuestion()
	_check(infoWnd.questionDialog != null and infoWnd.questionDialog.IsShow(),
		"CardsInfoWindow.__OnStartQuestion opens confirmation dialog")

	_clear_send(s)
	infoWnd.__OnStart()
	_settle_hide(infoWnd)
	_check(_chat_payloads(_sent(s)).has("/cards o 1"),
		"CardsInfoWindow.__OnStart sends /cards o 1")
	_check(not infoWnd.IsShow() and infoWnd.descIndex == 0,
		"CardsInfoWindow.__OnStart closes window and clears descIndex")

	infoWnd.Open()
	var cards_esc: bool = infoWnd.OnPressEscapeKey()
	_settle_hide(infoWnd)
	_check(cards_esc == true and not infoWnd.IsShow(),
		"CardsInfoWindow ESC closes window")
	infoWnd.Destroy()

	var ingame = uiCards.IngameWindow.new()
	ingame.LoadWindow()
	_check(ingame.gameButton != null, "uiCards.IngameWindow loads minigamewindowcards.py")
	ingame.__OnClickGame()
	_check(ingame.window != null and ingame.window.IsShow(),
		"uiCards.IngameWindow.__OnClickGame opens CardsInfoWindow")
	ingame.window.Close()
	ingame.window.Destroy()
	ingame.Destroy()


# ---------------------------------------------------------------------------
# 5. uicasket (2 rows)
# ---------------------------------------------------------------------------
func test_casket() -> void:
	var s := _reset_stream()
	var prev_cache: Dictionary = uiCasket.CHEST_ITEMS.duplicate(true)
	uiCasket.CHEST_ITEMS.clear()

	var dlg = uiCasket.CasketDialog.new()
	_clear_send(s)
	dlg.LoadItemByVnum(50011)
	_check(_chat_payloads(_sent(s)).has("/fetch_casket_items 50011"),
		"CasketDialog uncached LoadItemByVnum sends /fetch_casket_items")
	_check(not dlg.IsShow(), "CasketDialog stays hidden before items arrive")

	for i in range(6):
		dlg.AddItem(50011, 19 + i, i + 1)
	_check(uiCasket.CHEST_ITEMS.has(50011) and uiCasket.CHEST_ITEMS[50011].size() == 6,
		"CasketDialog.AddItem caches 6 entries in uiCasket.CHEST_ITEMS")

	dlg.LoadItemByVnum(50011)
	_check(dlg.IsShow() and dlg.__GetPageCount() == 6 and dlg.__GetCurrentPage() == 0,
		"CasketDialog.LoadItemByVnum builds 6 CasketItem cards on page 0")

	dlg.__PageForward()
	_check(dlg.__GetCurrentPage() == 4, "CasketDialog.__PageForward advances by MAX_SHOW (4)")
	dlg.__PageForward()
	_check(dlg.__GetCurrentPage() == 4, "CasketDialog.__PageForward clamps at last page")
	dlg.__PageBack()
	_check(dlg.__GetCurrentPage() == 0, "CasketDialog.__PageBack returns to page 0")
	dlg.__PageBack()
	_check(dlg.__GetCurrentPage() == 0, "CasketDialog.__PageBack clamps at 0")

	# Exercise CasketItem tooltip hover.
	var first_item = dlg.__ActualItems[0]
	first_item.__OverInItem(0)
	first_item.__OverOutItem()
	_check(not first_item.__ItemToolTip.IsShow(), "CasketItem.__OverOutItem hides tooltip")

	# Exercise LoadItem from inventory slot.
	_set_inv_item(0, 50011, 1)
	dlg.LoadItem(0)
	_check(dlg.IsShow() and dlg.__GetPageCount() == 6, "CasketDialog.LoadItem builds from inventory slot")
	_clear_inv_item(0)

	_check(dlg.OnPressEscapeKey() == true and not dlg.IsShow(), "CasketDialog ESC hides dialog")
	dlg.Destroy()
	uiCasket.CHEST_ITEMS = prev_cache


# ---------------------------------------------------------------------------
# 6. uichangelook (2 rows)
# ---------------------------------------------------------------------------
func test_changelook() -> void:
	var s := _reset_stream()
	_check(uichangelook.ChangeLookWindow == uichangelook.Window_,
		"uichangelook.ChangeLookWindow aliases Window_")

	var wnd = uichangelook.Window_.new()
	wnd.LoadWindow()
	_check(wnd.isLoaded == 1 and wnd.slot != null and wnd.accept != null,
		"uichangelook.Window_.LoadWindow loads changelookwindow.py")
	_check(wnd.NumberToMoneyString(0) == "0" and wnd.NumberToMoneyString(1234567) == "1,234,567",
		"uichangelook.Window_.NumberToMoneyString formats thousands")

	var tt = uiToolTip.ItemToolTip.new()
	wnd.SetItemToolTip(tt)
	wnd.Open()
	_check(wnd.IsOpened(), "uichangelook.Window_.IsOpened true after Open")

	_set_inv_item(0, 19, 1)
	_clear_send(s)
	mouseModule.mouseController.AttachObject(wnd, player.SLOT_TYPE_INVENTORY, 0, 19, 1)
	wnd.OnSelectEmptySlot(0)
	_check(not mouseModule.mouseController.isAttached(), "uichangelook.OnSelectEmptySlot deattaches cursor")
	_check(_sent(s).size() > 0, "uichangelook.OnSelectEmptySlot sends changelook add packet")

	_clear_send(s)
	wnd.OnSelectItemSlot(0)
	_check(_sent(s).size() > 0, "uichangelook.OnSelectItemSlot sends changelook remove packet")

	CPythonChangeLook.Instance().AddMaterial(1, 0)
	_clear_send(s)
	wnd.OnAccept()
	_check(_sent(s).size() > 0, "uichangelook.OnAccept sends refine request")

	_clear_send(s)
	_check(wnd.OnPressEscapeKey() == true, "uichangelook.OnPressEscapeKey returns true")
	_check(_sent(s).size() > 0, "uichangelook.OnPressEscapeKey triggers close request")

	wnd.Refresh()
	wnd.OnOverInItem(0)
	wnd.OnOverOutItem()
	wnd.Close()
	_check(not wnd.IsOpened(), "uichangelook.Window_.IsOpened false after Close")
	wnd.Destroy()
	_clear_inv_item(0)


# ---------------------------------------------------------------------------
# 7. uicube (3 rows)
# ---------------------------------------------------------------------------
func test_cube() -> void:
	var s := _reset_stream()
	_check(uiCube.CubeResultWindow != null and uiCube.CubeWindow != null,
		"uiCube exports CubeResultWindow and CubeWindow")

	# CubeResultWindow
	var tt = uiToolTip.ItemToolTip.new()
	var res = uiCube.CubeResultWindow.new()
	res.LoadWindow()
	res.SetItemToolTip(tt)
	res.SetCubeResultItem(27001, 5)
	_check(res.itemVnum == 27001, "CubeResultWindow.SetCubeResultItem sets itemVnum")
	res.Open()
	_check(res.IsShow(), "CubeResultWindow.Open shows window")
	res.__OnOverInItem(0)
	res.__OnOverOutItem()
	_check(not tt.IsShow(), "CubeResultWindow.__OnOverOutItem hides tooltip")
	var esc_called := [false]
	res.eventClose = func() -> void: esc_called[0] = true
	_check(res.OnPressEscapeKey() == true and esc_called[0],
		"CubeResultWindow ESC invokes eventClose")
	res.Close()
	_check(not res.IsShow(), "CubeResultWindow.Close hides window")
	res.Destroy()

	# CubeWindow
	var cw = uiCube.CubeWindow.new()
	cw.LoadWindow()
	cw.SetItemToolTip(tt)
	cw.Open()
	_check(cw.IsShow() and cw.RESULT_SLOT_COUNT == 3, "CubeWindow loads CubeWindow.py with 3 result slots")
	for i in range(5):
		cw.AddCubeResultItem(27001 + i, i + 1)
	_check(cw.GetResultCount() == 5, "CubeWindow.AddCubeResultItem records 5 results")
	cw.AddMaterialInfo(0, 0, 27001, 2)
	_check(cw.cubeMaterialInfos.has(0) and cw.cubeMaterialInfos[0][0].size() == 1,
		"CubeWindow.AddMaterialInfo records recipe material")

	cw.OnRunMouseWheel(-120)
	cw.contentScrollbar.SetPos(1.0)
	cw.OnScrollResultList()
	_check(cw.firstSlotIndex == 2, "CubeWindow.OnScrollResultList scrolls firstSlotIndex to 2")

	cw.__OverInCubeResultSlot(0, 0)
	cw.__OverOutMaterialSlot()
	_check(not tt.IsShow(), "CubeWindow.__OverOutMaterialSlot hides tooltip")

	cw.cubeItemInfo[0] = 3
	_clear_send(s)
	cw.__OnAcceptButtonClick()
	_check(_chat_payloads(_sent(s)).has("/cube make"), "CubeWindow.__OnAcceptButtonClick sends /cube make")

	cw.ClearCubeResultItem()
	_check(cw.GetResultCount() == 0, "CubeWindow.ClearCubeResultItem empties results")
	cw.Close()
	cw.Destroy()


# ---------------------------------------------------------------------------
# 8. uicuberenewal (4 rows: Item, CategoriaItem, SubCategoriaItem, SubCategoriaObjects)
# ---------------------------------------------------------------------------
func test_cube_renewal() -> void:
	var cr := CPythonCubeRenewal.Instance()
	var prev_list: Array = cr.GetList().duplicate(true)
	cr.ClearList()
	cr.ReceiveList({
		"vnum_reward": 19,
		"count_reward": 2,
		"item_reward_stackable": true,
		"vnum_material_1": 27001,
		"count_material_1": 5,
		"vnum_material_2": 0,
		"count_material_2": 0,
		"vnum_material_3": 0,
		"count_material_3": 0,
		"vnum_material_4": 0,
		"count_material_4": 0,
		"vnum_material_5": 0,
		"count_material_5": 0,
		"gold": 50000,
		"percent": 70,
		"category": "WEAPON",
	})
	_set_inv_item(0, 27001, 15) # enough for 3 crafts (15 / 5 = 3)

	var host = uicuberenewal.CubeRenewalWindows.new()
	var get_parent := func(): return host

	# CubeRenewalItem
	var base_item = uicuberenewal.CubeRenewalItem.new(get_parent)
	base_item.AppendIndex(0)
	base_item.SetName("SwordRecipe")
	base_item.SetType(1)
	_check(base_item.GetIndex() == 0 and base_item.GetName() == "SwordRecipe" and base_item.GetType() == 1,
		"CubeRenewalItem stores index, name, type")
	_check(base_item.GetVnumReward() == 19 and base_item.GetCountReward() == 2 and base_item.GetGold() == 50000
		and base_item.GetPorcentaje() == 70 and base_item.GetVnumMaterial(1) == 27001 and base_item.GetCountMaterial(1) == 5,
		"CubeRenewalItem reads recipe dates via uicuberenewal.FReturnInfo")
	base_item.SetCountTotal(3)
	_check(base_item.GetCount() == 3 and base_item.count_total.IsShow() and base_item.count_total.GetText() == "[6]",
		"CubeRenewalItem.SetCountTotal(3) formats count*reward [6]")
	base_item.SetCountTotal(0)
	_check(not base_item.count_total.IsShow(), "CubeRenewalItem.SetCountTotal(0) hides count_total")

	# CubeRenewalCategoriaItem
	var cat = uicuberenewal.CubeRenewalCategoriaItem.new(get_parent)
	cat.SetCategoria(1, "Arme")
	_check(cat.GetIndexCategoria() == 1 and cat.GetName() == "Arme" and cat.GetType() == 1,
		"CubeRenewalCategoriaItem sets category index and name")
	cat.AppendSubCategorias(0)
	_check(cat.GetListSubCategorias().size() == 1, "CubeRenewalCategoriaItem appends SubCategoriaItem")
	var found_sub = cat.FindVnumSubCategoria(19)
	_check(found_sub != null and found_sub.IsSameVnum(19),
		"CubeRenewalCategoriaItem.FindVnumSubCategoria finds reward vnum 19")
	_check(not cat.IsOpen(), "CubeRenewalCategoriaItem starts closed")
	cat.Select()
	_check(cat.IsOpen(), "CubeRenewalCategoriaItem.Select opens category")
	cat.Select()
	_check(not cat.IsOpen(), "CubeRenewalCategoriaItem.Select second call closes category")

	# CubeRenewalSubCategoriaItem
	var sub = cat.GetListSubCategorias()[0]
	_check(sub.GetType() == 2, "CubeRenewalSubCategoriaItem has type 2")
	sub.AppendSubCategoriaObjects(0)
	_check(sub.GetListSubCategoriasObjects().size() == 1,
		"CubeRenewalSubCategoriaItem appends CubeRenewalSubCategoriaObjects")
	var was_open: bool = sub.IsOpen()
	sub.Select()
	_check(sub.IsOpen() != was_open, "CubeRenewalSubCategoriaItem.Select toggles open state")

	# CubeRenewalSubCategoriaObjects
	var obj = sub.GetListSubCategoriasObjects()[0]
	_check(obj.GetType() == 3, "CubeRenewalSubCategoriaObjects has type 3")
	_check(obj.GetName().find("(70%)") != -1, "CubeRenewalSubCategoriaObjects.LoadInfo formats percent")
	_check(obj.GetCount() == 3, "CubeRenewalSubCategoriaObjects.CountTotal computes 3 craftable")
	obj.UpdatePorcentaje()
	_check(obj.GetName().find("%)") != -1, "CubeRenewalSubCategoriaObjects.UpdatePorcentaje updates name")
	obj.SetSelect()
	_check(not bool(obj.button.IsDisable()), "CubeRenewalSubCategoriaObjects.SetSelect disables button (CButton.IsDisable returns m_bEnable Quirk)")
	obj.UnSelect()
	_check(bool(obj.button.IsDisable()), "CubeRenewalSubCategoriaObjects.UnSelect re-enables button")

	host.Close()
	_clear_inv_item(0)
	cr.ClearList()
	for entry in prev_list:
		cr.ReceiveList(entry)


# ---------------------------------------------------------------------------
# 9. uidragonlairranking (2 rows)
# ---------------------------------------------------------------------------
func test_dragon_lair_ranking() -> void:
	_check(uidragonlairranking.Window_ != null, "uidragonlairranking exports Window_")
	var wnd = uidragonlairranking.Window_.new()
	wnd.LoadWindow()
	_check(wnd.isLoaded == 1 and wnd.rankLine.size() == 6,
		"uidragonlairranking.Window_.LoadWindow creates 6 rank lines")
	_check(wnd.rankData["NAME"][5].GetText() == "-",
		"uidragonlairranking initializes bottom self-rank row to '-'")

	wnd.Open()
	_check(wnd.IsOpened(), "uidragonlairranking.Window_.IsOpened true after Open")
	wnd.AddRank(0, "AlphaGuild", 12, "03:45")
	_check(wnd.rankData["ID"][0].GetText() == "1" and wnd.rankData["NAME"][0].GetText() == "AlphaGuild"
		and wnd.rankData["MEMBERS"][0].GetText() == "12" and wnd.rankData["TIME"][0].GetText() == "03:45",
		"uidragonlairranking.AddRank populates row 0")
	wnd.AddRank(5, "SelfGuild", 7, "06:10", 14)
	_check(wnd.rankData["ID"][5].GetText() == "14" and wnd.rankData["NAME"][5].GetText() == "SelfGuild",
		"uidragonlairranking.AddRank applies custom last rank number")

	_check(wnd.OnPressEscapeKey() == true and not wnd.IsOpened(),
		"uidragonlairranking ESC closes window")
	wnd.Destroy()


# ---------------------------------------------------------------------------
# 10. uidragonsoul.DragonSoulRefineWindow (1 row)
# ---------------------------------------------------------------------------
func test_dragon_soul_refine() -> void:
	var s := _reset_stream()
	var wnd = uiDragonSoul.DragonSoulRefineWindow.new()
	_check(wnd.isLoaded == 1 and wnd.currentRefineType == wnd.REFINE_TYPE_GRADE,
		"DragonSoulRefineWindow loads in REFINE_TYPE_GRADE mode")
	_check(wnd.refineSlotLockStartIndex == 1, "DragonSoulRefineWindow grade mode has 1 unlocked refine slot")

	var tt = uiToolTip.ItemToolTip.new()
	wnd.SetItemToolTip(tt)
	wnd.Show()
	_check(wnd.IsShow(), "DragonSoulRefineWindow.Show displays window")

	wnd.__ToggleDownStepButton()
	_check(wnd.currentRefineType == wnd.REFINE_TYPE_STEP and wnd.refineSlotLockStartIndex == 1,
		"DragonSoulRefineWindow switches to REFINE_TYPE_STEP")

	wnd.__ToggleDownStrengthButton()
	_check(wnd.currentRefineType == wnd.REFINE_TYPE_STRENGTH and wnd.refineSlotLockStartIndex == 2,
		"DragonSoulRefineWindow switches to REFINE_TYPE_STRENGTH with 2 unlocked slots")

	wnd.__ToggleDownGradeButton()
	_check(wnd.currentRefineType == wnd.REFINE_TYPE_GRADE, "DragonSoulRefineWindow switches back to GRADE")

	# Pressing DoRefine with empty slot opens popup warning.
	wnd.__PressDoRefineButton()
	_check(wnd.wndPopupDialog.IsShow(), "DragonSoulRefineWindow warns on empty refine slot")
	wnd.wndPopupDialog.Close()

	# RefineSucceed & RefineFail populate result slot from DS inventory.
	_set_inv_item(0, 111000, 1, [], [], player.DRAGON_SOUL_INVENTORY)
	wnd.RefineSucceed(player.DRAGON_SOUL_INVENTORY, 0)
	_check(wnd.resultItemInfo.has(0) and wnd.resultItemInfo[0][1] == 0,
		"DragonSoulRefineWindow.RefineSucceed populates resultItemInfo")
	wnd.RefineFail(net.DS_SUB_HEADER_REFINE_FAIL, player.DRAGON_SOUL_INVENTORY, 0)
	_check(wnd.resultItemInfo.has(0), "DragonSoulRefineWindow.RefineFail updates resultItemInfo")

	_clear_send(s)
	_check(wnd.OnPressEscapeKey() == true and not wnd.IsShow(),
		"DragonSoulRefineWindow ESC closes window")
	_check(_sent(s).size() > 0, "DragonSoulRefineWindow.Close sends DS refine close packet")
	wnd.Destroy()
	_clear_inv_item(0, player.DRAGON_SOUL_INVENTORY)


# ---------------------------------------------------------------------------
# 11. uidungeontrack (7 rows)
# ---------------------------------------------------------------------------
func test_dungeon_track() -> void:
	var s := _reset_stream()
	var track_path: String = "user://%s_track.json" % str(player.GetName())
	var had_track_file: bool = FileAccess.file_exists(track_path)
	var prev_track_text: String = ""
	if had_track_file:
		var rf := FileAccess.open(track_path, FileAccess.READ)
		if rf != null:
			prev_track_text = rf.get_as_text()
			rf.close()
	var prev_dungeon_data: Dictionary = uiDungeonTrack.dungeonData.duplicate(true)
	var prev_cmd = constInfo.dungeonInfoCMD

	# Module-level utilities
	var cloned: Dictionary = uiDungeonTrack.GetCloneDungeonData({"name": "TestTower", "cooldown": 600})
	_check(cloned["name"] == "TestTower" and cloned["cooldown"] == 600 and cloned["showStatus"] == true,
		"uiDungeonTrack.GetCloneDungeonData merges defaults")
	_check(uiDungeonTrack.NumberToDecimalString(1234567) == "1.234.567",
		"uiDungeonTrack.NumberToDecimalString formats dots")
	_check(uiDungeonTrack.FormatTime(3661) == "01:01:01" and uiDungeonTrack.FormatTime(0) == "00:00:00",
		"uiDungeonTrack.FormatTime formats HH:MM:SS")
	_check(uiDungeonTrack.FormatTimeEx(90061).length() > 0 and uiDungeonTrack.FormatTimeEx(0).length() > 0,
		"uiDungeonTrack.FormatTimeEx formats durations")

	# MultiTextLine
	var mtl = uiDungeonTrack.MultiTextLine.new()
	mtl.SetTextRange(16)
	mtl.SetOutline(1)
	mtl.SetPackedFontColor(0xFF00FF00)
	mtl.SetFontColor(1.0, 0.5, 0.2)
	mtl.SetTextType("horizontal#center")
	mtl.SetText("LineOne#LineTwo#LineThree")
	_check(mtl.children.size() == 3 and mtl.children[1].GetLocalPosition()[1] == 16,
		"uiDungeonTrack.MultiTextLine splits '#' into 3 spaced lines")
	mtl.Destroy()

	# ScrollBarSpecial (vertical & horizontal)
	var sb_v = uiDungeonTrack.ScrollBarSpecial.new(false)
	sb_v.SetSize(10, 200)
	sb_v.SetScale(100, 400)
	sb_v.SetStaticScale(40)
	sb_v.Show()
	var sb_cb_val := [-1.0]
	sb_v.SetScrollEvent(func(p) -> void: sb_cb_val[0] = float(p))
	sb_v.SetPosScale(0.5)
	_check(sb_v.GetPos() > 0.0 and sb_v.GetPos() <= 1.0, "ScrollBarSpecial vertical SetPosScale updates GetPos")
	_check(sb_v.OnMouseWheel(-120) == true and sb_cb_val[0] >= 0.0,
		"ScrollBarSpecial.OnMouseWheel fires scrollEvent")

	var sb_h = uiDungeonTrack.ScrollBarSpecial.new(true)
	sb_h.SetSize(200, 10)
	sb_h.SetScale(100, 400)
	sb_h.Show()
	sb_h.SetPos(20)
	_check(sb_h.GetPos() > 0.0, "ScrollBarSpecial horizontal mode computes GetPos")

	# DungeonManager
	var dm = uiDungeonTrack.DungeonManager.new()
	dm.AddDungeon(1093)
	_check(dm.__children.has(1093) and dm.IsShow(), "DungeonManager.AddDungeon registers boss 1093")
	dm.OnUpdate()
	_check(dm.GetHeight() > 0, "DungeonManager.OnUpdate lays out active notification")
	dm.__Click("", 1093)
	dm.__leftTime[1093] = app.GetTime() - 1.0
	dm.OnUpdate()
	_check(not dm.__children.has(1093) and not dm.IsShow(),
		"DungeonManager.OnUpdate removes expired notification and hides")
	dm.Destroy()

	# DungeonTrack + Dungeon + LogWindow
	var dt = uiDungeonTrack.DungeonTrack.new()
	dt.Open()
	_check(dt.IsShow(), "DungeonTrack.Open displays window")
	dt.__ClickDungeon("", 2598)
	_check(dt.GetCurrentSelectedDungeon() == 2598, "DungeonTrack.__ClickDungeon selects 2598")
	var alarm_before: bool = uiDungeonTrack.dungeonData[2598]["alarm"]
	dt.__ClickCheckBox()
	_check(uiDungeonTrack.dungeonData[2598]["alarm"] != alarm_before,
		"DungeonTrack.__ClickCheckBox toggles alarm")
	dt.__ClickQuest("WARP")
	_check(constInfo.dungeonInfoCMD == "WARP#2598", "DungeonTrack.__ClickQuest sets dungeonInfoCMD")

	_clear_send(s)
	dt.__ShopBtn()
	_check(_chat_payloads(_sent(s)).has("/open_shop 1003"), "DungeonTrack.__ShopBtn sends /open_shop 1003")

	# Individual Dungeon card operations
	var card = dt.__children["dungeonBtnDict"]["2598btn"]
	_check(card.GetShowStatus() == true, "Dungeon.GetShowStatus starts true")
	var old_idx: int = card.GetIndex()
	card.__BackBtn()
	_check(card.GetIndex() != old_idx or old_idx == 0, "Dungeon.__BackBtn updates list index")
	card.__NextBtn()
	card.__ShowBtn()
	_check(card.GetShowStatus() == false, "Dungeon.__ShowBtn sets showStatus false")
	dt.__ClearBtn()
	_check(card.GetShowStatus() == true, "DungeonTrack.__ClearBtn restores showStatus true")
	card.OnUpdate()
	dt.OnMouseWheel(-120)

	# LogWindow via __ClickRank + LoadServerData
	_clear_send(s)
	dt.__ClickRank(0)
	var lw = dt.__children["logManager"]
	_check(lw != null and lw.IsShow(), "DungeonTrack.__ClickRank opens LogWindow")
	_check(_chat_payloads(_sent(s)).has("/dungeon_info rank 2598 0"),
		"LogWindow.Open requests /dungeon_info rank 2598 0")
	lw.OnUpdate()
	_check(lw.__children["loadingImageRotation"] == 10, "LogWindow.OnUpdate rotates loading spinner")
	dt.LoadServerData(2598, 0, "Alice|15|95#Bob|10|90")
	_check(lw.__children["listBox"].GetItemCount() == 2 and not lw.__children["loadingImage"].IsShow(),
		"LogWindow.LoadServerData parses 2 LogItems and hides spinner")
	lw.OnMouseWheel(-120)
	_check(lw.OnPressEscapeKey() == true and not lw.IsShow(), "LogWindow ESC closes")

	_check(dt.OnPressEscapeKey() == true and not dt.IsShow(), "DungeonTrack ESC closes")
	dt.Destroy()

	# Restore dungeonData and track.json
	uiDungeonTrack.dungeonData = prev_dungeon_data
	constInfo.dungeonInfoCMD = prev_cmd
	if had_track_file:
		var wf := FileAccess.open(track_path, FileAccess.WRITE)
		if wf != null:
			wf.store_string(prev_track_text)
			wf.close()
	elif FileAccess.file_exists(track_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(track_path))


# ---------------------------------------------------------------------------
# 12. uiequipmentdialog (3 rows)
# ---------------------------------------------------------------------------
func test_equipment_dialog() -> void:
	_check(uiEquipmentDialog.CostumeEquipmentDialog != null and uiEquipmentDialog.EquipmentDialog != null,
		"uiEquipmentDialog exports CostumeEquipmentDialog and EquipmentDialog")

	var tt = uiToolTip.ItemToolTip.new()
	var dlg = uiEquipmentDialog.EquipmentDialog.new()
	dlg.SetItemToolTip(tt)
	var closed_vid := [-1]
	dlg.SetCloseEvent(func(v) -> void: closed_vid[0] = int(v))

	dlg.Open(777)
	_check(dlg.IsShow() and dlg.vid == 777, "EquipmentDialog.Open shows window for VID 777")
	_check(dlg.wndCostumeEquipment != null and dlg.wndCostumeEquipment.IsShow(),
		"EquipmentDialog.Open shows CostumeEquipmentDialog")
	_check(not dlg.wndCostumeEquipment.IsOpenedCostumeEquipment() and dlg.wndCostumeEquipment.GetWidth() == 10,
		"CostumeEquipmentDialog starts collapsed at width 10")

	dlg.SetEquipmentDialogItem(0, 19, 1, 0, 0)
	dlg.SetEquipmentDialogSocket(0, 0, 28030)
	dlg.SetEquipmentDialogAttr(0, 0, 1, 500)
	dlg.SetEquipmentDialogItem(11, 41001, 1, 0, 0) # costume slot
	_check(dlg.itemDataDict.has(0) and dlg.itemDataDict[0][0] == 19,
		"EquipmentDialog.SetEquipmentDialogItem stores item data")

	dlg.wndCostumeEquipment.OpenCostumeEquipment()
	_check(dlg.wndCostumeEquipment.IsOpenedCostumeEquipment()
		and dlg.wndCostumeEquipment.GetWidth() == dlg.wndCostumeEquipment.ORIGINAL_WIDTH,
		"CostumeEquipmentDialog.OpenCostumeEquipment expands to ORIGINAL_WIDTH")
	dlg.OnMoveWindow(200, 150)
	var base_pos: Array = dlg.wndCostumeEquipment.GetBasePosition()
	_check(base_pos.size() == 2, "CostumeEquipmentDialog.GetBasePosition returns [x, y]")
	dlg.wndCostumeEquipment.CloseCostumeEquipment()
	_check(not dlg.wndCostumeEquipment.IsOpenedCostumeEquipment(),
		"CostumeEquipmentDialog.CloseCostumeEquipment collapses panel")

	dlg.OverInItem(0)
	_check(tt.IsShow(), "EquipmentDialog.OverInItem shows tooltip")
	dlg.OverOutItem()
	_check(not tt.IsShow(), "EquipmentDialog.OverOutItem hides tooltip")

	var eq_esc: bool = dlg.OnPressEscapeKey()
	_settle_hide(dlg)
	_check(eq_esc == true and not dlg.IsShow() and closed_vid[0] == 777,
		"EquipmentDialog ESC closes and invokes closeEvent with VID")
	dlg.Destroy()


# ---------------------------------------------------------------------------
# 13. uieveniment (2 rows)
# ---------------------------------------------------------------------------
func test_eveniment() -> void:
	var s := _reset_stream()
	_check(uieveniment.Eveniment != null, "uieveniment exports Eveniment")

	var prev_drop: Dictionary = constInfo.drop_letters.duplicate(true)
	var prev_vnums: int = constInfo.vnums_letters
	constInfo.drop_letters = {0: {"iVnum": 27001, "iCount": 5}, 1: {"iVnum": 27002, "iCount": 3}}
	constInfo.vnums_letters = 2

	var wnd = uieveniment.Eveniment.new()
	_check(wnd.LITERE == 6 and wnd.VNUM_LITERE.size() == 6, "Eveniment has 6 letter vnums")
	_check(wnd.GetVnum(0) == 27001 and wnd.GetCount(0) == 5,
		"Eveniment.GetVnum/GetCount reads constInfo.drop_letters")
	wnd.AddDropLetters(0, 0, 30216, 2)
	_check(wnd.dropletter == [30216, 2], "Eveniment.AddDropLetters stores [vnum, count]")

	wnd.Show()
	_check(wnd.IsShow(), "Eveniment.Show displays window")
	_clear_send(s)
	wnd.TakeReward()
	_check(_chat_payloads(_sent(s)).has("/give_reward"), "Eveniment.TakeReward sends /give_reward")

	wnd.OverInItem(0)
	wnd.OverInItemFromReward(0)
	wnd.OverOutItem()
	_check(not wnd.tooltipItem.IsShow(), "Eveniment.OverOutItem hides tooltip")

	var ev_esc: bool = wnd.OnPressEscapeKey()
	_settle_hide(wnd)
	_check(ev_esc == true and not wnd.IsShow(), "Eveniment ESC closes window")
	wnd.Destroy()

	constInfo.drop_letters = prev_drop
	constInfo.vnums_letters = prev_vnums


# ---------------------------------------------------------------------------
# 14. uievent (2 rows: KingdomWarScoreBoard, EventRewardList)
# ---------------------------------------------------------------------------
func test_event_widgets() -> void:
	var s := _reset_stream()
	var kws = uiEvent.KingdomWarScoreBoard.new()
	kws.UpdateScore(12, 34, 56)
	_check(kws.ShinsooScoreText.GetText().find("12") != -1
		and kws.ChunjoScoreText.GetText().find("34") != -1
		and kws.JinnoScoreText.GetText().find("56") != -1,
		"KingdomWarScoreBoard.UpdateScore renders all three empire scores")
	kws.Hide()

	var overview = uiEvent.EventOverview.new()
	overview.Show()
	var rl = uiEvent.EventRewardList.new(overview)
	rl.SetEventText("18:00 - 20:00")
	rl.SetEventButtonText("Boss Event")
	_check(rl.eventDurationText.GetText() == "18:00 - 20:00",
		"EventRewardList.SetEventText sets duration text")
	rl.SetRewardItemSlot(eventMgr.EVENT_TYPE_BOSS)
	_check(rl.eventType == eventMgr.EVENT_TYPE_BOSS,
		"EventRewardList.SetRewardItemSlot stores eventType")

	_clear_send(s)
	rl.OpenEventDescription()
	_check(not overview.IsShow(), "EventRewardList.OpenEventDescription closes overview")
	_check(_sent(s).size() > 0, "EventRewardList.OpenEventDescription sends event quest request")

	rl.OverInItem(0)
	rl.OverOutItem()
	overview.Destroy()


# ---------------------------------------------------------------------------
# 15. uigift (3 rows: ui.uigift, GiftDialog, Edit2)
# ---------------------------------------------------------------------------
func test_gift() -> void:
	var s := _reset_stream()
	_check(uiGift.GiftDialog != null and uiGift.Edit2 != null,
		"uiGift exports GiftDialog and Edit2")

	var prev_gifts: Dictionary = constInfo.gift_items.duplicate(true)
	constInfo.gift_items = {
		0: {"id": 42, "vnum": 19, "count": 1, "look": 0, "sockets": [0, 0, 0], "attrs": [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0]], "give": "GM", "reason": "Reward"},
		1: {"id": 43, "vnum": 1, "count": 50000, "look": 0, "sockets": [0, 0, 0], "attrs": [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0]], "give": "GM", "reason": "Yang"},
	}

	var dlg = uiGift.GiftDialog.new()
	_clear_send(s)
	dlg.Open()
	_check(dlg.IsShow() and dlg.UI["board"].IsShow(), "GiftDialog.Open shows board")
	_check(_chat_payloads(_sent(s)).has("/gift_refresh 1"), "GiftDialog.Open sends /gift_refresh 1")

	_check(dlg.GetItemID(0) == 19 and dlg.GetItemCount(0) == 1 and dlg.GetItemTransmutation(0) == 0,
		"GiftDialog getters read constInfo.gift_items")
	dlg.Refresh()
	dlg.pageNum = 3
	dlg.OnUpdate()
	_check(dlg.UI["pageSlot"].GetText() == "1 - 3", "GiftDialog.OnUpdate formats page counter")

	_clear_send(s)
	dlg.PrepPage(1)
	_check(dlg.pageCur == 2 and _chat_payloads(_sent(s)).has("/gift_refresh 2"),
		"GiftDialog.PrepPage(1) advances to page 2")
	dlg.PrepPage(-1)
	_check(dlg.pageCur == 1, "GiftDialog.PrepPage(-1) returns to page 1")
	dlg.PrepPage(-1)
	_check(dlg.pageCur == 1, "GiftDialog.PrepPage(-1) clamps at page 1")

	dlg.OverInItem(0)
	dlg.OverInItem(1)
	dlg.OverOutItem()
	_check(not dlg.tooltipItem.IsShow(), "GiftDialog.OverOutItem hides tooltip")

	dlg.Get(0)
	_check(dlg.pop != null and dlg.pop.IsShow(), "GiftDialog.Get opens claim question dialog")
	_clear_send(s)
	dlg.OnGet("42")
	_check(_chat_payloads(_sent(s)).has("/gift_get 42"), "GiftDialog.OnGet sends /gift_get 42")

	dlg.GetAll()
	_check(dlg.pop != null and dlg.pop.IsShow(), "GiftDialog.GetAll opens claim-all dialog")
	dlg.UnselectItemSlot(0)
	_check(dlg.pop == null, "GiftDialog.UnselectItemSlot dismisses popup")

	dlg.PopupMessage("Test notice")
	_check(dlg.pop != null and dlg.pop.IsShow(), "GiftDialog.PopupMessage opens popup")
	dlg.__OnClosePopupDialog()

	dlg.Clear()
	_check(constInfo.gift_items.is_empty(), "GiftDialog.Clear empties gift_items")
	_check(dlg.OnPressEscapeKey() == true and not dlg.IsShow(), "GiftDialog ESC closes")

	# Edit2 placeholder focus/blur widget
	var host := ui.Board.new()
	host.SetSize(200, 60)
	var ed = uiGift.Edit2.new(host, "SearchHere", 10, 10, 100, 18)
	_check(ed.GetText() == "SearchHere", "Edit2 initializes with placeholder text")
	ed.SetFocus()
	_check(ed.GetText() == "", "Edit2.OnSetFocus clears placeholder text")
	ed.SetText("Alice")
	ed.OnKillFocus()
	_check(ed.GetText() == "Alice", "Edit2.OnKillFocus keeps non-empty input")
	ed.SetFocus()
	ed.SetText("")
	ed.OnKillFocus()
	_check(ed.GetText() == "SearchHere", "Edit2.OnKillFocus restores placeholder when empty")
	host.Hide()

	constInfo.gift_items = prev_gifts


# ---------------------------------------------------------------------------
# 16. uiguild (9 rows)
# ---------------------------------------------------------------------------
func test_guild_war_and_widgets() -> void:
	var s := _reset_stream()

	# DeclareGuildWarDialog
	var decl = uiGuild.DeclareGuildWarDialog.new()
	decl.Open()
	_check(decl.IsShow(), "DeclareGuildWarDialog.Open displays dialog")
	decl.SetTitle("Declare War")
	decl.SetMaxLength(16)
	decl.__OnClickTypeButtonWarp()
	_check(decl.GetType() == 1, "DeclareGuildWarDialog Warp button selects type 1")
	decl.__OnClickTypeButtonCTF()
	_check(decl.GetType() == 2, "DeclareGuildWarDialog CTF button selects type 2")
	decl.__OnClickTypeButtonNormal()
	_check(decl.GetType() == 0, "DeclareGuildWarDialog Normal button selects type 0")
	decl.inputValue.SetText("EnemyGuild")
	_check(decl.GetText() == "EnemyGuild", "DeclareGuildWarDialog.GetText reads input")
	_clear_send(s)
	decl.__OnOK()
	_check(_chat_payloads(_sent(s)).has("/war EnemyGuild 0"),
		"DeclareGuildWarDialog.__OnOK sends /war EnemyGuild 0")
	_check(not decl.IsShow(), "DeclareGuildWarDialog closes after OK")

	# AcceptGuildWarDialog
	var acc = uiGuild.AcceptGuildWarDialog.new()
	acc.Open("RivalGuild", 2)
	_check(acc.IsShow() and acc.GetGuildName() == "RivalGuild" and acc.GetText() == "RivalGuild" and acc.GetType() == 2,
		"AcceptGuildWarDialog.Open populates rival guild name and warType 2")
	acc.__OnClickTypeButtonNormal()
	_check(acc.GetType() == 2, "AcceptGuildWarDialog keeps incoming warType locked on button click")
	acc.Close()
	_settle_hide(acc)
	_check(not acc.IsShow(), "AcceptGuildWarDialog.Close hides dialog")

	# GuildWarScoreBoard
	var sb = uiGuild.GuildWarScoreBoard.new()
	sb.Open(10, 20)
	_check(sb.IsShow() and sb.allyGuildID == 10 and sb.enemyGuildID == 20,
		"GuildWarScoreBoard.Open shows scoreboard for guilds 10 and 20")
	sb.SetScore(10, 20, 55)
	sb.SetScore(20, 10, 30)
	_check(sb.allyDataDict["SCORE"] == 55 and sb.enemyDataDict["SCORE"] == 30,
		"GuildWarScoreBoard.SetScore updates ally and enemy scores")
	_check(sb.allyDataDict["TEXT"].GetText().find("55") != -1,
		"GuildWarScoreBoard renders score in text line")
	var w_before: int = sb.GetWidth()
	sb.UpdateMemberCount(10, 8, 20, 6)
	_check(sb.allyDataDict["TEXT"].GetText().find("(8)") != -1 and sb.GetWidth() > w_before,
		"GuildWarScoreBoard.UpdateMemberCount shows member counts and widens board")
	sb.Hide()

	# MouseReflector
	var parent_win := ui.Window_.new()
	parent_win.SetSize(200, 100)
	var refl = uiGuild.MouseReflector.new(parent_win)
	refl.SetSize(40, 20)
	_check(refl.isDown == false, "MouseReflector starts up")
	refl.Down()
	_check(refl.isDown == true, "MouseReflector.Down sets isDown true")
	refl.OnRender()
	refl.Up()
	_check(refl.isDown == false, "MouseReflector.Up resets isDown false")

	# EditableTextSlot
	var ets = uiGuild.EditableTextSlot.new(parent_win, 5, 5)
	ets.SetText("Leader")
	_check(ets.textLine.GetText() == "Leader", "EditableTextSlot.SetText updates textLine")
	var ets_arg := [-1]
	ets.SetEvent(func(a) -> void: ets_arg[0] = int(a), 7)
	ets.OnMouseOverIn()
	_check(ets.mouseReflector.IsShow(), "EditableTextSlot hover shows MouseReflector")
	ets.OnMouseLeftButtonDown()
	_check(ets.mouseReflector.isDown, "EditableTextSlot mouse down depresses reflector")
	ets.OnMouseLeftButtonUp()
	_check(ets_arg[0] == 7 and not ets.mouseReflector.isDown,
		"EditableTextSlot mouse up fires event with arg 7")
	ets.OnMouseOverOut()
	_check(not ets.mouseReflector.IsShow(), "EditableTextSlot mouse out hides reflector")
	ets.Disable()
	ets_arg[0] = -1
	ets.OnMouseLeftButtonUp()
	_check(ets_arg[0] == -1, "EditableTextSlot.Disable suppresses click events")

	# CheckBox (uiGuild.CheckBox_)
	var cb_clicks := [0]
	var gcb = uiGuild.CheckBox_.new(parent_win, 5, 30, func() -> void: cb_clicks[0] += 1)
	_check(not gcb.image.IsShow(), "uiGuild.CheckBox_ starts unchecked")
	gcb.SetCheck(true)
	_check(gcb.image.IsShow(), "uiGuild.CheckBox_.SetCheck(true) shows check image")
	gcb.SetCheck(false)
	_check(not gcb.image.IsShow(), "uiGuild.CheckBox_.SetCheck(false) hides check image")
	gcb.OnMouseOverIn()
	gcb.OnMouseLeftButtonDown()
	gcb.OnMouseLeftButtonUp()
	gcb.OnMouseOverOut()
	_check(cb_clicks[0] == 1, "uiGuild.CheckBox_ click fires callback once")
	gcb.Disable()
	gcb.OnMouseLeftButtonUp()
	_check(cb_clicks[0] == 1, "uiGuild.CheckBox_.Disable blocks further clicks")

	# ChangeGradeNameDialog
	var cgnd = uiGuild.ChangeGradeNameDialog.new()
	ui.UILayoutLoader.new().LoadScriptFile(cgnd, "uiscript/changegradenamedialog.py")
	cgnd.gradeNameSlot = cgnd.GetChild("GradeNameValue")
	cgnd.SetGradeNumber(3)
	_check(cgnd.GetGradeNumber() == 3, "ChangeGradeNameDialog stores grade number")
	cgnd.Open()
	_check(cgnd.IsShow() and cgnd.GetGradeName() == "", "ChangeGradeNameDialog.Open clears text and shows")
	cgnd.gradeNameSlot.SetText("Officer")
	_check(cgnd.GetGradeName() == "Officer", "ChangeGradeNameDialog.GetGradeName reads slot")
	_check(cgnd.OnPressEscapeKey() == true and not cgnd.IsShow(), "ChangeGradeNameDialog ESC closes")

	# CommentSlot
	var cslot = uiGuild.CommentSlot.new()
	cslot.SetText("Short comment")
	_check(cslot.slotSimpleText.GetText() == "Short comment", "CommentSlot keeps short text intact")
	cslot.OnMouseOverIn()
	_check(not cslot.bar.IsShow(), "CommentSlot short text does not pop full overlay on hover")
	var long_txt: String = "This is a very long guild board comment exceeding thirty five characters"
	cslot.SetText(long_txt)
	_check(cslot.slotSimpleText.GetText().ends_with("..."), "CommentSlot truncates text > 35 chars")
	cslot.OnMouseOverIn()
	_check(cslot.bar.IsShow() and cslot.slotFullText.IsShow(),
		"CommentSlot hover expands bar and full text for long comment")
	cslot.OnMouseOverOut()
	_check(not cslot.bar.IsShow() and not cslot.slotFullText.IsShow(),
		"CommentSlot mouse out hides expanded overlay")

	# BuildGuildBuildingWindow
	var prev_buildings: Array = uiGuild.BUILDING_DATA_LIST.duplicate(true)
	uiGuild.BUILDING_DATA_LIST = [
		{
			"TYPE": "HEADQUARTER",
			"VNUM": 14001,
			"LOCAL_NAME": "Main Hall",
			"PRICE": 20000000,
			"MATERIAL": [10, 20, 30],
			"X_ROT_LIMIT": 0.0,
			"Y_ROT_LIMIT": 0.0,
			"Z_ROT_LIMIT": 360.0,
			"SHOW": true,
		},
	]
	var bgbw = uiGuild.BuildGuildBuildingWindow.new()
	_check(bgbw.categoryList.GetItemCount() == 3,
		"BuildGuildBuildingWindow populates 3 building categories")
	bgbw.categoryList.SelectItem(0)
	bgbw.__OnSelectCategory()
	_check(bgbw.buildingList.GetItemCount() == 1,
		"BuildGuildBuildingWindow.__OnSelectCategory lists HEADQUARTER building")
	bgbw.__SetBuildingData(uiGuild.BUILDING_DATA_LIST[0])
	_check(bgbw.needMoney == 20000000 and bgbw.needStoneCount == 10
		and bgbw.needLogCount == 20 and bgbw.needPlywoodCount == 30,
		"BuildGuildBuildingWindow.__SetBuildingData records price & materials")
	bgbw.SetBuildingPosition(100.0, 200.0, 10.0)
	_check(bgbw.posValueX.GetText() == "100" and bgbw.posValueY.GetText() == "200",
		"BuildGuildBuildingWindow.SetBuildingPosition updates position texts")
	bgbw.ctrlRotationZ.SetSliderPos(0.75)
	bgbw.__OnChangeRotation()
	_check(is_equal_approx(bgbw.rot_z, 90.0), "BuildGuildBuildingWindow.__OnChangeRotation updates rot_z")
	_check(not bgbw.IsPositioningMode() and not bgbw.IsPreviewMode(),
		"BuildGuildBuildingWindow starts in MODE_VIEW")
	_check(bgbw.OnPressEscapeKey() == true and not bgbw.IsShow(),
		"BuildGuildBuildingWindow ESC closes window")
	uiGuild.BUILDING_DATA_LIST = prev_buildings
	parent_win.Hide()


# ---------------------------------------------------------------------------
# 17. uimessenger (6 rows)
# ---------------------------------------------------------------------------
func test_messenger_items_and_groups() -> void:
	var s := _reset_stream()
	var mw = uiMessenger.MessengerWindow.new()
	var whispered := [""]
	mw.whisperButtonEvent = func(target) -> void: whispered[0] = str(target)
	var get_parent := func(): return mw

	# MessengerItem
	var item_row = uiMessenger.MessengerItem.new(get_parent)
	item_row.SetName("Alice")
	_check(item_row.GetName() == "Alice" and item_row.GetStepWidth() == 0,
		"MessengerItem.SetName and GetStepWidth")
	_check(not item_row.CanWhisper() and not item_row.IsOnline() and not item_row.CanRemove() and not item_row.CanWarp(),
		"MessengerItem base capability defaults are false")
	item_row.Select()
	_check(item_row.isSelected, "MessengerItem.Select sets isSelected")
	item_row.UnSelect()
	_check(not item_row.isSelected, "MessengerItem.UnSelect clears isSelected")
	item_row.SetLovePoint(80)
	item_row.OnMouseOverIn()
	_check(item_row.lovePointToolTip != null and item_row.lovePointToolTip.IsShow(),
		"MessengerItem lovePoint hover displays lovePointToolTip")
	item_row.OnMouseOverOut()
	_check(not item_row.lovePointToolTip.IsShow(), "MessengerItem mouse out hides lovePointToolTip")

	# MessengerMemberItem
	var mem = uiMessenger.MessengerMemberItem.new(get_parent)
	mem.SetKey("k_bob")
	mem.SetName("Bob")
	_check(mem.GetStepWidth() == 15 and mem.IsSameKey("k_bob") and not mem.IsSameKey("other"),
		"MessengerMemberItem step width and key matching")
	_check(not mem.IsOnline() and not mem.CanWhisper(), "MessengerMemberItem starts offline")
	mem.Online()
	_check(mem.IsOnline() and mem.CanWhisper(), "MessengerMemberItem.Online enables whisper")
	mem.OnWhisper()
	_check(whispered[0] == "Bob", "MessengerMemberItem.OnWhisper triggers parent whisperButtonEvent")
	mem.Offline()
	_check(not mem.IsOnline(), "MessengerMemberItem.Offline sets state offline")

	# MessengerGroupItem
	var grp_item = uiMessenger.MessengerGroupItem.new(get_parent)
	var m1 = uiMessenger.MessengerMemberItem.new(get_parent)
	var m2 = uiMessenger.MessengerMemberItem.new(get_parent)
	grp_item.AppendMember(m1, 1, "OnlinePal")
	grp_item.AppendMember(m2, 2, "OfflinePal")
	m1.Online()
	_check(grp_item.FindMember(1) == m1 and grp_item.FindMember(999) == null,
		"MessengerGroupItem.FindMember locates by key")
	_check(grp_item.GetLoginMemberList().size() == 1 and grp_item.GetLogoutMemberList().size() == 1,
		"MessengerGroupItem partitions online vs offline members")
	_check(not grp_item.IsOpen(), "MessengerGroupItem starts closed")
	grp_item.Select()
	_check(grp_item.IsOpen(), "MessengerGroupItem.Select opens group")
	grp_item.Select()
	_check(not grp_item.IsOpen() and not m1.IsShow(),
		"MessengerGroupItem.Select closes group and hides members")
	grp_item.RemoveMember(m1)
	_check(grp_item.memberList.size() == 1, "MessengerGroupItem.RemoveMember removes entry")
	grp_item.ClearMember()
	_check(grp_item.memberList.is_empty(), "MessengerGroupItem.ClearMember clears list")

	# MessengerGuildItem
	var gi = uiMessenger.MessengerGuildItem.new(get_parent)
	gi.SetKey(501)
	gi.SetName("GuildMate")
	_check(not gi.CanWarp(), "MessengerGuildItem.CanWarp false when offline")
	gi.Online()
	_check(gi.CanWarp(), "MessengerGuildItem.CanWarp true when online")
	_clear_send(s)
	gi.OnWarp()
	_check(_sent(s).size() > 0, "MessengerGuildItem.OnWarp sends guild skill packet")
	_clear_send(s)
	_check(gi.OnRemove() == true and _sent(s).size() > 0,
		"MessengerGuildItem.OnRemove sends guild remove member packet")

	# MessengerGuildGroup
	var gg = uiMessenger.MessengerGuildGroup.new(get_parent)
	var added_gm = gg.AppendMember(601, "WarriorMate")
	_check(added_gm != null and gg.FindMember(601) == added_gm and added_gm.GetName() == "WarriorMate",
		"MessengerGuildGroup.AppendMember creates and tracks MessengerGuildItem")

	# MessengerFamilyGroup
	var fg = uiMessenger.MessengerFamilyGroup.new(get_parent)
	_check(fg.GetLover() == null, "MessengerFamilyGroup starts with null lover")
	var spouse = fg.AppendMember(701, "Spouse")
	_check(fg.GetLover() == spouse and spouse.GetName() == "Spouse",
		"MessengerFamilyGroup.AppendMember sets GetLover()")

	mw.Destroy()


# ---------------------------------------------------------------------------
# 18. uiminigamefishevent (4 rows)
# ---------------------------------------------------------------------------
func test_minigame_fish_event() -> void:
	_check(uiMiniGameFishEvent.SPECIAL_TYPE == 1 and uiMiniGameFishEvent.NORMAL_TYPE == 2
		and uiMiniGameFishEvent.ITEM_FISH_EVENT_BOX == 25106
		and uiMiniGameFishEvent.ITEM_FISH_EVENT_BOX_SPECIAL == 25107,
		"uiMiniGameFishEvent constants intact")

	_set_inv_item(0, uiMiniGameFishEvent.ITEM_FISH_EVENT_BOX, 3)
	_set_inv_item(1, 19, 1)

	var mg = uiMiniGameFishEvent.MiniGameFish.new()
	var tt = uiToolTip.ItemToolTip.new()
	mg.SetItemToolTip(tt)
	_check(mg.wndWaitingPage != null and mg.wndGamePage != null,
		"MiniGameFish constructs FishEventGameWaitingPage and FishEventGamePage")
	_check(mg.CantFishEventSlot(0) == false and mg.CantFishEventSlot(1) == true,
		"MiniGameFish.CantFishEventSlot distinguishes fish event box vs regular item")

	# Waiting page
	mg.Open()
	_check(mg.wndWaitingPage.IsShow(), "MiniGameFish.Open displays FishEventGameWaitingPage")
	mg.wndWaitingPage.NextDescriptionPage()
	mg.wndWaitingPage.PrevDescriptionPage()
	mg.wndWaitingPage.OnUpdate()
	mg.wndWaitingPage.__ClickStartButton()
	_settle_hide(mg.wndWaitingPage)
	_check(not mg.wndWaitingPage.IsShow() and mg.wndGamePage.IsShow(),
		"FishEventGameWaitingPage.__ClickStartButton switches to FishEventGamePage")

	# Game page
	var gp = mg.wndGamePage
	_check(gp.fishBoxSlotPos[gp.NORMAL_TYPE] == 0,
		"FishEventGamePage.Show auto-registers normal fish box from inventory slot 0")
	mg.MiniGameFishCount(4)
	_check(gp.useCount == 4 and gp.useCountText.GetText() == "4",
		"MiniGameFish.MiniGameFishCount updates useCount and useCountText")
	mg.MiniGameFishAdd(0, app.FISH_EVENT_SHAPE_2)
	mg.MiniGameFishReward(50011)
	_check(gp.rewardVnum == 50011 and gp.scoreTextEffect.IsShow(),
		"MiniGameFish.MiniGameFishReward sets rewardVnum and shows completion effect")
	gp.OverInItem(0, gp.NORMAL_TYPE)
	gp.OverOutItem()
	_check(not tt.IsShow(), "FishEventGamePage.OverOutItem hides tooltip")

	gp.__ClickHelpButton()
	_settle_hide(gp)
	_check(mg.wndWaitingPage.IsShow() and not gp.IsShow(),
		"FishEventGamePage.__ClickHelpButton returns to waiting page")
	var fw_esc: bool = mg.wndWaitingPage.OnPressEscapeKey()
	_settle_hide(mg.wndWaitingPage)
	_check(fw_esc == true and not mg.wndWaitingPage.IsShow(),
		"FishEventGameWaitingPage ESC closes")

	mg.Close()
	mg.Destroy()
	_clear_inv_item(0)
	_clear_inv_item(1)


# ---------------------------------------------------------------------------
# 19. uipremiumplayers (3 rows)
# ---------------------------------------------------------------------------
func test_premium_players() -> void:
	var s := _reset_stream()
	_check(uiPremiumPlayers.reqDict.size() == 2 and uiPremiumPlayers.TimeFormat(90061) == "1d 1h 1m 1s",
		"uiPremiumPlayers module constants and TimeFormat")
	var is_prem_val: Variant = uiPremiumPlayers.IsPremium()
	_check(is_prem_val is bool, "uiPremiumPlayers.IsPremium returns bool")

	var prev_rank_list: Array = constInfo.PREMIUM_PLAYERS_RANKING_LIST.duplicate(true)
	constInfo.PREMIUM_PLAYERS_RANKING_LIST = []

	var wnd = uiPremiumPlayers.PremiumPlayersWindow.new()
	wnd.LoadWindow()
	wnd.Open()
	_check(wnd.IsShow(), "PremiumPlayersWindow.Open shows window")

	wnd.OnUpdate()
	var base_h: int = wnd.GetHeight()
	wnd.__OnClickDropButton(true)
	wnd.OnUpdate()
	_check(wnd.facilityContent.IsShow() and wnd.GetHeight() == base_h + 105,
		"PremiumPlayersWindow drop-down expands height by 105px")
	wnd.__OnClickDropButton(false)
	wnd.OnUpdate()
	_check(not wnd.facilityContent.IsShow() and wnd.GetHeight() == base_h,
		"PremiumPlayersWindow drop-up restores height")

	var base_w: int = wnd.GetWidth()
	wnd.__OnClickActivateButton()
	wnd.OnUpdate()
	_check(wnd.activateBoard.IsShow() and wnd.GetWidth() == base_w + 160,
		"PremiumPlayersWindow activate button expands width by 160px")

	wnd.__OnClickConfirmButton()
	_check(wnd.dialog_question.IsShow(), "PremiumPlayersWindow confirm opens question dialog")
	_clear_send(s)
	wnd.__RequestConfirmButton(true)
	_check(_sent(s).size() > 0 and not wnd.activateBoard.IsShow(),
		"PremiumPlayersWindow.__RequestConfirmButton(true) sends activate packet and closes panel")

	_clear_send(s)
	wnd.__OnClickListButton()
	_check(_sent(s).size() > 0, "PremiumPlayersWindow.__OnClickListButton sends list request")

	wnd.__OnOverInItem(0)
	wnd.__OnOverOutItem()

	# Ranking window
	var rank = uiPremiumPlayers.Ranking.new()
	rank.LoadWindow()
	rank.BindInterfaceClass(wnd)
	for i in range(12):
		rank.AddRank(i + 1, "Hero_%d" % i)
	_check(constInfo.PREMIUM_PLAYERS_RANKING_LIST.size() == 12,
		"uiPremiumPlayers.Ranking.AddRank appends 12 entries")
	rank.Open()
	_check(rank.IsShow() and rank.scrollBar.IsShow() and rank.ranking_list_button.size() == 10,
		"uiPremiumPlayers.Ranking.Open shows 10 visible slots and scrollbar for 12 entries")
	rank.OnRunMouseWheel(-120)
	rank.scrollBar.SetPos(0.5)
	rank.__OnScroll()
	_check(rank.ranking_list_button.size() == 10, "uiPremiumPlayers.Ranking.__OnScroll refreshes 10 slots")
	_check(rank.OnPressEscapeKey() == true and not rank.IsShow(), "uiPremiumPlayers.Ranking ESC closes")
	rank.Destroy()

	_check(wnd.OnPressEscapeKey() == true and not wnd.IsShow(), "PremiumPlayersWindow ESC closes")
	wnd.Destroy()
	constInfo.PREMIUM_PLAYERS_RANKING_LIST = prev_rank_list


# ---------------------------------------------------------------------------
# 20. uiprivateshopbuilder (3 rows)
# ---------------------------------------------------------------------------
func test_private_shop_builder() -> void:
	var s := _reset_stream()
	uiPrivateShopBuilder.Clear()
	uiPrivateShopBuilder.ClearSign()

	uiPrivateShopBuilder.SetPrivateShopItemPrice(19, 12345)
	_check(uiPrivateShopBuilder.GetPrivateShopItemPrice(19) == 12345
		and uiPrivateShopBuilder.GetPrivateShopItemPrice(99999) == 0,
		"uiPrivateShopBuilder item price cache stores and retrieves prices")

	# PrivateShopAdvertisementBoard
	var ad = uiPrivateShopBuilder.PrivateShopAdvertisementBoard.new()
	ad.Open(5001, "Best Weapons Shop")
	_check(uiPrivateShopBuilder.g_privateShopAdvertisementBoardDict.has(5001)
		and ad.title == "Best Weapons Shop" and ad.bg == "new",
		"PrivateShopAdvertisementBoard.Open registers board in dict")
	ad.UpdateTitle("Updated Shop")
	_check(ad.title == "Updated Shop", "PrivateShopAdvertisementBoard.UpdateTitle updates title")
	ad.MarkSeen()
	_check(ad.bg == "purple" and ad.lastSeen > 0, "PrivateShopAdvertisementBoard.MarkSeen sets purple pattern")
	ad.MarkUnseen()
	_check(ad.bg == "new", "PrivateShopAdvertisementBoard.MarkUnseen resets to new")

	_clear_send(s)
	_check(ad.OnMouseLeftButtonUp() == true and ad.bg == "purple",
		"PrivateShopAdvertisementBoard click marks seen")
	_check(_sent(s).size() > 0, "PrivateShopAdvertisementBoard click sends CG_ON_CLICK")
	uiPrivateShopBuilder.RefreshShopBoards()
	ad.Destroy()
	_check(not uiPrivateShopBuilder.g_privateShopAdvertisementBoardDict.has(5001),
		"PrivateShopAdvertisementBoard.Destroy removes board from dict")

	# PrivateShopBuilder
	_set_inv_item(0, 19, 1)
	var builder = uiPrivateShopBuilder.PrivateShopBuilder.new()
	var tt = uiToolTip.ItemToolTip.new()
	builder.SetItemToolTip(tt)
	builder.Open("This Shop Title Is Definitely Longer Than Twenty Five Characters", 1)
	_check(builder.IsShow() and uiPrivateShopBuilder.IsBuildingPrivateShop(),
		"PrivateShopBuilder.Open sets IsBuildingPrivateShop true")
	_check(builder.nameLine.GetText().ends_with("..."),
		"PrivateShopBuilder.Open truncates title > 25 chars with '...'")

	mouseModule.mouseController.AttachObject(builder, player.SLOT_TYPE_INVENTORY, 0, 19, 1)
	builder.OnSelectEmptySlot(0)
	_check(builder.priceInputBoard != null and builder.priceInputBoard.IsShow(),
		"PrivateShopBuilder.OnSelectEmptySlot opens MoneyInputDialog")
	builder.priceInputBoard.SetValue(5000)
	builder.AcceptInputPrice()
	_check(builder.itemStock.has(0) and builder.priceInputBoard == null,
		"PrivateShopBuilder.AcceptInputPrice stocks slot 0")
	_check(builder.ReadFilePrice(19, 1) == 5000,
		"PrivateShopBuilder.SaveFilePrice/ReadFilePrice persists item price")

	builder.OnOverInItem(0)
	builder.OnOverOutItem()
	_check(not tt.IsShow(), "PrivateShopBuilder.OnOverOutItem hides tooltip")

	builder.OnSelectItemSlot(0)
	_check(not builder.itemStock.has(0), "PrivateShopBuilder.OnSelectItemSlot unstocks slot 0")

	# Re-stock and commit with OnOk
	mouseModule.mouseController.AttachObject(builder, player.SLOT_TYPE_INVENTORY, 0, 19, 1)
	builder.OnSelectEmptySlot(0)
	builder.priceInputBoard.SetValue(5000)
	builder.AcceptInputPrice()
	_clear_send(s)
	builder.OnOk()
	_check(_sent(s).size() > 0 and not builder.IsShow() and not uiPrivateShopBuilder.IsBuildingPrivateShop(),
		"PrivateShopBuilder.OnOk sends build shop packet and closes")

	# Clean up saved price file and global state
	var price_file: String = "user://lib/shops/19_1.txt"
	if FileAccess.file_exists(price_file):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(price_file))
	builder.Destroy()
	_clear_inv_item(0)
	uiPrivateShopBuilder.Clear()
	uiPrivateShopBuilder.ClearSign()


# ---------------------------------------------------------------------------
# 21. uiprivateshopsearch (10 rows)
# ---------------------------------------------------------------------------
func test_private_shop_search() -> void:
	var s := _reset_stream()
	var filter_cfg_path: String = "user://filter.cfg"
	var had_filter_cfg: bool = FileAccess.file_exists(filter_cfg_path)
	var prev_filter_bytes: PackedByteArray = PackedByteArray()
	if had_filter_cfg:
		var rf := FileAccess.open(filter_cfg_path, FileAccess.READ)
		if rf != null:
			prev_filter_bytes = rf.get_buffer(rf.get_length())
			rf.close()

	# Module level
	var cfg1: Dictionary = uiPrivateShopSearch.make_filter_config()
	var cfg2: Dictionary = uiPrivateShopSearch.make_filter_config()
	cfg1[privateShop.FILTER_TYPE_MIN_LEVEL] = 50
	_check(cfg2[privateShop.FILTER_TYPE_MIN_LEVEL] == 0,
		"uiPrivateShopSearch.make_filter_config returns independent deep copy")

	var host := ui.Window_.new()
	host.SetSize(600, 400)

	# SubCategory & MainCategory
	var sub = uiPrivateShopSearch.SubCategory.new(host)
	sub.SetID(5)
	sub.SetSubType(item.WEAPON_SWORD)
	sub.SetTitle("Swords")
	sub.SetOriginalPosition(20, 30)
	sub.AdjustOriginalPosition(2, 4)
	sub.AdjustPosition(1, 1)
	_check(sub.GetID() == 5 and sub.GetSubType() == item.WEAPON_SWORD and sub.GetLocalPosition() == [23, 35],
		"SubCategory tracks id, subtype, and adjusted position")
	sub.SetActive(true)
	_check(sub.IsActive(), "SubCategory.SetActive(true)")
	sub.SetActive(false)
	_check(not sub.IsActive(), "SubCategory.SetActive(false)")

	var main_cat = uiPrivateShopSearch.MainCategory.new(host)
	main_cat.SetID(0)
	main_cat.SetType(item.ITEM_TYPE_WEAPON)
	main_cat.SetTitle("Weapons")
	main_cat.AddSubCategory(5, sub)
	_check(main_cat.GetID() == 0 and main_cat.GetType() == item.ITEM_TYPE_WEAPON
		and main_cat.GetTitle() == "Weapons" and main_cat.GetSubCategoryCount() == 1
		and main_cat.GetSubCategory(5) == sub,
		"MainCategory stores title, type, and subcategories")
	main_cat.SetActive(true)
	_check(main_cat.IsActive(), "MainCategory.SetActive(true)")
	main_cat.Close()
	_check(not main_cat.IsShow() and not sub.IsShow(), "MainCategory.Close hides itself and subcategories")

	# RangeFilterWindow
	var rfw = uiPrivateShopSearch.RangeFilterWindow.new(host)
	rfw.SetTitle("Level")
	var rng_vals := [-1, -1]
	rfw.SetMinInputUpdateEvent(func(v) -> void: rng_vals[0] = int(v))
	rfw.SetMaxInputUpdateEvent(func(v) -> void: rng_vals[1] = int(v))
	rfw.SetMin(30)
	rfw.SetMax(90)
	_check(rng_vals[0] == 30 and rng_vals[1] == 90,
		"RangeFilterWindow.SetMin/SetMax fires update callbacks")
	rfw.Clear()
	_check(rng_vals[0] == 0 and rng_vals[1] == 0, "RangeFilterWindow.Clear resets min/max to 0")
	rfw.KillFocus()

	# TypeValueFilter
	var tvf = uiPrivateShopSearch.TypeValueFilter.new(host, 0, 0)
	tvf.InsertItem(1, "Max HP")
	var tv_vals := [-1, -1]
	tvf.SetTypeChangeEvent(func(v) -> void: tv_vals[0] = int(v))
	tvf.SetValueChangeEvent(func(v) -> void: tv_vals[1] = int(v))
	tvf.SetItemValue(0, 2000)
	_check(tv_vals[0] == 1 and tv_vals[1] == 2000,
		"TypeValueFilter.SetItemValue fires type and value events")
	tvf.Clear()
	_check(tv_vals[1] == 0, "TypeValueFilter.Clear resets value to 0")
	tvf.KillFocus()

	# DropDownList
	var ddl = uiPrivateShopSearch.DropDownList.new(host, 10, 10)
	ddl.InsertItem(19, "Sword+9")
	ddl.InsertItem(29, "Long Sword+9")
	ddl.SetSize(140)
	_check(ddl.GetItemCount() == 2, "DropDownList.InsertItem adds 2 entries")
	ddl.OpenListBox()
	_check(ddl.IsOpened(), "DropDownList.OpenListBox sets IsOpened true")
	var ddl_sel := [-1]
	ddl.SetEvent(func(idx) -> void: ddl_sel[0] = int(idx))
	ddl.OnSelectItem(19, "Sword+9")
	_check(ddl_sel[0] == 19 and not ddl.IsOpened(),
		"DropDownList.OnSelectItem fires event and closes list")
	ddl.ClearItem()
	_check(ddl.GetItemCount() == 0, "DropDownList.ClearItem empties items")

	# ItemSlot
	var islot = uiPrivateShopSearch.ItemSlot.new(host, 0, 0, 1, 3)
	var tt_simple = uiToolTip.ToolTip.new()
	islot.SetToolTip(tt_simple)
	islot.SetItem(19)
	islot.SetItemName("SwordOfTesting")
	islot.SetItemCount(5)
	islot.SetGoldPrice(100000)
	islot.SetChequePrice(2)
	islot.SetSellerName("MerchantOne")
	_check(islot.GetIndex() == 3 and islot.GetSize() == 1 and islot.itemCountText.GetText() == "x5",
		"uiPrivateShopSearch.ItemSlot populates metadata")
	var sel_calls := [0]
	islot.SetOnSelectEvent(func(_idx, _sel) -> bool:
		sel_calls[0] += 1
		return true)
	islot.OnSelect()
	_check(islot.IsSelected() and sel_calls[0] == 1, "ItemSlot.OnSelect toggles selected true")
	islot.SetState(privateShop.STATE_REMOVED)
	_check(not islot.IsSelected(), "ItemSlot.SetState(REMOVED) auto-unselects")
	islot.OnSelect()
	_check(sel_calls[0] == 1, "ItemSlot.OnSelect blocked when STATE_REMOVED")
	var contacted := [""]
	var searched_seller := [""]
	islot.SetOnContactSellerEvent(func(n) -> void: contacted[0] = str(n))
	islot.SetOnSearchSellerEvent(func(n) -> void: searched_seller[0] = str(n))
	islot.OnContactSeller()
	islot.OnSearchSeller()
	_check(contacted[0] == "MerchantOne" and searched_seller[0] == "MerchantOne",
		"ItemSlot seller action callbacks pass fullSellerName")

	# PrivateShopSeachWindow + FilterSelectDialog + FilterSlot
	var psw = uiPrivateShopSearch.PrivateShopSeachWindow.new()
	psw.Open(privateShop.MODE_TRADE)
	_check(psw.IsShow() and psw.mode == privateShop.MODE_TRADE,
		"PrivateShopSeachWindow.Open displays search window")

	# Search mode toggle
	psw.SetPlayerSearchMode()
	_check(psw.GetSearchMode() == psw.PLAYER_SEARCH_MODE,
		"PrivateShopSeachWindow switches to PLAYER_SEARCH_MODE")
	psw.SetItemSearchMode()
	_check(psw.GetSearchMode() == psw.ITEM_SEARCH_MODE,
		"PrivateShopSeachWindow switches back to ITEM_SEARCH_MODE")

	# Filter pages & filter mode toggle
	psw.SelectFilterPage("PAGE_2")
	_check(psw.selectedFilterPage == "PAGE_2", "PrivateShopSeachWindow selects PAGE_2")
	psw.SelectFilterPage("PAGE_1")
	_check(psw.selectedFilterPage == "PAGE_1", "PrivateShopSeachWindow selects PAGE_1")
	var fm_before: int = psw.filter_mode
	psw.ChangeFilterMode()
	_check(psw.filter_mode != fm_before, "PrivateShopSeachWindow.ChangeFilterMode switches mode")
	psw.ChangeFilterMode()

	# Category & filter config updates
	psw.OnClickMainCategory(0)
	_check(psw.selectedCategory == 0 and psw.filter_config[privateShop.FILTER_TYPE_ITEM_TYPE] == item.ITEM_TYPE_WEAPON,
		"PrivateShopSeachWindow.OnClickMainCategory selects weapons")
	psw.OnClickSubCategory(1)
	_check(psw.selectedSubCategory == 1, "PrivateShopSeachWindow.OnClickSubCategory selects subcategory 1")
	psw.OnChangeMinLevel(40)
	psw.OnChangeMaxLevel(105)
	psw.OnChangeSashAbsorption(19)
	_check(psw.filter_config[privateShop.FILTER_TYPE_MIN_LEVEL] == 40
		and psw.filter_config[privateShop.FILTER_TYPE_MAX_LEVEL] == 105
		and psw.filter_config[privateShop.FILTER_TYPE_SASH_ABSORPTION] == 19,
		"PrivateShopSeachWindow updates filter_config from filter callbacks")

	# FilterSelectDialog & FilterSlot
	var fsd = psw.filterSelectDialog
	fsd.Open()
	_check(fsd.IsShow(), "FilterSelectDialog.Open shows dialog")
	var saved_cfg: Dictionary = psw.filter_config.duplicate(true)
	fsd.AppendFilter(saved_cfg, "MyWeaponsPreset", false)
	_check(fsd.filterList.size() >= 1, "FilterSelectDialog.AppendFilter adds FilterSlot")
	var fslot = fsd.filterList[fsd.filterList.size() - 1]
	_check(fslot.GetTitle() == "MyWeaponsPreset" and fslot.GetConfiguration() == saved_cfg,
		"FilterSlot stores title and configuration")
	psw.ClearFilter()
	_check(psw.filter_config[privateShop.FILTER_TYPE_MIN_LEVEL] == 0,
		"PrivateShopSeachWindow.ClearFilter resets min level to 0")
	fslot.OnApplyFilter()
	_check(fslot.questionDialog != null and fslot.questionDialog.IsShow(),
		"FilterSlot.OnApplyFilter opens confirmation dialog")
	fslot.OnApplyFilterAcceptEvent()
	_check(psw.filter_config[privateShop.FILTER_TYPE_MIN_LEVEL] == 40,
		"FilterSlot.OnApplyFilterAcceptEvent reapplies saved filter to PrivateShopSeachWindow")
	var before_rm: int = fsd.filterList.size()
	fslot.OnRemoveFilter()
	fslot.OnRemoveFilterAcceptEvent()
	_check(fsd.filterList.size() == before_rm - 1,
		"FilterSlot.OnRemoveFilterAcceptEvent removes slot from FilterSelectDialog")
	fsd.Close()

	_clear_send(s)
	_check(psw.OnPressEscapeKey() == true and not psw.IsShow(),
		"PrivateShopSeachWindow ESC closes window")
	_check(_sent(s).size() > 0, "PrivateShopSeachWindow.Close sends close search packet")
	psw.Destroy()
	host.Hide()

	# Restore user://filter.cfg
	if had_filter_cfg:
		var wf := FileAccess.open(filter_cfg_path, FileAccess.WRITE)
		if wf != null:
			wf.store_buffer(prev_filter_bytes)
			wf.close()
	elif FileAccess.file_exists(filter_cfg_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(filter_cfg_path))


# ---------------------------------------------------------------------------
# 22. uiranking (2 rows)
# ---------------------------------------------------------------------------
func test_ranking() -> void:
	var s := _reset_stream()
	_check(uiRanking.RANKING_PATH.length() > 0 and uiRanking.RANKING_CATEGORIES.size() == 3,
		"uiRanking constants and 3 categories")

	var prev_items: Dictionary = constInfo.rank_items.duplicate(true)
	var prev_tab: Dictionary = constInfo.rank_tab.duplicate(true)
	var prev_my: Dictionary = constInfo.rank_my_char.duplicate(true)
	var prev_season = constInfo.rank_season

	constInfo.rank_items = {
		0: [[1, 19, 1], [2, 29, 1]],
		1: [[1, 27001, 10]],
	}
	constInfo.rank_tab = {
		0: [["TopPlayer", "9999", "105", "1"]],
		1: [["BossSlayer", "500", "100", "2"]],
	}
	constInfo.rank_my_char = {
		0: ["Me", "4", "1234", "95", "1"],
	}

	var wnd = uiRanking.Rank.new()
	_check(wnd.__CategoriesList.itemList.size() == 3, "uiRanking.Rank populates 3 CategoryButtons")
	_clear_send(s)
	wnd.Show()
	_check(wnd.IsShow() and _chat_payloads(_sent(s)).has("/open_global_rank"),
		"uiRanking.Rank.Show opens window and sends /open_global_rank")
	_check(wnd.rankData["NAME"][0].GetText() == "TopPlayer" and wnd.my_position_text.GetText() == "4",
		"uiRanking.Rank renders top player and own rank")

	var first_vnum: int = wnd.__ActualRewardVnum
	wnd.__NextItem()
	_check(wnd.__ActualReward == 1 and wnd.__ActualRewardVnum != first_vnum,
		"uiRanking.Rank.__NextItem advances reward carousel")
	wnd.__PrevItem()
	_check(wnd.__ActualReward == 0 and wnd.__ActualRewardVnum == first_vnum,
		"uiRanking.Rank.__PrevItem returns to first reward")

	wnd.__OverInItem(0)
	wnd.__OverOutItem()
	_check(not wnd.tooltipItem.IsShow(), "uiRanking.Rank.__OverOutItem hides tooltip")

	wnd.__OnSelectCategory(wnd.__CategoriesList.itemList[1])
	_check(wnd.my_id == 2 and wnd.rankData["NAME"][0].GetText() == "BossSlayer",
		"uiRanking.Rank switches to category 2")

	wnd.__GlobalRankData("ref_season|3")
	_check(constInfo.rank_season == 3, "uiRanking.Rank.__GlobalRankData updates rank_season")
	wnd.__GlobalRankData("clear_rank")
	_check(constInfo.rank_season is Dictionary and constInfo.rank_season.is_empty(),
		"uiRanking.Rank.__GlobalRankData handles clear_rank")

	_check(wnd.OnPressEscapeKey() == true and not wnd.IsShow(), "uiRanking.Rank ESC closes")
	wnd.Destroy()

	constInfo.rank_items = prev_items
	constInfo.rank_tab = prev_tab
	constInfo.rank_my_char = prev_my
	constInfo.rank_season = prev_season


# ---------------------------------------------------------------------------
# 23. uirefineelement (3 rows)
# ---------------------------------------------------------------------------
func test_refine_element() -> void:
	var s := _reset_stream()
	_check(uiRefineElement.RefineElementDialog != null and uiRefineElement.RefineElementChangeDialog != null,
		"uiRefineElement exports both dialogs")

	_set_inv_item(0, 27001, 1)
	_set_inv_item(1, 19, 1)

	var dlg = uiRefineElement.RefineElementDialog.new()
	dlg.LoadWindow()
	dlg.OpenRefine(0, 1, item.REFINE_ELEMENT_TYPE_UPGRADE)
	_check(dlg.IsShow() and dlg.itemToolTip.isRefineElement == item.REFINE_ELEMENT_TYPE_UPGRADE,
		"RefineElementDialog.OpenRefine shows upgrade dialog")
	dlg.OpenRefine(0, 1, item.REFINE_ELEMENT_TYPE_DOWNGRADE)
	_check(dlg.itemToolTip.isRefineElement == item.REFINE_ELEMENT_TYPE_DOWNGRADE,
		"RefineElementDialog.OpenRefine handles downgrade mode")

	_clear_send(s)
	_check(dlg.OnIMEReturn() == true and not dlg.IsShow(), "RefineElementDialog.OnIMEReturn accepts and closes")
	var p1 := _sent(s)
	_check(p1.size() == Packet.SizeOf("TPacketCGRefineElement")
		and p1[0] == Packet.HEADER_CG_REFINE_ELEMENT and p1[1] == 0,
		"RefineElementDialog accept sends CG_REFINE_ELEMENT(0)")

	dlg.OpenRefine(0, 1, item.REFINE_ELEMENT_TYPE_UPGRADE)
	_clear_send(s)
	_check(dlg.OnPressEscapeKey() == true and not dlg.IsShow(), "RefineElementDialog ESC cancels and closes")
	var p2 := _sent(s)
	_check(p2.size() == Packet.SizeOf("TPacketCGRefineElement")
		and p2[0] == Packet.HEADER_CG_REFINE_ELEMENT and p2[1] == 255,
		"RefineElementDialog cancel sends CG_REFINE_ELEMENT(255)")
	dlg.Destroy()

	var chg = uiRefineElement.RefineElementChangeDialog.new()
	chg.LoadWindow()
	_check(chg.elementButtonDict.size() == 6, "RefineElementChangeDialog binds 6 element buttons")
	chg.Open(0, 1)
	_check(chg.IsShow(), "RefineElementChangeDialog.Open displays dialog")
	chg.SelectElementType(chrmgr.REFINE_ELEMENT_CATEGORY_ICE)
	_check(chg.changeElementType == chrmgr.REFINE_ELEMENT_CATEGORY_ICE + 1,
		"RefineElementChangeDialog.SelectElementType stores elementType + 1")
	_clear_send(s)
	chg.AcceptRefine()
	var p3 := _sent(s)
	_check(p3.size() == Packet.SizeOf("TPacketCGRefineElement")
		and p3[0] == Packet.HEADER_CG_REFINE_ELEMENT and p3[1] == chrmgr.REFINE_ELEMENT_CATEGORY_ICE + 1,
		"RefineElementChangeDialog.AcceptRefine sends selected element type")
	chg.Open(0, 1)
	_clear_send(s)
	_check(chg.OnPressEscapeKey() == true and not chg.IsShow(), "RefineElementChangeDialog ESC cancels")
	var p4 := _sent(s)
	_check(p4.size() == Packet.SizeOf("TPacketCGRefineElement") and p4[1] == 255,
		"RefineElementChangeDialog ESC sends cancel 255")
	chg.Destroy()

	_clear_inv_item(0)
	_clear_inv_item(1)


# ---------------------------------------------------------------------------
# 24. uisash (3 rows)
# ---------------------------------------------------------------------------
func test_sash() -> void:
	var s := _reset_stream()
	_check(uisash.CombineWindow != null and uisash.AbsorbWindow != null,
		"uisash exports CombineWindow and AbsorbWindow")

	var tt = uiToolTip.ItemToolTip.new()

	var comb = uisash.CombineWindow.new()
	comb.LoadWindow()
	comb.SetItemToolTip(tt)
	comb.Open()
	_check(comb.IsOpened(), "uisash.CombineWindow.IsOpened true after Open")
	comb.Refresh(0)
	CPythonSash.Instance().AddMaterial(0, 1, 0)
	_clear_send(s)
	comb.OnAccept()
	_check(_sent(s).size() > 0, "uisash.CombineWindow.OnAccept sends refine request")
	_check(comb.OnPressEscapeKey() == true and _sent(s).size() > 0,
		"uisash.CombineWindow ESC sends close request")
	comb.Close()
	if comb.hWnd.m_sizeAnimation != null:
		comb.hWnd.m_sizeAnimation.step(200)
	_check(not comb.IsOpened(), "uisash.CombineWindow.IsOpened false after Close")
	comb.Destroy()

	var abs_wnd = uisash.AbsorbWindow.new()
	abs_wnd.LoadWindow()
	abs_wnd.SetItemToolTip(tt)
	abs_wnd.Open()
	_check(abs_wnd.IsOpened(), "uisash.AbsorbWindow.IsOpened true after Open")
	abs_wnd.Refresh(0)
	CPythonSash.Instance().AddMaterial(0, 1, 0)
	_clear_send(s)
	abs_wnd.OnAccept()
	_check(_sent(s).size() > 0, "uisash.AbsorbWindow.OnAccept sends refine request")
	_check(abs_wnd.OnPressEscapeKey() == true and _sent(s).size() > 0,
		"uisash.AbsorbWindow ESC sends close request")
	abs_wnd.Close()
	if abs_wnd.hWnd.m_sizeAnimation != null:
		abs_wnd.hWnd.m_sizeAnimation.step(200)
	_check(not abs_wnd.IsOpened(), "uisash.AbsorbWindow.IsOpened false after Close")
	abs_wnd.Destroy()


# ---------------------------------------------------------------------------
# 25. uishamansystem (2 rows)
# ---------------------------------------------------------------------------
func test_shaman_system() -> void:
	_check(uiShamanSystem.DEFAULT_SHAMAN_SKILLS_LEVEL == 20
		and uiShamanSystem.DEFAULT_SKILLS_TIME == 3600
		and uiShamanSystem.DEFAULT_SKILL_PERCENTAGE.size() == 5
		and uiShamanSystem.PREMIUM_SKILLS == [111, 110],
		"uiShamanSystem module constants intact")

	var wnd = uiShamanSystem.ShamanSystemWindow.new()
	_check(wnd.__GetSkillInformations(25) == [1, 6]
		and wnd.__GetSkillInformations(35) == [2, 6]
		and wnd.__GetSkillInformations(40) == [3, 1],
		"ShamanSystemWindow.__GetSkillInformations maps M/G/P grades accurately")

	wnd.UpdateData("94|25,95|35,111|40")
	_check(wnd.__SkillDict.size() == 3 and wnd.__SkillDict[2] == [111, 40],
		"ShamanSystemWindow.UpdateData parses skill vnum|level pairs")
	wnd.SetPremium(false)
	_check(wnd.__IsPremium == false, "ShamanSystemWindow.SetPremium(false) updates state")
	wnd.SetPremium(true)
	_check(wnd.__IsPremium == true, "ShamanSystemWindow.SetPremium(true) updates state")

	var skill_tt = uiToolTip.SkillToolTip.new()
	wnd.SetSkillToolTip(skill_tt)
	wnd.__OverOutSlot()
	wnd.Show()
	_check(wnd.IsShow(), "ShamanSystemWindow.Show displays window")
	_check(wnd.OnPressEscapeKey() == true and not wnd.IsShow(), "ShamanSystemWindow ESC closes window")
	wnd.Destroy()


# ---------------------------------------------------------------------------
# 26. uispinwheel (5 rows: ui.uispinwheel, InfoWindow, SpinItem, WheelWindow, Window)
# ---------------------------------------------------------------------------
func test_spin_wheel() -> void:
	var s := _reset_stream()
	_check(uiSpinWheel.TOTAL_NEED_KILL_COUNT == 15 and uiSpinWheel.IMG_DIR.length() > 0,
		"uiSpinWheel module constants intact")

	# SpinItem
	var si = uiSpinWheel.SpinItem.new(1, 51501, 4)
	_check(si.itemData == [51501, 4] and si.itemImg != null and si.itemCount != null,
		"SpinItem creates icon and count NumberLine for stacked reward")
	si.SetAlpha(0.6)
	var si_empty = uiSpinWheel.SpinItem.new(0, -1, 0)
	_check(si_empty.itemImg == null, "SpinItem with itemIdx -1 skips icon")

	# InfoWindow
	var info = uiSpinWheel.InfoWindow.new()
	info.Open()
	_check(info.IsShow() and info.__children["pageIdx"] == 0
		and info.__children["titleText"].GetText() == "Level Range 1 - 80"
		and info.__children["itemList"].size() == 26,
		"uiSpinWheel.InfoWindow opens page 0 with 25 items + 1 jackpot")
	info.__ClickDirection("next")
	_check(info.__children["pageIdx"] == 1 and info.__children["titleText"].GetText() == "Level Range 80 - 90",
		"InfoWindow.__ClickDirection('next') advances to page 1")
	info.__ClickDirection("back")
	_check(info.__children["pageIdx"] == 0, "InfoWindow.__ClickDirection('back') returns to page 0")
	info.__ClickDirection("back")
	_check(info.__children["pageIdx"] == 0, "InfoWindow clamps at page 0")
	_check(info.OnPressEscapeKey() == true and not info.IsShow(), "InfoWindow ESC closes")
	info.Destroy()

	# WheelWindow
	var ww = uiSpinWheel.WheelWindow.new()
	ww.Open()
	_check(ww.IsShow(), "WheelWindow.Open displays wheel")
	ww.SetSpin(51501, 2, "0|51501|1?1|51501|2?2|51501|4")
	_check(ww.__children["spinStatus"] == true and ww.__children["spinItemList"].size() == 3,
		"WheelWindow.SetSpin builds 3 SpinItems and starts spinning")
	var x0_before: int = ww.__children["spinItemList"][1].GetLocalPosition()[0]
	ww.OnUpdate()
	_check(ww.__children["spinItemList"][1].GetLocalPosition()[0] < x0_before,
		"WheelWindow.OnUpdate scrolls SpinItems left")
	# Force landing condition to verify /spin_wheel ani_done dispatch
	ww.__children["spinTime"] = app.GetTime() - 1.0
	ww.__children["spinItemList"][1].SetPosition(65, 0)
	_clear_send(s)
	ww.OnUpdate()
	_check(ww.__children["spinStatus"] == false and _chat_payloads(_sent(s)).has("/spin_wheel ani_done"),
		"WheelWindow.OnUpdate stops on winning item and sends /spin_wheel ani_done")
	ww.Close()
	ww.Destroy()

	# Window_
	var main_w = uiSpinWheel.Window_.new()
	main_w.Open()
	_check(main_w.IsShow(), "uiSpinWheel.Window_.Open displays bar")
	main_w.SetSpinData(5)
	_check(main_w.__children["gaugeText"].GetText() == "5 / 15" and not bool(main_w.__children["spinBtn"].IsDisable()),
		"uiSpinWheel.Window_.SetSpinData(5) disables spin button (CButton.IsDisable returns m_bEnable Quirk)")
	_clear_send(s)
	main_w.__ClickSpin()
	_check(_sent(s).is_empty(), "uiSpinWheel.Window_.__ClickSpin refuses spin before 15 kills")

	main_w.SetSpinData(15)
	_check(main_w.__children["gaugeText"].GetText() == "15 / 15" and bool(main_w.__children["spinBtn"].IsDisable()),
		"uiSpinWheel.Window_.SetSpinData(15) enables spin button")
	_clear_send(s)
	main_w.__ClickSpin()
	_check(_chat_payloads(_sent(s)).has("/spin_wheel spin"),
		"uiSpinWheel.Window_.__ClickSpin sends /spin_wheel spin at 15/15")

	main_w.__ClickMark()
	_check(main_w.__children.has("infoWindow") and main_w.__children["infoWindow"].IsShow(),
		"uiSpinWheel.Window_.__ClickMark opens InfoWindow")
	main_w.__ClickMark()
	_check(not main_w.__children["infoWindow"].IsShow(),
		"uiSpinWheel.Window_.__ClickMark toggles InfoWindow closed")

	main_w.SetSpinReward(51501, 2, "0|51501|1?1|51501|2")
	_check(main_w.__children.has("wheelWindow") and main_w.__children["wheelWindow"].IsShow(),
		"uiSpinWheel.Window_.SetSpinReward launches WheelWindow")
	main_w.Close()
	main_w.Destroy()


# ---------------------------------------------------------------------------
# 27. uisystemgems (3 rows: ui.uisystemgems, SelectGems, SelectGemsShop)
# ---------------------------------------------------------------------------
func test_system_gems() -> void:
	var s := _reset_stream()
	_check(uisystemgems.SelectGems != null and uisystemgems.SelectGemsShop != null,
		"uisystemgems exports SelectGems and SelectGemsShop")

	# SelectGems
	var sg = uisystemgems.SelectGems.new()
	sg.LoadWindow()
	_check(sg.CheckGradeStone("Stone+3") == "3" and sg.CheckGradeStone("PlainStone") == "0",
		"SelectGems.CheckGradeStone extracts stone grade")

	# Put spirit stones (+0..+3) in inventory slots 0 and 1
	_set_inv_item(0, 28030, 1) # Metin stone +0
	_set_inv_item(1, 28130, 1) # Metin stone +1
	sg.Open()
	_check(sg.IsShow(), "SelectGems.Open shows window")
	var found_stones: int = sg.slot_inventario.size()
	_check(found_stones >= 1, "SelectGems.RefreshSlot discovers eligible metin stones (%d)" % found_stones)
	if found_stones >= 1:
		var target_inv: int = sg.slot_inventario[0]
		sg.OverInItem(0)
		sg.OverOutItem()
		_clear_send(s)
		sg.SelectItemSlot(0)
		_check(_chat_payloads(_sent(s)).has("/w_gaya craft %d" % target_inv),
			"SelectGems.SelectItemSlot sends /w_gaya craft")
		sg.SucceedGaya()
		_check(sg.slot_inventario.size() == found_stones - 1,
			"SelectGems.SucceedGaya removes crafted stone slot")
	sg.Close()
	_check(not sg.IsShow(), "SelectGems.Close hides window")
	_clear_inv_item(0)
	_clear_inv_item(1)

	# SelectGemsShop
	var shop_wnd = uisystemgems.SelectGemsShop.new()
	shop_wnd.LoadWindow()
	shop_wnd.Open()
	_check(shop_wnd.IsShow(), "SelectGemsShop.Open shows shop")
	shop_wnd.Information(27001, 10, 5)
	shop_wnd.Information(27002, 20, 10)
	shop_wnd.SlotsDesblock(1, 0, 1, 0, 1, 0)
	shop_wnd.LoadInformation()
	_check(shop_wnd.name[0].GetText() == "10" and shop_wnd.name[1].GetText() == "20",
		"SelectGemsShop.LoadInformation sets gem prices")

	shop_wnd.Time(app.GetGlobalTimeStamp() + 3661)
	shop_wnd.OnUpdate()
	_check(shop_wnd.time_gaya.GetText().begins_with("1:01:"),
		"SelectGemsShop.OnUpdate formats remaining timer (%s)" % shop_wnd.time_gaya.GetText())

	shop_wnd.OverInItem(0)
	shop_wnd.OverOutItem()
	shop_wnd.SelectItemSlot(0)
	_check(shop_wnd.MessageBuy.IsShow(), "SelectGemsShop.SelectItemSlot opens buy dialog")
	_clear_send(s)
	shop_wnd.BuyFunction(true, 0)
	_check(_chat_payloads(_sent(s)).has("/w_gaya market 0"),
		"SelectGemsShop.BuyFunction(true, 0) sends /w_gaya market 0")

	shop_wnd.RefreshItems()
	_check(shop_wnd.MessageBuy.IsShow(), "SelectGemsShop.RefreshItems opens refresh dialog")
	_clear_send(s)
	shop_wnd.RefreshFunction(true)
	_check(_chat_payloads(_sent(s)).has("/w_gaya refresh"),
		"SelectGemsShop.RefreshFunction(true) sends /w_gaya refresh")

	shop_wnd.Close()
	_check(not shop_wnd.IsShow() and shop_wnd.items.is_empty() and shop_wnd.slots_block.is_empty(),
		"SelectGemsShop.Close clears items/slots and hides")
