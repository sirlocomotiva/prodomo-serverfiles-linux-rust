import item
import app
import localeInfo
import player

## Internal Functions
MOUSE_BUTTON_LEFT = 0
MOUSE_BUTTON_RIGHT = 1

EMOJI_TEXT_COLOR = 0xffBEB47D


SHORTCUT_TYPE_INVENTORY = 0
SHORTCUT_TYPE_CHARACTER = 1
SHORTCUT_TYPE_CUBE = 2
SHORTCUT_TYPE_GAYA_CRAFTING = 3
SHORTCUT_TYPE_ITEM_SHOP = 4
SHORTCUT_TYPE_SHOP = 5

CUBE_QUICK_ADD = 0
CUBE_QUICK_REMOVE = 1

def __KeyToImage(key):
	keyDict = {
		app.DIK_LCONTROL : "emoji/key_ctrl",
		app.DIK_LSHIFT : "emoji/key_shift",
		app.DIK_LALT : "emoji/key_alt",
		MOUSE_BUTTON_LEFT : "emoji/key_lclick",
		MOUSE_BUTTON_RIGHT : "emoji/key_rclick",
	}
	if keyDict.has_key(key):
		return "|E{}|e".format(keyDict.get(key))
	else:
		return ""
	
	
def __BuildText(myText, keys):
	retString = ""
	for key in keys:
		retString += __KeyToImage(key)
		retString += " + "
	
	retString = retString[:-2]
	retString += "-> "
	retString += myText
	return retString

## END -> Internal Functions

## Chest Preview -- Configuration
CHEST_PREVIEW_KEYS = (app.DIK_LALT,)
CHEST_PREVIEW_MOUSE = (MOUSE_BUTTON_RIGHT,)
CHEST_PREVIEW_IS_MOUSE = (MOUSE_BUTTON_LEFT,)
CHEST_PREVIEW_TEXT = __BuildText(localeInfo.EMOJI_PREVIEW_CHEST, CHEST_PREVIEW_KEYS+CHEST_PREVIEW_MOUSE)
CHEST_PREVIEW_IS_TEXT = __BuildText(localeInfo.EMOJI_PREVIEW_CHEST, CHEST_PREVIEW_KEYS+CHEST_PREVIEW_IS_MOUSE)

def IsChestPreview(iVnum):
	item.SelectItem(iVnum)
	if item.GetItemType() == item.ITEM_TYPE_GIFTBOX:
		return True
		
	return False

def IsKeyChestPreview():
	for key in CHEST_PREVIEW_KEYS:
		if not app.IsPressed(key):
			return False
	
	return True

## END -> Quick Opening -- Configuration
