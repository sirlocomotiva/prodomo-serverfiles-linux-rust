# Port of `client/root/uievent.py` class `EventOverview` (line 153).
extends "res://ui/ui/script_window.gd"

const KingdomWarScoreBoard = preload("res://ui/uiEvent/kingdom_war_score_board.gd")
const EventRewardList = preload("res://ui/uiEvent/event_reward_list.gd")

const SATURDAY = 6
const SUNDAY = 7
const DEFAULT_WEEK = 1

static var _day_name_dict: Dictionary = {}
static var DAY_NAME_DICT: Dictionary:
	get:
		if _day_name_dict.is_empty():
			_day_name_dict = {
				0: localeInfo.Get("TOOLTIP_EVENT_MONDAY"),
				1: localeInfo.Get("TOOLTIP_EVENT_TUESDAY"),
				2: localeInfo.Get("TOOLTIP_EVENT_WEDNESDAY"),
				3: localeInfo.Get("TOOLTIP_EVENT_THURSDAY"),
				4: localeInfo.Get("TOOLTIP_EVENT_FRIDAY"),
				5: localeInfo.Get("TOOLTIP_EVENT_SATURDAY"),
				6: localeInfo.Get("TOOLTIP_EVENT_SUNDAY"),
			}
		return _day_name_dict
	set(v):
		_day_name_dict = v
static var _event_name_dict: Dictionary = {}
static var EVENT_NAME_DICT: Dictionary:
	get:
		if _event_name_dict.is_empty():
			_event_name_dict = {
				eventMgr.EVENT_TYPE_EXPERIENCE: localeInfo.Get("TOOLTIP_EVENT_TYPE_EXPERIENCE"),
				eventMgr.EVENT_TYPE_ITEM_DROP: localeInfo.Get("TOOLTIP_EVENT_TYPE_ITEM_DROP"),
				eventMgr.EVENT_TYPE_BOSS: localeInfo.Get("TOOLTIP_EVENT_TYPE_BOSS"),
				eventMgr.EVENT_TYPE_METIN: localeInfo.Get("TOOLTIP_EVENT_TYPE_METIN"),
				eventMgr.EVENT_TYPE_MINING: localeInfo.Get("TOOLTIP_EVENT_TYPE_MINING"),
				eventMgr.EVENT_TYPE_GOLD_FROG: localeInfo.Get("TOOLTIP_EVENT_TYPE_GOLD_FROG"),
				eventMgr.EVENT_TYPE_MOONLIGHT: localeInfo.Get("TOOLTIP_EVENT_TYPE_MOONLIGHT"),
				eventMgr.EVENT_TYPE_HEXEGONAL_CHEST: localeInfo.Get("TOOLTIP_EVENT_TYPE_HEXEGONAL_CHEST"),
				eventMgr.EVENT_TYPE_FISHING: localeInfo.Get("TOOLTIP_EVENT_TYPE_FISHING"),
				eventMgr.EVENT_TYPE_HIDE_AND_SEEK: localeInfo.Get("TOOLTIP_EVENT_TYPE_HIDE_AND_SEEK"),
				eventMgr.EVENT_TYPE_OX: localeInfo.Get("TOOLTIP_EVENT_TYPE_OX"),
				eventMgr.EVENT_TYPE_TANAKA: localeInfo.Get("TOOLTIP_EVENT_TYPE_TANAKA"),
				eventMgr.EVENT_TYPE_SIEGE_WAR: localeInfo.Get("TOOLTIP_EVENT_TYPE_SIEGE_WAR"),
				eventMgr.EVENT_TYPE_KINGDOM_WAR: localeInfo.Get("TOOLTIP_EVENT_TYPE_KINGDOM_WAR"),
			}
		return _event_name_dict
	set(v):
		_event_name_dict = v

var toolTip = null
var bannerDict: Dictionary = {}
var weekendDict: Dictionary = {}
var weekDict: Dictionary = {}
var activeEventDict: Dictionary = {}
var updateTime = 0
var calendarWeek: int = DEFAULT_WEEK
var board = null
var calendarEffect = null
var eventRewardBar = null
var wndKingdomWarScoreBoard = null



# uievent.py:182 EventOverview.__init__
func _init():
	super._init()

	self.toolTip = uiToolTip.ToolTip.new()

	self.bannerDict = {}
	self.weekendDict = {}
	self.weekDict = {}
	self.activeEventDict = {}
	self.updateTime = 0

	self.__BuildCalendar()
	self.calendarWeek = self.__GetCurrentMonthWeek()

	self.__LoadScript()


