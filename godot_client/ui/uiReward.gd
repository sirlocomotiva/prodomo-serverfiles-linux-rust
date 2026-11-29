class_name uiReward
## Port of `client/root/uireward.py` (godot_client/PORTING.md).

const IMG_DIR = "d:/ymir work/ui/game/reward_info/" # uireward.py:10
const IMG_ICON_DIR = "d:/ymir work/ui/game/reward_info/icons/" # uireward.py:11
const SCROLLBAR_HEIGHT = 337 # uireward.py:303

static var global_reward_info = {} # uireward.py:13
static var solo_reward_info = {} # uireward.py:119

const RewardWindow = preload("res://ui/uiReward/reward_window.gd") # uireward.py:384
const ScrollBarSpecial = preload("res://ui/uiReward/scroll_bar_special.gd") # uireward.py:655
const Grid = preload("res://ui/uiReward/grid.gd") # uireward.py:795


static func _static_init() -> void:
	global_reward_info = {
		0: {"type": player.REWARD_MISSION_DUNGEON, "subValue": 2, "icon_name": "zodiac_dungeon", "reward_items": [[31111, 1]]},
		1: {"type": player.REWARD_MISSION_FIRST_ITEM, "subValue": 319, "icon_name": "zodiac_9", "reward_items": [[31111, 1]]},
		2: {"type": player.REWARD_MISSION_AVERAGE_BONUS, "subValue": 55, "icon_name": "average_55", "reward_items": [[31111, 1]]},
		3: {"type": player.REWARD_MISSION_CUSTOM_SASH, "subValue": 25, "icon_name": "sash_25", "reward_items": [[31111, 1]]},
		4: {"type": player.REWARD_MISSION_FIRST_ITEM, "subValue": 310, "icon_name": "zodiac_0", "reward_items": [[31111, 1]]},
		5: {"type": player.REWARD_MISSION_LEVEL_UP, "subValue": 120, "icon_name": "lvl_120", "reward_items": [[31111, 1]]},
		6: {"type": player.REWARD_MISSION_LEVEL_UP, "subValue": 115, "icon_name": "lvl_115", "reward_items": [[31111, 1]]},
		7: {"type": player.REWARD_MISSION_LEVEL_UP_PET, "subValue": 115, "icon_name": "pet_lv_115", "reward_items": [[31111, 1]]},
		8: {"type": player.REWARD_MISSION_DUNGEON, "subValue": 1, "icon_name": "hydra_dungeon", "reward_items": [[31111, 1]]},
		9: {"type": player.REWARD_MISSION_DUNGEON, "subValue": 2, "icon_name": "meley_dungeon", "reward_items": [[31111, 1]]},
		10: {"type": player.REWARD_MISSION_SKILL_UPGRADE, "subValue": 40, "icon_name": "perfect_master", "reward_items": [[31111, 1]]},
		11: {"type": player.REWARD_MISSION_FIRST_ITEM, "subValue": 51002, "icon_name": "energy_crystal", "reward_items": [[31111, 1]]},
		12: {"type": player.REWARD_MISSION_FIRST_ITEM, "subValue": 18099, "icon_name": "tourmaline_bell_9", "reward_items": [[31111, 1]]},
		13: {"type": player.REWARD_MISSION_BATTLEPASS, "subValue": 0, "icon_name": "battlepass", "reward_items": [[31111, 1]]},
		14: {"type": player.REWARD_MISSION_BIOLOG, "subValue": 94, "icon_name": "bio_94", "reward_items": [[31111, 1]]},
		15: {"type": player.REWARD_MISSION_OFFLINESHOP_SLOT, "subValue": 40, "icon_name": "offlineshop_slot", "reward_items": [[31111, 1]]},
		16: {"type": player.REWARD_MISSION_INVENTORY_SLOT, "subValue": 40, "icon_name": "inventory_slot", "reward_items": [[31111, 1]]},
	}

	solo_reward_info = {
		0: {"type": player.REWARD_MISSION_LEVEL_UP, "subValue": 120, "max_value": 1, "level_difference": 0, "icon_name": "lvl_120", "reward_items": [[31111, 1]]},
		1: {"type": player.REWARD_MISSION_KILL_BOSS, "subValue": 6500, "max_value": 50, "level_difference": 0, "icon_name": "akzadur_low", "reward_items": [[31111, 1]]},
		2: {"type": player.REWARD_MISSION_KILL_BOSS, "subValue": 6501, "max_value": 200, "level_difference": 0, "icon_name": "akzadur_high", "reward_items": [[31111, 1]]},
		3: {"type": player.REWARD_MISSION_USE_ITEM, "subValue": 67997, "max_value": 10000, "level_difference": 0, "icon_name": "zodiac_enchant", "reward_items": [[31111, 1]]},
		4: {"type": player.REWARD_MISSION_USE_ITEM, "subValue": 67998, "max_value": 50, "level_difference": 0, "icon_name": "zodiac_attr", "reward_items": [[31111, 1]]},
		5: {"type": player.REWARD_MISSION_KILL_BOSS, "subValue": 2862, "max_value": 250, "level_difference": 0, "icon_name": "zodiac_dungeon", "reward_items": [[31111, 1]]},
		6: {"type": player.REWARD_MISSION_KILL_STONE, "subValue": 0, "max_value": 100000, "level_difference": 15, "icon_name": "metinstone", "reward_items": [[31111, 1]]},
		7: {"type": player.REWARD_MISSION_DUNGEON, "subValue": 0, "max_value": 1000, "level_difference": 0, "icon_name": "dungeon", "reward_items": [[31111, 1]]},
		8: {"type": player.REWARD_MISSION_KILL_BOSS, "subValue": 2493, "max_value": 100, "level_difference": 0, "icon_name": "beran_setaou", "reward_items": [[31111, 1]]},
		9: {"type": player.REWARD_MISSION_KILL_BOSS, "subValue": 2598, "max_value": 100, "level_difference": 0, "icon_name": "azrail", "reward_items": [[31111, 1]]},
		10: {"type": player.REWARD_MISSION_KILL_BOSS, "subValue": 2092, "max_value": 50, "level_difference": 0, "icon_name": "barones", "reward_items": [[31111, 1]]},
		11: {"type": player.REWARD_MISSION_KILL_BOSS, "subValue": 6091, "max_value": 400, "level_difference": 0, "icon_name": "razador", "reward_items": [[31111, 1]]},
		12: {"type": player.REWARD_MISSION_KILL_BOSS, "subValue": 6191, "max_value": 400, "level_difference": 0, "icon_name": "nemere", "reward_items": [[31111, 1]]},
		13: {"type": player.REWARD_MISSION_KILL_BOSS, "subValue": 20435, "max_value": 100, "level_difference": 0, "icon_name": "meley_chest", "reward_items": [[31111, 1]]},
		14: {"type": player.REWARD_MISSION_COMPLETE_SKILL, "subValue": 0, "max_value": 1, "level_difference": 0, "icon_name": "complete_skills", "reward_items": [[31111, 1]]},
		15: {"type": player.REWARD_MISSION_KILL_BOSS, "subValue": 0, "max_value": 2500, "level_difference": 0, "icon_name": "boss", "reward_items": [[31111, 1]]},
		16: {"type": player.REWARD_MISSION_PLAYTIME, "subValue": 43200, "max_value": 43200, "level_difference": 0, "icon_name": "playtime", "reward_items": [[31111, 1]]},
		17: {"type": player.REWARD_MISSION_OFFLINESHOP_SLOT, "subValue": 40, "max_value": 1, "level_difference": 0, "icon_name": "offlineshop_slot", "reward_items": [[31111, 1]]},
		18: {"type": player.REWARD_MISSION_INVENTORY_SLOT, "subValue": 40, "max_value": 1, "level_difference": 0, "icon_name": "inventory_slot", "reward_items": [[31111, 1]]},
		19: {"type": player.REWARD_MISSION_BUY_ITEM, "subValue": 51501, "max_value": 1, "level_difference": 0, "icon_name": "perma_ore", "reward_items": [[31111, 1]]},
		20: {"type": player.REWARD_MISSION_USE_ITEM, "subValue": 71084, "max_value": 100000, "level_difference": 0, "icon_name": "enchant", "reward_items": [[31111, 1]]},
		21: {"type": player.REWARD_MISSION_BATTLEPASS, "subValue": 0, "max_value": 1, "level_difference": 0, "icon_name": "battlepass", "reward_items": [[31111, 1]]},
	}


