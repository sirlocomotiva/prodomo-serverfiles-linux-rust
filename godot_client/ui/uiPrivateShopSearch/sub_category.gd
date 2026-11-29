# Port of `client/root/uiprivateshopsearch.py` class `SubCategory` (line 315).
extends "res://ui/ui/button.gd"

const PRIVATESHOP_PATH = "d:/ymir work/ui/game/premium_private_shop/"

var textLine = null
var id: int = -1
var subType: int = -1
var orig_x = 0
var orig_y = 0
var active: bool = false


# uiprivateshopsearch.py:316 SubCategory.__init__
func _init(parent):
	super._init()
	self.SetParent(parent)
	self.SetUpVisual(PRIVATESHOP_PATH + "category_small_button_default.sub")
	self.SetOverVisual(PRIVATESHOP_PATH + "category_small_button_over.sub")
	self.SetDownVisual(PRIVATESHOP_PATH + "category_small_button_down.sub")
	self.Hide()

	self.textLine = ui.TextLine_.new()
	self.textLine.SetParent(self)
	self.textLine.SetPosition(10, 2)
	self.textLine.Show()

	self.id = -1
	self.subType = -1
	self.orig_x = 0
	self.orig_y = 0
	self.active = false


# uiprivateshopsearch.py:341 SubCategory.SetID
func SetID(p_id):
	self.id = p_id


# uiprivateshopsearch.py:344 SubCategory.GetID
func GetID():
	return self.id


# uiprivateshopsearch.py:347 SubCategory.SetActive
func SetActive(p_active):
	self.active = p_active
	if p_active:
		self.SetUpVisual(PRIVATESHOP_PATH + "category_small_button_down.sub")
		self.SetOverVisual(PRIVATESHOP_PATH + "category_small_button_down.sub")
		self.SetDownVisual(PRIVATESHOP_PATH + "category_small_button_down.sub")
	else:
		self.SetUpVisual(PRIVATESHOP_PATH + "category_small_button_default.sub")
		self.SetOverVisual(PRIVATESHOP_PATH + "category_small_button_over.sub")
		self.SetDownVisual(PRIVATESHOP_PATH + "category_small_button_down.sub")


# uiprivateshopsearch.py:359 SubCategory.IsActive
func IsActive():
	return self.active


# uiprivateshopsearch.py:362 SubCategory.SetSubType
func SetSubType(p_subType):
	self.subType = p_subType


# uiprivateshopsearch.py:365 SubCategory.GetSubType
func GetSubType():
	return self.subType


# uiprivateshopsearch.py:368 SubCategory.SetTitle
func SetTitle(title):
	self.textLine.SetText(str(title))


# uiprivateshopsearch.py:371 SubCategory.AdjustOriginalPosition
func AdjustOriginalPosition(x = 0, y = 0):
	self.orig_x += x
	self.orig_y += y


# uiprivateshopsearch.py:375 SubCategory.SetOriginalPosition
func SetOriginalPosition(x, y):
	self.orig_x = x
	self.orig_y = y


# uiprivateshopsearch.py:379 SubCategory.AdjustPosition
func AdjustPosition(x = 0, y = 0):
	self.SetPosition(self.orig_x + x, self.orig_y + y)
