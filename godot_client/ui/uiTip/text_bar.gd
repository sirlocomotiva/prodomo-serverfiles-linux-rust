extends "res://ui/ui/window.gd"
## Port of `TextBar` from `client/root/uitip.py:7`.


var handle = null


# uitip.py:8 __init__
func _init(width = 0, height = 0) -> void:
	super._init()
	if width > 0 or height > 0:
		handle = grp.CreateTextBar(width, height)


# uitip.py:12 __del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		if handle != null:
			grp.DestroyTextBar(handle)
			handle = null


# uitip.py:16 ClearBar
func ClearBar():
	grp.ClearTextBar(handle)


# uitip.py:19 SetClipRect
func SetClipRect(x1, y1, x2, y2):
	grp.SetTextBarClipRect(handle, x1, y1, x2, y2)


# uitip.py:22 TextOut
func TextOut(x, y, text):
	grp.TextBarTextOut(handle, x, y, text)


# uitip.py:25 OnRender
func OnRender():
	var pos = GetGlobalPosition()
	grp.RenderTextBar(handle, pos[0], pos[1])


# uitip.py:29 SetTextColor
func SetTextColor(r, g, b):
	grp.TextBarSetTextColor(handle, r, g, b)


# uitip.py:32 GetTextExtent
func GetTextExtent(text):
	return grp.TextBarGetTextExtent(handle, text)
