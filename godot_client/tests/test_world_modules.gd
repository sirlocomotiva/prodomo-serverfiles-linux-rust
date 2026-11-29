## Headless tests for Slice 2A world modules:
## background, miniMap, textTail, nonplayer, loading, effect, fly, grpThing, snd.
extends SceneTree

var _failures: int = 0
var _checks: int = 0


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_failures += 1
		printerr("FAIL: %s" % msg)


func _run() -> void:
	_test_background()
	_test_minimap()
	_test_text_tail()
	_test_nonplayer()
	_test_loading()
	_test_effect_and_fly()
	_test_grp_thing()
	_test_snd()

	print("test_world_modules: %d checks" % _checks)
	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _test_background() -> void:
	background.Initialize()
	var bg := CPythonBackground.Instance()
	bg.ParseAtlasInfoText("metin2_map_a1\t409600\t896000\t4\t5\nmetin2_map_b1\t0\t102400\t4\t5\n")
	_check(bg.GetMapInfoCount() == 2, "background parsed 2 maps from atlasinfo")

	var info: Array = background.GlobalPositionToMapInfo(409600 + 5000, 896000 + 6000)
	_check(str(info[0]) == "metin2_map_a1" and int(info[1]) == 409600 and int(info[2]) == 896000, "background.GlobalPositionToMapInfo resolves map")

	var local_pos: Array = background.GlobalPositionToLocalPosition(409600 + 5000, 896000 + 6000)
	_check(int(local_pos[0]) == 5000 and int(local_pos[1]) == 6000, "background.GlobalPositionToLocalPosition computes offset")

	# Negative control: out-of-bounds global coords
	var bad_info: Array = background.GlobalPositionToMapInfo(99999999, 99999999)
	_check(str(bad_info[0]) == "" and int(bad_info[1]) == 0, "background.GlobalPositionToMapInfo negative control")

	background.LoadMap("metin2_map_a1", 100.0, 200.0, 0.0)
	_check(background.GetCurrentMapName() == "metin2_map_a1", "background.GetCurrentMapName after LoadMap")

	background.EnableSoftwareTiling(1)
	_check(background.IsSoftwareTiling() == 1, "background.EnableSoftwareTiling(1)")
	background.EnableSoftwareTiling(0)
	_check(background.IsSoftwareTiling() == 0, "background.EnableSoftwareTiling(0)")

	background.EnableSnow(1)
	_check(bg.IsSnowEnabled(), "background.EnableSnow(1)")
	background.EnableSnow(0)
	_check(not bg.IsSnowEnabled(), "background.EnableSnow(0)")

	background.RegisterEnvironmentData(1, "d:/ymir work/environment/moonlight04.msenv")
	_check(bg.HasEnvironmentData(1), "background.RegisterEnvironmentData")
	background.SetEnvironmentData(1)

	background.SetShadowLevel(3)
	_check(bg.GetShadowLevel() == 3, "background.SetShadowLevel")
	_check(background.GetRenderShadowTime() >= 0, "background.GetRenderShadowTime")
	_check(background.GetShadowMapColor(0.0, 0.0) == 0xFFFFFFFF, "background.GetShadowMapColor")

	background.SetVisiblePart(background.PART_TERRAIN, 0)
	_check(not bg.IsVisiblePart(background.PART_TERRAIN), "background.SetVisiblePart(0)")
	background.SetVisiblePart(background.PART_TERRAIN, 1)
	_check(bg.IsVisiblePart(background.PART_TERRAIN), "background.SetVisiblePart(1)")

	background.SetSplatLimit(25000)
	_check(bg.GetSplatLimit() == 25000, "background.SetSplatLimit")
	_check(background.GetRenderedSplatNum().size() == 4, "background.GetRenderedSplatNum")
	_check(background.GetRenderedGraphicThingInstanceNum().size() == 2, "background.GetRenderedGraphicThingInstanceNum")

	background.SetViewDistanceSet(2, 33333.0)
	background.SelectViewDistanceNum(2)
	_check(absf(background.GetFarClip() - 33333.0) < 0.01, "background.GetFarClip")
	var dinfo: Array = background.GetDistanceSetInfo()
	_check(int(dinfo[0]) == 2 and absf(float(dinfo[3]) - 33333.0) < 0.01, "background.GetDistanceSetInfo")

	background.SetBGLoading(true)
	background.SetRenderSort(0)
	background.SetTransparentTree(1)
	background.SetXMasTree(2)
	background.RegisterDungeonMapName("metin2_map_deviltower1")
	_check(bg.IsDungeonMap("metin2_map_deviltower1"), "background.RegisterDungeonMapName")

	background.VisibleGuildArea()
	_check(bg.IsGuildAreaVisible(), "background.VisibleGuildArea")
	background.DisableGuildArea()
	_check(not bg.IsGuildAreaVisible(), "background.DisableGuildArea")

	background.BeginEnvironment()
	background.SetCharacterDirLight()
	background.SetBackgroundDirLight()
	background.EndEnvironment()
	background.Update(100.0, 200.0, 0.0)
	background.Render()
	background.RenderPCBlocker()
	background.RenderCollision()
	background.RenderSky()
	background.RenderCloud()
	background.RenderWater()
	background.RenderEffect()
	background.RenderBeforeLensFlare()
	background.RenderAfterLensFlare()
	background.RenderCharacterShadowToTexture()
	background.RenderDungeon()
	_check(absf(background.GetHeight(100.0, 200.0)) < 0.01, "background.GetHeight without 3D terrain")
	_check(background.GetPickingPoint().size() == 3, "background.GetPickingPoint")

	background.WarpTest(4100, 9000)
	_check(background.GetCurrentMapName() == "metin2_map_a1", "background.WarpTest")
	background.Destroy()
	_check(background.GetCurrentMapName() == "", "background.Destroy clears map")


