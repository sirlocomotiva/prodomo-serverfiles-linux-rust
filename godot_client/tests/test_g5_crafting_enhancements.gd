extends SceneTree
## Headless end-to-end wire-level tests for G5 Crafting & Enhancement UI modules:
## uiRefine, uiRefineElement, uiAttr67Add, uiCube, uicuberenewal,
## uiDragonSoul, uisash, uiAura, uichangelook, uiSwitchbot.

var _failed: int = 0


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failed += 1
		printerr("FAIL: ", msg)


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
	wndMgr.SetScreenSize(800, 600)
	CWindowManager.Instance().SetResolution(800, 600)
	localeInfo.LoadLocaleData()
	_test_ui_refine()
	_test_ui_refine_element()
	_test_ui_attr67_add()
	_test_ui_cube()
	_test_ui_cube_renewal()
	_test_ui_dragon_soul()
	_test_ui_sash()
	_test_ui_aura()
	_test_ui_changelook()
	_test_ui_switchbot()

	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 else 1)


func _test_ui_refine() -> void:
	var s := _reset_stream()
	var dlg = uiRefine.RefineDialogNew.new()
	_check(dlg != null, "RefineDialogNew instantiated")
	dlg.Open(5, 19, 1000, 80, 1)
	_check(dlg.IsShow(), "RefineDialogNew.Open shows dialog")
	_check(dlg.targetItemPos == 5 and dlg.vnum == 19 and dlg.cost == 1000, "RefineDialogNew stores open args")

	dlg.AppendMaterial(30001, 2)
	_check(dlg.children.size() >= 4, "RefineDialogNew.AppendMaterial adds material widgets")

	_clear_send(s)
	dlg.Accept()
	var sent_acc := _sent(s)
	_check(sent_acc.size() >= Packet.SizeOf("TPacketCGRefine") and sent_acc[0] == Packet.HEADER_CG_REFINE
		and sent_acc[1] == 5 and sent_acc[2] == 1,
		"RefineDialogNew.Accept sends CG_REFINE(pos=5, type=1)")

	_clear_send(s)
	dlg.CancelRefine()
	var sent_can := _sent(s)
	_check(sent_can.size() >= Packet.SizeOf("TPacketCGRefine") and sent_can[0] == Packet.HEADER_CG_REFINE
		and sent_can[1] == 255 and sent_can[2] == 255,
		"RefineDialogNew.CancelRefine sends CG_REFINE(pos=255, type=255)")
	dlg.Destroy()

	var dlgOld = uiRefine.RefineDialog.new()
	_check(dlgOld != null, "RefineDialog instantiated")
	_check(dlgOld.makeSocketSuccessPercentage[0] == 100, "RefineDialog percentage table intact")
	dlgOld.Destroy()


func _test_ui_refine_element() -> void:
	var s := _reset_stream()
	var dlg = uiRefineElement.RefineElementDialog.new()
	dlg.LoadWindow()
	_clear_send(s)
	dlg.AcceptRefine()
	var p1 := _sent(s)
	_check(p1.size() == Packet.SizeOf("TPacketCGRefineElement") and p1[0] == Packet.HEADER_CG_REFINE_ELEMENT and p1[1] == 0,
		"RefineElementDialog.AcceptRefine sends CG_REFINE_ELEMENT(0)")
	_clear_send(s)
	dlg.CancelRefine()
	var p2 := _sent(s)
	_check(p2.size() == Packet.SizeOf("TPacketCGRefineElement") and p2[0] == Packet.HEADER_CG_REFINE_ELEMENT and p2[1] == 255,
		"RefineElementDialog.CancelRefine sends CG_REFINE_ELEMENT(255)")
	dlg.Destroy()

	var chg = uiRefineElement.RefineElementChangeDialog.new()
	chg.LoadWindow()
	chg.SelectElementType(2)
	_clear_send(s)
	chg.AcceptRefine()
	var p3 := _sent(s)
	_check(p3.size() == Packet.SizeOf("TPacketCGRefineElement") and p3[0] == Packet.HEADER_CG_REFINE_ELEMENT and p3[1] == 3,
		"RefineElementChangeDialog.AcceptRefine sends selected elementType + 1 (3)")
	chg.Destroy()


func _test_ui_attr67_add() -> void:
	var s := _reset_stream()
	var wnd = uiAttr67Add.Attr67AddWindow.new()
	_check(wnd.is_loaded, "Attr67AddWindow loads script in _init")
	_clear_send(s)
	wnd.Show()
	var p1 := _sent(s)
	_check(p1.size() >= 2 and p1[0] == Packet.HEADER_CG_ATTR67_ADD and p1[1] == 1,
		"Attr67AddWindow.Show sends CG_ATTR67_ADD open subheader")
	_clear_send(s)
	wnd.Close()
	var p2 := _sent(s)
	_check(p2.size() >= 2 and p2[0] == Packet.HEADER_CG_ATTR67_ADD and p2[1] == 0,
		"Attr67AddWindow.Close sends CG_ATTR67_ADD close subheader")
	wnd.Destroy()


func _test_ui_cube() -> void:
	var s := _reset_stream()
	var wnd = uiCube.CubeWindow.new()
	wnd.LoadWindow()
	wnd.Open()
	wnd.AddCubeResultItem(27001, 1)
	_check(wnd.GetResultCount() == 1, "CubeWindow.AddCubeResultItem records result")
	wnd.cubeItemInfo[0] = 3
	_clear_send(s)
	wnd.__OnAcceptButtonClick()
	_check(_chat_payloads(_sent(s)).has("/cube make"), "CubeWindow accept sends /cube make")
	wnd.Close()
	wnd.Destroy()

	var resWnd = uiCube.CubeResultWindow.new()
	resWnd.LoadWindow()
	resWnd.SetCubeResultItem(27001, 5)
	_check(resWnd.itemVnum == 27001, "CubeResultWindow stores result vnum")
	resWnd.Destroy()


