# Port of `client/root/uiprivateshopsearch.py` class `PrivateShopSeachWindow` (line 1214).
extends "res://ui/ui/script_window.gd"

const FilterSelectDialog = preload("res://ui/uiPrivateShopSearch/filter_select_dialog.gd")
const SubCategory = preload("res://ui/uiPrivateShopSearch/sub_category.gd")
const MainCategory = preload("res://ui/uiPrivateShopSearch/main_category.gd")
const RangeFilterWindow = preload("res://ui/uiPrivateShopSearch/range_filter_window.gd")
const TypeValueFilter = preload("res://ui/uiPrivateShopSearch/type_value_filter.gd")
const DropDownList = preload("res://ui/uiPrivateShopSearch/drop_down_list.gd")
const ItemSlot = preload("res://ui/uiPrivateShopSearch/item_slot.gd")


const PRIVATESEARCH_PATH = "d:/ymir work/ui/privatesearch/"
const MAIN_CATEGORY_X = 4
const SUB_CATEGORY_X = 20
const MAIN_CATEGORY_Y = 0
const NONE_SELECTED = 0

const CLICK_LIMIT_TIME = 3
const PAGE_NUMBER_SIZE = 5
const SUGGESTION_MINIMAL_CHAR_REQ = 3
const ATTRIBUTE_MAX_NUM = 5
const ATTRIBUTE_TYPE = 0
const ATTRIBUTE_VALUE = 1
const MAX_CATEGORY = 12

const FILTER_CATEGORY = 1
const FILTER_DETAILS = 2

const ITEM_SEARCH_MODE = 1
const PLAYER_SEARCH_MODE = 2

const SPECIAL_TITLE_COLOR = 0xff4E3D30
const JOB_MAX_COUNT = 4
const GENDER_MAX_COUNT = 2

var PAGEONE_MAX_SIZE: int = 0
var JOB_NAME_DICT: Dictionary = {}
var GENDER_NAME_DICT: Dictionary = {}
var AFFECT_DICT: Dictionary = {}
var ALCHEMY_LEVEL_DICT: Dictionary = {}
var ALCHEMY_CLARITY_DICT: Dictionary = {}
var CATEGORY_FILTER_DICT: Dictionary = {}

var interface = null
var toolTipItem = null
var questionDialog = null
var itemNamesListBox = null
var filterSelectDialog = null

var mode: int = 0
var filter_mode: int = FILTER_CATEGORY
var search_mode: int = ITEM_SEARCH_MODE
var lastSearchClickTime = -1
var lastBuyClickTime = -1

var selectedItemSet: Dictionary = {} # set emulation: index -> true
var selectedCategory: int = -1
var selectedSubCategory: int = -1
var firstCategoryIndex: int = 0
var activeCategoryList: Array = []

var filterItemDict: Dictionary = {
	"PAGE_1": {},
	"PAGE_2": {},
}
var selectedFilterPage: String = "PAGE_1"
var filter_config: Dictionary = {}

var categoryDict: Dictionary = {}
var itemSlotResultDict: Dictionary = {}
var pageButtonDict = null
var currentPageNumber: int = 1
var pageCount: int = 0
var bigPageCount: int = 1
var toolTip = null

var board = null
var filterButton = null
var saveFilterButton = null
var toggleFilterDialogButton = null
var categoryWindow = null
var categoryScrollBar = null
var searchButton = null
var buyButton = null
var clearSelectedItemButton = null
var fitlerWindow = null
var itemModeButton = null
var playerModeButton = null
var generalPageFilterButton = null
var attrPageFilterButton = null
var clearFilterButton = null
var nameInput = null
var itemResultScrollBar = null
var itemResultWindowMask = null


func _init_tables() -> void:
	PAGEONE_MAX_SIZE = privateShop.RESULT_MAX_NUM * PAGE_NUMBER_SIZE
	JOB_NAME_DICT = {
		NONE_SELECTED: "Nimic.",
		1: localeInfo.Get("JOB_WARRIOR"),
		2: localeInfo.Get("JOB_ASSASSIN"),
		3: localeInfo.Get("JOB_SURA"),
		4: localeInfo.Get("JOB_SHAMAN"),
	}
	GENDER_NAME_DICT = {
		NONE_SELECTED: "Nimic.",
		1: localeInfo.Get("PRIVATE_SHOP_SEARCH_GENDER_MALE"),
		2: localeInfo.Get("PRIVATE_SHOP_SEARCH_GENDER_FEMALE"),
	}
	AFFECT_DICT = {
		NONE_SELECTED: "Nimic.",
		item.APPLY_MAX_HP: uiScriptLocale.Get("SELECT_HP"),
		item.APPLY_MAX_SP: uiScriptLocale.Get("SELECT_SP"),
		item.APPLY_CON: localeInfo.Get("DETAILS_CON"),
		item.APPLY_INT: localeInfo.Get("DETAILS_INT"),
		item.APPLY_STR: localeInfo.Get("DETAILS_STR"),
		item.APPLY_DEX: localeInfo.Get("DETAILS_DEX"),
		item.APPLY_ATT_SPEED: localeInfo.Get("STAT_TOOLTIP_ATT_SPEED"),
		item.APPLY_MOV_SPEED: localeInfo.Get("STAT_TOOLTIP_MOVE_SPEED"),
		item.APPLY_CAST_SPEED: localeInfo.Get("STAT_TOOLTIP_CAST_SPEED"),
		item.APPLY_HP_REGEN: localeInfo.Get("DETAILS_61"),
		item.APPLY_SP_REGEN: localeInfo.Get("DETAILS_62"),
		item.APPLY_POISON_PCT: localeInfo.Get("DETAILS_55"),
		item.APPLY_STUN_PCT: localeInfo.Get("DETAILS_53"),
		item.APPLY_SLOW_PCT: localeInfo.Get("DETAILS_54"),
		item.APPLY_CRITICAL_PCT: localeInfo.Get("DETAILS_20"),
		item.APPLY_PENETRATE_PCT: localeInfo.Get("DETAILS_21"),
		item.APPLY_ATTBONUS_WARRIOR: localeInfo.Get("DETAILS_36"),
		item.APPLY_ATTBONUS_ASSASSIN: localeInfo.Get("DETAILS_37"),
		item.APPLY_ATTBONUS_SURA: localeInfo.Get("DETAILS_38"),
		item.APPLY_ATTBONUS_SHAMAN: localeInfo.Get("DETAILS_39"),
		item.APPLY_ATTBONUS_MONSTER: localeInfo.Get("DETAILS_5"),
		item.APPLY_ATTBONUS_HUMAN: localeInfo.Get("DETAILS_1"),
		item.APPLY_ATTBONUS_ANIMAL: localeInfo.Get("DETAILS_7"),
		item.APPLY_ATTBONUS_ORC: localeInfo.Get("DETAILS_3"),
		item.APPLY_ATTBONUS_MILGYO: localeInfo.Get("DETAILS_8"),
		item.APPLY_ATTBONUS_UNDEAD: localeInfo.Get("DETAILS_4"),
		item.APPLY_ATTBONUS_DEVIL: localeInfo.Get("DETAILS_9"),
		item.APPLY_MAGIC_ATTBONUS_PER: localeInfo.Get("DETAILS_19"),
		item.APPLY_MELEE_MAGIC_ATTBONUS_PER: localeInfo.Get("DETAILS_18"),
		item.APPLY_STEAL_HP: localeInfo.Get("DETAILS_59"),
		item.APPLY_STEAL_SP: localeInfo.Get("DETAILS_60"),
		item.APPLY_KILL_HP_RECOVER: localeInfo.Get("DETAILS_66"),
		item.APPLY_KILL_SP_RECOVER: localeInfo.Get("DETAILS_67"),
		item.APPLY_DAMAGE_SP_RECOVER: localeInfo.Get("DETAILS_62"),
		item.APPLY_IMMUNE_STUN: localeInfo.Get("DETAILS_FAINT_RES"),
		item.APPLY_IMMUNE_SLOW: localeInfo.Get("DETAILS_SLOW_RES"),
		item.APPLY_REFLECT_MELEE: localeInfo.Get("DETAILS_65"),
		item.APPLY_POISON_REDUCE: localeInfo.Get("DETAILS_56"),
		item.APPLY_BLOCK: localeInfo.Get("DETAILS_63"),
		item.APPLY_DODGE: localeInfo.Get("DETAILS_64"),
		item.APPLY_RESIST_SWORD: localeInfo.Get("DETAILS_46"),
		item.APPLY_RESIST_TWOHAND: localeInfo.Get("DETAILS_47"),
		item.APPLY_RESIST_DAGGER: localeInfo.Get("DETAILS_48"),
		item.APPLY_RESIST_BELL: localeInfo.Get("DETAILS_50"),
		item.APPLY_RESIST_FAN: localeInfo.Get("DETAILS_51"),
		item.APPLY_RESIST_BOW: localeInfo.Get("DETAILS_52"),
		item.APPLY_RESIST_ICE: localeInfo.Get("DETAILS_25"),
		item.APPLY_RESIST_EARTH: localeInfo.Get("DETAILS_29"),
		item.APPLY_RESIST_DARK: localeInfo.Get("DETAILS_26"),
		item.APPLY_RESIST_FIRE: localeInfo.Get("DETAILS_27"),
		item.APPLY_RESIST_ELEC: localeInfo.Get("DETAILS_24"),
		item.APPLY_RESIST_WIND: localeInfo.Get("DETAILS_28"),
		item.APPLY_RESIST_MAGIC: localeInfo.Get("DETAILS_76"),
		item.APPLY_RESIST_WARRIOR: localeInfo.Get("DETAILS_41"),
		item.APPLY_RESIST_ASSASSIN: localeInfo.Get("DETAILS_42"),
		item.APPLY_RESIST_SURA: localeInfo.Get("DETAILS_43"),
		item.APPLY_RESIST_SHAMAN: localeInfo.Get("DETAILS_44"),
		item.APPLY_ATT_GRADE_BONUS: localeInfo.Get("DETAILS_12"),
		item.APPLY_DEF_GRADE_BONUS: localeInfo.Get("DETAILS_13"),
		item.APPLY_SKILL_DAMAGE_BONUS: localeInfo.Get("DETAILS_16"),
		item.APPLY_NORMAL_HIT_DAMAGE_BONUS: localeInfo.Get("DETAILS_14"),
		item.APPLY_SKILL_DEFEND_BONUS: localeInfo.Get("DETAILS_17"),
		item.APPLY_NORMAL_HIT_DEFEND_BONUS: localeInfo.Get("DETAILS_15"),
		item.APPLY_EXP_DOUBLE_BONUS: localeInfo.Get("DETAILS_68"),
		item.APPLY_GOLD_DOUBLE_BONUS: localeInfo.Get("DETAILS_69"),
		item.APPLY_ITEM_DROP_BONUS: localeInfo.Get("DETAILS_70"),
	}
	ALCHEMY_LEVEL_DICT = {
		player.DRAGON_SOUL_STEP_LOWEST: localeInfo.Call("DRAGON_SOUL_STRENGTH", [player.DRAGON_SOUL_STEP_LOWEST]),
		player.DRAGON_SOUL_STEP_LOW: localeInfo.Call("DRAGON_SOUL_STRENGTH", [player.DRAGON_SOUL_STEP_LOW]),
		player.DRAGON_SOUL_STEP_MID: localeInfo.Call("DRAGON_SOUL_STRENGTH", [player.DRAGON_SOUL_STEP_MID]),
		player.DRAGON_SOUL_STEP_HIGH: localeInfo.Call("DRAGON_SOUL_STRENGTH", [player.DRAGON_SOUL_STEP_HIGH]),
		player.DRAGON_SOUL_STEP_HIGHEST: localeInfo.Call("DRAGON_SOUL_STRENGTH", [player.DRAGON_SOUL_STEP_HIGHEST]),
	}
	ALCHEMY_CLARITY_DICT = {
		player.DRAGON_SOUL_GRADE_NORMAL: localeInfo.Get("DRAGON_SOUL_STEP_LEVEL1"),
		player.DRAGON_SOUL_GRADE_BRILLIANT: localeInfo.Get("DRAGON_SOUL_STEP_LEVEL2"),
		player.DRAGON_SOUL_GRADE_RARE: localeInfo.Get("DRAGON_SOUL_STEP_LEVEL3"),
		player.DRAGON_SOUL_GRADE_ANCIENT: localeInfo.Get("DRAGON_SOUL_STEP_LEVEL4"),
		player.DRAGON_SOUL_GRADE_LEGENDARY: localeInfo.Get("DRAGON_SOUL_STEP_LEVEL5"),
	}
	CATEGORY_FILTER_DICT = {
		0: [
			item.ITEM_TYPE_WEAPON,
			localeInfo.Get("CATEGORY_EQUIPMENT_WEAPON"),
			{
				item.WEAPON_SWORD: localeInfo.Get("CATEGORY_WEAPON_WEAPON_SWORD"),
				item.WEAPON_TWO_HANDED: localeInfo.Get("CATEGORY_WEAPON_WEAPON_TWO_HANDED"),
				item.WEAPON_DAGGER: localeInfo.Get("CATEGORY_WEAPON_WEAPON_DAGGER"),
				item.WEAPON_BOW: localeInfo.Get("CATEGORY_WEAPON_WEAPON_BOW"),
				item.WEAPON_ARROW: localeInfo.Get("CATEGORY_WEAPON_WEAPON_ARROW"),
				item.WEAPON_BELL: localeInfo.Get("CATEGORY_WEAPON_WEAPON_BELL"),
				item.WEAPON_FAN: localeInfo.Get("CATEGORY_WEAPON_WEAPON_FAN"),
			},
		],
		1: [
			item.ITEM_TYPE_ARMOR,
			localeInfo.Get("CATEGORY_EQUIPMENT_ARMOR"),
			{
				item.ARMOR_BODY: localeInfo.Get("CATEGORY_ARMOR_ARMOR_BODY"),
				item.ARMOR_HEAD: localeInfo.Get("CATEGORY_ARMOR_ARMOR_HEAD"),
				item.ARMOR_SHIELD: localeInfo.Get("CATEGORY_ARMOR_ARMOR_SHIELD"),
				item.ARMOR_WRIST: localeInfo.Get("CATEGORY_JEWELRY_ARMOR_WRIST"),
				item.ARMOR_FOOTS: localeInfo.Get("CATEGORY_JEWELRY_ARMOR_FOOTS"),
				item.ARMOR_NECK: localeInfo.Get("CATEGORY_JEWELRY_ARMOR_NECK"),
				item.ARMOR_EAR: localeInfo.Get("CATEGORY_JEWELRY_ARMOR_EAR"),
			},
		],
		2: [
			item.ITEM_TYPE_COSTUME,
			localeInfo.Get("CATEGORY_COSTUMES"),
			{
				item.COSTUME_TYPE_BODY: localeInfo.Get("CATEGORY_COSTUMES_COSTUME_BODY"),
				item.COSTUME_TYPE_HAIR: localeInfo.Get("CATEGORY_COSTUMES_COSTUME_HAIR"),
			},
		],
		3: [
			item.ITEM_TYPE_DS,
			localeInfo.Get("CATEGORY_DRAGON_STONE"),
			{
				item.DS_SLOT1: localeInfo.Get("PRIVATESHOPSEARCH_DS_WHITE"),
				item.DS_SLOT2: localeInfo.Get("PRIVATESHOPSEARCH_DS_RED"),
				item.DS_SLOT3: localeInfo.Get("PRIVATESHOPSEARCH_DS_GREEN"),
				item.DS_SLOT4: localeInfo.Get("PRIVATESHOPSEARCH_DS_BLUE"),
				item.DS_SLOT5: localeInfo.Get("PRIVATESHOPSEARCH_DS_YELLOW"),
				item.DS_SLOT6: localeInfo.Get("PRIVATESHOPSEARCH_DS_BLACK"),
			},
		],
	}


