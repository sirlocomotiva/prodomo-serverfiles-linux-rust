## Port of PythonNetworkStreamPhaseGameItem.cpp: part of CPythonNetworkStream (see c_python_network_stream.gd).
extends "res://engine/userinterface/c_python_network_stream_phase_game_actor.gd"

# GameType.h:295 EWindows (ENABLE_ATTR_6TH_7TH, ENABLE_AURA_SYSTEM, ENABLE_SWITCHBOT).
const _WINDOW_EQUIPMENT := 2
const _WINDOW_SWITCHBOT := 8
const _EQUIPMENT_START := 180
const _WEAR_MAX := 32

# Packet.h EShopSubHeaders (CG).
const _SHOP_SUBHEADER_CG_END := 0
const _SHOP_SUBHEADER_CG_BUY := 1
const _SHOP_SUBHEADER_CG_SELL := 2
const _SHOP_SUBHEADER_CG_SELL2 := 3

# Packet.h EPacketGCSpecialEffect (SE_*).
const _SE_NONE := 0
const _SE_HPUP_RED := 1
const _SE_SPUP_BLUE := 2
const _SE_SPEEDUP_GREEN := 3
const _SE_DXUP_PURPLE := 4
const _SE_CRITICAL := 5
const _SE_PENETRATE := 6
const _SE_BLOCK := 7
const _SE_DODGE := 8
const _SE_CHINA_FIREWORK := 9
const _SE_SPIN_TOP := 10
const _SE_SUCCESS := 11
const _SE_FAIL := 12
const _SE_FR_SUCCESS := 13
const _SE_LEVELUP_ON_14_FOR_GERMANY := 14
const _SE_LEVELUP_UNDER_15_FOR_GERMANY := 15
const _SE_PERCENT_DAMAGE1 := 16
const _SE_PERCENT_DAMAGE2 := 17
const _SE_PERCENT_DAMAGE3 := 18
const _SE_AUTO_HPUP := 19
const _SE_AUTO_SPUP := 20
const _SE_EQUIP_RAMADAN_RING := 21
const _SE_EQUIP_HALLOWEEN_CANDY := 22
const _SE_EQUIP_HAPPINESS_RING := 23
const _SE_EQUIP_LOVE_PENDANT := 24
const _SE_EFFECT_SASH_SUCCEDED := 25
const _SE_EFFECT_SASH_EQUIP := 26
const _SE_EFFECT_HEALER := 27

# Packet.h EPacketCGDragonSoulSubHeaderType / GC.
const _DS_SUB_HEADER_OPEN := 0
const _DS_SUB_HEADER_REFINE_FAIL := 1
const _DS_SUB_HEADER_REFINE_FAIL_MAX_REFINE := 2
const _DS_SUB_HEADER_REFINE_FAIL_INVALID_MATERIAL := 3
const _DS_SUB_HEADER_REFINE_FAIL_NOT_ENOUGH_MONEY := 4
const _DS_SUB_HEADER_REFINE_FAIL_NOT_ENOUGH_MATERIAL := 5
const _DS_SUB_HEADER_REFINE_FAIL_TOO_MUCH_MATERIAL := 6
const _DS_SUB_HEADER_REFINE_SUCCEED := 7

# Packet.h EFishEventSubHeaders.
const _FISH_EVENT_SUBHEADER_BOX_USE := 0
const _FISH_EVENT_SUBHEADER_SHAPE_ADD := 1
const _FISH_EVENT_SUBHEADER_GC_REWARD := 2
const _FISH_EVENT_SUBHEADER_GC_ENABLE := 3

# InstanceBase.h:492 EFFECT_* constants used by RecvSpecialEffect / RecvSpecificEffect.
const _EFFECT_TEMP := 47


static func _IsEquipCell(pos: Dictionary) -> bool:
	var w := int(pos.get("window_type", 0))
	var c := int(pos.get("cell", 0))
	if w == _WINDOW_INVENTORY or w == _WINDOW_EQUIPMENT:
		return c >= _EQUIPMENT_START and c < _EQUIPMENT_START + _WEAR_MAX
	return false


