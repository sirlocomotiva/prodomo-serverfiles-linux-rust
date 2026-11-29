class_name uiPrivateShop
## Port of `client/root/uiprivateshop.py` (godot_client/PORTING.md).

const PrivateShopTitleBoard = preload("res://ui/uiPrivateShop/private_shop_title_board.gd")
const PrivateShopDecorationDialog = preload("res://ui/uiPrivateShop/private_shop_decoration_dialog.gd")
const PrivateShopPanel = preload("res://ui/uiPrivateShop/private_shop_panel.gd")

const WINDOW_WIDTH = 196 + 88 # uiprivateshop.py:22
const WINDOW_HEIGHT = 452 # uiprivateshop.py:23
const SHOP_WINDOW_HEIGHT = 365 # uiprivateshop.py:25
const SHOP_WINDOW_Y_POS = 10 # uiprivateshop.py:27
const TAB_BUTTON_Y_DELTA = 20 # uiprivateshop.py:29
const INFORMATION_GROUP_X = 40 # uiprivateshop.py:31
const INFORMATION_GROUP_Y = 361 # uiprivateshop.py:32
const BUTTON_GROUP_X = 22 # uiprivateshop.py:34
const BUTTON_GROUP_Y = 413 # uiprivateshop.py:35

const ROOT_PATH = "d:/ymir work/ui/game/premium_private_shop/" # uiprivateshop.py:38
const UNLOCKED_SLOT_PATH = "d:/ymir work/ui/public/Slot_Base.sub" # uiprivateshop.py:39
const LOCKED_SLOT_PATH = ROOT_PATH + "locked_slot_01.sub" # uiprivateshop.py:40
const RENDER_TARGET_INDEX = 1 # uiprivateshop.py:42

static var SHOP_WINDOW_X_POS: int = 0
static var PRICE_RESTRICTION_IGNORE_DICT: Dictionary = {}
static var g_privateShopPriceDict: Dictionary = {} # uiprivateshop.py:59
static var g_privateShopTitleBoardDict: Dictionary = {} # uiprivateshop.py:60
static var g_openedPrivateShopBoardList: Array = [] # uiprivateshop.py:61


static func _static_init() -> void:
	SHOP_WINDOW_X_POS = wndMgr.GetScreenWidth() - 400
	PRICE_RESTRICTION_IGNORE_DICT = {
		"VNUM": [],
		"TYPE": {
			item.ITEM_TYPE_WEAPON: [],
			item.ITEM_TYPE_ARMOR: [],
			item.ITEM_TYPE_COSTUME: [],
			item.ITEM_TYPE_DS: [],
			item.ITEM_TYPE_BELT: [],
		},
	}


# uiprivateshop.py:63 UpdateTitleBoard
static func UpdateTitleBoard():
	for key in g_privateShopTitleBoardDict.keys():
		var title = g_privateShopTitleBoardDict[key]
		if systemSetting.IsShowSalesText():
			title.Show()
		else:
			title.Hide()
			continue

		var valid_distance = privateShop.MAX_VIEW_DISTANCE * systemSetting.GetPrivateShopViewDistance()
		var current_distance = privateShop.GetMainCharacterDistance(title.vid)

		if current_distance > valid_distance or current_distance < 0:
			title.Hide()
		else:
			title.Show()


# uiprivateshop.py:80 DeleteTitleBoard
static func DeleteTitleBoard(vid):
	if not g_privateShopTitleBoardDict.has(vid):
		return
	g_privateShopTitleBoardDict.erase(vid)
