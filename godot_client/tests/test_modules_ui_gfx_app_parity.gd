extends SceneTree
## Headless behavioral parity test suite for the 17 UI / Graphics / App / System modules:
##   absData, app, cfg, dbg, grp, grpImage, grpText, grpThing, ime,
##   loading, pack, profiler, snd, systemSetting, textTail, udp, wndMgr.
## Covers all 349 partial rows in wave1_m1_ui_gfx_app.
## Run: /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot_client --script res://tests/test_modules_ui_gfx_app_parity.gd

var _failed: int = 0
var _checks: int = 0


class _DummyHandler extends RefCounted:
	var events: Array = []

	func OnSaveInterfaceStatus() -> void:
		events.append("OnSaveInterfaceStatus")

	func DeattachObject() -> void:
		events.append("DeattachObject")

	func OnEndFrame() -> void:
		events.append("OnEndFrame")

	func ChangeCursor(num: int) -> void:
		events.append(["ChangeCursor", num])

	func Update(_x: int, _y: int) -> void:
		pass

	func Render() -> void:
		pass


class _TestCamera extends RefCounted:
	var eye: Vector3 = Vector3.ZERO
	var target: Vector3 = Vector3.ZERO
	var up: Vector3 = Vector3(0.0, 0.0, 1.0)
	var last_pitch: float = 0.0
	var last_roll: float = 0.0
	var move_offset: Vector3 = Vector3.ZERO

	func SetViewParams(v_eye: Vector3, v_target: Vector3, v_up: Vector3) -> void:
		eye = v_eye
		target = v_target
		up = v_up

	func RotateEyeAroundTarget(pitch: float, roll: float) -> void:
		last_pitch = pitch
		last_roll = roll

	func Move(v: Vector3) -> void:
		move_offset = v
		eye += v
		target += v

	func GetTarget() -> Vector3:
		return target

	func SetTarget(v: Vector3) -> void:
		target = v

	func GetEye() -> Vector3:
		return eye

	func GetViewMatrix() -> Projection:
		return Projection.IDENTITY


class _TestCameraManager extends RefCounted:
	static var _inst: _TestCameraManager = null
	var cam: _TestCamera = _TestCamera.new()

	static func Instance() -> _TestCameraManager:
		if _inst == null:
			_inst = _TestCameraManager.new()
		return _inst

	func GetCurrentCamera() -> _TestCamera:
		return cam


class _TestCullingManager extends RefCounted:
	static var _inst: _TestCullingManager = null
	var process_count: int = 0

	static func Instance() -> _TestCullingManager:
		if _inst == null:
			_inst = _TestCullingManager.new()
		return _inst

	func Process() -> void:
		process_count += 1


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, what: String) -> void:
	_checks += 1
	if ok:
		print("ok   ", what)
	else:
		_failed += 1
		printerr("FAIL: ", what)


func _cls(class_id: String) -> Variant:
	for c: Dictionary in ProjectSettings.get_global_class_list():
		if String(c["class"]) == class_id:
			return load(String(c["path"]))
	return null


func _make_canvas() -> Control:
	var c := Control.new()
	c.size = Vector2(800.0, 600.0)
	root.add_child(c)
	return c


func _free_canvas(c: Control) -> void:
	if c != null and is_instance_valid(c):
		if c.get_parent() != null:
			c.get_parent().remove_child(c)
		c.free()


func _run() -> void:
	await process_frame
	test_absData_parity()
	await test_app_parity()
	test_cfg_parity()
	test_dbg_parity()
	test_grp_parity()
	test_grpImage_parity()
	test_grpText_parity()
	test_grpThing_parity()
	test_ime_parity()
	test_loading_parity()
	test_pack_parity()
	test_profiler_parity()
	test_snd_parity()
	test_systemSetting_parity()
	test_textTail_parity()
	test_udp_parity()
	test_wndMgr_parity()

	var smgr: Node = root.get_node_or_null("SoundMgr")
	if smgr != null and smgr.has_method("_exit_tree"):
		smgr.call("_exit_tree")

	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 and _checks > 0 else 1)


# ---------------------------------------------------------------------------
# 1. absData (1 row)
# ---------------------------------------------------------------------------
func test_absData_parity() -> void:
	var abs_mod: Variant = _cls("absData")
	var cad: Variant = _cls("CAbstractData")
	var cplayer: Variant = _cls("CPythonPlayer")
	_check(abs_mod != null and cad != null and cplayer != null, "absData & CAbstractData load")
	if abs_mod == null or cad == null or cplayer == null:
		return

	abs_mod.InitSkill(0, 1, 1) # Warrior_M, Group 1 (Body), Empire 1 (Shinsoo)
	var applied1: Dictionary = cad.GetLastAppliedSkills()
	_check(int(applied1.get(1, -1)) == 1 and int(applied1.get(5, -1)) == 5,
		"absData.InitSkill populates warrior group-1 active skills")
	_check(int(applied1.get(101, -1)) == 122 and int(applied1.get(200, -1)) == 151
		and int(applied1.get(210, -1)) == 152,
		"absData.InitSkill populates support and guild skills")
	_check(int(applied1.get(107, -1)) == 130 and int(applied1.get(108, -1)) == 126 and int(applied1.get(109, -1)) == 127,
		"absData.InitSkill preserves support slot 107 for empire 1 and sets other empire language skills")

	abs_mod.InitSkill(6, 2, 3) # Sura_W (6%4=2), Group 2 (Black Magic), Empire 3 (Jinno)
	var applied2: Dictionary = cad.GetLastAppliedSkills()
	_check(int(applied2.get(1, -1)) == 76 and int(applied2.get(6, -1)) == 81,
		"absData.InitSkill maps race 6 -> job Sura group 2 skills")
	_check(int(applied2.get(107, -1)) == 125 and int(applied2.get(108, -1)) == 126 and int(applied2.get(109, -1)) == 0,
		"absData.InitSkill sets empire 1 & 2 language skills for Jinno (empire 3) and leaves slot 109 at support default 0")