func _test_minimap() -> void:
	miniMap.Destroy()
	miniMap.Create()
	_check(miniMap.isShow(), "miniMap.Create shows minimap")
	miniMap.Hide()
	_check(not miniMap.isShow(), "miniMap.Hide")
	miniMap.Show()
	_check(miniMap.isShow(), "miniMap.Show")

	miniMap.SetScale(1.0)
	miniMap.ScaleUp()
	_check(absf(CPythonMiniMap.Instance().GetScale() - 2.0) < 0.01, "miniMap.ScaleUp")
	miniMap.ScaleDown()
	_check(absf(CPythonMiniMap.Instance().GetScale() - 1.0) < 0.01, "miniMap.ScaleDown")

	miniMap.SetMiniMapSize(128.0, 128.0)
	miniMap.SetCenterPosition(500.0, 600.0)
	miniMap.Update(500.0, 600.0)
	miniMap.Render(10.0, 20.0)

	CPythonMiniMap.Instance().AddMiniMapMark(miniMap.TYPE_NPC, "Blacksmith", 12300.0, 45600.0, 50.0, 60.0, 0xFF00FF00)
	var info: Array = miniMap.GetInfo(51.0, 59.0)
	_check(int(info[0]) == 1 and str(info[1]) == "Blacksmith" and int(info[2]) == 123, "miniMap.GetInfo finds mark")
	var miss: Array = miniMap.GetInfo(999.0, 999.0)
	_check(int(miss[0]) == 0, "miniMap.GetInfo negative control")

	miniMap.LoadAtlas()
	_check(miniMap.IsAtlas(), "miniMap.LoadAtlas sets IsAtlas")
	miniMap.ShowAtlas()
	_check(miniMap.isShowAtlas(), "miniMap.ShowAtlas")
	miniMap.HideAtlas()
	_check(not miniMap.isShowAtlas(), "miniMap.HideAtlas")
	miniMap.UpdateAtlas()
	miniMap.RenderAtlas(0.0, 0.0)

	var asz: Array = miniMap.GetAtlasSize()
	_check(bool(asz[0]) and int(asz[1]) > 0 and int(asz[2]) > 0, "miniMap.GetAtlasSize")

	miniMap.AddWayPoint(42, 100.0, 120.0, "QuestTarget")
	var ainfo: Array = miniMap.GetAtlasInfo(101.0, 119.0)
	_check(int(ainfo[0]) == 1 and str(ainfo[1]) == "QuestTarget", "miniMap.GetAtlasInfo finds waypoint")
	miniMap.RemoveWayPoint(42)
	_check(not CPythonMiniMap.Instance().HasWayPoint(42), "miniMap.RemoveWayPoint")

	CPythonMiniMap.Instance().RegisterGuildArea(77, 10.0, 10.0, 50.0, 50.0)
	_check(miniMap.GetGuildAreaID(25.0, 25.0) == 77, "miniMap.GetGuildAreaID hit")
	_check(miniMap.GetGuildAreaID(200.0, 200.0) == 0xFFFFFFFF, "miniMap.GetGuildAreaID miss")

	var dummy := RefCounted.new()
	miniMap.RegisterAtlasWindow(dummy)
	_check(CPythonMiniMap.Instance().GetAtlasWindow() == dummy, "miniMap.RegisterAtlasWindow")
	miniMap.UnregisterAtlasWindow()
	_check(CPythonMiniMap.Instance().GetAtlasWindow() == null, "miniMap.UnregisterAtlasWindow")
	miniMap.Destroy()