func _test_ui_cube_renewal() -> void:
	var wnd = uicuberenewal.CubeRenewalWindows.new()
	_check(wnd != null and wnd.board != null, "CubeRenewalWindows instantiated and loaded")
	_check(wnd.CheckCategoryIndex("WEAPON") == 1, "CubeRenewalWindows maps WEAPON category to 1")
	_check(wnd.CheckCategoryIndex("UNKNOWN_CAT") == 999, "CubeRenewalWindows falls back to WORLDARD (999)")
	wnd.Close()


func _test_ui_dragon_soul() -> void:
	var dsWnd = uiDragonSoul.DragonSoulWindow.new()
	_check(dsWnd != null and dsWnd.isLoaded == 1, "DragonSoulWindow loaded")
	dsWnd.ActivateDragonSoulByExtern(1)
	_check(dsWnd.isActivated and dsWnd.deckPageIndex == 1, "DragonSoulWindow.ActivateDragonSoulByExtern activates deck 1")
	dsWnd.DeactivateDragonSoul()
	_check(not dsWnd.isActivated, "DragonSoulWindow.DeactivateDragonSoul clears active flag")

	var dsRefine = uiDragonSoul.DragonSoulRefineWindow.new()
	dsRefine.SetInventoryWindows(null, dsWnd)
	dsWnd.SetDragonSoulRefineWindow(dsRefine)
	dsRefine.Show()
	_check(dsRefine.IsShow(), "DragonSoulRefineWindow.Show displays refine window")
	dsRefine.Close()
	dsRefine.Destroy()

	var dsChange = uiDragonSoul.DragonSoulChangeAttrWindow.new()
	_check(dsChange != null and dsChange.isLoaded == 1, "DragonSoulChangeAttrWindow loaded")
	dsChange.Close()
	dsChange.Destroy()
	dsWnd.Destroy()


func _test_ui_sash() -> void:
	var comb = uisash.CombineWindow.new()
	comb.LoadWindow()
	comb.Open()
	_check(comb.IsOpened(), "uisash.CombineWindow.IsOpened true after Open")
	comb.Close()
	if comb.hWnd.m_sizeAnimation != null:
		comb.hWnd.m_sizeAnimation.step(200)
	_check(not comb.IsOpened(), "uisash.CombineWindow.IsOpened false after Close")
	comb.Destroy()

	var absWnd = uisash.AbsorbWindow.new()
	absWnd.LoadWindow()
	absWnd.Open()
	_check(absWnd.IsOpened(), "uisash.AbsorbWindow.IsOpened true after Open")
	absWnd.Close()
	if absWnd.hWnd.m_sizeAnimation != null:
		absWnd.hWnd.m_sizeAnimation.step(200)
	_check(not absWnd.IsOpened(), "uisash.AbsorbWindow.IsOpened false after Close")
	absWnd.Destroy()


func _test_ui_aura() -> void:
	var s := _reset_stream()
	# Create a main character instance so __CanActMainInstance() succeeds for Aura packets.
	var cm := CPythonCharacterManager.Instance()
	var prev_main := cm.GetMainInstancePtr()
	var cd := CInstanceBase.SCreateData.new()
	cd.m_dwVID = 99101; cd.m_dwRace = 0; cd.m_stName = "AuraHero"; cd.m_bType = CInstanceBase.TYPE_PC
	var main_inst: Variant = cm.CreateInstance(cd)
	cm.SetMainInstance(99101)

	var wnd = uiAura.AuraWindow.new()
	wnd.Open(player.AURA_WINDOW_TYPE_GROWTH)
	_check(wnd.isLoaded == 1 and wnd.IsShow(), "AuraWindow.Open loads growth window")
	_clear_send(s)
	wnd.Cancel()
	var p := _sent(s)
	_check(p.size() == Packet.SizeOf("TPacketCGAura") and p[0] == Packet.HEADER_CG_AURA and p[3] == 3,
		"AuraWindow.Cancel sends CG_AURA cancel subheader (3)")
	wnd.CloseWindow()
	wnd.Destroy()

	if main_inst != null:
		cm.DeleteInstance(99101)
	if prev_main != null:
		cm.SetMainInstanceVID(prev_main.GetVirtualID())


func _test_ui_changelook() -> void:
	var wnd = uichangelook.Window_.new()
	wnd.LoadWindow()
	_check(wnd.NumberToMoneyString(1234567) == "1,234,567", "uichangelook.NumberToMoneyString formats thousands")
	wnd.Open()
	_check(wnd.IsOpened(), "uichangelook.Window_.IsOpened true after Open")
	wnd.Close()
	wnd.Destroy()


func _test_ui_switchbot() -> void:
	var wnd = uiSwitchbot.SwitchbotWindow.new()
	_check(wnd != null and wnd.itemTabs.size() > 0, "SwitchbotWindow instantiated with item tabs")
	wnd.SelectSlot(0)
	_check(wnd.GetSelectedSlot() == 0, "SwitchbotWindow.SelectSlot selects slot 0")
	wnd.Open()
	_check(wnd.IsShow(), "SwitchbotWindow.Open shows window")
	wnd.Close()
	wnd.Destroy()
