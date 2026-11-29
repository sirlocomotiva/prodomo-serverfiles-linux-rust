class_name shortcuts_helper
## Port of `client/root/shortcuts_helper.py` (godot_client/PORTING.md).

const MOUSE_BUTTON_LEFT = 0 # shortcuts_helper.py:7
const MOUSE_BUTTON_RIGHT = 1 # shortcuts_helper.py:8

const EMOJI_TEXT_COLOR = 0xffBEB47D # shortcuts_helper.py:10

const SHORTCUT_TYPE_INVENTORY = 0 # shortcuts_helper.py:13
const SHORTCUT_TYPE_CHARACTER = 1 # shortcuts_helper.py:14
const SHORTCUT_TYPE_CUBE = 2 # shortcuts_helper.py:15
const SHORTCUT_TYPE_GAYA_CRAFTING = 3 # shortcuts_helper.py:16
const SHORTCUT_TYPE_ITEM_SHOP = 4 # shortcuts_helper.py:17
const SHORTCUT_TYPE_SHOP = 5 # shortcuts_helper.py:18

const CUBE_QUICK_ADD = 0 # shortcuts_helper.py:20
const CUBE_QUICK_REMOVE = 1 # shortcuts_helper.py:21

static var CHEST_PREVIEW_KEYS: Array = [] # shortcuts_helper.py:51
static var CHEST_PREVIEW_MOUSE: Array = [MOUSE_BUTTON_RIGHT] # shortcuts_helper.py:52
static var CHEST_PREVIEW_IS_MOUSE: Array = [MOUSE_BUTTON_LEFT] # shortcuts_helper.py:53
static var _chest_preview_text: String = ""
static var CHEST_PREVIEW_TEXT: String: # shortcuts_helper.py:54
	get:
		if _chest_preview_text.is_empty():
			_chest_preview_text = __BuildText(str(localeInfo.Get("EMOJI_PREVIEW_CHEST")), CHEST_PREVIEW_KEYS + CHEST_PREVIEW_MOUSE)
		return _chest_preview_text
	set(v):
		_chest_preview_text = v
static var _chest_preview_is_text: String = ""
static var CHEST_PREVIEW_IS_TEXT: String: # shortcuts_helper.py:55
	get:
		if _chest_preview_is_text.is_empty():
			_chest_preview_is_text = __BuildText(str(localeInfo.Get("EMOJI_PREVIEW_CHEST")), CHEST_PREVIEW_KEYS + CHEST_PREVIEW_IS_MOUSE)
		return _chest_preview_is_text
	set(v):
		_chest_preview_is_text = v


static func _static_init() -> void:
	CHEST_PREVIEW_KEYS = [app.DIK_LALT]

# shortcuts_helper.py:23 __KeyToImage
static func __KeyToImage(key) -> String:
	var keyDict := {
		app.DIK_LCONTROL: "emoji/key_ctrl",
		app.DIK_LSHIFT: "emoji/key_shift",
		app.DIK_LALT: "emoji/key_alt",
		MOUSE_BUTTON_LEFT: "emoji/key_lclick",
		MOUSE_BUTTON_RIGHT: "emoji/key_rclick",
	}
	if keyDict.has(key):
		return "|E%s|e" % keyDict[key]
	return ""


# shortcuts_helper.py:37 __BuildText
static func __BuildText(myText: String, keys: Array) -> String:
	var retString := ""
	for key in keys:
		retString += __KeyToImage(key)
		retString += " + "
	if retString.length() >= 2:
		retString = retString.substr(0, retString.length() - 2)
	retString += "-> "
	retString += myText
	return retString


# shortcuts_helper.py:57 IsChestPreview
static func IsChestPreview(iVnum: int) -> bool:
	item.SelectItem(iVnum)
	if item.GetItemType() == item.ITEM_TYPE_GIFTBOX:
		return true
	return false


# shortcuts_helper.py:64 IsKeyChestPreview
static func IsKeyChestPreview() -> bool:
	for key in CHEST_PREVIEW_KEYS:
		if not app.IsPressed(key):
			return false
	return true
