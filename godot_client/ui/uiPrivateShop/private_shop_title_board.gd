# Port of `client/root/uiprivateshop.py` class `PrivateShopTitleBoard` (line 86).
extends "res://ui/ui/shop_deco_thinboard.gd"


var vid = null
var textLine = null
var check_icon = null


# uiprivateshop.py:87 PrivateShopTitleBoard.__init__
func _init(p_type = 0):
	super._init(p_type, "UI_BOTTOM")
	self.vid = null
	self.type = p_type

	self.__MakeTextLine()
	self.__MakeCheckIcon()
	self.__CalcFontColor()


# uiprivateshop.py:98 PrivateShopTitleBoard.__MakeTextLine
func __MakeTextLine():
	self.textLine = ui.TextLine_.new()
	self.textLine.SetParent(self)
	self.textLine.SetWindowHorizontalAlignCenter()
	self.textLine.SetWindowVerticalAlignCenter()
	self.textLine.SetHorizontalAlignCenter()
	self.textLine.SetVerticalAlignCenter()
	self.textLine.Show()


# uiprivateshop.py:107 PrivateShopTitleBoard.__MakeCheckIcon
func __MakeCheckIcon():
	self.check_icon = ui.ImageBox.new()
	self.check_icon.SetParent(self)
	self.check_icon.LoadImage("d:/ymir work/ui/game/premium_private_shop/check_icon.sub")
	self.check_icon.SetWindowVerticalAlignCenter()
	self.check_icon.Hide()


# uiprivateshop.py:114 PrivateShopTitleBoard.__CalcFontColor
func __CalcFontColor():
	var deco = privateShop.GetTitleDeco(self.type)
	var text_color = str(deco[2]).hex_to_int()

	var RED = (text_color & 0xFF0000) >> 16
	var GREEN = (text_color & 0x00FF00) >> 8
	var BLUE = text_color & 0x0000FF

	self.textLine.SetFontColor(float(RED) / 255.0, float(GREEN) / 255.0, float(BLUE) / 255.0)


# uiprivateshop.py:124 PrivateShopTitleBoard.__ShowCheckIcon
func __ShowCheckIcon():
	if not (self.vid in uiPrivateShop.g_openedPrivateShopBoardList):
		return

	if privateShop.GetName(self.vid) != player.GetMainCharacterName():
		self.check_icon.Show()


# uiprivateshop.py:131 PrivateShopTitleBoard.__HideCheckIcon
func __HideCheckIcon():
	self.check_icon.Hide()


# uiprivateshop.py:134 PrivateShopTitleBoard.Open
func Open(p_vid, text):
	self.vid = p_vid

	var s = str(text)
	self.textLine.SetText(s)
	self.textLine.UpdateRect()

	var width = s.length() * 6 + 10 * 5
	var height = 20

	self.check_icon.SetPosition(width - self.check_icon.GetWidth() - 10, 0)
	self.check_icon.SetWindowVerticalAlignCenter()

	self.SetBoardSize(width, height)
	self.Show()

	uiPrivateShop.g_privateShopTitleBoardDict[p_vid] = self

	self.__ShowCheckIcon()


# uiprivateshop.py:153 PrivateShopTitleBoard.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if not self.vid:
		return false

	if not (self.vid in uiPrivateShop.g_openedPrivateShopBoardList):
		uiPrivateShop.g_openedPrivateShopBoardList.append(self.vid)

	self.__ShowCheckIcon()

	net.SendPrivateShopStartPacket(self.vid)
	return true


# uiprivateshop.py:165 PrivateShopTitleBoard.OnUpdate
func OnUpdate():
	if not self.vid:
		return true

	var pos = privateShop.GetProjectPosition(self.vid, 230)
	var width = pos[0] - int(self.GetWidth() / 2)
	var height = pos[1] - int(self.GetHeight() / 2)
	self.SetPosition(width, height)
	return true