static func _MakeItemDataFromPacket(pkt: Dictionary, hasFlags: bool) -> Dictionary:
	return {
		"vnum": int(pkt["vnum"]),
		"count": int(pkt["count"]),
		"transmutation": int(pkt.get("transmutation", 0)),
		"dwRefineElement": int(pkt.get("dwRefineElement", 0)),
		"flags": int(pkt["flags"]) if hasFlags else 0,
		"anti_flags": int(pkt["anti_flags"]) if hasFlags else 0,
		"alSockets": (pkt["alSockets"] as Array).duplicate(),
		"aAttr": (pkt["aAttr"] as Array).duplicate(true),
	}


# --- SafeBox ----------------------------------------------------------------------------------


# PythonNetworkStreamPhaseGameItem.cpp:16 CPythonNetworkStream::SendSafeBoxMoneyPacket
func SendSafeBoxMoneyPacket(_byState: int, _dwMoney: int) -> bool:
	push_error("CPythonNetworkStream::SendSafeBoxMoneyPacket - Don't use this function")
	return false


# PythonNetworkStreamPhaseGameItem.cpp:32 CPythonNetworkStream::SendSafeBoxCheckinPacket (__EXTENDED_SAFEBOX__)
func SendSafeBoxCheckinPacket(InventoryPos: Dictionary, bySafeBoxPos: int) -> bool:
	__PlayInventoryItemDropSound(InventoryPos)
	var kSafeboxCheckin := {
		"bHeader": Packet.HEADER_CG_SAFEBOX_CHECKIN,
		"bSafePos": bySafeBoxPos,
		"ItemPos": InventoryPos,
	}
	if not SendPacket("TPacketCGSafeboxCheckin", kSafeboxCheckin):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:50 CPythonNetworkStream::SendSafeBoxCheckoutPacket (__EXTENDED_SAFEBOX__)
func SendSafeBoxCheckoutPacket(bySafeBoxPos: int, InventoryPos: Dictionary) -> bool:
	__PlaySafeBoxItemDropSound(bySafeBoxPos)
	var kSafeboxCheckout := {
		"bHeader": Packet.HEADER_CG_SAFEBOX_CHECKOUT,
		"bSafePos": bySafeBoxPos,
		"ItemPos": InventoryPos,
	}
	if not SendPacket("TPacketCGSafeboxCheckout", kSafeboxCheckout):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:68 CPythonNetworkStream::SendSafeBoxItemMovePacket (__EXTENDED_SAFEBOX__)
func SendSafeBoxItemMovePacket(bySourcePos: int, byTargetPos: int, byCount: int) -> bool:
	__PlaySafeBoxItemDropSound(bySourcePos)
	var kItemMove := {
		"header": Packet.HEADER_CG_SAFEBOX_ITEM_MOVE,
		"pos": {"window_type": _WINDOW_INVENTORY, "cell": bySourcePos},
		"change_pos": {"window_type": _WINDOW_INVENTORY, "cell": byTargetPos},
		"num": byCount & 0xFF,
	}
	if not SendPacket("TPacketCGItemMove", kItemMove):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:85 CPythonNetworkStream::RecvSafeBoxSetPacket
func RecvSafeBoxSetPacket() -> bool:
	var kItemSet := RecvPacket("TPacketGCItemSet2")
	if kItemSet.is_empty():
		return false
	var kItemData := _MakeItemDataFromPacket(kItemSet, true)
	var cell: Dictionary = kItemSet["Cell"]
	_CallInstance("CPythonSafeBox", "SetItemData", [int(cell["cell"]), kItemData])
	_CallGame("__RefreshSafeboxWindow")
	return true


# PythonNetworkStreamPhaseGameItem.cpp:114 CPythonNetworkStream::RecvSafeBoxDelPacket
func RecvSafeBoxDelPacket() -> bool:
	var kItemDel := RecvPacket("TPacketGCItemDel")
	if kItemDel.is_empty():
		return false
	_CallInstance("CPythonSafeBox", "DelItemData", [int(kItemDel["pos"])])
	_CallGame("__RefreshSafeboxWindow")
	return true


# PythonNetworkStreamPhaseGameItem.cpp:128 CPythonNetworkStream::RecvSafeBoxWrongPasswordPacket
func RecvSafeBoxWrongPasswordPacket() -> bool:
	var kSafeboxWrongPassword := RecvPacket("TPacketGCSafeboxWrongPassword")
	if kSafeboxWrongPassword.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "OnSafeBoxError")
	return true