# uiprivateshopsearch.py:1413 PrivateShopSeachWindow.__init__
func _init():
	super._init()
	_init_tables()
	self.mode = privateShop.MODE_NONE
	self.filter_config = uiPrivateShopSearch.make_filter_config()
	self.toolTip = uiToolTip.ToolTip.new()
	self.toolTip.HideToolTip()
	self.__LoadWindow()


# uiprivateshopsearch.py:1460 PrivateShopSeachWindow.__LoadWindow
func __LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/PrivateShopSearchWindow.py")

	self.board = self.GetChild("board")
	self.board.SetCloseEvent(Callable(self, "Close"))

	self.filterButton = self.GetChild("FilterButton")
	self.filterButton.SetEvent(Callable(self, "ChangeFilterMode"))

	self.saveFilterButton = self.GetChild("SaveFilterButton")
	self.saveFilterButton.SetEvent(Callable(self, "OnSaveFilter"))

	self.toggleFilterDialogButton = self.GetChild("ToggleFilterDialogButton")
	self.toggleFilterDialogButton.SetEvent(Callable(self, "OnToggleFilterDialog"))

	self.categoryWindow = self.GetChild("CategoryWindow")
	self.categoryScrollBar = self.GetChild("CategoryScrollBar")
	self.categoryScrollBar.SetScrollEvent(Callable(self, "OnCategoryScroll"))

	self.searchButton = self.GetChild("SearchButton")
	self.searchButton.SetEvent(Callable(self, "Search"))

	self.buyButton = self.GetChild("BuyButton")
	self.buyButton.SetEvent(Callable(self, "Buy"))

	self.clearSelectedItemButton = self.GetChild("ClearSelectedItemButton")
	self.clearSelectedItemButton.SetEvent(Callable(self, "ClearSelectedItem"))

	self.fitlerWindow = self.GetChild("FilterWindow")
	self.fitlerWindow.Hide()

	self.itemModeButton = self.GetChild("ItemModeButton")
	self.itemModeButton.SetEvent(Callable(self, "SetItemSearchMode"))

	self.playerModeButton = self.GetChild("PlayerModeButton")
	self.playerModeButton.SetEvent(Callable(self, "SetPlayerSearchMode"))

	self.generalPageFilterButton = self.GetChild("GeneralFilterModeButton")
	self.generalPageFilterButton.SetEvent(Callable(self, "SelectFilterPage").bind("PAGE_1"))

	self.attrPageFilterButton = self.GetChild("AttrFilterModeButton")
	self.attrPageFilterButton.SetEvent(Callable(self, "SelectFilterPage").bind("PAGE_2"))

	self.clearFilterButton = self.GetChild("ClearFilterButton")
	self.clearFilterButton.SetEvent(Callable(self, "ClearFilter"))

	self.nameInput = self.GetChild("NameInput")
	self.nameInput.SetEscapeEvent(Callable(self, "Close"))
	self.nameInput.SetUpdateEvent(Callable(self, "__OnNameInputUpdate"))
	self.nameInput.SetTabEvent(Callable(self, "__SetNameInputResult"))

	self.itemResultScrollBar = self.GetChild("ItemResultScrollBar")
	self.itemResultScrollBar.SetScrollEvent(Callable(self, "OnItemResultScroll"))
	self.itemResultScrollBar.Hide()

	self.pageButtonDict = {
		"PAGE_FIRST_PREV": self.GetChild("FirstPrevButton"),
		"PAGE_PREV": self.GetChild("PrevButton"),
		"PAGE_1": self.GetChild("Page1Button"),
		"PAGE_2": self.GetChild("Page2Button"),
		"PAGE_3": self.GetChild("Page3Button"),
		"PAGE_4": self.GetChild("Page4Button"),
		"PAGE_5": self.GetChild("Page5Button"),
		"PAGE_NEXT": self.GetChild("NextButton"),
		"PAGE_LAST_NEXT": self.GetChild("LastNextButton"),
	}

	self.pageButtonDict["PAGE_FIRST_PREV"].SetEvent(Callable(self, "FirstPrevPage"))
	self.pageButtonDict["PAGE_PREV"].SetEvent(Callable(self, "PrevPage"))
	self.pageButtonDict["PAGE_1"].SetEvent(Callable(self, "SelectPage").bind(1))
	self.pageButtonDict["PAGE_2"].SetEvent(Callable(self, "SelectPage").bind(2))
	self.pageButtonDict["PAGE_3"].SetEvent(Callable(self, "SelectPage").bind(3))
	self.pageButtonDict["PAGE_4"].SetEvent(Callable(self, "SelectPage").bind(4))
	self.pageButtonDict["PAGE_5"].SetEvent(Callable(self, "SelectPage").bind(5))
	self.pageButtonDict["PAGE_NEXT"].SetEvent(Callable(self, "NextPage"))
	self.pageButtonDict["PAGE_LAST_NEXT"].SetEvent(Callable(self, "LastNextPage"))

	self.itemResultWindowMask = self.GetChild("ItemResultWindowMask")

	self.filterButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("FILTER"))
	self.filterButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.buyButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("BUY"))
	self.buyButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.toggleFilterDialogButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("FILTER_SELECT"))
	self.toggleFilterDialogButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.saveFilterButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("SAVE_FILTER"))
	self.saveFilterButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.searchButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("SEARCH"))
	self.searchButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.clearSelectedItemButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("CLEAR_SELECTED_ITEMS"))
	self.clearSelectedItemButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.itemModeButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("ITEM_MODE"))
	self.itemModeButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.playerModeButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("PLAYER_MODE"))
	self.playerModeButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.generalPageFilterButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("GENERAL_FILTER"))
	self.generalPageFilterButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.attrPageFilterButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("ATTR_FILTER"))
	self.attrPageFilterButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.clearFilterButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("CLEAR_FILTER"))
	self.clearFilterButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.pageButtonDict["PAGE_FIRST_PREV"].SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("PAGE_FIRST_PREV"))
	self.pageButtonDict["PAGE_FIRST_PREV"].SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.pageButtonDict["PAGE_PREV"].SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("PAGE_PREV"))
	self.pageButtonDict["PAGE_PREV"].SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.pageButtonDict["PAGE_NEXT"].SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("PAGE_NEXT"))
	self.pageButtonDict["PAGE_NEXT"].SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.pageButtonDict["PAGE_LAST_NEXT"].SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("PAGE_LAST_NEXT"))
	self.pageButtonDict["PAGE_LAST_NEXT"].SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))

	self.__MakeResultSlots()
	self.__MakeFilter()
	self.SelectFilterPage("PAGE_1")

	self.__MakeCategoryButton()
	self.__ShowCategory()

	self.itemNamesListBox = DropDownList.new(self, 8, 57 + 19)
	self.itemNamesListBox.SetSize(140)
	self.itemNamesListBox.SetEvent(Callable(self, "SelectItem"))

	self.filterSelectDialog = FilterSelectDialog.new(self)
	self.filterSelectDialog.SetParent(self)
	self.filterSelectDialog.SetPosition(175, 55)

	self.SetItemSearchMode()
	self.HidePageButton()
	self.buyButton.Hide()


