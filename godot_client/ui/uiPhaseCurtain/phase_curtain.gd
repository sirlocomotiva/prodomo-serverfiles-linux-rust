# Port of `client/root/uiphasecurtain.py` class `PhaseCurtain` (line 6).
# FadeOut starts at alpha 0 and steps up by `speed` toward 0, so the event fires on the first
# OnUpdate after FadeOut, and FadeIn hides the bar on the first OnUpdate after it: the original's
# fade is a one-frame switch, kept.
extends "res://ui/ui/bar.gd"

var speed
var curAlpha
var event
var args
var FadeInFlag
var eventFadeIn


# uiphasecurtain.py:8 PhaseCurtain.__init__
func _init():
	print("NEW CURTAIN  ----------------------------------------------------------------------------")
	super("CURTAIN")
	self.speed = 0.1
	self.curAlpha = 0.0
	self.event = 0
	self.args = -1
	self.FadeInFlag = false
	self.SetWindowName("PhaseCurtain")
	self.AddFlag("float")


# uiphasecurtain.py:19 PhaseCurtain.__del__ (Window's _notification destroys the window).
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		print("---------------------------------------------------------------------------- DELETE CURTAIN")


# uiphasecurtain.py:23 PhaseCurtain.SAFE_FadeOut
func SAFE_FadeOut(event_, args_ = -1):
	self.FadeOut(event_, args_)


# uiphasecurtain.py:26 PhaseCurtain.FadeOut
func FadeOut(event_, args_ = -1):
	self.curAlpha = 0.0
	self.SetAlpha(self.curAlpha)
	#self.SetTop()
	self.Show()
	self.event = event_
	self.args = args_


# uiphasecurtain.py:34 PhaseCurtain.FadeIn
func FadeIn():
	self.event = 0
	self.FadeInFlag = true


# uiphasecurtain.py:38 PhaseCurtain.SetAlpha
func SetAlpha(alpha):
	self.SetSize(wndMgr.GetScreenWidth(), wndMgr.GetScreenHeight())
	var color = grp.GenerateColor(0.0, 0.0, 0.0, alpha)
	self.SetColor(color)


# uiphasecurtain.py:44 PhaseCurtain.OnUpdate
func OnUpdate():
	if not UiUtil.eq(0, self.event):
		self.curAlpha += self.speed
		if self.curAlpha >= 0.0:
			self.curAlpha = 0.0
			# The window that runs the event may set a new one: take it first.
			var event_ = self.event
			self.event = 0
			if not UiUtil.eq(-1, self.args):
				event_.call(self.args)
			else:
				event_.call()
	elif true == self.FadeInFlag:
		self.curAlpha -= self.speed
		if self.curAlpha <= 0.0:
			self.curAlpha = 0.0
			self.eventFadeIn = 0
			self.FadeInFlag = false
			self.Hide()
	self.SetAlpha(self.curAlpha)