# PythonNetworkStreamPhaseGameItem.cpp:140 CPythonNetworkStream::RecvSafeBoxSizePacket
func RecvSafeBoxSizePacket() -> bool:
	var kSafeBoxSize := RecvPacket("TPacketGCSafeboxSize")
	if kSafeBoxSize.is_empty():
		return false
	var bSize := int(kSafeBoxSize["bSize"])
	_CallInstance("CPythonSafeBox", "OpenSafeBox", [bSize])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "OpenSafeboxWindow", [bSize])
	return true


# PythonNetworkStreamPhaseGameItem.cpp:152 CPythonNetworkStream::RecvSafeBoxMoneyChangePacket
func RecvSafeBoxMoneyChangePacket() -> bool:
	var kMoneyChange := RecvPacket("TPacketGCSafeboxMoneyChange")
	if kMoneyChange.is_empty():
		return false
	_CallInstance("CPythonSafeBox", "SetMoney", [int(kMoneyChange["dwMoney"])])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshSafeboxMoney")
	return true


# --- Mall -------------------------------------------------------------------------------------


# PythonNetworkStreamPhaseGameItem.cpp:170 CPythonNetworkStream::SendMallCheckoutPacket (__EXTENDED_SAFEBOX__)
func SendMallCheckoutPacket(byMallPos: int, InventoryPos: Dictionary) -> bool:
	__PlayMallItemDropSound(byMallPos)
	var kMallCheckoutPacket := {
		"bHeader": Packet.HEADER_CG_MALL_CHECKOUT,
		"bMallPos": byMallPos,
		"ItemPos": InventoryPos,
	}
	if not SendPacket("TPacketCGMallCheckout", kMallCheckoutPacket):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:187 CPythonNetworkStream::RecvMallOpenPacket
func RecvMallOpenPacket() -> bool:
	var kMallOpen := RecvPacket("TPacketGCMallOpen")
	if kMallOpen.is_empty():
		return false
	var bSize := int(kMallOpen["bSize"])
	_CallInstance("CPythonSafeBox", "OpenMall", [bSize])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "OpenMallWindow", [bSize])
	return true


# PythonNetworkStreamPhaseGameItem.cpp:198 CPythonNetworkStream::RecvMallItemSetPacket
func RecvMallItemSetPacket() -> bool:
	var kItemSet := RecvPacket("TPacketGCItemSet2")
	if kItemSet.is_empty():
		return false
	var kItemData := _MakeItemDataFromPacket(kItemSet, true)
	var cell: Dictionary = kItemSet["Cell"]
	_CallInstance("CPythonSafeBox", "SetMallItemData", [int(cell["cell"]), kItemData])
	_CallGame("__RefreshMallWindow")
	return true


# PythonNetworkStreamPhaseGameItem.cpp:225 CPythonNetworkStream::RecvMallItemDelPacket
func RecvMallItemDelPacket() -> bool:
	var kItemDel := RecvPacket("TPacketGCItemDel")
	if kItemDel.is_empty():
		return false
	_CallInstance("CPythonSafeBox", "DelMallItemData", [int(kItemDel["pos"])])
	_CallGame("__RefreshMallWindow")
	return true


# --- Item Recv --------------------------------------------------------------------------------


# PythonNetworkStreamPhaseGameItem.cpp:242 CPythonNetworkStream::RecvItemSetPacket
func RecvItemSetPacket() -> bool:
	var pkt := RecvPacket("TPacketGCItemSet")
	if pkt.is_empty():
		return false
	var kItemData := _MakeItemDataFromPacket(pkt, false)
	var cell: Dictionary = pkt["Cell"]
	_CallInstance("CPythonPlayer", "SetItemData", [cell, kItemData])
	if int(cell["window_type"]) == _WINDOW_SWITCHBOT:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshSwitchbotWindow")
		return true
	_CallGame("__RefreshInventoryWindow")
	return true


# PythonNetworkStreamPhaseGameItem.cpp:277 CPythonNetworkStream::RecvItemSetPacket2
func RecvItemSetPacket2() -> bool:
	var pkt := RecvPacket("TPacketGCItemSet2")
	if pkt.is_empty():
		return false
	var kItemData := _MakeItemDataFromPacket(pkt, true)
	var cell: Dictionary = pkt["Cell"]
	_CallInstance("CPythonPlayer", "SetItemData", [cell, kItemData])
	if int(cell["window_type"]) == _WINDOW_SWITCHBOT:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshSwitchbotWindow")
		return true
	if int(pkt["highlight"]) != 0:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Highlight_Item",
			[int(cell["window_type"]), int(cell["cell"])])
	_CallGame("__RefreshInventoryWindow")
	return true