# uievent.py:198 EventOverview.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uievent.py:201 EventOverview.__LoadScript
func __LoadScript():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/EventOverviewWindow.py")

	self.board = self.GetChild("board")
	self.calendarEffect = self.GetChild("calendar_effect")
	self.eventRewardBar = self.GetChild("EventRewardBarWindow")

	self.bannerDict = {
		1: self.GetChild("calendar_01"),
		2: self.GetChild("calendar_02"),
		3: self.GetChild("calendar_03"),
		4: self.GetChild("calendar_04"),
		5: self.GetChild("calendar_05"),
		6: self.GetChild("calendar_06"),
		7: self.GetChild("calendar_07"),
	}

	self.GetChild("Event_Title_Bar").SetCloseEvent(Callable(self, "Close"))
	self.GetChild("prev_button").SetEvent(Callable(self, "__PrevCalendarPage"))
	self.GetChild("next_button").SetEvent(Callable(self, "__NextCalendarPage"))

	self.eventRewardBar.Hide()

	for key in self.bannerDict.keys():
		var banner = self.bannerDict[key]
		banner.SetStringEvent("MOUSE_OVER_IN", Callable(self, "ShowEventTooltip"), key)
		banner.SetStringEvent("MOUSE_OVER_OUT", Callable(self, "HideEventTooltip"))

	self.__SetCalendarWeek(self.calendarWeek)

	self.wndKingdomWarScoreBoard = KingdomWarScoreBoard.new()
	self.wndKingdomWarScoreBoard.Hide()


# uievent.py:239 EventOverview.KingdomWarScore
func KingdomWarScore(score_shinsoo, score_chunjo, score_jinno):
	if not self.wndKingdomWarScoreBoard:
		self.wndKingdomWarScoreBoard = KingdomWarScoreBoard.new()

	if not self.wndKingdomWarScoreBoard.IsShow():
		self.wndKingdomWarScoreBoard.Show()

	self.wndKingdomWarScoreBoard.UpdateScore(score_shinsoo, score_chunjo, score_jinno)


# uievent.py:248 EventOverview.__BuildCalendar
func __BuildCalendar():
	var monthDayCount = self.__GetCurrentMonthDayCount()
	var month = self.__GetCurrentMonth()
	var year = self.__GetCurrentYear()

	var weekDays: Array = []
	var weekCount: int = 1

	for day in range(1, monthDayCount + 1):
		var unix_t = Time.get_unix_time_from_datetime_dict({"year": year, "month": month, "day": day, "hour": 12, "minute": 0, "second": 0})
		var dt = Time.get_datetime_dict_from_unix_time(unix_t)
		var wd = int(dt["weekday"]) # 0=Sun, 1=Mon..6=Sat
		var weekDay = 7 if wd == 0 else wd # isoweekday: 1=Mon..7=Sun

		var isWeekend = false
		if weekDay == SATURDAY or weekDay == SUNDAY:
			isWeekend = true

		self.weekendDict[day] = isWeekend
		weekDays.append(day)

		if (day % 7 == 0) or (day == monthDayCount):
			self.weekDict[weekCount] = weekDays
			weekCount += 1
			weekDays = []


# uievent.py:275 EventOverview.Destroy
func Destroy():
	self.ClearDictionary()

	self.calendarEffect = 0
	self.toolTip = null
	self.wndKingdomWarScoreBoard = null


# uievent.py:283 EventOverview.Open
func Open():
	if not eventMgr.GetRequestEventData():
		self.ClearActiveEvents()

		var month = self.__GetCurrentMonth() - 1
		net.SendRequestEventData(month)
		return

	self.RefreshActiveEvent()
	self.SetTop()
	self.Show()


# uievent.py:297 EventOverview.ClearActiveEvents
func ClearActiveEvents():
	for key in self.activeEventDict.keys():
		var ev = self.activeEventDict[key]
		ev.Hide()
	self.activeEventDict.clear()


# uievent.py:302 EventOverview.Close
func Close():
	self.Hide()


