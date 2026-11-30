extends SceneTree
# Headless tests for all 12 commerce, social, and system modules:
# shop, privateShop, exchange, safebox, guild, messenger,
# sash, changelook, switchbot, cube_renewal, battlepass, biologist.

var _failures: int = 0


class _FakeNetStream:
	extends RefCounted
	var calls: Array = []

	func SendBuildPrivateShopPacket(a0: Variant, a1: Variant, a2: Variant = null, a3: Variant = null, a4: Variant = null) -> void:
		calls.append(["SendBuildPrivateShopPacket", a0, a1, a2, a3, a4])

	func SendBuildPrivateShopPacketLegacy(a0: Variant, a1: Variant) -> void:
		calls.append(["SendBuildPrivateShopPacketLegacy", a0, a1])

	func SendSashClosePacket() -> void:
		calls.append(["SendSashClosePacket"])

	func SendSashAddPacket(tPos: Variant, bPos: int) -> void:
		calls.append(["SendSashAddPacket", tPos, bPos])

	func SendSashRemovePacket(bPos: int) -> void:
		calls.append(["SendSashRemovePacket", bPos])

	func SendSashRefinePacket() -> void:
		calls.append(["SendSashRefinePacket"])

	func SendClClosePacket() -> void:
		calls.append(["SendClClosePacket"])

	func SendClAddPacket(tPos: Variant, bPos: int) -> void:
		calls.append(["SendClAddPacket", tPos, bPos])

	func SendClRemovePacket(bPos: int) -> void:
		calls.append(["SendClRemovePacket", bPos])

	func SendClRefinePacket() -> void:
		calls.append(["SendClRefinePacket"])

	func SendSwitchbotStartPacket(bSlot: int, vec_alts: Array) -> void:
		calls.append(["SendSwitchbotStartPacket", bSlot, vec_alts.size()])

	func SendSwitchbotStopPacket(bSlot: int) -> void:
		calls.append(["SendSwitchbotStopPacket", bSlot])

	func CubeRenewalMakeItem(idx: int, cnt: int, imp: int) -> void:
		calls.append(["CubeRenewalMakeItem", idx, cnt, imp])

	func CubeRenewalClose() -> void:
		calls.append(["CubeRenewalClose"])

	func SendBiologistOpenPacket() -> void:
		calls.append(["SendBiologistOpenPacket"])

	func SendBiologistProvidesMaterialPacket(elixir: int, book: int) -> void:
		calls.append(["SendBiologistProvidesMaterialPacket", elixir, book])

	func SendChosenAffectPacket(affect: int) -> void:
		calls.append(["SendChosenAffectPacket", affect])

	func SendDecreaseTimePacket(idx: int) -> void:
		calls.append(["SendDecreaseTimePacket", idx])


class _FakePlayer:
	extends RefCounted
	var player_name: String = "Hero"
	var statuses: Dictionary = {}
	var item_indices: Dictionary = {}
	var main_pos: Vector3 = Vector3(100.0, 200.0, 0.0)

	func GetName() -> String:
		return player_name

	func GetStatus(point: int) -> int:
		return int(statuses.get(point, 0))

	func GetItemIndex(window_type: Variant, slot: int = -1) -> int:
		if window_type is Dictionary:
			return int(item_indices.get("%d:%d" % [int(window_type.get("window_type", 0)), int(window_type.get("cell", 0))], 0))
		return int(item_indices.get("%d:%d" % [int(window_type), slot], 0))

	func NEW_GetMainActorPosition() -> Vector3:
		return main_pos


class _FakeItemManager:
	extends RefCounted
	var items: Dictionary = {}

	func GetItemDataPointer(vnum: int) -> Variant:
		return items.get(vnum, null)


class _FakeGraphic:
	extends RefCounted

	func ProjectPosition(x: float, y: float, z: float) -> Array:
		return [int(x) + 10, int(y) + 20, 0]


class _FakeHandler:
	extends RefCounted
	var events: Array = []

	func OnLogin(group: int, key: String) -> void:
		events.append(["OnLogin", group, key])

	func OnLogout(group: int, key: String) -> void:
		events.append(["OnLogout", group, key])

	func OnRemoveList(group: int, key: String) -> void:
		events.append(["OnRemoveList", group, key])

	func OnRemoveAllList(group: int) -> void:
		events.append(["OnRemoveAllList", group])

	func BINARY_CUBE_RENEWAL_LOADING() -> void:
		events.append(["BINARY_CUBE_RENEWAL_LOADING"])


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures += 1
		printerr("FAIL: " + msg)