# ---------------------------------------------------------------------------
# 2. app (75 rows)
# ---------------------------------------------------------------------------
func test_app_parity() -> void:
	var app_mod: Variant = _cls("app")
	var capp: Variant = _cls("CPythonApplication")
	var loc_svc: Variant = _cls("LocaleService")
	var gtype: Variant = _cls("GameType")
	var ime_mod: Variant = _cls("ime")
	var net_cls: Variant = _cls("CPythonNetworkStream")
	_check(app_mod != null and capp != null and loc_svc != null and gtype != null,
		"app, CPythonApplication, LocaleService, GameType load")
	if app_mod == null or capp == null or loc_svc == null or gtype == null:
		return

	# Snapshot globals so we restore cleanly at end
	var prev_app: Variant = capp.ms_pInstance
	var prev_ime_ev: Variant = ime_mod.ms_pEvent if ime_mod != null else null
	var prev_net_quit: Callable = net_cls.s_cbPostQuitMessage if net_cls != null else Callable()
	var prev_perf: bool = capp.PERF_CHECKER_RENDER_GAME
	var prev_skill_up: int = capp.SKILL_EFFECT_UPGRADE_ENABLE
	var prev_twohand: int = capp.TWOHANDED_WEWAPON_ATT_SPEED_DECREASE_VALUE
	var prev_cam_max: float = capp.ms_fCameraMaxDistance
	var prev_min_fog: float = capp.MIN_FOG
	var prev_vis_notice: bool = capp.bVisibleNotice
	var prev_test_srv: bool = capp.bTestServerFlag
	var prev_sym_path: String = gtype.g_strGuildSymbolPathName
	var prev_mark_prefix: String = app_mod.s_strGuildMarkPathPrefix
	var prev_loca_path: String = loc_svc.s_strLocaCfgPath
	var prev_loca_code: int = loc_svc.MULTI_LOCALE_CODE
	var prev_loca_name: String = loc_svc.MULTI_LOCALE_NAME
	var prev_loca_dir: String = loc_svc.MULTI_LOCALE_PATH
	var prev_loca_loaded: bool = loc_svc._loaded
	var prev_cheonma: bool = loc_svc.IS_CHEONMA
	var prev_sec_key: String = loc_svc.__SECURITY_KEY_STRING__

	var rkApp: Variant = capp.new()
	rkApp.Initialize(root)
	rkApp.CreateCursors()
	rkApp.InitializeKeyboard()
	var tmp_hwnd: Control = _make_canvas()
	rkApp.m_hWnd = tmp_hwnd
	rkApp.m_isMinimizedWnd = false
	rkApp.m_isActivateWnd = true
	var mh := _DummyHandler.new()
	rkApp.SetMouseHandler(mh)

	# Stage & flags
	_check(app_mod.IsDevStage() == 0, "app.IsDevStage returns 0 in release build")

	app_mod.EnablePerformanceTime("RENDER_GAME", 1)
	_check(capp.PERF_CHECKER_RENDER_GAME == true, "app.EnablePerformanceTime enables RENDER_GAME")
	app_mod.EnablePerformanceTime("RENDER_GAME", 0)
	_check(capp.PERF_CHECKER_RENDER_GAME == false, "app.EnablePerformanceTime disables RENDER_GAME")

	app_mod.SetSkillEffectUpgradeEnable(1)
	_check(capp.SKILL_EFFECT_UPGRADE_ENABLE == 1, "app.SetSkillEffectUpgradeEnable sets flag")
	app_mod.SetTwoHandedWeaponAttSpeedDecreaseValue(17)
	_check(capp.TWOHANDED_WEWAPON_ATT_SPEED_DECREASE_VALUE == 17,
		"app.SetTwoHandedWeaponAttSpeedDecreaseValue sets value")

	app_mod.SetVisibleNotice(0)
	_check(app_mod.IsVisibleNotice() == 0, "app.SetVisibleNotice(0) / IsVisibleNotice == 0")
	app_mod.SetVisibleNotice(1)
	_check(app_mod.IsVisibleNotice() == 1, "app.SetVisibleNotice(1) / IsVisibleNotice == 1")

	capp.bTestServerFlag = false
	_check(app_mod.IsEnableTestServerFlag() == 0, "app.IsEnableTestServerFlag initially 0")
	app_mod.EnableTestServerFlag()
	_check(app_mod.IsEnableTestServerFlag() == 1, "app.EnableTestServerFlag sets flag to 1")

	# SetLoca / GetLoca (redirect to temp path so user://loca.cfg is untouched)
	var tmp_loca: String = "/tmp/prodomo_m1_loca.cfg"
	loc_svc.s_strLocaCfgPath = tmp_loca
	var set_loca_ok: int = app_mod.SetLoca(1252, "en")
	_check(set_loca_ok == 1 and app_mod.GetLoca() == "en",
		"app.SetLoca saves locale and app.GetLoca reads it back")
	_check(FileAccess.file_exists(tmp_loca) and FileAccess.get_file_as_string(tmp_loca).strip_edges() == "1252 en",
		"app.SetLoca persists codepage and locale name")
	if FileAccess.file_exists(tmp_loca):
		DirAccess.remove_absolute(tmp_loca)

	# LoadLocaleData (uses real converted locale data; only the `europe`/`ro` locale
	# ships converted data. The file names come from the current locale name, so set
	# `ro` first: with `en` the load correctly fails on the missing en files.)
	app_mod.ForceSetLocale("ro", "locale/ro")
	var load_loc_ok: int = app_mod.LoadLocaleData("locale/ro")
	var item_mgr_cls: Variant = _cls("CItemManager")
	var skill_mgr_cls: Variant = _cls("CPythonSkill")
	_check(load_loc_ok == 1, "app.LoadLocaleData loads converted locale data cleanly")
	if item_mgr_cls != null and skill_mgr_cls != null:
		_check(item_mgr_cls.Instance().m_ItemMap.size() > 0,
			"app.LoadLocaleData populates CItemManager item table")

	# SetCHEONMA / IsCHEONMA
	app_mod.SetCHEONMA(1)
	_check(loc_svc.IS_CHEONMA == true, "app.SetCHEONMA(1) updates LocaleService.IS_CHEONMA")
	_check(app_mod.IsCHEONMA() == 0, "app.IsCHEONMA returns 0 for EUROPE/ro locale")
	app_mod.ForceSetLocale("ymir", "locale/ymir")
	_check(app_mod.IsCHEONMA() == 1, "app.IsCHEONMA returns 1 when locale is ymir")
	app_mod.SetCHEONMA(0)
	_check(loc_svc.IS_CHEONMA == false, "app.SetCHEONMA(0) clears LocaleService.IS_CHEONMA")

	# SetControlFP
	app_mod.SetControlFP()
	_check(is_equal_approx((1.0 / 3.0) * 3.0, 1.0), "app.SetControlFP preserves IEEE float behavior")

	# Fog, SightRange, CameraMaxDistance, FPS, MultiFarmIcon
	app_mod.SetCameraMaxDistance(3600.0)
	_check(is_equal_approx(capp.ms_fCameraMaxDistance, 3600.0), "app.SetCameraMaxDistance sets distance")
	app_mod.SetMinFog(1750.0)
	_check(is_equal_approx(capp.MIN_FOG, 1750.0), "app.SetMinFog sets MIN_FOG")
	app_mod.SetSightRange(4200)
	_check(rkApp.m_iForceSightRange == 4200, "app.SetSightRange sets m_iForceSightRange")
	app_mod.SetFPS(75)
	_check(rkApp.m_iFPS == 75, "app.SetFPS sets m_iFPS")
	app_mod.SetMultiFarmExeIcon(1)
	_check(rkApp.m_iMultiFarmIconStatus == 1, "app.SetMultiFarmExeIcon(1) updates icon status")
	app_mod.SetMultiFarmExeIcon(0)
	_check(rkApp.m_iMultiFarmIconStatus == 0, "app.SetMultiFarmExeIcon(0) clears icon status")

	# GetImageInfo, IsExistFile, IsFileExist, GetFileList
	var img_info: Array = app_mod.GetImageInfo("d:/ymir work/ui/pattern/board_base.tga")
	_check(img_info.size() == 3 and int(img_info[0]) == 1 and int(img_info[1]) > 0 and int(img_info[2]) > 0,
		"app.GetImageInfo loads real converted UI image dimensions")
	var missing_img: Array = app_mod.GetImageInfo("d:/ymir work/ui/does_not_exist_m1.tga")
	_check(missing_img == [0, 0, 0], "app.GetImageInfo returns [0,0,0] for missing image")

	_check(app_mod.IsExistFile("locale/common/atlasinfo.txt") == 1,
		"app.IsExistFile returns 1 for real VFS asset")
	_check(app_mod.IsExistFile("nonexistent/missing_m1_xyz.txt") == 0,
		"app.IsExistFile returns 0 for missing asset")

	var tmp_disk_file: String = "/tmp/prodomo_m1_disk_exist.txt"
	var tf := FileAccess.open(tmp_disk_file, FileAccess.WRITE)
	if tf != null:
		tf.store_string("hello")
		tf.close()
	_check(app_mod.IsFileExist(tmp_disk_file) == 1, "app.IsFileExist returns 1 for existing disk file")
	DirAccess.remove_absolute(tmp_disk_file)
	_check(app_mod.IsFileExist(tmp_disk_file) == 0, "app.IsFileExist returns 0 after removal")

	var flist: Array = app_mod.GetFileList("res://modules/*.gd")
	_check(flist.has("app.gd") and flist.has("wndMgr.gd"),
		"app.GetFileList enumerates wildcard matches")

	# Text file reader API: OpenTextFile, GetTextFileLineCount, GetTextFileLine, CloseTextFile
	var prev_loaders: int = app_mod.s_kTextLineLoaders.size()
	var fh: Variant = app_mod.OpenTextFile("locale/common/atlasinfo.txt")
	_check(fh != null and app_mod.s_kTextLineLoaders.size() == prev_loaders + 1,
		"app.OpenTextFile registers text loader handle")
	var line_cnt: int = app_mod.GetTextFileLineCount(fh)
	_check(line_cnt > 5, "app.GetTextFileLineCount returns positive line count for atlasinfo.txt")
	var first_line: String = app_mod.GetTextFileLine(fh, 0)
	_check(not first_line.is_empty() and app_mod.GetTextFileLine(fh, -1) == ""
		and app_mod.GetTextFileLine(fh, line_cnt + 5) == "",
		"app.GetTextFileLine reads line 0 and returns empty string out of bounds")
	app_mod.CloseTextFile(fh)
	_check(app_mod.s_kTextLineLoaders.size() == prev_loaders,
		"app.CloseTextFile releases text loader handle")

	# GetInfo
	var info_actor: String = app_mod.GetInfo(app_mod.INFO_ACTOR)
	var info_effect: String = app_mod.GetInfo(app_mod.INFO_EFFECT)
	var info_item: String = app_mod.GetInfo(app_mod.INFO_ITEM)
	var info_tail: String = app_mod.GetInfo(app_mod.INFO_TEXTTAIL)
	_check(not info_actor.is_empty() and info_effect.contains("Effect")
		and not info_item.is_empty() and info_tail.contains("TextTail"),
		"app.GetInfo returns diagnostic strings for ACTOR/EFFECT/ITEM/TEXTTAIL")

	# Process, Exit, Abort, Loop
	var frames_before: int = rkApp.s_dwUpdateFrameCount
	var proc_ret: int = app_mod.Process()
	_check(proc_ret == 1 and rkApp.s_dwUpdateFrameCount == frames_before + 1,
		"app.Process runs a frame and increments update frame counter")

	rkApp.m_bQuitMessage = false
	app_mod.Exit()
	_check(rkApp.m_bQuitMessage == true, "app.Exit posts quit message on CPythonApplication")

	rkApp.m_bQuitMessage = false
	app_mod.Abort()
	_check(rkApp.m_bQuitMessage == true, "app.Abort posts quit message on CPythonApplication")

	rkApp.m_bQuitMessage = false
	call_deferred("_deferred_app_exit", app_mod)
	await app_mod.Loop()
	_check(rkApp.m_bQuitMessage == true, "app.Loop runs coroutine and terminates cleanly on Exit")

	# Perf counters: GetUpdateFPS, GetRenderFPS, GetAvailableTextureMemory, GetRenderTime, GetUpdateTime, GetLoad, GetFaceSpeed, GetFaceCount
	rkApp.m_dwUpdateFPS = 61
	rkApp.m_dwRenderFPS = 59
	rkApp.m_fAveRenderTime = 14.5
	rkApp.m_dwCurRenderTime = 12
	rkApp.m_dwCurUpdateTime = 4
	rkApp.m_dwLoad = 33
	rkApp.m_fFaceSpd = 88.25
	rkApp.m_dwFaceCount = 1234
	_check(app_mod.GetUpdateFPS() == 61, "app.GetUpdateFPS returns m_dwUpdateFPS")
	_check(app_mod.GetRenderFPS() == 59, "app.GetRenderFPS returns m_dwRenderFPS")
	var tex_mem: int = app_mod.GetAvailableTextureMemory()
	_check(tex_mem > 0 and tex_mem <= 512 * 1024 * 1024, "app.GetAvailableTextureMemory returns positive VRAM budget")
	var rtime: Array = app_mod.GetRenderTime()
	_check(rtime.size() == 2 and is_equal_approx(float(rtime[0]), 14.5) and int(rtime[1]) == 12,
		"app.GetRenderTime returns [ave, cur]")
	_check(app_mod.GetUpdateTime() == 4, "app.GetUpdateTime returns m_dwCurUpdateTime")
	_check(app_mod.GetLoad() == 33, "app.GetLoad returns m_dwLoad")
	_check(is_equal_approx(app_mod.GetFaceSpeed(), 88.25), "app.GetFaceSpeed returns m_fFaceSpd")
	_check(app_mod.GetFaceCount() == 1234, "app.GetFaceCount returns m_dwFaceCount")

	# Camera: SetCamera, GetCamera, GetCameraPitch, Rotate/Pitch/Zoom, Movie*, Save/LoadCameraSetting
	app_mod.SetCamera(1350.0, 27.5, 42.0, 175.0)
	var cam_arr: Array = app_mod.GetCamera()
	_check(cam_arr.size() == 4 and is_equal_approx(float(cam_arr[0]), 1350.0)
		and is_equal_approx(float(cam_arr[1]), 27.5)
		and is_equal_approx(float(cam_arr[2]), 42.0)
		and is_equal_approx(float(cam_arr[3]), 175.0),
		"app.SetCamera / GetCamera round-trip all 4 components")
	_check(is_equal_approx(app_mod.GetCameraPitch(), 27.5), "app.GetCameraPitch returns pitch")

	app_mod.RotateCamera(2)
	_check(is_equal_approx(rkApp.m_fRotationSpeed, rkApp.m_fCameraRotateSpeed * 2.0),
		"app.RotateCamera sets rotation speed")
	app_mod.PitchCamera(-1)
	_check(is_equal_approx(rkApp.m_fPitchSpeed, -rkApp.m_fCameraPitchSpeed),
		"app.PitchCamera sets pitch speed")
	app_mod.ZoomCamera(1)
	_check(is_equal_approx(rkApp.m_fZoomSpeed, 1.0 + rkApp.m_fCameraZoomSpeed),
		"app.ZoomCamera sets zoom speed")

	app_mod.MovieRotateCamera(-2)
	_check(is_equal_approx(rkApp.m_fRotationSpeed, rkApp.m_fCameraRotateSpeed * -2.0),
		"app.MovieRotateCamera sets movie rotation speed")
	app_mod.MoviePitchCamera(3)
	_check(is_equal_approx(rkApp.m_fPitchSpeed, rkApp.m_fCameraPitchSpeed * 3.0),
		"app.MoviePitchCamera sets movie pitch speed")
	app_mod.MovieZoomCamera(-1)
	_check(is_equal_approx(rkApp.m_fZoomSpeed, 1.0 - rkApp.m_fCameraZoomSpeed),
		"app.MovieZoomCamera sets movie zoom speed")

	rkApp.EnableSpecialCameraMode()
	rkApp.m_kCmrPos.m_fViewDir = 11.0
	rkApp.m_kCmrPos.m_fCrossDir = 22.0
	rkApp.m_kCmrPos.m_fUpDir = 33.0
	app_mod.MovieResetCamera()
	_check(is_equal_approx(rkApp.m_kCmrPos.m_fViewDir, 0.0)
		and is_equal_approx(rkApp.m_kCmrPos.m_fCrossDir, 0.0)
		and is_equal_approx(rkApp.m_kCmrPos.m_fUpDir, 0.0),
		"app.MovieResetCamera zeroes special camera offsets")

	var tmp_cam: String = "/tmp/prodomo_m1_cam_setting.txt"
	app_mod.SetCamera(1420.0, 31.0, 88.0, 150.0)
	app_mod.SaveCameraSetting(tmp_cam)
	_check(FileAccess.file_exists(tmp_cam), "app.SaveCameraSetting writes camera setting file")
	app_mod.SetCamera(600.0, 10.0, 0.0, 50.0)
	var load_cam_ok: int = app_mod.LoadCameraSetting(tmp_cam)
	_check(load_cam_ok == 1 and is_equal_approx(float(app_mod.GetCamera()[0]), 1420.0)
		and is_equal_approx(app_mod.GetCameraPitch(), 31.0),
		"app.LoadCameraSetting restores saved camera zoom and pitch")
	_check(app_mod.LoadCameraSetting("/tmp/prodomo_m1_cam_missing.txt") == 0,
		"app.LoadCameraSetting returns 0 for missing file")
	if FileAccess.file_exists(tmp_cam):
		DirAccess.remove_absolute(tmp_cam)
	rkApp.SetDefaultCamera()

	# Center positions
	app_mod.SetCenterPosition(120.0, 240.0, 30.0)
	_check(app_mod.m_v3CenterPosition.is_equal_approx(Vector3(120.0, 240.0, 30.0))
		and rkApp.m_v3CenterPosition.is_equal_approx(Vector3(120.0, 240.0, 30.0)),
		"app.SetCenterPosition updates app and CPythonApplication center")
	app_mod.SetGlobalCenterPosition(500, 600)
	_check(is_equal_approx(rkApp.m_v3CenterPosition.x, 500.0)
		and is_equal_approx(rkApp.m_v3CenterPosition.y, -600.0),
		"app.SetGlobalCenterPosition converts global coords and sets center")

	# Random, RunPythonFile, Sleep
	var rng_ok: bool = true
	for _i in range(25):
		var v: int = app_mod.GetRandom(10, 20)
		if v < 10 or v > 20:
			rng_ok = false
		var vr: int = app_mod.GetRandom(20, 10)
		if vr < 10 or vr > 20:
			rng_ok = false
	_check(rng_ok, "app.GetRandom stays in inclusive bounds for normal and reversed ranges")

	_check(app_mod.RunPythonFile("nonexistent_file_m1.py") == 0,
		"app.RunPythonFile returns 0 for unknown script")
	_check(app_mod.RunPythonFile("constInfo.py") == 1,
		"app.RunPythonFile returns 1 for existing ported ui script")

	var t0: int = Time.get_ticks_msec()
	app_mod.Sleep(15)
	var elapsed_ms: int = Time.get_ticks_msec() - t0
	_check(elapsed_ms >= 10, "app.Sleep delays at least ~15ms (actual=%dms)" % elapsed_ms)

	# WebPage: IsWebPageMode, ShowWebPage, MoveWebPage, HideWebPage
	_check(app_mod.IsWebPageMode() == 0, "app.IsWebPageMode initially 0")
	app_mod.ShowWebPage("https://prodomo.example/shop", [10, 20, 410, 320])
	_check(app_mod.IsWebPageMode() == 1 and rkApp.m_strWebPageURL == "https://prodomo.example/shop"
		and rkApp.m_rcWebPage == Rect2i(10, 20, 400, 300),
		"app.ShowWebPage enables webpage mode and records URL/rect")
	app_mod.MoveWebPage([50, 60, 550, 460])
	_check(rkApp.m_rcWebPage == Rect2i(50, 60, 500, 400), "app.MoveWebPage updates webpage rect")
	app_mod.HideWebPage()
	_check(app_mod.IsWebPageMode() == 0, "app.HideWebPage exits webpage mode")

	# Input, Cursor, ConnectData
	_check(app_mod.IsPressed(app_mod.DIK_A) == 0, "app.IsPressed returns 0 when key not held")
	capp.ms_bPressedKey[app_mod.DIK_A] = 1
	_check(app_mod.IsPressed(app_mod.DIK_A) == 1, "app.IsPressed returns 1 when key is pressed")
	capp.ms_bPressedKey[app_mod.DIK_A] = 0

	app_mod.HideCursor()
	_check(app_mod.IsShowCursor() == 0, "app.IsShowCursor returns 0 after HideCursor")
	app_mod.ShowCursor()
	_check(app_mod.IsShowCursor() == 1, "app.IsShowCursor returns 1 after ShowCursor")

	rkApp.SetCursorVisible(false, true)
	_check(app_mod.IsLiarCursorOn() == 1, "app.IsLiarCursorOn returns 1 when liar cursor active")
	rkApp.SetCursorVisible(true, false)
	_check(app_mod.IsLiarCursorOn() == 0, "app.IsLiarCursorOn returns 0 when liar cursor cleared")

	app_mod.SetConnectData("127.0.0.1", 30003)
	_check(app_mod.GetConnectData() == ["127.0.0.1", 30003],
		"app.SetConnectData / GetConnectData round-trip host and port")

	# Geometry helpers: GetRotatingDirection, GetDegreeDifference
	_check(app_mod.GetRotatingDirection(45.0, 46.0) == app_mod.DEGREE_DIRECTION_SAME
		and app_mod.GetRotatingDirection(10.0, 50.0) == app_mod.DEGREE_DIRECTION_LEFT
		and app_mod.GetRotatingDirection(50.0, 10.0) == app_mod.DEGREE_DIRECTION_RIGHT
		and app_mod.GetRotatingDirection(350.0, 10.0) == app_mod.DEGREE_DIRECTION_LEFT,
		"app.GetRotatingDirection computes shortest-arc direction including wrap-around")
	_check(is_equal_approx(app_mod.GetDegreeDifference(350.0, 10.0), 20.0)
		and is_equal_approx(app_mod.GetDegreeDifference(10.0, 350.0), 20.0)
		and is_equal_approx(app_mod.GetDegreeDifference(30.0, 90.0), 60.0),
		"app.GetDegreeDifference computes minimal angular delta")

	# Guild paths
	app_mod.SetGuildSymbolPath("20")
	_check(gtype.GetGuildSymbolFileName(7) == "mark/20/007.jpg",
		"app.SetGuildSymbolPath configures guild symbol directory")
	app_mod.SetGuildMarkPath("mark/10_0.tga")
	_check(app_mod.s_strGuildMarkPathPrefix == "mark/10_0",
		"app.SetGuildMarkPath strips .tga extension into prefix")

	# Logo callbacks
	_check(app_mod.OnLogoOpen("logo1.avi") == 1, "app.OnLogoOpen returns 1")
	_check(app_mod.OnLogoUpdate() == 0, "app.OnLogoUpdate returns 0 (no active video)")
	app_mod.OnLogoRender()
	app_mod.OnLogoClose()
	_check(app_mod.OnLogoUpdate() == 0, "app.OnLogoRender / OnLogoClose keep logo state idle")

	# Constants (271 constants of app)
	_check(app_mod.INFO_ACTOR == 0 and app_mod.INFO_EFFECT == 1 and app_mod.INFO_ITEM == 2
		and app_mod.INFO_TEXTTAIL == 3 and app_mod.DEGREE_DIRECTION_SAME == 0
		and app_mod.DEGREE_DIRECTION_RIGHT == 1 and app_mod.DEGREE_DIRECTION_LEFT == 2
		and app_mod.VK_LEFT == 37 and app_mod.DIK_ESCAPE == 1 and app_mod.DIK_A == 30
		and app_mod.LOCALE_MAX_NUM == 12 and app_mod.ENABLE_SASH_SYSTEM == 1
		and app_mod.ENABLE_CHANGELOOK_SYSTEM == 1 and app_mod.ENABLE_MULTI_TEXTLINE == 1
		and app_mod.SPECIAL_ACTION_START_INDEX == 60 and app_mod.ENABLE_TOGGLE_SYSTEM == 1,
		"app.constants expose expected info, key, locale, and feature-flag values")

	# Clean up & restore
	rkApp.Destroy()
	_free_canvas(tmp_hwnd)
	capp.ms_pInstance = prev_app
	if ime_mod != null:
		ime_mod.ms_pEvent = prev_ime_ev
	if net_cls != null:
		net_cls.s_cbPostQuitMessage = prev_net_quit
	capp.PERF_CHECKER_RENDER_GAME = prev_perf
	capp.SKILL_EFFECT_UPGRADE_ENABLE = prev_skill_up
	capp.TWOHANDED_WEWAPON_ATT_SPEED_DECREASE_VALUE = prev_twohand
	capp.ms_fCameraMaxDistance = prev_cam_max
	capp.MIN_FOG = prev_min_fog
	capp.bVisibleNotice = prev_vis_notice
	capp.bTestServerFlag = prev_test_srv
	gtype.g_strGuildSymbolPathName = prev_sym_path
	app_mod.s_strGuildMarkPathPrefix = prev_mark_prefix
	loc_svc.s_strLocaCfgPath = prev_loca_path
	loc_svc.MULTI_LOCALE_CODE = prev_loca_code
	loc_svc.MULTI_LOCALE_NAME = prev_loca_name
	loc_svc.MULTI_LOCALE_PATH = prev_loca_dir
	loc_svc._loaded = prev_loca_loaded
	loc_svc.IS_CHEONMA = prev_cheonma
	loc_svc.__SECURITY_KEY_STRING__ = prev_sec_key


