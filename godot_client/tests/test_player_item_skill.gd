extends SceneTree

var _failures: int = 0
var _passed: int = 0


func _init() -> void:
	call_deferred("_run")


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures += 1
		printerr("FAIL: " + msg)


func _run() -> void:
	await process_frame

	_test_item_proto_and_module()
	_test_item_ground_and_sounds()
	_test_skill_poly_and_module()
	_test_player_inventory_and_slots()
	_test_player_refine_and_metin()
	_test_player_status_skills_quickslots()
	_test_player_party_target_misc()

	_test_player_instances_pvp_input_and_packets()
	print("test_player_item_skill: %d passed, %d failed" % [_passed, _failures])
	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _test_item_proto_and_module() -> void:
	var item_mgr := CItemManager.Instance()
	var ok := item_mgr.LoadItemTable("locale/item_proto/ro")
	_assert(ok or not item_mgr.m_ItemMap.is_empty(), "CItemManager loads item_proto")
	item_mgr.LoadItemList("locale/common/item_list.txt")
	item_mgr.LoadItemDesc("locale/itemdesc/ro.txt")

	# Select Sword+0 (vnum 10)
	item.SelectItem(10)
	_assert(item.GetItemType() == CItemData.ITEM_TYPE_WEAPON, "Sword+0 is ITEM_TYPE_WEAPON")
	_assert(item.GetItemSubType() == CItemData.WEAPON_SWORD, "Sword+0 is WEAPON_SWORD")
	var sz: Array = item.GetItemSize()
	_assert(sz.size() == 2 and int(sz[0]) == 1 and int(sz[1]) >= 1, "GetItemSize returns [1, size]")
	_assert(item.IsEquipmentVID(10) == 1, "Sword+0 IsEquipmentVID == 1")
	_assert(item.GetApplyPoint(CItemData.APPLY_MAX_HP) == 6, "GetApplyPoint(APPLY_MAX_HP) == 6")
	_assert(item.IsWeddingItem(11901) == 1, "IsWeddingItem(11901) == 1")
	_assert(item.IsWeddingItem(10) == 0, "IsWeddingItem(10) == 0")

	# Two-handed weapon attack speed decrease check (Glaive+0 = 3000)
	if item_mgr.GetItemDataPointer(3000) != null:
		item.SelectItem(3000)
		var aff: Array = item.GetAffect(0)
		_assert(aff.size() == 2, "2H weapon GetAffect returns [type, val]")

	# Name search
	var found: Array = item.GetItemByName(item.GetItemNameByVnum(10))
	_assert(found.size() == 2 and int(found[0]) > 0, "GetItemByName finds sword")
	var lst: Variant = item.GetItemListByName(item.GetItemNameByVnum(10))
	_assert(lst is Array and (lst as Array).size() >= 1, "GetItemListByName returns matches")

	# Stack attr negative bounds
	_assert(item.GetTypeBonus(-1) == 0, "GetTypeBonus(-1) == 0")
	_assert(item.GetBonusType(99) == 0, "GetBonusType(99) == 0")


func _test_item_ground_and_sounds() -> void:
	item.SetUseSoundFileName(item.USESOUND_WEAPON, "sound/ui/equip_metal_weapon.wav")
	item.SetDropSoundFileName(item.DROPSOUND_WEAPON, "sound/ui/drop_metal_weapon.wav")
	_assert(CPythonItem.Instance().PlayUseSound(10) == "sound/ui/equip_metal_weapon.wav", "PlayUseSound weapon")
	_assert(CPythonItem.Instance().PlayDropSound(10) == "sound/ui/drop_metal_weapon.wav", "PlayDropSound weapon")

	item.CreateItem(9001, 10, 100.0, 200.0, 0.0, false)
	_assert(CPythonItem.Instance().GetCloseItem(Vector3(100.0, 200.0, 0.0), 50) == 9001, "GetCloseItem finds 9001")
	item.DeleteItem(9001)
	_assert(CPythonItem.Instance().GetCloseItem(Vector3(100.0, 200.0, 0.0), 50) == null, "DeleteItem removes 9001")