# uievent.py:305 EventOverview.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uievent.py:309 EventOverview.SetEventTooltip
func SetEventTooltip(day, eventCount):
	if self.toolTip == null:
		return
	self.toolTip.SetParent(self)
	self.toolTip.SetThinBoardSize(275)

	var year = self.__GetCurrentYear()
	var month = self.__GetCurrentMonth()
	var unix_t = Time.get_unix_time_from_datetime_dict({"year": year, "month": month, "day": day, "hour": 12, "minute": 0, "second": 0})
	var dt = Time.get_datetime_dict_from_unix_time(unix_t)
	var wd = int(dt["weekday"])
	var weekDay = 6 if wd == 0 else wd - 1 # Python weekday(): 0=Mon..6=Sun
	var dayName = DAY_NAME_DICT.get(weekDay, "")
	var dateString = "%d/%d/%d - %s" % [day, month, year, dayName]
	self.toolTip.AppendTextLine(dateString, self.toolTip.TITLE_COLOR)
	self.toolTip.AppendSpace(3)

	for i in range(eventCount):
		var ev_data = eventMgr.GetEventData(i, day)
		var ev_type = ev_data[1]
		var start_t = ev_data[2]
		var end_t = ev_data[3]
		var value0 = ev_data[4]

		var eventName = EVENT_NAME_DICT.get(ev_type, "")
		var start_dt = Time.get_datetime_dict_from_unix_time(int(start_t))
		var end_dt = Time.get_datetime_dict_from_unix_time(int(end_t))
		var timeStart = "%02d:%02d" % [int(start_dt["hour"]), int(start_dt["minute"])]
		var timeEnd = "%02d/%02d/%04d - %02d:%02d" % [int(end_dt["day"]), int(end_dt["month"]), int(end_dt["year"]), int(end_dt["hour"]), int(end_dt["minute"])]

		if ev_type == eventMgr.EVENT_TYPE_EXPERIENCE or ev_type == eventMgr.EVENT_TYPE_ITEM_DROP:
			self.toolTip.AppendTextLine("%s[%d%%]: %s | %s" % [eventName, int(value0), timeStart, timeEnd])
		else:
			self.toolTip.AppendTextLine("%s: %s | %s" % [eventName, timeStart, timeEnd])

		self.toolTip.AppendSpace(1)

	self.toolTip.SetToolTipPosition(0, self.GetHeight() + self.toolTip.GetHeight() - 10)
	self.toolTip.SetWindowHorizontalAlignCenter()
	self.toolTip.AlignHorizonalCenter()


# uievent.py:341 EventOverview.ShowEventTooltip
func ShowEventTooltip(index):
	var day = self.__FindDayByIndex(index)
	var eventCount = eventMgr.GetDayEventCount(day)

	if eventCount:
		self.SetEventTooltip(day, eventCount)
		if self.toolTip != null:
			self.toolTip.Show()


# uievent.py:349 EventOverview.HideEventTooltip
func HideEventTooltip():
	if self.toolTip != null:
		self.toolTip.ClearToolTip()
		self.toolTip.Hide()


# uievent.py:353 EventOverview.__FindDayByIndex
func __FindDayByIndex(bannerIndex):
	var dayPos = bannerIndex - 1
	if self.weekDict[self.calendarWeek].size() < bannerIndex:
		return 0

	return self.weekDict[self.calendarWeek][dayPos]


# uievent.py:361 EventOverview.__FindWeekDayByMonthDay
func __FindWeekDayByMonthDay(day):
	var pos = 1

	for i in range(self.weekDict[self.calendarWeek].size()):
		if self.weekDict[self.calendarWeek][i] == day:
			return pos
		pos += 1

	return 0


# uievent.py:371 EventOverview.__PrevCalendarPage
func __PrevCalendarPage():
	self.__SetCalendarWeek(self.calendarWeek - 1)


# uievent.py:374 EventOverview.__NextCalendarPage
func __NextCalendarPage():
	self.__SetCalendarWeek(self.calendarWeek + 1)


# uievent.py:377 EventOverview.__SetCalendarWeek
func __SetCalendarWeek(week):
	if week > self.weekDict.size():
		return

	if week < DEFAULT_WEEK:
		return

	var ShownBanner: Array = []
	var bannerIndex: int = 1
	for day in self.weekDict[week]:
		var imagePath: String
		if self.weekendDict[day] == true:
			imagePath = "d:/ymir work/ui/calendar/calendar_weekend_day%d.sub"
		else:
			imagePath = "d:/ymir work/ui/calendar/calendar_work_day%d.sub"

		self.bannerDict[bannerIndex].LoadImage(imagePath % day)
		self.bannerDict[bannerIndex].SetScale(0.6, 0.6)
		ShownBanner.append(bannerIndex)
		bannerIndex += 1

	for key in self.bannerDict.keys():
		var banner = self.bannerDict[key]
		if not ShownBanner.has(key):
			banner.Hide()
		else:
			banner.Show()

	var currentWeek = self.__GetCurrentMonthWeek()
	if week == currentWeek:
		var currentDay = self.__GetCurrentDay()
		var pos = self.__GetBannerPosition(currentWeek, currentDay)
		if pos != -1:
			self.calendarEffect.SetPosition(3 + 45 * pos, 5)
			self.calendarEffect.Show()
	else:
		self.calendarEffect.Hide()

	self.calendarWeek = week