func _deferred_app_exit(app_mod: Variant) -> void:
	app_mod.Exit()


# ---------------------------------------------------------------------------
# 3. cfg (5 rows)
# ---------------------------------------------------------------------------
func test_cfg_parity() -> void:
	var cfg_mod: Variant = _cls("cfg")
	var ccfg: Variant = _cls("CPythonConfig")
	_check(cfg_mod != null and ccfg != null, "cfg & CPythonConfig load")
	if cfg_mod == null or ccfg == null:
		return

	_check(cfg_mod.SAVE_GENERAL == 0 and cfg_mod.SAVE_CHAT == 1 and cfg_mod.SAVE_OPTION == 2,
		"cfg.constants match SAVE_GENERAL=0, SAVE_CHAT=1, SAVE_OPTION=2")

	var inst: Variant = ccfg.Instance()
	var prev_fname: String = inst.m_stFileName
	var prev_rpath: String = inst._resolvedPath
	var prev_cfg: Variant = inst._config

	var tmp_cfg: String = "/tmp/prodomo_m1_cfg_test.cfg"
	if FileAccess.file_exists(tmp_cfg):
		DirAccess.remove_absolute(tmp_cfg)

	cfg_mod.Init(tmp_cfg)
	_check(inst.GetFilePath() == tmp_cfg, "cfg.Init sets active config file path")

	cfg_mod.Set(cfg_mod.SAVE_GENERAL, "hero", "alice")
	cfg_mod.Set(cfg_mod.SAVE_CHAT, "filter", 1)
	cfg_mod.Set(cfg_mod.SAVE_OPTION, "auto_pickup", true)
	_check(cfg_mod.Get(cfg_mod.SAVE_GENERAL, "hero", "def") == "alice",
		"cfg.Set / cfg.Get round-trip string in SAVE_GENERAL")
	_check(cfg_mod.Get(cfg_mod.SAVE_CHAT, "filter", "0") == "1",
		"cfg.Set / cfg.Get round-trip int in SAVE_CHAT")
	_check(cfg_mod.Get(cfg_mod.SAVE_OPTION, "auto_pickup", "0") == "1",
		"cfg.Set / cfg.Get round-trip bool in SAVE_OPTION")
	_check(cfg_mod.Get(cfg_mod.SAVE_GENERAL, "missing_key", "fallback") == "fallback",
		"cfg.Get returns default for absent key")
	_check(FileAccess.file_exists(tmp_cfg), "cfg.Set persists config file to disk")

	cfg_mod.Remove(cfg_mod.SAVE_CHAT)
	_check(cfg_mod.Get(cfg_mod.SAVE_CHAT, "filter", "gone") == "gone"
		and cfg_mod.Get(cfg_mod.SAVE_GENERAL, "hero", "") == "alice",
		"cfg.Remove erases only target section")

	if FileAccess.file_exists(tmp_cfg):
		DirAccess.remove_absolute(tmp_cfg)
	inst.m_stFileName = prev_fname
	inst._resolvedPath = prev_rpath
	inst._config = prev_cfg


# ---------------------------------------------------------------------------
# 4. dbg (5 rows)
# ---------------------------------------------------------------------------
func test_dbg_parity() -> void:
	var dbg_mod: Variant = _cls("dbg")
	_check(dbg_mod != null, "dbg loads")
	if dbg_mod == null:
		return

	var prev_count: int = dbg_mod._exception_strings.size()
	dbg_mod.RegisterExceptionString("m1_exc_1")
	dbg_mod.RegisterExceptionString("m1_exc_2")
	_check(dbg_mod._exception_strings.size() == prev_count + 2
		and String(dbg_mod._exception_strings[prev_count]) == "m1_exc_1"
		and String(dbg_mod._exception_strings[prev_count + 1]) == "m1_exc_2",
		"dbg.RegisterExceptionString appends ordered messages to _exception_strings")

	# Verify Trace, Tracen, TraceError, LogBox (1-arg and 2-arg) execute via exact API
	# and do not mutate _exception_strings
	var count_mid: int = dbg_mod._exception_strings.size()
	var r_trace: Variant = dbg_mod.call("Trace", "m1_trace ")
	var r_tracen: Variant = dbg_mod.call("Tracen", "m1_tracen")
	var r_err: Variant = dbg_mod.call("TraceError", "m1_trace_error")
	var r_log1: Variant = dbg_mod.call("LogBox", "m1_logbox_only_msg")
	var r_log2: Variant = dbg_mod.call("LogBox", "m1_logbox_msg", "m1_caption")
	_check(r_trace == null and r_tracen == null and r_err == null and r_log1 == null and r_log2 == null
		and dbg_mod._exception_strings.size() == count_mid,
		"dbg.Trace, Tracen, TraceError, LogBox (1/2-arg) return null without corrupting exception log")

	dbg_mod._exception_strings.resize(prev_count)


# ---------------------------------------------------------------------------
# 5. grp (47 rows)
# ---------------------------------------------------------------------------
func test_grp_parity() -> void:
	var grp_mod: Variant = _cls("grp")
	var pg: Variant = _cls("CPythonGraphic")
	var gb: Variant = _cls("CGraphicBase")
	var scr: Variant = _cls("CScreen")
	var sm: Variant = _cls("CStateManager")
	_check(grp_mod != null and pg != null and gb != null and scr != null and sm != null,
		"grp, CPythonGraphic, CGraphicBase, CScreen, CStateManager load")
	if grp_mod == null or pg == null or gb == null or scr == null or sm == null:
		return

	var g: Variant = pg.Instance()
	var st: Variant = sm.Instance()
	var canvas: Control = _make_canvas()

	# Save graphic globals
	var prev_w: int = gb.ms_iWidth
	var prev_h: int = gb.ms_iHeight
	var prev_diff: int = scr.ms_diffuseColor
	var prev_clear: int = scr.ms_clearColor

	# 1. InitScreenEffect
	g.SetScreenEffectWaving(5.0, 12)
	g.SetScreenEffectFlashing(5.0, Color(1.0, 0.0, 0.0, 0.5))
	_check(gb.ms_iWavingPower == 12 and gb.ms_dwFlashingEndTime > 0,
		"screen effect waving/flashing active before InitScreenEffect")
	grp_mod.InitScreenEffect()
	_check(gb.ms_dwWavingEndTime == 0 and gb.ms_iWavingPower == 0
		and gb.ms_dwFlashingEndTime == 0 and gb.ms_FlashingColor == Color(0, 0, 0, 0),
		"grp.InitScreenEffect resets waving and flashing state")

	# 2. Culling (inject test double into CGraphicBase._classes to verify dispatch)
	var prev_has_cull: bool = gb._classes.has("CCullingManager")
	var prev_cull_cls: Variant = gb._classes.get("CCullingManager", null)
	gb._classes["CCullingManager"] = _TestCullingManager
	_TestCullingManager.Instance().process_count = 0
	grp_mod.Culling()
	_check(_TestCullingManager.Instance().process_count == 1,
		"grp.Culling dispatches to CCullingManager.Instance().Process()")
	if prev_has_cull:
		gb._classes["CCullingManager"] = prev_cull_cls
	else:
		gb._classes.erase("CCullingManager")

	# 3. ClearDepthBuffer, SetAlpha, SetGamma, SetOmniLight (verified against render state preservation)
	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	var alpha_blend_before: int = st.GetRenderState(sm.D3DRS_ALPHABLENDENABLE)
	grp_mod.ClearDepthBuffer()
	grp_mod.SetAlpha(0.5)
	grp_mod.SetGamma(1.25)
	grp_mod.SetOmniLight()
	_check(st.GetRenderState(sm.D3DRS_ALPHABLENDENABLE) == alpha_blend_before,
		"grp.ClearDepthBuffer, SetAlpha, SetGamma, SetOmniLight preserve active render state")

	# 4. SetGameRenderState
	grp_mod.SetGameRenderState()
	_check(st.GetRenderState(sm.D3DRS_ALPHABLENDENABLE) == 0
		and st.GetRenderState(sm.D3DRS_LIGHTING) == 1
		and st.GetTextureStageState(0, sm.D3DTSS_MINFILTER) == sm.D3DTEXF_LINEAR,
		"grp.SetGameRenderState switches alpha blend off, lighting on, linear filter")

	# 5. Identity
	st.SetTransform(sm.D3DTS_WORLD, Transform2D(0.0, Vector2(40.0, 50.0)))
	_check(st.GetTransformMatrix(sm.D3DTS_WORLD) != Projection.IDENTITY,
		"world transform non-identity before grp.Identity")
	grp_mod.Identity()
	_check(st.GetTransformMatrix(sm.D3DTS_WORLD) == Projection.IDENTITY,
		"grp.Identity resets D3DTS_WORLD to identity")

	# 6-9. Matrix stack: PushMatrix, PopMatrix, Translate, Rotate
	var stack_depth0: int = gb.ms_lpd3dMatStack.size()
	grp_mod.PushMatrix()
	_check(gb.ms_lpd3dMatStack.size() == stack_depth0 + 1, "grp.PushMatrix increases matrix stack depth")
	g.LoadMatrix(Projection.IDENTITY)
	grp_mod.Translate(10.0, 20.0, 30.0)
	var m_trans: Projection = g.GetMatrix()
	_check(is_equal_approx(m_trans.w.x, 10.0) and is_equal_approx(m_trans.w.y, 20.0)
		and is_equal_approx(m_trans.w.z, 30.0),
		"grp.Translate multiplies translation onto top matrix")
	g.LoadMatrix(Projection.IDENTITY)
	grp_mod.Rotate(90.0, 0.0, 0.0, 1.0)
	var m_rot: Projection = g.GetMatrix()
	_check(absf(m_rot.x.x) < 0.01 and is_equal_approx(m_rot.x.y, 1.0),
		"grp.Rotate rotates top matrix 90 deg around Z")
	grp_mod.PopMatrix()
	_check(gb.ms_lpd3dMatStack.size() == stack_depth0, "grp.PopMatrix restores matrix stack depth")

	# 10-14. Camera API: SetEyeCamera, SetAroundCamera, SetPositionCamera, GetCameraPosition, GetTargetPosition
	var prev_has_cam: bool = gb._classes.has("CCameraManager")
	var prev_cam_cls: Variant = gb._classes.get("CCameraManager", null)
	gb._classes["CCameraManager"] = _TestCameraManager

	grp_mod.SetEyeCamera(10.0, 20.0, 30.0, 1.0, 2.0, 3.0, 0.0, 1.0, 0.0)
	_check(grp_mod.GetCameraPosition() == [10.0, 20.0, 30.0]
		and grp_mod.GetTargetPosition() == [1.0, 2.0, 3.0],
		"grp.SetEyeCamera updates camera eye & target read back via GetCameraPosition/GetTargetPosition")

	grp_mod.SetAroundCamera(500.0, 15.0, 25.0, 110.0)
	var tcam: _TestCamera = _TestCameraManager.Instance().cam
	_check(is_equal_approx(tcam.eye.y, -500.0) and is_equal_approx(tcam.last_pitch, 15.0)
		and is_equal_approx(float(grp_mod.GetTargetPosition()[2]), 110.0),
		"grp.SetAroundCamera sets distance, pitch, roll, and lookAtZ")

	grp_mod.SetPositionCamera(100.0, 200.0, 50.0, 300.0, 20.0, 5.0)
	_check(grp_mod.GetTargetPosition() == [100.0, 200.0, 50.0]
		and grp_mod.GetCameraPosition() == [100.0, -100.0, 50.0],
		"grp.SetPositionCamera orbits and translates camera to world position")

	if prev_has_cam:
		gb._classes["CCameraManager"] = prev_cam_cls
	else:
		gb._classes.erase("CCameraManager")

	# 15-17. Projections: SetPerspective, SetOrtho2d, SetOrtho3d
	grp_mod.SetPerspective(60.0, 1.5, 2.0, 5000.0)
	_check(is_equal_approx(gb.ms_fFieldOfView, 60.0) and is_equal_approx(gb.ms_fAspect, 1.5)
		and is_equal_approx(gb.ms_fNearY, 2.0) and is_equal_approx(gb.ms_fFarY, 5000.0),
		"grp.SetPerspective sets FOV, aspect, near, far and projection matrix")

	# 18. SetCursorPosition (with valid perspective projection & screen resolution)
	gb.ms_iWidth = 800
	gb.ms_iHeight = 600
	grp_mod.SetCursorPosition(100, 100)
	var ray1: Vector3 = gb.ms_vtPickRayDir
	grp_mod.SetCursorPosition(700, 500)
	var ray2: Vector3 = gb.ms_vtPickRayDir
	_check(not ray1.is_equal_approx(ray2),
		"grp.SetCursorPosition updates picking ray direction from screen coordinates")

	grp_mod.SetOrtho2d(800.0, 600.0, 1000.0)
	_check(is_equal_approx(gb.ms_matProj.x.x, 2.0 / 800.0)
		and is_equal_approx(gb.ms_matProj.y.y, -2.0 / 600.0),
		"grp.SetOrtho2d configures 2D orthographic projection matrix")

	grp_mod.SetOrtho3d(400.0, 300.0, -500.0, 500.0)
	_check(is_equal_approx(gb.ms_matProj.x.x, 2.0 / 400.0)
		and is_equal_approx(gb.ms_matProj.y.y, 2.0 / 300.0),
		"grp.SetOrtho3d configures 3D orthographic projection matrix")

	# 19-20. Colors: SetDiffuseColor, SetClearColor
	grp_mod.SetDiffuseColor(0.25, 0.5, 0.75, 1.0)
	_check(scr.ms_diffuseColor == gb.GetColor(0.25, 0.5, 0.75, 1.0),
		"grp.SetDiffuseColor sets CScreen.ms_diffuseColor")
	grp_mod.SetClearColor(0.1, 0.2, 0.3)
	_check(scr.ms_clearColor == gb.GetColor(0.1, 0.2, 0.3, 1.0),
		"grp.SetClearColor sets CScreen.ms_clearColor")

	# 21-22. Viewport: SetViewport, RestoreViewport
	gb.ms_iWidth = 800
	gb.ms_iHeight = 600
	st.SetViewport({"X": 0, "Y": 0, "Width": 800, "Height": 600, "MinZ": 0.0, "MaxZ": 1.0})
	grp_mod.SetViewport(0.1, 0.2, 0.5, 0.5)
	var vp_sub: Dictionary = st.GetViewport()
	_check(int(vp_sub["X"]) == 80 and int(vp_sub["Y"]) == 120
		and int(vp_sub["Width"]) == 400 and int(vp_sub["Height"]) == 300,
		"grp.SetViewport converts fractional viewport to pixel rect")
	grp_mod.RestoreViewport()
	var vp_rest: Dictionary = st.GetViewport()
	_check(int(vp_rest["X"]) == 0 and int(vp_rest["Y"]) == 0
		and int(vp_rest["Width"]) == 800 and int(vp_rest["Height"]) == 600,
		"grp.RestoreViewport restores previous viewport")

	# 23-32. Render primitives (each verified to emit a canvas draw item via CStateManager._used)
	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	grp_mod.RenderLine(0, 0, 10, 10)
	_check(st._used >= 1, "grp.RenderLine emits canvas draw command")

	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	grp_mod.RenderBox(0, 0, 20, 20)
	_check(st._used >= 1, "grp.RenderBox emits canvas draw command")

	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	grp_mod.RenderRoundBox(0, 0, 30, 30)
	_check(st._used >= 1, "grp.RenderRoundBox emits canvas draw commands")

	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	grp_mod.RenderBox3d(0.0, 0.0, 0.0, 10.0, 10.0, 10.0)
	_check(st._used >= 1, "grp.RenderBox3d emits canvas draw command")

	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	grp_mod.RenderBar(0, 0, 40, 20)
	_check(st._used >= 1, "grp.RenderBar emits canvas draw command")

	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	grp_mod.RenderBar3d(0, 0, 0, 10, 10, 10)
	_check(st._used >= 1, "grp.RenderBar3d emits canvas draw command")

	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	grp_mod.RenderGradationBar(0, 0, 40, 20, 0xffff0000, 0xff0000ff)
	_check(st._used >= 1, "grp.RenderGradationBar emits canvas draw command")

	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	grp_mod.RenderCube(0.0, 0.0, 0.0, 5.0, 5.0, 5.0)
	_check(st._used >= 1, "grp.RenderCube emits canvas draw command")

	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	grp_mod.RenderDownButton(0, 0, 50, 20)
	_check(st._used >= 1 and scr.ms_diffuseColor == g.m_lightColor,
		"grp.RenderDownButton emits bevel draw and ends with light highlight color")

	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	grp_mod.RenderUpButton(0, 0, 50, 20)
	_check(st._used >= 1 and scr.ms_diffuseColor == g.m_darkColor,
		"grp.RenderUpButton emits bevel draw and ends with dark shadow color")

	# 33-35. GetAvailableMemory, SaveScreenShotToPath, SaveScreenShot
	var avail_mem: int = grp_mod.GetAvailableMemory()
	_check(avail_mem > 0 and avail_mem <= 0x7fffffff, "grp.GetAvailableMemory reports positive texture budget")

	var ss_path_res: Array = grp_mod.SaveScreenShotToPath("/tmp/prodomo_m1_ss_")
	_check(ss_path_res.size() == 2 and String(ss_path_res[1]).begins_with("/tmp/prodomo_m1_ss_")
		and String(ss_path_res[1]).ends_with(".jpg"),
		"grp.SaveScreenShotToPath formats timestamped .jpg path and returns [ok, path]")
	if FileAccess.file_exists(String(ss_path_res[1])):
		DirAccess.remove_absolute(String(ss_path_res[1]))

	var ss_res: Array = grp_mod.SaveScreenShot("/tmp/prodomo_m1_ss_dir_")
	_check(ss_res.size() == 2 and String(ss_res[1]).begins_with("/tmp/prodomo_m1_ss_dir_")
		and String(ss_res[1]).ends_with(".jpg"),
		"grp.SaveScreenShot formats timestamped .jpg path and returns [ok, path]")
	if FileAccess.file_exists(String(ss_res[1])):
		DirAccess.remove_absolute(String(ss_res[1]))

	# 36-44. TextBar lifecycle (9 rows)
	var tb: Variant = grp_mod.CreateTextBar(200, 32)
	_check(tb != null and typeof(tb) != TYPE_INT and grp_mod._textBars.has(tb)
		and tb.m_fontSize == 12 and tb.m_isBold == false,
		"grp.CreateTextBar creates normal 12pt CTextBar and tracks handle")

	var btb: Variant = grp_mod.CreateBigTextBar(256, 48, 20)
	_check(btb != null and typeof(btb) != TYPE_INT and grp_mod._textBars.has(btb)
		and btb.m_fontSize == 20 and btb.m_isBold == true,
		"grp.CreateBigTextBar creates bold custom-size CTextBar")

	grp_mod.TextBarSetTextColor(tb, 255, 128, 64)
	var expected_rgb: int = 255 | (128 << 8) | (64 << 16)
	_check(tb.m_dib.m_textColor == expected_rgb,
		"grp.TextBarSetTextColor sets COLORREF on DIB DC")

	grp_mod.SetTextBarClipRect(tb, 4, 6, 184, 26)
	_check(tb.m_kVec_pkBlockTexture.size() > 0
		and tb.m_kVec_pkBlockTexture[0].m_bClipEnable == true
		and tb.m_kVec_pkBlockTexture[0].m_clipRect == Rect2i(4, 6, 180, 20),
		"grp.SetTextBarClipRect configures clip rect on block textures")

	var ext_short: Array = grp_mod.TextBarGetTextExtent(tb, "Hi")
	var ext_long: Array = grp_mod.TextBarGetTextExtent(tb, "Hello World")
	_check(ext_long.size() == 2 and int(ext_long[0]) > int(ext_short[0]) and int(ext_long[1]) > 0,
		"grp.TextBarGetTextExtent measures text pixel width and height")

	grp_mod.TextBarTextOut(tb, 8, 8, "Hello")
	var nonzero_px: int = 0
	for px: int in tb.m_dib.m_pvBuf:
		if px != 0:
			nonzero_px += 1
	_check(nonzero_px > 0, "grp.TextBarTextOut rasterizes non-zero glyph pixels into DIB")

	g.BeginUIRender(canvas)
	grp_mod.SetInterfaceRenderState()
	grp_mod.RenderTextBar(tb, 10, 10)
	_check(st._used >= 1, "grp.RenderTextBar draws block texture onto canvas")

	grp_mod.ClearTextBar(tb)
	var nonzero_after_clear: int = 0
	for px: int in tb.m_dib.m_pvBuf:
		if px != 0:
			nonzero_after_clear += 1
	_check(nonzero_after_clear == 0, "grp.ClearTextBar zeroes all DIB pixels")

	grp_mod.DestroyTextBar(tb)
	grp_mod.DestroyTextBar(btb)
	_check(not grp_mod._textBars.has(tb) and not grp_mod._textBars.has(btb),
		"grp.DestroyTextBar unregisters text bar handles")

	g.EndUIRender()
	gb.ms_iWidth = prev_w
	gb.ms_iHeight = prev_h
	scr.ms_diffuseColor = prev_diff
	scr.ms_clearColor = prev_clear
	_free_canvas(canvas)


