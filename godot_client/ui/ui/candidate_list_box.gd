# Port of `client/root/ui.py` class `CandidateListBox` (line 779).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/list_box_ex.gd"

const HORIZONTAL_MODE = 0 # ui.py:781
const VERTICAL_MODE = 1 # ui.py:782
var mode

# ui.py:784 CandidateListBox.Item
class Item extends "res://ui/ui/list_box_ex.gd".Item:
	var textBox

	# ui.py:785 Item.__init__
	func _init(text):
		super()
		self.textBox = ui.TextLine_.new()
		self.textBox.SetParent(self)
		self.textBox.SetText(text)
		self.textBox.Show()

	# ui.py:793 Item.__del__: Window's _notification already runs for every subclass.

# ui.py:796 CandidateListBox.__init__
func _init(mode = HORIZONTAL_MODE):
	super()
	self.itemWidth = 32
	self.itemHeight = 32
	self.mode = mode

# ui.py:802 CandidateListBox.__del__: Window's _notification already runs for every subclass.

# ui.py:805 CandidateListBox.SetMode
func SetMode(mode):
	self.mode = mode

# ui.py:808 CandidateListBox.AppendItem
func AppendItem(newItem, _unused1 = null):
	super.AppendItem(newItem)

# ui.py:811 CandidateListBox.GetItemViewCoord
func GetItemViewCoord(pos, _unused1 = null):
	if (UiUtil.eq(self.mode, self.HORIZONTAL_MODE)):
		return [(pos - self.basePos) * self.itemStep, 0]
	elif (UiUtil.eq(self.mode, self.VERTICAL_MODE)):
		return [0, (pos - self.basePos) * self.itemStep]
