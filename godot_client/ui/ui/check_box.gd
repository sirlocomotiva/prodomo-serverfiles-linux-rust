# Port of `client/root/ui.py` class `CheckBox` (line 5787), the live definition: ui.py also defines it at line(s) 2298, which the later definition replaces.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var backgroundImage
var checkImage
var eventFunc
var textInfo

# ui.py:5788 CheckBox.__init__
func _init():
	super()
	self.backgroundImage = null
	self.checkImage = null
	self.eventFunc = {"ON_CHECK": null, "ON_UNCHECK": null}
	self.eventArgs = {"ON_CHECK": null, "ON_UNCHECK": null}
	self.CreateElements()

# ui.py:5799 CheckBox.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	backgroundImage = null
	checkImage = null
	eventFunc = {"ON_CHECK": null, "ON_UNCHECK": null}
	eventArgs = {"ON_CHECK": null, "ON_UNCHECK": null}

# ui.py:5808 CheckBox.CreateElements
func CreateElements():
	self.backgroundImage = ui.ImageBox.new()
	self.backgroundImage.SetParent(self)
	self.backgroundImage.AddFlag("not_pick")
	self.backgroundImage.SetPosition(0, 0)
	self.backgroundImage.LoadImage("d:/ymir work/ui/game/refine/checkbox.tga")
	self.backgroundImage.Show()
	self.checkImage = ui.ImageBox.new()
	self.checkImage.SetParent(self)
	self.checkImage.AddFlag("not_pick")
	self.checkImage.SetPosition(0, -4)
	self.checkImage.LoadImage("d:/ymir work/ui/game/refine/checked.tga")
	self.checkImage.Hide()
	self.textInfo = ui.TextLine_.new()
	self.textInfo.SetParent(self)
	self.textInfo.SetPosition(20, -2)
	self.textInfo.Show()
	self.SetSize(self.backgroundImage.GetWidth() + self.textInfo.GetTextSize()[0], self.backgroundImage.GetHeight() + self.textInfo.GetTextSize()[1])

# ui.py:5830 CheckBox.SetTextInfo
func SetTextInfo(info):
	if self.textInfo:
		self.textInfo.SetText(info)
	self.SetSize(self.backgroundImage.GetWidth() + self.textInfo.GetTextSize()[0], self.backgroundImage.GetHeight() + self.textInfo.GetTextSize()[1])

# ui.py:5836 CheckBox.SetCheckStatus
func SetCheckStatus(flag):
	if flag:
		self.checkImage.Show()
	else:
		self.checkImage.Hide()

# ui.py:5842 CheckBox.GetCheckStatus
func GetCheckStatus():
	if self.checkImage:
		return self.checkImage.IsShow()
	return false

# ui.py:5848 CheckBox.SetEvent
func SetEvent(func_, ...args: Array):
	var result
	result = self.eventFunc.has(args[0])
	if result:
		self.eventFunc[args[0]] = func_
		self.eventArgs[args[0]] = args
	else:
		print("[ERROR] ui.py SetEvent, Can`t Find has_key : %s" % [args[0]])

# ui.py:5856 CheckBox.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if self.checkImage:
		if self.checkImage.IsShow():
			self.checkImage.Hide()
			if self.eventFunc["ON_UNCHECK"]:
				self.eventFunc["ON_UNCHECK"].callv(self.eventArgs["ON_UNCHECK"])
		else:
			self.checkImage.Show()
			if self.eventFunc["ON_CHECK"]:
				self.eventFunc["ON_CHECK"].callv(self.eventArgs["ON_CHECK"])
