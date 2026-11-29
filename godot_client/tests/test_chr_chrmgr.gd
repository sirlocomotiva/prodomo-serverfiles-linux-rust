extends SceneTree
## Comprehensive headless test suite for the character system port:
## - modules/chr.gd (all 82 mod.chr.* parity rows)
## - modules/chrmgr.gd (all 37 mod.chrmgr.* parity rows)
## - engine/userinterface/c_instance_base.gd (CInstanceBase + CAffectFlagContainer)
## - engine/userinterface/c_python_character_manager.gd (CPythonCharacterManager)
## - engine/userinterface/c_network_actor_manager.gd (CNetworkActorManager)
## - Live 3D ActorInstance bridge (Metin2 cm Z-up -> Godot m Y-up, yaw, anim_state, cleanup)
##
## Run: Godot --headless --path godot_client --script res://tests/test_chr_chrmgr.gd

var _failures: int = 0
var _checks: int = 0

var _chr: Variant = null
var _chrmgr: Variant = null
var _CInstanceBase: Variant = null
var _CPythonCharacterManager: Variant = null
var _CNetworkActorManager: Variant = null


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("ok   %s" % label)
	else:
		_failures += 1
		printerr("FAIL %s" % label)


func _approx(a: float, b: float, eps: float = 0.01) -> bool:
	return absf(a - b) <= eps


func _reset_world() -> void:
	_CPythonCharacterManager.Instance().SetSceneRoot(null)
	_CPythonCharacterManager.Instance().Destroy()
	_CNetworkActorManager.Instance().Destroy()


func _run() -> void:
	await process_frame

	_chr = load("res://modules/chr.gd")
	_chrmgr = load("res://modules/chrmgr.gd")
	_CInstanceBase = load("res://engine/userinterface/c_instance_base.gd")
	_CPythonCharacterManager = load("res://engine/userinterface/c_python_character_manager.gd")
	_CNetworkActorManager = load("res://engine/userinterface/c_network_actor_manager.gd")

	_check(_chr != null and _chrmgr != null, "chr and chrmgr modules load")
	_check(_CInstanceBase != null and _CPythonCharacterManager != null and _CNetworkActorManager != null,
		"CInstanceBase, CPythonCharacterManager, CNetworkActorManager load")

	if _failures == 0:
		_test_chr_race_and_constants()
		_test_chr_lifecycle_and_selection()
		_test_chr_appearance_and_parts()
		_test_chr_motions_transform_and_render()
		_test_chrmgr_tables_and_race_data()
		_test_instance_base_affects_battle_and_movement()
		_test_network_actor_manager()
		_test_3d_actor_instance_bridge()
		_test_bg_height_text_tail_and_collision()
		_reset_world()

	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 and _checks > 0 else 1)


func _test_chr_race_and_constants() -> void:
	_reset_world()
	# RaceToJob: 0..7 map to jobs 0..3
	_check(_chr.RaceToJob(0) == 0, "chr.RaceToJob(0) == Warrior(0)")
	_check(_chr.RaceToJob(1) == 1, "chr.RaceToJob(1) == Assassin(1)")
	_check(_chr.RaceToJob(2) == 2, "chr.RaceToJob(2) == Sura(2)")
	_check(_chr.RaceToJob(3) == 3, "chr.RaceToJob(3) == Shaman(3)")
	_check(_chr.RaceToJob(4) == 0, "chr.RaceToJob(4) == Warrior(0)")
	_check(_chr.RaceToJob(7) == 3, "chr.RaceToJob(7) == Shaman(3)")

	# RaceToSex: 0,2,5,7 -> male(1); 1,3,4,6 -> female(0)
	_check(_chr.RaceToSex(0) == 1, "chr.RaceToSex(0) == 1 (male)")
	_check(_chr.RaceToSex(1) == 0, "chr.RaceToSex(1) == 0 (female)")
	_check(_chr.RaceToSex(2) == 1, "chr.RaceToSex(2) == 1 (male)")
	_check(_chr.RaceToSex(3) == 0, "chr.RaceToSex(3) == 0 (female)")
	_check(_chr.RaceToSex(4) == 0, "chr.RaceToSex(4) == 0 (female)")
	_check(_chr.RaceToSex(5) == 1, "chr.RaceToSex(5) == 1 (male)")
	_check(_chr.RaceToSex(6) == 0, "chr.RaceToSex(6) == 0 (female)")
	_check(_chr.RaceToSex(7) == 1, "chr.RaceToSex(7) == 1 (male)")

	# Inherited constants from chr_constants & chrmgr_constants
	_check(_chr.MOTION_WAIT == 1, "chr.MOTION_WAIT == 1")
	_check(_chr.MOTION_INTRO_WAIT == 22, "chr.MOTION_INTRO_WAIT == 22")
	_check(_chr.INSTANCE_TYPE_PLAYER == 6, "chr.INSTANCE_TYPE_PLAYER == 6")
	_check(_CInstanceBase.AFFECT_YMIR == 0, "CInstanceBase.AFFECT_YMIR == 0")
	_check(_chrmgr.NAMECOLOR_PC == 9, "chrmgr.NAMECOLOR_PC == 9")
	_check(_chrmgr.EFFECT_LEVELUP == 11, "chrmgr.EFFECT_LEVELUP == 11")
	_check(_CPythonCharacterManager.SInstance == _CInstanceBase, "CPythonCharacterManager.SInstance alias == CInstanceBase")