func _test_text_tail() -> void:
	textTail.Clear()
	textTail.RegisterCharacterTextTail(5, 1001)
	CPythonTextTail.Instance().SetTextTailPosition(1001, 120.0, 240.0, 0.5)
	var pos: Array = textTail.GetPosition(1001)
	_check(absf(float(pos[0]) - 120.0) < 0.01 and absf(float(pos[1]) - 240.0) < 0.01, "textTail.GetPosition")

	textTail.AttachTitle(1001, "Chivalric", 0.2, 0.6, 1.0)
	CPythonTextTail.Instance().SetCharacterTextTailColor(1001, Color(1.0, 0.5, 0.0, 1.0))
	CPythonTextTail.Instance().DetachTitle(1001)

	textTail.RegisterChatTail(1001, "Hello world!")
	_check(textTail.IsChat(1001) == 1, "textTail.IsChat(1001) == 1")
	_check(textTail.IsChat(9999) == 0, "textTail.IsChat negative control")

	textTail.RegisterInfoTail(1001, "Info msg")
	CPythonTextTail.Instance().RegisterItemTextTail(2001, "Sword+9", 300.0, 300.0, 0.0)
	CPythonTextTail.Instance().RegisterItemTextTail(2002, "Potion", 300.0, 300.0, 0.0)
	textTail.ShowCharacterTextTail(1001)
	textTail.ShowItemTextTail(2001)
	textTail.ShowItemTextTail(2002)
	textTail.ArrangeTextTail()
	textTail.UpdateAllTextTail()
	textTail.UpdateShowingTextTail()
	textTail.Render()

	_check(textTail.Pick(300, 300) == 2001, "textTail.Pick hits item tail")
	_check(textTail.Pick(5, 5) == -1, "textTail.Pick negative control")
	textTail.SelectItemName(2001)

	textTail.EnablePKTitle(0)
	_check(not CPythonTextTail.Instance().IsPKTitleEnabled(), "textTail.EnablePKTitle(0)")
	textTail.EnablePKTitle(1)
	_check(CPythonTextTail.Instance().IsPKTitleEnabled(), "textTail.EnablePKTitle(1)")

	textTail.ShowAllTextTail()
	textTail.HideAllTextTail()
	textTail.Clear()


