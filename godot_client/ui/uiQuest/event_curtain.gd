# Port of `client/root/uiquest.py` class `EventCurtain` (line 110).
extends "res://ui/ui/bar.gd"


const COLOR_WHITE = 0.0
const COLOR_BLACK = 1.0

const DEFAULT_FADE_SPEED = 0.035

const STATE_WAIT = 0
const STATE_OUT = 1
const STATE_IN = 2

var fadeColor: float = 1.0
var curAlpha: float = 0.0
var FadeInFlag: bool = false
var state: int = STATE_WAIT
var speed: float = 1.0
var eventIndex = 0


# uiquest.py:121 EventCurtain.__init__
func _init(index):
	print("NEW EVENT CURTAIN  ----------------------------------------------------------------------------")
	super._init("CURTAIN")
	self.SetWindowName("EventCurtain")
	self.AddFlag("float")
	self.SetSize(wndMgr.GetScreenWidth(), wndMgr.GetScreenHeight())
	self.Hide()

	self.fadeColor = 1.0
	self.curAlpha = 0.0
	self.FadeInFlag = false
	self.state = STATE_WAIT
	self.speed = 1.0
	self.eventIndex = index


# uiquest.py:136 EventCurtain.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		print("---------------------------------------------------------------------------- DELETE EVENT CURTAIN")


# uiquest.py:140 EventCurtain.SetAlpha
func SetAlpha(alpha):
	var color = grp.GenerateColor(self.fadeColor, self.fadeColor, self.fadeColor, alpha)
	self.SetColor(color)


# uiquest.py:144 EventCurtain.FadeOut
func FadeOut(p_speed):
	self.curAlpha = 0.0
	self.__StartFade(STATE_OUT, 0.0, p_speed)


# uiquest.py:148 EventCurtain.FadeIn
func FadeIn(p_speed):
	self.curAlpha = 1.0
	self.__StartFade(STATE_IN, 0.0, p_speed)


# uiquest.py:152 EventCurtain.WhiteOut
func WhiteOut(p_speed):
	self.curAlpha = 0.0
	self.__StartFade(STATE_OUT, 1.0, p_speed)


# uiquest.py:156 EventCurtain.WhiteIn
func WhiteIn(p_speed):
	self.curAlpha = 1.0
	self.__StartFade(STATE_IN, 1.0, p_speed)


# uiquest.py:160 EventCurtain.__StartFade
func __StartFade(p_state, color, p_speed):
	self.state = p_state
	self.fadeColor = color
	self.Show()

	self.speed = DEFAULT_FADE_SPEED
	if p_speed != 0:
		self.speed = p_speed


# uiquest.py:169 EventCurtain.__EndFade
func __EndFade():
	event.EndEventProcess(self.eventIndex)


# uiquest.py:172 EventCurtain.OnUpdate
func OnUpdate():
	if STATE_OUT == self.state:
		self.curAlpha += self.speed
		if self.curAlpha >= 1.0:
			self.state = STATE_WAIT
			self.curAlpha = 1.0
			self.__EndFade()
	elif STATE_IN == self.state:
		self.curAlpha -= self.speed
		if self.curAlpha <= 0.0:
			self.state = STATE_WAIT
			self.curAlpha = 0.0
			self.__EndFade()
			self.Hide()

	self.SetAlpha(self.curAlpha)