# uiprivateshopsearch.py:1620 PrivateShopSeachWindow.__MakeResultSlots
func __MakeResultSlots():
	for i in range(privateShop.RESULT_MAX_NUM):
		var slot = ItemSlot.new(self.itemResultWindowMask, 3, 0)
		slot.SetClippingMaskWindow(self.itemResultWindowMask)
		slot.SetOnOverInItemEvent(Callable(self, "OverInItem"))
		slot.SetOnOverOutItemEvent(Callable(self, "OverOutItem"))
		slot.SetOnSelectEvent(Callable(self, "OnSelectItem"))
		if self.toolTip:
			slot.SetToolTip(self.toolTip)
		slot.SetOnContactSellerEvent(Callable(self, "OnContactSeller"))
		slot.SetOnSearchSellerEvent(Callable(self, "OnSearchSeller"))
		slot.Hide()
		self.itemSlotResultDict[i] = slot


# uiprivateshopsearch.py:1634 PrivateShopSeachWindow.__MakeCategoryButton
func __MakeCategoryButton():
	var idx = 0
	var keys = self.CATEGORY_FILTER_DICT.keys()
	keys.sort()
	for k in keys:
		var entry = self.CATEGORY_FILTER_DICT[k]
		var catType = entry[0]
		var catName = entry[1]
		var subcategoryDict = entry[2]

		var category = MainCategory.new(self.categoryWindow)
		category.SetID(idx)
		category.SetTitle(catName)
		category.SetType(catType)
		category.SAFE_SetEvent(Callable(self, "OnClickMainCategory").bind(idx))
		category.SetClippingMaskWindow(self.categoryWindow)
		category.Hide()

		var subKeys = subcategoryDict.keys()
		subKeys.sort()
		for subtype in subKeys:
			idx += 1
			var subCategory = SubCategory.new(self.categoryWindow)
			subCategory.SetID(idx)
			subCategory.SetTitle(subcategoryDict[subtype])
			subCategory.SetSubType(subtype)
			subCategory.SAFE_SetEvent(Callable(self, "OnClickSubCategory").bind(idx))
			subCategory.SetClippingMaskWindow(self.categoryWindow)
			subCategory.Hide()
			category.AddSubCategory(idx, subCategory)

		self.categoryDict[category.GetID()] = category
		idx += 1


# uiprivateshopsearch.py:1663 PrivateShopSeachWindow.__MakeFilter
func __MakeFilter():
	self.__MakeFilterDefault()
	self.__MakeFilterAttributes()


# uiprivateshopsearch.py:1667 PrivateShopSeachWindow.__MakeFilterDefault
func __MakeFilterDefault():
	var Y_POS = 6

	var classifiersBackground = ui.ImageBox.new()
	classifiersBackground.SetParent(self.fitlerWindow)
	classifiersBackground.LoadImage(PRIVATESEARCH_PATH + "title.tga")
	classifiersBackground.SetPosition(0, Y_POS)
	classifiersBackground.SetWindowHorizontalAlignCenter()
	classifiersBackground.Show()
	self.filterItemDict["PAGE_1"]["classifiersBackground"] = classifiersBackground

	var classifiersTitle = ui.TextLine_.new()
	classifiersTitle.SetParent(self.fitlerWindow)
	classifiersTitle.SetPosition(int(self.fitlerWindow.GetWidth() / 2), Y_POS + 3)
	classifiersTitle.SetHorizontalAlignCenter()
	classifiersTitle.SetText(localeInfo.Get("PRIVATE_SHOP_SEARCH_TITLE_CLASSIFIERS"))
	classifiersTitle.SetPackedFontColor(0xFFFEE3AE)
	classifiersTitle.Show()
	self.filterItemDict["PAGE_1"]["classifiersTitle"] = classifiersTitle

	Y_POS += 75
	var limitsBackground = ui.ImageBox.new()
	limitsBackground.SetParent(self.fitlerWindow)
	limitsBackground.LoadImage(PRIVATESEARCH_PATH + "title.tga")
	limitsBackground.SetPosition(0, Y_POS)
	limitsBackground.SetWindowHorizontalAlignCenter()
	limitsBackground.Show()
	self.filterItemDict["PAGE_1"]["limitsBackground"] = limitsBackground

	var limitsTitle = ui.TextLine_.new()
	limitsTitle.SetParent(self.fitlerWindow)
	limitsTitle.SetPosition(int(self.fitlerWindow.GetWidth() / 2), Y_POS + 3)
	limitsTitle.SetHorizontalAlignCenter()
	limitsTitle.SetText(localeInfo.Get("PRIVATE_SHOP_SEARCH_TITLE_LIMITS"))
	limitsTitle.SetPackedFontColor(0xFFFEE3AE)
	limitsTitle.Show()
	self.filterItemDict["PAGE_1"]["limitsTitle"] = limitsTitle

	Y_POS += 25
	var stackLimit = RangeFilterWindow.new(self.fitlerWindow)
	stackLimit.SetPosition(0, Y_POS)
	stackLimit.SetWindowHorizontalAlignCenter()
	stackLimit.SetTitle(localeInfo.Get("PRIVATE_SHOP_SEARCH_LIMIT_STACK"))
	stackLimit.Show()
	self.filterItemDict["PAGE_1"]["stackLimit"] = stackLimit

	Y_POS += stackLimit.GetHeight() + 8
	var refinementLimit = RangeFilterWindow.new(self.fitlerWindow)
	refinementLimit.SetPosition(0, Y_POS)
	refinementLimit.SetWindowHorizontalAlignCenter()
	refinementLimit.SetTitle(localeInfo.Get("PRIVATE_SHOP_SEARCH_LIMIT_REFINEMENT"))
	refinementLimit.Show()
	self.filterItemDict["PAGE_1"]["refinementLimit"] = refinementLimit

	Y_POS += refinementLimit.GetHeight() + 8
	var levelLimit = RangeFilterWindow.new(self.fitlerWindow)
	levelLimit.SetPosition(0, Y_POS)
	levelLimit.SetWindowHorizontalAlignCenter()
	levelLimit.SetTitle(localeInfo.Get("PRIVATE_SHOP_SEARCH_LIMIT_LEVEL"))
	levelLimit.Show()
	self.filterItemDict["PAGE_1"]["levelLimit"] = levelLimit

	stackLimit.SetMinInputTabEvent(Callable(stackLimit, "SelectMaxInput"))
	stackLimit.SetMaxInputTabEvent(Callable(stackLimit, "SelectMinInput"))
	stackLimit.SetMinInputReturnEvent(Callable(stackLimit, "SelectMaxInput"))
	stackLimit.SetMaxInputReturnEvent(Callable(refinementLimit, "SelectMinInput"))
	stackLimit.SetMinInputEscapeEvent(Callable(self, "Close"))
	stackLimit.SetMaxInputEscapeEvent(Callable(self, "Close"))
	stackLimit.SetMinInputUpdateEvent(Callable(self, "OnChangeMinStack"))
	stackLimit.SetMaxInputUpdateEvent(Callable(self, "OnChangeMaxStack"))
	stackLimit.SetInputMaxLenght(3)

	refinementLimit.SetMinInputTabEvent(Callable(refinementLimit, "SelectMaxInput"))
	refinementLimit.SetMaxInputTabEvent(Callable(refinementLimit, "SelectMinInput"))
	refinementLimit.SetMinInputReturnEvent(Callable(refinementLimit, "SelectMaxInput"))
	refinementLimit.SetMaxInputReturnEvent(Callable(levelLimit, "SelectMinInput"))
	refinementLimit.SetMinInputEscapeEvent(Callable(self, "Close"))
	refinementLimit.SetMaxInputEscapeEvent(Callable(self, "Close"))
	refinementLimit.SetMinInputUpdateEvent(Callable(self, "OnChangeMinRefinement"))
	refinementLimit.SetMaxInputUpdateEvent(Callable(self, "OnChangeMaxRefinement"))
	refinementLimit.SetInputMaxLenght(1)

	levelLimit.SetMinInputTabEvent(Callable(levelLimit, "SelectMaxInput"))
	levelLimit.SetMaxInputTabEvent(Callable(levelLimit, "SelectMinInput"))
	levelLimit.SetMinInputReturnEvent(Callable(levelLimit, "SelectMaxInput"))
	levelLimit.SetMaxInputReturnEvent(Callable(stackLimit, "SelectMinInput"))
	levelLimit.SetMinInputEscapeEvent(Callable(self, "Close"))
	levelLimit.SetMaxInputEscapeEvent(Callable(self, "Close"))
	levelLimit.SetMinInputUpdateEvent(Callable(self, "OnChangeMinLevel"))
	levelLimit.SetMaxInputUpdateEvent(Callable(self, "OnChangeMaxLevel"))
	levelLimit.SetInputMaxLenght(3)

	Y_POS = 55
	var genderSelectSlot = ui.DynamicComboBoxImage.new(self.fitlerWindow, "d:/ymir work/ui/privatesearch/private_leftSlotImg.sub", 25, Y_POS)
	for key in self.GENDER_NAME_DICT.keys():
		genderSelectSlot.InsertItem(key, self.GENDER_NAME_DICT[key])
	genderSelectSlot.SetDefaultTitle(localeInfo.Get("PRIVATE_SHOP_SEARCH_SELECT_GENDER"))
	genderSelectSlot.SetEvent(Callable(self, "OnChangeGender"))
	genderSelectSlot.Show()
	self.filterItemDict["PAGE_1"]["genderSelectSlot"] = genderSelectSlot

	Y_POS -= genderSelectSlot.GetHeight() + 6
	var classSelectSlot = ui.DynamicComboBoxImage.new(self.fitlerWindow, "d:/ymir work/ui/privatesearch/private_leftSlotImg.sub", 25, Y_POS)
	for key in self.JOB_NAME_DICT.keys():
		classSelectSlot.InsertItem(key, self.JOB_NAME_DICT[key])
	classSelectSlot.SetDefaultTitle(localeInfo.Get("PRIVATE_SHOP_SEARCH_SELECT_JOB"))
	classSelectSlot.SetEvent(Callable(self, "OnChangeClass"))
	classSelectSlot.Show()
	self.filterItemDict["PAGE_1"]["classSelectSlot"] = classSelectSlot