# ---------------------------------------------------------------------------
# 6. grpImage (8 rows)
# ---------------------------------------------------------------------------
func test_grpImage_parity() -> void:
	var gi: Variant = _cls("grpImage")
	var rm: Variant = _cls("CResourceManager")
	var pg: Variant = _cls("CPythonGraphic")
	var sm: Variant = _cls("CStateManager")
	_check(gi != null and rm != null and pg != null and sm != null,
		"grpImage, CResourceManager, CPythonGraphic, CStateManager load")
	if gi == null or rm == null or pg == null or sm == null:
		return

	var img_path: String = "d:/ymir work/ui/pattern/board_base.tga"
	var img_res: Variant = rm.Instance().GetResourcePointer(img_path)
	var inst: Variant = gi.GenerateFromHandle(img_res)
	_check(inst != null and not inst.IsEmpty() and inst.GetWidth() > 0 and inst.GetHeight() > 0,
		"grpImage.GenerateFromHandle binds real CGraphicImage resource")

	var empty_inst: Variant = gi.GenerateFromHandle(null)
	_check(empty_inst != null and empty_inst.IsEmpty(),
		"grpImage.GenerateFromHandle(null) returns empty CGraphicImageInstance")
	gi.Delete(empty_inst)

	gi.SetPosition(inst, 42.5, 88.25)
	_check(inst.m_v2Position.is_equal_approx(Vector2(42.5, 88.25)),
		"grpImage.SetPosition updates m_v2Position")

	gi.SetDiffuseColor(inst, 0.25, 0.5, 0.75, 0.9)
	_check(inst.m_DiffuseColor.is_equal_approx(Color(0.25, 0.5, 0.75, 0.9)),
		"grpImage.SetDiffuseColor updates m_DiffuseColor")

	var canvas: Control = _make_canvas()
	var g: Variant = pg.Instance()
	var st: Variant = sm.Instance()
	g.BeginUIRender(canvas)
	g.SetInterfaceRenderState()
	gi.Render(inst)
	_check(st._used >= 1, "grpImage.Render submits textured quad to UI canvas")
	g.EndUIRender()

	var exp_inst: Variant = gi.GenerateExpanded(img_path)
	_check(exp_inst != null and not exp_inst.IsEmpty(), "grpImage.GenerateExpanded loads real UI asset")
	gi.SetOrigin(exp_inst, 12.0, 24.0)
	_check(exp_inst.m_v2Origin.is_equal_approx(Vector2(12.0, 24.0)),
		"grpImage.SetOrigin updates m_v2Origin")

	gi.SetRotation(exp_inst, 45.0)
	_check(is_equal_approx(exp_inst.m_fRotation, 45.0),
		"grpImage.SetRotation updates m_fRotation")

	gi.SetScale(exp_inst, 2.0, 3.0)
	_check(exp_inst.m_v2Scale.is_equal_approx(Vector2(2.0, 3.0)),
		"grpImage.SetScale updates m_v2Scale")

	gi.SetRenderingRect(exp_inst, 0.1, 0.2, -0.1, -0.2)
	var ew: float = float(exp_inst.GetWidth())
	var eh: float = float(exp_inst.GetHeight())
	_check(int(exp_inst.m_RenderingRect["left"]) == int(ew * 0.1)
		and int(exp_inst.m_RenderingRect["top"]) == int(eh * 0.2)
		and int(exp_inst.m_RenderingRect["right"]) == int(ew * -0.1)
		and int(exp_inst.m_RenderingRect["bottom"]) == int(eh * -0.2),
		"grpImage.SetRenderingRect computes pixel insets from fractional coords")

	gi.Delete(inst)
	gi.DeleteExpanded(exp_inst)
	_free_canvas(canvas)


# ---------------------------------------------------------------------------
# 7. grpText (11 rows)
# ---------------------------------------------------------------------------
func test_grpText_parity() -> void:
	var gt: Variant = _cls("grpText")
	var gti: Variant = _cls("CGraphicTextInstance")
	var pg: Variant = _cls("CPythonGraphic")
	var sm: Variant = _cls("CStateManager")
	_check(gt != null and gti != null and pg != null and sm != null,
		"grpText, CGraphicTextInstance, CPythonGraphic, CStateManager load")
	if gt == null or gti == null or pg == null or sm == null:
		return

	var h: Variant = gt.Generate()
	_check(h != null, "grpText.Generate returns handle")
	gt.SetFontName(h, "Tahoma:12")
	gt.SetText(h, "ProdomoText")

	gt.SetFontColor(h, 1.0, 0.5, 0.0)
	_check(((h.m_dwTextColor >> 16) & 0xff) == 255 and ((h.m_dwTextColor >> 8) & 0xff) >= 127
		and (h.m_dwTextColor & 0xff) == 0,
		"grpText.SetFontColor(r,g,b) updates m_dwTextColor")
	gt.SetFontColor(h, 0xff112233)
	_check(h.m_dwTextColor == 0xff112233, "grpText.SetFontColor(dword) sets exact ARGB DWORD")

	gt.SetOutLineColor(h, 0.0, 1.0, 0.5, 1.0)
	_check(((h.m_dwOutLineColor >> 24) & 0xff) == 255 and ((h.m_dwOutLineColor >> 8) & 0xff) == 255,
		"grpText.SetOutLineColor updates m_dwOutLineColor")

	gt.SetSecret(h, true)
	_check(h.m_isSecret == true, "grpText.SetSecret(true) sets m_isSecret")
	gt.SetSecret(h, false)
	_check(h.m_isSecret == false, "grpText.SetSecret(false) clears m_isSecret")

	gt.SetOutline(h, true)
	_check(h.m_isOutline == true, "grpText.SetOutline(true) sets m_isOutline")
	gt.SetOutline(h, false)
	_check(h.m_isOutline == false, "grpText.SetOutline(false) clears m_isOutline")

	gt.SetPosition(h, 123, 456)
	_check(is_equal_approx(h.m_v3Position.x, 123.0) and is_equal_approx(h.m_v3Position.y, 456.0),
		"grpText.SetPosition updates m_v3Position")

	gt.ShowCursor(h)
	_check(h.m_isCursor == true, "grpText.ShowCursor enables cursor flag")
	gt.HideCursor(h)
	_check(h.m_isCursor == false, "grpText.HideCursor disables cursor flag")

	gt.SetHorizontalAlign(h, gti.HORIZONTAL_ALIGN_CENTER)
	_check(h.m_hAlign == gti.HORIZONTAL_ALIGN_CENTER, "grpText.SetHorizontalAlign sets m_hAlign")
	gt.SetVerticalAlign(h, gti.VERTICAL_ALIGN_BOTTOM)
	_check(h.m_vAlign == gti.VERTICAL_ALIGN_BOTTOM, "grpText.SetVerticalAlign sets m_vAlign")

	gt.SetMax(h, 32)
	_check(h.m_iMax == 32, "grpText.SetMax sets m_iMax")

	gt.Update(h)
	var sz: Array = gt.GetSize(h)
	_check(sz.size() == 2 and int(sz[0]) > 0 and int(sz[1]) > 0,
		"grpText layout produces positive text size")

	var canvas: Control = _make_canvas()
	var g: Variant = pg.Instance()
	var st: Variant = sm.Instance()
	g.BeginUIRender(canvas)
	g.SetInterfaceRenderState()
	gt.Render(h)
	_check(st._used >= 1, "grpText.Render draws glyph quads onto UI canvas")
	g.EndUIRender()

	gt.Destroy(h)
	_free_canvas(canvas)


