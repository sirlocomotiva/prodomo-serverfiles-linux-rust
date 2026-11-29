extends SceneTree
## Headless end-to-end test for G5 Commerce, Shop, Exchange, Safebox, Private Shop, and Gems UI.

var _failed: int = 0


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		push_error("FAIL: " + msg)
		_failed += 1


func _run() -> void:
	localeInfo.LoadLocaleData()
	_test_shop_and_mall_page()
	_test_exchange()
	_test_safebox_and_mall()
	_test_private_shop_builder()
	_test_private_shop_panel()
	_test_private_shop_search()
	_test_system_gems()

	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 else 1)


func _test_shop_and_mall_page() -> void:
	var dlg = uiShop.ShopDialog.new()
	dlg.LoadDialog()
	_check(dlg.itemSlotWindow != null, "ShopDialog loaded ItemSlot")
	_check(dlg.btnBuy != null and dlg.btnSell != null, "ShopDialog loaded Buy/Sell buttons")

	dlg.OnBuy()
	dlg.OnSell()
	dlg.CancelShopping()
	dlg.OnClickTabButton(1)
	_check(dlg.tabIdx == 1, "ShopDialog tabIdx updated to 1")
	_check(dlg.GetIndexFromSlotPos(3) == shop.SHOP_SLOT_COUNT + 3, "ShopDialog GetIndexFromSlotPos")
	dlg.Close()
	dlg.Destroy()

	var mallPage = uiShop.MallPageDialog.new()
	_check(mallPage != null, "MallPageDialog instantiated")
	mallPage.Destroy()


func _test_exchange() -> void:
	var dlg = uiExchange.ExchangeDialog.new()
	dlg.LoadDialog()
	_check(dlg.OwnerSlot != null and dlg.TargetSlot != null, "ExchangeDialog loaded Owner/Target slots")
	_check(dlg.AcceptButton != null, "ExchangeDialog loaded AcceptButton")

	dlg.OpenDialog()
	_check(dlg.IsShow(), "ExchangeDialog OpenDialog shows window")
	dlg.Refresh()
	dlg.CloseDialog()
	if dlg.hWnd.m_sizeAnimation != null:
		dlg.hWnd.m_sizeAnimation.step(200)
	_check(not dlg.IsShow(), "ExchangeDialog CloseDialog hides window")
	dlg.Destroy()


func _test_safebox_and_mall() -> void:
	var pwd = uiSafebox.PasswordDialog.new()
	pwd.SetTitle("Safebox")
	pwd.SetSendMessage("/safebox_password ")
	pwd.ShowDialog()
	_check(pwd.IsShow(), "PasswordDialog ShowDialog")
	pwd.OnCancel()
	_check(not pwd.IsShow(), "PasswordDialog OnCancel hides")
	pwd.Destroy()

	var chPwd = uiSafebox.ChangePasswordDialog.new()
	chPwd.LoadDialog()
	chPwd.Open()
	_check(chPwd.IsShow(), "ChangePasswordDialog Open")
	chPwd.OnNextFocus(1)
	chPwd.OnNextFocus(2)
	chPwd.OnNextFocus(3)
	chPwd.Close()
	chPwd.Destroy()

	CPythonSafeBox.Instance().OpenSafeBox(safebox.SAFEBOX_SLOT_Y_COUNT * 2)
	var sb = uiSafebox.SafeboxWindow.new()
	sb.ShowWindow(safebox.SAFEBOX_SLOT_Y_COUNT * 2)
	_check(sb.pageButtonList.size() >= 1, "SafeboxWindow created page buttons")
	sb.SelectPage(0)
	sb.RefreshSafebox()
	sb.CommandCloseSafebox()
	_check(not sb.IsShow(), "SafeboxWindow CommandCloseSafebox hides")
	sb.Destroy()

	CPythonSafeBox.Instance().OpenMall(safebox.SAFEBOX_SLOT_Y_COUNT)
	var mall = uiSafebox.MallWindow.new()
	mall.ShowWindow(safebox.SAFEBOX_SLOT_Y_COUNT)
	mall.RefreshMall()
	mall.CommandCloseMall()
	_check(not mall.IsShow(), "MallWindow CommandCloseMall hides")
	mall.Destroy()


