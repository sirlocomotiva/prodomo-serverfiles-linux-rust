class_name uiPrivateShopSearch
## Port of `client/root/uiprivateshopsearch.py` (godot_client/PORTING.md).

const FilterSlot = preload("res://ui/uiPrivateShopSearch/filter_slot.gd")
const FilterSelectDialog = preload("res://ui/uiPrivateShopSearch/filter_select_dialog.gd")
const SubCategory = preload("res://ui/uiPrivateShopSearch/sub_category.gd")
const MainCategory = preload("res://ui/uiPrivateShopSearch/main_category.gd")
const RangeFilterWindow = preload("res://ui/uiPrivateShopSearch/range_filter_window.gd")
const TypeValueFilter = preload("res://ui/uiPrivateShopSearch/type_value_filter.gd")
const DropDownList = preload("res://ui/uiPrivateShopSearch/drop_down_list.gd")
const ItemSlot = preload("res://ui/uiPrivateShopSearch/item_slot.gd")
const PrivateShopSeachWindow = preload("res://ui/uiPrivateShopSearch/private_shop_seach_window.gd")

const PRIVATESEARCH_PATH = "d:/ymir work/ui/privatesearch/" # uiprivateshopsearch.py:21
const PRIVATESHOP_PATH = "d:/ymir work/ui/game/premium_private_shop/" # uiprivateshopsearch.py:22
const MAIN_CATEGORY_X = 4 # uiprivateshopsearch.py:24
const SUB_CATEGORY_X = 4 + 16 # uiprivateshopsearch.py:25
const MAIN_CATEGORY_Y = 0 # uiprivateshopsearch.py:26
const NONE_SELECTED = 0 # uiprivateshopsearch.py:28

static var filter_config_template: Dictionary = {} # uiprivateshopsearch.py:30


static func _static_init() -> void:
	filter_config_template = {
		privateShop.FILTER_TYPE_ITEM_VNUM: 0,
		privateShop.FILTER_TYPE_OWNER_NAME: "",
		privateShop.FILTER_TYPE_ITEM_TYPE: -1,
		privateShop.FILTER_TYPE_ITEM_SUBTYPE: -1,
		privateShop.FILTER_TYPE_CLASS: -1,
		privateShop.FILTER_TYPE_GENDER: -1,
		privateShop.FILTER_TYPE_MIN_STACK: 0,
		privateShop.FILTER_TYPE_MAX_STACK: 0,
		privateShop.FILTER_TYPE_MIN_REFINEMENT: 0,
		privateShop.FILTER_TYPE_MAX_REFINEMENT: 0,
		privateShop.FILTER_TYPE_MIN_LEVEL: 0,
		privateShop.FILTER_TYPE_MAX_LEVEL: 0,
		privateShop.FILTER_TYPE_ATTR_1: [0, 0],
		privateShop.FILTER_TYPE_ATTR_2: [0, 0],
		privateShop.FILTER_TYPE_ATTR_3: [0, 0],
		privateShop.FILTER_TYPE_ATTR_4: [0, 0],
		privateShop.FILTER_TYPE_ATTR_5: [0, 0],
		privateShop.FILTER_TYPE_SASH_ABSORPTION: 0,
		privateShop.FILTER_TYPE_ALCHEMY_LEVEL: 0,
		privateShop.FILTER_TYPE_ALCHEMY_CLARITY: 0,
	}


static func make_filter_config() -> Dictionary:
	return filter_config_template.duplicate(true)