# uireward.py:305 GetMissionName
static func GetMissionName(_pageIdx, p_type, subValue, levelDifference = 0):
	var __localeText = {
		player.REWARD_MISSION_LEVEL_UP: "Level Up: %d",
		player.REWARD_MISSION_LEVEL_UP_PET: "Pet Level Up: %d",
		player.REWARD_MISSION_INVENTORY_SLOT: "Inventory Slot Opened: %dx",
		player.REWARD_MISSION_OFFLINESHOP_SLOT: "OfflineShop Slot Opened: %dx",
		player.REWARD_MISSION_AVERAGE_BONUS: "Average Bonus: %d",
		player.REWARD_MISSION_BATTLEPASS: "Finish BattlePass",
		player.REWARD_MISSION_CUSTOM_SASH: "Custom Sash",
		player.REWARD_MISSION_BIOLOG: "Biolog Mission: %d Level",
		player.REWARD_MISSION_COMPLETE_SKILL: "Complete All Skill To P",
	}
	var missionName = ""
	if not __localeText.has(p_type):
		if p_type == player.REWARD_MISSION_PASSIVE_SKILL_COMPLETE:
			missionName = "Complete Passive Skill: %s" % str(skill.GetSkillName(subValue))
		elif p_type == player.REWARD_MISSION_SKILL_UPGRADE:
			var skillGradeName = ""
			if subValue >= 50:
				skillGradeName = "Sage Perfect Master"
			elif subValue >= 40:
				skillGradeName = "Perfect Master"
			elif subValue >= 30:
				skillGradeName = "Grand Master"
			elif subValue >= 20:
				skillGradeName = "Master"
			missionName = "Complete a skill to %s" % skillGradeName
		elif p_type == player.REWARD_MISSION_FIRST_ITEM:
			if subValue == 0:
				missionName = "Capture a item"
			else:
				item.SelectItem(subValue)
				missionName = "Capture Item: %s" % str(item.GetItemName())
		elif p_type == player.REWARD_MISSION_KILL_BOSS:
			if subValue == 0:
				missionName = "Kill All Boss"
			else:
				missionName = "Kill Boss: %s" % str(nonplayer.GetMonsterName(subValue))
		elif p_type == player.REWARD_MISSION_KILL_STONE:
			if subValue == 0:
				missionName = "Kill All Stone"
			else:
				missionName = "Kill Stone: %s" % str(nonplayer.GetMonsterName(subValue))
		elif p_type == player.REWARD_MISSION_KILL_MONSTER:
			if subValue == 0:
				missionName = "Kill All Monster"
			else:
				missionName = "Kill Monster: %s" % str(nonplayer.GetMonsterName(subValue))
		elif p_type == player.REWARD_MISSION_DUNGEON:
			if subValue == 0:
				missionName = "Make All Dungeons"
			else:
				var __dungeonNames = {1093: "Devil Tower"}
				missionName = "Make Dungeon: %s" % (__dungeonNames[subValue] if __dungeonNames.has(subValue) else "Unknown")
		elif p_type == player.REWARD_MISSION_USE_ITEM:
			if subValue == 0:
				missionName = "Use All Item"
			else:
				item.SelectItem(subValue)
				missionName = "Use Item: %s" % str(item.GetItemName())
		elif p_type == player.REWARD_MISSION_SELL_ITEM:
			if subValue == 0:
				missionName = "Sell All Item"
			else:
				item.SelectItem(subValue)
				missionName = "Sell Item: %s" % str(item.GetItemName())
		elif p_type == player.REWARD_MISSION_BUY_ITEM:
			if subValue == 0:
				missionName = "Buy All Item"
			else:
				item.SelectItem(subValue)
				missionName = "Buy Item: %s" % str(item.GetItemName())
		elif p_type == player.REWARD_MISSION_PLAYTIME:
			missionName = "Play Time: %s" % str(localeInfo.SecondToDHM(subValue))
	else:
		var fmt = str(__localeText[p_type])
		if fmt.find("%") != -1:
			missionName = fmt % subValue
		else:
			missionName = fmt
	if levelDifference != 0:
		missionName += " " + ("(+- %d Level Difference)" % levelDifference)
	return missionName


