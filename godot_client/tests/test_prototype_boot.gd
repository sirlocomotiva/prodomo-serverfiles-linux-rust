extends SceneTree
## Headless integration test proving:
## - CPythonSystem + ALL 56 mod.systemSetting.* rows (55 functions + 10 constants)
## - CPythonApplication + ALL 113 mod.app.* rows (112 functions + constants)
## - ui/system.gd + ui/prototype.gd + scenes/prototype.tscn booting cleanly through
##   logo -> login -> empire -> select -> create -> loading phases.
## Run: Godot --headless --path godot_client --script res://tests/test_prototype_boot.gd

var _failures := 0


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, label: String) -> void:
	if cond:
		print("[PASS] %s" % label)
	else:
		print("[FAIL] %s" % label)
		_failures += 1


func _remove_user_file(path: String) -> void:
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		DirAccess.remove_absolute(abs_path)


func _run() -> void:
	await process_frame
	_test_system_setting_all_56()
	_test_app_all_113()
	_test_system_module()
	await _test_prototype_scene_boot_and_phases()
	await _test_main_scene_cutover()
	await _test_prototype_run_app_loop()
	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _test_system_setting_all_56() -> void:
	var sys := CPythonSystem.Instance()
	var orig_cfg_path := sys.m_strConfigPath
	var orig_iface_path := sys.m_strInterfaceConfigPath
	var tmp_cfg := "user://test_prototype_metin2.cfg"
	var tmp_iface := "user://test_prototype_interface.cfg"
	_remove_user_file(tmp_cfg)
	_remove_user_file(tmp_iface)

	sys.m_strConfigPath = tmp_cfg
	sys.m_strInterfaceConfigPath = tmp_iface
	sys.SetDefaultConfig()
	sys.GetDisplaySettings()

	# Constants (10 window indices)
	_check(
		systemSetting.WINDOW_STATUS == 0
		and systemSetting.WINDOW_INVENTORY == 1
		and systemSetting.WINDOW_ABILITY == 2
		and systemSetting.WINDOW_SOCIETY == 3
		and systemSetting.WINDOW_JOURNAL == 4
		and systemSetting.WINDOW_COMMAND == 5
		and systemSetting.WINDOW_QUICK == 6
		and systemSetting.WINDOW_GAUGE == 7
		and systemSetting.WINDOW_MINIMAP == 8
		and systemSetting.WINDOW_CHAT == 9,
		"systemSetting: all 10 WINDOW_* constants match PythonSystem.h"
	)

	# Resolution & frequency enumeration + OOB guards (ADR-0008 defect fix)
	var res_cnt := systemSetting.GetResolutionCount()
	_check(res_cnt >= 8, "systemSetting.GetResolutionCount returns >= 8 modes")
	var r0: Array = systemSetting.GetResolution(0)
	_check(int(r0[0]) >= 800 and int(r0[1]) >= 600 and (int(r0[2]) == 16 or int(r0[2]) == 32),
		"systemSetting.GetResolution(0) returns valid [w, h, bpp]")
	_check(systemSetting.GetFrequencyCount(0) >= 1 and systemSetting.GetFrequency(0, 0) > 0,
		"systemSetting.GetFrequencyCount / GetFrequency return valid Hz")
	_check(systemSetting.GetFrequencyCount(-1) == 0 and systemSetting.GetResolution(-1) == [0, 0, 0],
		"systemSetting: negative resolution indices are safely bounded")

	# SetConfig / GetConfig / ApplyConfig / SaveConfig / LoadConfig round-trip
	systemSetting.SetConfig(0, 0, 1, 3, 0, 1, 4, 2, 4)
	_check(systemSetting.GetWidth() == int(r0[0]) and systemSetting.GetHeight() == int(r0[1]),
		"systemSetting.SetConfig updates GetWidth/GetHeight")
	var cur_res: Array = systemSetting.GetCurrentResolution()
	_check(cur_res == r0, "systemSetting.GetCurrentResolution matches SetConfig")
	_check(systemSetting.IsSoftwareCursor() == 1, "systemSetting.IsSoftwareCursor reflects SetConfig")
	var cfg_arr: Array = systemSetting.GetConfig()
	_check(cfg_arr.size() == 8 and int(cfg_arr[2]) == 1 and int(cfg_arr[3]) == 0
		and int(cfg_arr[5]) == 4 and int(cfg_arr[6]) == 2 and int(cfg_arr[7]) == 4,
		"systemSetting.GetConfig returns 8-tuple matching SetConfig")

	# All individual setters & getters
	systemSetting.SetMusicVolume(0.75)
	_check(is_equal_approx(systemSetting.GetMusicVolume(), 0.75), "systemSetting.Set/GetMusicVolume")
	systemSetting.SetSoundVolumef(0.8)
	_check(systemSetting.GetSoundVolume() == 4, "systemSetting.SetSoundVolumef/GetSoundVolume")
	systemSetting.SetFOVLevel(95.5)
	_check(is_equal_approx(systemSetting.GetFOVLevel(), 95.5), "systemSetting.Set/GetFOVLevel")
	systemSetting.SetFOVLevel(500.0)
	_check(is_equal_approx(systemSetting.GetFOVLevel(), 120.0), "systemSetting.SetFOVLevel clamps max 120")
	systemSetting.SetFOVLevel(72.5)

	systemSetting.SetSaveID(1, "prodomo_tester")
	_check(systemSetting.isSaveID() == 1 and systemSetting.GetSaveID() == "prodomo_tester",
		"systemSetting.SetSaveID/isSaveID/GetSaveID")

	systemSetting.SetViewChatFlag(0)
	_check(systemSetting.IsViewChat() == 0, "systemSetting.SetViewChatFlag/IsViewChat")
	systemSetting.SetAlwaysShowNameFlag(0)
	_check(systemSetting.IsAlwaysShowName() == 0, "systemSetting.SetAlwaysShowNameFlag/IsAlwaysShowName")
	systemSetting.SetShowDamageFlag(0)
	_check(systemSetting.IsShowDamage() == 0, "systemSetting.SetShowDamageFlag/IsShowDamage")
	systemSetting.SetShowSalesTextFlag(0)
	_check(systemSetting.IsShowSalesText() == 0, "systemSetting.SetShowSalesTextFlag/IsShowSalesText")
	systemSetting.SetShowMobAIFlag(0)
	_check(systemSetting.IsShowMobAIFlag() == 0, "systemSetting.SetShowMobAIFlag/IsShowMobAIFlag")
	systemSetting.SetShowMobLevel(0)
	_check(systemSetting.IsShowMobLevel() == 0, "systemSetting.SetShowMobLevel/IsShowMobLevel")

	systemSetting.SetShadowLevel(4)
	_check(systemSetting.GetShadowLevel() == 4, "systemSetting.Set/GetShadowLevel")
	systemSetting.SetEffectLevel(3)
	_check(systemSetting.GetEffectLevel() == 3, "systemSetting.Set/GetEffectLevel")
	systemSetting.SetDropItemLevel(2)
	_check(systemSetting.GetDropItemLevel() == 2, "systemSetting.Set/GetDropItemLevel")
	systemSetting.SetNpcNameStatusFlag(1)
	_check(systemSetting.IsNpcNameStatus() == 1, "systemSetting.SetNpcNameStatusFlag/IsNpcNameStatus")
	systemSetting.SetStoneScale(1.35)
	_check(is_equal_approx(systemSetting.GetStoneScale(), 1.35), "systemSetting.Set/GetStoneScale")
	systemSetting.SetBossScale(1.5)
	_check(is_equal_approx(systemSetting.GetBossScale(), 1.5), "systemSetting.Set/GetBossScale")
	systemSetting.SetAmbianceMode(2)
	_check(systemSetting.GetAmbianceMode() == 2, "systemSetting.Set/GetAmbianceMode")
	systemSetting.SetPrivateShopViewDistance(0.6)
	_check(is_equal_approx(systemSetting.GetPrivateShopViewDistance(), 0.6),
		"systemSetting.Set/GetPrivateShopViewDistance")

	systemSetting.ReserveResource()
	systemSetting.ApplyConfig()

	# SaveConfig -> reset -> LoadConfig roundtrip
	_check(systemSetting.SaveConfig() == 1, "systemSetting.SaveConfig writes metin2.cfg")
	sys.SetDefaultConfig()
	_check(sys.LoadConfig(), "CPythonSystem.LoadConfig reloads saved config")
	_check(
		is_equal_approx(systemSetting.GetMusicVolume(), 0.75)
		and systemSetting.GetSoundVolume() == 4
		and is_equal_approx(systemSetting.GetFOVLevel(), 72.5)
		and systemSetting.GetSaveID() == "prodomo_tester"
		and systemSetting.GetShadowLevel() == 4
		and systemSetting.GetEffectLevel() == 3
		and systemSetting.GetDropItemLevel() == 2
		and systemSetting.IsNpcNameStatus() == 1
		and is_equal_approx(systemSetting.GetStoneScale(), 1.35)
		and is_equal_approx(systemSetting.GetBossScale(), 1.5)
		and systemSetting.GetAmbianceMode() == 2
		and is_equal_approx(systemSetting.GetPrivateShopViewDistance(), 0.6),
		"CPythonSystem SaveConfig/LoadConfig preserves all release fields"
	)

	# Interface handler + WindowStatus binary roundtrip
	var iface_cb := _InterfaceCallbackStub.new()
	systemSetting.SetInterfaceHandler(iface_cb)
	systemSetting.SaveWindowStatus(systemSetting.WINDOW_INVENTORY, 1, 0, 120, 240, 360)
	systemSetting.SaveWindowStatus(-1, 1, 1, 1, 1, 1) # OOB safety check
	_check(systemSetting.GetWindowStatus(systemSetting.WINDOW_INVENTORY) == [1, 0, 120, 240, 360],
		"systemSetting.SaveWindowStatus/GetWindowStatus")
	sys.SaveInterfaceStatus()
	_check(iface_cb.saved_count == 1, "CPythonSystem.SaveInterfaceStatus invokes OnSaveInterfaceStatus")
	systemSetting.SaveWindowStatus(systemSetting.WINDOW_INVENTORY, 0, 0, 0, 0, 0)
	_check(sys.LoadInterfaceStatus(), "CPythonSystem.LoadInterfaceStatus reads binary interface.cfg")
	_check(systemSetting.GetWindowStatus(systemSetting.WINDOW_INVENTORY) == [1, 0, 120, 240, 360],
		"CPythonSystem LoadInterfaceStatus restores saved window geometry")
	var _is_iface := systemSetting.isInterfaceConfig()
	_check(_is_iface == 0 or _is_iface == 1, "systemSetting.isInterfaceConfig returns 0/1")
	systemSetting.DestroyInterfaceHandler()

	# Clean up scratch files and restore defaults
	_remove_user_file(tmp_cfg)
	_remove_user_file(tmp_iface)
	sys.m_strConfigPath = orig_cfg_path
	sys.m_strInterfaceConfigPath = orig_iface_path
	sys.SetDefaultConfig()