func _test_chr_lifecycle_and_selection() -> void:
	_reset_world()
	# No selection: GetName returns 0 (Reference quirk), GetRace returns 0
	_check(_chr.GetName() == 0, "chr.GetName() without selection returns 0")
	_check(_chr.GetRace() == 0, "chr.GetRace() without selection returns 0")
	_check(_chr.GetNameByVID(999) == "None", "chr.GetNameByVID missing returns 'None'")
	_check(_chr.HasInstance(100) == 0, "chr.HasInstance(100) == 0 before create")

	# 1-arg CreateInstance + SelectInstance
	_chr.CreateInstance(100)
	_check(_chr.HasInstance(100) == 1, "chr.HasInstance(100) == 1 after CreateInstance(100)")
	_chr.SelectInstance(100)
	_chr.SetVirtualID(100)
	_chr.SetNameString("Arthas")
	_chr.SetInstanceType(_chr.INSTANCE_TYPE_PLAYER)
	_check(_chr.GetName() == "Arthas", "chr.GetName() == 'Arthas'")
	_check(_chr.GetNameByVID(100) == "Arthas", "chr.GetNameByVID(100) == 'Arthas'")
	_check(_chr.GetInstanceType(100) == _chr.INSTANCE_TYPE_PLAYER, "chr.GetInstanceType(100) == PLAYER")
	_check(_chr.GetVirtualNumber(100) == 0, "chr.GetVirtualNumber(100) == 0 before SetRace")
	_check(_chr.GetGuildID(100) == 0, "chr.GetGuildID(100) == 0")
	_check(_chr.IsEnemy(100) == 0, "chr.IsEnemy(100) == 0 for PC")
	_check(_chr.IsNPC(100) == 0, "chr.IsNPC(100) == 0 for PC")
	_check(_chr.IsStone(100) == 0, "chr.IsStone(100) == 0 for PC")
	_check(_chr.IsGameMaster(100) == 0, "chr.IsGameMaster(100) == 0 initially")
	_check(_chr.IsPartyMember(100) == 0, "chr.IsPartyMember(100) == 0 initially")

	# GM affect & party member flag
	var inst: Variant = _CPythonCharacterManager.Instance().GetInstancePtr(100)
	inst.SCRIPT_SetAffect(_CInstanceBase.AFFECT_YMIR, true)
	inst.SetPartyMemberFlag(true)
	inst.ChangeGuild(42, 1)
	_check(_chr.IsGameMaster(100) == 1, "chr.IsGameMaster(100) == 1 after AFFECT_YMIR")
	_check(_chr.IsPartyMember(100) == 1, "chr.IsPartyMember(100) == 1 after party flag")
	_check(_chr.GetGuildID(100) == 42, "chr.GetGuildID(100) == 42 after ChangeGuild")

	# Show / Hide
	_chr.Hide()
	_check(not inst.m_isShow, "chr.Hide() sets m_isShow = false")
	_chr.Show()
	_check(inst.m_isShow, "chr.Show() sets m_isShow = true")

	# 2-arg dict CreateInstance (verifies Defect fix: y -> m_lPosY, not m_lPosX)
	_chr.CreateInstance(200, {"name": "DictHero", "race": 2, "x": 1200, "y": 3400, "horse": 20030})
	_check(_chr.HasInstance(200) == 1, "2-arg chr.CreateInstance creates VID 200")
	_check(_chr.GetNameByVID(200) == "DictHero", "2-arg CreateInstance sets name")
	var pos200: Array = _chr.GetPixelPosition(200)
	_check(_approx(float(pos200[0]), 1200.0) and _approx(float(pos200[1]), 3400.0),
		"2-arg CreateInstance preserves both x=1200 and y=3400 (Defect fix)")
	var inst200: Variant = _CPythonCharacterManager.Instance().GetInstancePtr(200)
	_check(inst200.IsMountingHorse(), "2-arg CreateInstance with horse mounts horse")

	# Enemy, NPC, Stone instances
	_chr.CreateInstance(301)
	_chr.SelectInstance(301)
	_chr.SetInstanceType(_chr.INSTANCE_TYPE_ENEMY)
	_chr.SetRace(101)
	_check(_chr.IsEnemy(301) == 1 and _chr.GetVirtualNumber(301) == 101, "Enemy instance predicates")

	_chr.CreateInstance(302)
	_chr.SelectInstance(302)
	_chr.SetInstanceType(_chr.INSTANCE_TYPE_NPC)
	_chr.SetRace(9001)
	_check(_chr.IsNPC(302) == 1, "NPC instance predicate")

	_chr.CreateInstance(303)
	_chr.SelectInstance(303)
	_chr.SetInstanceType(_chr.INSTANCE_TYPE_OBJECT)
	var inst303: Variant = _CPythonCharacterManager.Instance().GetInstancePtr(303)
	inst303.SetInstanceType(_CInstanceBase.TYPE_STONE)
	_check(_chr.IsStone(303) == 1, "chr.IsStone(303) == 1 for TYPE_STONE")

	# DeleteInstanceByFade moves instance to dead list
	_chr.DeleteInstanceByFade(301)
	_check(_chr.HasInstance(301) == 0, "DeleteInstanceByFade removes from alive map")
	_check(_CPythonCharacterManager.Instance().IsDeadVID(301), "DeleteInstanceByFade adds to dead list")

	# DeleteInstance removes immediately
	_chr.DeleteInstance(302)
	_check(_chr.HasInstance(302) == 0 and not _CPythonCharacterManager.Instance().IsDeadVID(302),
		"DeleteInstance removes completely")

	# Destroy clears everything
	_chr.Destroy()
	_check(_chr.HasInstance(100) == 0 and _chr.HasInstance(200) == 0, "chr.Destroy clears all instances")


func _test_chr_appearance_and_parts() -> void:
	_reset_world()
	_chr.CreateInstance(10)
	_chr.SelectInstance(10)
	_chr.SetVirtualID(10)
	_chr.SetInstanceType(_chr.INSTANCE_TYPE_PLAYER)
	_chr.SetRace(0)
	_chr.SetArmor(11209)
	_chr.SetWeapon(19)
	_chr.SetHair(1001)
	_chr.SetSash(85001)
	_chr.SetAura(49001)
	_chr.Refresh()

	var inst: Variant = _CPythonCharacterManager.Instance().GetInstancePtr(10)
	_check(_chr.GetRace() == 0, "chr.GetRace() == 0")
	_check(inst.GetPartData(_CInstanceBase.PART_MAIN) == 11209, "SetArmor -> GetPartData(PART_MAIN)")
	_check(inst.GetPartData(_CInstanceBase.PART_WEAPON) == 19, "SetWeapon -> GetPartData(PART_WEAPON)")
	_check(inst.GetPartData(_CInstanceBase.PART_HAIR) == 1001, "SetHair -> GetPartData(PART_HAIR)")
	_check(inst.GetPartData(_CInstanceBase.PART_SASH) == 85001, "SetSash -> GetPartData(PART_SASH)")
	_check(inst.GetPartData(_CInstanceBase.PART_AURA) == 49001, "SetAura -> GetPartData(PART_AURA)")

	_chr.ChangeShape(11219)
	_check(inst.m_dwArmor == 11219, "chr.ChangeShape updates armor")
	_chr.ChangeHair(1002)
	_check(inst.m_dwHair == 1002, "chr.ChangeHair updates hair")

	# Mount / Dismount
	_chr.MountHorse()
	_check(inst.IsMountingHorse(), "chr.MountHorse mounts default horse 20030")
	_chr.DismountHorse()
	_check(not inst.IsMountingHorse(), "chr.DismountHorse dismounts")

	# Die / Revive / FaintTest
	_chr.Die()
	_check(inst.IsDead(), "chr.Die marks instance dead")
	_chr.Revive()
	_check(not inst.IsDead(), "chr.Revive clears dead state")
	_chr.FaintTest()
	_check(inst.IsFaint(), "chr.FaintTest toggles faint ON")
	_chr.FaintTest()
	_check(not inst.IsFaint(), "chr.FaintTest toggles faint OFF")

	# No-op release quirks must not error
	_chr.SetMoveSpeed(120)
	_chr.SetAttackSpeed(110)
	_check(true, "chr.SetMoveSpeed / SetAttackSpeed safe no-op")