# uiprivateshopsearch.py:1787 PrivateShopSeachWindow.__MakeFilterAttributes
func __MakeFilterAttributes():
	var Y_POS = 6

	var attributesBackground = ui.ImageBox.new()
	attributesBackground.SetParent(self.fitlerWindow)
	attributesBackground.LoadImage(PRIVATESEARCH_PATH + "title.tga")
	attributesBackground.SetPosition(0, Y_POS)
	attributesBackground.SetWindowHorizontalAlignCenter()
	attributesBackground.Show()
	self.filterItemDict["PAGE_2"]["attributesBackground"] = attributesBackground

	var attributesTitle = ui.TextLine_.new()
	attributesTitle.SetParent(self.fitlerWindow)
	attributesTitle.SetPosition(int(self.fitlerWindow.GetWidth() / 2), Y_POS + 3)
	attributesTitle.SetHorizontalAlignCenter()
	attributesTitle.SetText(localeInfo.Get("PRIVATE_SHOP_SEARCH_TITLE_ATTRIBUTES"))
	attributesTitle.SetPackedFontColor(0xFFFEE3AE)
	attributesTitle.Show()
	self.filterItemDict["PAGE_2"]["attributesTitle"] = attributesTitle

	Y_POS = 147
	var alchemyBackground = ui.ImageBox.new()
	alchemyBackground.SetParent(self.fitlerWindow)
	alchemyBackground.LoadImage(PRIVATESEARCH_PATH + "title.tga")
	alchemyBackground.SetPosition(0, Y_POS)
	alchemyBackground.SetWindowHorizontalAlignCenter()
	alchemyBackground.Show()
	self.filterItemDict["PAGE_2"]["alchemyBackground"] = alchemyBackground

	var alchemyTitle = ui.TextLine_.new()
	alchemyTitle.SetParent(self.fitlerWindow)
	alchemyTitle.SetPosition(int(self.fitlerWindow.GetWidth() / 2), Y_POS + 3)
	alchemyTitle.SetHorizontalAlignCenter()
	alchemyTitle.SetText(localeInfo.Get("PRIVATE_SHOP_SEARCH_TITLE_ALCHEMY"))
	alchemyTitle.SetPackedFontColor(0xFFFEE3AE)
	alchemyTitle.Show()
	self.filterItemDict["PAGE_2"]["alchemyTitle"] = alchemyTitle

	Y_POS += 48
	var alchemyClaritySelectSlot = ui.DynamicComboBoxImage.new(self.fitlerWindow, "d:/ymir work/ui/privatesearch/private_leftSlotImg.sub", 25, Y_POS)
	for key in self.ALCHEMY_CLARITY_DICT.keys():
		alchemyClaritySelectSlot.InsertItem(key, self.ALCHEMY_CLARITY_DICT[key])
	alchemyClaritySelectSlot.SetDefaultTitle(localeInfo.Get("PRIVATE_SHOP_SEARCH_SELECT_ALCHEMY_CLARITY"))
	alchemyClaritySelectSlot.SetEvent(Callable(self, "OnChangeAlchemyClarity"))
	alchemyClaritySelectSlot.Show()
	self.filterItemDict["PAGE_2"]["alchemyClaritySelectSlot"] = alchemyClaritySelectSlot

	Y_POS -= alchemyClaritySelectSlot.GetHeight() + 6
	var alchemyLevelSelectSlot = ui.DynamicComboBoxImage.new(self.fitlerWindow, "d:/ymir work/ui/privatesearch/private_leftSlotImg.sub", 25, Y_POS)
	for key in self.ALCHEMY_LEVEL_DICT.keys():
		alchemyLevelSelectSlot.InsertItem(key, self.ALCHEMY_LEVEL_DICT[key])
	alchemyLevelSelectSlot.SetDefaultTitle(localeInfo.Get("PRIVATE_SHOP_SEARCH_SELECT_ALCHEMY_LEVEL"))
	alchemyLevelSelectSlot.SetEvent(Callable(self, "OnChangeAlchemyLevel"))
	alchemyLevelSelectSlot.Show()
	self.filterItemDict["PAGE_2"]["alchemyLevelSelectSlot"] = alchemyLevelSelectSlot

	Y_POS = 122
	var acceTypeValueFilter = TypeValueFilter.new(self.fitlerWindow, 3, Y_POS)
	acceTypeValueFilter.SetDefaultTitle(localeInfo.Get("PRIVATE_SHOP_SEARCH_SELECT_SASH_ABSORPTION"))
	acceTypeValueFilter.SetInputMaxLenght(2)
	acceTypeValueFilter.SetInputEscapeEvent(Callable(self, "Close"))
	acceTypeValueFilter.SetValueChangeEvent(Callable(self, "OnChangeSashAbsorption"))
	acceTypeValueFilter.Show()
	self.filterItemDict["PAGE_2"]["acceTypeValueFilter"] = acceTypeValueFilter

	Y_POS -= acceTypeValueFilter.GetHeight() + 1

	var temp_attr_filter_list: Array = []
	for i in range(5):
		var attrFilter = TypeValueFilter.new(self.fitlerWindow, 3, Y_POS)
		for key in self.AFFECT_DICT.keys():
			attrFilter.InsertItem(key, self.AFFECT_DICT[key])
		attrFilter.SetDefaultTitle(str(localeInfo.Get("PRIVATE_SHOP_SEARCH_SELECT_ATTR")) % (5 - i))
		attrFilter.SetInputMaxLenght(4)
		attrFilter.Show()
		temp_attr_filter_list.append(attrFilter)
		Y_POS -= attrFilter.GetHeight() + 1

	temp_attr_filter_list.reverse()
	for i in range(temp_attr_filter_list.size()):
		var f = temp_attr_filter_list[i]
		var next_filter_idx = i + 1
		if next_filter_idx >= temp_attr_filter_list.size():
			next_filter_idx = 0
		f.SetInputTabEvent(Callable(temp_attr_filter_list[next_filter_idx], "SelectInput"))
		f.SetInputReturnEvent(Callable(temp_attr_filter_list[next_filter_idx], "SelectInput"))
		f.SetInputEscapeEvent(Callable(self, "Close"))
		f.SetTypeChangeEvent(func(t): self.OnChangeAttrType(i + 1, t))
		f.SetValueChangeEvent(func(v): self.OnChangeAttrValue(i + 1, v))
		self.filterItemDict["PAGE_2"]["attributeTypeValueFilter%d" % (i + 1)] = f


# uiprivateshopsearch.py:1896 PrivateShopSeachWindow.SetItemSearchMode
func SetItemSearchMode():
	self.itemModeButton.Down()
	self.playerModeButton.SetUp()
	self.search_mode = ITEM_SEARCH_MODE

	self.nameInput.SetMax(item.ITEM_NAME_MAX_LEN)
	self.nameInput.SetBackgroundText("")
	self.nameInput.SetText("")
	self.nameInput.SetFocus()

	if self.itemNamesListBox.IsOpened():
		self.itemNamesListBox.CloseListBox()

	self.filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] = 0
	self.filter_config[privateShop.FILTER_TYPE_OWNER_NAME] = ""


# uiprivateshopsearch.py:1913 PrivateShopSeachWindow.SetPlayerSearchMode
func SetPlayerSearchMode():
	self.itemModeButton.SetUp()
	self.playerModeButton.Down()
	self.search_mode = PLAYER_SEARCH_MODE

	self.nameInput.SetMax(player.CHARACTER_NAME_MAX_LEN)
	self.nameInput.SetBackgroundText("")
	self.nameInput.SetText("")
	self.nameInput.SetFocus()

	if self.itemNamesListBox.IsOpened():
		self.itemNamesListBox.CloseListBox()

	self.filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] = 0
	self.filter_config[privateShop.FILTER_TYPE_OWNER_NAME] = ""


# uiprivateshopsearch.py:1930 PrivateShopSeachWindow.GetSearchMode
func GetSearchMode():
	return self.search_mode


# uiprivateshopsearch.py:1933 PrivateShopSeachWindow.SelectFilterPage
func SelectFilterPage(page):
	self.selectedFilterPage = page
	for key in self.filterItemDict.keys():
		for ui_elem in self.filterItemDict[key].values():
			if key == page:
				ui_elem.Show()
			else:
				ui_elem.Hide()

	if page == "PAGE_1":
		self.generalPageFilterButton.Down()
		self.attrPageFilterButton.SetUp()
	elif page == "PAGE_2":
		self.generalPageFilterButton.SetUp()
		self.attrPageFilterButton.Down()

	self.SetFocus()


# uiprivateshopsearch.py:1953 PrivateShopSeachWindow.__HideCategory
func __HideCategory():
	for category in self.categoryDict.values():
		category.Close()
	self.categoryScrollBar.Hide()


# uiprivateshopsearch.py:1959 PrivateShopSeachWindow.__ShowCategory
func __ShowCategory():
	self.__RefreshCategory()


