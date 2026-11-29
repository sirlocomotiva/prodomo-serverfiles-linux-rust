# Port of `client/root/ui.py` class `RadioButtonGroup` (line 2739).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends RefCounted

var buttonGroup
var selectedBtnIdx

# ui.py:2740 RadioButtonGroup.__init__
func _init():
	self.buttonGroup = []
	self.selectedBtnIdx = -1

# ui.py:2744 RadioButtonGroup.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	buttonGroup = []
	selectedBtnIdx = -1

# ui.py:2748 RadioButtonGroup.Show
func Show():
	var button
	var selectEvent
	var unselectEvent
	for _i1 in self.buttonGroup:
		button = _i1[0]
		selectEvent = _i1[1]
		unselectEvent = _i1[2]
		button.Show()

# ui.py:2752 RadioButtonGroup.Hide
func Hide():
	var button
	var selectEvent
	var unselectEvent
	for _i1 in self.buttonGroup:
		button = _i1[0]
		selectEvent = _i1[1]
		unselectEvent = _i1[2]
		button.Hide()

# ui.py:2756 RadioButtonGroup.SetText
func SetText(idx, text):
	var button
	var selectEvent
	var unselectEvent
	if (idx >= len(self.buttonGroup)):
		return null
	var _t1 = self.buttonGroup[idx]
	button = _t1[0]
	selectEvent = _t1[1]
	unselectEvent = _t1[2]
	button.SetText(text)

# ui.py:2762 RadioButtonGroup.SetTextPosition
func SetTextPosition(idx, x, y):
	var button
	var selectEvent
	var unselectEvent
	if (idx >= len(self.buttonGroup)):
		return null
	var _t1 = self.buttonGroup[idx]
	button = _t1[0]
	selectEvent = _t1[1]
	unselectEvent = _t1[2]
	button.SetTextPosition(x, y)

# ui.py:2768 RadioButtonGroup.SetToolTipText
func SetToolTipText(idx, text):
	var button
	var selectEvent
	var unselectEvent
	if (idx >= len(self.buttonGroup)):
		return null
	var _t1 = self.buttonGroup[idx]
	button = _t1[0]
	selectEvent = _t1[1]
	unselectEvent = _t1[2]
	button.SetToolTipText(text)

# ui.py:2774 RadioButtonGroup.OnClick
func OnClick(btnIdx):
	var button
	var selectEvent
	var unselectEvent
	if (UiUtil.eq(btnIdx, self.selectedBtnIdx)):
		return null
	var _t1 = self.buttonGroup[self.selectedBtnIdx]
	button = _t1[0]
	selectEvent = _t1[1]
	unselectEvent = _t1[2]
	if unselectEvent:
		unselectEvent.call(self.selectedBtnIdx)
	button.SetUp()
	self.selectedBtnIdx = btnIdx
	var _t2 = self.buttonGroup[btnIdx]
	button = _t2[0]
	selectEvent = _t2[1]
	unselectEvent = _t2[2]
	if selectEvent:
		selectEvent.call(btnIdx)
	button.Down()

# ui.py:2789 RadioButtonGroup.AddButton
func AddButton(button, selectEvent, unselectEvent):
	var i
	i = len(self.buttonGroup)
	button.SetEvent(self.OnClick, i)
	self.buttonGroup.append([button, selectEvent, unselectEvent])
	button.SetUp()

# ui.py:2795 RadioButtonGroup.Create
static func Create(rawButtonGroup):
	var radioGroup
	var button
	var selectEvent
	var unselectEvent
	radioGroup = ui.RadioButtonGroup.new()
	for _i1 in rawButtonGroup:
		button = _i1[0]
		selectEvent = _i1[1]
		unselectEvent = _i1[2]
		radioGroup.AddButton(button, selectEvent, unselectEvent)
	radioGroup.OnClick(0)
	return radioGroup
