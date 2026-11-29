# Port of `client/root/uiworldboss.py` class `WorldBoss` (line 302).
extends "res://ui/ui/script_window.gd"

const WorldBossRanking = preload("res://ui/uiWorldBoss/world_boss_ranking.gd")



# uiworldboss.py:304 WorldBoss.DescriptionBox
class DescriptionBox extends ui.Window_:
	var desc_index: int = -1

	# uiworldboss.py:305 DescriptionBox.__init__
	func _init():
		super._init()
		self.desc_index = -1

	# uiworldboss.py:309 DescriptionBox.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uiworldboss.py:312 DescriptionBox.SetIndex
	func SetIndex(index):
		self.desc_index = index

	# uiworldboss.py:315 DescriptionBox.OnRender
	func OnRender():
		event.RenderEventSet(self.desc_index)


const STATE_TEXT_COLOR = 4290945094

const WORLD_BOSS_STATE_NONE = 0
const WORLD_BOSS_STATE_WAIT_FOR_SPAWN = 1
const WORLD_BOSS_STATE_BOSS_SPAWNED = 2
const WORLD_BOSS_STATE_BOSS_KILLED = 3
const WORLD_BOSS_STATE_BREAK_TIME = 4
const WORLD_BOSS_STATE_END_CYCLE = 5

var desc_index: int = -1
var desc_line_count: int = 11
var desc_y: int = 7
var description_box = null
var ranking_board = null
var current_state: int = WORLD_BOSS_STATE_NONE
var run_time_end = 0
var cooldown_end = 0
var board = null
var desc_board = null
var button_prev = null
var button_next = null
var current_state_text = null
var run_time_text = null
var break_time_text = null
var total_damage_text = null
var min_damage_text = null
var ranking_button = null
var reward_button = null


# uiworldboss.py:327 WorldBoss.__init__
func _init():
	super._init()
	self.Initialize()

	self.LoadWindow()



# uiworldboss.py:337 WorldBoss.LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/WorldBossWindow.py")

	self.board = self.GetChild("board")

	self.desc_board = self.GetChild("desc_board")
	self.button_prev = self.GetChild("prev_button")
	self.button_next = self.GetChild("next_button")

	self.current_state_text = self.GetChild("current_state_text")

	self.run_time_text = self.GetChild("run_time_text")
	self.break_time_text = self.GetChild("break_time_text")
	self.total_damage_text = self.GetChild("total_damage_text")
	self.min_damage_text = self.GetChild("min_damage_text")

	self.ranking_button = self.GetChild("ranking_button")
	self.reward_button = self.GetChild("reward_button")

	self.board.SetCloseEvent(Callable(self, "Close"))

	self.description_box = DescriptionBox.new()
	self.description_box.SetParent(self.desc_board)
	self.description_box.Show()

	self.button_prev.SetEvent(Callable(self, "PrevDescriptionPage"))
	self.button_next.SetEvent(Callable(self, "NextDescriptionPage"))

	self.ranking_button.SetEvent(Callable(self, "ClickRankingButton"))
	self.reward_button.SetEvent(Callable(self, "ClickRewardButton"))

	self.current_state_text.SetText("")
	self.current_state_text.SetPackedFontColor(STATE_TEXT_COLOR)

	self.run_time_text.SetText("--:--")
	self.break_time_text.SetText("--:--")
	self.total_damage_text.SetText("0")
	self.min_damage_text.SetText("0")

	self.ranking_board = WorldBossRanking.new()


# uiworldboss.py:391 WorldBoss.Destroy
func Destroy():
	self.desc_index = -1
	self.desc_line_count = 11
	self.desc_y = 7
	self.description_box = null
	self.ranking_board = null

	self.current_state = WORLD_BOSS_STATE_NONE
	self.run_time_end = 0
	self.cooldown_end = 0


# uiworldboss.py:402 WorldBoss.Initialize
func Initialize():
	self.desc_index = -1
	self.desc_line_count = 11
	self.desc_y = 7
	self.description_box = null
	self.ranking_board = null

	self.current_state = WORLD_BOSS_STATE_NONE
	self.run_time_end = 0
	self.cooldown_end = 0


# uiworldboss.py:413 WorldBoss.ClickRankingButton
func ClickRankingButton():
	net.SendWorldBossRanking()

	if self.ranking_board:
		self.ranking_board.Open()


# uiworldboss.py:419 WorldBoss.ClickRewardButton
func ClickRewardButton():
	net.SendWorldBossGetReward()


# uiworldboss.py:422 WorldBoss.Close
func Close():
	if self.ranking_board:
		self.ranking_board.Close()

	event.ClearEventSet(self.desc_index)
	self.desc_index = -1

	if self.description_box:
		self.description_box.Hide()

	self.desc_y = 7

	self.Hide()


# uiworldboss.py:436 WorldBoss.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uiworldboss.py:440 WorldBoss.PrevDescriptionPage
func PrevDescriptionPage():
	# Defect (latent): `uiCommon.GetLineHeight` is an instance method, not a module function in Reference client.
	var line_height = 18
	if localeInfo.IsARABIC():
		line_height = line_height - 4

	var cur_start_line = event.GetVisibleStartLine(self.desc_index)
	var decrease_count = self.desc_line_count

	if cur_start_line - decrease_count < 0:
		return

	event.SetVisibleStartLine(self.desc_index, cur_start_line - decrease_count)
	self.desc_y += (line_height * decrease_count)