func _test_chr_motions_transform_and_render() -> void:
	_reset_world()
	_chr.CreateInstance(50)
	_chr.SelectInstance(50)
	_chr.SetVirtualID(50)
	_chr.SetInstanceType(_chr.INSTANCE_TYPE_NPC)
	_chr.SetRace(9001)
	var mgr: Variant = _CPythonCharacterManager.Instance()
	var inst: Variant = mgr.GetInstancePtr(50)
	mgr.SetMainInstance(50)

	# Motions
	_chr.SetMotionMode(_chr.MOTION_MODE_GENERAL)
	_chr.SetLoopMotion(_chr.MOTION_INTRO_WAIT)
	_check(inst.m_iMotionMode == _chr.MOTION_MODE_GENERAL, "chr.SetMotionMode")
	_check(inst.m_wLoopMotion == _chr.MOTION_INTRO_WAIT, "chr.SetLoopMotion")
	_chr.BlendLoopMotion(_chr.MOTION_WAIT, 0.25)
	_check(inst.m_wLoopMotion == _chr.MOTION_WAIT, "chr.BlendLoopMotion")
	_chr.PushOnceMotion(_chr.MOTION_CLAP, 0.15)
	_check(inst.m_kOnceMotions.size() >= 1 and inst.m_kOnceMotions[-1][0] == _chr.MOTION_CLAP, "chr.PushOnceMotion")
	_chr.PushLoopMotion(_chr.MOTION_RUN, 0.2)
	_check(inst.m_wLoopMotion == _chr.MOTION_RUN, "chr.PushLoopMotion")

	# Pixel position (2-arg and 3-arg)
	_chr.SetPixelPosition(400, 600)
	var p2: Array = _chr.GetPixelPosition(50)
	_check(_approx(float(p2[0]), 400.0) and _approx(float(p2[1]), 600.0), "chr.SetPixelPosition(x, y) & GetPixelPosition")
	_chr.SetPixelPosition(450, 650, 75)
	var p3: Array = _chr.GetPixelPosition(50)
	_check(_approx(float(p3[0]), 450.0) and _approx(float(p3[1]), 650.0) and _approx(float(p3[2]), 75.0),
		"chr.SetPixelPosition(x, y, z)")

	# Rotation, Direction, LookAt, BlendRotation, SetRotationAll
	_chr.SetRotation(30.0)
	_check(_approx(inst.GetRotation(), 210.0), "chr.SetRotation(30) stores fmod(30+180,360)=210")
	_check(_approx(_chr.GetRotation(), 150.0), "chr.GetRotation() returns 360 - 210 = 150")
	_chr.SetRotationAll(10.0, 20.0, 90.0)
	_check(_approx(inst.m_fRotX, 10.0) and _approx(inst.m_fRotY, 20.0) and _approx(inst.GetRotation(), 90.0),
		"chr.SetRotationAll sets XY and Z rotation")
	_chr.BlendRotation(45.0, 0.2)
	_check(_approx(inst.m_fTargetRotation, 315.0), "chr.BlendRotation(45) targets fmod(720-45,360)=315")
	_chr.SetDirection(_chr.DIR_EAST)
	_check(_approx(inst.GetAdvancingRotation(), 90.0), "chr.SetDirection(DIR_EAST) sets advancing rot=90")
	_chr.LookAt(10, 10)
	_check(inst.m_fTargetRotation >= 0.0, "chr.LookAt updates target rotation")

	# BoundBox & ProjectPosition
	var bb: Array = _chr.GetBoundBoxOnlyXY()
	_check(bb.size() == 4 and float(bb[2]) > float(bb[0]), "chr.GetBoundBoxOnlyXY returns [sx,sy,ex,ey]")
	var proj: Array = _chr.GetProjectPosition(50, 180)
	_check(proj.size() == 2, "chr.GetProjectPosition returns [x, y]")
	var projMissing: Array = _chr.GetProjectPosition(9999, 100)
	_check(projMissing == [-100, -100], "chr.GetProjectPosition missing returns [-100, -100]")

	# Render modes, Select/Unselect, PK/Combo test helpers, WeaponTrace, Effects
	_chr.Select(50)
	_check(inst.m_iRenderMode == _CInstanceBase.RENDER_MODE_ADD, "chr.Select highlights NPC with ADD mode")
	_chr.Unselect(50)
	_check(inst.m_iRenderMode == _CInstanceBase.RENDER_MODE_NORMAL, "chr.Unselect restores NORMAL mode")
	_chr.SetAddRenderMode(50, 0.2, 0.4, 0.6)
	_check(inst.m_iRenderMode == _CInstanceBase.RENDER_MODE_ADD, "chr.SetAddRenderMode")
	_chr.SetBlendRenderMode(50, 0.5)
	_check(_approx(inst.m_fAlpha, 0.5), "chr.SetBlendRenderMode sets alpha")
	_chr.testSetAddRenderMode(50, 0xFF0000)
	_check(inst.m_iRenderMode == _CInstanceBase.RENDER_MODE_ADD, "chr.testSetAddRenderMode")
	_chr.testSetModulateRenderMode(50, 0x00FF00)
	_check(inst.m_iRenderMode == _CInstanceBase.RENDER_MODE_MODULATE, "chr.testSetModulateRenderMode")
	_chr.testSetAddRenderModeRGB(50, 1.0, 0.0, 0.0)
	_chr.testSetModulateRenderModeRGB(50, 0.0, 1.0, 0.0)
	_chr.testSetSpecularRenderMode(50, 0, 0.7)
	_chr.testSetSpecularRenderMode2(50, 1, 0.8)
	_check(inst.m_kSpecularInfo.has(0) and inst.m_kSpecularInfo.has(1), "chr.testSetSpecularRenderMode & 2")
	_chr.testRestoreRenderMode(50)
	_check(inst.m_iRenderMode == _CInstanceBase.RENDER_MODE_NORMAL, "chr.testRestoreRenderMode")

	inst.SetAlignment(12000)
	var pkData: Array = _chr.testGetPKData()
	_check(int(pkData[0]) == 12000 and int(pkData[1]) == 0, "chr.testGetPKData returns [alignment, grade]")
	_chr.testSetComboType(2)
	_check(inst.m_uComboType == 2, "chr.testSetComboType")

	_chr.WeaponTraceSetTexture("d:/ymir work/pc/weapon_trace.dds")
	_chr.WeaponTraceUseTexture()
	_check(inst.m_bWeaponTraceUseTexture and inst.m_strWeaponTraceTexture.ends_with("weapon_trace.dds"),
		"chr.WeaponTraceSetTexture & UseTexture")
	_chr.WeaponTraceUseAlpha()
	_check(inst.m_bWeaponTraceUseAlpha and not inst.m_bWeaponTraceUseTexture, "chr.WeaponTraceUseAlpha")

	_chr.AttachEffectByName(0, "Bip01", "d:/ymir work/effect/test.mse", -1)
	_chr.AttachEffectByID(0, "Bip01", 7, 1000)
	_check(inst.m_kAttachedEffects.size() == 2, "chr.AttachEffectByName & AttachEffectByID record effects")

	# MoveToDestPosition, Pick, PickAll, Update/Deform/Render/RenderCollision
	_chr.MoveToDestPosition(50, 800, 900)
	_check(inst.IsWalking(), "chr.MoveToDestPosition starts walking")
	inst.m_bPickHitTest = true
	_check(_chr.PickAll() == 50, "chr.PickAll hits pickable instance")
	_chr.Update()
	_check(_chr.Pick() == 50, "chr.Update picks hit-testable instance and chr.Pick() returns 50")
	_chr.Deform()
	_chr.Render()
	_chr.RenderCollision()

	# testSetRideMan (VID 1) + second call safety (Defect fix: no crash when VID 1 exists)
	_chr.testSetRideMan(100, 200, 20030)
	_check(_chr.HasInstance(1) == 1 and mgr.GetInstancePtr(1).IsMountingHorse(), "chr.testSetRideMan creates mounted VID 1")
	_chr.testSetRideMan(100, 200, 20030)
	_check(_chr.HasInstance(1) == 1, "chr.testSetRideMan duplicate call guarded cleanly (Defect fix)")


