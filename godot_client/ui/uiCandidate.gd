class_name uiCandidate
## Port of `client/root/uicandidate.py` (godot_client/PORTING.md).


# uicandidate.py:5 VerticalCandidateBoard
class VerticalCandidateBoard extends "res://ui/ui/board.gd":
	const SLOT_WIDTH = 14
	const SLOT_HEIGHT = 14

	var BaseBar = null
	var candidateListBox = null
	var numberList: Array = []
	var slotList: Array = []

	# uicandidate.py:15 VerticalCandidateBoard.__init__
	func _init() -> void:
		super("CURTAIN")
		self.Base = null
		self.BaseBar = null
		self.numberList = []
		self.slotList = []

	# uicandidate.py:26 VerticalCandidateBoard.SetCharacterCount
	func SetCharacterCount(xCount: int, yCount: int) -> void:
		self.SetSize(xCount * 14 + 14, yCount * 14 + 7)
		self.BaseBar.SetSize(xCount * 14 + 1, yCount * 14 + 1)

		self.numberList = []
		self.slotList = []

		for y in range(yCount):
			var number = ui.ImageBox.new()
			number.SetParent(self.BaseBar)
			number.LoadImage("d:/ymir work/ui/pattern/ime/%d.tga" % (y + 1))
			number.SetPosition(5 - 10, 8 + y * 14 - 3)
			number.Show()
			self.numberList.append(number)

			var slot = ui.Bar.new()
			slot.SetParent(self.BaseBar)
			slot.SetPosition(10 + 1 - 10, 3 + y * 14 + 1 - 3)
			slot.SetSize(xCount * 14 - 1, 13)
			slot.SetColor(0xFF302C2A)
			slot.Show()
			self.slotList.append(slot)

	# uicandidate.py:52 VerticalCandidateBoard.SetCandidatePosition
	func SetCandidatePosition(x: int, y: int, textCount: int) -> void:
		var xPos := x + (textCount - 5) * 6 + 2
		var yPos = y - self.GetHeight() - 2
		self.SetPosition(xPos, yPos)

	# uicandidate.py:57 VerticalCandidateBoard.Load
	func Load() -> void:
		self.MakeBoard()

		var baseBar = ui.Bar.new()
		baseBar.SetParent(self)
		baseBar.SetPosition(10, 3)
		baseBar.SetColor(0xff000000)
		baseBar.Show()
		self.BaseBar = baseBar

		var listBox = ui.CandidateListBox.new(ui.CandidateListBox.VERTICAL_MODE)
		listBox.SetParent(self)
		listBox.SetPosition(11, 4)
		listBox.SetItemSize(16, 14)
		listBox.SetItemStep(14)
		listBox.Show()
		self.candidateListBox = listBox

	# uicandidate.py:75 VerticalCandidateBoard.Clear
	func Clear() -> void:
		self.candidateListBox.RemoveAllItems()

	# uicandidate.py:78 VerticalCandidateBoard.Append
	func Append(text: String) -> void:
		self.candidateListBox.AppendItem(ui.CandidateListBox.Item.new(text))

	# uicandidate.py:81 VerticalCandidateBoard.Refresh
	func Refresh() -> void:
		var maxTextLength := 0
		var yCount := int(ime.GetCandidateCount())
		for i in range(yCount):
			var pair = ime.GetCandidate(i)
			var text = pair[0]
			var length = pair[1]
			self.Append(text)
			if length > maxTextLength:
				maxTextLength = length
		if maxTextLength > 0:
			self.SetCharacterCount(maxTextLength, yCount)
		self.candidateListBox.SelectIndex(ime.GetCandidateSelection())


# uicandidate.py:98 KORCandidateWindow
class KORCandidateWindow extends "res://ui/ui/script_window.gd":
	var candidateListBox = null

	# uicandidate.py:100 KORCandidateWindow.__init__
	func _init() -> void:
		super("CURTAIN")
		self.candidateListBox = null

	# uicandidate.py:107 KORCandidateWindow.SetCandidatePosition
	func SetCandidatePosition(x: int, y: int, textCount: int) -> void:
		var xPos := x + textCount * 6 - 20
		var yPos := y + 20
		xPos = mini(xPos, wndMgr.GetScreenWidth() - self.GetWidth())
		self.SetPosition(xPos, yPos)

	# uicandidate.py:113 KORCandidateWindow.Clear
	func Clear() -> void:
		self.candidateListBox.RemoveAllItems()

	# uicandidate.py:116 KORCandidateWindow.Append
	func Append(text: String) -> void:
		self.candidateListBox.AppendItem(ui.CandidateListBox.Item.new(text))

	# uicandidate.py:119 KORCandidateWindow.Refresh
	func Refresh() -> void:
		for i in range(9):
			var pair = ime.GetCandidate(i)
			self.Append(pair[0])
		self.candidateListBox.SelectIndex(ime.GetCandidateSelection())

	# uicandidate.py:126 KORCandidateWindow.Select
	func Select(pos: int) -> void:
		self.candidateListBox.SelectIndex(pos)

	# uicandidate.py:129 KORCandidateWindow.Load
	func Load() -> void:
		self.__LoadScript()
		self.__BindObject()

	# uicandidate.py:133 KORCandidateWindow.__LoadScript
	func __LoadScript() -> void:
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "UIScript/IMEKOR.py")

	# uicandidate.py:141 KORCandidateWindow.__BindObject
	func __BindObject() -> void:
		self.candidateListBox = self.GetChild("CandidateList")


static func _static_init() -> void:
	# uicandidate.py:149-152
	ui.RegisterCandidateWindowClass(949, KORCandidateWindow)
	ui.RegisterCandidateWindowClass(932, VerticalCandidateBoard)
	ui.RegisterCandidateWindowClass(936, VerticalCandidateBoard)
	ui.RegisterCandidateWindowClass(950, VerticalCandidateBoard)
