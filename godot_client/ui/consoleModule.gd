class_name consoleModule
## Port of `client/root/consolemodule.py` (godot_client/PORTING.md).


# consolemodule.py:18 Console
class Console extends RefCounted:
	var dirNameList: Array = []
	var fileNameList: Array = []
	var output = null
	var curPathName: String = "D:\\Ymir Work\\"
	var collision: int = 0
	var bgPartDict: Dictionary = {}
	var bgSortDict: Dictionary = {}
	var game_ref = null

	# consolemodule.py:19 Console.__init__
	func _init(p_output) -> void:
		self.output = p_output
		var bg = background
		self.bgPartDict = {
			"terrain": bg.PART_TERRAIN,
			"object": bg.PART_OBJECT,
			"cloud": bg.PART_CLOUD,
			"tree": bg.PART_TREE,
			"water": bg.PART_WATER,
			"sky": bg.PART_SKY,
		}
		self.bgSortDict = {
			"distance": bg.DISTANCE_SORT,
			"texture": bg.TEXTURE_SORT,
		}

	# consolemodule.py:43 Console.Close
	func Close() -> void:
		self.output = null

	# consolemodule.py:46 Console.BindGameClass
	func BindGameClass(g) -> void:
		self.game_ref = g

	# consolemodule.py:49 Console.Exit
	func Exit() -> void:
		app.Exit()

	# consolemodule.py:53 Console.EnablePerformanceTime
	func EnablePerformanceTime(mode, isEnable) -> void:
		app.EnablePerformanceTime(mode, int(isEnable))

	# consolemodule.py:56 Console.ReloadLocale
	func ReloadLocale() -> void:
		localeInfo.reload()
		uiScriptLocale.reload()
		self.Print("RELOAD LOCALE")

	# consolemodule.py:62 Console.ReloadDevel
	func ReloadDevel() -> void:
		self.Print("ReloadGuild")
		self.Print("ReloadInventory")

	# consolemodule.py:72 Console.ShowPerformanceInfo
	func ShowPerformanceInfo() -> void:
		var a = app
		self.Print(str(a.GetInfo(a.INFO_ACTOR)))
		self.Print(str(a.GetInfo(a.INFO_ITEM)))
		self.Print(str(a.GetInfo(a.INFO_EFFECT)))
		self.Print(str(a.GetInfo(a.INFO_TEXTTAIL)))

	# consolemodule.py:79 Console.Disconnect
	func Disconnect() -> void:
		# Defect (latent): `net.SendStrangePacket` is undefined in Reference client (PythonNetworkStreamModule.cpp).
		net.Disconnect()

	# consolemodule.py:83 Console.ToggleActorDirectionLine
	func ToggleActorDirectionLine() -> void:
		chrmgr.ToggleDirectionLine()

	# consolemodule.py:87 Console.RegisterCharacterEffect
	func RegisterCharacterEffect(effectType, effectFileName: String) -> void:
		if effectFileName.is_valid_int():
			effectFileName = self.GetFileName(int(effectFileName))
		var full_path := self.GetFullPathName(effectFileName)
		# Defect (latent): `chrmgr.EFFECT_STATE` is undefined in Reference client (PythonCharacterManagerModule.cpp).
		chrmgr.RegisterEffect(int(effectType), "", full_path)
		self.Print("effect state %d: %s" % [int(effectType), full_path])

	# consolemodule.py:96 Console.SetCharacterAffect
	func SetCharacterAffect(affectType, isVisible) -> void:
		chrmgr.SetAffect(-1, int(affectType), int(isVisible))
		self.Print("affect set %d: %d" % [int(affectType), int(isVisible)])

	# consolemodule.py:101 Console.SetCharacterEmoticon
	func SetCharacterEmoticon(EmoticonNum) -> void:
		chrmgr.SetEmoticon(-1, int(EmoticonNum))
		# Defect: consolemodule.py:104 referenced undefined `isVisible`.
		self.Print("Emoticon %d" % int(EmoticonNum))

	# consolemodule.py:106 Console.ShowPickedCharacterInfo
	func ShowPickedCharacterInfo() -> void:
		var vid = chrmgr.GetPickedVID()
		var info = chrmgr.GetVIDInfo(vid)
		self.Print(str(info))

	# consolemodule.py:112 Console.ShowCharacterInfo
	func ShowCharacterInfo(arg: String) -> void:
		var vid := int(arg) if arg.is_valid_int() else 0
		var info = chrmgr.GetVIDInfo(vid)
		self.Print(str(info))

	# consolemodule.py:122 Console.SetWeaponTraceTexture
	func SetWeaponTraceTexture(arg: String) -> void:
		var textureFileName := self.GetFileName(int(arg)) if arg.is_valid_int() else arg
		chr.WeaponTraceSetTexture(textureFileName)

	# consolemodule.py:131 Console.SetAutoCameraRotationSpeed
	func SetAutoCameraRotationSpeed(arg) -> void:
		var spd := float(arg)
		player.SetAutoCameraRotationSpeed(spd)
		self.Print("Auto camera rotation speed: %f" % spd)

	# consolemodule.py:138 Console.SetWeaponTraceMode
	func SetWeaponTraceMode(mode = "") -> void:
		if str(mode).is_valid_int() and int(mode) != 0:
			chr.WeaponTraceUseTexture()
		else:
			chr.WeaponTraceUseAlpha()

	# consolemodule.py:145 Console.SetCollision
	func SetCollision(mode = "") -> void:
		if str(mode).is_valid_int():
			self.collision = int(mode)
		else:
			self.collision = 0 if self.collision else 1

	# consolemodule.py:152 Console.SetMovingSpeed
	func SetMovingSpeed(arg) -> void:
		chrmgr.SetMovingSpeed(int(arg))

	# consolemodule.py:156 Console.SetMusicVolume
	func SetMusicVolume(arg) -> void:
		snd.SetMusicVolume(float(arg))

	# consolemodule.py:160 Console.SetSoundVolume
	func SetSoundVolume(arg) -> void:
		snd.SetSoundVolume(int(arg))

	# consolemodule.py:164 Console.SetSoundScale
	func SetSoundScale(arg) -> void:
		snd.SetSoundScale(int(arg))

	# consolemodule.py:168 Console.SetAmbienceSoundScale
	func SetAmbienceSoundScale(arg) -> void:
		snd.SetAmbienceSoundScale(int(arg))

	# consolemodule.py:172 Console.SetCoolTime
	func SetCoolTime() -> void:
		var flag = player.ToggleCoolTime()
		self.Print("Cooltime will be applied" if flag else "Cooltime disabled")

	# consolemodule.py:180 Console.SetLevelLimit
	func SetLevelLimit() -> void:
		var flag = player.ToggleLevelLimit()
		self.Print("Level limit will be applied" if flag else "Level limit disabled")

	# consolemodule.py:188 Console.ShowCursor
	func ShowCursor() -> void:
		app.ShowCursor()

	# consolemodule.py:191 Console.HideCursor
	func HideCursor() -> void:
		app.HideCursor()

	# consolemodule.py:194 Console.Print
	func Print(msg: String) -> void:
		if self.output:
			self.output.Print(msg)

	# consolemodule.py:197 Console.RefreshPath
	func RefreshPath() -> void:
		self.SetPath(self.curPathName)

	# consolemodule.py:200 Console.SetPath
	func SetPath(newPathName: String) -> void:
		if not newPathName.ends_with("\\"):
			newPathName += "\\"
		var dir := DirAccess.open(newPathName)
		if dir == null:
			self.Print(newPathName + " Cannot find path")
			return
		var dirs: Array = []
		var files: Array = []
		dir.list_dir_begin()
		var entry := dir.get_next()
		while not entry.is_empty():
			if dir.current_is_dir():
				dirs.append(entry)
			else:
				files.append(entry)
			entry = dir.get_next()
		dir.list_dir_end()
		self.curPathName = newPathName
		self.dirNameList = dirs
		self.fileNameList = files
		self.ShowPath()

	# consolemodule.py:225 Console.GetPath
	func GetPath() -> String:
		return self.curPathName

	# consolemodule.py:228 Console.GetDirName
	func GetDirName(iDir: int) -> String:
		if iDir >= 0 and iDir < self.dirNameList.size():
			return self.dirNameList[iDir]
		return ""

	# consolemodule.py:235 Console.GetFileName
	func GetFileName(iFile: int) -> String:
		if iFile >= 0 and iFile < self.fileNameList.size():
			return self.fileNameList[iFile]
		return ""

	# consolemodule.py:242 Console.MoveParentPath
	func MoveParentPath() -> void:
		var newPathName := self.GetPath()
		var trimmed := newPathName.substr(0, newPathName.length() - 1) if newPathName.ends_with("\\") else newPathName
		var lastPos := trimmed.rfind("\\")
		if lastPos < 0:
			self.Print("Here is root")
			return
		self.SetPath(trimmed.substr(0, lastPos) + "\\")

	# consolemodule.py:259 Console.GetFullPathName
	func GetFullPathName(sPathName: String) -> String:
		var sParentPathName := self.GetPath()
		if not sParentPathName.ends_with("\\"):
			sParentPathName += "\\"
		return sParentPathName + sPathName

	# consolemodule.py:267 Console.MoveChildPath
	func MoveChildPath(directory: String) -> void:
		if directory.is_empty():
			self.Print("You need directory name or number")
			return
		if directory.is_valid_int():
			directory = self.GetDirName(int(directory))
		self.SetPath(self.GetFullPathName(directory))

	# consolemodule.py:280 Console.SetHitEffect
	func SetHitEffect(arg: String) -> void:
		var effectFileName := self.GetFileName(int(arg)) if arg.is_valid_int() else arg
		# Defect: consolemodule.py:287 misspelled effectFileName as EffectFileName.
		var full_path := self.GetFullPathName(effectFileName)
		chrmgr.RegisterEffect(chrmgr.EFFECT_HIT, "", full_path)
		self.Print("Hit effect: " + full_path)

	# consolemodule.py:292 Console.SetStunEffect
	func SetStunEffect(arg: String) -> void:
		var effectFileName := self.GetFileName(int(arg)) if arg.is_valid_int() else arg
		var full_path := self.GetFullPathName(effectFileName)
		chrmgr.RegisterEffect(chrmgr.EFFECT_STUN, "Bip01 Head", full_path)
		self.Print("Stun effect: " + full_path)

	# consolemodule.py:304 Console.SetDustEffect
	func SetDustEffect(arg: String) -> void:
		var effectFileName := self.GetFileName(int(arg)) if arg.is_valid_int() else arg
		var full_path := self.GetFullPathName(effectFileName)
		chrmgr.RegisterEffect(chrmgr.EFFECT_DUST, "", full_path)
		self.Print("Dirt effect: " + full_path)

	# consolemodule.py:316 Console.SetDustGap
	func SetDustGap(arg: String) -> void:
		if not arg.is_valid_int():
			self.Print("Dirt effect gap argument must be a number")
		else:
			var gap := int(arg)
			chrmgr.SetDustGap(gap)
			self.Print("Dirt effect gap: %d" % gap)

	# consolemodule.py:325 Console.ShowBackgroundPart
	func ShowBackgroundPart(arg: String) -> void:
		if self.bgPartDict.has(arg):
			background.SetVisiblePart(self.bgPartDict[arg], 1)
		else:
			self.Print("Unknown part: " + arg)

	# consolemodule.py:334 Console.HideBackgroundPart
	func HideBackgroundPart(arg: String) -> void:
		if self.bgPartDict.has(arg):
			background.SetVisiblePart(self.bgPartDict[arg], 0)
		else:
			self.Print("Unknown part: " + arg)

	# consolemodule.py:343 Console.SetShadowLevel
	func SetShadowLevel(arg: String) -> void:
		if not arg.is_valid_int():
			self.Print("Shadow setting must be a number")
		else:
			var level := int(arg)
			if level < 0 or level > 5:
				self.Print("Shadow level range is 0~5")
			else:
				background.SetShadowLevel(level)
				self.Print("Shadow level: %d" % level)

	# consolemodule.py:356 Console.SetSplatLimit
	func SetSplatLimit(arg: String) -> void:
		if not arg.is_valid_int():
			self.Print("Splat number limit must be a number")
		else:
			var limit := int(arg)
			background.SetSplatLimit(limit)
			self.Print("Splat number limit: %d" % limit)

	# consolemodule.py:366 Console.SelectViewDistanceNum
	func SelectViewDistanceNum(arg: String) -> void:
		if not arg.is_valid_int():
			self.Print("Enter between 0 to 4")
		else:
			var settingnum := int(arg)
			if settingnum < 0 or settingnum > 4:
				self.Print("View distance range is 0 to 4")
			else:
				background.SelectViewDistanceNum(settingnum)
				self.Print("View distance: %d" % settingnum)

	# consolemodule.py:380 Console.SetBGLoading
	func SetBGLoading(bBGLoading) -> void:
		var bResultBoolean := int(bBGLoading)
		if bResultBoolean != 0 and bResultBoolean != 1:
			self.Print("Enter 0 or 1")
		else:
			background.SetBGLoading(bResultBoolean)
			self.Print("Background loading: %d" % bResultBoolean)

	# consolemodule.py:390 Console.SetTerrainRenderSort
	func SetTerrainRenderSort(arg: String) -> void:
		if self.bgSortDict.has(arg):
			background.SetRenderSort(self.bgSortDict[arg])
		else:
			self.Print("Unknown part: " + arg)

	# consolemodule.py:399 Console.SetTransparentTree
	func SetTransparentTree(arg) -> void:
		background.SetTransparentTree(int(arg))

	# consolemodule.py:409 Console.WarpTest
	func WarpTest(warpX, warpY) -> void:
		var bg = background
		bg.Destroy()
		bg.Initialize()
		bg.WarpTest(int(warpX), int(warpY))
		bg.RegisterEnvironmentData(0, "d:/ymir work/environment/b3.msenv")
		bg.SetEnvironmentData(0)
		bg.SetShadowLevel(bg.SHADOW_ALL)

	# consolemodule.py:424 Console.ToggleDebugInfo
	func ToggleDebugInfo() -> void:
		net.ToggleGameDebugInfo()

	# consolemodule.py:428 Console.ShowPath
	func ShowPath() -> void:
		self.Print("Current path is " + self.GetPath())

	# consolemodule.py:432 Console.ShowList
	func ShowList() -> void:
		self.ShowDirList()
		self.ShowFileList()

	# consolemodule.py:437 Console.ShowDirList
	func ShowDirList() -> void:
		self.Print(self.GetPath() + " directories:")
		self.ShowNameList(self.dirNameList)
		self.Print("")

	# consolemodule.py:443 Console.ShowFileList
	func ShowFileList(file_filter: Array = []) -> void:
		self.Print(self.GetPath() + " files:")
		self.ShowNameList(self.fileNameList, file_filter)
		self.Print("")

	# consolemodule.py:449 Console.ShowEffectList
	func ShowEffectList() -> void:
		self.Print(self.GetPath() + " effects:")
		self.ShowNameList(self.fileNameList, ["mse"])
		self.Print("")

	# consolemodule.py:455 Console.ShowWeb
	func ShowWeb() -> void:
		if app.IsWebPageMode():
			app.HideWebPage()
		else:
			app.ShowWebPage("http://wiki.metin.co.kr/metin1help/01.htm", [0, 0, 320, 600])

	# consolemodule.py:462 Console.ShowUI
	func ShowUI() -> void:
		if self.game_ref:
			self.game_ref.CheckGameButton()
			self.game_ref.interface.ShowDefaultWindows()
			self.game_ref.interface.wndChat.Show()

	# consolemodule.py:468 Console.HideUI
	func HideUI() -> void:
		if self.game_ref:
			self.game_ref.interface.HideAllWindows()
			self.game_ref.interface.wndChat.Hide()

	# consolemodule.py:473 Console.SetCameraSpeed
	func SetCameraSpeed(percentage) -> void:
		app.SetCameraSpeed(int(percentage))

	# consolemodule.py:477 Console.SaveCameraSetting
	func SaveCameraSetting(filename: String) -> void:
		app.SaveCameraSetting(filename)

	# consolemodule.py:481 Console.LoadCameraSetting
	func LoadCameraSetting(filename: String) -> void:
		if not app.LoadCameraSetting(filename):
			self.Print("Could not load camera attribute")

	# consolemodule.py:486 Console.SetDefaultCamera
	func SetDefaultCamera() -> void:
		app.SetDefaultCamera()

	# consolemodule.py:490 Console.ShowClock
	func ShowClock(second) -> void:
		if self.game_ref:
			self.game_ref.ShowClock(int(second))

	# consolemodule.py:493 Console.HideClock
	func HideClock() -> void:
		if self.game_ref:
			self.game_ref.HideClock()

	# consolemodule.py:496 Console.ShowNotice
	func ShowNotice() -> void:
		app.SetVisibleNotice(true)
		self.Print("Show Notice")

	# consolemodule.py:500 Console.HideNotice
	func HideNotice() -> void:
		app.SetVisibleNotice(false)
		self.Print("Hide Notice")

	# consolemodule.py:504 Console.SetSight
	func SetSight(sight_range) -> void:
		app.SetSightRange(int(sight_range))

	# consolemodule.py:508 Console.SetComboType
	func SetComboType(combo_type) -> void:
		chr.testSetComboType(int(combo_type))

	# consolemodule.py:511 Console.SetSkillGroupFake
	func SetSkillGroupFake(index) -> void:
		net.SetSkillGroupFake(int(index))
		self.Print(" SetSkillGroupFake : %d" % int(index))

	# consolemodule.py:516 Console.SetEmpireLanguageMode
	func SetEmpireLanguageMode(mode) -> void:
		net.SetEmpireLanguageMode(int(mode))
		self.Print(" SetEmpireLanguageMode : %d" % int(mode))

	# consolemodule.py:520 Console.SetCharacterRenderModeTypeAdd
	func SetCharacterRenderModeTypeAdd(color: String) -> void:
		var vid = player.GetTargetVID()
		chr.testSetAddRenderMode(vid, color.hex_to_int())

	# consolemodule.py:525 Console.SetCharacterRenderModeTypeMod
	func SetCharacterRenderModeTypeMod(color: String) -> void:
		var vid = player.GetTargetVID()
		chr.testSetModulateRenderMode(vid, color.hex_to_int())

	# consolemodule.py:530 Console.SetCharacterRenderModeTypeAddRGB
	func SetCharacterRenderModeTypeAddRGB(r, g, b) -> void:
		var vid = player.GetTargetVID()
		chr.testSetAddRenderModeRGB(vid, float(r) / 255.0, float(g) / 255.0, float(b) / 255.0)

	# consolemodule.py:535 Console.SetCharacterRenderModeTypeModRGB
	func SetCharacterRenderModeTypeModRGB(r, g, b) -> void:
		var vid = player.GetTargetVID()
		chr.testSetModulateRenderModeRGB(vid, float(r) / 255.0, float(g) / 255.0, float(b) / 255.0)

	# consolemodule.py:540 Console.SetCharacterRenderModeSpecular
	func SetCharacterRenderModeSpecular(alpha) -> void:
		var vid = player.GetTargetVID()
		chr.testSetSpecularRenderMode(vid, 0, float(alpha))

	# consolemodule.py:545 Console.RestoreCharacterRenderModeType
	func RestoreCharacterRenderModeType() -> void:
		var vid = player.GetTargetVID()
		chr.testRestoreRenderMode(vid)

	# consolemodule.py:550 Console.ShowNameList
	func ShowNameList(lstsName: Array, lstsFilter = null) -> void:
		if lstsName.is_empty():
			self.Print("None")
			return
		var isFilter = lstsFilter != null and not lstsFilter.is_empty()
		var sLine := ""
		var iCol := 0
		var iName := 0
		for sName: String in lstsName:
			if isFilter:
				var iDotPos := sName.rfind(".")
				if iDotPos < 0:
					iName += 1
					continue
				if not (sName.substr(iDotPos + 1) in lstsFilter):
					iName += 1
					continue
			sLine += "%3d %-15s " % [iName, sName]
			if iCol > 4:
				iCol = 0
				self.Print(sLine)
				sLine = ""
			iCol += 1
			iName += 1
		if not sLine.is_empty():
			self.Print(sLine)