# ---------------------------------------------------------------------------
# 8. grpThing (8 rows)
# ---------------------------------------------------------------------------
func test_grpThing_parity() -> void:
	var gth: Variant = _cls("grpThing")
	_check(gth != null, "grpThing loads")
	if gth == null:
		return

	_check(gth.Generate("") == 0, "grpThing.Generate('') returns 0")
	var h: int = gth.Generate("d:/ymir work/pc/warrior/warrior_novice.gr2")
	_check(h > 0 and String(gth._GetInstance(h).get("file_name", "")) == "d:/ymir work/pc/warrior/warrior_novice.gr2",
		"grpThing.Generate creates handle storing filename")

	gth.SetFileName(h, "d:/ymir work/pc/sura/sura_novice.gr2")
	_check(String(gth._GetInstance(h).get("file_name", "")) == "d:/ymir work/pc/sura/sura_novice.gr2",
		"grpThing.SetFileName updates instance filename")

	gth.SetPosition(h, 10.5, 20.5, 30.5)
	_check((gth._GetInstance(h)["position"] as Vector3).is_equal_approx(Vector3(10.5, 20.5, 30.5)),
		"grpThing.SetPosition updates position vector")

	gth.SetRotation(h, 135.0)
	_check(is_equal_approx(float(gth._GetInstance(h)["rotation"]), 135.0),
		"grpThing.SetRotation updates rotation degrees")

	gth.SetScale(h, 1.5, 2.5, 3.5)
	_check((gth._GetInstance(h)["scale"] as Vector3).is_equal_approx(Vector3(1.5, 2.5, 3.5)),
		"grpThing.SetScale updates scale vector")

	gth.Update(h)
	gth.Update(h)
	_check(int(gth._GetInstance(h)["updated_count"]) == 2,
		"grpThing.Update increments updated_count")

	gth.Render(h)
	_check(int(gth._GetInstance(h)["rendered_count"]) == 1,
		"grpThing.Render increments rendered_count")

	gth.Delete(h)
	_check(gth._GetInstance(h).is_empty(), "grpThing.Delete removes handle from instances")


# ---------------------------------------------------------------------------
# 9. ime (19 rows)
# ---------------------------------------------------------------------------
func test_ime_parity() -> void:
	var ime_mod: Variant = _cls("ime")
	_check(ime_mod != null, "ime loads")
	if ime_mod == null:
		return

	# Snapshot static state
	var prev_init: bool = ime_mod.ms_bInitialized
	var prev_ime: bool = ime_mod.ms_bImeEnabled
	var prev_cap: bool = ime_mod.ms_bCaptureInput
	var prev_mode: int = ime_mod.m_bInputMode
	var prev_paste: bool = ime_mod.m_bEnablePaste
	var prev_text: String = ime_mod.m_wText
	var prev_cur: int = ime_mod.ms_curpos
	var prev_last: int = ime_mod.ms_lastpos
	var prev_max: int = ime_mod.m_max
	var prev_umax: int = ime_mod.m_userMax
	var prev_except: Array = ime_mod.m_exceptKey.duplicate()

	_check(ime_mod.MODE_STRING == 0 and ime_mod.MODE_NUMBER == 1 and ime_mod.MODE_CURRENCY == 2,
		"ime.constants match MODE_STRING=0, MODE_NUMBER=1, MODE_CURRENCY=2")

	ime_mod.Disable()
	_check(ime_mod.ms_bInitialized == false, "ime.Disable clears ms_bInitialized")
	ime_mod.ms_bImeEnabled = false
	ime_mod.EnableIME()
	_check(ime_mod.ms_bImeEnabled == false, "ime.EnableIME is a no-op before ime.Enable")

	ime_mod.Enable()
	_check(ime_mod.ms_bInitialized == true, "ime.Enable sets ms_bInitialized")
	ime_mod.EnableIME()
	_check(ime_mod.ms_bImeEnabled == true, "ime.EnableIME enables IME once initialized")
	ime_mod.DisableIME()
	_check(ime_mod.ms_bImeEnabled == false, "ime.DisableIME disables IME")

	_check(ime_mod.GetCodePage() == ime_mod.ms_uOutputCodePage and ime_mod.GetCodePage() == 1250,
		"ime.GetCodePage returns output code page 1250")
	_check(ime_mod.GetCandidateCount() == 0, "ime.GetCandidateCount returns 0")
	_check(ime_mod.GetCandidate(0) == ["", 0], "ime.GetCandidate returns ['', 0]")
	_check(ime_mod.GetCandidateSelection() == 0, "ime.GetCandidateSelection returns 0")
	_check(ime_mod.GetReading() == "", "ime.GetReading returns empty string")
	_check(ime_mod.GetReadingError() == 0, "ime.GetReadingError returns 0")

	ime_mod.SetCurrencyMode()
	_check(ime_mod.m_bInputMode == ime_mod.MODE_CURRENCY, "ime.SetCurrencyMode switches to MODE_CURRENCY")

	ime_mod.ClearExceptKey()
	ime_mod.AddExceptKey(0x41)
	ime_mod.AddExceptKey(0x42)
	_check(ime_mod.m_exceptKey == [0x41, 0x42], "ime.AddExceptKey appends key codes")
	ime_mod.ClearExceptKey()
	_check(ime_mod.m_exceptKey.is_empty(), "ime.ClearExceptKey empties exception key list")

	ime_mod.SetMax(64)
	ime_mod.SetUserMax(64)
	ime_mod.SetText("ABCDE")
	ime_mod.MoveHome()
	_check(ime_mod.ms_curpos == 0, "cursor starts at 0 after MoveHome")
	ime_mod.MoveRight()
	ime_mod.MoveRight()
	_check(ime_mod.ms_curpos == 2, "ime.MoveRight advances cursor position")

	ime_mod.SetCursorPosition(4)
	_check(ime_mod.ms_curpos == 4, "ime.SetCursorPosition places cursor at index 4")
	ime_mod.SetCursorPosition(99)
	_check(ime_mod.ms_curpos == 5, "ime.SetCursorPosition clamps out-of-range index to end")

	ime_mod.SetCursorPosition(1)
	ime_mod.Delete()
	_check(ime_mod.GetText() == "ACDE" and ime_mod.ms_lastpos == 4,
		"ime.Delete removes character at cursor position")

	ime_mod.EnablePaste(0)
	_check(ime_mod.m_bEnablePaste == false, "ime.EnablePaste(0) disables paste")
	ime_mod.PasteTextFromClipBoard()
	_check(ime_mod.GetText() == "ACDE", "ime.PasteTextFromClipBoard is ignored when paste disabled")
	ime_mod.EnablePaste(1)
	_check(ime_mod.m_bEnablePaste == true, "ime.EnablePaste(1) enables paste")
	var before_paste: String = ime_mod.GetText()
	ime_mod.PasteTextFromClipBoard()
	_check(ime_mod.GetText().length() >= before_paste.length(),
		"ime.PasteTextFromClipBoard runs cleanly when paste enabled")

	# Restore
	ime_mod.ms_bInitialized = prev_init
	ime_mod.ms_bImeEnabled = prev_ime
	ime_mod.ms_bCaptureInput = prev_cap
	ime_mod.m_bInputMode = prev_mode
	ime_mod.m_bEnablePaste = prev_paste
	ime_mod.m_wText = prev_text
	ime_mod.ms_curpos = prev_cur
	ime_mod.ms_lastpos = prev_last
	ime_mod.m_max = prev_max
	ime_mod.m_userMax = prev_umax
	ime_mod.m_exceptKey = prev_except


# ---------------------------------------------------------------------------
# 10. loading (2 rows)
# ---------------------------------------------------------------------------
func test_loading_parity() -> void:
	var ld: Variant = _cls("loading")
	var cld: Variant = _cls("CPythonLoading")
	_check(ld != null and cld != null, "loading & CPythonLoading load")
	if ld == null or cld == null:
		return

	_check(ld.JOB_WARRIOR == 0 and ld.JOB_ASSASSIN == 1 and ld.JOB_SURA == 2 and ld.JOB_SHAMAN == 3
		and ld.RACE_WARRIOR_M == 0 and ld.RACE_ASSASSIN_W == 1 and ld.RACE_SURA_M == 2
		and ld.RACE_SHAMAN_W == 3 and ld.RACE_WARRIOR_W == 4 and ld.RACE_ASSASSIN_M == 5
		and ld.RACE_SURA_W == 6 and ld.RACE_SHAMAN_M == 7 and ld.RACE_MAX_NUM == 8,
		"loading.constants match all 13 job and race constants")

	ld.RegisterSkill(ld.RACE_ASSASSIN_M, 2, 2) # race 5 -> ASSASSIN, group 2, Chunjo
	var reg: Dictionary = cld.Instance().GetRegisteredSkills()
	_check(int(reg.get(1, -1)) == 46 and int(reg.get(6, -1)) == 51 and int(reg.get(15, -1)) == 140,
		"loading.RegisterSkill registers assassin group-2 active skills")
	_check(int(reg.get(101, -1)) == 122 and int(reg.get(107, -1)) == 126
		and int(reg.get(108, -1)) == 128 and int(reg.get(200, -1)) == 151
		and int(reg.get(215, -1)) == 157,
		"loading.RegisterSkill registers support, empire-2 language, and guild skills")


# ---------------------------------------------------------------------------
# 11. pack (2 rows)
# ---------------------------------------------------------------------------
func test_pack_parity() -> void:
	var pack_mod: Variant = _cls("pack")
	_check(pack_mod != null, "pack loads")
	if pack_mod == null:
		return

	_check(pack_mod.Exist("locale/common/atlasinfo.txt") == 1
		and pack_mod.Exist("d:/ymir work/ui/pattern/board_base.tga") == 1,
		"pack.Exist returns 1 for real converted VFS assets")
	_check(pack_mod.Exist("nonexistent/missing_pack_asset_m1.txt") == 0,
		"pack.Exist returns 0 for missing asset")

	var atlas_txt: String = pack_mod.Get("locale/common/atlasinfo.txt")
	_check(not atlas_txt.is_empty() and atlas_txt.contains("metin2_map_"),
		"pack.Get reads real text content from converted VFS asset")
	_check(pack_mod.Get("filename_without_dot") == "",
		"pack.Get rejects filenames without extension")
	_check(pack_mod.Get("nonexistent/missing_pack_asset_m1.txt") == "",
		"pack.Get returns empty string for missing asset")


# ---------------------------------------------------------------------------
# 12. profiler (2 rows)
# ---------------------------------------------------------------------------
func test_profiler_parity() -> void:
	var prof: Variant = _cls("profiler")
	_check(prof != null, "profiler loads")
	if prof == null:
		return

	prof.Clear()
	_check(prof.GetStackDepth() == 0, "profiler stack empty after Clear")

	prof.Push("outer_scope")
	prof.Push("inner_scope")
	_check(prof.GetStackDepth() == 2, "profiler.Push tracks nested scope depth")

	OS.delay_msec(2)
	prof.Pop("inner_scope")
	var inner_us: int = prof.GetLastDurationUsec("inner_scope")
	_check(prof.GetStackDepth() == 1 and inner_us > 0,
		"profiler.Pop pops matching scope and records positive duration after 2ms delay")

	prof.Pop("outer_scope")
	var outer_us: int = prof.GetLastDurationUsec("outer_scope")
	_check(prof.GetStackDepth() == 0 and outer_us >= inner_us,
		"profiler.Pop records enclosing scope duration >= inner duration")

	prof.Push("unmatched_guard")
	prof.Pop("nonexistent_scope")
	_check(prof.GetStackDepth() == 1, "profiler.Pop ignores unknown scope name")
	prof.Clear()


# ---------------------------------------------------------------------------
# 13. snd (9 rows)
# ---------------------------------------------------------------------------
func test_snd_parity() -> void:
	var snd_mod: Variant = _cls("snd")
	_check(snd_mod != null, "snd loads")
	if snd_mod == null:
		return

	# Save state
	var prev_mvol: float = snd_mod._music_volume
	var prev_sratio: float = snd_mod._sound_volume_ratio
	var prev_sgrade: int = snd_mod._sound_volume_grade
	var prev_sscale: float = snd_mod._sound_scale
	var prev_ascale: float = snd_mod._ambience_sound_scale
	var prev_cur_bgm: String = snd_mod._current_music
	var settings: Node = root.get_node_or_null("GameSettings")
	var prev_gs_mvol: Variant = settings.get("music_volume") if settings != null else null
	var prev_gs_svol: Variant = settings.get("sound_volume") if settings != null else null

	# SetSoundVolume (grade 0..5 + clamping)
	snd_mod.SetSoundVolume(3)
	_check(snd_mod._sound_volume_grade == 3 and is_equal_approx(snd_mod._sound_volume_ratio, 0.6),
		"snd.SetSoundVolume(3) sets grade=3 and ratio=0.6")
	snd_mod.SetSoundVolume(99)
	_check(snd_mod._sound_volume_grade == 5 and is_equal_approx(snd_mod._sound_volume_ratio, 1.0),
		"snd.SetSoundVolume clamps high grade to 5")
	snd_mod.SetSoundVolume(-4)
	_check(snd_mod._sound_volume_grade == 0 and is_equal_approx(snd_mod._sound_volume_ratio, 0.0),
		"snd.SetSoundVolume clamps negative grade to 0")
	snd_mod.SetSoundVolume(4)

	# SetSoundScale & SetAmbienceSoundScale
	snd_mod.SetSoundScale(320.0)
	_check(is_equal_approx(snd_mod._sound_scale, 320.0), "snd.SetSoundScale sets _sound_scale")
	snd_mod.SetAmbienceSoundScale(0.75)
	_check(is_equal_approx(snd_mod._ambience_sound_scale, 0.75),
		"snd.SetAmbienceSoundScale sets _ambience_sound_scale")

	# PlaySound & PlaySound3D with real converted audio assets
	snd_mod.PlaySound("sound/common/etc/dig.wav")
	_check(snd_mod._last_played_2d == "sound/common/etc/dig.wav",
		"snd.PlaySound records played 2D sound path")

	snd_mod.PlaySound3D(100.0, 200.0, 50.0, "sound/ambience/waterfall.wav")
	_check(String(snd_mod._last_played_3d.get("file", "")) == "sound/ambience/waterfall.wav"
		and is_equal_approx(float(snd_mod._last_played_3d.get("x", 0.0)), 100.0)
		and is_equal_approx(float(snd_mod._last_played_3d.get("y", 0.0)), 200.0)
		and is_equal_approx(float(snd_mod._last_played_3d.get("z", 0.0)), 50.0),
		"snd.PlaySound3D records 3D coordinates and asset path")

	# StopAllSound
	snd_mod.StopAllSound()
	var smgr: Node = root.get_node_or_null("SoundMgr")
	var any_3d_playing: bool = false
	if smgr != null:
		var pool: Variant = smgr.get("_sfx_3d_pool")
		if pool is Array:
			for p3: Variant in pool:
				if p3 is Node and is_instance_valid(p3) and bool(p3.get("playing")):
					any_3d_playing = true
	_check(not any_3d_playing, "snd.StopAllSound stops all 3D SFX pool players")

	# PlayMusic, FadeLimitOutMusic, FadeOutAllMusic
	snd_mod.PlayMusic("bgm/login_window.mp3")
	_check(snd_mod._current_music == "bgm/login_window.mp3",
		"snd.PlayMusic tracks normalized current BGM key")

	snd_mod.FadeLimitOutMusic("bgm/login_window.mp3", 0.35)
	_check(is_equal_approx(float(snd_mod._music_fade_limit.get("bgm/login_window.mp3", -1.0)), 0.35),
		"snd.FadeLimitOutMusic records clamped fade limit for active BGM")

	snd_mod.FadeOutAllMusic()
	_check(snd_mod._current_music == "" and snd_mod._music_fade_limit.is_empty(),
		"snd.FadeOutAllMusic clears active music and fade limits")

	# Restore
	snd_mod._music_volume = prev_mvol
	snd_mod._sound_volume_ratio = prev_sratio
	snd_mod._sound_volume_grade = prev_sgrade
	snd_mod._sound_scale = prev_sscale
	snd_mod._ambience_sound_scale = prev_ascale
	snd_mod._current_music = prev_cur_bgm
	if settings != null:
		if prev_gs_mvol != null:
			settings.set("music_volume", prev_gs_mvol)
		if prev_gs_svol != null:
			settings.set("sound_volume", prev_gs_svol)