func _test_chrmgr_tables_and_race_data() -> void:
	_reset_world()
	var mgr: Variant = _CPythonCharacterManager.Instance()

	# Empire name mode, title names, name colors, title colors, dust gaps, direction line
	_chrmgr.SetEmpireNameMode(1)
	_check(_CInstanceBase.g_isEmpireNameMode, "chrmgr.SetEmpireNameMode(1)")
	_chrmgr.RegisterTitleName(0, "Chivalric")
	_check(_CInstanceBase.GetTitleName(0) == "Chivalric", "chrmgr.RegisterTitleName")
	_chrmgr.RegisterNameColor(_chrmgr.NAMECOLOR_PC, 255, 200, 100)
	var nc: Color = _CInstanceBase.GetIndexedNameColor(_chrmgr.NAMECOLOR_PC)
	_check(_approx(nc.r, 1.0) and _approx(nc.g, 200.0 / 255.0), "chrmgr.RegisterNameColor")
	_chrmgr.RegisterTitleColor(0, 100, 150, 255)
	_chrmgr.SetDustGap(250)
	_chrmgr.SetHorseDustGap(500)
	_check(_approx(_CInstanceBase.ms_fDustGap, 250.0) and _approx(_CInstanceBase.ms_fHorseDustGap, 500.0),
		"chrmgr.SetDustGap & SetHorseDustGap")
	_chrmgr.ToggleDirectionLine()
	_check(_CInstanceBase.ms_isDirLine, "chrmgr.ToggleDirectionLine toggles ON")
	_chrmgr.ToggleDirectionLine()
	_check(not _CInstanceBase.ms_isDirLine, "chrmgr.ToggleDirectionLine toggles OFF")

	# RaceData registration
	_chrmgr.SetPathName("d:/ymir work/pc/warrior/")
	_check(mgr.GetFullPathFileName("warrior_m.msm") == "d:/ymir work/pc/warrior/warrior_m.msm", "chrmgr.SetPathName")
	_chrmgr.CreateRace(0)
	_chrmgr.SelectRace(0)
	_chrmgr.LoadRaceData("warrior_m.msm")
	var rd: Variant = mgr.GetSelectedRaceDataPointer()
	_check(rd != null and rd.m_strLoadedFileName == "d:/ymir work/pc/warrior/warrior_m.msm", "chrmgr.LoadRaceData")
	_chrmgr.LoadLocalRaceData("local_warrior.msm")
	_check(rd.m_strLoadedFileName == "local_warrior.msm", "chrmgr.LoadLocalRaceData")

	_chrmgr.RegisterAttachingBoneName(1, "equip_right")
	_check(rd.GetAttachingBoneName(1) == "equip_right", "chrmgr.RegisterAttachingBoneName")
	_chrmgr.RegisterMotionMode(_chr.MOTION_MODE_GENERAL)
	_chrmgr.RegisterMotionData(_chr.MOTION_MODE_GENERAL, _chr.MOTION_WAIT, "wait.msa", 50)
	_chrmgr.RegisterCacheMotionData(_chr.MOTION_MODE_GENERAL, _chr.MOTION_WAIT, "wait_1.msa", 50)
	_chrmgr.SetMotionRandomWeight(_chr.MOTION_MODE_GENERAL, _chr.MOTION_WAIT, 1, 75)
	var waitMotions: Array = rd.m_kMotionModeMap[_chr.MOTION_MODE_GENERAL][_chr.MOTION_WAIT]
	_check(waitMotions.size() == 2 and int(waitMotions[1]["weight"]) == 75,
		"chrmgr.RegisterMotionMode/Data/CacheMotionData/SetMotionRandomWeight")

	_chrmgr.RegisterNormalAttack(_chr.MOTION_MODE_GENERAL, _chr.MOTION_NORMAL_ATTACK)
	_chrmgr.ReserveComboAttack(_chr.MOTION_MODE_GENERAL, 4)
	_chrmgr.RegisterComboAttack(_chr.MOTION_MODE_GENERAL, 0, _chr.MOTION_COMBO_ATTACK_1)
	_chrmgr.ReserveComboAttackNew(_chr.MOTION_MODE_ONEHAND_SWORD, 1, 3)
	_chrmgr.RegisterComboAttackNew(_chr.MOTION_MODE_ONEHAND_SWORD, 1, 2, _chr.MOTION_COMBO_ATTACK_3)
	_check(rd.m_kNormalAttackMap[_chr.MOTION_MODE_GENERAL] == _chr.MOTION_NORMAL_ATTACK, "chrmgr.RegisterNormalAttack")
	var comboKeyNew: int = _CPythonCharacterManager.SRaceData.MakeComboKey(_chr.MOTION_MODE_ONEHAND_SWORD, 1)
	_check(rd.m_kComboAttackMap[comboKeyNew][2] == _chr.MOTION_COMBO_ATTACK_3, "chrmgr.Reserve/RegisterComboAttackNew")

	_chrmgr.RegisterRaceName(101, "stray_dog")
	_chrmgr.RegisterRaceSrcName("wild_dog", "stray_dog")
	_check(mgr.GetRaceName(101) == "stray_dog" and mgr.GetRaceSrcName("wild_dog") == "stray_dog",
		"chrmgr.RegisterRaceName & RegisterRaceSrcName")

	_chrmgr.SetShapeModel(1, "warrior_novice.gr2")
	_chrmgr.AppendShapeSkin(1, 0, "warrior_novice_red.dds", "warrior_novice_blue.dds")
	_check(rd.m_kShapeMap[1]["model"] == "warrior_novice.gr2" and (rd.m_kShapeMap[1]["skins"] as Array).size() == 1,
		"chrmgr.SetShapeModel & AppendShapeSkin")
	_chrmgr.SetMovingSpeed(100)

	# Effects, point effects, VID info, PickedVID, Affect, Emoticon
	_chrmgr.RegisterEffect(_chrmgr.EFFECT_LEVELUP, "", "d:/ymir work/effect/levelup.mse")
	_chrmgr.RegisterCacheEffect(_chrmgr.EFFECT_SKILLUP, "", "d:/ymir work/effect/skillup.mse")
	_check(_CInstanceBase.ms_astAffectEffectName.get(_chrmgr.EFFECT_LEVELUP, "") == "d:/ymir work/effect/levelup.mse",
		"chrmgr.RegisterEffect & RegisterCacheEffect")

	_chrmgr.RegisterPointEffect(_CPythonCharacterManager.POINT_LEVEL, "levelup.mse")
	_chr.CreateInstance(77)
	_chr.SelectInstance(77)
	_chr.SetPixelPosition(111, 222)
	var infoStr: String = _chrmgr.GetVIDInfo(77)
	_check(infoStr.contains("VID 77") and infoStr.contains("isAlive=1") and infoStr.contains("pos=(111, 222)"),
		"chrmgr.GetVIDInfo formats live state")
	_check(_chrmgr.GetPickedVID() == -1, "chrmgr.GetPickedVID() == -1 when nothing picked")

	_chrmgr.ShowPointEffect(77, _CPythonCharacterManager.POINT_LEVEL)
	_chrmgr.SetAffect(77, _chr.AFFECT_STUN, 1)
	var inst77: Variant = mgr.GetInstancePtr(77)
	_check(inst77.IsStun(), "chrmgr.SetAffect(77, AFFECT_STUN, 1) sets stun")
	_chrmgr.SetAffect(77, _chr.AFFECT_STUN, 0)
	_check(not inst77.IsStun(), "chrmgr.SetAffect(77, AFFECT_STUN, 0) clears stun")

	_check(_chrmgr.IsPossibleEmoticon(77) == 1, "chrmgr.IsPossibleEmoticon(77) == 1 initially")
	_chrmgr.SetEmoticon(77, 1)
	_check(inst77.m_dwLastEmoticon == 1 and _chrmgr.IsPossibleEmoticon(77) == 0,
		"chrmgr.SetEmoticon records emoticon and starts cooldown")


