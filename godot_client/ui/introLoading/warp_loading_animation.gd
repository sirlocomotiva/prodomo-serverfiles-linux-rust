# Port of `client/root/introloading.py` class `WarpLoadingAnimation` (line 59).
extends "res://ui/ui/bar.gd"

var coordinates = [0, 0]
var main_frame
var stream
var BACKGROUND_COLOR


# introloading.py:63 WarpLoadingAnimation.__init__. BACKGROUND_COLOR (introloading.py:61) is a
# class attribute computed when the module loads; it is computed here, once grp is reachable.
func _init(stream_):
	self.BACKGROUND_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 0.6)
	self.coordinates = [0, 0]
	super("TOP_MOST")

	self.__Initialize(stream_)
	self.__BuildLoadingBar()
	self.__BuildLoadingObjects()


#@Private Methods
# introloading.py:75 WarpLoadingAnimation.__Initialize
func __Initialize(stream_):
	self.main_frame = null
	self.stream = stream_


# introloading.py:79 WarpLoadingAnimation.__BuildLoadingBar
func __BuildLoadingBar():
	self.SetSize(wndMgr.GetScreenWidth(), wndMgr.GetScreenHeight())
	self.SetColor(self.BACKGROUND_COLOR)
	self.Show()


# introloading.py:84 WarpLoadingAnimation.__BuildLoadingObjects
func __BuildLoadingObjects():
	self.main_frame = ui.AniImageBox.new()
	self.main_frame.SetParent(self)
	self.main_frame.SetPosition(-184, -180)
	self.main_frame.SetWindowHorizontalAlignCenter()
	self.main_frame.SetWindowVerticalAlignCenter()
	self.main_frame.SetDelay(5)
	for imageIdx in range(35):
		self.main_frame.AppendImage("d:/ymir work/ui/interface/intro_design/loading/loading%d.png" % imageIdx)
	self.main_frame.Show()


# introloading.py:95 WarpLoadingAnimation.__ResetCoordinatesInformation
func __ResetCoordinatesInformation():
	self.coordinates = [0, 0]


#@Public Methods
# introloading.py:99 WarpLoadingAnimation.OnPressEscapeKey
func OnPressEscapeKey():
	if self.stream:
		return self.stream.ForceCloseWarpingPhase()
	return false


# introloading.py:104 WarpLoadingAnimation.BindCoordinatesInformation
func BindCoordinatesInformation(playerX, playerY):
	self.coordinates = [playerX, playerY]


# introloading.py:107 WarpLoadingAnimation.GetPlayerCoordinates
func GetPlayerCoordinates():
	return self.coordinates


# introloading.py:110 WarpLoadingAnimation.Show
func Show():
	super()
	self.SetCenterPosition()


# introloading.py:114 WarpLoadingAnimation.Hide
func Hide():
	super()
	self.__ResetCoordinatesInformation()