func _run() -> void:
	_test_shop()
	_test_private_shop()
	_test_exchange()
	_test_safebox()
	_test_guild()
	_test_messenger()
	_test_sash()
	_test_changelook()
	_test_switchbot()
	_test_cube_renewal()
	_test_battlepass()
	_test_biologist()
	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _test_shop() -> void:
	var cs: CPythonShop = CPythonShop.Instance()
	cs.Clear()
	var fake_net := _FakeNetStream.new()
	CPythonShop._network_stream_override = fake_net

	_check(shop.IsOpen() == 0, "shop initially closed")
	shop.Open(1, 1)
	_check(shop.IsOpen() == 1, "shop open")
	_check(shop.IsPrivateShop() == 1, "shop is private")
	_check(shop.IsMainPlayerPrivateShop() == 1, "shop is main player private")

	cs.SetTabCount(2)
	cs.SetTabName(0, "Weapons")
	cs.SetTabCoinType(1, shop.SHOP_COIN_TYPE_SECONDARY_COIN)
	_check(shop.GetTabCount() == 2, "shop tab count")
	_check(shop.GetTabName(0) == "Weapons", "shop tab name")
	_check(shop.GetTabCoinType(1) == shop.SHOP_COIN_TYPE_SECONDARY_COIN, "shop tab coin type")
	_check(shop.GetTabName(9) == "", "shop tab name OOB")
	_check(shop.GetTabCoinType(9) == 0xFF, "shop tab coin OOB")

	cs.SetItemData(5, {
		"vnum": 19,
		"count": 3,
		"price": 5000000000,
		"price_type": shop.SHOPEX_ITEM,
		"price_vnum": 71084,
		"transmutation": 299,
		"dwRefineElement": 12,
		"alSockets": [11, 22, 33, 0, 0, 0],
		"aAttr": [{"bType": 1, "sValue": 2000}],
	})
	_check(shop.GetItemID(5) == 19, "shop GetItemID")
	_check(shop.GetItemCount(5) == 3, "shop GetItemCount")
	_check(shop.GetItemPrice(5) == 5000000000, "shop GetItemPrice 64-bit")
	_check(shop.GetItemPriceType(5) == shop.SHOPEX_ITEM, "shop GetItemPriceType")
	_check(shop.GetItemPriceVnum(5) == 71084, "shop GetItemPriceVnum")
	_check(shop.GetItemTransmutation(5) == 299, "shop GetItemTransmutation")
	_check(shop.GetItemRefineElement(5) == 12, "shop GetItemRefineElement")
	_check(shop.GetItemMetinSocket(5, 1) == 22, "shop GetItemMetinSocket")
	_check(shop.GetItemMetinSocket(5, -1) == 0, "shop socket negative OOB")
	_check(shop.GetItemMetinSocket(5, 99) == 0, "shop socket high OOB")
	_check(shop.GetItemAttribute(5, 0) == [1, 2000], "shop GetItemAttribute")
	_check(shop.GetItemAttribute(5, 99) == [0, 0], "shop attr OOB")

	shop.AddPrivateShopItemStock(1, 10, 2, 12345)
	shop.AddPrivateShopItemStock(1, 11, 0, 999)
	_check(shop.GetPrivateShopItemPrice(1, 10) == 12345, "shop stock price")
	shop.BuildPrivateShop("MyShop")
	_check(fake_net.calls.size() == 1 and fake_net.calls[0][0] == "SendBuildPrivateShopPacketLegacy", "shop BuildPrivateShop packet")
	shop.DelPrivateShopItemStock(1, 10)
	_check(shop.GetPrivateShopItemPrice(1, 10) == 0, "shop del stock")
	shop.ClearPrivateShopStock()
	_check(shop.GetPrivateShopItemPrice(1, 11) == 0, "shop clear stock")
	shop.Close()
	_check(shop.IsOpen() == 0, "shop closed")
	CPythonShop._network_stream_override = null


