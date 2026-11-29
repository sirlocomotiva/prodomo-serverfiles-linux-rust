# Port of `client/root/uiquest.py` class `BarButton` (line 197).
extends "res://ui/ui/button.gd"


const ColorUp = 0x40999999
const ColorDown = 0x40aaaacc
const ColorOver = 0x40ddddff

const UP = 0
const DOWN = 1
const OVER = 2

var state: int = UP
var colortable: Array = []


# uiquest.py:206 BarButton.__init__
func _init(layer = "UI", aColorUp = ColorUp, aColorDown = ColorDown, aColorOver = ColorOver):
	super._init(layer)
	self.state = UP
	self.colortable = [aColorUp, aColorDown, aColorOver]


# uiquest.py:214 BarButton.OnRender
func OnRender():
	var pos = self.GetGlobalPosition()
	grp.SetColor(self.colortable[self.state])
	grp.RenderBar(pos[0], pos[1], self.GetWidth(), self.GetHeight())


# uiquest.py:219 BarButton.CallEvent
func CallEvent():
	self.state = UP
	super.CallEvent()


# uiquest.py:223 BarButton.DownEvent
func DownEvent():
	self.state = DOWN


# uiquest.py:226 BarButton.ShowToolTip
func ShowToolTip():
	self.state = OVER


# uiquest.py:229 BarButton.HideToolTip
func HideToolTip():
	self.state = UP