func _test_skill_poly_and_module() -> void:
	# CPoly direct test
	var poly := CPythonSkill.CPoly.new()
	poly.SetStr("(10 + 5 * k) * 2 - min(4, 9)")
	_assert(poly.Analyze(), "CPoly Analyze succeeds")
	poly.SetVar("k", 3.0)
	_assert(absf(poly.Eval() - 46.0) < 0.001, "CPoly Eval == 46.0")

	var sk_mgr := CPythonSkill.Instance()
	sk_mgr.Destroy()
	var ok_desc := sk_mgr.RegisterSkillDesc("locale/skilldesc/ro.txt")
	var ok_tbl := sk_mgr.RegisterSkillTable("locale/common/SkillTable.txt")
	_assert(ok_desc, "RegisterSkillDesc loads ro.txt")
	_assert(ok_tbl, "RegisterSkillTable loads skilltable.txt")

	# Skill 1 (Three-Way Cut)
	_assert(skill.GetSkillType(1) == skill.SKILL_TYPE_ACTIVE, "Skill 1 is SKILL_TYPE_ACTIVE")
	_assert(not str(skill.GetSkillName(1)).is_empty(), "Skill 1 has name")
	_assert(skill.GetSkillMaxLevel(1) >= 20, "Skill 1 max level >= 20")
	_assert(skill.GetSkillCoolTime(1, 0.5) >= 0, "Skill 1 cooltime >= 0")
	_assert(skill.GetSkillNeedSP(1, 0.5) >= 0, "Skill 1 need SP >= 0")
	_assert(skill.CanUseSkill(1) == 1, "Skill 1 CanUseSkill == 1")
	_assert(skill.IsLevelUpSkill(1) == 1, "Skill 1 IsLevelUpSkill == 1")
	_assert(skill.GetSkillAffectDescriptionCount(1) >= 1, "Skill 1 has affect descriptions")
	var aff_desc: String = str(skill.GetSkillAffectDescription(1, 0, 0.5))
	_assert(not aff_desc.is_empty(), "Skill 1 affect description formatted")

	# Aura of the Sword (4) is toggle or active with duration
	_assert(skill.GetDuration(4, 0.5) >= 0, "Skill 4 GetDuration >= 0")


func _test_player_inventory_and_slots() -> void:
	player.Clear()
	player.SetItemData(0, 10, 1)
	_assert(player.isItem(0) == 1, "Slot 0 has item")
	_assert(player.GetItemIndex(0) == 10, "Slot 0 vnum == 10")
	_assert(player.GetItemCount(0) == 1, "Slot 0 count == 1")
	_assert(player.GetItemCountByVnum(10) == 1, "GetItemCountByVnum(10) == 1")
	_assert(player.GetItemSlotIndex(10) == 0, "GetItemSlotIndex(10) == 0")
	_assert(player.IsSameItemVnum(10) == 1, "IsSameItemVnum(10) == 1")
	_assert(player.GetItemTypeBySlot(0) == CItemData.ITEM_TYPE_WEAPON, "GetItemTypeBySlot(0) == WEAPON")
	_assert(player.GetItemSubTypeBySlot(0) == CItemData.WEAPON_SWORD, "GetItemSubTypeBySlot(0) == SWORD")

	# Multi-cell check: sword size 2 occupies slot 0 and slot 5
	_assert(not CPythonPlayer.Instance().IsAvailableSlot(GameType.TItemPos(GameType.INVENTORY, 5), 1),
		"Slot 5 blocked by 2-cell sword in slot 0")
	_assert(CPythonPlayer.Instance().IsAvailableSlot(GameType.TItemPos(GameType.INVENTORY, 1), 1),
		"Slot 1 available")

	# Metin sockets & attributes
	player.SetItemMetinSocket(0, 0, 1)
	_assert(player.GetItemMetinSocket(0, 0) == 1, "Metin socket 0 == 1")
	player.SetItemAttribute(0, 0, CItemData.APPLY_MAX_HP, 2000)
	var attr: Array = player.GetItemAttribute(0, 0)
	_assert(int(attr[0]) == CItemData.APPLY_MAX_HP and int(attr[1]) == 2000, "Item attribute 0 matches")
	_assert(player.IsValuableItem(0) == 1, "Weapon with attr is valuable")
	_assert(player.GetItemLink(0).contains("|Hitem:"), "GetItemLink formats hyperlink")

	# Equipment / DS / Costume / Belt / NPOS
	_assert(player.IsEquipmentSlot(GameType.c_Equipment_Start) == 1, "IsEquipmentSlot true")
	_assert(player.IsDSEquipmentSlot(GameType.c_DragonSoul_Equip_Start) == 1, "IsDSEquipmentSlot true")
	_assert(player.IsCostumeSlot(GameType.c_Costume_Slot_Start) == 1, "IsCostumeSlot true")
	_assert(player.IsBeltInventorySlot(GameType.c_Belt_Inventory_Slot_Start) == 1, "IsBeltInventorySlot true")
	_assert(player.SlotTypeToInvenType(GameType.SLOT_TYPE_INVENTORY) == GameType.INVENTORY, "SlotTypeToInvenType")
	var npos: Array = player.NPOS()
	_assert(int(npos[0]) == GameType.RESERVED_WINDOW and int(npos[1]) == GameType.WORD_MAX, "player.NPOS()")