func _test_private_shop() -> void:
	var ps: CPythonPrivateShop = CPythonPrivateShop.Instance()
	var mgr: CPythonPrivateShopManager = CPythonPrivateShopManager.Instance()
	ps.Destroy()

	var fake_net := _FakeNetStream.new()
	var fake_plr := _FakePlayer.new()
	fake_plr.statuses[CPythonPrivateShop.POINT_PRIVATE_SHOP_UNLOCKED_SLOT] = 32
	fake_plr.main_pos = Vector3(103.0, 204.0, 0.0)
	var fake_im := _FakeItemManager.new()
	fake_im.items[19] = {"szLocaleName": "Sword+9"}
	var fake_grp := _FakeGraphic.new()

	CPythonPrivateShop._network_stream_override = fake_net
	CPythonPrivateShop._player_override = fake_plr
	CPythonPrivateShop._item_manager_override = fake_im
	CPythonPrivateShopManager._player_override = fake_plr
	CPythonPrivateShopManager._graphic_override = fake_grp

	privateShop.AddItemStock(1, 2, 5, 1000, 3)
	privateShop.AddItemStock(1, 3, 1, 2500, 2)
	_check(privateShop.GetStockItemPrice(1, 2) == 1000, "privateShop stock gold")
	_check(privateShop.GetStockChequeItemPrice(1, 2) == 3, "privateShop stock cheque")
	_check(privateShop.GetTotalStockGold() == 3500, "privateShop total stock gold")
	_check(privateShop.GetTotalStockCheque() == 5, "privateShop total stock cheque")
	privateShop.BuildPrivateShop("OffShop", 30000, 1, 2)
	_check(fake_net.calls.size() == 1 and fake_net.calls[0][1] == "OffShop", "privateShop BuildPrivateShop")
	privateShop.DeleteItemStock(1, 2)
	_check(privateShop.GetTotalStockGold() == 2500, "privateShop delete stock")
	privateShop.ClearPrivateShopStock()
	_check(privateShop.GetTotalStockGold() == 0, "privateShop clear stock")

	ps.SetLocation(10, 20, 3)
	ps.SetMyTitle("MyOffShop")
	ps.SetTitle("OtherShop")
	ps.SetGold(500)
	ps.SetCheque(4)
	ps.SetPremiumTime(3600)
	ps.SetMyState(privateShop.STATE_OPEN)
	ps.SetState(privateShop.STATE_MODIFY)
	ps.SetPageCount(2)
	ps.SetMyPageCount(1)
	ps.SetUnlockedSlots(16)
	ps.SetActiveVID(777)
	_check(privateShop.GetLocation() == [10, 20, 3], "privateShop GetLocation")
	_check(privateShop.GetMyTitle() == "MyOffShop", "privateShop GetMyTitle")
	_check(privateShop.GetTitle() == "OtherShop", "privateShop GetTitle")
	_check(privateShop.GetGold() == 500, "privateShop GetGold")
	_check(privateShop.GetCheque() == 4, "privateShop GetCheque")
	_check(privateShop.GetPremiumTime() == 3600, "privateShop GetPremiumTime")
	_check(privateShop.GetMyState() == privateShop.STATE_OPEN, "privateShop GetMyState")
	_check(privateShop.GetState() == privateShop.STATE_MODIFY, "privateShop GetState")
	_check(privateShop.GetPageCount() == 2, "privateShop GetPageCount")
	_check(privateShop.GetMyPageCount() == 1, "privateShop GetMyPageCount")
	_check(privateShop.GetActiveVID() == 777, "privateShop GetActiveVID")
	_check(privateShop.GetUnlockedSlots() == 16, "privateShop GetUnlockedSlots other")

	ps.SetMainPlayerPrivateShop(true)
	_check(privateShop.IsMainPlayerPrivateShop() == 1, "privateShop IsMainPlayerPrivateShop")
	_check(privateShop.GetUnlockedSlots() == 32, "privateShop GetUnlockedSlots main")
	ps.SetItemData({
		"wPos": 0, "dwVnum": 19, "dwCount": 2,
		"TPrice": {"llGold": 900, "dwCheque": 1},
		"alSockets": [7, 8, 9, 0, 0, 0],
		"aAttr": [{"bType": 5, "sValue": 12}],
	}, true)
	_check(privateShop.GetItemVnum(0) == 19, "privateShop GetItemVnum")
	_check(privateShop.GetItemCount(0) == 2, "privateShop GetItemCount")
	_check(privateShop.GetItemPrice(0) == 900, "privateShop GetItemPrice")
	_check(privateShop.GetChequeItemPrice(0) == 1, "privateShop GetChequeItemPrice")
	_check(privateShop.GetItemMetinSocket(0, 1) == 8, "privateShop GetItemMetinSocket")
	_check(privateShop.GetItemMetinSocket(0, -1) == 0, "privateShop socket negative OOB")
	_check(privateShop.GetItemAttribute(0, 0) == [5, 12], "privateShop GetItemAttribute")
	_check(privateShop.GetTotalGold() == 1400, "privateShop GetTotalGold")
	_check(privateShop.GetTotalCheque() == 5, "privateShop GetTotalCheque")

	ps.SetSearchItemData({
		"dwShopID": 55, "wPos": 3, "dwVnum": 19, "szOwnerName": "SellerA",
		"dwCount": 1, "TPrice": {"llGold": 700, "dwCheque": 2}, "bState": privateShop.STATE_AVAILABLE,
		"alSockets": [4, 5, 6, 0, 0, 0], "aAttr": [{"bType": 2, "sValue": 10}],
	})
	privateShop.SetSearchResultPage(2)
	_check(privateShop.GetSearchResultMaxCount() == 1, "privateShop search count")
	_check(privateShop.GetSearchResultPage() == 2, "privateShop search page")
	_check(privateShop.GetSearchResult(0) == [19, "SellerA", 1, 700, 2, privateShop.STATE_AVAILABLE], "privateShop GetSearchResult")
	_check(privateShop.GetSearchItemVnum(0) == 19, "privateShop GetSearchItemVnum")
	_check(privateShop.GetSearchItemMetinSocket(0, 2) == 6, "privateShop GetSearchItemMetinSocket")
	_check(privateShop.GetSearchItemAttribute(0, 0) == [2, 10], "privateShop GetSearchItemAttribute")
	_check(privateShop.GetSeachItemVID(0) == 55, "privateShop GetSeachItemVID")
	privateShop.ClearSearchResult()
	_check(privateShop.GetSearchResultMaxCount() == 0, "privateShop ClearSearchResult")

	ps.SetSaleItemData({
		"szCustomer": "BuyerB", "tTime": 1700000000,
		"TItem": {"dwVnum": 19, "dwCount": 1, "TPrice": {"llGold": 800, "dwCheque": 3},
			"alSockets": [1, 2, 3, 0, 0, 0], "aAttr": [{"bType": 3, "sValue": 15}]},
	})
	_check(privateShop.GetSaleItemMaxCount() == 1, "privateShop sale count")
	_check(privateShop.GetSaleItem(0) == ["Sword+9", 1700000000], "privateShop GetSaleItem")
	_check(privateShop.GetSaleCustomerName(0) == "BuyerB", "privateShop GetSaleCustomerName")
	_check(privateShop.GetSaleTime(0) == 1700000000, "privateShop GetSaleTime")
	_check(privateShop.GetSaleItemVnum(0) == 19, "privateShop GetSaleItemVnum")
	_check(privateShop.GetSaleItemCount(0) == 1, "privateShop GetSaleItemCount")
	_check(privateShop.GetSaleItemPrice(0) == 800, "privateShop GetSaleItemPrice")
	_check(privateShop.GetSaleChequeItemPrice(0) == 3, "privateShop GetSaleChequeItemPrice")
	_check(privateShop.GetSaleItemMetinSocket(0, 0) == 1, "privateShop GetSaleItemMetinSocket")
	_check(privateShop.GetSaleItemAttribute(0, 0) == [3, 15], "privateShop GetSaleItemAttribute")

	ps.SetMarketItemPriceDataLoaded(true)
	ps.SetMarketItemPrice(19, 1200, 1)
	_check(privateShop.IsMarketItemPriceDataLoaded() == 1, "privateShop market loaded")
	_check(privateShop.GetMarketItemPrice(19) == [1200, 1], "privateShop market price")
	_check(privateShop.GetMarketItemPrice(9999) == [-1, -1], "privateShop market price missing")

	mgr.CreatePrivateShopInstance(88, 30000, "ShopOwner", 100.0, 200.0, 0.0)
	_check(privateShop.GetName(88) == "ShopOwner", "privateShop GetName")
	_check(privateShop.GetProjectPosition(88, 10) == [110, -180], "privateShop GetProjectPosition")
	_check(absf(privateShop.GetMainCharacterDistance(88) - 5.0) < 0.01, "privateShop GetMainCharacterDistance")
	privateShop.CreatePrivateShopSearchPos("ShopOwner")
	_check(mgr.m_map_selectedPrivateShop.has(88), "privateShop CreatePrivateShopSearchPos")
	privateShop.DeletePrivateShopSearchPos("ShopOwner")
	_check(not mgr.m_map_selectedPrivateShop.has(88), "privateShop DeletePrivateShopSearchPos by name")
	privateShop.CreatePrivateShopSearchPos("ShopOwner")
	privateShop.DeletePrivateShopSearchPos()
	_check(mgr.m_map_selectedPrivateShop.is_empty(), "privateShop DeletePrivateShopSearchPos all")

	_check(privateShop.GetAppearanceDeco(999) == ["", 0], "privateShop deco appearance OOB")
	_check(privateShop.GetTitleDeco(999) == ["", "", ""], "privateShop deco title OOB")
	_check(privateShop.GetAppearanceDecoMaxCount() >= 0, "privateShop deco appearance max")
	_check(privateShop.GetTitleDecoMaxCount() >= 0, "privateShop deco title max")

	CPythonPrivateShop._network_stream_override = null
	CPythonPrivateShop._player_override = null
	CPythonPrivateShop._item_manager_override = null
	CPythonPrivateShopManager._player_override = null
	CPythonPrivateShopManager._graphic_override = null


