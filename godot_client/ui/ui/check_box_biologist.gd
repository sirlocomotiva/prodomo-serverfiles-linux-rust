# Port of `client/root/ui.py` class `CheckBoxBiologist` (line 2379).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var backgroundImage
var checkImage
var eventFunc
var textInfo

# ui.py:2380 CheckBoxBiologist.__init__
func _init():
	super()
	self.backgroundImage = null
	self.checkImage = null
	self.eventFunc = {"ON_CHECK": null, "ON_UNCKECK": null}
	self.eventArgs = {"ON_CHECK": null, "ON_UNCKECK": null}
	self.CreateElements()

# ui.py:2391 CheckBoxBiologist.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	backgroundImage = null
	checkImage = null
	eventFunc = {"ON_CHECK": null, "ON_UNCKECK": null}
	eventArgs = {"ON_CHECK": null, "ON_UNCKECK": null}

# ui.py:2400 CheckBoxBiologist.CreateElements
func CreateElements():
	self.backgroundImage = ui.ImageBox.new()
	self.backgroundImage.SetParent(self)
	self.backgroundImage.AddFlag("not_pick")
	self.backgroundImage.LoadImage("d:/ymir work/ui/public/biologist_system/check_box_btn_01.png")
	self.backgroundImage.Show()
	self.checkImage = ui.ImageBox.new()
	self.checkImage.SetParent(self)
	self.checkImage.AddFlag("not_pick")
	self.checkImage.SetPosition(0, 0)
	self.checkImage.LoadImage("d:/ymir work/ui/public/biologist_system/check_box_btn_02.png")
	self.checkImage.Hide()
	self.textInfo = ui.TextLine_.new()
	self.textInfo.SetParent(self)
	self.textInfo.SetPosition(20, -2)
	self.textInfo.Show()
	self.SetSize(self.backgroundImage.GetWidth() + self.textInfo.GetTextSize()[0], self.backgroundImage.GetHeight() + self.textInfo.GetTextSize()[1])

# ui.py:2421 CheckBoxBiologist.SetTextInfo
func SetTextInfo(info):
	if self.textInfo:
		self.textInfo.SetText(info)
	self.SetSize(self.backgroundImage.GetWidth() + self.textInfo.GetTextSize()[0], self.backgroundImage.GetHeight() + self.textInfo.GetTextSize()[1])

# ui.py:2427 CheckBoxBiologist.SetCheckStatus
func SetCheckStatus(flag):
	if flag:
		self.checkImage.Show()
	else:
		self.checkImage.Hide()

# ui.py:2433 CheckBoxBiologist.GetCheckStatus
func GetCheckStatus():
	if self.checkImage:
		return self.checkImage.IsShow()
	return false

# ui.py:2439 CheckBoxBiologist.SetEvent
func SetEvent(func_, ...args: Array):
	var result
	result = self.eventFunc.has(args[0])
	if result:
		self.eventFunc[args[0]] = func_
		self.eventArgs[args[0]] = args
	else:
		print("[ERROR] ui.py SetEvent, Can`t Find has_key : %s" % [args[0]])

# ui.py:2447 CheckBoxBiologist.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if self.checkImage:
		if self.checkImage.IsShow():
			self.checkImage.Hide()
			if self.eventFunc["ON_UNCKECK"]:
				self.eventFunc["ON_UNCKECK"].callv(self.eventArgs["ON_UNCKECK"])
		else:
			self.checkImage.Show()
			if self.eventFunc["ON_CHECK"]:
				self.eventFunc["ON_CHECK"].callv(self.eventArgs["ON_CHECK"])
