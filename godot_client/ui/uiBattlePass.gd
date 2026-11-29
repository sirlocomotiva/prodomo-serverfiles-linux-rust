class_name uiBattlePass
## Port of `client/root/uibattlepass.py` (godot_client/PORTING.md).

const ROOT_PATH = "d:/ymir work/ui/game/battle_pass/" # uibattlepass.py:8

const BATTLE_PASS_PAGE_MAIN = 1 # uibattlepass.py:10
const BATTLE_PASS_PAGE_MISSIONS = 2 # uibattlepass.py:11
const BATTLE_PASS_PAGE_SHOP = 3 # uibattlepass.py:12

const BATTLE_PASS_REWARDS_PER_PAGE = 6 # uibattlepass.py:14

const BATTLE_PASS_EXP_PER_PAGE = 60000 # uibattlepass.py:16
const BATTLE_PASS_EXP_PAGES = 5 # uibattlepass.py:17

const BATTLE_PASS_START_TIME = 1691773200 # uibattlepass.py:19
const BATTLE_PASS_END_TIME = 1694451600 # uibattlepass.py:20

const RenderBoxItem = preload("res://ui/uiBattlePass/render_box_item.gd") # uibattlepass.py:69
const BattlePassWindow = preload("res://ui/uiBattlePass/battle_pass_window.gd") # uibattlepass.py:212


# uibattlepass.py:22 format_number
static func format_number(number):
	var suffixes = {
		12: "kkkk",
		9: "kkk",
		6: "kk",
		3: "k",
	}
	var exponents = [12, 9, 6, 3]
	for exponent in exponents:
		var threshold = pow(10.0, float(exponent))
		if float(number) >= threshold:
			var formatted_number = float(number) / threshold
			return "%.1f%s" % [formatted_number, suffixes[exponent]]
	return str(number)


# uibattlepass.py:40 unix_time_difference
static func unix_time_difference(start_time, end_time):
	var diff = int(end_time) - int(start_time)
	if diff < 0:
		diff = 0
	var days = diff / 86400
	var rem = diff % 86400
	var hours = rem / 3600
	var minutes = (rem / 60) % 60

	var time_parts = []
	if days > 0:
		time_parts.append("%dZile" % days)
	if hours > 0:
		time_parts.append("%dOre" % hours)
	if minutes > 0:
		time_parts.append("%dMinute" % minutes)

	return " ".join(time_parts)