func _test_exchange() -> void:
	var ex: CPythonExchange = CPythonExchange.Instance()
	ex.Clear()
	ex.Start()
	_check(exchange.isTrading() == 1, "exchange isTrading")
	ex.SetSelfName("Alice")
	ex.SetTargetName("Bob")
	ex.SetSelfRace(0)
	ex.SetTargetRace(2)
	ex.SetSelfLevel(75)
	ex.SetTargetLevel(99)
	ex.SetElkToSelf(100000)
	ex.SetElkToTarget(250000)
	ex.SetAcceptToSelf(1)
	ex.SetAcceptToTarget(0)
	ex.SetItemToSelf(0, 19, 1)
	ex.SetItemToTarget(1, 299, 5)
	ex.SetItemMetinSocketToSelf(0, 0, 28430)
	ex.SetItemMetinSocketToTarget(1, 2, 28431)
	ex.SetItemAttributeToSelf(0, 0, 1, 2000)
	ex.SetItemAttributeToTarget(1, 1, 15, 10)
	ex.SetItemTransmutation(0, 1001, true)
	ex.SetItemTransmutation(1, 1002, false)
	ex.SetItemRefineElementToSelf(0, 42)
	ex.SetItemRefineElementToTarget(1, 43)

	_check(exchange.GetNameFromSelf() == "Alice", "exchange GetNameFromSelf")
	_check(exchange.GetNameFromTarget() == "Bob", "exchange GetNameFromTarget")
	_check(exchange.GetRaceFromSelf() == 0 and exchange.GetRaceFromTarget() == 2, "exchange races")
	_check(exchange.GetLevelFromSelf() == 75 and exchange.GetLevelFromTarget() == 99, "exchange levels")
	_check(exchange.GetElkFromSelf() == 100000 and exchange.GetElkFromTarget() == 250000, "exchange elk")
	_check(exchange.GetAcceptFromSelf() == 1 and exchange.GetAcceptFromTarget() == 0, "exchange accept")
	_check(exchange.GetItemVnumFromSelf(0) == 19 and exchange.GetItemCountFromSelf(0) == 1, "exchange self item")
	_check(exchange.GetItemVnumFromTarget(1) == 299 and exchange.GetItemCountFromTarget(1) == 5, "exchange target item")
	_check(exchange.GetItemMetinSocketFromSelf(0, 0) == 28430, "exchange self socket")
	_check(exchange.GetItemMetinSocketFromTarget(1, 2) == 28431, "exchange target socket")
	_check(exchange.GetItemMetinSocketFromSelf(-1, 0) == 0, "exchange negative pos OOB")
	_check(exchange.GetItemAttributeFromSelf(0, 0) == [1, 2000], "exchange self attr")
	_check(exchange.GetItemAttributeFromTarget(1, 1) == [15, 10], "exchange target attr")
	_check(exchange.GetItemTransmutation(0, true) == 1001, "exchange self transmutation")
	_check(exchange.GetItemTransmutation(1, false) == 1002, "exchange target transmutation")
	_check(exchange.GetItemRefineElementFromSelf(0) == 42, "exchange self refine elem")
	_check(exchange.GetItemRefineElementFromTarget(1) == 43, "exchange target refine elem")

	exchange.SetElkMode(1)
	_check(exchange.GetElkMode() == 1, "exchange elk mode")
	exchange.InitTrading()
	_check(exchange.isTrading() == 0, "exchange InitTrading ends trade")