func _test_player_refine_and_metin() -> void:
	# Metin stone attach check on slot 0 (sword with empty socket 1)
	_assert(player.CanAttachMetin(28030, 0) in [CPythonPlayer.ATTACH_METIN_OK, CPythonPlayer.ATTACH_METIN_CANT],
		"CanAttachMetin returns valid status")
	_assert(player.CanAttachMetin(28030, GameType.c_Equipment_Start) == CPythonPlayer.ATTACH_METIN_CANT_ATTACH_TO_EQUIPMENT,
		"Cannot attach metin to equipped slot")
	_assert(player.CanDetach(27996, 0) == CPythonPlayer.DETACH_METIN_CANT, "CanDetach fails when no stone attached")
	_assert(player.IsExtendInvenKey(CPythonPlayer.INVENTORY_OPEN_KEY_VNUM) == 1, "IsExtendInvenKey true")
	_assert(player.IsExtendInvenKey(10) == 0, "IsExtendInvenKey false for sword")


func _test_player_status_skills_quickslots() -> void:
	player.SetStatus(player.LEVEL, 75)
	player.SetStatus(player.ELK, 123456)
	player.SetStatus(player.EXP, 9999)
	_assert(player.GetLevel() == 75, "GetLevel == 75")
	_assert(player.GetStatus(player.LEVEL) == 75, "GetStatus(LEVEL) == 75")
	_assert(player.GetElk() == 123456 and player.GetMoney() == 123456, "GetElk/GetMoney == 123456")
	_assert(player.GetEXP() == 9999, "GetEXP == 9999")

	# Skills & cooldowns
	player.SetSkill(1, 4)
	_assert(player.GetSkillIndex(1) == 4, "GetSkillIndex(1) == 4")
	_assert(player.GetSkillSlotIndex(4) == 1, "GetSkillSlotIndex(4) == 1")
	CPythonPlayer.Instance().SetSkillCoolTime(4, 10.0)
	_assert(player.IsSkillCoolTime(1) == 1, "Skill 4 on cooldown")
	var ct: Array = player.GetSkillCoolTime(1)
	_assert(float(ct[0]) > 0.0 and float(ct[1]) == 10.0, "GetSkillCoolTime returns [rem, total]")

	# Quickslots
	player.SetQuickPage(0)
	_assert(player.GetQuickPage() == 0, "GetQuickPage == 0")
	CPythonPlayer.Instance().AddQuickSlot(0, GameType.SLOT_TYPE_SKILL, 1)
	var qs: Array = player.GetLocalQuickSlot(0)
	_assert(int(qs[0]) == GameType.SLOT_TYPE_SKILL and int(qs[1]) == 1, "GetLocalQuickSlot matches")
	player.RemoveQuickSlotByValue(GameType.SLOT_TYPE_SKILL, 1)
	_assert(int(player.GetLocalQuickSlot(0)[0]) == 0, "RemoveQuickSlotByValue clears slot")