func _test_instance_base_affects_battle_and_movement() -> void:
	_reset_world()
	var mgr: Variant = _CPythonCharacterManager.Instance()

	# CAffectFlagContainer 64-bit bitset & ConvertToPosition
	var af: Variant = _CInstanceBase.CAffectFlagContainer.new()
	af.Set(0, true)
	af.Set(31, true)
	af.Set(63, true)
	_check(af.IsSet(0) and af.IsSet(31) and af.IsSet(63) and not af.IsSet(32), "CAffectFlagContainer 64-bit Set/IsSet")
	var posBytes := PackedByteArray()
	posBytes.resize(8)
	posBytes.encode_u32(0, 12345)
	posBytes.encode_u32(4, 67890)
	af.CopyData(0, 8, posBytes)
	var converted: Vector2i = af.ConvertToPosition()
	_check(converted.x == 12345 and converted.y == 67890, "CAffectFlagContainer.CopyData & ConvertToPosition")

	# Two PCs in different empires + one Enemy + Door + Building + Poly
	var cdA: Variant = _CInstanceBase.SCreateData.new()
	cdA.m_bType = _CInstanceBase.TYPE_PC
	cdA.m_dwVID = 1001
	cdA.m_dwRace = 0
	cdA.m_dwEmpireID = 1
	cdA.m_lPosX = 1000
	cdA.m_lPosY = 1000
	cdA.m_stName = "HeroA"
	cdA.m_isMain = true
	var instA: Variant = mgr.CreateInstance(cdA)

	var cdB: Variant = _CInstanceBase.SCreateData.new()
	cdB.m_bType = _CInstanceBase.TYPE_PC
	cdB.m_dwVID = 1002
	cdB.m_dwRace = 1
	cdB.m_dwEmpireID = 2
	cdB.m_lPosX = 1300
	cdB.m_lPosY = 1400
	cdB.m_stName = "HeroB"
	var instB: Variant = mgr.CreateInstance(cdB)

	var cdMob: Variant = _CInstanceBase.SCreateData.new()
	cdMob.m_bType = _CInstanceBase.TYPE_ENEMY
	cdMob.m_dwVID = 2001
	cdMob.m_dwRace = 101
	cdMob.m_lPosX = 1100
	cdMob.m_lPosY = 1000
	cdMob.m_stName = "WildDog"
	var instMob: Variant = mgr.CreateInstance(cdMob)

	_check(instA.IsPC() and not instA.IsPoly(), "instA.IsPC() and not IsPoly()")
	_check(not instA.IsSameEmpire(instB), "instA.IsSameEmpire(instB) == false across empires")
	_check(_approx(instA.GetDistance(instB), 500.0), "GetDistance(instA, instB) == 500.0")
	_check(instA.IsAttackableInstance(instMob), "PC can attack Enemy")
	_check(instA.IsAttackableInstance(instB), "PC can attack enemy-empire PC")
	_check(mgr.GetCloseInstance(instA) == instMob, "GetCloseInstance returns nearest attackable mob")

	# PVP key & PVPReadyKey (Defect fix verification)
	_CInstanceBase.InsertPVPReadyKey(1001, 1002)
	_check(_CInstanceBase.__FindPVPReadyKey(1001, 1002), "InsertPVPReadyKey inserts into PVPReadyKey set (Defect fix)")
	_CInstanceBase.g_kSet_dwPVPReadyKey.clear()
	mgr.InsertPVPKey(1001, 1002)
	_check(instA.IsPVPInstance(instB), "IsPVPInstance true after InsertPVPKey")
	mgr.RemovePVPKey(1001, 1002)

	# Safe zone blocks attack
	instA.SetInSafe(true)
	_check(instA.IsInSafe() and not instA.CheckAttacking(instB), "IsInSafe blocks PvP attack via CheckAttacking")
	instA.SetInSafe(false)

	# Emotions, Fishing, Movement, Attack, TCP State queue
	instA.ActEmotion(_chr.MOTION_CLAP)
	_check(instA.IsActingEmotion(), "ActEmotion sets IsActingEmotion()")
	instA.StartFishing(90.0)
	_check(instA.m_isFishing, "StartFishing activates fishing")
	instA.StopFishing()
	_check(not instA.m_isFishing, "StopFishing ends fishing")

	instA.NEW_MoveToDestPixelPositionDirection(Vector3(1500.0, 1000.0, 0.0))
	_check(instA.IsWalking() and _approx(instA.GetPixelPosition().x, 1000.0), "NEW_MoveToDestPixelPositionDirection")
	instA.NEW_SetAdvancingRotationFromDirPixelPosition(Vector3(100.0, 0.0, 0.0))
	instA.NEW_Attack()
	_check(instA.IsAttacking(), "NEW_Attack sets attacking state")
	instA.NEW_AttackToDestInstanceDirection(instMob)
	_check(instA.IsAttacking(), "NEW_AttackToDestInstanceDirection attacks toward mob")

	# Door, Building, Poly predicates
	var instDoor: Variant = mgr.RegisterInstance(3001)
	instDoor.SetInstanceType(_CInstanceBase.TYPE_DOOR)
	_check(instDoor.IsDoor() and not instDoor.IsBuilding(), "IsDoor predicate")
	var instBld: Variant = mgr.RegisterInstance(3002)
	instBld.SetInstanceType(_CInstanceBase.TYPE_BUILDING)
	_check(instBld.IsBuilding(), "IsBuilding predicate")
	var instPoly: Variant = mgr.RegisterInstance(3003)
	instPoly.SetInstanceType(_CInstanceBase.TYPE_PC)
	instPoly.SetRace(101)
	_check(instPoly.IsPoly(), "PC with race >= 8 reports IsPoly()")


