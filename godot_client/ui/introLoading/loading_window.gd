# Port of `client/root/introloading.py` class `LoadingWindow` (line 11).
#
# background.*, app.SetGlobalCenterPosition and loading.RegisterSkill belong to the 3D engine
# port and are called by their original names.
extends "res://ui/ui/script_window.gd"

@warning_ignore("shadowed_global_identifier")
static var net: Variant = preload("res://modules/net.gd")
@warning_ignore("shadowed_global_identifier")
static var background: Variant = preload("res://modules/background.gd")
@warning_ignore("shadowed_global_identifier")
static var loading: Variant = preload("res://modules/loading.gd")

var stream
var playerX = 0
var playerY = 0


# introloading.py:12 LoadingWindow.__init__. Python calls ui.Window.__init__, skipping
# ScriptWindow's; GDScript always runs the parent's _init, which only sets the two dictionaries
# LoadScriptFile clears anyway.
func _init(stream_):
	super()
	introLoading.dummy_load()
	net.SetPhaseWindow(net.PHASE_WINDOW_LOAD, self)
	self.stream = stream_
	self.playerX = 0
	self.playerY = 0


# introloading.py:19 LoadingWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		net.SetPhaseWindow(net.PHASE_WINDOW_LOAD, 0)


# introloading.py:23 LoadingWindow.Open. LoadScriptFile reports its own errors through
# dbg.TraceError; the `except: exception.Abort` covered a raise it no longer makes.
func Open():
	ui.UILayoutLoader.new().LoadScriptFile(self, "scripts/prodomo_loading/prodomo_loading_ui.py")

	net.SendSelectCharacterPacket(self.stream.GetCharacterSlot())
	app.SetFrameSkip(0)
	self.Show()


# introloading.py:31 LoadingWindow.Close
func Close():
	app.SetFrameSkip(1)
	self.Hide()


# introloading.py:35 LoadingWindow.OnPressEscapeKey
func OnPressEscapeKey():
	app.SetFrameSkip(1)
	self.stream.SetLoginPhase()
	return true


# introloading.py:40 LoadingWindow.LoadData
func LoadData(playerX_, playerY_):
	self.playerX = playerX_
	self.playerY = playerY_

	self.__StartGame()


# introloading.py:46 LoadingWindow.__StartGame
func __StartGame():
	if not net.GameAlreadyLoaded():
		background.Destroy()
		background.SetViewDistanceSet(background.DISTANCE0, 25600)
		background.SelectViewDistanceNum(background.DISTANCE0)
		app.SetGlobalCenterPosition(self.playerX, self.playerY)

	net.LoadFinishWarpingPlayer(self.playerX, self.playerY)

	# absData.InitSkill(net.GetMainActorRace(), net.GetMainActorSkillGroup(), net.GetMainActorEmpire())
	loading.RegisterSkill(net.GetMainActorRace(), net.GetMainActorSkillGroup(), net.GetMainActorEmpire())
	net.StartGame()
