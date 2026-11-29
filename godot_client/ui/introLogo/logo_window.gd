# Port of `client/root/intrologo.py` class `LogoWindow` (line 13).
extends "res://ui/ui/script_window.gd"

@warning_ignore("shadowed_global_identifier")
static var net = PyModules.find("net")

var videoList = []
var stream
var playingVideo
var bNeedUpdate
var nextLogoIndex


# intrologo.py:18 LogoWindow.__init__
func _init(stream_):
	print("NEW LOGO WINDOW  ----------------------------------------------------------------------------")
	super()
	net.SetPhaseWindow(net.PHASE_WINDOW_LOGO, self)
	self.stream = stream_
	self.playingVideo = 0
	self.bNeedUpdate = true
	self.nextLogoIndex = 0
	self.videoList = ["logo1.avi", "logo2.avi"]


# intrologo.py:27 LogoWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		net.SetPhaseWindow(net.PHASE_WINDOW_LOGO, 0)
		print("---------------------------------------------------------------------------- DELETE LOGO WINDOW")


# intrologo.py:32 LogoWindow.Open
func Open():
	self.SetSize(wndMgr.GetScreenWidth(), wndMgr.GetScreenHeight())
	self.SetWindowName("SelectLogoWindow")
	self.Show()

	self.LoadNextVideo()

	app.ShowCursor()
	print("OPEN LOGO WINDOW  ----------------------------------------------------------------------------")


# intrologo.py:42 LogoWindow.Close
func Close():
	print("---------------------------------------------------------------CLOSE LOGO WINDOW")
	app.OnLogoClose()
	self.KillFocus()
	self.Hide()

	app.HideCursor()


# intrologo.py:50 LogoWindow.OnUpdate
func OnUpdate():
	if self.bNeedUpdate:
		if self.playingVideo == 0:
			if self.nextLogoIndex < len(self.videoList):
				self.CloseVideo()
				self.LoadNextVideo()
			else:
				self.bNeedUpdate = false
				self.stream.SetLoginPhase()
		else:
			self.playingVideo = app.OnLogoUpdate()


# intrologo.py:63 LogoWindow.OnRender
func OnRender():
	if self.playingVideo:
		app.OnLogoRender()


# intrologo.py:67 LogoWindow.LoadNextVideo
func LoadNextVideo():
	if self.nextLogoIndex < len(self.videoList):
		self.playingVideo = app.OnLogoOpen(self.videoList[self.nextLogoIndex])
		self.nextLogoIndex = self.nextLogoIndex + 1


# intrologo.py:72 LogoWindow.CloseVideo
func CloseVideo():
	app.OnLogoClose()