func _test_network_actor_manager() -> void:
	_reset_world()
	var netMgr: Variant = _CNetworkActorManager.Instance()
	var chrMgr: Variant = _CPythonCharacterManager.Instance()

	netMgr.SetMainActorVID(500)
	_check(netMgr.GetMainActorVID() == 500 and netMgr.IsMainActorVID(500), "SetMainActorVID / GetMainActorVID / IsMainActorVID")

	# Append main actor at (10000, 10000)
	var mainData: Variant = _CNetworkActorManager.SNetworkActorData.new()
	mainData.m_dwVID = 500
	mainData.m_bType = _CInstanceBase.TYPE_PC
	mainData.m_dwRace = 0
	mainData.m_dwEmpireID = 1
	mainData.m_dwLevel = 35
	mainData.m_stName = "MainPlayer"
	mainData.SetPosition(10000, 10000)
	netMgr.AppendActor(mainData)
	_check(chrMgr.GetInstancePtr(500) != null and chrMgr.GetMainInstancePtr() == chrMgr.GetInstancePtr(500),
		"AppendActor creates main actor in CPythonCharacterManager")

	# Near actor within CHAR_STAGE_VIEW_BOUND (20000) -> visible immediately
	var nearData: Variant = _CNetworkActorManager.SNetworkActorData.new()
	nearData.m_dwVID = 501
	nearData.m_bType = _CInstanceBase.TYPE_PC
	nearData.m_dwRace = 1
	nearData.m_stName = "NearAlly"
	nearData.SetPosition(11000, 10500)
	netMgr.AppendCharacter(nearData)
	_check(chrMgr.GetInstancePtr(501) != null, "Near actor instantiated immediately on AppendCharacter")

	# Far actor beyond CHAR_STAGE_VIEW_BOUND (20000) -> culled until visible
	var farData: Variant = _CNetworkActorManager.SNetworkActorData.new()
	farData.m_dwVID = 502
	farData.m_bType = _CInstanceBase.TYPE_ENEMY
	farData.m_dwRace = 101
	farData.m_stName = "FarMob"
	farData.SetPosition(50000, 50000)
	netMgr.AppendActor(farData)
	_check(chrMgr.GetInstancePtr(502) == null, "Far actor culled beyond CHAR_STAGE_VIEW_BOUND")

	# Deferred performance append -> created on Update() when within range
	var perfData: Variant = _CNetworkActorManager.SNetworkActorData.new()
	perfData.m_dwVID = 503
	perfData.m_bType = _CInstanceBase.TYPE_NPC
	perfData.m_dwRace = 9001
	perfData.m_stName = "DeferredNPC"
	perfData.SetPosition(10200, 10200)
	netMgr.AppendPerformanceCharacter(perfData)
	_check(chrMgr.GetInstancePtr(503) == null, "AppendPerformanceCharacter defers creation")
	netMgr.Update()
	_check(chrMgr.GetInstancePtr(503) != null, "CNetworkActorManager.Update() instantiates visible deferred actor")

	# UpdateActor
	var upd: Variant = _CNetworkActorManager.SNetworkUpdateActorData.new()
	upd.m_dwVID = 501
	upd.m_dwArmor = 11409
	upd.m_dwWeapon = 1009
	upd.m_dwHair = 2001
	upd.m_dwSash = 85005
	upd.m_dwAura = 49002
	upd.m_dwGuildID = 88
	upd.m_dwLevel = 75
	upd.m_sAlignment = 5000
	upd.m_byPKMode = _CInstanceBase.PK_MODE_FREE
	upd.m_dwMovSpd = 140
	upd.m_dwAtkSpd = 130
	upd.m_kAffectFlags.Set(_CInstanceBase.AFFECT_FIRE, true)
	netMgr.UpdateActor(upd)
	var inst501: Variant = chrMgr.GetInstancePtr(501)
	_check(inst501.m_dwArmor == 11409 and inst501.m_dwWeapon == 1009 and inst501.m_dwSash == 85005,
		"UpdateActor applies armor/weapon/sash")
	_check(inst501.GetLevel() == 75 and inst501.GetGuildID() == 88 and inst501.GetAlignment() == 5000,
		"UpdateActor applies level/guild/alignment")
	_check(inst501.IsAffect(_CInstanceBase.AFFECT_FIRE), "UpdateActor applies affect flags")

	# SyncActor & MoveActor & SetActorOwner
	netMgr.SyncActor(501, 10800, 10900)
	var p501: Vector3 = inst501.NEW_GetPixelPosition()
	_check(_approx(p501.x, 10800.0) and _approx(p501.y, 10900.0), "SyncActor updates pixel position")

	var moveData: Variant = _CNetworkActorManager.SNetworkMoveActorData.new()
	moveData.m_dwVID = 501
	moveData.m_dwTime = 100
	moveData.m_lPosX = 11200
	moveData.m_lPosY = 11300
	moveData.m_fRot = 45.0
	moveData.m_dwFunc = _CInstanceBase.FUNC_MOVE
	moveData.m_dwDuration = 500
	netMgr.MoveActor(moveData)
	_check(inst501.m_kQue_kCmdNew.size() >= 1, "MoveActor pushes TCP state command")

	netMgr.SetActorOwner(500, 501)
	_check(inst501.m_dwOwnerVID == 500, "SetActorOwner sets owner VID")

	# RemoveActor: remote fades out, main deletes immediately
	netMgr.RemoveActor(501)
	_check(chrMgr.GetInstancePtr(501) == null and chrMgr.IsDeadVID(501), "RemoveActor fades out remote actor")
	netMgr.RemoveActor(500)
	_check(chrMgr.GetInstancePtr(500) == null and not chrMgr.IsDeadVID(500), "RemoveActor immediately deletes main actor")


