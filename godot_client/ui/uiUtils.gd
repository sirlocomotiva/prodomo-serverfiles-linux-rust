class_name uiUtils
## Port of `client/root/uiutils.py` (godot_client/PORTING.md).


# uiutils.py:20 counter
class counter extends RefCounted:
	var col: int = 0
	var debug: bool = true

	# uiutils.py:23 counter.inc
	func inc(column: String = "") -> int:
		if self.debug:
			print("col %s - %d " % [column, self.col])
		self.col += 1
		return self.col - 1


# uiutils.py:29 Edit
class Edit extends "res://ui/ui/edit_line.gd":
	var main: String = ""

	# uiutils.py:30 Edit.__init__
	func _init(p_main: String = "", ml: int = 99) -> void:
		super()
		self.SetText(p_main)
		self.main = p_main
		self.SetMax(ml)
		self.SetUserMax(ml)

	# uiutils.py:36 Edit.GetText
	func GetText():
		var res = super.GetText()
		if res == "":
			return "0"
		return res

	# uiutils.py:45 Edit.OnSetFocus
	func OnSetFocus():
		super.OnSetFocus()
		if super.GetText() == self.main:
			self.SetText("")

	# uiutils.py:49 Edit.OnKillFocus
	func OnKillFocus():
		super.OnKillFocus()
		if super.GetText() == "":
			self.SetText(self.main)


# uiutils.py:53 Edit2
class Edit2 extends "res://ui/ui/edit_line.gd":
	var imageSlot
	var main: String = ""

	# uiutils.py:54 Edit2.__init__
	func _init(parent, text: String, x: int, y: int, width: int, height: int, number: bool = false, slot: int = 2, max_len: int = 12) -> void:
		super()
		self.imageSlot = ui.MakeImageBox(parent, "d:/ymir work/ui/public/Parameter_Slot_0" + str(slot) + ".sub", x, y)
		self.SetText(text)
		self.main = text
		self.SetMax(max_len)
		self.SetUserMax(max_len)
		if number:
			self.SetNumberMode()
		self.SetSize(width, height)
		self.SetPosition(2, 2)
		self.Show()

	# uiutils.py:68 Edit2.GetText
	func GetText():
		var res = super.GetText()
		if res == "":
			return ""
		return res


# uiutils.py:86 EditWithRef
class EditWithRef extends "res://ui/ui/edit_line.gd":
	var wndParent
	var imageSlot
	var main: String = ""

	# uiutils.py:87 EditWithRef.__init__
	func _init(parent, text: String, x: int, y: int, width: int, height: int, number: bool = false, slot: int = 2, max_len: int = 12) -> void:
		super()
		self.wndParent = parent
		self.imageSlot = ui.MakeImageBox(parent, "d:/ymir work/ui/public/Parameter_Slot_0" + str(slot) + ".sub", x, y)
		self.SetText(text)
		self.main = text
		self.SetMax(max_len)
		self.SetUserMax(max_len)
		self.SetParent(self.imageSlot)
		if number:
			self.SetNumberMode()
		self.SetSize(width, height)
		self.SetPosition(2, 2)
		self.Show()

	# uiutils.py:102 EditWithRef.GetText
	func GetText():
		var res = super.GetText()
		if res == "":
			return ""
		return res

	# uiutils.py:112 EditWithRef.OnPressEscapeKey
	func OnPressEscapeKey():
		if self.wndParent:
			self.wndParent.Close()
