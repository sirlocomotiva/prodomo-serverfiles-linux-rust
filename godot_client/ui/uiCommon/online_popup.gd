# Port of `client/root/uicommon.py` class `OnlinePopup` (line 516).
extends "res://ui/ui/border_b.gd"


var isActiveSlide: bool = false
var isActiveSlideOut: bool = false
var endTime = 0
var wndWidth: int = 0
var textLine = null
var onlineImage = null


# uicommon.py:517 OnlinePopup.__init__
func _init() -> void:
	super()
	self.isActiveSlide = false
	self.isActiveSlideOut = false
	self.endTime = 0
	self.wndWidth = 0

	self.textLine = ui.TextLine_.new()
	self.textLine.SetParent(self)
	self.textLine.SetWindowHorizontalAlignCenter()
	self.textLine.SetWindowVerticalAlignCenter()
	self.textLine.SetHorizontalAlignCenter()
	self.textLine.SetVerticalAlignCenter()
	self.textLine.SetPosition(13, 0)
	self.textLine.Show()

	self.onlineImage = ui.ImageBox.new()
	self.onlineImage.SetParent(self)
	self.onlineImage.SetPosition(8, 8)
	self.onlineImage.LoadImage("d:/ymir work/ui/game/windows/messenger_list_online.sub")
	self.onlineImage.Show()


# uicommon.py:543 OnlinePopup.SlideIn
func SlideIn() -> void:
	self.SetTop()
	self.Show()
	self.isActiveSlide = true
	self.endTime = app.GetGlobalTimeStamp() + 5


# uicommon.py:550 OnlinePopup.Close
func Close() -> void:
	self.Hide()


# uicommon.py:553 OnlinePopup.Destroy
func Destroy() -> void:
	self.Close()


# uicommon.py:556 OnlinePopup.SetUserName
func SetUserName(name) -> void:
	self.textLine.SetText("Player %s is online" % str(name))
	var sz = self.textLine.GetTextSize()
	self.wndWidth = int(sz[0]) + 40
	self.SetSize(self.wndWidth, 25)
	self.SetPosition(-self.wndWidth, wndMgr.GetScreenHeight() - 200)


# uicommon.py:563 OnlinePopup.OnUpdate
func OnUpdate() -> void:
	if self.isActiveSlide:
		var lpos = self.GetLocalPosition()
		if lpos[0] < 0:
			self.SetPosition(lpos[0] + 4, lpos[1])

	if self.endTime - app.GetGlobalTimeStamp() <= 0 and not self.isActiveSlideOut and self.isActiveSlide:
		self.isActiveSlide = false
		self.isActiveSlideOut = true

	if self.isActiveSlideOut:
		var lpos = self.GetLocalPosition()
		if lpos[0] > -self.wndWidth:
			self.SetPosition(lpos[0] - 4, lpos[1])
		if lpos[0] <= -self.wndWidth:
			self.isActiveSlideOut = false
			self.Close()