func _test_3d_actor_instance_bridge() -> void:
	_reset_world()
	var mgr: Variant = _CPythonCharacterManager.Instance()
	var scene_root := Node3D.new()
	scene_root.name = "Test3DActorBridgeRoot"
	root.add_child(scene_root)
	mgr.SetSceneRoot(scene_root)

	_chr.CreateInstance(900)
	_chr.SelectInstance(900)
	_chr.SetVirtualID(900)
	_chr.SetNameString("BridgeHero")
	_chr.SetInstanceType(_chr.INSTANCE_TYPE_PLAYER)
	_chr.SetRace(0)
	_chr.SetArmor(11209)
	_chr.SetWeapon(19)
	_chr.SetHair(1001)
	_chr.SetSash(85001)
	_chr.SetPixelPosition(1500, 2500, 300)
	_chr.SetRotation(90.0)
	_chr.Refresh()
	_chr.SetLoopMotion(_chr.MOTION_RUN)

	var inst: Variant = mgr.GetInstancePtr(900)
	var actor_node: Node3D = inst.GetActorNode()
	_check(actor_node != null and is_instance_valid(actor_node), "3D bridge creates real ActorInstance node")
	_check(actor_node.get_parent() == scene_root and scene_root.get_child_count() == 1,
		"3D bridge attaches ActorInstance under scene_root")
	# Metin2 PixelPosition (1500, +2500, 300) cm Z-up -> Godot (15.0, 3.0, +25.0) m Y-up (+Z = +PixelY, matching MapOutdoor/TerrainChunk)
	var gp: Vector3 = actor_node.global_position
	_check(_approx(gp.x, 15.0) and _approx(gp.y, 3.0) and _approx(gp.z, 25.0),
		"3D bridge converts Metin2 PixelPosition (1500,2500,300) -> Godot (15.0, 3.0, 25.0)")
	# chr.SetRotation(90) -> CInstanceBase m_fRotation = 270 deg -> ActorInstance.current_yaw = deg_to_rad(270)
	var yaw: float = float(actor_node.get("current_yaw"))
	_check(_approx(yaw, deg_to_rad(270.0), 0.02), "3D bridge rotates ActorInstance current_yaw")
	_check(int(actor_node.get("anim_state")) == 2, "3D bridge syncs MOTION_RUN -> AnimState.RUN (2)")
	_check(int(actor_node.get("armor_vnum")) == 11209 and int(actor_node.get("weapon_vnum")) == 19,
		"3D bridge syncs armor_vnum and weapon_vnum")

	_chr.Hide()
	_check(not actor_node.visible, "3D bridge Hide() sets ActorInstance.visible = false")
	_chr.Show()
	_check(actor_node.visible, "3D bridge Show() sets ActorInstance.visible = true")

	_chr.DeleteInstance(900)
	_check(not is_instance_valid(actor_node) and scene_root.get_child_count() == 0,
		"3D bridge frees ActorInstance cleanly on DeleteInstance")

	mgr.SetSceneRoot(null)
	root.remove_child(scene_root)
	scene_root.free()


class _FakeBackground:
	extends RefCounted
	var calls: Array = []
	var height_value: float = 123.5
	func GetHeight(x: float, y: float) -> float:
		calls.append([x, y])
		return height_value


class _FakeTextTail:
	extends RefCounted
	var color_calls: Array = []
	var attach_calls: Array = []
	var detach_calls: Array = []
	var delete_calls: Array = []
	func SetCharacterTextTailColor(vid: int, color: Color) -> void:
		color_calls.append([vid, color])
	func AttachTitle(vid: int, title: String, color: Color) -> void:
		attach_calls.append([vid, title, color])
	func DetachTitle(vid: int) -> void:
		detach_calls.append(vid)
	func DeleteCharacterTextTail(vid: int) -> void:
		delete_calls.append(vid)