func _test_safebox() -> void:
	var sb: CPythonSafeBox = CPythonSafeBox.Instance()
	sb.OpenSafeBox(3)
	sb.OpenMall(2)
	sb.SetMoney(99999)
	_check(safebox.GetCurrentSafeboxSize() == 15, "safebox size 5*3")
	_check(safebox.GetMallSize() == 10, "mall size 5*2")
	_check(safebox.GetMoney() == 99999, "safebox money")

	sb.SetItemData(0, {
		"vnum": 19, "count": 2, "flags": 4, "transmutation": 500, "dwRefineElement": 7,
		"alSockets": [10, 20, 30, 0, 0, 0], "aAttr": [{"bType": 1, "sValue": 500}],
	})
	sb.SetMallItemData(1, {
		"vnum": 71084, "count": 50, "transmutation": 600, "dwRefineElement": 8,
		"alSockets": [40, 50, 60, 0, 0, 0], "aAttr": [{"bType": 2, "sValue": 100}],
	})
	_check(safebox.GetItemID(0) == 19, "safebox GetItemID")
	_check(safebox.GetItemCount(0) == 2, "safebox GetItemCount")
	_check(safebox.GetItemFlags(0) == 4, "safebox GetItemFlags")
	_check(safebox.GetItemMetinSocket(0, 1) == 20, "safebox GetItemMetinSocket")
	_check(safebox.GetItemMetinSocket(0, -1) == 0, "safebox socket negative OOB")
	_check(safebox.GetItemAttribute(0, 0) == [1, 500], "safebox GetItemAttribute")
	_check(safebox.GetItemTransmutation(0) == 500, "safebox GetItemTransmutation")
	_check(safebox.GetItemRefineElement(0) == 7, "safebox GetItemRefineElement")

	_check(safebox.GetMallItemID(1) == 71084, "safebox GetMallItemID")
	_check(safebox.GetMallItemCount(1) == 50, "safebox GetMallItemCount")
	_check(safebox.GetMallItemMetinSocket(1, 2) == 60, "safebox GetMallItemMetinSocket")
	_check(safebox.GetMallItemAttribute(1, 0) == [2, 100], "safebox GetMallItemAttribute")
	_check(safebox.GetMallItemTransmutation(1) == 600, "safebox GetMallItemTransmutation")
	_check(safebox.GetMallItemRefineElement(1) == 8, "safebox GetMallItemRefineElement")


