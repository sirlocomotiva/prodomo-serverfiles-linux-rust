class_name uiWorldBoss
## Port of `client/root/uiworldboss.py` (godot_client/PORTING.md).

const WorldBossRanking = preload("res://ui/uiWorldBoss/world_boss_ranking.gd") # uiworldboss.py:19
const WorldBoss = preload("res://ui/uiWorldBoss/world_boss.gd") # uiworldboss.py:302


# uiworldboss.py:14 SecondToColonTypeHMS
static func SecondToColonTypeHMS(seconds):
	var total = int(seconds)
	var hours = UiUtil.div(total, 3600)
	var remainder = UiUtil.mod(total, 3600)
	var minutes = UiUtil.div(remainder, 60)
	var secs = UiUtil.mod(remainder, 60)
	return "%02d:%02d:%02d" % [hours, minutes, secs]