# uiprivateshopsearch.py:1962 PrivateShopSeachWindow.__RefreshCategory
func __RefreshCategory():
	self.__HideCategory()
	self.activeCategoryList = []
	var POS_Y = MAIN_CATEGORY_Y

	self.filter_config[privateShop.FILTER_TYPE_ITEM_TYPE] = -1
	self.filter_config[privateShop.FILTER_TYPE_ITEM_SUBTYPE] = -1

	var catKeys = self.categoryDict.keys()
	catKeys.sort()
	if self.selectedCategory < 0:
		for id in catKeys:
			self.activeCategoryList.append(self.categoryDict[id])
	else:
		for id in catKeys:
			var category = self.categoryDict[id]
			self.activeCategoryList.append(category)
			if id == self.selectedCategory:
				self.activeCategoryList.append_array(category.GetSubCategoryList())

	for category in self.activeCategoryList:
		if category.GetID() == self.selectedCategory or category.GetID() == self.selectedSubCategory:
			category.SetActive(true)
			if category is MainCategory:
				self.filter_config[privateShop.FILTER_TYPE_ITEM_TYPE] = category.GetType()
			else:
				self.filter_config[privateShop.FILTER_TYPE_ITEM_SUBTYPE] = category.GetSubType()
		else:
			category.SetActive(false)

		var POS_X = MAIN_CATEGORY_X
		if not self.categoryDict.has(category.GetID()):
			POS_X = SUB_CATEGORY_X

		category.SetOriginalPosition(POS_X, POS_Y)
		category.Show()
		POS_Y += 20

	var itemCount = self.activeCategoryList.size()
	var span = 20 * itemCount - 2
	if itemCount > 0 and span > self.categoryWindow.GetHeight():
		if self.filter_mode == FILTER_CATEGORY:
			self.categoryScrollBar.SetSpan(span - self.categoryWindow.GetHeight())
			self.categoryScrollBar.SetMiddleBarSize(7.0 / float(itemCount))
			self.categoryScrollBar.SetPos(self.categoryScrollBar.GetPos())
			self.categoryScrollBar.SetScrollStep(1.0 / float(itemCount))
			self.categoryScrollBar.Show()
	else:
		self.categoryScrollBar.SetPos(0.0)
		self.categoryScrollBar.Hide()

	self.OnCategoryScroll()


# uiprivateshopsearch.py:2020 PrivateShopSeachWindow.OnClickMainCategory
func OnClickMainCategory(id):
	var resetState = (self.selectedCategory == id)

	if not resetState and self.search_mode == ITEM_SEARCH_MODE:
		if not str(self.nameInput.GetText()).is_empty():
			self.nameInput.SetText("")
			self.nameInput.SetBackgroundText("")
			self.SetFocus()
			self.filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] = 0

	var catKeys = self.categoryDict.keys()
	catKeys.sort()
	for cat_id in catKeys:
		if cat_id == self.selectedCategory and not resetState:
			self.categoryDict[cat_id].SetActive(true)
		else:
			self.categoryDict[cat_id].SetActive(false)

	if resetState:
		self.selectedCategory = -1
		self.selectedSubCategory = -1
	else:
		self.selectedCategory = id

	self.__RefreshCategory()


# uiprivateshopsearch.py:2045 PrivateShopSeachWindow.OnClickSubCategory
func OnClickSubCategory(id):
	self.selectedSubCategory = id
	if self.search_mode == ITEM_SEARCH_MODE:
		if not str(self.nameInput.GetText()).is_empty():
			self.nameInput.SetText("")
			self.nameInput.SetBackgroundText("")
			self.SetFocus()
			self.filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] = 0
	self.__RefreshCategory()


# uiprivateshopsearch.py:2058 PrivateShopSeachWindow.OnCategoryScroll
func OnCategoryScroll():
	var pos = self.categoryScrollBar.GetPos() * self.categoryScrollBar.GetSpan()
	if not self.categoryScrollBar.IsShow():
		pos = 0.0
	for category in self.activeCategoryList:
		var x = 8 if not self.categoryScrollBar.IsShow() else 0
		category.AdjustPosition(x, -pos)


# uiprivateshopsearch.py:2071 PrivateShopSeachWindow.OnMouseWheel
func OnMouseWheel(nLen):
	if self.categoryWindow.IsInWindowRect() and self.filter_mode == FILTER_CATEGORY:
		if self.categoryScrollBar.IsShow():
			if nLen > 0:
				self.categoryScrollBar.OnUp()
				return true
			elif nLen < 0:
				self.categoryScrollBar.OnDown()
				return true
	elif self.itemResultWindowMask.IsInWindowRect():
		if self.itemResultScrollBar.IsShow():
			if nLen > 0:
				self.itemResultScrollBar.OnUp()
				return true
			elif nLen < 0:
				self.itemResultScrollBar.OnDown()
				return true
	return false


# uiprivateshopsearch.py:2093 PrivateShopSeachWindow.ChangeFilterMode
func ChangeFilterMode():
	if self.filter_mode == FILTER_CATEGORY:
		self.fitlerWindow.Show()
		self.categoryWindow.Hide()
		self.filter_mode = FILTER_DETAILS
	elif self.filter_mode == FILTER_DETAILS:
		self.fitlerWindow.Hide()
		self.categoryWindow.Show()
		self.filter_mode = FILTER_CATEGORY


# uiprivateshopsearch.py:2104 PrivateShopSeachWindow.OnChangeClass
func OnChangeClass(value):
	self.filter_config[privateShop.FILTER_TYPE_CLASS] = value - 1
	if value:
		self.filterItemDict["PAGE_1"]["classSelectSlot"].SetTitle(self.JOB_NAME_DICT[value])
	else:
		self.filterItemDict["PAGE_1"]["classSelectSlot"].UseDefaultTitle()


# uiprivateshopsearch.py:2113 PrivateShopSeachWindow.OnChangeGender
func OnChangeGender(value):
	self.filter_config[privateShop.FILTER_TYPE_GENDER] = value - 1
	if value:
		self.filterItemDict["PAGE_1"]["genderSelectSlot"].SetTitle(self.GENDER_NAME_DICT[value])
	else:
		self.filterItemDict["PAGE_1"]["genderSelectSlot"].UseDefaultTitle()


# uiprivateshopsearch.py:2122 PrivateShopSeachWindow.OnChangeMinStack
func OnChangeMinStack(value):
	self.filter_config[privateShop.FILTER_TYPE_MIN_STACK] = value


# uiprivateshopsearch.py:2125 PrivateShopSeachWindow.OnChangeMaxStack
func OnChangeMaxStack(value):
	self.filter_config[privateShop.FILTER_TYPE_MAX_STACK] = value


# uiprivateshopsearch.py:2128 PrivateShopSeachWindow.OnChangeMinRefinement
func OnChangeMinRefinement(value):
	self.filter_config[privateShop.FILTER_TYPE_MIN_REFINEMENT] = value


# uiprivateshopsearch.py:2131 PrivateShopSeachWindow.OnChangeMaxRefinement
func OnChangeMaxRefinement(value):
	self.filter_config[privateShop.FILTER_TYPE_MAX_REFINEMENT] = value


# uiprivateshopsearch.py:2134 PrivateShopSeachWindow.OnChangeMinLevel
func OnChangeMinLevel(value):
	self.filter_config[privateShop.FILTER_TYPE_MIN_LEVEL] = value


# uiprivateshopsearch.py:2137 PrivateShopSeachWindow.OnChangeMaxLevel
func OnChangeMaxLevel(value):
	self.filter_config[privateShop.FILTER_TYPE_MAX_LEVEL] = value


# uiprivateshopsearch.py:2140 PrivateShopSeachWindow.OnChangeAttrType
func OnChangeAttrType(attr, p_type):
	if not p_type:
		self.filter_config[privateShop.FILTER_TYPE_ATTR_1 + attr - 1] = [0, 0]
		self.filterItemDict["PAGE_2"]["attributeTypeValueFilter%d" % attr].Clear()
		self.filterItemDict["PAGE_2"]["attributeTypeValueFilter%d" % attr].UseDefaultTitle()
		self.SetFocus()
		return
	self.filter_config[privateShop.FILTER_TYPE_ATTR_1 + attr - 1][0] = p_type
	self.filterItemDict["PAGE_2"]["attributeTypeValueFilter%d" % attr].SetTitle(self.AFFECT_DICT[p_type])


# uiprivateshopsearch.py:2154 PrivateShopSeachWindow.OnChangeAttrValue
func OnChangeAttrValue(attr, value):
	self.filter_config[privateShop.FILTER_TYPE_ATTR_1 + attr - 1][1] = value


# uiprivateshopsearch.py:2157 PrivateShopSeachWindow.OnChangeSashAbsorption
func OnChangeSashAbsorption(value):
	self.filter_config[privateShop.FILTER_TYPE_SASH_ABSORPTION] = value


# uiprivateshopsearch.py:2160 PrivateShopSeachWindow.OnChangeAlchemyLevel
func OnChangeAlchemyLevel(value):
	self.filter_config[privateShop.FILTER_TYPE_ALCHEMY_LEVEL] = value
	if value:
		self.filterItemDict["PAGE_2"]["alchemyLevelSelectSlot"].SetTitle(self.ALCHEMY_LEVEL_DICT[value])
	else:
		self.filterItemDict["PAGE_2"]["alchemyLevelSelectSlot"].UseDefaultTitle()


# uiprivateshopsearch.py:2169 PrivateShopSeachWindow.OnChangeAlchemyClarity
func OnChangeAlchemyClarity(value):
	self.filter_config[privateShop.FILTER_TYPE_ALCHEMY_CLARITY] = value
	if value:
		self.filterItemDict["PAGE_2"]["alchemyClaritySelectSlot"].SetTitle(self.ALCHEMY_CLARITY_DICT[value])
	else:
		self.filterItemDict["PAGE_2"]["alchemyClaritySelectSlot"].UseDefaultTitle()


# uiprivateshopsearch.py:2178 PrivateShopSeachWindow.SetItemToolTip
func SetItemToolTip(tooltip):
	self.toolTipItem = tooltip


# uiprivateshopsearch.py:2181 PrivateShopSeachWindow.BindInterfaceClass
func BindInterfaceClass(p_interface):
	self.interface = p_interface


# uiprivateshopsearch.py:2184 PrivateShopSeachWindow.KillFocus
func KillFocus():
	self.filterItemDict["PAGE_1"]["stackLimit"].KillFocus()
	self.filterItemDict["PAGE_1"]["refinementLimit"].KillFocus()
	self.filterItemDict["PAGE_1"]["levelLimit"].KillFocus()
	self.filterItemDict["PAGE_2"]["acceTypeValueFilter"].KillFocus()
	for i in range(1, 6):
		self.filterItemDict["PAGE_2"]["attributeTypeValueFilter%d" % i].KillFocus()
	self.nameInput.KillFocus()


