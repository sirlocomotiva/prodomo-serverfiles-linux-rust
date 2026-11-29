# Port of `client/root/uiminigame.py` class `MiniGameDialog` (line 13).
extends "res://ui/ui/script_window.gd"

var isLoaded: int = 0
var board = null
var closeButton = null
var buttonDict: Dictionary = {}


# uiminigame.py:14 MiniGameDialog.__init__
func _init():
	super._init()
	self.isLoaded = 0

	self.board = null
	self.closeButton = null
	self.buttonDict = {}

	self.__LoadWindow()



# uiminigame.py:28 MiniGameDialog.Destroy
func Destroy():
	self.isLoaded = 0

	self.board = null
	self.closeButton = null

	self.buttonDict = {}


# uiminigame.py:36 MiniGameDialog.Show
func Show():
	self.__LoadWindow()
	super.Show()


# uiminigame.py:40 MiniGameDialog.Close
func Close():
	self.Hide()


# uiminigame.py:43 MiniGameDialog.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uiminigame.py:47 MiniGameDialog.__LoadWindow
func __LoadWindow():
	if self.isLoaded == 1:
		return

	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/MiniGameDialog.py")

	self.board = self.GetChild("board")
	self.closeButton = self.GetChild("close_button")
	self.closeButton.SetEvent(Callable(self, "Close"))

	self.Hide()


# uiminigame.py:69 MiniGameDialog.AppendButton
func AppendButton(p_name, p_func):
	if self.buttonDict.has(p_name):
		return

	var button = ui.Button_.new()
	button.SetParent(self.board)
	button.SetPosition(10, (10 * (self.buttonDict.size() + 1)) + self.buttonDict.size() * 25)
	button.SetUpVisual("d:/ymir work/ui/public/XLarge_Button_01.sub")
	button.SetOverVisual("d:/ymir work/ui/public/XLarge_Button_02.sub")
	button.SetDownVisual("d:/ymir work/ui/public/XLarge_Button_03.sub")

	if p_name:
		button.SetText(p_name)

	if p_func:
		button.SetEvent(p_func)

	button.Show()
	self.buttonDict[p_name] = button


# uiminigame.py:89 MiniGameDialog.DeleteButton
func DeleteButton(p_name):
	if not self.buttonDict.has(p_name):
		return

	self.buttonDict[p_name].Hide()
	self.buttonDict.erase(p_name)


# uiminigame.py:96 MiniGameDialog.DeleteAllButton
func DeleteAllButton():
	for button in self.buttonDict.values():
		button.Hide()

	self.buttonDict.clear()


# uiminigame.py:103 MiniGameDialog.RefreshDialog
func RefreshDialog():
	var cnt = self.buttonDict.size()
	self.board.SetSize(200, (25 * (cnt + 1)) + (10 * ((cnt + 1) + 1)))
	self.SetSize(200, (25 * (cnt + 1)) + (10 * ((cnt + 1) + 1)))
	self.closeButton.SetPosition(10, (10 * (cnt + 1)) + cnt * 25)