func _test_guild() -> void:
	var g: CPythonGuild = CPythonGuild.Instance()
	g.Destroy()
	var fake_plr := _FakePlayer.new()
	fake_plr.player_name = "Leader"
	CPythonGuild._player_override = fake_plr

	g.EnableGuild()
	_check(guild.IsGuildEnable() == 1, "guild IsGuildEnable")
	var info: Dictionary = g.GetGuildInfoRef()
	info["dwGuildID"] = 42
	info["szGuildName"] = "Dragons"
	info["dwMasterPID"] = 101
	info["dwCurrentMemberCount"] = 2
	info["dwMaxMemberCount"] = 32
	info["bHasLand"] = true
	g.SetGuildMoney(500000)
	g.SetGuildEXP(5, 10000)
	g.RegisterGuildName(42, "Dragons")
	g.RegisterGuildName(99, "Rivals")
	g.StartGuildWar(99)
	g.SetGradeData(1, guild.AUTH_ADD_MEMBER | guild.AUTH_NOTICE, "Master")
	g.RegisterMember({"dwPID": 101, "strName": "Leader", "byGrade": 1, "byJob": 0, "byLevel": 80, "byGeneralFlag": 1, "dwOffer": 5000})
	g.RegisterMember({"dwPID": 102, "strName": "Member", "byGrade": 2, "byJob": 1, "byLevel": 60, "byGeneralFlag": 0, "dwOffer": 1000})
	g.RegisterComment(1, "Leader", "Welcome!")
	var sk: Dictionary = g.GetGuildSkillDataRef()
	sk["bySkillPoint"] = 3
	sk["wGuildPoint"] = 120
	sk["wMaxGuildPoint"] = 300
	var levels: Array = sk["bySkillLevel"]
	levels[2] = 7
	guild.SetSkillIndex(151, 2)
	g.SetGuildBuildingList(["building_a"])
	g.SetMarkPathPrefix("10")
	g.RegisterMarkID(42, 1285)

	_check(guild.GetGuildID() == 42, "guild GetGuildID")
	_check(guild.HasGuildLand() == 1, "guild HasGuildLand")
	_check(guild.GetGuildName() == "Dragons", "guild GetGuildName self")
	_check(guild.GetGuildName(99) == "Rivals", "guild GetGuildName by id")
	_check(guild.GetGuildName(999) == "Noname", "guild GetGuildName missing")
	_check(guild.GetGuildMasterName() == "Leader", "guild GetGuildMasterName")
	_check(guild.GetEnemyGuildName(0) == "Rivals", "guild GetEnemyGuildName")
	_check(guild.GetGuildMoney() == 500000, "guild GetGuildMoney")
	_check(guild.GetGuildBoardCommentCount() == 1, "guild board count")
	_check(guild.GetGuildBoardCommentData(0) == [1, "Leader", "Welcome!"], "guild board data")
	_check(guild.GetGuildLevel() == 5, "guild level")
	_check(guild.GetGuildExperience() == [10000, 84000], "guild exp")
	_check(guild.GetGuildMemberCount() == [2, 32], "guild member count info")
	_check(guild.GetGuildMemberLevelSummary() == 140, "guild level sum")
	_check(guild.GetGuildMemberLevelAverage() == 70, "guild level avg")
	_check(guild.GetGuildExperienceSummary() == 6000, "guild exp sum")
	_check(guild.GetGuildSkillPoint() == 3, "guild skill point")
	_check(guild.GetDragonPowerPoint() == [120, 300], "guild dragon power")
	_check(guild.GetGuildSkillLevel(2) == 7, "guild skill level")
	_check(guild.GetSkillIndex(151) == 2, "guild skill index")
	_check(guild.GetSkillLevel(151) == 7, "guild GetSkillLevel")
	_check(guild.GetSkillMaxLevelNew(151) == 7, "guild GetSkillMaxLevelNew")
	_check(guild.GetGradeData(1) == ["Master", guild.AUTH_ADD_MEMBER | guild.AUTH_NOTICE], "guild GetGradeData")
	_check(guild.GetGradeName(1) == "Master", "guild GetGradeName")
	_check(guild.GetMemberCount() == 2, "guild GetMemberCount")
	_check(guild.GetMemberData(0)[1] == "Leader", "guild GetMemberData")
	_check(guild.MemberIndexToPID(0) == 101, "guild MemberIndexToPID")
	_check(guild.IsMember(0) == 1 and guild.IsMember(9) == 0, "guild IsMember")
	_check(guild.IsMemberByName("Member") == 1 and guild.IsMemberByName("Ghost") == 0, "guild IsMemberByName")
	_check(guild.MainPlayerHasAuthority(guild.AUTH_ADD_MEMBER) == 1, "guild MainPlayerHasAuthority true")
	_check(guild.MainPlayerHasAuthority(guild.AUTH_SKILL) == 0, "guild MainPlayerHasAuthority false")
	_check(guild.GetGuildBuildingList() == ["building_a"], "guild GetGuildBuildingList")
	_check(guild.GuildIDToMarkID(42) == 1285, "guild GuildIDToMarkID")
	_check(guild.GetMarkImageFilenameByMarkID(1285) == "mark/10_1.tga", "guild GetMarkImageFilenameByMarkID")
	_check(guild.GetMarkIndexByMarkID(1285) == 5, "guild GetMarkIndexByMarkID")

	guild.Destroy()
	_check(guild.IsGuildEnable() == 0 and guild.GetMemberCount() == 0, "guild Destroy")
	CPythonGuild._player_override = null


