# Port of `client/root/uiprivateshopsearch.py` class `MainCategory` (line 382).
extends "res://ui/ui/button.gd"

const PRIVATESEARCH_PATH = "d:/ymir work/ui/privatesearch/"
const PRIVATESHOP_PATH = "d:/ymir work/ui/game/premium_private_shop/"

var textLine = null
var icon = null
var subCategories: Dictionary = {}
var id: int = -1
var type: int = -1
var active: bool = false
var orig_x = 0
var orig_y = 0


# uiprivateshopsearch.py:383 MainCategory.__init__
func _init(parent):
	super._init()
	self.SetParent(parent)
	self.SetUpVisual(PRIVATESHOP_PATH + "category_big_button_default.sub")
	self.SetOverVisual(PRIVATESHOP_PATH + "category_big_button_over.sub")
	self.SetDownVisual(PRIVATESHOP_PATH + "category_big_button_down.sub")
	self.Hide()

	self.textLine = ui.TextLine_.new()
	self.textLine.SetParent(self)
	self.textLine.SetPosition(18, 2)
	self.textLine.Show()

	self.icon = ui.ImageBox.new()
	self.icon.SetParent(self)
	self.icon.SetPosition(6, 5)
	self.icon.LoadImage(PRIVATESEARCH_PATH + "arrow_down.tga")
	self.icon.Show()

	self.subCategories = {}
	self.id = -1
	self.type = -1
	self.active = false
	self.orig_x = 0
	self.orig_y = 0


# uiprivateshopsearch.py:413 MainCategory.SetID
func SetID(p_id):
	self.id = p_id


# uiprivateshopsearch.py:416 MainCategory.GetID
func GetID():
	return self.id


# uiprivateshopsearch.py:419 MainCategory.SetActive
func SetActive(p_active):
	self.active = p_active
	if p_active:
		self.icon.LoadImage(PRIVATESEARCH_PATH + "arrow_up.tga")
		self.SetUpVisual(PRIVATESHOP_PATH + "category_big_button_down.sub")
		self.SetOverVisual(PRIVATESHOP_PATH + "category_big_button_over.sub")
		self.SetDownVisual(PRIVATESHOP_PATH + "category_big_button_default.sub")
	else:
		self.icon.LoadImage(PRIVATESEARCH_PATH + "arrow_down.tga")
		self.SetUpVisual(PRIVATESHOP_PATH + "category_big_button_default.sub")
		self.SetOverVisual(PRIVATESHOP_PATH + "category_big_button_over.sub")
		self.SetDownVisual(PRIVATESHOP_PATH + "category_big_button_down.sub")


# uiprivateshopsearch.py:435 MainCategory.IsActive
func IsActive():
	return self.active


# uiprivateshopsearch.py:438 MainCategory.SetType
func SetType(p_type):
	self.type = p_type


# uiprivateshopsearch.py:441 MainCategory.GetType
func GetType():
	return self.type


# uiprivateshopsearch.py:444 MainCategory.SetTitle
func SetTitle(title):
	self.textLine.SetText(str(title))


# uiprivateshopsearch.py:447 MainCategory.GetTitle
func GetTitle():
	return self.textLine.GetText()


# uiprivateshopsearch.py:450 MainCategory.AddSubCategory
func AddSubCategory(p_id, subCategory):
	self.subCategories[p_id] = subCategory


# uiprivateshopsearch.py:453 MainCategory.GetSubCategory
func GetSubCategory(p_id):
	return self.subCategories.get(p_id)


# uiprivateshopsearch.py:456 MainCategory.GetSubCategoryCount
func GetSubCategoryCount():
	return self.subCategories.size()


# uiprivateshopsearch.py:459 MainCategory.GetSubCategoryList
func GetSubCategoryList():
	return self.subCategories.values()


# uiprivateshopsearch.py:462 MainCategory.Close
func Close():
	for subCategory in self.subCategories.values():
		subCategory.Hide()
	self.Hide()


# uiprivateshopsearch.py:468 MainCategory.AdjustOriginalPosition
func AdjustOriginalPosition(x = 0, y = 0):
	self.orig_x += x
	self.orig_y += y


# uiprivateshopsearch.py:472 MainCategory.SetOriginalPosition
func SetOriginalPosition(x, y):
	self.orig_x = x
	self.orig_y = y


# uiprivateshopsearch.py:476 MainCategory.AdjustPosition
func AdjustPosition(x = 0, y = 0):
	self.SetPosition(self.orig_x + x, self.orig_y + y)
