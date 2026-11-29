class_name uieveniment
## Port of `client/root/uieveniment.py` (godot_client/PORTING.md).


# uieveniment.py:10 Eveniment
class Eveniment extends ui.ScriptWindow:
	const LITERE = 6
	const VNUM_LITERE = [
		30216,
		30213,
		30219,
		30214,
		30217,
		30210,
	]

	var toolTip = null
	var tooltipItem = null
	var dropletter: Array = []
	var titleBar = null
	var board = null
	var take_reward = null
	var wndItem = null
	var wndreward = null

	# uieveniment.py:21 Eveniment.__init__
	func _init():
		super._init()

		self.toolTip = null
		self.tooltipItem = null

		self.toolTip = uiToolTip.ItemToolTip.new()
		self.toolTip.HideToolTip()

		self.dropletter = []

		self.LoadWindow()

	# uieveniment.py:34 Eveniment.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uieveniment.py:37 Eveniment.Show
	func Show():
		self.LoadWindow()
		self.SetCenterPosition()

		super.Show()

	# uieveniment.py:43 Eveniment.LoadWindow
	func LoadWindow():
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "UIScript/eventlitere.py")

		self.titleBar = self.GetChild("TitleBar")
		self.board = self.GetChild("board")
		self.take_reward = self.GetChild("TakeReward")

		self.titleBar.SetCloseEvent(Callable(self, "Close"))
		self.take_reward.SetEvent(Callable(self, "TakeReward"))

		var wnd_item = ui.GridSlotWindow.new()
		wnd_item.SetParent(self)
		wnd_item.SetPosition(30, 60)
		wnd_item.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
		wnd_item.SetOverInItemEvent(Callable(self, "OverInItem"))
		wnd_item.SetOverOutItemEvent(Callable(self, "OverOutItem"))
		wnd_item.ArrangeSlot(0, self.LITERE, 1, 40, 48, 0, 0)
		wnd_item.RefreshSlot()
		wnd_item.SetSlotBaseImage("d:/ymir work/ui/public/Slot_Base.sub", 1.0, 1.0, 1.0, 1.0)
		wnd_item.Show()

		self.wndItem = wnd_item

		var wnd_reward = ui.GridSlotWindow.new()
		wnd_reward.SetParent(self)
		wnd_reward.SetPosition(51, 187)
		wnd_reward.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
		wnd_reward.SetOverInItemEvent(Callable(self, "OverInItemFromReward"))
		wnd_reward.SetOverOutItemEvent(Callable(self, "OverOutItem"))
		wnd_reward.ArrangeSlot(0, 6, 3, 32, 32, 0, 0)
		wnd_reward.RefreshSlot()
		wnd_reward.SetSlotBaseImage("d:/ymir work/ui/public/Slot_Base.sub", 1.0, 1.0, 1.0, 1.0)
		wnd_reward.Show()

		self.wndreward = wnd_reward

		self.SloturiLitere()
		self.SloturiRecompensa()

		self.tooltipItem = uiToolTip.ItemToolTip.new()
		self.tooltipItem.HideToolTip()

	# uieveniment.py:95 Eveniment.Close
	func Close():
		if self.toolTip:
			self.toolTip.HideToolTip()

		self.Hide()

	# uieveniment.py:101 Eveniment.AddDropLetters
	func AddDropLetters(_bPageIndex, _bSlotIndex, bItemVnum, bItemCount):
		self.dropletter = [bItemVnum, bItemCount]

	# uieveniment.py:104 Eveniment.Destroy
	func Destroy():
		self.ClearDictionary()

		self.tooltipItem = null
		self.toolTip = null
		self.wndItem = null
		self.wndreward = null

	# uieveniment.py:112 Eveniment.TakeReward
	func TakeReward():
		net.SendChatPacket("/give_reward")

	# uieveniment.py:115 Eveniment.SetItemToolTip
	func SetItemToolTip(tooltip_item):
		self.tooltipItem = tooltip_item

	# uieveniment.py:118 Eveniment.SloturiLitere
	func SloturiLitere():
		for index in range(self.LITERE):
			self.wndItem.SetItemSlot(index, self.VNUM_LITERE[index], 0)
			self.wndItem.ActivateSlot(index, (222.00 / 292.0), (0.00 / 100.0), (255.00 / 100.0), 7.0)

	# uieveniment.py:124 Eveniment.GetVnum
	func GetVnum(index):
		var key = int(index)
		if constInfo.drop_letters.has(key) and constInfo.drop_letters[key].has("iVnum"):
			return int(constInfo.drop_letters[key]["iVnum"])
		return 0

	# uieveniment.py:130 Eveniment.GetCount
	func GetCount(index):
		var key = int(index)
		if constInfo.drop_letters.has(key) and constInfo.drop_letters[key].has("iCount"):
			return int(constInfo.drop_letters[key]["iCount"])
		return 0

	# uieveniment.py:136 Eveniment.SloturiRecompensa
	func SloturiRecompensa():
		for i in range(constInfo.vnums_letters):
			var vnum = self.GetVnum(i)
			var itemCount = self.GetCount(i)
			self.wndreward.SetItemSlot(i, vnum, itemCount)

	# uieveniment.py:143 Eveniment.OverInItem
	func OverInItem(slotIndex):
		if self.tooltipItem:
			self.tooltipItem.SetItemToolTip(self.VNUM_LITERE[slotIndex])

	# uieveniment.py:147 Eveniment.OverInItemFromReward
	func OverInItemFromReward(slotIndex):
		if self.tooltipItem:
			var key = int(slotIndex)
			if constInfo.drop_letters.has(key):
				self.tooltipItem.SetItemToolTip(constInfo.drop_letters[key]["iVnum"])

	# uieveniment.py:151 Eveniment.OverOutItem
	func OverOutItem():
		if self.tooltipItem:
			self.tooltipItem.HideToolTip()

	# uieveniment.py:155 Eveniment.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Close()
		return true
