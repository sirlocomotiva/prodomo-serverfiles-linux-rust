# Port of `client/root/uievent.py` class `EventRewardList` (line 50).
extends "res://ui/ui/script_window.gd"

const SKILL_SLOT_ENABLE = "d:/ymir work/ui/pet/skill_button/skill_enable_button.sub"

var tooltipItem = null
var eventType: int = 0
var wndOverviewEvent = null
var eventButton = null
var rewardItemSlot = null
var eventDurationText = null


# uievent.py:52 EventRewardList.__init__
func _init(OverviewWindow):
	super._init()
	self.__LoadScript()
	self.tooltipItem = uiToolTip.ItemToolTip.new()
	self.eventType = 0
	self.wndOverviewEvent = OverviewWindow


# uievent.py:59 EventRewardList.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		self.tooltipItem = null
		self.eventType = 0


# uievent.py:64 EventRewardList.__LoadScript
func __LoadScript():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/EventRewardListWindow.py")

	self.eventButton = self.GetChild("EventButton")
	self.rewardItemSlot = self.GetChild("reward_item_slot")
	self.eventDurationText = self.GetChild("EventDuration")

	self.eventButton.SetEvent(Callable(self, "OpenEventDescription"))
	self.rewardItemSlot.SetOverInItemEvent(Callable(self, "OverInItem"))
	self.rewardItemSlot.SetOverOutItemEvent(Callable(self, "OverOutItem"))


# uievent.py:79 EventRewardList.SetEventText
func SetEventText(text):
	self.eventDurationText.SetText(text)


# uievent.py:82 EventRewardList.SetEventButtonText
func SetEventButtonText(text):
	self.eventButton.SetText(text)


# uievent.py:85 EventRewardList.SetRewardItemSlot
func SetRewardItemSlot(event_type):
	self.eventType = event_type

	for i in range(eventMgr.REWARD_MAX_NUM):
		var reward_data = eventMgr.GetEventRewardData(event_type, i)
		var itemVnum = reward_data[0]
		var itemCount = reward_data[1]

		if itemVnum > 0 and itemCount > 0:
			self.rewardItemSlot.SetItemSlot(i, itemVnum, itemCount)
		else:
			self.rewardItemSlot.ClearSlot(i)
			self.rewardItemSlot.SetCoverButton(i, SKILL_SLOT_ENABLE, SKILL_SLOT_ENABLE, SKILL_SLOT_ENABLE, SKILL_SLOT_ENABLE, false, false)
			self.rewardItemSlot.SetAlwaysRenderCoverButton(i)


# uievent.py:98 EventRewardList.OpenEventDescription
func OpenEventDescription():
	var ev_type = self.eventType

	if ev_type == eventMgr.EVENT_TYPE_BOSS:
		self.wndOverviewEvent.Close()
		net.SendRequestEventQuest("boss_event")
	elif ev_type == eventMgr.EVENT_TYPE_FISHING:
		self.wndOverviewEvent.Close()
		net.SendRequestEventQuest("fishing_event")
	elif ev_type == eventMgr.EVENT_TYPE_GOLD_FROG:
		self.wndOverviewEvent.Close()
		net.SendRequestEventQuest("golden_frog_event")
	elif ev_type == eventMgr.EVENT_TYPE_HEXEGONAL_CHEST:
		self.wndOverviewEvent.Close()
		net.SendRequestEventQuest("hexegonal_drop_event")
	elif ev_type == eventMgr.EVENT_TYPE_HIDE_AND_SEEK:
		self.wndOverviewEvent.Close()
		net.SendRequestEventQuest("hide_seek_event")
	elif ev_type == eventMgr.EVENT_TYPE_METIN:
		self.wndOverviewEvent.Close()
		net.SendRequestEventQuest("metin_event")
	elif ev_type == eventMgr.EVENT_TYPE_MINING:
		self.wndOverviewEvent.Close()
		net.SendRequestEventQuest("mining_event")
	elif ev_type == eventMgr.EVENT_TYPE_MOONLIGHT:
		self.wndOverviewEvent.Close()
		net.SendRequestEventQuest("moonlight_drop_event")
	elif ev_type == eventMgr.EVENT_TYPE_OX:
		self.wndOverviewEvent.Close()
		net.SendRequestEventQuest("oxevent_manager")
	elif ev_type == eventMgr.EVENT_TYPE_TANAKA:
		self.wndOverviewEvent.Close()
		net.SendRequestEventQuest("tanaka_event")


# uievent.py:141 EventRewardList.OverOutItem
func OverOutItem():
	if self.tooltipItem != null:
		self.tooltipItem.HideToolTip()


# uievent.py:145 EventRewardList.OverInItem
func OverInItem(slot):
	if self.tooltipItem != null:
		var reward_data = eventMgr.GetEventRewardData(self.eventType, slot)
		var itemVnum = reward_data[0]
		if itemVnum:
			self.tooltipItem.ClearToolTip()
			self.tooltipItem.AddItemData(itemVnum, 0)