class _InterfaceCallbackStub:
	extends RefCounted
	var saved_count := 0

	func OnSaveInterfaceStatus() -> void:
		saved_count += 1


func _test_app_all_113() -> void:
	var host := Node.new()
	root.add_child(host)
	var rkApp := CPythonApplication.new()
	rkApp.Initialize(host)

	var err := app.Create("TestTitle", 1024, 768, 1)
	_check(err == "", "app.Create creates _MSWindow cleanly")
	_check(rkApp.GetWidth() == 1024 and rkApp.GetHeight() == 768, "CPythonApplication stores width/height")

	# Stage & feature flags
	_check(app.IsDevStage() == 0 and app.IsTestStage() == 0 and app.IsLiveStage() == 1,
		"app.IsDevStage/IsTestStage/IsLiveStage match release build")
	app.SetTextTailLivingTime(2.5)
	_check(CPythonApplication.g_lTextTailLivingTime == 2500, "app.SetTextTailLivingTime converts sec->ms")
	app.EnablePerformanceTime("RENDER_GAME", 1)
	_check(CPythonApplication.PERF_CHECKER_RENDER_GAME, "app.EnablePerformanceTime toggles RENDER_GAME")
	app.EnablePerformanceTime("RENDER_GAME", 0)
	app.SetHairColorEnable(1)
	app.SetArmorSpecularEnable(1)
	app.SetWeaponSpecularEnable(1)
	app.SetSkillEffectUpgradeEnable(1)
	app.SetTwoHandedWeaponAttSpeedDecreaseValue(12)
	app.SetRideHorseEnable(1)
	_check(
		CPythonApplication.HAIR_COLOR_ENABLE == 1
		and CPythonApplication.USE_ARMOR_SPECULAR == 1
		and CPythonApplication.USE_WEAPON_SPECULAR == 1
		and CPythonApplication.SKILL_EFFECT_UPGRADE_ENABLE == 1
		and CPythonApplication.TWOHANDED_WEWAPON_ATT_SPEED_DECREASE_VALUE == 12
		and CPythonApplication.RIDE_HORSE_ENABLE == 1,
		"app feature flag setters update CPythonApplication globals"
	)

	# Camera surface
	app.SetCameraMaxDistance(3500.0)
	_check(is_equal_approx(CPythonApplication.ms_fCameraMaxDistance, 3500.0), "app.SetCameraMaxDistance")
	app.SetCamera(1600.0, 25.0, 45.0, 175.0)
	var cam: Array = app.GetCamera()
	_check(
		is_equal_approx(float(cam[0]), 1600.0)
		and is_equal_approx(app.GetCameraPitch(), 25.0)
		and is_equal_approx(app.GetCameraRotation(), 45.0)
		and is_equal_approx(float(cam[3]), 175.0),
		"app.SetCamera/GetCamera/GetCameraPitch/GetCameraRotation"
	)
	app.SetCameraSpeed(200)
	app.EnableSpecialCameraMode()
	app.RotateCamera(1)
	app.PitchCamera(-1)
	app.ZoomCamera(1)
	app.MovieRotateCamera(1)
	app.MoviePitchCamera(1)
	app.MovieZoomCamera(-1)
	app.MovieResetCamera()
	app.SetCameraSetting(100, 200, 300, 1200, 90, 20)
	_check(is_equal_approx(app.GetCameraRotation(), 90.0) and is_equal_approx(app.GetCameraPitch(), 20.0),
		"app.SetCameraSetting sets event camera")
	var tmp_cam := "user://test_prototype_cam.txt"
	_remove_user_file(tmp_cam)
	app.SaveCameraSetting(tmp_cam)
	app.SetDefaultCamera()
	_check(app.LoadCameraSetting(tmp_cam) == 1, "app.SaveCameraSetting/LoadCameraSetting roundtrip")
	_check(is_equal_approx(app.GetCameraRotation(), 90.0), "app.LoadCameraSetting restores rotation")
	app.SetDefaultCamera()
	_remove_user_file(tmp_cam)

	# Keyboard & mouse & cursor
	var ev_down := InputEventKey.new()
	ev_down.keycode = KEY_A
	ev_down.physical_keycode = KEY_A
	ev_down.pressed = true
	rkApp.WindowProcedure(ev_down)
	rkApp.UpdateKeyboard()
	_check(app.IsPressed(app.DIK_A) == 1, "app.IsPressed detects DIK_A press")
	var ev_up := InputEventKey.new()
	ev_up.keycode = KEY_A
	ev_up.physical_keycode = KEY_A
	ev_up.pressed = false
	rkApp.WindowProcedure(ev_up)
	rkApp.UpdateKeyboard()
	_check(app.IsPressed(app.DIK_A) == 0, "app.IsPressed detects DIK_A release")

	var mouse_ctrl := prototype._FallbackMouseController.new()
	app.SetMouseHandler(mouse_ctrl)
	app.SetHardwareCursor()
	app.SetCursor(app.ATTACK)
	_check(app.GetCursor() == app.ATTACK, "app.SetCursor/GetCursor")
	app.SetSoftwareCursor()
	app.HideCursor()
	_check(app.IsShowCursor() == 0, "app.HideCursor/IsShowCursor")
	app.ShowCursor()
	_check(app.IsShowCursor() == 1 and app.IsLiarCursorOn() == 0, "app.ShowCursor/IsLiarCursorOn")
	var cpos: Array = app.GetCursorPosition()
	_check(cpos.size() == 2, "app.GetCursorPosition returns [x, y]")

	# Process / FPS / timing / perf
	app.SetFPS(60)
	app.SetFrameSkip(1)
	_check(app.Process() == 1, "app.Process returns 1")
	rkApp.SetServerTime(12345)
	_check(app.GetTime() >= 0.0 and app.GetGlobalTime() >= 12345 and app.GetGlobalTimeStamp() >= 12345,
		"app.GetTime/GetGlobalTime/GetGlobalTimeStamp")
	_check(app.GetUpdateFPS() >= 0 and app.GetRenderFPS() >= 0, "app.GetUpdateFPS/GetRenderFPS")
	var rt: Array = app.GetRenderTime()
	_check(rt.size() == 2 and app.GetUpdateTime() >= 0 and app.GetLoad() >= 0,
		"app.GetRenderTime/GetUpdateTime/GetLoad")
	_check(app.GetFaceSpeed() >= 0.0 and app.GetFaceCount() >= 0 and app.GetAvailableTextureMemory() >= 0,
		"app.GetFaceSpeed/GetFaceCount/GetAvailableTextureMemory")

	# Position & math & misc
	app.SetMinFog(3000.0)
	app.SetSightRange(8000)
	app.SetCenterPosition(100.0, 200.0, 50.0)
	app.SetGlobalCenterPosition(500, 600)
	_check(app.GetRotatingDirection(10.0, 90.0) == app.DEGREE_DIRECTION_LEFT
		and app.GetRotatingDirection(90.0, 10.0) == app.DEGREE_DIRECTION_RIGHT
		and app.GetRotatingDirection(10.0, 10.5) == app.DEGREE_DIRECTION_SAME,
		"app.GetRotatingDirection matches GameUtil.cpp")
	_check(is_equal_approx(app.GetDegreeDifference(350.0, 10.0), 20.0),
		"app.GetDegreeDifference wraps across 360 deg")
	var rnd := app.GetRandom(5, 10)
	_check(rnd >= 5 and rnd <= 10, "app.GetRandom stays in inclusive range")

	# Connect data & WebPage
	app.SetConnectData("127.0.0.1", 13000)
	_check(app.GetConnectData() == ["127.0.0.1", 13000], "app.SetConnectData/GetConnectData")
	_check(app.IsWebPageMode() == 0, "app.IsWebPageMode starts 0")
	app.ShowWebPage("https://example.invalid", [10, 20, 410, 320])
	_check(app.IsWebPageMode() == 1, "app.ShowWebPage enters web page mode")
	app.MoveWebPage([20, 30, 420, 330])
	app.HideWebPage()
	_check(app.IsWebPageMode() == 0, "app.HideWebPage leaves web page mode")

	# Locale & files & text & image
	# Trigger release locale load first so saved orig_* values reflect the real loaded locale.
	var orig_loaded_name := app.GetLocaleName()
	var orig_loca_path := LocaleService.s_strLocaCfgPath
	var orig_loca_name := LocaleService.MULTI_LOCALE_NAME
	var orig_loca_code := LocaleService.MULTI_LOCALE_CODE
	var orig_loca_dir := LocaleService.MULTI_LOCALE_PATH
	var tmp_loca := "user://test_prototype_loca.cfg"
	_remove_user_file(tmp_loca)
	LocaleService.s_strLocaCfgPath = tmp_loca
	_check(not app.GetLocaleServiceName().is_empty() and not orig_loaded_name.is_empty()
		and not app.GetLocalePath().is_empty() and app.GetDefaultCodePage() > 0,
		"app locale getters return non-empty release locale")
	_check(app.SetLoca(1252, "en") == 1 and app.GetLoca() == "en", "app.SetLoca/GetLoca roundtrip")
	app.SetCHEONMA(1)
	# Quirk: Locale.cpp:195 LocaleService_IsCHEONMA returns LocaleService_IsYMIR(), not IS_CHEONMA.
	_check(LocaleService.IS_CHEONMA and app.IsCHEONMA() == (1 if LocaleService.LocaleService_IsYMIR() else 0),
		"app.SetCHEONMA/IsCHEONMA matches Locale.cpp:190-195")
	app.SetCHEONMA(0)
	LocaleService.MULTI_LOCALE_NAME = orig_loca_name
	LocaleService.MULTI_LOCALE_CODE = orig_loca_code
	LocaleService.MULTI_LOCALE_PATH = orig_loca_dir
	LocaleService.s_strLocaCfgPath = orig_loca_path
	_remove_user_file(tmp_loca)
	# LoadLocaleData against real VFS assets
	_check(app.LoadLocaleData(app.GetLocalePath()) == 1, "app.LoadLocaleData loads real VFS tables")
	_check(app.LoadLocaleAddr("user://nonexistent_addr_file.bin").is_empty(),
		"app.LoadLocaleAddr safely returns empty for missing file")

	# File/image/text APIs
	_check(app.IsExistFile("locale/common/SkillTable.txt") == 1, "app.IsExistFile finds VFS file")
	var tmp_txt := "user://test_prototype_sample.txt"
	var f := FileAccess.open(tmp_txt, FileAccess.WRITE)
	f.store_string("line0\nline1\n")
	f.close()
	_check(app.IsFileExist(tmp_txt) == 1, "app.IsFileExist checks local file")
	var flist: Array = app.GetFileList("user://test_prototype_*.txt")
	_check(flist.has("test_prototype_sample.txt"), "app.GetFileList matches wildcard")
	_remove_user_file(tmp_txt)

	var th: Variant = app.OpenTextFile("locale/common/SkillTable.txt")
	_check(app.GetTextFileLineCount(th) > 0 and not app.GetTextFileLine(th, 0).is_empty(),
		"app.OpenTextFile/GetTextFileLineCount/GetTextFileLine")
	app.CloseTextFile(th)

	var img_miss: Array = app.GetImageInfo("nonexistent_image_xyz.png")
	_check(img_miss == [0, 0, 0], "app.GetImageInfo returns [0,0,0] for missing image")

	# Remaining app functions
	app.SetControlFP()
	app.SetSpecularSpeed(0.015)
	_check(is_equal_approx(CPythonApplication.g_specularSpd, 0.015), "app.SetSpecularSpeed")
	CPythonApplication.g_iAccumulationTime = 42
	_check(app.testGetAccumulationTime() == 42, "app.testGetAccumulationTime")
	app.testResetAccumulationTime()
	_check(app.testGetAccumulationTime() == 0, "app.testResetAccumulationTime")
	app.testSetSpecularColor(0.2, 0.4, 0.6)
	_check(is_equal_approx(CPythonApplication.g_fSpecularColor.b, 0.6), "app.testSetSpecularColor")
	app.SetVisibleNotice(0)
	_check(app.IsVisibleNotice() == 0, "app.SetVisibleNotice/IsVisibleNotice")
	app.SetVisibleNotice(1)
	app.EnableTestServerFlag()
	_check(app.IsEnableTestServerFlag() == 1, "app.EnableTestServerFlag/IsEnableTestServerFlag")
	CPythonApplication.bTestServerFlag = false
	app.SetDefaultFontName("Tahoma:12")
	app.SetGuildMarkPath("10.tga")
	app.SetGuildSymbolPath("10")
	app.SetMultiFarmExeIcon(1)
	_check(app.GetInfo(app.INFO_ACTOR).length() > 0 and app.GetInfo(app.INFO_ITEM).length() > 0,
		"app.GetInfo returns actor and item stats")
	app.UpdateGame()
	app.RenderGame()
	_check(app.RunPythonFile("constInfo.py") == 1, "app.RunPythonFile resolves ported module")
	_check(app.OnLogoOpen("logo1.avi") == 1 and app.OnLogoUpdate() == 0,
		"app.OnLogoOpen/OnLogoUpdate")
	app.OnLogoRender()
	app.OnLogoClose()
	app.Sleep(0)
	app.Exit()
	_check(rkApp.m_bQuitMessage, "app.Exit sets WM_QUIT")
	rkApp.m_bQuitMessage = false
	app.Abort()
	_check(rkApp.m_bQuitMessage, "app.Abort sets WM_QUIT")

	rkApp.Clear()
	rkApp.Destroy()
	host.queue_free()