# uireward.py:854 CreateWindow
static func CreateWindow(window, parent, windowPos, windowArgument = "", windowPositionRule = "", windowSize = [-1, -1], windowFontName = -1):
	window.SetParent(parent)
	window.SetPosition(windowPos[0], windowPos[1])
	if windowSize[0] != -1 or windowSize[1] != -1:
		window.SetSize(windowSize[0], windowSize[1])
	if windowPositionRule:
		var splitList = str(windowPositionRule).split(":")
		if splitList.size() == 2:
			var p_type = splitList[0]
			var mode = splitList[1]
			if p_type == "horizontal":
				if window is ui.TextLine_:
					if mode == "center":
						window.SetHorizontalAlignCenter()
					elif mode == "right":
						window.SetHorizontalAlignRight()
					elif mode == "left":
						window.SetHorizontalAlignLeft()
				else:
					if mode == "center":
						window.SetWindowHorizontalAlignCenter()
					elif mode == "right":
						window.SetWindowHorizontalAlignRight()
					elif mode == "left":
						window.SetWindowHorizontalAlignLeft()
			elif p_type == "vertical":
				if window is ui.TextLine_:
					if mode == "center":
						window.SetVerticalAlignCenter()
					elif mode == "top":
						window.SetVerticalAlignTop()
					elif mode == "bottom":
						window.SetVerticalAlignBottom()
				else:
					if mode == "top":
						window.SetWindowVerticalAlignTop()
					elif mode == "center":
						window.SetWindowVerticalAlignCenter()
					elif mode == "bottom":
						window.SetWindowVerticalAlignBottom()
	if windowArgument:
		if window is ui.TextLine_:
			if not UiUtil.eq(windowFontName, -1):
				window.SetFontName(windowFontName)
			window.SetText(windowArgument)
		elif window is ui.NumberLine:
			window.SetNumber(windowArgument)
		elif window is ui.ExpandedImageBox or window is ui.ImageBox:
			var img_path = windowArgument if str(windowArgument).find("gr2") == -1 else "icon/item/27995.tga"
			window.LoadImage(img_path)
	window.Show()
	return window


# uireward.py:905 NumberToDecimalString
static func NumberToDecimalString(n):
	var s = str(n)
	var parts = []
	var rem = s.length() % 3
	if rem > 0:
		parts.append(s.substr(0, rem))
	var idx = rem
	while idx < s.length():
		parts.append(s.substr(idx, 3))
		idx += 3
	return ".".join(parts)