# uiworldboss.py:455 WorldBoss.NextDescriptionPage
func NextDescriptionPage():
	# Defect (latent): `uiCommon.GetLineHeight` and `event.GetProcessedLineCount` are undefined in Reference client.
	var line_height = 18
	if localeInfo.IsARABIC():
		line_height = line_height - 4
	var total_line_count = event.GetTotalLineCount(self.desc_index)
	var cur_start_line = event.GetVisibleStartLine(self.desc_index)
	var increase_count = self.desc_line_count

	if cur_start_line + increase_count >= total_line_count:
		increase_count = total_line_count - cur_start_line

	if increase_count < 0 or cur_start_line + increase_count >= total_line_count:
		return

	event.SetVisibleStartLine(self.desc_index, cur_start_line + increase_count)
	self.desc_y -= (line_height * increase_count)


# uiworldboss.py:474 WorldBoss.OnUpdate
func OnUpdate():
	var pos = self.desc_board.GetGlobalPosition()
	var xposEventSet = pos[0]
	var yposEventSet = pos[1]
	event.UpdateEventSet(self.desc_index, xposEventSet + 7, -(yposEventSet + self.desc_y))

	self.description_box.SetIndex(self.desc_index)
	self.description_box.SetTop()

	if self.current_state == WORLD_BOSS_STATE_BREAK_TIME:
		var left_cooldown = maxi(0, int(self.cooldown_end - app.GetGlobalTimeStamp()))
		self.break_time_text.SetText(uiWorldBoss.SecondToColonTypeHMS(left_cooldown))

		if left_cooldown <= 0:
			self.break_time_text.SetText("--:--")
			net.SendWorldBossRequestInfo()

	elif self.current_state in [WORLD_BOSS_STATE_WAIT_FOR_SPAWN, WORLD_BOSS_STATE_BOSS_SPAWNED, WORLD_BOSS_STATE_BOSS_KILLED]:
		var left_run_time = maxi(0, int(self.run_time_end - app.GetGlobalTimeStamp()))
		self.run_time_text.SetText(uiWorldBoss.SecondToColonTypeHMS(left_run_time))

		if left_run_time <= 0:
			self.break_time_text.SetText("--:--")
			net.SendWorldBossRequestInfo()


# uiworldboss.py:501 WorldBoss.Open
func Open():
	super.Show()

	event.ClearEventSet(self.desc_index)
	self.desc_index = event.RegisterEventSet(uiScriptLocale.Get("WORLD_BOSS_DESC_FILE"))
	self.desc_y = 7

	event.SetFontColor(self.desc_index, 0.7843, 0.7843, 0.7843)
	event.SetVisibleLineCount(self.desc_index, self.desc_line_count)

	if localeInfo.IsARABIC():
		event.SetEventSetWidth(self.desc_index, self.desc_board.GetWidth() - 20)

	event.SetRestrictedCount(self.desc_index, 120)

	if self.desc_line_count >= event.GetTotalLineCount(self.desc_index):
		self.button_prev.Hide()
		self.button_next.Hide()
	else:
		self.button_prev.Show()
		self.button_next.Show()

	if self.description_box:
		self.description_box.Show()

	net.SendWorldBossRequestInfo()


# uiworldboss.py:528 WorldBoss.RefreshRankingList
func RefreshRankingList():
	if self.ranking_board:
		self.ranking_board.RefreshRankingList()


# uiworldboss.py:532 WorldBoss.WorldBossProcess
func WorldBossProcess(p_type = null, data = null):
	if p_type == player.WORLD_BOSS_SUBHEADER_GC_INFO:
		var state = data[0]
		var run_time = data[1]
		var cooldown = data[2]
		var total_damage = data[3]
		var min_damage = data[4]

		self.current_state = state
		self.run_time_end = run_time
		self.cooldown_end = cooldown

		if state == WORLD_BOSS_STATE_WAIT_FOR_SPAWN:
			self.current_state_text.SetText(localeInfo.Get("WORLD_BOSS_STATE_WAIT_FOR_SPAWN"))
		elif state == WORLD_BOSS_STATE_BOSS_SPAWNED:
			self.current_state_text.SetText(localeInfo.Get("WORLD_BOSS_STATE_BOSS_SPAWNED"))
		elif state == WORLD_BOSS_STATE_BOSS_KILLED:
			self.current_state_text.SetText(localeInfo.Get("WORLD_BOSS_STATE_BOSS_KILLED"))
		elif state == WORLD_BOSS_STATE_BREAK_TIME:
			self.current_state_text.SetText(localeInfo.Get("WORLD_BOSS_STATE_BREAK_TIME"))

		self.total_damage_text.SetText(localeInfo.NumberToMoneyString(total_damage))
		self.min_damage_text.SetText(localeInfo.NumberToMoneyString(min_damage))

	elif p_type == player.WORLD_BOSS_SUBHEADER_GC_DAMAGE:
		self.total_damage_text.SetText(localeInfo.NumberToMoneyString(data))

	elif p_type == player.WORLD_BOSS_SUBHEADER_GC_RANKING:
		self.RefreshRankingList()