# uiprivateshopsearch.py:2198 PrivateShopSeachWindow.Open
func Open(p_mode):
	self.mode = p_mode
	self.ClearFilter()
	self.__RefreshCategory()
	self.nameInput.SetFocus()
	self.SetCenterPosition()
	self.SetTop()
	self.Show()


# uiprivateshopsearch.py:2209 PrivateShopSeachWindow.Close
func Close():
	if self.filterSelectDialog and self.filterSelectDialog.IsShow():
		self.filterSelectDialog.Close()
		return

	self.currentPageNumber = 1
	self.bigPageCount = 1
	self.mode = privateShop.MODE_NONE
	self.filter_mode = FILTER_CATEGORY
	self.lastSearchClickTime = -1
	self.lastBuyClickTime = -1
	self.selectedItemSet = {}
	self.selectedCategory = -1
	self.selectedSubCategory = -1

	for category in self.categoryDict.values():
		category.Close()

	self.nameInput.SetText("")
	self.nameInput.SetBackgroundText("")
	self.KillFocus()

	privateShop.ClearSearchResult()
	self.HidePageButton()
	self.buyButton.Hide()

	if self.questionDialog:
		self.questionDialog.Close()
		self.questionDialog = null

	privateShop.DeletePrivateShopSearchPos()
	net.SendClosePrivateShopSearchPacket()

	for itemSlot in self.itemSlotResultDict.values():
		itemSlot.Hide()

	self.itemResultScrollBar.Hide()
	self.Hide()


# uiprivateshopsearch.py:2252 PrivateShopSeachWindow.ClearFilter
func ClearFilter():
	self.filterItemDict["PAGE_1"]["stackLimit"].Clear()
	self.filterItemDict["PAGE_1"]["refinementLimit"].Clear()
	self.filterItemDict["PAGE_1"]["levelLimit"].Clear()
	self.filterItemDict["PAGE_1"]["genderSelectSlot"].Clear()
	self.filterItemDict["PAGE_1"]["classSelectSlot"].Clear()
	self.filterItemDict["PAGE_2"]["alchemyClaritySelectSlot"].Clear()
	self.filterItemDict["PAGE_2"]["alchemyLevelSelectSlot"].Clear()
	self.filterItemDict["PAGE_2"]["acceTypeValueFilter"].Clear()
	for i in range(1, 6):
		self.filterItemDict["PAGE_2"]["attributeTypeValueFilter%d" % i].Clear()
	self.filter_config = uiPrivateShopSearch.make_filter_config()


# uiprivateshopsearch.py:2272 PrivateShopSeachWindow.Destroy
func Destroy():
	self.ClearDictionary()
	self.toolTipItem = null


# uiprivateshopsearch.py:2277 PrivateShopSeachWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uiprivateshopsearch.py:2281 PrivateShopSeachWindow.OnUpdate
func OnUpdate():
	if (app.GetGlobalTimeStamp() - self.lastSearchClickTime) > CLICK_LIMIT_TIME and not bool(self.searchButton.IsDisable()):
		self.searchButton.Enable()
		self.searchButton.SetUp()

	if (app.GetGlobalTimeStamp() - self.lastBuyClickTime) > CLICK_LIMIT_TIME and not bool(self.buyButton.IsDisable()) and self.mode == privateShop.MODE_TRADE:
		self.buyButton.Enable()
		self.buyButton.SetUp()


# uiprivateshopsearch.py:2290 PrivateShopSeachWindow.Refresh
func Refresh():
	var maxCount = privateShop.GetSearchResultMaxCount()
	var page = privateShop.GetSearchResultPage()

	if maxCount:
		self.ShowPageButton(maxCount, page)

		if self.bigPageCount == 1:
			self.pageButtonDict["PAGE_PREV"].Disable()
			self.pageButtonDict["PAGE_PREV"].Down()
			self.pageButtonDict["PAGE_PREV"].Hide()
			self.__OnOverOutButton()
		else:
			self.pageButtonDict["PAGE_PREV"].Enable()
			self.pageButtonDict["PAGE_PREV"].Show()

		if self.bigPageCount - 1 <= 1:
			self.pageButtonDict["PAGE_FIRST_PREV"].Disable()
			self.pageButtonDict["PAGE_FIRST_PREV"].Down()
			self.pageButtonDict["PAGE_FIRST_PREV"].Hide()
			self.__OnOverOutButton()
		else:
			self.pageButtonDict["PAGE_FIRST_PREV"].Enable()
			self.pageButtonDict["PAGE_FIRST_PREV"].Show()

		if maxCount <= self.bigPageCount * PAGEONE_MAX_SIZE:
			self.pageButtonDict["PAGE_NEXT"].Disable()
			self.pageButtonDict["PAGE_NEXT"].Down()
			self.pageButtonDict["PAGE_NEXT"].Hide()
			self.__OnOverOutButton()
		else:
			self.pageButtonDict["PAGE_NEXT"].Enable()
			self.pageButtonDict["PAGE_NEXT"].Show()

		if maxCount <= (self.bigPageCount + 1) * PAGEONE_MAX_SIZE:
			self.pageButtonDict["PAGE_LAST_NEXT"].Disable()
			self.pageButtonDict["PAGE_LAST_NEXT"].Down()
			self.pageButtonDict["PAGE_LAST_NEXT"].Hide()
			self.__OnOverOutButton()
		else:
			self.pageButtonDict["PAGE_LAST_NEXT"].Enable()
			self.pageButtonDict["PAGE_LAST_NEXT"].Show()

		if page and self.mode == privateShop.MODE_TRADE:
			self.buyButton.Show()
	else:
		self.HidePageButton()
		self.buyButton.Hide()


# uiprivateshopsearch.py:2343 PrivateShopSeachWindow.RefreshPage
func RefreshPage():
	self.ShowItemResult(self.currentPageNumber)
	self.Refresh()


# uiprivateshopsearch.py:2347 PrivateShopSeachWindow.UpdateResult
func UpdateResult(index, state):
	for itemSlot in self.itemSlotResultDict.values():
		if itemSlot.GetIndex() == index:
			itemSlot.SetState(state)
	self.selectedItemSet.erase(index)


# uiprivateshopsearch.py:2356 PrivateShopSeachWindow.ShowItemResult
func ShowItemResult(page):
	var nextPage = page - 1
	var y_pos = 0
	var x_pos = 3
	var visibleItemCount = 0

	var minRange = nextPage * privateShop.RESULT_MAX_NUM
	var maxRange = min(minRange + privateShop.RESULT_MAX_NUM, privateShop.GetSearchResultMaxCount())

	for i in self.itemSlotResultDict.keys():
		var itemSlot = self.itemSlotResultDict[i]
		var resultIndex = minRange + i
		if resultIndex >= maxRange:
			itemSlot.Hide()
			continue

		var res = privateShop.GetSearchResult(resultIndex)
		var item_vnum = res[0]
		var seller_name = res[1]
		var item_count = res[2]
		var gold = res[3]
		var cheque = res[4]
		var state = res[5]

		item.SelectItem(item_vnum)
		var sz = item.GetItemSize()

		itemSlot.SetOriginalPosition(x_pos, y_pos)
		itemSlot.AdjustPosition()
		itemSlot.Initialize(sz[1])
		itemSlot.SetIndex(resultIndex)
		itemSlot.SetItem(item_vnum)
		itemSlot.SetItemName(item.GetItemName())
		itemSlot.SetSellerName(seller_name)
		itemSlot.SetItemCount(item_count)
		itemSlot.SetGoldPrice(gold)
		itemSlot.SetChequePrice(cheque)
		itemSlot.SetState(state)
		itemSlot.Show()

		if self.selectedItemSet.has(itemSlot.GetIndex()):
			itemSlot.Select()
		else:
			itemSlot.Unselect()

		y_pos += itemSlot.GetHeight() + 3
		visibleItemCount += 1

	if visibleItemCount > 0 and y_pos > self.itemResultWindowMask.GetHeight():
		self.itemResultScrollBar.SetSpan(y_pos - self.itemResultWindowMask.GetHeight() - 3)
		self.itemResultScrollBar.SetScrollStep(1.0 / float(visibleItemCount))
		self.itemResultScrollBar.SetMiddleBarSize(5.0 / float(max(6, visibleItemCount)))
		self.itemResultScrollBar.SetPos(0.0)
		self.itemResultScrollBar.Show()
	else:
		for itemSlot in self.itemSlotResultDict.values():
			itemSlot.SetClippingMaskWindow(self)
			itemSlot.AdjustPosition(9, 0)
		self.itemResultScrollBar.Hide()


# uiprivateshopsearch.py:2412 PrivateShopSeachWindow.__OnNameInputUpdate
func __OnNameInputUpdate():
	var inputText = str(self.nameInput.GetText())

	if self.search_mode == ITEM_SEARCH_MODE:
		if self.selectedCategory >= 0:
			self.categoryScrollBar.SetPos(0.0)
			self.OnClickMainCategory(self.selectedCategory)

		if inputText.length() >= SUGGESTION_MINIMAL_CHAR_REQ:
			var itemSuggestionList = item.GetItemListByName(inputText)
			if self.itemNamesListBox.GetItemCount():
				self.itemNamesListBox.ClearItem()

			if itemSuggestionList.size() <= 0:
				self.filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] = 0
				self.nameInput.SetBackgroundText("")
				return

			for i in range(itemSuggestionList.size()):
				var pair = itemSuggestionList[i]
				if i == 0:
					self.filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] = pair[0]
					self.nameInput.SetTipText(pair[1])
				self.itemNamesListBox.InsertItem(pair[0], pair[1])

			self.itemNamesListBox.AdjustListBox()
			self.itemNamesListBox.OpenListBox()
		else:
			self.filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] = 0
			self.nameInput.SetBackgroundText("")
			self.itemNamesListBox.CloseListBox()
	elif self.search_mode == PLAYER_SEARCH_MODE:
		self.filter_config[privateShop.FILTER_TYPE_OWNER_NAME] = inputText


# uiprivateshopsearch.py:2454 PrivateShopSeachWindow.__SetNameInputResult
func __SetNameInputResult():
	if self.search_mode == ITEM_SEARCH_MODE:
		var inputText = str(self.nameInput.GetText())
		var suggestionText = str(self.nameInput.GetBackgroundText())
		var pair = item.GetItemByName(inputText + suggestionText)

		self.nameInput.SetBackgroundText("")
		self.nameInput.SetText(pair[1])
		self.nameInput.SetEndPosition()
		self.filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] = pair[0]
		self.itemNamesListBox.CloseListBox()