func _test_messenger() -> void:
	var handler := _FakeHandler.new()
	messenger.Destroy()
	messenger.SetMessengerHandler(handler)
	var m: CPythonMessenger = CPythonMessenger.Instance()
	m.OnFriendLogin("Alice")
	_check(messenger.IsFriendByName("Alice") == 1, "messenger IsFriendByName true")
	messenger.RemoveFriend("Alice")
	_check(messenger.IsFriendByName("Alice") == 0, "messenger RemoveFriend")
	m.LoginGuildMember("Guildie1")
	m.LogoutGuildMember("Guildie2")
	handler.events.clear()
	messenger.RefreshGuildMember()
	_check(handler.events.size() == 2, "messenger RefreshGuildMember emits 2 events")
	messenger.Destroy()
	_check(messenger.IsFriendByName("Alice") == 0, "messenger Destroy")


func _test_sash() -> void:
	var s: CPythonSash = CPythonSash.Instance()
	s.Clear()
	var fake_net := _FakeNetStream.new()
	CPythonSash._network_stream_override = fake_net

	s.AddMaterial(50000, 0, 12)
	s.AddMaterial(50000, 1, 15)
	s.AddResult(85001, 11, 19)
	_check(sash.GetPrice() == 50000, "sash GetPrice")
	_check(sash.GetAttachedItem(0) == [1, 12], "sash GetAttachedItem 0")
	_check(sash.GetAttachedItem(9) == [0, 0], "sash GetAttachedItem OOB")
	_check(sash.GetResultItem() == [85001, 11, 19], "sash GetResultItem")

	sash.Add(1, 12, 0)
	sash.Remove(0)
	sash.SendRefineRequest()
	sash.SendCloseRequest()
	_check(fake_net.calls.size() == 4, "sash sent 4 packets")
	CPythonSash._network_stream_override = null


func _test_changelook() -> void:
	var cl: CPythonChangeLook = CPythonChangeLook.Instance()
	cl.Clear()
	var fake_net := _FakeNetStream.new()
	CPythonChangeLook._network_stream_override = fake_net

	cl.SetCost(50000000)
	cl.AddMaterial(0, 3)
	cl.AddMaterial(1, 4)
	_check(changelook.GetCost() == 50000000, "changelook GetCost")
	_check(changelook.GetAttachedItem(1) == [1, 4], "changelook GetAttachedItem")
	_check(changelook.GetAttachedItem(9) == [0, 0], "changelook GetAttachedItem OOB")

	changelook.Add(1, 3, 0)
	changelook.Remove(0)
	changelook.SendRefineRequest()
	changelook.SendCloseRequest()
	_check(fake_net.calls.size() == 4, "changelook sent 4 packets")
	CPythonChangeLook._network_stream_override = null


func _test_switchbot() -> void:
	var sb: CPythonSwitchbot = CPythonSwitchbot.Instance()
	sb.Initialize()
	var fake_net := _FakeNetStream.new()
	var fake_plr := _FakePlayer.new()
	fake_plr.item_indices["8:0"] = 19
	var fake_im := _FakeItemManager.new()
	fake_im.items[19] = {"bType": CPythonSwitchbot.ITEM_TYPE_WEAPON, "bSubType": 0}
	CPythonSwitchbot._network_stream_override = fake_net
	CPythonSwitchbot._player_override = fake_plr
	CPythonSwitchbot._item_manager_override = fake_im

	sb.Update({"active": [true, false, false, false, false], "finished": [false, true, false, false, false]})
	_check(switchbot.IsActive(0) == 1 and switchbot.IsActive(1) == 0, "switchbot IsActive")
	_check(switchbot.IsFinished(1) == 1 and switchbot.IsFinished(0) == 0, "switchbot IsFinished")

	switchbot.SetAttribute(0, 0, 0, 15, 10)
	_check(switchbot.GetAttribute(0, 0, 0) == [15, 10], "switchbot GetAttribute")
	_check(switchbot.GetAttribute(0, 0, 99) == [0, 0], "switchbot GetAttribute OOB")

	sb.AddAttributeToMap(CPythonSwitchbot.ATTRIBUTE_SET_WEAPON, 15, 10)
	sb.AddAttributeToMap(CPythonSwitchbot.ATTRIBUTE_SET_WEAPON, 5, 12)
	_check(switchbot.GetAttributesForSet(0) == [[5, 12], [15, 10]], "switchbot GetAttributesForSet sorted")
	_check(switchbot.GetAttributeMaxValue(0, 15) == 10, "switchbot GetAttributeMaxValue")

	switchbot.Start(0)
	switchbot.Stop(0)
	switchbot.Start(5)  # OOB off-by-one guard
	_check(fake_net.calls.size() == 2, "switchbot Start/Stop sent 2 packets, ignored OOB slot 5")
	switchbot.ClearSlot(0)
	_check(switchbot.IsActive(0) == 0 and switchbot.GetAttribute(0, 0, 0) == [0, 0], "switchbot ClearSlot")

	CPythonSwitchbot._network_stream_override = null
	CPythonSwitchbot._player_override = null
	CPythonSwitchbot._item_manager_override = null