func _test_player_party_target_misc() -> void:
	# Party
	CPythonPlayer.Instance().AddPartyMember(42, "Ally")
	CPythonPlayer.Instance().UpdatePartyMemberInfo(42, 1, 88)
	_assert(player.IsPartyMember(42) == 1, "IsPartyMember(42) == 1")
	_assert(player.GetPartyMemberHPPercentage(42) == 88, "Party member HP == 88")
	_assert(player.GetPartyMemberState(42) == 1, "Party member state == 1")
	player.RemovePartyMember(42)
	_assert(player.IsPartyMember(42) == 0, "RemovePartyMember removes 42")

	# Target & input
	player.SetTarget(777)
	_assert(player.GetTargetVID() == 777, "GetTargetVID == 777")
	player.ClearTarget()
	_assert(player.GetTargetVID() == 0, "ClearTarget resets to 0")
	player.SetMouseFunc(CPythonPlayer.MB_LEFT, CPythonPlayer.MBF_ATTACK)
	_assert(player.GetMouseFunc(CPythonPlayer.MB_LEFT) == CPythonPlayer.MBF_ATTACK, "GetMouseFunc")

	# Auto-potion, Protected, WorldBoss, Aura
	player.SetAutoPotionInfo(0, true, 500, 1000, 3)
	var ap: Array = player.GetAutoPotionInfo(0)
	_assert(bool(ap[0]) and int(ap[1]) == 500 and int(ap[2]) == 1000 and int(ap[3]) == 3, "AutoPotionInfo")
	player.ActivateProtectedSystem("secret", true)
	_assert(player.IsSecured(), "Protected system secured")
	player.SetWorldBossEnable(true)
	_assert(player.GetWorldBossEnable(), "WorldBossEnable true")
	_assert(player.IsAuraRefineWindowEmpty() == 1, "Aura refine window empty")
	_assert(player.GetAuraRefineInfo(1, 0) == 1, "GetAuraRefineInfo(1, 0) == 1")

class _FakeActor:
	extends RefCounted
	var vid: int = 0
	var empire: int = 1
	var in_safe: bool = false
	var mounting: bool = false
	var shown: bool = true
	var pos: Vector3 = Vector3.ZERO
	var parts: Dictionary = {0: 11209, 1: 19}
	var attacked_count: int = 0

	func GetPartData(iPartIndex: int) -> int:
		return int(parts.get(iPartIndex, 0))

	func IsAttackableInstance(other: Variant) -> bool:
		return other != null and other.empire != empire

	func IsPVPInstance(other: Variant) -> bool:
		return other != null and other.vid == 200

	func IsSameEmpire(other: Variant) -> bool:
		return other != null and other.empire == empire

	func GetDistance(other: Variant) -> float:
		return pos.distance_to(other.pos)

	func IsInSafe() -> bool:
		return in_safe

	func IsMountingHorse() -> bool:
		return mounting

	func IsDead() -> bool:
		return false

	func IsFishingMode() -> bool:
		return false

	func GetNameString() -> String:
		return "TargetActor"

	func Show() -> void:
		shown = true

	func Hide() -> void:
		shown = false

	func NEW_AttackToDestInstanceDirection(_target: Variant) -> void:
		attacked_count += 1


class _FakeCharMgr:
	extends RefCounted
	var main_inst: Variant = null
	var instances: Dictionary = {}

	func GetMainInstancePtr() -> Variant:
		return main_inst

	func GetInstancePtr(dwVID: int) -> Variant:
		return instances.get(dwVID, null)


class _FakeNetStream:
	extends RefCounted
	var calls: Array = []

	func SendChatPacket(msg: String) -> void:
		calls.append(["SendChatPacket", msg])

	func SendPremiumPlayersOpenRequest() -> void:
		calls.append(["SendPremiumPlayersOpenRequest"])

	func SendPremiumPlayersListRequest() -> void:
		calls.append(["SendPremiumPlayersListRequest"])

	func SendPremiumPlayersActivateRequest() -> void:
		calls.append(["SendPremiumPlayersActivateRequest"])

	func SendDragonSoulRefinePacket(sub: int, poses: Array) -> void:
		calls.append(["SendDragonSoulRefinePacket", sub, poses.size()])


