# Port of `client/root/uiquest.py` class `QuestCurtain` (line 56).
extends "res://ui/ui/window.gd"


const CURTAIN_TIME = 0.25
const CURTAIN_SPEED = 200
static var BarHeight: int = 60
static var OnDoneEventList: Array = []

var TopBar = null
var BottomBar = null
var CurtainMode: int = 0
var lastclock: float = 0.0


# uiquest.py:61 QuestCurtain.__init__
func _init(layer = "TOP_MOST"):
	super._init(layer)
	self.TopBar = ui.Bar.new("TOP_MOST")
	self.BottomBar = ui.Bar.new("TOP_MOST")

	self.TopBar.Show()
	self.BottomBar.Show()

	self.TopBar.SetColor(0xff000000)
	self.BottomBar.SetColor(0xff000000)

	self.TopBar.SetPosition(0, -BarHeight)
	self.TopBar.SetSize(wndMgr.GetScreenWidth(), BarHeight)

	self.BottomBar.SetPosition(0, wndMgr.GetScreenHeight())
	self.BottomBar.SetSize(wndMgr.GetScreenWidth(), BarHeight)

	self.CurtainMode = 0
	self.lastclock = float(Time.get_ticks_msec()) / 1000.0


# uiquest.py:82 QuestCurtain.Close
func Close():
	self.CurtainMode = 0
	self.TopBar.SetPosition(0, -BarHeight - 1)
	self.BottomBar.SetPosition(0, wndMgr.GetScreenHeight() + 1)
	for OnDoneEvent in OnDoneEventList:
		if OnDoneEvent is Callable:
			OnDoneEvent.call(self)
	OnDoneEventList = []


# uiquest.py:90 QuestCurtain.OnUpdate
func OnUpdate():
	var now = float(Time.get_ticks_msec()) / 1000.0
	var dt = now - self.lastclock
	if self.CurtainMode > 0:
		self.TopBar.SetPosition(0, int(self.TopBar.GetGlobalPosition()[1] + dt * CURTAIN_SPEED))
		self.BottomBar.SetPosition(0, int(self.BottomBar.GetGlobalPosition()[1] - dt * CURTAIN_SPEED))
		if self.TopBar.GetGlobalPosition()[1] > 0:
			self.TopBar.SetPosition(0, 0)
			self.BottomBar.SetPosition(0, wndMgr.GetScreenHeight() - BarHeight)
			self.CurtainMode = 0
	elif self.CurtainMode < 0:
		self.TopBar.SetPosition(0, int(self.TopBar.GetGlobalPosition()[1] - dt * CURTAIN_SPEED))
		self.BottomBar.SetPosition(0, int(self.BottomBar.GetGlobalPosition()[1] + dt * CURTAIN_SPEED))
		if self.TopBar.GetGlobalPosition()[1] < -BarHeight:
			self.TopBar.SetPosition(0, -BarHeight - 1)
			self.BottomBar.SetPosition(0, wndMgr.GetScreenHeight() + 1)
			self.Close()

	self.lastclock = now