func _test_system_module() -> void:
	_check(system.splitext("a/b.c.py") == ["a/b.c", ".py"], "system.splitext handles multi-dot path")
	_check(system.splitext("foo/bar") == ["foo/bar", ""], "system.splitext handles extensionless path")
	_check(system.__IsCompiledFile__("foo.pyc") == 1 and system.__IsCompiledFile__("foo.py") == 0,
		"system.__IsCompiledFile__ distinguishes .pyc/.pyo from .py")
	_check(system.GetExceptionString("Run", "RuntimeError", "boom").find("Run - RuntimeError:boom") >= 0,
		"system.GetExceptionString formats title/type/msg")
	var pf := system.pack_file.new("locale/common/SkillTable.txt", "r")
	_check(pf.is_open and not pf.readline().is_empty() and pf.tell() > 0,
		"system.pack_file reads VFS text lines and tracks tell()")
	pf.close()
	_check(pf.closed, "system.pack_file.close marks closed")
	var lb := system.LogBoxFile.new()
	lb.write("hello")
	_check(lb.msg == "hello", "system.LogBoxFile accumulates message")
	lb.restore()


func _test_prototype_scene_boot_and_phases() -> void:
	var packed: PackedScene = load("res://scenes/prototype.tscn")
	_check(packed != null, "scenes/prototype.tscn loads as PackedScene")
	var scene_node := packed.instantiate()
	root.add_child(scene_node)
	await process_frame

	var rkApp := CPythonApplication.Instance()
	var stream: Object = prototype.mainStream
	_check(rkApp != null and rkApp.m_hWnd != null,
		"prototype.tscn boots CPythonApplication and creates _MSWindow")
	_check(stream != null and stream.get("curPhaseWindow") != null,
		"prototype.tscn starts MainStream in LogoWindow phase")

	# Step frames until LogoWindow advances through logo1.avi -> logo2.avi -> LoginWindow.
	var reached_login := false
	for _i in 10:
		await process_frame
		var cur: Variant = stream.get("curPhaseWindow")
		if cur != null and cur.get_script() != null:
			var spath: String = (cur.get_script() as Script).resource_path
			if spath.ends_with("login_window.gd"):
				reached_login = true
				break
	_check(reached_login, "prototype.tscn transitions automatically from LogoWindow -> LoginWindow")

	# Drive remaining intro phases through MainStream on the live prototype.tscn
	stream.call("SetSelectEmpirePhase")
	await process_frame
	var cur_empire: Variant = stream.get("curPhaseWindow")
	_check(cur_empire != null and (cur_empire.get_script() as Script).resource_path.ends_with("select_empire_window.gd"),
		"prototype.tscn transitions to SelectEmpireWindow")

	stream.call("SetSelectCharacterPhase")
	await process_frame
	var cur_select: Variant = stream.get("curPhaseWindow")
	_check(cur_select != null and (cur_select.get_script() as Script).resource_path.ends_with("select_character_window.gd"),
		"prototype.tscn transitions to SelectCharacterWindow")

	stream.call("SetCreateCharacterPhase")
	await process_frame
	var cur_create: Variant = stream.get("curPhaseWindow")
	_check(cur_create != null and (cur_create.get_script() as Script).resource_path.ends_with("create_character_window.gd"),
		"prototype.tscn transitions to CreateCharacterWindow")

	stream.call("SetLoadingPhase")
	await process_frame
	var cur_loading: Variant = stream.get("curPhaseWindow")
	_check(cur_loading != null and (cur_loading.get_script() as Script).resource_path.ends_with("loading_window.gd"),
		"prototype.tscn transitions to LoadingWindow")

	# Tear down prototype.tscn cleanly without quitting the test runner
	root.remove_child(scene_node)
	scene_node.free()
	_check(CPythonApplication.Instance() == null and prototype.mainStream == null,
		"prototype.tscn teardown destroys CPythonApplication and MainStream cleanly")