func _test_player_instances_pvp_input_and_packets() -> void:
	var p := CPythonPlayer.Instance()
	p.Clear()

	# Without main/target instances, GetCharacterDistance returns -1.0
	CPythonPlayer._char_mgr_override = _FakeCharMgr.new()
	CPythonPlayer._net_stream_override = _FakeNetStream.new()
	_assert(player.GetCharacterDistance(200) == -1.0, "GetCharacterDistance == -1.0 when absent")

	var main_a := _FakeActor.new()
	main_a.vid = 100
	main_a.empire = 1
	main_a.pos = Vector3(0.0, 0.0, 0.0)
	main_a.in_safe = true
	main_a.mounting = true

	var enemy := _FakeActor.new()
	enemy.vid = 200
	enemy.empire = 2
	enemy.pos = Vector3(300.0, 400.0, 0.0)

	var cm: _FakeCharMgr = CPythonPlayer._char_mgr_override
	cm.main_inst = main_a
	cm.instances = {100: main_a, 200: enemy}
	var net: _FakeNetStream = CPythonPlayer._net_stream_override

	_assert(player.GetMainCharacterPart(0) == 11209, "GetMainCharacterPart(0) via GetPartData")
	_assert(player.CanAttackInstance(200) == 1, "CanAttackInstance(200) == 1")
	_assert(player.IsPVPInstance(200) == 1, "IsPVPInstance(200) == 1")
	_assert(player.IsSameEmpire(200) == 0, "IsSameEmpire(200) == 0")
	_assert(absf(player.GetCharacterDistance(200) - 500.0) < 0.01, "GetCharacterDistance == 500.0")
	_assert(player.IsInSafeArea() == 1, "IsInSafeArea == 1")
	_assert(player.IsMountingHorse() == 1, "IsMountingHorse == 1")

	# Challenge / Revenge / CantFight sets
	p.AddChallengeInstance(200)
	p.AddRevengeInstance(201)
	p.AddCantFightInstance(202)
	_assert(player.IsChallengeInstance(200) == 1 and player.IsChallengeInstance(999) == 0, "IsChallengeInstance")
	_assert(player.IsRevengeInstance(201) == 1 and player.IsRevengeInstance(999) == 0, "IsRevengeInstance")
	_assert(player.IsCantFightInstance(202) == 1 and player.IsCantFightInstance(999) == 0, "IsCantFightInstance")

	# Show / Hide / ComboAttack / ActEmotion
	player.HidePlayer()
	_assert(not main_a.shown, "HidePlayer calls Hide()")
	player.ShowPlayer()
	_assert(main_a.shown, "ShowPlayer calls Show()")
	player.SetTarget(200)
	player.ComboAttack()
	_assert(main_a.attacked_count == 1, "ComboAttack invokes NEW_Attack -> attack target")
	player.ActEmotion(1)
	_assert(net.calls.size() == 1 and net.calls[0][0] == "SendChatPacket", "ActEmotion sends /kiss chat")

	# Premium & DragonSoulRefine packets
	p.SetPremium(true)
	p.SetPremiumTime(3600)
	_assert(player.IsPremium() == 1 and player.GetPremiumTime() == 3600, "IsPremium & GetPremiumTime")
	player.SendPremiumPlayersOpenRequest()
	player.SendPremiumPlayersListRequest()
	player.SendPremiumPlayersActivateRequest()
	player.SendDragonSoulRefine(1, {0: [GameType.DRAGON_SOUL_INVENTORY, 5]})
	_assert(net.calls.size() == 5 and net.calls[4][0] == "SendDragonSoulRefinePacket", "Premium + DS refine forwarded")

	# Keyboard walking, ResetCameraRotation, Update, Render
	player.SetSingleDIKKeyState(CPythonPlayer.DIK_UP, true)
	_assert(p.m_isUp and p.m_isDirKey and p.m_isMoving, "SetSingleDIKKeyState(DIK_UP, true)")
	player.EndKeyWalkingImmediately()
	_assert(not p.m_isDirKey and not p.m_isMoving, "EndKeyWalkingImmediately clears movement")
	p.m_fCameraRotation = 90.0
	player.ResetCameraRotation()
	_assert(p.m_fCameraRotation == 0.0, "ResetCameraRotation resets to 0.0")
	player.Update()
	player.Render()
	_assert(p.m_bTargetEffectRendered, "Render tracks active target")

	CPythonPlayer._char_mgr_override = null
	CPythonPlayer._net_stream_override = null
