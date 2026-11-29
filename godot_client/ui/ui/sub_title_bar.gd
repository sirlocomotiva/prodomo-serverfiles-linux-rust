# Port of `client/root/ui.py` class `SubTitleBar` (line 3613), defined under `app.ENABLE_QUEST_RENEWAL`.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/button.gd"

var scrollImage
var tabColor

# ui.py:3614 SubTitleBar.__init__
func _init():
	super()

# ui.py:3617 SubTitleBar.__del__: Window's _notification already runs for every subclass.

# ui.py:3620 SubTitleBar.MakeSubTitleBar
func MakeSubTitleBar(width, color):
	var scrollImage
	width = max(64, width)
	self.SetWidth(width)
	self.SetUpVisual("d:/ymir work/ui/quest_re/quest_tab_01.tga")
	self.SetOverVisual("d:/ymir work/ui/quest_re/quest_tab_01.tga")
	self.SetDownVisual("d:/ymir work/ui/quest_re/quest_tab_01.tga")
	self.Show()
	scrollImage = ui.ImageBox.new()
	scrollImage.SetParent(self)
	scrollImage.LoadImage("d:/ymir work/ui/quest_re/quest_down.tga")
	scrollImage.SetPosition(5, 2.5)
	scrollImage.AddFlag("not_pick")
	scrollImage.Show()
	self.scrollImage = scrollImage

# ui.py:3636 SubTitleBar.OpenCategory
func OpenCategory(qcount = 0):
	if (qcount > 0):
		self.scrollImage.LoadImage("d:/ymir work/ui/quest_re/quest_up.tga")
	else:
		self.scrollImage.LoadImage("d:/ymir work/ui/quest_re/quest_down.tga")

# ui.py:3642 SubTitleBar.CloseCategory
func CloseCategory(qcount = 0):
	self.scrollImage.LoadImage("d:/ymir work/ui/quest_re/quest_down.tga")

# ui.py:3645 SubTitleBar.SetQuestLabel
func SetQuestLabel(filename, qcount):
	var tabColor
	tabColor = ui.ImageBox.new()
	tabColor.SetParent(self)
	tabColor.LoadImage(filename)
	tabColor.AddFlag("not_pick")
	tabColor.SetPosition(188, 12)
	if (qcount > 0):
		tabColor.Show()
	else:
		tabColor.Hide()
	self.tabColor = tabColor

# ui.py:3657 SubTitleBar.SetWidth
func SetWidth(width):
	self.SetPosition(32, 0)
	self.SetSize(width, 23)