func _test_nonplayer() -> void:
	CPythonNonPlayer.Instance().Destroy()
	# Load real converted mob_proto from assets
	nonplayer.LoadNonPlayerData("res://assets/data/locale/mob_proto/en.json")
	_check(CPythonNonPlayer.Instance().GetEntryCount() > 100, "nonplayer loaded real mob_proto entries")

	# Wild Dog (vnum 101) is always in Metin2 mob_proto
	var name101 := nonplayer.GetMonsterName(101)
	_check(not name101.is_empty(), "nonplayer.GetMonsterName(101) non-empty")
	_check(nonplayer.GetMonsterLevel(101) >= 1, "nonplayer.GetMonsterLevel(101) >= 1")
	_check(nonplayer.GetMonsterMaxHP(101) > 0, "nonplayer.GetMonsterMaxHP(101) > 0")
	var dmg: Array = nonplayer.GetMonsterDamage(101)
	_check(dmg.size() == 2, "nonplayer.GetMonsterDamage returns [min, max]")
	_check(nonplayer.GetMonsterExp(101) >= 0, "nonplayer.GetMonsterExp")
	_check(nonplayer.GetMonsterGoldMin(101) >= 0 and nonplayer.GetMonsterGoldMax(101) >= 0, "nonplayer.GetMonsterGoldMin/Max")
	_check(nonplayer.GetMonsterRaceFlag(101) >= 0, "nonplayer.GetMonsterRaceFlag")
	_check(nonplayer.GetMonsterRegenCycle(101) >= 0, "nonplayer.GetMonsterRegenCycle")
	_check(nonplayer.GetMonsterRegenPercent(101) >= 0, "nonplayer.GetMonsterRegenPercent")
	_check(nonplayer.GetMonsterDamageMultiply(101) >= 0.0, "nonplayer.GetMonsterDamageMultiply")
	_check(nonplayer.GetMonsterST(101) >= 0 and nonplayer.GetMonsterDX(101) >= 0, "nonplayer.GetMonsterST/DX")
	_check(nonplayer.GetEventType(101) >= 0, "nonplayer.GetEventType")

	# Test resists OOB negative control (ADR-0008 defect fix)
	CPythonNonPlayer.Instance().RegisterMobTable({
		"vnum": 99999,
		"locale_name": "TestStone",
		"type": 2,
		"resists": [10, 20, 30],
	})
	_check(nonplayer.IsMonsterStone(99999) == 1, "nonplayer.IsMonsterStone(99999) == 1")
	_check(nonplayer.IsMonsterStone(101) == 0, "nonplayer.IsMonsterStone(101) == 0")
	_check(nonplayer.GetMonsterResistsPercent(99999, 1) == 20, "nonplayer.GetMonsterResistsPercent valid index")
	_check(nonplayer.GetMonsterResistsPercent(99999, 11) == 10, "nonplayer.GetMonsterResistsPercent OOB falls back to 0")

	# VID lookups without spawned instance -> -1 / ON_CLICK_EVENT_NONE
	_check(nonplayer.GetEventTypeByVID(999999) == nonplayer.ON_CLICK_EVENT_NONE, "nonplayer.GetEventTypeByVID miss")
	_check(nonplayer.GetLevelByVID(999999) == -1, "nonplayer.GetLevelByVID miss")
	_check(nonplayer.GetGradeByVID(999999) == -1, "nonplayer.GetGradeByVID miss")
	_check(nonplayer.GetRaceNumByVID(999999) == -1, "nonplayer.GetRaceNumByVID miss")


func _test_loading() -> void:
	loading.RegisterSkill(loading.RACE_WARRIOR_M, 1, 1)
	var skills := CPythonLoading.Instance().GetRegisteredSkills()
	_check(int(skills.get(1, 0)) == 1, "loading.RegisterSkill sets Warrior Body slot 1 -> skill 1")
	_check(int(skills.get(101, 0)) == 122, "loading.RegisterSkill sets support skill slot 101 -> 122")
	_check(int(skills.get(200, 0)) == 151, "loading.RegisterSkill sets guild passive skill slot 200 -> 151")
	_check(int(skills.get(210, 0)) == 152, "loading.RegisterSkill sets guild active skill slot 210 -> 152")