# uiprivateshopsearch.py:2469 PrivateShopSeachWindow.SelectItem
func SelectItem(itemVnum):
	if itemVnum <= 0:
		return
	item.SelectItem(itemVnum)
	var itemName = item.GetItemName()
	self.nameInput.SetText(itemName)
	self.nameInput.SetBackgroundText("")
	self.nameInput.SetEndPosition()
	self.itemNamesListBox.CloseListBox()
	self.filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] = itemVnum


# uiprivateshopsearch.py:2486 PrivateShopSeachWindow.Search
func Search():
	var lookItemCount = player.GetItemCountByVnum(60004)
	var tradeItemCount = player.GetItemCountByVnum(60005)
	if lookItemCount <= 0 and tradeItemCount <= 0:
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PRIVATESHOPSEARCH_NEED_ITEM_FIND"))
		self.Close()
		return

	if self.search_mode == ITEM_SEARCH_MODE:
		if self.filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] <= 0 and self.filter_config[privateShop.FILTER_TYPE_ITEM_TYPE] < 0:
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PRIVATE_SHOP_SEARCH_VNUM_ITEM_NOT_SELECTED"))
			return
	elif self.search_mode == PLAYER_SEARCH_MODE:
		if self.filter_config[privateShop.FILTER_TYPE_OWNER_NAME] == "":
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PRIVATE_SHOP_SEARCH_PLAYER_NAME_NOT_SELECTED"))
			return

	self.lastSearchClickTime = app.GetGlobalTimeStamp()
	privateShop.ClearSearchResult()
	privateShop.SetSearchResultPage(0)

	self.searchButton.Disable()
	self.searchButton.Down()
	self.__OnOverOutButton()

	self.buyButton.Hide()
	self.HidePageButton()

	self.bigPageCount = 1
	self.currentPageNumber = 1
	for i in range(1, PAGE_NUMBER_SIZE + 1):
		self.pageButtonDict["PAGE_%d" % i].SetText(str(i))

	for itemSlot in self.itemSlotResultDict.values():
		itemSlot.Hide()

	self.itemResultScrollBar.Hide()
	self.ClearSelectedItem()

	net.SendPrivateShopSearchPacket(self.filter_config)


# uiprivateshopsearch.py:2532 PrivateShopSeachWindow.Buy
func Buy():
	var tradeItemCount = player.GetItemCountByVnum(60005)
	if tradeItemCount <= 0 and self.mode == privateShop.MODE_TRADE:
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PRIVATESHOPSEARCH_NEED_ITEM_BUY"))
		self.Close()
		return

	var qd = uiCommon.QuestionDialog.new()
	qd.SetText(localeInfo.Get("PRIVATESHOPSEARCH_BUYTIME"))
	qd.SetAcceptEvent(Callable(self, "OnBuyAcceptEvent"))
	qd.SetCancelEvent(Callable(self, "OnBuyCloseEvent"))
	qd.Open()
	self.questionDialog = qd


# uiprivateshopsearch.py:2547 PrivateShopSeachWindow.OnBuyAcceptEvent
func OnBuyAcceptEvent():
	if self.selectedItemSet.is_empty():
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PRIVATE_SHOP_BUY_VNUM_ITEM_NOT_SELECTED"))
		return

	self.lastBuyClickTime = app.GetGlobalTimeStamp()
	self.buyButton.Disable()
	self.buyButton.Down()

	net.SendPrivateShopSearchBuyPacket(self.selectedItemSet.keys())

	if self.questionDialog:
		self.questionDialog.Close()
	self.questionDialog = null


# uiprivateshopsearch.py:2564 PrivateShopSeachWindow.OnBuyCloseEvent
func OnBuyCloseEvent():
	if self.questionDialog:
		self.questionDialog.Close()
	self.questionDialog = null


# uiprivateshopsearch.py:2568 PrivateShopSeachWindow.ClearSelectedItem
func ClearSelectedItem():
	for itemSlot in self.itemSlotResultDict.values():
		if self.selectedItemSet.has(itemSlot.GetIndex()):
			itemSlot.OnSelect()
	self.selectedItemSet.clear()


# uiprivateshopsearch.py:2575 PrivateShopSeachWindow.OnItemResultScroll
func OnItemResultScroll():
	var pos = self.itemResultScrollBar.GetPos() * self.itemResultScrollBar.GetSpan()
	for itemSlot in self.itemSlotResultDict.values():
		itemSlot.AdjustPosition(0, -pos)


# uiprivateshopsearch.py:2580 PrivateShopSeachWindow.ClearPageButtonColor
func ClearPageButtonColor():
	for i in range(1, PAGE_NUMBER_SIZE + 1):
		self.pageButtonDict["PAGE_%d" % i].SetTextColor(0xffffffff)
		self.pageButtonDict["PAGE_%d" % i].SetUp()
		self.pageButtonDict["PAGE_%d" % i].Enable()


# uiprivateshopsearch.py:2586 PrivateShopSeachWindow.HidePageButton
func HidePageButton():
	for button in self.pageButtonDict.values():
		button.Hide()


# uiprivateshopsearch.py:2590 PrivateShopSeachWindow.ShowPageButton
func ShowPageButton(maxSize, page):
	if self.bigPageCount > 1:
		maxSize = maxSize - ((self.bigPageCount - 1) * PAGEONE_MAX_SIZE)
		page = page - (self.bigPageCount - 1) * 5

	self.pageCount = int(maxSize / privateShop.RESULT_MAX_NUM)
	if (maxSize % privateShop.RESULT_MAX_NUM) != 0:
		self.pageCount += 1
	if self.pageCount > 5:
		self.pageCount = 5

	for i in range(1, self.pageCount + 1):
		self.pageButtonDict["PAGE_%d" % i].Show()

	self.pageButtonDict["PAGE_FIRST_PREV"].Show()
	self.pageButtonDict["PAGE_PREV"].Show()
	self.pageButtonDict["PAGE_NEXT"].Show()
	self.pageButtonDict["PAGE_LAST_NEXT"].Show()

	self.ClearPageButtonColor()

	if self.pageButtonDict.has("PAGE_%d" % page):
		self.pageButtonDict["PAGE_%d" % page].SetTextColor(SPECIAL_TITLE_COLOR)
		self.pageButtonDict["PAGE_%d" % page].Down()
		self.pageButtonDict["PAGE_%d" % page].Disable()


# uiprivateshopsearch.py:2617 PrivateShopSeachWindow.SelectPage
func SelectPage(page):
	if page == self.currentPageNumber:
		return
	if self.bigPageCount > 1:
		if page == self.currentPageNumber - (self.bigPageCount - 1) * 5:
			return

	self.ClearPageButtonColor()
	self.pageButtonDict["PAGE_%d" % page].SetTextColor(SPECIAL_TITLE_COLOR)
	self.pageButtonDict["PAGE_%d" % page].Down()
	self.pageButtonDict["PAGE_%d" % page].Disable()

	if self.bigPageCount > 1:
		page = page + (self.bigPageCount - 1) * 5

	self.ShowItemResult(page)
	self.currentPageNumber = page
	privateShop.SetSearchResultPage(self.currentPageNumber)
	self.Refresh()


# uiprivateshopsearch.py:2640 PrivateShopSeachWindow.PrevPage
func PrevPage():
	if self.bigPageCount <= 1:
		return
	self.ClearPageButtonColor()
	self.bigPageCount -= 1

	for i in range(1, PAGE_NUMBER_SIZE + 1):
		var pageNumber = int(self.pageButtonDict["PAGE_%d" % i].GetText()) - PAGE_NUMBER_SIZE
		self.pageButtonDict["PAGE_%d" % i].SetText(str(pageNumber))

	var newPageNumber = int(self.pageButtonDict["PAGE_1"].GetText())
	self.ShowItemResult(newPageNumber)
	self.currentPageNumber = newPageNumber

	self.pageButtonDict["PAGE_1"].SetTextColor(SPECIAL_TITLE_COLOR)
	self.pageButtonDict["PAGE_1"].Down()
	self.pageButtonDict["PAGE_1"].Disable()

	privateShop.SetSearchResultPage(self.currentPageNumber)
	self.Refresh()


# uiprivateshopsearch.py:2663 PrivateShopSeachWindow.NextPage
func NextPage():
	var maxItemCount = privateShop.GetSearchResultMaxCount()
	if maxItemCount < self.bigPageCount * PAGEONE_MAX_SIZE:
		return

	for i in range(1, PAGE_NUMBER_SIZE + 1):
		var pageNumber = int(self.pageButtonDict["PAGE_%d" % i].GetText()) + PAGE_NUMBER_SIZE
		self.pageButtonDict["PAGE_%d" % i].SetText(str(pageNumber))

	var newPageNumber = int(self.pageButtonDict["PAGE_1"].GetText())
	self.ShowItemResult(newPageNumber)
	self.currentPageNumber = newPageNumber
	self.bigPageCount += 1

	self.HidePageButton()
	self.ClearPageButtonColor()

	self.pageButtonDict["PAGE_1"].SetTextColor(SPECIAL_TITLE_COLOR)
	self.pageButtonDict["PAGE_1"].Down()
	self.pageButtonDict["PAGE_1"].Disable()

	privateShop.SetSearchResultPage(self.currentPageNumber)
	self.Refresh()


# uiprivateshopsearch.py:2689 PrivateShopSeachWindow.FirstPrevPage
func FirstPrevPage():
	if self.bigPageCount - 1 <= 1:
		return
	self.ClearPageButtonColor()
	self.bigPageCount = 1
	for i in range(1, PAGE_NUMBER_SIZE + 1):
		self.pageButtonDict["PAGE_%d" % i].SetText(str(i))

	var newPageNumber = int(self.pageButtonDict["PAGE_1"].GetText())
	self.ShowItemResult(newPageNumber)
	self.currentPageNumber = newPageNumber

	self.pageButtonDict["PAGE_1"].SetTextColor(SPECIAL_TITLE_COLOR)
	self.pageButtonDict["PAGE_1"].Down()
	self.pageButtonDict["PAGE_1"].Disable()

	privateShop.SetSearchResultPage(self.currentPageNumber)
	self.Refresh()