func _test_cube_renewal() -> void:
	var cr: CPythonCubeRenewal = CPythonCubeRenewal.Instance()
	cr.ClearList()
	var fake_net := _FakeNetStream.new()
	var handler := _FakeHandler.new()
	CPythonCubeRenewal._network_stream_override = fake_net

	cube_renewal.SetCubeRenewalHandler(handler)
	cr.ReceiveList({
		"vnum_reward": 19, "count_reward": 1, "item_reward_stackable": false,
		"vnum_material_1": 30001, "count_material_1": 5,
		"gold": 10000, "percent": 80, "category": "WEAPON",
	})
	cr.LoadingList()
	_check(handler.events.size() == 1 and handler.events[0][0] == "BINARY_CUBE_RENEWAL_LOADING", "cube_renewal handler called")
	_check(cube_renewal.CountDates() == 1, "cube_renewal CountDates")
	var dates: Array = cube_renewal.GetDates(0)
	_check(dates[0] == 19 and dates[13] == 10000 and dates[14] == 80 and dates[15] == "WEAPON", "cube_renewal GetDates")
	_check(cube_renewal.GetDates(99)[15] == "None", "cube_renewal GetDates OOB")

	cube_renewal.CubeRenewalMakeItem(0, 1, -1)
	cube_renewal.CubeRenewalClose()
	_check(fake_net.calls.size() == 2, "cube_renewal sent 2 packets")
	CPythonCubeRenewal._network_stream_override = null


func _test_battlepass() -> void:
	var bp: CPythonBattlePass = CPythonBattlePass.Instance()
	bp.Destroy()
	var json_str: String = '{"Settings":{"maxDailyMissions":3,"maxWeeklyMissions":2,"endTime":1800000000,"rewardsFree":[[71084,5]],"rewardsPremium":[[71085,10]]},"missions":[{"missionType":"KILL","missionSpecific":"GLOBAL","maxProgress":100,"timeInfo":"DAILY","points":50,"desc":"Kill 100 mobs"}]}'
	_check(bp.InitializeFromJson(json_str), "battlepass InitializeFromJson")
	bp.SetPoints(250)
	bp.SetPremium(true)
	bp.UpdateBattlePass({"missionID": 0, "progress": 45, "endTime": 1799999999, "type": 0})

	_check(battlepass.GetMissionInfo(0) == [100, 50, "Kill 100 mobs"], "battlepass GetMissionInfo")
	_check(battlepass.GetMissionInfo(99) == [0, 0, "None"], "battlepass GetMissionInfo missing")
	_check(battlepass.GetMissions() == [{"id": 0, "type": 0}], "battlepass GetMissions")
	_check(battlepass.GetRewardsFree() == [{"vnum": 71084, "count": 5}], "battlepass GetRewardsFree")
	_check(battlepass.GetRewardsPremium() == [{"vnum": 71085, "count": 10}], "battlepass GetRewardsPremium")
	_check(battlepass.GetMissionProgress(0) == [45, 1799999999, 0], "battlepass GetMissionProgress")
	_check(battlepass.GetPlayerInfo(0) == [250, 1], "battlepass GetPlayerInfo")


func _test_biologist() -> void:
	var bio: CPythonBiologist = CPythonBiologist.Instance()
	bio.Clear()
	var fake_net := _FakeNetStream.new()
	var fake_plr := _FakePlayer.new()
	fake_plr.statuses[CPythonBiologist.POINT_BIOLOGIST_ITEMS_TAKEN] = 7
	CPythonBiologist._network_stream_override = fake_net
	CPythonBiologist._player_override = fake_plr

	bio.SetWindowState(true)
	bio.SetElements("Orc Teeth", 30, 30006, 10, 71035, 71034)
	bio.SetRewardPoints(1, 2, 3, 100, 200, 300)
	bio.SetTime(1800)

	_check(biologist.IsWindowShow() == 1, "biologist IsWindowShow")
	_check(biologist.GetElements() == ["Orc Teeth", 30, 30006, 10, 71035, 71034], "biologist GetElements")
	_check(biologist.GetRewardPoints() == [1, 2, 3, 100, 200, 300], "biologist GetRewardPoints")
	_check(biologist.GetTime() == 1800, "biologist GetTime")
	_check(biologist.GetItemsTaken() == 7, "biologist GetItemsTaken")

	biologist.SendOpenRequest()
	biologist.SendProvidesMaterialRequest(1, 0)
	biologist.SendChosenAffectPacket(2)
	biologist.SendDecreaseTimePacket(0)
	_check(fake_net.calls.size() == 4, "biologist sent 4 packets")
	CPythonBiologist._network_stream_override = null
	CPythonBiologist._player_override = null