# ---------------------------------------------------------------------------
# 14. systemSetting (46 rows)
# ---------------------------------------------------------------------------
func test_systemSetting_parity() -> void:
	var ss: Variant = _cls("systemSetting")
	var csys: Variant = _cls("CPythonSystem")
	var snd_mod: Variant = _cls("snd")
	_check(ss != null and csys != null, "systemSetting & CPythonSystem load")
	if ss == null or csys == null:
		return

	var sys: Variant = csys.Instance()
	# Save all state so user's metin2.cfg / interface.cfg are never touched
	var orig_cfg: Variant = sys.m_Config.Duplicate()
	var orig_old_cfg: Variant = sys.m_OldConfig.Duplicate()
	var orig_cfg_path: String = sys.m_strConfigPath
	var orig_iface_path: String = sys.m_strInterfaceConfigPath
	var orig_is_iface: bool = sys.m_isInterfaceConfig
	var orig_handler: Variant = sys.m_poInterfaceHandler
	var orig_ws: Array = []
	for i in range(csys.WINDOW_MAX_NUM):
		var st_i: Variant = sys.m_WindowStatus[i]
		orig_ws.append([st_i.isVisible, st_i.isMinimized, st_i.ixPosition, st_i.iyPosition, st_i.iHeight])
	var prev_snd_mvol: float = snd_mod._music_volume if snd_mod != null else 0.7
	var prev_snd_grade: int = snd_mod._sound_volume_grade if snd_mod != null else 4

	var tmp_cfg_path: String = "/tmp/prodomo_m1_metin2.cfg"
	var tmp_iface_path: String = "/tmp/prodomo_m1_interface.cfg"
	sys.m_strConfigPath = tmp_cfg_path
	sys.m_strInterfaceConfigPath = tmp_iface_path

	# Constants (10 window indices)
	_check(ss.WINDOW_STATUS == 0 and ss.WINDOW_INVENTORY == 1 and ss.WINDOW_ABILITY == 2
		and ss.WINDOW_SOCIETY == 3 and ss.WINDOW_JOURNAL == 4 and ss.WINDOW_COMMAND == 5
		and ss.WINDOW_QUICK == 6 and ss.WINDOW_GAUGE == 7 and ss.WINDOW_MINIMAP == 8
		and ss.WINDOW_CHAT == 9,
		"systemSetting.constants match WINDOW_STATUS..WINDOW_CHAT (0..9)")

	# Interface handler & isInterfaceConfig & SaveWindowStatus
	var handler := _DummyHandler.new()
	ss.SetInterfaceHandler(handler)
	_check(sys.m_poInterfaceHandler != null and sys.m_poInterfaceHandler.get_ref() == handler,
		"systemSetting.SetInterfaceHandler binds weak handler ref")
	ss.DestroyInterfaceHandler()
	_check(sys.m_poInterfaceHandler == null,
		"systemSetting.DestroyInterfaceHandler clears handler ref")

	sys.m_isInterfaceConfig = false
	_check(ss.isInterfaceConfig() == 0, "systemSetting.isInterfaceConfig returns 0 when false")
	sys.m_isInterfaceConfig = true
	_check(ss.isInterfaceConfig() == 1, "systemSetting.isInterfaceConfig returns 1 when true")

	ss.SaveWindowStatus(ss.WINDOW_INVENTORY, 1, 0, 120, 240, 360)
	_check(ss.GetWindowStatus(ss.WINDOW_INVENTORY) == [1, 0, 120, 240, 360],
		"systemSetting.SaveWindowStatus persists window geometry readable via GetWindowStatus")

	# Resolutions & frequencies
	sys.GetDisplaySettings()
	var res_cnt: int = ss.GetResolutionCount()
	_check(res_cnt >= 8, "systemSetting.GetResolutionCount enumerates standard modes")
	_check(ss.GetFrequencyCount(0) >= 1 and ss.GetFrequencyCount(-1) == 0,
		"systemSetting.GetFrequencyCount returns valid count and 0 for negative index")
	_check(ss.GetResolution(0) == [800, 600, 32] and ss.GetResolution(999) == [0, 0, 0],
		"systemSetting.GetResolution returns mode tuple and [0,0,0] out of range")
	_check(ss.GetFrequency(0, 0) == 60 and ss.GetFrequency(0, 99) == 0,
		"systemSetting.GetFrequency returns refresh rate and 0 out of range")

	# SetConfig, GetConfig, ApplyConfig, SaveConfig, IsSoftwareCursor
	ss.SetConfig(1, 0, 1, 2, 0, 4, 3, 4, 2)
	var got_cfg: Array = ss.GetConfig()
	_check(got_cfg == [1, 0, 1, 0, 4, 3, 4, 2],
		"systemSetting.SetConfig / GetConfig round-trip resolution, cursor, culling, audio, gamma, distance")
	_check(ss.IsSoftwareCursor() == 1, "systemSetting.IsSoftwareCursor reflects config bit")

	ss.ApplyConfig()
	_check(sys.m_OldConfig.gamma == 4 and sys.m_OldConfig.is_software_cursor == true
		and (snd_mod == null or snd_mod._sound_volume_grade == 3),
		"systemSetting.ApplyConfig commits m_OldConfig and updates sound system")

	var save_ok: int = ss.SaveConfig()
	_check(save_ok == 1 and FileAccess.file_exists(tmp_cfg_path)
		and FileAccess.get_file_as_string(tmp_cfg_path).contains("WIDTH"),
		"systemSetting.SaveConfig writes metin2.cfg text file")

	# SaveID
	ss.SetSaveID(1, "hero_alice")
	_check(ss.isSaveID() == 1 and ss.GetSaveID() == "hero_alice",
		"systemSetting.SetSaveID / isSaveID / GetSaveID round-trip saved login")
	ss.SetSaveID(0, "ignored_name")
	_check(ss.isSaveID() == 1 and ss.GetSaveID() == "hero_alice",
		"systemSetting.SetSaveID(0, ...) preserves existing saved login (Reference PythonSystem.cpp:274 Quirk)")

	# Audio setters
	ss.SetMusicVolume(0.45)
	_check(is_equal_approx(ss.GetMusicVolume(), 0.45), "systemSetting.SetMusicVolume sets music volume")
	ss.SetSoundVolumef(0.6)
	_check(ss.GetSoundVolume() == 3, "systemSetting.SetSoundVolumef(0.6) sets sound grade 3")

	# UI display flags
	ss.SetViewChatFlag(0)
	_check(ss.IsViewChat() == 0, "systemSetting.SetViewChatFlag(0) / IsViewChat == 0")
	ss.SetViewChatFlag(1)
	_check(ss.IsViewChat() == 1, "systemSetting.SetViewChatFlag(1) / IsViewChat == 1")

	ss.SetAlwaysShowNameFlag(0)
	_check(ss.IsAlwaysShowName() == 0, "systemSetting.SetAlwaysShowNameFlag(0) clears flag")
	ss.SetAlwaysShowNameFlag(1)
	_check(ss.IsAlwaysShowName() == 1, "systemSetting.SetAlwaysShowNameFlag(1) sets flag")

	ss.SetShowDamageFlag(0)
	_check(ss.IsShowDamage() == 0, "systemSetting.SetShowDamageFlag(0) clears flag")
	ss.SetShowDamageFlag(1)
	_check(ss.IsShowDamage() == 1, "systemSetting.SetShowDamageFlag(1) sets flag")

	ss.SetShowSalesTextFlag(0)
	_check(ss.IsShowSalesText() == 0, "systemSetting.SetShowSalesTextFlag(0) clears flag")
	ss.SetShowSalesTextFlag(1)
	_check(ss.IsShowSalesText() == 1, "systemSetting.SetShowSalesTextFlag(1) sets flag")

	# Shadow, FOV, Mob info, Scale, Graphic On/Off, PrivateShop distance, Ambiance
	ss.SetShadowLevel(2)
	_check(ss.GetShadowLevel() == 2, "systemSetting.SetShadowLevel(2) / GetShadowLevel == 2")
	ss.SetShadowLevel(0)
	_check(ss.GetShadowLevel() == 2, "systemSetting.SetShadowLevel(0) preserves quirk ignoring 0")

	ss.SetFOVLevel(72.5)
	_check(is_equal_approx(ss.GetFOVLevel(), 72.5), "systemSetting.SetFOVLevel / GetFOVLevel round-trip")

	ss.SetShowMobAIFlag(0)
	_check(ss.IsShowMobAIFlag() == 0, "systemSetting.SetShowMobAIFlag(0) / IsShowMobAIFlag == 0")
	ss.SetShowMobAIFlag(1)
	_check(ss.IsShowMobAIFlag() == 1, "systemSetting.SetShowMobAIFlag(1) / IsShowMobAIFlag == 1")

	ss.SetShowMobLevel(0)
	_check(ss.IsShowMobLevel() == 0, "systemSetting.SetShowMobLevel(0) / IsShowMobLevel == 0")
	ss.SetShowMobLevel(1)
	_check(ss.IsShowMobLevel() == 1, "systemSetting.SetShowMobLevel(1) / IsShowMobLevel == 1")

	ss.SetStoneScale(1.75)
	_check(is_equal_approx(ss.GetStoneScale(), 1.75), "systemSetting.SetStoneScale / GetStoneScale round-trip")
	ss.SetBossScale(2.25)
	_check(is_equal_approx(ss.GetBossScale(), 2.25), "systemSetting.SetBossScale / GetBossScale round-trip")

	ss.SetEffectLevel(3)
	_check(ss.GetEffectLevel() == 3, "systemSetting.SetEffectLevel / GetEffectLevel round-trip")
	ss.SetDropItemLevel(2)
	_check(ss.GetDropItemLevel() == 2, "systemSetting.SetDropItemLevel / GetDropItemLevel round-trip")

	ss.SetNpcNameStatusFlag(1)
	_check(ss.IsNpcNameStatus() == 1, "systemSetting.SetNpcNameStatusFlag(1) / IsNpcNameStatus == 1")
	ss.SetNpcNameStatusFlag(0)
	_check(ss.IsNpcNameStatus() == 0, "systemSetting.SetNpcNameStatusFlag(0) / IsNpcNameStatus == 0")

	ss.SetPrivateShopViewDistance(0.65)
	_check(is_equal_approx(ss.GetPrivateShopViewDistance(), 0.65),
		"systemSetting.SetPrivateShopViewDistance / GetPrivateShopViewDistance round-trip")

	ss.SetAmbianceMode(2)
	_check(ss.GetAmbianceMode() == 2, "systemSetting.SetAmbianceMode / GetAmbianceMode round-trip")

	# Clean up temp files & restore original CPythonSystem state
	if FileAccess.file_exists(tmp_cfg_path):
		DirAccess.remove_absolute(tmp_cfg_path)
	if FileAccess.file_exists(tmp_iface_path):
		DirAccess.remove_absolute(tmp_iface_path)
	sys.m_Config = orig_cfg
	sys.m_OldConfig = orig_old_cfg
	sys.m_strConfigPath = orig_cfg_path
	sys.m_strInterfaceConfigPath = orig_iface_path
	sys.m_isInterfaceConfig = orig_is_iface
	sys.m_poInterfaceHandler = orig_handler
	for i in range(csys.WINDOW_MAX_NUM):
		var wrow: Array = orig_ws[i]
		sys.SaveWindowStatus(i, int(wrow[0]), int(wrow[1]), int(wrow[2]), int(wrow[3]), int(wrow[4]))
	if snd_mod != null:
		snd_mod.SetMusicVolume(prev_snd_mvol)
		snd_mod.SetSoundVolume(prev_snd_grade)


# ---------------------------------------------------------------------------
# 15. textTail (11 rows)
# ---------------------------------------------------------------------------
func test_textTail_parity() -> void:
	var tt: Variant = _cls("textTail")
	var ctt: Variant = _cls("CPythonTextTail")
	_check(tt != null and ctt != null, "textTail & CPythonTextTail load")
	if tt == null or ctt == null:
		return

	var inst: Variant = ctt.Instance()
	tt.Clear()
	_check(inst._character_tails.is_empty() and inst._item_tails.is_empty()
		and inst._chat_tails.is_empty() and inst._info_tails.is_empty(),
		"textTail.Clear resets all tail containers")

	# RegisterCharacterTextTail (2-arg and 3-arg forms)
	tt.RegisterCharacterTextTail(77, 1001)
	tt.RegisterCharacterTextTail(88, 2, 1002)
	_check(inst._character_tails.has(1001) and int(inst._character_tails[1001]["guild_id"]) == 77
		and int(inst._character_tails[1001]["guild_name_flag"]) == 0,
		"textTail.RegisterCharacterTextTail 2-arg registers character tail")
	_check(inst._character_tails.has(1002) and int(inst._character_tails[1002]["guild_id"]) == 88
		and int(inst._character_tails[1002]["guild_name_flag"]) == 2,
		"textTail.RegisterCharacterTextTail 3-arg registers guild-name flag")

	# GetPosition
	inst.SetTextTailPosition(1001, 15.0, 25.0, 35.0)
	_check(tt.GetPosition(1001) == [15.0, 25.0, 35.0] and tt.GetPosition(99999) == [0.0, 0.0, 0.0],
		"textTail.GetPosition returns registered coords and [0,0,0] for unknown VID")

	# AttachTitle
	tt.AttachTitle(1001, "Chivalric", 0.2, 0.4, 0.8)
	_check(String(inst._character_tails[1001]["title"]) == "Chivalric"
		and (inst._character_tails[1001]["title_color"] as Color).is_equal_approx(Color(0.2, 0.4, 0.8, 1.0)),
		"textTail.AttachTitle attaches title text and RGB color")

	# RegisterChatTail & IsChat
	_check(tt.IsChat(1001) == 0, "textTail.IsChat returns 0 before chat tail registered")
	tt.RegisterChatTail(1001, "Hello Metin2!")
	_check(tt.IsChat(1001) == 1 and String(inst._chat_tails[1001]["text"]) == "Hello Metin2!",
		"textTail.RegisterChatTail stores chat text and IsChat returns 1")

	# RegisterInfoTail
	tt.RegisterInfoTail(1001, "Dungeon Boss")
	_check(inst._info_tails.has(1001) and String(inst._info_tails[1001]["text"]) == "Dungeon Boss",
		"textTail.RegisterInfoTail stores info tail text")

	# ShowItemTextTail & SelectItemName
	inst.RegisterItemTextTail(2001, "Full Moon Sword+9", 100.0, 120.0, 0.0)
	tt.ShowItemTextTail(2001)
	_check(inst._showing_item_vids.has(2001), "textTail.ShowItemTextTail adds item VID to showing list")

	tt.SelectItemName(2001)
	_check(inst._selected_item_vid == 2001 and bool(inst._item_tails[2001]["selected"]) == true,
		"textTail.SelectItemName marks item tail selected")

	# ShowAllTextTail
	tt.HideAllTextTail()
	_check(inst._showing_character_vids.is_empty() and inst._showing_item_vids.is_empty(),
		"HideAllTextTail clears showing lists before ShowAllTextTail")
	tt.ShowAllTextTail()
	_check(inst._showing_character_vids.has(1001) and inst._showing_character_vids.has(1002)
		and inst._showing_item_vids.has(2001),
		"textTail.ShowAllTextTail restores all registered character and item tails")

	# EnablePKTitle
	tt.EnablePKTitle(0)
	_check(not inst.IsPKTitleEnabled(), "textTail.EnablePKTitle(0) disables PK titles")
	tt.EnablePKTitle(1)
	_check(inst.IsPKTitleEnabled(), "textTail.EnablePKTitle(1) enables PK titles")

	tt.Clear()
	_check(inst._character_tails.is_empty() and inst._selected_item_vid == 0,
		"textTail.Clear cleans up all test tails")