func _test_main_scene_cutover() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	_check(packed != null, "scenes/main.tscn loads as PackedScene")
	var scene_node := packed.instantiate()
	root.add_child(scene_node)
	await process_frame

	var rkApp := CPythonApplication.Instance()
	var stream: Object = prototype.mainStream
	_check(rkApp != null and rkApp.m_hWnd != null,
		"main.tscn boots CPythonApplication and creates _MSWindow")
	_check(scene_node.get_node_or_null("World3D/MapOutdoor") != null
		and scene_node.get_node_or_null("World3D/Metin2Camera") != null
		and CPythonCharacterManager.Instance().GetSceneRoot() != null,
		"main.tscn mounts World3D (MapOutdoor, Metin2Camera) and binds CPythonCharacterManager SceneRoot")
	_check(CPythonBackground.Instance()._map_outdoor != null
		and CEffectManager.Instance()._effect_node != null,
		"main.tscn attaches 3D nodes to CPythonBackground and CEffectManager")
	_check(stream != null and stream.get("curPhaseWindow") != null,
		"main.tscn starts ported MainStream in LogoWindow phase")
	root.remove_child(scene_node)
	scene_node.free()
	_check(CPythonApplication.Instance() == null and prototype.mainStream == null
		and CPythonBackground.Instance()._map_outdoor == null,
		"main.tscn teardown destroys app and detaches 3D nodes cleanly")

func _test_prototype_run_app_loop() -> void:
	var host := Node.new()
	root.add_child(host)
	var rkApp := CPythonApplication.new()
	rkApp.Initialize(host)

	var loop_done := [false]
	var runner := func() -> void:
		await prototype.RunApp()
		loop_done[0] = true
	runner.call()

	# Let 2 frames tick inside app.Loop(), then exit
	await process_frame
	await process_frame
	_check(prototype.mainStream != null and not bool(loop_done[0]),
		"prototype.RunApp() runs app.Loop() coroutine while active")
	app.Exit()
	await process_frame
	await process_frame
	_check(bool(loop_done[0]) and prototype.mainStream == null,
		"app.Exit() terminates app.Loop() and prototype.RunApp() calls ShutdownApp()")

	rkApp.Destroy()
	host.queue_free()