# consolemodule.py:589 ConsoleWindow
class ConsoleWindow extends "res://ui/ui/window.gd":
	const HEIGHT = 200
	const LINE_STEP = 15
	const MAX_LINE_COUNT = 50

	var BACK_GROUND_COLOR = 0
	var EDIT_LINE_COLOR = 0
	var BUTTON_COLOR = 0
	var TextList: Array = []
	var game_ref = null
	var console_obj = null
	var resizingButton = null
	var editLine = null
	var functionDict: Dictionary = {}
	var width: int = 0
	var height: int = 0
	var widthButton: int = 0
	var heightButton: int = 0
	var gx: int = 0
	var gy: int = 0
	var gxButton: int = 0
	var gyButton: int = 0
	var gxEditLine: int = 0
	var gyEditLine: int = 0

	# consolemodule.py:598 ConsoleEditLine
	class ConsoleEditLine extends "res://ui/ui/edit_line.gd":

		func _init() -> void:
			super()

		func SetReturnEvent(cb) -> void:
			self.eventReturn = cb

		func SetEscapeEvent(cb) -> void:
			self.eventEscape = cb

		func OnIMEReturn() -> bool:
			var text: String = str(self.GetText())
			if not text.is_empty():
				if self.eventReturn is Callable and self.eventReturn.is_valid():
					self.eventReturn.call(text)
			else:
				wndMgr.KillFocus()
				if self.eventEscape is Callable and self.eventEscape.is_valid():
					self.eventEscape.call()
			self.SetText("")
			return true

		func OnPressEscapeKey() -> bool:
			self.SetText("")
			wndMgr.KillFocus()
			if self.eventEscape is Callable and self.eventEscape.is_valid():
				self.eventEscape.call()
			return true

	# consolemodule.py:631 ResizingButton
	class ResizingButton extends "res://ui/ui/drag_button.gd":
		func _init() -> void:
			super()
			self.AddFlag("limit")
			self.AddFlag("restrict_x")

	# consolemodule.py:646 ConsoleWindow.__init__
	func _init() -> void:
		super()
		self.BACK_GROUND_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 0.5)
		self.EDIT_LINE_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 1.0)
		self.BUTTON_COLOR = grp.GenerateColor(1.0, 1.0, 1.0, 1.0)

		self.TextList = []
		self.console_obj = Console.new(self)

		self.resizingButton = ResizingButton.new()
		self.resizingButton.SetParent(self)
		self.resizingButton.SetSize(15, 15)
		self.resizingButton.SetPosition(100, 100)
		self.resizingButton.Show()

		self.editLine = ConsoleEditLine.new()
		self.editLine.SetParent(self)
		self.editLine.SetMax(100)
		self.editLine.SetFontName(str(localeInfo.Get("UI_DEF_FONT")))
		self.editLine.SetText("")
		self.editLine.Show()

		self.resizingButton.SetMoveEvent(self.UpdatePosition)
		self.editLine.SetReturnEvent(self.ProcessCommand)
		self.editLine.SetEscapeEvent(self.CloseWindow)

		self.UpdatePosition()
		self.functionDict = {}
		self.InitFunction()

	# consolemodule.py:680 ConsoleWindow.BindGameClass
	func BindGameClass(g) -> void:
		self.console_obj.BindGameClass(g)

	# consolemodule.py:683 ConsoleWindow.Close
	func Close() -> void:
		self.console_obj.Close()
		self.resizingButton = null
		self.editLine = null

	# consolemodule.py:688 ConsoleWindow.SetConsoleSize
	func SetConsoleSize(w: int, h: int) -> void:
		self.resizingButton.SetPosition(w - 20, h - 20)
		self.UpdatePosition()

	# consolemodule.py:692 ConsoleWindow.OnRender
	func OnRender() -> void:
		var g = grp
		g.SetColor(self.BACK_GROUND_COLOR)
		g.RenderBar(self.gx, self.gy, self.width, self.height)
		g.SetColor(self.EDIT_LINE_COLOR)
		g.RenderBar(self.gxEditLine - 2, self.gyEditLine - 3, self.width - 40, 17)
		g.SetColor(self.BUTTON_COLOR)
		g.RenderBar(self.gxButton - 2, self.gyButton - 3, self.widthButton, self.heightButton)

	# consolemodule.py:702 ConsoleWindow.UpdatePosition
	func UpdatePosition() -> void:
		self.width = self.GetWidth()
		self.height = self.GetHeight()
		self.widthButton = self.resizingButton.GetWidth()
		self.heightButton = self.resizingButton.GetHeight()
		var gp = self.GetGlobalPosition()
		self.gx = gp[0]
		self.gy = gp[1]
		var bp = self.resizingButton.GetGlobalPosition()
		self.gxButton = bp[0]
		self.gyButton = bp[1]

		self.SetSize(self.gxButton - self.gx + 20, self.gyButton - self.gy + 20)
		self.editLine.SetSize(self.width - 30, 16)
		self.editLine.SetPosition(7, self.height - 20)
		var ep = self.editLine.GetGlobalPosition()
		self.gxEditLine = ep[0]
		self.gyEditLine = ep[1]

		var yPosition := (self.height - 20) - LINE_STEP
		var itemCount := self.TextList.size()
		for i in range(itemCount):
			var line = self.TextList[itemCount - i - 1]
			line.SetPosition(10, yPosition)
			yPosition -= LINE_STEP
			if yPosition < 0:
				line.Hide()
			else:
				line.Show()

	# consolemodule.py:733 ConsoleWindow.OpenWindow
	func OpenWindow() -> void:
		self.editLine.SetFocus()
		self.Show()
		self.console_obj.RefreshPath()

	# consolemodule.py:740 ConsoleWindow.CloseWindow
	func CloseWindow() -> void:
		self.Hide()

	# consolemodule.py:744 ConsoleWindow.ProcessCommand
	func ProcessCommand(text: String) -> void:
		if text.begins_with("/"):
			net.SendChatPacket(text)
			return
		self.console_obj.Print(">> " + text)
		var lstsArg := text.strip_edges().split(" ", false)
		if lstsArg.is_empty():
			return
		var sCmd: String = lstsArg[0]
		if self.functionDict.has(sCmd):
			var fn: Callable = self.functionDict[sCmd]
			var args: Array = []
			for i in range(1, lstsArg.size()):
				args.append(lstsArg[i])
			fn.callv(args)
		elif sCmd == "help" or sCmd == "h":
			self.console_obj.Print("? : All commands list")
			self.console_obj.Print("h : Help for all commands")
		elif sCmd == "?":
			var keys := self.functionDict.keys()
			keys.sort()
			self.console_obj.ShowNameList(keys)

	# consolemodule.py:800 ConsoleWindow.InitFunction
	func InitFunction() -> void:
		var c = self.console_obj
		self.AddFunction("exit", c.Exit)
		self.AddFunction("mvol", c.SetMusicVolume)
		self.AddFunction("svol", c.SetSoundVolume)
		self.AddFunction("snds", c.SetSoundScale)
		self.AddFunction("asnds", c.SetAmbienceSoundScale)
		self.AddFunction("mspd", c.SetMovingSpeed)
		self.AddFunction("pwd", c.ShowPath)
		self.AddFunction("ls", c.ShowList)
		self.AddFunction("shadow", c.SetShadowLevel)
		self.AddFunction("splat", c.SetSplatLimit)
		self.AddFunction("distance", c.SelectViewDistanceNum)
		self.AddFunction("bgloading", c.SetBGLoading)
		self.AddFunction("terrainrender", c.SetTerrainRenderSort)
		self.AddFunction("transtree", c.SetTransparentTree)
		self.AddFunction("stune", c.SetStunEffect)
		self.AddFunction("duste", c.SetDustEffect)
		self.AddFunction("dustt", c.SetDustGap)
		self.AddFunction("hite", c.SetHitEffect)
		self.AddFunction("cd", c.MoveChildPath)
		self.AddFunction("up", c.MoveParentPath)
		self.AddFunction("lsd", c.ShowDirList)
		self.AddFunction("lsf", c.ShowFileList)
		self.AddFunction("lse", c.ShowEffectList)
		self.AddFunction("show", c.ShowBackgroundPart)
		self.AddFunction("hide", c.HideBackgroundPart)
		self.AddFunction("debuginfo", c.ToggleDebugInfo)
		self.AddFunction("collision", c.SetCollision)
		self.AddFunction("colli", c.SetCollision)
		self.AddFunction("wtt", c.SetWeaponTraceTexture)
		self.AddFunction("wtm", c.SetWeaponTraceMode)
		self.AddFunction("disconnect", c.Disconnect)
		self.AddFunction("autorot", c.SetAutoCameraRotationSpeed)
		self.AddFunction("dirline", c.ToggleActorDirectionLine)
		self.AddFunction("pickc", c.ShowPickedCharacterInfo)
		self.AddFunction("infoc", c.ShowCharacterInfo)
		self.AddFunction("regchre", c.RegisterCharacterEffect)
		self.AddFunction("setchra", c.SetCharacterAffect)
		self.AddFunction("emoticon", c.SetCharacterEmoticon)
		self.AddFunction("perfinfo", c.ShowPerformanceInfo)
		self.AddFunction("reload_locale", c.ReloadLocale)
		self.AddFunction("re", c.ReloadDevel)
		self.AddFunction("perftime", c.EnablePerformanceTime)
		self.AddFunction("cooltime", c.SetCoolTime)
		self.AddFunction("levellimit", c.SetLevelLimit)
		self.AddFunction("showcursor", c.ShowCursor)
		self.AddFunction("hidecursor", c.HideCursor)
		self.AddFunction("warp", c.WarpTest)
		self.AddFunction("web", c.ShowWeb)
		self.AddFunction("showui", c.ShowUI)
		self.AddFunction("hideui", c.HideUI)
		self.AddFunction("setcspd", c.SetCameraSpeed)
		self.AddFunction("savecmr", c.SaveCameraSetting)
		self.AddFunction("loadcmr", c.LoadCameraSetting)
		self.AddFunction("setdefcmr", c.SetDefaultCamera)
		self.AddFunction("showclock", c.ShowClock)
		self.AddFunction("hideclock", c.HideClock)
		self.AddFunction("setsight", c.SetSight)
		self.AddFunction("setcombotype", c.SetComboType)
		self.AddFunction("setsk_fake", c.SetSkillGroupFake)
		self.AddFunction("trans", c.SetEmpireLanguageMode)
		self.AddFunction("shownotice", c.ShowNotice)
		self.AddFunction("hidenotice", c.HideNotice)
		self.AddFunction("setrmadd", c.SetCharacterRenderModeTypeAdd)
		self.AddFunction("setrmmod", c.SetCharacterRenderModeTypeMod)
		self.AddFunction("setrmaddrgb", c.SetCharacterRenderModeTypeAddRGB)
		self.AddFunction("setrmmodrgb", c.SetCharacterRenderModeTypeModRGB)
		self.AddFunction("setspec", c.SetCharacterRenderModeSpecular)
		self.AddFunction("restorerm", c.RestoreCharacterRenderModeType)

	# consolemodule.py:887 ConsoleWindow.AddFunction
	func AddFunction(cmd: String, fn: Callable) -> void:
		self.functionDict[cmd] = fn

	# consolemodule.py:890 ConsoleWindow.Print
	func Print(text: String) -> void:
		var line = ui.TextLine_.new()
		line.SetParent(self)
		line.SetFontName(str(localeInfo.Get("UI_DEF_FONT")))
		line.Show()
		line.SetText(text)
		self.TextList.append(line)
		var count := self.TextList.size()
		if count > MAX_LINE_COUNT:
			for _i in range(count - MAX_LINE_COUNT):
				self.TextList.pop_front()
		self.UpdatePosition()
