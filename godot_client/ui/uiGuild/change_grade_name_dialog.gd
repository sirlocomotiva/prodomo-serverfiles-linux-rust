# Port of `client/root/uiguild.py` class `ChangeGradeNameDialog` (line 613).
extends "res://ui/ui/script_window.gd"


var gradeNameSlot = null
var gradeNumber = 0


# uiguild.py:614 ChangeGradeNameDialog.__init__
func _init():
	super._init()


# uiguild.py:616 ChangeGradeNameDialog.Open
func Open():
	self.gradeNameSlot.SetText("")
	self.gradeNameSlot.SetFocus()
	var pos = wndMgr.GetMousePosition()
	self.SetPosition(pos[0] - UiUtil.div(self.GetWidth(), 2), pos[1] + 50)
	self.SetTop()
	self.Show()


# uiguild.py:623 ChangeGradeNameDialog.Close
func Close():
	self.gradeNameSlot.KillFocus()
	self.Hide()
	return true


# uiguild.py:628 ChangeGradeNameDialog.SetGradeNumber
func SetGradeNumber(num):
	self.gradeNumber = num


# uiguild.py:630 ChangeGradeNameDialog.GetGradeNumber
func GetGradeNumber():
	return self.gradeNumber


# uiguild.py:632 ChangeGradeNameDialog.GetGradeName
func GetGradeName():
	return self.gradeNameSlot.GetText()


# uiguild.py:635 ChangeGradeNameDialog.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