func _test_effect_and_fly() -> void:
	CEffectManager.Instance().Destroy()
	effect.RegisterEffect("d:/ymir work/effect/etc/levelup_1/level_up.mse")
	_check(CEffectManager.Instance().IsRegistered("d:/ymir work/effect/etc/levelup_1/level_up.mse"), "effect.RegisterEffect")

	var idx := effect.CreateEffect("d:/ymir work/effect/etc/levelup_1/level_up.mse")
	_check(idx > 0, "effect.CreateEffect returns positive index")
	effect.SetPosition(idx, 10.0, 20.0, 30.0)
	var pos := CEffectManager.Instance().GetEffectInstancePosition(idx)
	_check(pos.is_equal_approx(Vector3(10.0, 20.0, 30.0)), "effect.SetPosition updates position")
	effect.Update()
	effect.Render()
	effect.DeleteEffect(idx)
	_check(CEffectManager.Instance().GetEffectInstanceCount() == 0, "effect.DeleteEffect removes instance")

	CFlyingManager.Instance().Destroy()
	effect.RegisterIndexedFlyData(effect.FLY_EXP, effect.INDEX_FLY_TYPE_NORMAL, "d:/ymir work/effect/etc/gathering/ga_piece_yellow_small2.msf")
	_check(CFlyingManager.Instance().HasIndexedFlyData(effect.FLY_EXP), "effect.RegisterIndexedFlyData")
	var fid := CFlyingManager.Instance().CreateIndexedFly(effect.FLY_EXP, Vector3.ZERO, Vector3(100.0, 0.0, 0.0), 50.0)
	_check(fid > 0 and CFlyingManager.Instance().GetInstanceCount() == 1, "CFlyingManager.CreateIndexedFly")
	fly.Update()
	fly.Render()
	CFlyingManager.Instance().DeleteAllInstances()
	_check(CFlyingManager.Instance().GetInstanceCount() == 0, "CFlyingManager.DeleteAllInstances")


func _test_grp_thing() -> void:
	_check(grpThing.Generate("") == 0, "grpThing.Generate empty returns 0")
	var h := grpThing.Generate("d:/ymir work/pc/warrior/warrior_novice.gr2")
	_check(h > 0, "grpThing.Generate returns handle")
	grpThing.SetPosition(h, 1.0, 2.0, 3.0)
	grpThing.SetRotation(h, 45.0)
	grpThing.SetScale(h, 2.0, 2.0, 2.0)
	grpThing.SetFileName(h, "d:/ymir work/pc/warrior/warrior_lord.gr2")
	grpThing.Update(h)
	grpThing.Render(h)
	var inst := grpThing._GetInstance(h)
	_check(str(inst["file_name"]) == "d:/ymir work/pc/warrior/warrior_lord.gr2", "grpThing.SetFileName")
	_check(absf(float(inst["rotation"]) - 45.0) < 0.01, "grpThing.SetRotation")
	_check(int(inst["updated_count"]) == 1 and int(inst["rendered_count"]) == 1, "grpThing.Update & Render")
	grpThing.Delete(h)
	_check(grpThing._GetInstance(h).is_empty(), "grpThing.Delete")


func _test_snd() -> void:
	snd.SetMusicVolume(0.5)
	snd.SetMusicVolumef(0.6)
	_check(absf(snd._music_volume - 0.6) < 0.01, "snd.SetMusicVolume / SetMusicVolumef")
	snd.SetSoundVolume(3)
	_check(snd._sound_volume_grade == 3 and absf(snd._sound_volume_ratio - 0.6) < 0.01, "snd.SetSoundVolume")
	snd.SetSoundVolumef(0.4)
	_check(absf(snd._sound_volume_ratio - 0.4) < 0.01, "snd.SetSoundVolumef")
	snd.SetSoundScale(150.0)
	snd.SetAmbienceSoundScale(0.75)
	_check(absf(snd._sound_scale - 150.0) < 0.01 and absf(snd._ambience_sound_scale - 0.75) < 0.01, "snd.SetSoundScale & SetAmbienceSoundScale")
	snd.PlaySound("sound/ui/click.wav")
	snd.PlaySound3D(100.0, 200.0, 0.0, "sound/ui/click.wav")
	snd.PlayMusic("enter_the_east.mp3")
	_check(snd._current_music == "bgm/enter_the_east.mp3", "snd.PlayMusic")
	snd.FadeLimitOutMusic("enter_the_east.mp3", 0.25)
	_check(absf(float(snd._music_fade_limit.get("bgm/enter_the_east.mp3", -1.0)) - 0.25) < 0.01, "snd.FadeLimitOutMusic")
	snd.FadeOutMusic("enter_the_east.mp3")
	_check(snd._current_music == "", "snd.FadeOutMusic")
	snd.FadeInMusic("enter_the_east.mp3")
	snd.FadeOutAllMusic()
	_check(snd._current_music == "", "snd.FadeOutAllMusic")
	snd.StopAllSound()