# PythonNetworkStreamPhaseGameItem.cpp:321 CPythonNetworkStream::RecvItemUsePacket
func RecvItemUsePacket() -> bool:
	var pkt := RecvPacket("TPacketGCItemUse")
	if pkt.is_empty():
		return false
	_CallGame("__RefreshInventoryWindow")
	return true


# PythonNetworkStreamPhaseGameItem.cpp:332 CPythonNetworkStream::RecvItemUpdatePacket
func RecvItemUpdatePacket() -> bool:
	var pkt := RecvPacket("TPacketGCItemUpdate")
	if pkt.is_empty():
		return false
	var cell: Dictionary = pkt["Cell"]
	_CallInstance("CPythonPlayer", "SetItemCount", [cell, int(pkt["count"])])
	_CallInstance("CPythonPlayer", "SetItemRefineElement", [cell, int(pkt["dwRefineElement"])])
	_CallInstance("CPythonPlayer", "SetItemTransmutation", [cell, int(pkt["transmutation"])])
	var sockets: Array = pkt["alSockets"]
	for i in Packet.ITEM_SOCKET_SLOT_MAX_NUM:
		_CallInstance("CPythonPlayer", "SetItemMetinSocket", [cell, i, int(sockets[i])])
	var attrs: Array = pkt["aAttr"]
	for j in Packet.ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		var attr: Dictionary = attrs[j]
		_CallInstance("CPythonPlayer", "SetItemAttribute", [cell, j, int(attr["bType"]), int(attr["sValue"])])
	_CallGame("__RefreshInventoryWindow")
	return true


# PythonNetworkStreamPhaseGameItem.cpp:356 CPythonNetworkStream::RecvItemGroundAddPacket
func RecvItemGroundAddPacket() -> bool:
	var pkt := RecvPacket("TPacketGCItemGroundAdd")
	if pkt.is_empty():
		return false
	var pos := [int(pkt["lX"]), int(pkt["lY"])]
	__GlobalPositionToLocalPosition(pos)
	_CallInstance("CPythonItem", "CreateItem",
		[int(pkt["dwVID"]), int(pkt["dwVnum"]), int(pos[0]), int(pos[1]), int(pkt["lZ"])])
	return true


# PythonNetworkStreamPhaseGameItem.cpp:375 CPythonNetworkStream::RecvItemOwnership
func RecvItemOwnership() -> bool:
	var p := RecvPacket("TPacketGCItemOwnership")
	if p.is_empty():
		return false
	_CallInstance("CPythonItem", "SetOwnership", [int(p["dwVID"]), Packet.CString(p["szName"])])
	return true


# PythonNetworkStreamPhaseGameItem.cpp:386 CPythonNetworkStream::RecvItemGroundDelPacket
func RecvItemGroundDelPacket() -> bool:
	var pkt := RecvPacket("TPacketGCItemGroundDel")
	if pkt.is_empty():
		return false
	_CallInstance("CPythonItem", "DeleteItem", [int(pkt["vid"])])
	return true


# --- QuickSlot Recv ---------------------------------------------------------------------------


# PythonNetworkStreamPhaseGameItem.cpp:399 CPythonNetworkStream::RecvQuickSlotAddPacket
func RecvQuickSlotAddPacket() -> bool:
	var pkt := RecvPacket("TPacketGCQuickSlotAdd")
	if pkt.is_empty():
		return false
	var slot: Dictionary = pkt["slot"]
	_CallInstance("CPythonPlayer", "AddQuickSlot",
		[int(pkt["pos"]), int(slot["Type"]), int(slot["Position"])])
	_CallGame("__RefreshInventoryWindow")
	return true


# PythonNetworkStreamPhaseGameItem.cpp:414 CPythonNetworkStream::RecvQuickSlotDelPacket
func RecvQuickSlotDelPacket() -> bool:
	var pkt := RecvPacket("TPacketGCQuickSlotDel")
	if pkt.is_empty():
		return false
	_CallInstance("CPythonPlayer", "DeleteQuickSlot", [int(pkt["pos"])])
	_CallGame("__RefreshInventoryWindow")
	return true