# uiprivateshopsearch.py:2711 PrivateShopSeachWindow.LastNextPage
func LastNextPage():
	var maxSize = privateShop.GetSearchResultMaxCount()
	self.pageCount = int(ceil(float(maxSize) / float(privateShop.RESULT_MAX_NUM)))

	self.HidePageButton()
	self.ClearPageButtonColor()

	if self.pageCount % PAGE_NUMBER_SIZE == 0:
		self.bigPageCount = int(self.pageCount / PAGE_NUMBER_SIZE)
	else:
		self.bigPageCount = int(self.pageCount / PAGE_NUMBER_SIZE) + 1

	var pageNumber = PAGE_NUMBER_SIZE * int(self.pageCount / PAGE_NUMBER_SIZE)
	if pageNumber == self.pageCount:
		pageNumber -= PAGE_NUMBER_SIZE

	for i in range(1, PAGE_NUMBER_SIZE + 1):
		self.pageButtonDict["PAGE_%d" % i].SetText(str(i + pageNumber))

	self.ShowItemResult(self.pageCount)
	self.currentPageNumber = self.pageCount

	var lastPageNumber = self.currentPageNumber - (self.bigPageCount - 1) * PAGE_NUMBER_SIZE
	if self.pageButtonDict.has("PAGE_%d" % lastPageNumber):
		self.pageButtonDict["PAGE_%d" % lastPageNumber].SetTextColor(SPECIAL_TITLE_COLOR)
		self.pageButtonDict["PAGE_%d" % lastPageNumber].Down()
		self.pageButtonDict["PAGE_%d" % lastPageNumber].Disable()

	privateShop.SetSearchResultPage(self.currentPageNumber)
	self.Refresh()


# uiprivateshopsearch.py:2741 PrivateShopSeachWindow.GetAffectString
func GetAffectString(affect):
	if self.AFFECT_DICT.has(affect):
		return self.AFFECT_DICT[affect]
	return uiScriptLocale.Get("PRIVATESHOPSEARCH_SELECT")


# uiprivateshopsearch.py:2748 PrivateShopSeachWindow.OnSelectItem
func OnSelectItem(slotIndex, selected):
	if selected and self.selectedItemSet.size() >= privateShop.SELECTED_ITEM_MAX_NUM:
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PRIVATE_SHOP_BUY_ITEM_SELECTED_OVERFLOW"))
		return false

	var res = privateShop.GetSearchResult(slotIndex)
	var seller_name = res[1]
	if selected:
		privateShop.CreatePrivateShopSearchPos(seller_name)
		self.selectedItemSet[slotIndex] = true
	else:
		var remove = true
		for selectedSlotIndex in self.selectedItemSet.keys():
			if selectedSlotIndex != slotIndex:
				var res2 = privateShop.GetSearchResult(selectedSlotIndex)
				if seller_name == res2[1]:
					remove = false
					break
		if remove:
			privateShop.DeletePrivateShopSearchPos(seller_name)
		self.selectedItemSet.erase(slotIndex)

	return true


# uiprivateshopsearch.py:2778 PrivateShopSeachWindow.OverInItem
func OverInItem(slotIndex):
	if self.toolTipItem:
		self.toolTipItem.ClearToolTip()
		self.toolTipItem.SetPrivateShopSearchItem(slotIndex)
		self.toolTipItem.ShowToolTip()


# uiprivateshopsearch.py:2784 PrivateShopSeachWindow.OverOutItem
func OverOutItem():
	if self.toolTipItem:
		self.toolTipItem.HideToolTip()


# uiprivateshopsearch.py:2788 PrivateShopSeachWindow.OnContactSeller
func OnContactSeller(sellerName):
	if self.interface:
		self.interface.OpenWhisperDialog(sellerName)


# uiprivateshopsearch.py:2791 PrivateShopSeachWindow.OnSearchSeller
func OnSearchSeller(sellerName):
	if not bool(self.searchButton.IsDisable()):
		return
	self.ClearFilter()
	self.SetPlayerSearchMode()
	self.nameInput.SetText(sellerName)
	self.filter_config[privateShop.FILTER_TYPE_OWNER_NAME] = sellerName
	self.SetFocus()
	self.Search()


# uiprivateshopsearch.py:2802 PrivateShopSeachWindow.OnToggleFilterDialog
func OnToggleFilterDialog():
	if self.filterSelectDialog.IsShow():
		self.filterSelectDialog.Close()
		self.KillFocus()
		self.filterSelectDialog.SetFocus()
	else:
		self.filterSelectDialog.Open()
		self.SetFocus()


# uiprivateshopsearch.py:2813 PrivateShopSeachWindow.OnSaveFilter
func OnSaveFilter():
	if self.questionDialog:
		return
	var qd = uiCommon.InputDialog.new()
	qd.SetTitle(uiScriptLocale.Get("PRIVATESHOPSEARCH_FILTER_SAVE_TITLE"))
	qd.SetAcceptEvent(Callable(self, "OnFilterSaveAcceptEvent"))
	qd.SetCancelEvent(Callable(self, "OnFilterSaveCloseEvent"))
	qd.SetMaxLength(20)
	qd.Open()
	self.questionDialog = qd


# uiprivateshopsearch.py:2826 PrivateShopSeachWindow.OnFilterSaveAcceptEvent
func OnFilterSaveAcceptEvent():
	self.filterSelectDialog.AppendFilter(self.filter_config.duplicate(true), self.questionDialog.GetText())
	self.OnFilterSaveCloseEvent()


# uiprivateshopsearch.py:2830 PrivateShopSeachWindow.OnFilterSaveCloseEvent
func OnFilterSaveCloseEvent():
	if self.questionDialog:
		self.questionDialog.Close()
	self.questionDialog = null


# uiprivateshopsearch.py:2834 PrivateShopSeachWindow.OnApplyFilter
func OnApplyFilter(p_filter_config):
	self.ClearFilter()
	if self.selectedCategory >= 0:
		self.OnClickMainCategory(self.selectedCategory)

	if p_filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] != 0:
		self.SetItemSearchMode()
		item.SelectItem(p_filter_config[privateShop.FILTER_TYPE_ITEM_VNUM])
		self.nameInput.SetText(item.GetItemName())
		self.nameInput.SetEndPosition()
		self.filter_config[privateShop.FILTER_TYPE_ITEM_VNUM] = p_filter_config[privateShop.FILTER_TYPE_ITEM_VNUM]
	elif p_filter_config[privateShop.FILTER_TYPE_OWNER_NAME] != "":
		self.SetPlayerSearchMode()
		self.nameInput.SetText(p_filter_config[privateShop.FILTER_TYPE_OWNER_NAME])
		self.nameInput.SetEndPosition()
		self.filter_config[privateShop.FILTER_TYPE_OWNER_NAME] = p_filter_config[privateShop.FILTER_TYPE_OWNER_NAME]

	self.filterItemDict["PAGE_1"]["stackLimit"].SetMin(str(p_filter_config[privateShop.FILTER_TYPE_MIN_STACK]))
	self.filterItemDict["PAGE_1"]["stackLimit"].SetMax(str(p_filter_config[privateShop.FILTER_TYPE_MAX_STACK]))
	self.filterItemDict["PAGE_1"]["refinementLimit"].SetMin(str(p_filter_config[privateShop.FILTER_TYPE_MIN_REFINEMENT]))
	self.filterItemDict["PAGE_1"]["refinementLimit"].SetMax(str(p_filter_config[privateShop.FILTER_TYPE_MAX_REFINEMENT]))
	self.filterItemDict["PAGE_1"]["levelLimit"].SetMin(str(p_filter_config[privateShop.FILTER_TYPE_MIN_LEVEL]))
	self.filterItemDict["PAGE_1"]["levelLimit"].SetMax(str(p_filter_config[privateShop.FILTER_TYPE_MAX_LEVEL]))
	self.filterItemDict["PAGE_1"]["genderSelectSlot"].SelectItem(p_filter_config[privateShop.FILTER_TYPE_GENDER])
	self.filterItemDict["PAGE_1"]["classSelectSlot"].SelectItem(p_filter_config[privateShop.FILTER_TYPE_CLASS])

	self.filterItemDict["PAGE_2"]["alchemyClaritySelectSlot"].SelectItem(p_filter_config[privateShop.FILTER_TYPE_ALCHEMY_CLARITY])
	self.filterItemDict["PAGE_2"]["alchemyLevelSelectSlot"].SelectItem(p_filter_config[privateShop.FILTER_TYPE_ALCHEMY_LEVEL])
	self.filterItemDict["PAGE_2"]["acceTypeValueFilter"].SetValue(str(p_filter_config[privateShop.FILTER_TYPE_SASH_ABSORPTION]))
	for i in range(1, 6):
		var attrPair = p_filter_config[privateShop.FILTER_TYPE_ATTR_1 + i - 1]
		self.filterItemDict["PAGE_2"]["attributeTypeValueFilter%d" % i].SetItemValue(attrPair[0], str(attrPair[1]))


# uiprivateshopsearch.py:2873 PrivateShopSeachWindow.__OnOverInButton
func __OnOverInButton(button):
	if not self.toolTip:
		return
	self.toolTip.ClearToolTip()
	var text = ""
	if button == "FILTER":
		if self.filter_mode == FILTER_CATEGORY:
			text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_VIEW_FILTER"))
		else:
			text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_VIEW_CATEGORY"))
	elif button == "FILTER_SELECT":
		if self.filterSelectDialog.IsShow():
			text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_HIDE_FILTER_SELECT_DIALOG"))
		else:
			text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_VIEW_FILTER_SELECT_DIALOG"))
	elif button == "SAVE_FILTER":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_SAVE_FILTER"))
	elif button == "SEARCH":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_SEARCH"))
	elif button == "BUY":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_BUY"))
	elif button == "CLEAR_SELECTED_ITEMS":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_CLEAR_SELECTED_ITEMS")) % [self.selectedItemSet.size(), privateShop.SELECTED_ITEM_MAX_NUM]
	elif button == "ITEM_MODE":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_ITEM_SEARCH_MODE"))
	elif button == "PLAYER_MODE":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_PLAYER_SEARCH_MODE"))
	elif button == "GENERAL_FILTER":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_GENERAL_FILTER_CONFIG"))
	elif button == "ATTR_FILTER":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_ATTR_FILTER_CONFIG"))
	elif button == "CLEAR_FILTER":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_CLEAR_FILTER_CONFIG"))
	elif button == "PAGE_FIRST_PREV":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_PAGE_FIRST_PREV"))
	elif button == "PAGE_PREV":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_PAGE_PREV"))
	elif button == "PAGE_NEXT":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_PAGE_NEXT"))
	elif button == "PAGE_LAST_NEXT":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_PAGE_LAST_NEXT"))

	self.toolTip.SetThinBoardSize(text.length() * 4 + 50, 10)
	self.toolTip.AppendTextLine(text, self.toolTip.SPECIAL_TITLE_COLOR)
	self.toolTip.ShowToolTip()


# uiprivateshopsearch.py:2934 PrivateShopSeachWindow.__OnOverOutButton
func __OnOverOutButton():
	if self.toolTip:
		self.toolTip.HideToolTip()