func _test_private_shop_builder() -> void:
	uiPrivateShopBuilder.Clear()
	uiPrivateShopBuilder.SetPrivateShopItemPrice(19, 50000)
	_check(uiPrivateShopBuilder.GetPrivateShopItemPrice(19) == 50000, "PrivateShopBuilder item price cache")

	var ad = uiPrivateShopBuilder.PrivateShopAdvertisementBoard.new(null)
	ad.Open(1001, "Best Shop")
	_check(uiPrivateShopBuilder.g_privateShopAdvertisementBoardDict.has(1001), "ADBoard registered")
	ad.MarkSeen()
	_check(ad.bg == "purple", "ADBoard MarkSeen")
	ad.MarkUnseen()
	_check(ad.bg == "new", "ADBoard MarkUnseen")
	uiPrivateShopBuilder.ClearSign()
	_check(uiPrivateShopBuilder.g_privateShopAdvertisementBoardDict.is_empty(), "ClearSign empties dict")

	var builder = uiPrivateShopBuilder.PrivateShopBuilder.new()
	builder.Open("My Test Shop", 1)
	_check(uiPrivateShopBuilder.g_isBuildingPrivateShop, "PrivateShopBuilder Open sets g_isBuildingPrivateShop")
	_check(builder.IsShow(), "PrivateShopBuilder Open shows window")
	builder.Close()
	_check(not uiPrivateShopBuilder.g_isBuildingPrivateShop, "PrivateShopBuilder Close clears g_isBuildingPrivateShop")
	builder.Destroy()


func _test_private_shop_panel() -> void:
	var tb = uiPrivateShop.PrivateShopTitleBoard.new(0)
	tb.Open(2002, "Premium Shop")
	_check(uiPrivateShop.g_privateShopTitleBoardDict.has(2002), "PrivateShopTitleBoard registered")
	uiPrivateShop.DeleteTitleBoard(2002)
	_check(not uiPrivateShop.g_privateShopTitleBoardDict.has(2002), "DeleteTitleBoard removed entry")

	var deco = uiPrivateShop.PrivateShopDecorationDialog.new()
	_check(deco.buttonList.size() == uiPrivateShop.PrivateShopDecorationDialog.SLOT_MAX_COUNT, "PrivateShopDecorationDialog buttons")
	deco.Close()

	var panel = uiPrivateShop.PrivateShopPanel.new()
	panel.Open()
	_check(panel.IsShow(), "PrivateShopPanel Open shows window")
	panel.SetPrivateShopPage(0)
	panel.Close(false)
	_check(not panel.IsShow(), "PrivateShopPanel Close hides window")
	panel.Destroy()


func _test_private_shop_search() -> void:
	var wnd = uiPrivateShopSearch.PrivateShopSeachWindow.new()
	wnd.Open(privateShop.MODE_LOOK)
	_check(wnd.IsShow(), "PrivateShopSeachWindow Open shows window")

	wnd.SetPlayerSearchMode()
	_check(wnd.GetSearchMode() == uiPrivateShopSearch.PrivateShopSeachWindow.PLAYER_SEARCH_MODE, "Player search mode")
	wnd.SetItemSearchMode()
	_check(wnd.GetSearchMode() == uiPrivateShopSearch.PrivateShopSeachWindow.ITEM_SEARCH_MODE, "Item search mode")

	wnd.ChangeFilterMode()
	_check(wnd.filter_mode == uiPrivateShopSearch.PrivateShopSeachWindow.FILTER_DETAILS, "Filter mode toggled to DETAILS")
	wnd.SelectFilterPage("PAGE_2")
	_check(wnd.selectedFilterPage == "PAGE_2", "Filter page switched to PAGE_2")
	wnd.SelectFilterPage("PAGE_1")
	wnd.ChangeFilterMode()
	_check(wnd.filter_mode == uiPrivateShopSearch.PrivateShopSeachWindow.FILTER_CATEGORY, "Filter mode toggled back to CATEGORY")

	wnd.Close()
	_check(not wnd.IsShow(), "PrivateShopSeachWindow Close hides window")
	wnd.Destroy()


func _test_system_gems() -> void:
	var craft = uisystemgems.SelectGems.new()
	craft.LoadWindow()
	_check(craft.CheckGradeStone("Stone+2") == "2", "SelectGems CheckGradeStone")
	craft.Open()
	_check(craft.IsShow(), "SelectGems Open shows window")
	craft.Close()
	_check(not craft.IsShow(), "SelectGems Close hides window")

	var gshop = uisystemgems.SelectGemsShop.new()
	gshop.LoadWindow()
	gshop.Information(28030, 10, 1)
	gshop.SlotsDesblock("1", "0", "0", "0", "0", "0")
	gshop.LoadInformation()
	gshop.Open()
	_check(gshop.IsShow(), "SelectGemsShop Open shows window")
	gshop.Close()
	_check(not gshop.IsShow(), "SelectGemsShop Close hides window")