# PythonNetworkStreamPhaseGameItem.cpp:429 CPythonNetworkStream::RecvQuickSlotMovePacket
func RecvQuickSlotMovePacket() -> bool:
	var pkt := RecvPacket("TPacketGCQuickSlotSwap")
	if pkt.is_empty():
		return false
	_CallInstance("CPythonPlayer", "MoveQuickSlot", [int(pkt["pos"]), int(pkt["change_pos"])])
	_CallGame("__RefreshInventoryWindow")
	return true


# --- Shop Send --------------------------------------------------------------------------------


# PythonNetworkStreamPhaseGameItem.cpp:449 CPythonNetworkStream::SendShopEndPacket
func SendShopEndPacket() -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGShop", {"header": Packet.HEADER_CG_SHOP, "subheader": _SHOP_SUBHEADER_CG_END}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:467 CPythonNetworkStream::SendShopBuyPacket
func SendShopBuyPacket(bPos: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGShop", {"header": Packet.HEADER_CG_SHOP, "subheader": _SHOP_SUBHEADER_CG_BUY}):
		return false
	if not Send(PackedByteArray([1, bPos & 0xFF])):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:498 CPythonNetworkStream::SendShopSellPacket
func SendShopSellPacket(bySlot: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGShop", {"header": Packet.HEADER_CG_SHOP, "subheader": _SHOP_SUBHEADER_CG_SELL}):
		return false
	if not Send(PackedByteArray([bySlot & 0xFF])):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:527 CPythonNetworkStream::SendShopSellPacketNew
func SendShopSellPacketNew(bySlot: int, byCount: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGShop", {"header": Packet.HEADER_CG_SHOP, "subheader": _SHOP_SUBHEADER_CG_SELL2}):
		return false
	var payload := PackedByteArray()
	payload.resize(3)
	payload[0] = bySlot & 0xFF
	payload.encode_u16(1, byCount & 0xFFFF)
	if not Send(payload):
		return false
	return SendSequence()


# --- Item Send --------------------------------------------------------------------------------


# PythonNetworkStreamPhaseGameItem.cpp:561 CPythonNetworkStream::SendItemUsePacket
func SendItemUsePacket(pos: Dictionary) -> bool:
	if not __CanActMainInstance():
		return true
	if __IsEquipItemInSlot(pos):
		if bool(_CallInstance("CPythonExchange", "isTrading", [], false)):
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_AppendNotifyMessage", ["CANNOT_EQUIP_EXCHANGE"])
			return true
		if bool(_CallInstance("CPythonShop", "IsOpen", [], false)):
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_AppendNotifyMessage", ["CANNOT_EQUIP_SHOP"])
			return true
		if bool(_CallGame("__IsPlayerAttacking")):
			return true
	__PlayInventoryItemUseSound(pos)
	if not SendPacket("TPacketCGItemUse", {"header": Packet.HEADER_CG_ITEM_USE, "pos": pos}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:599 CPythonNetworkStream::SendItemUseToItemPacket
func SendItemUseToItemPacket(source_pos: Dictionary, target_pos: Dictionary) -> bool:
	if not __CanActMainInstance():
		return true
	var pkt := {
		"header": Packet.HEADER_CG_ITEM_USE_TO_ITEM,
		"source_pos": source_pos,
		"target_pos": target_pos,
	}
	if not SendPacket("TPacketCGItemUseToItem", pkt):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:622 CPythonNetworkStream::SendItemDropPacket
func SendItemDropPacket(pos: Dictionary, elk: int) -> bool:
	if not __CanActMainInstance():
		return true
	var pkt := {
		"header": Packet.HEADER_CG_ITEM_DROP,
		"pos": pos,
		"elk": elk,
	}
	if not SendPacket("TPacketCGItemDrop", pkt):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:641 CPythonNetworkStream::SendItemDestroyPacket
func SendItemDestroyPacket(pos: Dictionary) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGItemDestroy", {"header": Packet.HEADER_CG_ITEM_DESTROY, "pos": pos}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:656 CPythonNetworkStream::SendItemDropPacketNew
func SendItemDropPacketNew(pos: Dictionary, elk: int, count: int) -> bool:
	if not __CanActMainInstance():
		return true
	var pkt := {
		"header": Packet.HEADER_CG_ITEM_DROP2,
		"pos": pos,
		"gold": elk,
		"count": count & 0xFF,
	}
	if not SendPacket("TPacketCGItemDrop2", pkt):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:675 CPythonNetworkStream::__IsEquipItemInSlot
func __IsEquipItemInSlot(uSlotPos: Dictionary) -> bool:
	return bool(_CallInstance("CPythonPlayer", "IsEquipItemInSlot", [uSlotPos], false))


# PythonNetworkStreamPhaseGameItem.cpp:681 CPythonNetworkStream::__PlayInventoryItemUseSound
func __PlayInventoryItemUseSound(uSlotPos: Dictionary) -> void:
	var dwItemID := int(_CallInstance("CPythonPlayer", "GetItemIndex", [uSlotPos], 0))
	_CallInstance("CPythonItem", "PlayUseSound", [dwItemID])


# PythonNetworkStreamPhaseGameItem.cpp:690 CPythonNetworkStream::__PlayInventoryItemDropSound
func __PlayInventoryItemDropSound(uSlotPos: Dictionary) -> void:
	var dwItemID := int(_CallInstance("CPythonPlayer", "GetItemIndex", [uSlotPos], 0))
	_CallInstance("CPythonItem", "PlayDropSound", [dwItemID])


# PythonNetworkStreamPhaseGameItem.cpp:710 CPythonNetworkStream::__PlaySafeBoxItemDropSound
func __PlaySafeBoxItemDropSound(uSlotPos: int) -> void:
	var outItemID: Array = [0]
	if not bool(_CallInstance("CPythonSafeBox", "GetSlotItemID", [uSlotPos, outItemID], false)):
		return
	_CallInstance("CPythonItem", "PlayDropSound", [int(outItemID[0])])


# PythonNetworkStreamPhaseGameItem.cpp:721 CPythonNetworkStream::__PlayMallItemDropSound
func __PlayMallItemDropSound(uSlotPos: int) -> void:
	var outItemID: Array = [0]
	if not bool(_CallInstance("CPythonSafeBox", "GetSlotMallItemID", [uSlotPos, outItemID], false)):
		return
	_CallInstance("CPythonItem", "PlayDropSound", [int(outItemID[0])])


# PythonNetworkStreamPhaseGameItem.cpp:732 CPythonNetworkStream::SendItemMovePacket
func SendItemMovePacket(pos: Dictionary, change_pos: Dictionary, num: int) -> bool:
	if not __CanActMainInstance():
		return true
	if __IsEquipItemInSlot(pos):
		if bool(_CallInstance("CPythonExchange", "isTrading", [], false)):
			if _IsEquipCell(pos) or _IsEquipCell(change_pos):
				_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_AppendNotifyMessage", ["CANNOT_EQUIP_EXCHANGE"])
				return true
		if bool(_CallInstance("CPythonShop", "IsOpen", [], false)):
			if _IsEquipCell(pos) or _IsEquipCell(change_pos):
				_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_AppendNotifyMessage", ["CANNOT_EQUIP_SHOP"])
				return true
		if bool(_CallGame("__IsPlayerAttacking")):
			return true
	__PlayInventoryItemDropSound(pos)
	var pkt := {
		"header": Packet.HEADER_CG_ITEM_MOVE,
		"pos": pos,
		"change_pos": change_pos,
		"num": num & 0xFFFF,
	}
	if not SendPacket("TPacketCGItemMove", pkt):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:778 CPythonNetworkStream::SendItemPickUpPacket
func SendItemPickUpPacket(vid: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGItemPickUp", {"header": Packet.HEADER_CG_ITEM_PICKUP, "vid": vid}):
		return false
	return SendSequence()


# --- QuickSlot Send ---------------------------------------------------------------------------


# PythonNetworkStreamPhaseGameItem.cpp:797 CPythonNetworkStream::SendQuickSlotAddPacket
func SendQuickSlotAddPacket(wpos: int, type: int, pos: int) -> bool:
	if not __CanActMainInstance():
		return true
	var pkt := {
		"header": Packet.HEADER_CG_QUICKSLOT_ADD,
		"pos": wpos & 0xFF,
		"slot": {"Type": type & 0xFF, "Position": pos & 0xFF},
	}
	if not SendPacket("TPacketCGQuickSlotAdd", pkt):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:818 CPythonNetworkStream::SendQuickSlotDelPacket
func SendQuickSlotDelPacket(pos: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGQuickSlotDel", {"header": Packet.HEADER_CG_QUICKSLOT_DEL, "pos": pos & 0xFF}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:837 CPythonNetworkStream::SendQuickSlotMovePacket
func SendQuickSlotMovePacket(pos: int, change_pos: int) -> bool:
	if not __CanActMainInstance():
		return true
	var pkt := {
		"header": Packet.HEADER_CG_QUICKSLOT_SWAP,
		"pos": pos & 0xFF,
		"change_pos": change_pos & 0xFF,
	}
	if not SendPacket("TPacketCGQuickSlotSwap", pkt):
		return false
	return SendSequence()


# --- Effects, DragonSoul, FishEvent -----------------------------------------------------------


# PythonNetworkStreamPhaseGameItem.cpp:857 CPythonNetworkStream::RecvSpecialEffect
func RecvSpecialEffect() -> bool:
	var kSpecialEffect := RecvPacket("TPacketGCSpecialEffect")
	if kSpecialEffect.is_empty():
		return false

	var effect := -1
	var bPlayPotionSound := false
	var bAttachEffect := true
	var seType := int(kSpecialEffect["type"])
	match seType:
		_SE_HPUP_RED:
			effect = 19
			bPlayPotionSound = true
		_SE_SPUP_BLUE:
			effect = 20
			bPlayPotionSound = true
		_SE_SPEEDUP_GREEN:
			effect = 21
			bPlayPotionSound = true
		_SE_DXUP_PURPLE:
			effect = 22
			bPlayPotionSound = true
		_SE_CRITICAL:
			effect = 23
		_SE_PENETRATE:
			effect = 24
		_SE_BLOCK:
			effect = 25
		_SE_DODGE:
			effect = 26
		_SE_CHINA_FIREWORK:
			effect = 27
			bAttachEffect = false
		_SE_SPIN_TOP:
			effect = 28
			bAttachEffect = false
		_SE_SUCCESS:
			effect = 29
			bAttachEffect = false
		_SE_FAIL:
			effect = 30
		_SE_FR_SUCCESS:
			effect = 31
			bAttachEffect = false
		_SE_LEVELUP_ON_14_FOR_GERMANY:
			effect = 32
			bAttachEffect = false
		_SE_LEVELUP_UNDER_15_FOR_GERMANY:
			effect = 33
			bAttachEffect = false
		_SE_PERCENT_DAMAGE1:
			effect = 34
		_SE_PERCENT_DAMAGE2:
			effect = 35
		_SE_PERCENT_DAMAGE3:
			effect = 36
		_SE_AUTO_HPUP:
			effect = 37
		_SE_AUTO_SPUP:
			effect = 38
		_SE_EQUIP_RAMADAN_RING:
			effect = 39
		_SE_EQUIP_HALLOWEEN_CANDY:
			effect = 40
		_SE_EQUIP_HAPPINESS_RING:
			effect = 41
		_SE_EQUIP_LOVE_PENDANT:
			effect = 42
		_SE_EFFECT_SASH_SUCCEDED:
			effect = 43
		_SE_EFFECT_SASH_EQUIP:
			effect = 44
		_SE_EFFECT_HEALER:
			effect = 46
		_:
			push_error("%d is not a special effect number. TPacketGCSpecialEffect" % seType)

	var vid := int(kSpecialEffect["vid"])
	if bPlayPotionSound:
		if bool(_CallInstance("CPythonPlayer", "IsMainCharacterIndex", [vid], false)):
			_CallInstance("CPythonItem", "PlayUsePotionSound")

	# ENABLE_GRAPHIC_ON_OFF
	var effectLevel := int(_CallInstance("CPythonSystem", "GetEffectLevel", [], 0))
	if effect != -1 and effectLevel != 4:
		var shouldShow := (effectLevel == 0 or effectLevel == 2) \
			or ((effectLevel == 1 or effectLevel == 3) and bool(_CallInstance("CPythonPlayer", "IsMainCharacterIndex", [vid], false)))
		if shouldShow:
			var pInstance: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [vid], null)
			if pInstance != null:
				if bAttachEffect:
					_CallMember(pInstance, "CInstanceBase", "AttachSpecialEffect", [effect])
				else:
					_CallMember(pInstance, "CInstanceBase", "CreateSpecialEffect", [effect])
	return true


# PythonNetworkStreamPhaseGameItem.cpp:1022 CPythonNetworkStream::RecvSpecificEffect
func RecvSpecificEffect() -> bool:
	var kSpecificEffect := RecvPacket("TPacketGCSpecificEffect")
	if kSpecificEffect.is_empty():
		return false
	var pInstance: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(kSpecificEffect["vid"])], null)
	if pInstance != null:
		_CallFree("CInstanceBase", "RegisterEffect", [_EFFECT_TEMP, "", Packet.CString(kSpecificEffect["effect_file"]), false])
		_CallMember(pInstance, "CInstanceBase", "AttachSpecialEffect", [_EFFECT_TEMP])
	return true


# PythonNetworkStreamPhaseGameItem.cpp:1040 CPythonNetworkStream::RecvDragonSoulRefine
func RecvDragonSoulRefine() -> bool:
	var kDragonSoul := RecvPacket("TPacketGCDragonSoulRefine")
	if kDragonSoul.is_empty():
		return false
	var sub := int(kDragonSoul["bSubType"])
	var pos: Dictionary = kDragonSoul["Pos"]
	match sub:
		_DS_SUB_HEADER_OPEN:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_DragonSoulRefineWindow_Open")
		_DS_SUB_HEADER_REFINE_FAIL, _DS_SUB_HEADER_REFINE_FAIL_MAX_REFINE, \
		_DS_SUB_HEADER_REFINE_FAIL_INVALID_MATERIAL, _DS_SUB_HEADER_REFINE_FAIL_NOT_ENOUGH_MONEY, \
		_DS_SUB_HEADER_REFINE_FAIL_NOT_ENOUGH_MATERIAL, _DS_SUB_HEADER_REFINE_FAIL_TOO_MUCH_MATERIAL:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_DragonSoulRefineWindow_RefineFail",
				[sub, int(pos["window_type"]), int(pos["cell"])])
		_DS_SUB_HEADER_REFINE_SUCCEED:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_DragonSoulRefineWindow_RefineSucceed",
				[int(pos["window_type"]), int(pos["cell"])])
	return true


# PythonNetworkStreamPhaseGameItem.cpp:1078 CPythonNetworkStream::SendFishBoxUse (ENABLE_FISH_EVENT)
func SendFishBoxUse(bWindow: int, wCell: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGFishEvent", {
		"bHeader": Packet.HEADER_CG_FISH_EVENT_SEND,
		"bSubheader": _FISH_EVENT_SUBHEADER_BOX_USE,
	}):
		return false
	var payload := PackedByteArray()
	payload.resize(3)
	payload[0] = bWindow & 0xFF
	payload.encode_u16(1, wCell & 0xFFFF)
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:1108 CPythonNetworkStream::SendFishShapeAdd (ENABLE_FISH_EVENT)
func SendFishShapeAdd(bPos: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGFishEvent", {
		"bHeader": Packet.HEADER_CG_FISH_EVENT_SEND,
		"bSubheader": _FISH_EVENT_SUBHEADER_SHAPE_ADD,
	}):
		return false
	if not Send(PackedByteArray([bPos & 0xFF])):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGameItem.cpp:1132 CPythonNetworkStream::RecvFishEventInfo (ENABLE_FISH_EVENT)
func RecvFishEventInfo() -> bool:
	var pkt := RecvPacket("TPacketGCFishEventInfo")
	if pkt.is_empty():
		return false
	var first := int(pkt["dwFirstArg"])
	var second := int(pkt["dwSecondArg"])
	match int(pkt["bSubheader"]):
		_FISH_EVENT_SUBHEADER_BOX_USE:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "MiniGameFishUse", [first, second])
		_FISH_EVENT_SUBHEADER_SHAPE_ADD:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "MiniGameFishAdd", [first, second])
		_FISH_EVENT_SUBHEADER_GC_REWARD:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "MiniGameFishReward", [first])
		_FISH_EVENT_SUBHEADER_GC_ENABLE:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "MiniGameFishEvent", [first, second])
	return true