func _test_bg_height_text_tail_and_collision() -> void:
	_reset_world()
	var mgr: Variant = _CPythonCharacterManager.Instance()
	var netStreamScript: Variant = load("res://engine/userinterface/c_python_network_stream.gd")
	_check(netStreamScript != null, "CPythonNetworkStream loads for _CallInstance tests")

	# 1. __GetBackgroundHeight: fallback 0.0 when CPythonBackground absent, real height when present
	var inst: Variant = mgr.RegisterInstance(700)
	inst.SetInstanceType(_CInstanceBase.TYPE_PC)
	inst.SetVirtualID(700)
	inst.SetRace(0)
	var hadBgDouble: bool = netStreamScript.s_kInstanceDoubles.has("CPythonBackground")
	var prevBgDouble: Variant = netStreamScript.s_kInstanceDoubles.get("CPythonBackground", null)
	netStreamScript.s_kInstanceDoubles.erase("CPythonBackground")
	var hFallback: float = inst.__GetBackgroundHeight(100.0, 200.0)
	_check(_approx(hFallback, 0.0), "__GetBackgroundHeight falls back to 0.0 without CPythonBackground")

	var fakeBg := _FakeBackground.new()
	fakeBg.height_value = 412.25
	netStreamScript.s_kInstanceDoubles["CPythonBackground"] = fakeBg
	var hReal: float = inst.__GetBackgroundHeight(320.0, 640.0)
	_check(_approx(hReal, 412.25) and fakeBg.calls.size() == 1,
		"__GetBackgroundHeight routes to CPythonBackground::GetHeight via _CallInstance")
	inst.SCRIPT_SetPixelPosition(320.0, 640.0)
	_check(_approx(inst.GetPixelPosition().z, 412.25),
		"SCRIPT_SetPixelPosition applies __GetBackgroundHeight to Z")
	if hadBgDouble:
		netStreamScript.s_kInstanceDoubles["CPythonBackground"] = prevBgDouble
	else:
		netStreamScript.s_kInstanceDoubles.erase("CPythonBackground")

	# 2. RefreshTextTail: SetCharacterTextTailColor + DetachTitle (TITLE_NONE) & AttachTitle (ranked)
	var hadTtDouble: bool = netStreamScript.s_kInstanceDoubles.has("CPythonTextTail")
	var prevTtDouble: Variant = netStreamScript.s_kInstanceDoubles.get("CPythonTextTail", null)
	var fakeTt := _FakeTextTail.new()
	netStreamScript.s_kInstanceDoubles["CPythonTextTail"] = fakeTt

	_chrmgr.RegisterTitleName(0, "Chivalric")
	_chrmgr.RegisterTitleColor(0, 64, 128, 255)
	inst.m_sAlignment = 0  # TITLE_NONE (grade 4)
	inst.RefreshTextTail()
	_check(fakeTt.color_calls.size() == 1 and int(fakeTt.color_calls[0][0]) == 700,
		"RefreshTextTail calls CPythonTextTail::SetCharacterTextTailColor")
	_check(fakeTt.detach_calls.size() == 1 and int(fakeTt.detach_calls[0]) == 700 and fakeTt.attach_calls.is_empty(),
		"RefreshTextTail calls DetachTitle when grade == TITLE_NONE")

	inst.SetAlignment(12000)  # grade 0 -> "Chivalric" (SetAlignment calls RefreshTextTailTitle -> RefreshTextTail)
	_check(fakeTt.attach_calls.size() == 1 and String(fakeTt.attach_calls[0][1]) == "Chivalric",
		"RefreshTextTail calls AttachTitle with g_TitleNameMap[grade] and GetTitleColor()")
	if hadTtDouble:
		netStreamScript.s_kInstanceDoubles["CPythonTextTail"] = prevTtDouble
	else:
		netStreamScript.s_kInstanceDoubles.erase("CPythonTextTail")

	# 3. __AttachHorseSaddle / __DetachHorseSaddle
	inst.MountHorse(20030)
	_check(inst.m_kHorse.IsSaddleAttached(), "MountHorse attaches horse saddle")
	inst.__DetachHorseSaddle()
	_check(not inst.m_kHorse.IsSaddleAttached(), "__DetachHorseSaddle detaches saddle while mounted")
	inst.__AttachHorseSaddle()
	_check(inst.m_kHorse.IsSaddleAttached(), "__AttachHorseSaddle reattaches saddle while mounted")
	inst.DismountHorse()
	_check(not inst.m_kHorse.IsSaddleAttached(), "DismountHorse detaches saddle and clears mount")

	# 4. AdjustCollisionWithOtherObjects (PythonCharacterManager.cpp:23-50)
	inst.NEW_SetPixelPosition(Vector3(1000.0, 1000.0, 0.0))
	inst.ResetBlendingPosition()
	# Overlapping NPC must be skipped per C++ (IsPC || IsNPC || IsEnemy)
	var npc: Variant = mgr.RegisterInstance(701)
	npc.SetInstanceType(_CInstanceBase.TYPE_NPC)
	npc.NEW_SetPixelPosition(Vector3(1010.0, 1000.0, 0.0))
	mgr.AdjustCollisionWithOtherObjects(inst)
	_check(not inst.m_bIsBlending, "AdjustCollisionWithOtherObjects ignores PC/NPC/Enemy actors")

	# Distant stone (> 800cm) must not collide
	var farStone: Variant = mgr.RegisterInstance(702)
	farStone.SetInstanceType(_CInstanceBase.TYPE_STONE)
	farStone.NEW_SetPixelPosition(Vector3(2500.0, 1000.0, 0.0))
	mgr.AdjustCollisionWithOtherObjects(inst)
	_check(not inst.m_bIsBlending, "AdjustCollisionWithOtherObjects ignores obstacles beyond 800cm")

	# Overlapping stone triggers TestPhysicsBlendingCollision -> SetBlendingPosition(curPos)
	var nearStone: Variant = mgr.RegisterInstance(703)
	nearStone.SetInstanceType(_CInstanceBase.TYPE_STONE)
	nearStone.NEW_SetPixelPosition(Vector3(1020.0, 1000.0, 0.0))
	mgr.AdjustCollisionWithOtherObjects(inst)
	_check(inst.m_bIsBlending and _approx(inst.GetBlendingPosition().x, 1000.0),
		"AdjustCollisionWithOtherObjects sets blending position on obstacle collision")

	# Non-PC actor returns immediately without adjusting
	npc.ResetBlendingPosition()
	mgr.AdjustCollisionWithOtherObjects(npc)
	_check(not npc.m_bIsBlending, "AdjustCollisionWithOtherObjects ignores non-PC source actor")