# uievent.py:420 EventOverview.__GetBannerPosition
func __GetBannerPosition(week, day):
	for i in range(self.weekDict[week].size()):
		if self.weekDict[week][i] == day:
			return i

	return -1


# uievent.py:427 EventOverview.RefreshActiveEvent
func RefreshActiveEvent():
	var activeEventCount = 0
	for day in range(1, eventMgr.DAY_MAX_NUM + 1):
		var eventCount = eventMgr.GetDayEventCount(day)
		for eventIdx in range(eventCount):
			var ev_data = eventMgr.GetEventData(eventIdx, day)
			var ev_id = ev_data[0]
			var ev_type = ev_data[1]
			var start_t = ev_data[2]
			var end_t = ev_data[3]
			var completed = ev_data[6]
			var currentTime = int(Time.get_unix_time_from_system())

			if completed:
				if self.activeEventDict.has(ev_id):
					self.activeEventDict[ev_id].Hide()
					self.activeEventDict.erase(ev_id)
					self.ArrangeEventRewardPosition()
				continue

			if (start_t < currentTime) and (end_t < currentTime):
				if self.activeEventDict.has(ev_id):
					self.activeEventDict[ev_id].Hide()
					self.activeEventDict.erase(ev_id)
					self.ArrangeEventRewardPosition()
					continue

			if (start_t <= currentTime) and (end_t > currentTime):
				if not self.activeEventDict.has(ev_id):
					var eventName = EVENT_NAME_DICT.get(ev_type, "")
					var eventReward = EventRewardList.new(self)
					eventReward.SetParent(self)
					eventReward.SetPosition(0, 100 + 20 + (50 * activeEventCount))
					eventReward.SetEventButtonText(eventName)
					eventReward.SetEventText(localeInfo.SecondToDHM(end_t - currentTime))
					eventReward.SetRewardItemSlot(ev_type)
					eventReward.Show()

					self.SetSize(self.GetWidth(), 174 + 50 * activeEventCount)
					self.board.SetSize(self.board.GetWidth(), 174 + 50 * activeEventCount)

					self.activeEventDict[ev_id] = eventReward
				else:
					self.activeEventDict[ev_id].SetEventText(localeInfo.SecondToDHM(end_t - currentTime))

				activeEventCount += 1

	if activeEventCount:
		if not self.eventRewardBar.IsShow():
			self.eventRewardBar.Show()
	else:
		if self.eventRewardBar.IsShow():
			self.eventRewardBar.Hide()

			self.SetSize(self.GetWidth(), 100)
			self.board.SetSize(self.board.GetWidth(), 100)


# uievent.py:482 EventOverview.ArrangeEventRewardPosition
func ArrangeEventRewardPosition():
	var eventCount = 0
	for ev in self.activeEventDict.values():
		ev.SetPosition(0, 100 + 20 + (50 * eventCount))

		self.SetSize(self.GetWidth(), 174 + 50 * eventCount)
		self.board.SetSize(self.board.GetWidth(), 174 + 50 * eventCount)

		eventCount += 1


# uievent.py:492 EventOverview.OnUpdate
func OnUpdate():
	if self.updateTime < app.GetTime():
		if self.IsShow():
			self.RefreshActiveEvent()
			self.updateTime = 30 + app.GetTime()


# uievent.py:500 EventOverview.__GetCurrentDay
func __GetCurrentDay():
	return int(Time.get_datetime_dict_from_system()["day"])


# uievent.py:503 EventOverview.__GetCurrentMonthWeek
func __GetCurrentMonthWeek():
	var currentDay = int(Time.get_datetime_dict_from_system()["day"])
	for key in self.weekDict.keys():
		if self.weekDict[key].has(currentDay):
			return key

	return DEFAULT_WEEK


# uievent.py:511 EventOverview.__GetCurrentMonthDayCount
func __GetCurrentMonthDayCount():
	var dt = Time.get_datetime_dict_from_system()
	var year = int(dt["year"])
	var month = int(dt["month"])
	var days_in_month = [0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	if month == 2 and (year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)):
		return 29
	return days_in_month[month]


# uievent.py:515 EventOverview.__GetCurrentMonth
func __GetCurrentMonth():
	return int(Time.get_datetime_dict_from_system()["month"])


# uievent.py:518 EventOverview.__GetCurrentYear
func __GetCurrentYear():
	return int(Time.get_datetime_dict_from_system()["year"])