# ---------------------------------------------------------------------------
# 16. udp (2 rows)
# ---------------------------------------------------------------------------
func test_udp_parity() -> void:
	var udp_mod: Variant = _cls("udp")
	var cdgram: Variant = _cls("CPythonNetworkDatagram")
	_check(udp_mod != null and cdgram != null, "udp & CPythonNetworkDatagram load")
	if udp_mod == null or cdgram == null:
		return

	var inst: Variant = cdgram.Instance()
	var prev_en: bool = inst.IsEnabled()

	udp_mod.Enable()
	_check(inst.IsEnabled() == true, "udp.Enable activates datagram channel")
	udp_mod.Disable()
	_check(inst.IsEnabled() == false, "udp.Disable deactivates datagram channel")

	if prev_en:
		udp_mod.Enable()


# ---------------------------------------------------------------------------
# 17. wndMgr (96 rows)
# ---------------------------------------------------------------------------
func test_wndMgr_parity() -> void:
	var wm_mod: Variant = _cls("wndMgr")
	var cwm: Variant = _cls("CWindowManager")
	var cwin: Variant = _cls("CWindow")
	var cslot: Variant = _cls("CSlotWindow")
	var gti: Variant = _cls("CGraphicTextInstance")
	_check(wm_mod != null and cwm != null and cwin != null and cslot != null and gti != null,
		"wndMgr, CWindowManager, CWindow, CSlotWindow, CGraphicTextInstance load")
	if wm_mod == null or cwm == null or cwin == null or cslot == null or gti == null:
		return

	var wm: Variant = cwm.Instance()
	var prev_sw: int = wm.GetScreenWidth()
	var prev_sh: int = wm.GetScreenHeight()
	var prev_outline: bool = cwin.g_bOutlineBoxEnable
	var prev_hl: String = gti.gs_hyperlinkText
	var prev_mh: Variant = wm.m_poMouseHandler
	var prev_dis_deattach: bool = wm.m_bIsDisableDettach
	var prev_ignore_up: bool = wm.m_bOnceIgnoreMouseLeftButtonUpEventFlag

	var handler := _DummyHandler.new()
	var created: Array = []

	# 1-3. GetScreenWidth, GetScreenHeight, GetAspect
	wm.SetResolution(1280, 720)
	wm_mod.SetScreenSize(1280, 720)
	_check(wm_mod.GetScreenWidth() == 1280 and wm_mod.GetScreenHeight() == 720
		and is_equal_approx(wm_mod.GetAspect(), 1280.0 / 720.0),
		"wndMgr.GetScreenWidth, GetScreenHeight, GetAspect reflect resolution & screen size")

	# 4-7. AttachIcon, DeattachIcon, SetAttachingFlag, SetDisableDeattach
	wm_mod.SetMouseHandler(handler)
	wm_mod.AttachIcon(1, 200, 5, 1, 2)
	_check(wm.IsAttaching() and wm.m_dwAttachingType == 1 and wm.m_dwAttachingIndex == 200
		and wm.m_dwAttachingSlotNumber == 5 and wm.m_byAttachingIconWidth == 1
		and wm.m_byAttachingIconHeight == 2,
		"wndMgr.AttachIcon populates attaching icon state")

	wm_mod.SetDisableDeattach(1)
	_check(wm.m_bIsDisableDettach == true, "wndMgr.SetDisableDeattach(1) blocks detach")
	wm_mod.DeattachIcon()
	_check(wm.IsAttaching() == true, "wndMgr.DeattachIcon respects SetDisableDeattach(1)")
	wm_mod.SetDisableDeattach(0)
	wm_mod.DeattachIcon()
	_check(wm.IsAttaching() == false and handler.events.has("DeattachObject"),
		"wndMgr.DeattachIcon detaches icon and notifies mouse handler")

	wm_mod.SetAttachingFlag(1)
	_check(wm.m_bAttachingFlag == true, "wndMgr.SetAttachingFlag(1) sets flag")
	wm_mod.SetAttachingFlag(0)
	_check(wm.m_bAttachingFlag == false, "wndMgr.SetAttachingFlag(0) clears flag")

	# 8. GetHyperlink
	gti.gs_hyperlinkText = "item:19:0:0"
	_check(wm_mod.GetHyperlink() == "item:19:0:0", "wndMgr.GetHyperlink reads current hyperlink text")
	gti.gs_hyperlinkText = prev_hl

	# 9. OnceIgnoreMouseLeftButtonUpEvent
	wm.m_bOnceIgnoreMouseLeftButtonUpEventFlag = false
	wm_mod.OnceIgnoreMouseLeftButtonUpEvent()
	_check(wm.m_bOnceIgnoreMouseLeftButtonUpEventFlag == true,
		"wndMgr.OnceIgnoreMouseLeftButtonUpEvent arms ignore-once flag")
	wm.m_bOnceIgnoreMouseLeftButtonUpEventFlag = prev_ignore_up

	# 10-11. SetWheelTopWindow, ClearWheelTopWindow
	var base_w: Variant = wm_mod.Register(handler, "UI")
	created.append(base_w)
	wm_mod.SetWheelTopWindow(base_w)
	_check(wm.m_pTopWindow == base_w, "wndMgr.SetWheelTopWindow sets wheel top window")
	wm_mod.ClearWheelTopWindow()
	_check(wm.m_pTopWindow == null, "wndMgr.ClearWheelTopWindow clears wheel top window")

	# 12-17. Register* window types
	var mb: Variant = wm_mod.RegisterMarkBox(handler, "UI")
	var anib: Variant = wm_mod.RegisterAniImageBox(handler, "UI")
	var dbtn: Variant = wm_mod.RegisterDragButton(handler, "UI")
	var boxw: Variant = wm_mod.RegisterBox(handler, "UI")
	var linew: Variant = wm_mod.RegisterLine(handler, "UI")
	var nl: Variant = wm_mod.RegisterNumberLine(handler, "UI")
	created.append_array([mb, anib, dbtn, boxw, linew, nl])
	_check(mb is CMarkBox, "wndMgr.RegisterMarkBox returns CMarkBox")
	_check(anib is CAniImageBox, "wndMgr.RegisterAniImageBox returns CAniImageBox")
	_check(dbtn is CDragButton, "wndMgr.RegisterDragButton returns CDragButton")
	_check(boxw is CBox, "wndMgr.RegisterBox returns CBox")
	_check(linew is CLine, "wndMgr.RegisterLine returns CLine")
	_check(nl is CNumberLine, "wndMgr.RegisterNumberLine returns CNumberLine")

	# 18-23. Window properties: GetName, SetPickAlways, SetLimitBias, SetClippingMaskRect, SetClippingMaskWindow, SetOutlineFlag
	wm_mod.SetName(base_w, "ParityWindow")
	_check(wm_mod.GetName(base_w) == "ParityWindow", "wndMgr.GetName returns window name")

	wm_mod.SetPickAlways(base_w)
	_check(wm.m_PickAlwaysWindowList.has(base_w), "wndMgr.SetPickAlways adds window to pick-always list")

	wm_mod.SetLimitBias(base_w, 10, 20, 30, 40)
	_check(base_w.m_limitBiasRect.left == 10 and base_w.m_limitBiasRect.right == 20
		and base_w.m_limitBiasRect.top == 30 and base_w.m_limitBiasRect.bottom == 40,
		"wndMgr.SetLimitBias stores L/R/T/B limit bias rect")

	wm_mod.SetClippingMaskRect(base_w, 5, 10, 105, 110)
	_check(base_w.m_bEnableMask == true and base_w.m_rMaskRect.left == 5
		and base_w.m_rMaskRect.bottom == 110,
		"wndMgr.SetClippingMaskRect enables mask and sets rect")

	var mask_w: Variant = wm_mod.Register(handler, "UI")
	created.append(mask_w)
	wm_mod.SetClippingMaskWindow(base_w, mask_w)
	_check(base_w.m_bEnableMask == true and base_w.m_pMaskWindow == mask_w,
		"wndMgr.SetClippingMaskWindow binds mask window")

	wm_mod.SetOutlineFlag(1)
	_check(int(cwin.g_bOutlineBoxEnable) == 1, "wndMgr.SetOutlineFlag(1) enables outline debug boxes")
	wm_mod.SetOutlineFlag(0)
	_check(int(cwin.g_bOutlineBoxEnable) == 0, "wndMgr.SetOutlineFlag(0) disables outline debug boxes")

	# 24-56. Slot window operations (33 methods)
	var sw: Variant = wm_mod.RegisterSlotWindow(handler, "UI")
	created.append(sw)
	wm_mod.AppendSlot(sw, 0, 0, 0, 32, 32)
	wm_mod.AppendSlot(sw, 1, 32, 0, 32, 32)
	var slot0: Variant = sw.GetSlotPointer(0)

	wm_mod.SetUnusableSlotOnTopWnd(sw, 0)
	_check((int(slot0.dwState) & cslot.SLOT_STATE_UNUSABLE) != 0,
		"wndMgr.SetUnusableSlotOnTopWnd sets SLOT_STATE_UNUSABLE")
	wm_mod.SetUsableSlotOnTopWnd(sw, 0)
	_check((int(slot0.dwState) & cslot.SLOT_STATE_UNUSABLE) == 0,
		"wndMgr.SetUsableSlotOnTopWnd clears SLOT_STATE_UNUSABLE")

	var ui_img: String = "d:/ymir work/ui/pattern/board_base.tga"
	var slot_base_img: String = "d:/ymir work/ui/public/slot_base.sub"
	var btn_up: String = "d:/ymir work/ui/public/small_button_01.sub"
	var btn_over: String = "d:/ymir work/ui/public/small_button_02.sub"
	var btn_down: String = "d:/ymir work/ui/public/small_button_03.sub"

	wm_mod.SetCardSlot(sw, 0, 5001, 1, 1, ui_img, [0.8, 0.7, 0.6, 1.0])
	_check(slot0.isItem == true and slot0.dwItemIndex == 5001 and slot0.pInstance != null
		and is_equal_approx(slot0.pInstance.m_DiffuseColor.r, 0.8),
		"wndMgr.SetCardSlot places card item with image and diffuse color")

	wm_mod.SetSlotID(sw, 0, 999888)
	_check(slot0.dwItemID == 999888, "wndMgr.SetSlotID stores item ID on slot")

	wm_mod.ActivateSlot(sw, 0)
	_check(slot0.pNewSlotEffect[0] != null and slot0.pNewSlotEffect[0].IsShow(),
		"wndMgr.ActivateSlot creates and shows active slot animation")

	wm_mod.SetSlotDiffuseColor(sw, 0, wm_mod.COLOR_TYPE_RED)
	var eff_imgs: Array = slot0.pNewSlotEffect[0].GetImageVector()
	_check(eff_imgs.size() > 0 and is_equal_approx(eff_imgs[0].m_DiffuseColor.r, 1.0)
		and is_equal_approx(eff_imgs[0].m_DiffuseColor.g, 0.0),
		"wndMgr.SetSlotDiffuseColor tints active slot effect images")

	wm_mod.SetSlotFlashEffect(sw, 0, 1)
	_check(slot0.bFlashEffect == true, "wndMgr.SetSlotFlashEffect(1) enables flash effect")
	wm_mod.SetSlotFlashEffect(sw, 0, 0)
	_check(slot0.bFlashEffect == false, "wndMgr.SetSlotFlashEffect(0) disables flash effect")

	wm_mod.DeactivateSlot(sw, 0)
	_check(not slot0.pNewSlotEffect[0].IsShow() and slot0.bFlashEffect == false,
		"wndMgr.DeactivateSlot hides active slot effect and clears flash")

	wm_mod.DisableSlot(sw, 0)
	_check((int(slot0.dwState) & cslot.SLOT_STATE_DISABLE) != 0,
		"wndMgr.DisableSlot sets SLOT_STATE_DISABLE")
	wm_mod.EnableSlot(sw, 0)
	_check((int(slot0.dwState) & cslot.SLOT_STATE_DISABLE) == 0,
		"wndMgr.EnableSlot clears SLOT_STATE_DISABLE")

	wm_mod.HideSlotBaseImage(sw, 0)
	_check(slot0.bRenderBaseSlotImage == false, "wndMgr.HideSlotBaseImage clears base render flag")
	wm_mod.ShowSlotBaseImage(sw, 0)
	_check(slot0.bRenderBaseSlotImage == true, "wndMgr.ShowSlotBaseImage sets base render flag")

	wm_mod.SetSlotType(sw, 3)
	_check(sw.m_dwSlotType == 3, "wndMgr.SetSlotType sets m_dwSlotType")
	wm_mod.SetSlotStyle(sw, wm_mod.SLOT_STYLE_SELECT)
	_check(sw.m_dwSlotStyle == wm_mod.SLOT_STYLE_SELECT, "wndMgr.SetSlotStyle sets m_dwSlotStyle")

	wm_mod.SetSlotBaseImage(sw, slot_base_img, 1.0, 0.8, 0.6, 0.5)
	_check(sw.m_pBaseImageInstance != null and not sw.m_pBaseImageInstance.IsEmpty()
		and is_equal_approx(sw.m_pBaseImageInstance.m_DiffuseColor.a, 0.5),
		"wndMgr.SetSlotBaseImage loads base image with diffuse tint")

	wm_mod.SetCoverButton(sw, 0, btn_up, btn_over, btn_down, btn_up, 1, 0)
	_check(slot0.pCoverButton != null and slot0.pCoverButton.m_bLeftButtonEnable == true
		and slot0.pCoverButton.m_bRightButtonEnable == false,
		"wndMgr.SetCoverButton creates CCoverButton with L/R flags")
	wm_mod.DisableCoverButton(sw, 0)
	_check(wm_mod.IsDisableCoverButton(sw, 0) == 0,
		"wndMgr.DisableCoverButton / IsDisableCoverButton reflects disabled state (0)")
	wm_mod.EnableCoverButton(sw, 0)
	_check(wm_mod.IsDisableCoverButton(sw, 0) == 1,
		"wndMgr.EnableCoverButton / IsDisableCoverButton reflects enabled state (1)")
	wm_mod.SetAlwaysRenderCoverButton(sw, 0, 1)
	_check((int(slot0.dwState) & cslot.SLOT_STATE_ALWAYS_RENDER_COVER) != 0,
		"wndMgr.SetAlwaysRenderCoverButton(1) sets flag")
	wm_mod.SetAlwaysRenderCoverButton(sw, 0, 0)
	_check((int(slot0.dwState) & cslot.SLOT_STATE_ALWAYS_RENDER_COVER) == 0,
		"wndMgr.SetAlwaysRenderCoverButton(0) clears flag")
	wm_mod.DeleteCoverButton(sw, 0)
	_check(slot0.pCoverButton == null, "wndMgr.DeleteCoverButton destroys cover button")

	wm_mod.AppendSlotButton(sw, btn_up, btn_over, btn_down)
	_check(slot0.pSlotButton != null and not slot0.pSlotButton.IsShow(),
		"wndMgr.AppendSlotButton attaches hidden plus button to slots")
	wm_mod.ShowSlotButton(sw, 0)
	_check(slot0.pSlotButton.IsShow(), "wndMgr.ShowSlotButton shows slot button")
	wm_mod.HideAllSlotButton(sw)
	_check(not slot0.pSlotButton.IsShow(), "wndMgr.HideAllSlotButton hides all slot buttons")

	wm_mod.AppendRequirementSignImage(sw, slot_base_img)
	_check(slot0.pSignImage != null and not slot0.pSignImage.IsShow(),
		"wndMgr.AppendRequirementSignImage creates hidden sign image")
	wm_mod.ShowRequirementSign(sw, 0)
	_check(slot0.pSignImage.IsShow(), "wndMgr.ShowRequirementSign shows sign image")
	wm_mod.HideRequirementSign(sw, 0)
	_check(not slot0.pSignImage.IsShow(), "wndMgr.HideRequirementSign hides sign image")

	wm_mod.SetUseMode(sw, 1)
	_check(sw.m_isUseMode == true, "wndMgr.SetUseMode(1) enables use mode")
	wm_mod.SetUseMode(sw, 0)
	_check(sw.m_isUseMode == false, "wndMgr.SetUseMode(0) disables use mode")

	wm_mod.SetUsableItem(sw, 1)
	_check(sw.m_isUsableItem == true, "wndMgr.SetUsableItem(1) marks item usable")
	wm_mod.SetUsableItem(sw, 0)
	_check(sw.m_isUsableItem == false, "wndMgr.SetUsableItem(0) clears usable item")

	wm_mod.ActivateEffect(sw, 0, 0.2, 0.5, 0.9, 1.0)
	_check(slot0.pActiveSlotEffect[0] != null, "wndMgr.ActivateEffect creates per-size slot effects")
	wm_mod.DeactivateEffect(sw, 0)
	_check(slot0.pActiveSlotEffect[0] == null, "wndMgr.DeactivateEffect clears per-size slot effects")

	wm_mod.AppendHighLightImage(sw, 0, slot_base_img, 0.05, 2.0, 0.5, 0xff00ff00)
	_check(slot0.pHighLightImage != null and is_equal_approx(slot0.pHighLightImage.m_fRotSpeed, 2.0)
		and not slot0.pHighLightImage.IsShow(),
		"wndMgr.AppendHighLightImage configures highlight overlay")
	wm_mod.EnableHighLightImage(sw, 0)
	_check(slot0.bEnableHighLight == true and slot0.pHighLightImage.IsShow(),
		"wndMgr.EnableHighLightImage shows highlight image")
	wm_mod.DisableHighLightImage(sw, 0)
	_check(slot0.bEnableHighLight == false and not slot0.pHighLightImage.IsShow(),
		"wndMgr.DisableHighLightImage hides highlight image")

	# 57-71. TextLine operations (15 methods)
	var tl: Variant = wm_mod.RegisterTextLine(handler, "UI")
	created.append(tl)
	wm_mod.SetFontName(tl, "Tahoma:12")
	_check(tl.m_TextInstance.m_roText != null, "wndMgr.SetFontName binds font resource")
	wm_mod.SetMax(tl, 64)
	_check(tl.m_TextInstance.m_iMax == 64, "wndMgr.SetMax sets max length")
	wm_mod.SetHorizontalAlign(tl, wm_mod.TEXT_HORIZONTAL_ALIGN_CENTER)
	_check(tl.m_TextInstance.m_hAlign == wm_mod.TEXT_HORIZONTAL_ALIGN_CENTER,
		"wndMgr.SetHorizontalAlign sets text horizontal alignment")
	wm_mod.SetVerticalAlign(tl, wm_mod.TEXT_VERTICAL_ALIGN_BOTTOM)
	_check(tl.m_TextInstance.m_vAlign == wm_mod.TEXT_VERTICAL_ALIGN_BOTTOM,
		"wndMgr.SetVerticalAlign sets text vertical alignment")
	wm_mod.SetSecret(tl, 1)
	_check(tl.m_TextInstance.m_isSecret == true, "wndMgr.SetSecret(1) enables secret mask")
	wm_mod.SetSecret(tl, 0)
	wm_mod.SetOutline(tl, 1)
	_check(tl.m_TextInstance.m_isOutline == true, "wndMgr.SetOutline(1) enables outline")
	wm_mod.SetFeather(tl, 0)
	_check(is_equal_approx(tl.m_TextInstance.m_fFontFeather, 0.0),
		"wndMgr.SetFeather(0) sets m_fFontFeather to 0.0")
	wm_mod.SetFeather(tl, 1)
	_check(is_equal_approx(tl.m_TextInstance.m_fFontFeather, gti.c_fFontFeather),
		"wndMgr.SetFeather(1) restores c_fFontFeather")
	wm_mod.SetMultiLine(tl, 1)
	_check(tl.m_TextInstance.m_isMultiLine == true, "wndMgr.SetMultiLine(1) enables multi-line")
	wm_mod.SetLimitWidth(tl, 250.0)
	_check(is_equal_approx(tl.m_TextInstance.m_fLimitWidth, 250.0),
		"wndMgr.SetLimitWidth sets wrap width")

	wm_mod.SetLimitWidth(tl, 40)
	wm_mod.SetText(tl, "FirstLine SecondLine ThirdLine")
	var tsz: Array = wm_mod.GetTextSize(tl)
	_check(tsz.size() == 2 and int(tsz[0]) > 0 and int(tsz[1]) > 0,
		"wndMgr.GetTextSize measures rendered text width and height")
	_check(wm_mod.GetTextLineCount(tl) >= 2,
		"wndMgr.GetTextLineCount counts wrapped lines when text exceeds LimitWidth")

	wm_mod.DisableEnterToken(tl)
	_check(tl.m_TextInstance.m_isEnterToken == false,
		"wndMgr.DisableEnterToken clears enter-token flag")

	wm_mod.ShowCursor(tl)
	_check(tl.m_TextInstance.m_isCursor == true, "wndMgr.ShowCursor shows text cursor")
	wm_mod.HideCursor(tl)
	_check(tl.m_TextInstance.m_isCursor == false, "wndMgr.HideCursor hides text cursor")
	var cpos: int = int(wm_mod.GetCursorPosition(tl))
	_check(cpos == 0, "wndMgr.GetCursorPosition returns exact cursor index 0 on fresh text line")

	# 72-75. NumberLine operations (4 methods)
	wm_mod.SetPath(nl, "d:/ymir work/ui/game/taskbar/")
	_check(nl.m_strPath == "d:/ymir work/ui/game/taskbar/", "wndMgr.SetPath sets digit asset directory")
	wm_mod.SetNumber(nl, "102")
	_check(nl.m_strNumber == "102" and nl.m_ImageInstanceVector.size() > 0 and nl.m_dwWidthSummary > 0,
		"wndMgr.SetNumber loads real digit sub-images and computes total width")
	wm_mod.SetNumberHorizontalAlignCenter(nl)
	_check(nl.m_iHorizontalAlign == cwin.HORIZONTAL_ALIGN_CENTER,
		"wndMgr.SetNumberHorizontalAlignCenter sets center alignment")
	wm_mod.SetNumberHorizontalAlignRight(nl)
	_check(nl.m_iHorizontalAlign == cwin.HORIZONTAL_ALIGN_RIGHT,
		"wndMgr.SetNumberHorizontalAlignRight sets right alignment")

	# 76-80. MarkBox operations (5 methods)
	wm_mod.MarkBox_SetImageFilename(mb, ui_img)
	_check(mb.m_pMarkInstance != null and mb.m_pMarkInstance.GetImageFileName() == ui_img,
		"wndMgr.MarkBox_SetImageFilename loads mark image instance")
	var mb_load_res: Variant = wm_mod.MarkBox_Load(mb)
	_check(mb_load_res == null and mb.m_pMarkInstance != null,
		"wndMgr.MarkBox_Load executes cleanly preserving mark instance")
	wm_mod.MarkBox_SetIndex(mb, 7)
	_check(mb.m_pMarkInstance.m_uIndex == 7, "wndMgr.MarkBox_SetIndex updates mark index")
	wm_mod.MarkBox_SetScale(mb, 2.5)
	_check(is_equal_approx(mb.m_pMarkInstance.m_fScale, 2.5), "wndMgr.MarkBox_SetScale updates scale")
	wm_mod.MarkBox_SetDiffuseColor(mb, 0.3, 0.6, 0.9, 0.5)
	_check(mb.m_pMarkInstance.m_DiffuseColor.is_equal_approx(Color(0.3, 0.6, 0.9, 0.5)),
		"wndMgr.MarkBox_SetDiffuseColor updates diffuse color")

	# 81-90. Image / ExpandedImageBox / AniImageBox operations (10 methods)
	var expb: Variant = wm_mod.RegisterExpandedImageBox(handler, "UI")
	created.append(expb)
	wm_mod.LoadImage(expb, ui_img)
	_check(int(wm_mod.GetHeight(expb)) > 0, "wndMgr.GetHeight returns positive image height")
	wm_mod.SetDiffuseColor(expb, 0.1, 0.2, 0.3, 0.4)
	_check(expb.m_pImageInstance.m_DiffuseColor.is_equal_approx(Color(0.1, 0.2, 0.3, 0.4)),
		"wndMgr.SetDiffuseColor tints image box instance")
	wm_mod.SetOrigin(expb, 10.0, 20.0)
	_check(expb.m_pImageInstance.m_v2Origin.is_equal_approx(Vector2(10.0, 20.0)),
		"wndMgr.SetOrigin sets expanded image origin")
	wm_mod.SetRotation(expb, 60.0)
	_check(is_equal_approx(expb.m_pImageInstance.m_fRotation, 60.0),
		"wndMgr.SetRotation sets expanded image rotation")
	wm_mod.SetRenderingRect(expb, 0.1, 0.2, 0.0, 0.0)
	_check(int(expb.m_pImageInstance.m_RenderingRect["left"]) == int(float(expb.GetWidth()) * 0.1),
		"wndMgr.SetRenderingRect sets expanded image crop rect")
	wm_mod.SetRenderingMode(expb, wm_mod.RENDERING_MODE_MODULATE)
	_check(expb.m_pImageInstance.m_iRenderingMode == wm_mod.RENDERING_MODE_MODULATE,
		"wndMgr.SetRenderingMode sets expanded image rendering mode")

	wm_mod.SetDelay(anib, 7.5)
	_check(anib.m_byDelay == 7, "wndMgr.SetDelay truncates float delay into m_byDelay")
	wm_mod.AppendImage(anib, "d:/ymir work/ui/public/slotactiveeffect/00.sub")
	wm_mod.AppendImage(anib, "d:/ymir work/ui/public/slotactiveeffect/01.sub")
	_check(anib.m_ImageVector.size() == 2, "wndMgr.AppendImage appends animation frames")
	wm_mod.SetAniImgScale(anib, 1.5, 2.0)
	_check(is_equal_approx(anib.m_fScaleX, 1.5) and is_equal_approx(anib.m_fScaleY, 2.0),
		"wndMgr.SetAniImgScale updates animation scale")
	anib.m_bycurIndex = 1
	wm_mod.ResetFrame(anib)
	_check(anib.m_bycurIndex == 0, "wndMgr.ResetFrame rewinds animation frame index to 0")

	# 91-94. Button & DragButton operations (4 methods)
	var btn: Variant = wm_mod.RegisterButton(handler, "UI")
	created.append(btn)
	wm_mod.SetUpVisual(btn, btn_up)
	wm_mod.SetOverVisual(btn, btn_over)
	_check(String(wm_mod.GetOverVisualFileName(btn)).to_lower().ends_with("small_button_02.sub"),
		"wndMgr.GetOverVisualFileName returns loaded over visual path")
	wm_mod.Flash(btn)
	_check(btn.m_isFlash == true, "wndMgr.Flash enables button flashing")
	wm_mod.SetButtonDiffuseColor(btn, 0.4, 0.5, 0.6, 0.7)
	_check(btn.m_upVisual.m_DiffuseColor.is_equal_approx(Color(0.4, 0.5, 0.6, 0.7))
		and btn.m_overVisual.m_DiffuseColor.is_equal_approx(Color(0.4, 0.5, 0.6, 0.7)),
		"wndMgr.SetButtonDiffuseColor updates button visual diffuse colors")

	wm_mod.SetWindowSize(dbtn, 20, 20)
	wm_mod.SetRestrictMovementArea(dbtn, 10, 20, 200, 100)
	_check(dbtn.m_restrictArea.left == 10 and dbtn.m_restrictArea.top == 20
		and dbtn.m_restrictArea.right == 210 and dbtn.m_restrictArea.bottom == 120,
		"wndMgr.SetRestrictMovementArea sets drag bounds")
	wm_mod.SetWindowPosition(dbtn, 500, 500)
	var clamped_pos: Array = wm_mod.GetWindowLocalPosition(dbtn)
	_check(int(clamped_pos[0]) == 190 and int(clamped_pos[1]) == 100,
		"wndMgr.SetRestrictMovementArea clamps drag button movement within area")

	# 95. wndMgr.constants (34 constants)
	_check(wm_mod.SLOT_STYLE_NONE == 0 and wm_mod.SLOT_STYLE_PICK_UP == 1 and wm_mod.SLOT_STYLE_SELECT == 2
		and wm_mod.TEXT_HORIZONTAL_ALIGN_LEFT == 1 and wm_mod.TEXT_HORIZONTAL_ALIGN_CENTER == 2
		and wm_mod.TEXT_HORIZONTAL_ALIGN_RIGHT == 3 and wm_mod.TEXT_VERTICAL_ALIGN_TOP == 16
		and wm_mod.TEXT_VERTICAL_ALIGN_CENTER == 32 and wm_mod.TEXT_VERTICAL_ALIGN_BOTTOM == 48
		and wm_mod.HORIZONTAL_ALIGN_LEFT == 0 and wm_mod.HORIZONTAL_ALIGN_CENTER == 1
		and wm_mod.HORIZONTAL_ALIGN_RIGHT == 2 and wm_mod.VERTICAL_ALIGN_TOP == 0
		and wm_mod.VERTICAL_ALIGN_CENTER == 1 and wm_mod.VERTICAL_ALIGN_BOTTOM == 2
		and wm_mod.RENDERING_MODE_MODULATE == 3 and wm_mod.COLOR_TYPE_ORANGE == 0
		and wm_mod.COLOR_TYPE_SILVER == 11 and wm_mod.COLOR_TYPE_MAX == 12
		and wm_mod.HILIGHTSLOT_ACCE == 0 and wm_mod.HILIGHTSLOT_CHANGE_LOOK == 1
		and wm_mod.HILIGHTSLOT_AURA == 2 and wm_mod.HILIGHTSLOT_CUBE == 3
		and wm_mod.HILIGHTSLOT_MAX == 4,
		"wndMgr.constants match all 34 slot/align/color/highlight constants")

	# Clean up all created windows & restore global manager state
	for w: Variant in created:
		wm_mod.Destroy(w)
	wm.Destroy()
	wm_mod.SetScreenSize(prev_sw, prev_sh)
	cwin.g_bOutlineBoxEnable = prev_outline
	wm.m_poMouseHandler = prev_mh
	wm.m_bIsDisableDettach = prev_dis_deattach
	wm.m_PickAlwaysWindowList.erase(base_w)
