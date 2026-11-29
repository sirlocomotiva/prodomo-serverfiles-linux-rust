# Port of `client/root/ui.py` class `SmallThinScrollBar` (line 6897).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/scroll_bar.gd"


# ui.py:6899 SmallThinScrollBar.CreateScrollBar
func CreateScrollBar():
	var middleBar
	var upButton
	var downButton
	middleBar = ui.ScrollBar_.MiddleBar.new()
	middleBar.SetParent(self)
	middleBar.SetMoveEvent(self.OnMove)
	middleBar.Show()
	middleBar.SetUpVisual("d:/ymir work/ui/public/scrollbar_small_thin_middle_button_01.sub")
	middleBar.SetOverVisual("d:/ymir work/ui/public/scrollbar_small_thin_middle_button_01.sub")
	middleBar.SetDownVisual("d:/ymir work/ui/public/scrollbar_small_thin_middle_button_01.sub")
	upButton = ui.Button_.new()
	upButton.SetParent(self)
	upButton.SetUpVisual("d:/ymir work/ui/public/scrollbar_small_thin_up_button_01.sub")
	upButton.SetOverVisual("d:/ymir work/ui/public/scrollbar_small_thin_up_button_02.sub")
	upButton.SetDownVisual("d:/ymir work/ui/public/scrollbar_small_thin_up_button_03.sub")
	upButton.SetEvent(self.OnUp)
	upButton.Show()
	downButton = ui.Button_.new()
	downButton.SetParent(self)
	downButton.SetUpVisual("d:/ymir work/ui/public/scrollbar_small_thin_down_button_01.sub")
	downButton.SetOverVisual("d:/ymir work/ui/public/scrollbar_small_thin_down_button_02.sub")
	downButton.SetDownVisual("d:/ymir work/ui/public/scrollbar_small_thin_down_button_03.sub")
	downButton.SetEvent(self.OnDown)
	downButton.Show()
	self.middleBar = middleBar
	self.upButton = upButton
	self.downButton = downButton
	self.SCROLLBAR_WIDTH = self.upButton.GetWidth()
	self.SCROLLBAR_MIDDLE_HEIGHT = self.middleBar.GetHeight()
	self.SCROLLBAR_BUTTON_WIDTH = self.upButton.GetWidth()
	self.SCROLLBAR_BUTTON_HEIGHT = self.upButton.GetHeight()
	self.MIDDLE_BAR_POS = 0
	self.MIDDLE_BAR_UPPER_PLACE = 0
	self.MIDDLE_BAR_DOWNER_PLACE = 0
	self.TEMP_SPACE = 0

# ui.py:6937 SmallThinScrollBar.UpdateBarSlot
func UpdateBarSlot():
	pass
