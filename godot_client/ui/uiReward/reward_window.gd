# Port of `client/root/uireward.py` class `RewardWindow` (line 384).
extends "res://ui/ui/window.gd"



# uireward.py:386 RewardWindow.RewardItemGlobal
class RewardItemGlobal extends ui.ImageBox:
	var __children = {}

	# uireward.py:387 RewardWindow.RewardItemGlobal.Destroy
	func Destroy():
		self.__children = {}

	# uireward.py:389 RewardWindow.RewardItemGlobal.GetRewardIndex
	func GetRewardIndex():
		return self.__children["rewardIndex"] if self.__children.has("rewardIndex") else 0

	# uireward.py:391 RewardWindow.RewardItemGlobal.__init__
	func _init(pageIdx, rewardIndex, rewardData):
		super._init()
		self.LoadReward(pageIdx, rewardIndex, rewardData)

	# uireward.py:394 RewardWindow.RewardItemGlobal.LoadReward
	func LoadReward(pageIdx, rewardIndex, rewardData):
		self.LoadImage(uiReward.IMG_DIR + "item_0.tga")
		self.Destroy()
		self.__children["rewardIndex"] = rewardIndex

		self.__children["rewardImage"] = uiReward.CreateWindow(ui.ImageBox.new(), self, [0, 0], uiReward.IMG_ICON_DIR + rewardData["icon_name"] + ".tga")

		var rewardName = uiReward.CreateWindow(ui.TextLine_.new(), self, [95, 55], uiReward.GetMissionName(pageIdx, rewardData["type"], rewardData["subValue"]), "horizontal:left")
		rewardName.SetPackedFontColor(grp.GenerateColor(0.9, 0.4745, 0.4627, 1.0))
		self.__children["rewardName"] = rewardName

		self.SetRewardPlayer(rewardData["player_name"])

		var g = uiReward.Grid.new(3, 2)
		g.reset()

		var rewardItems = uiReward.CreateWindow(ui.GridSlotWindow.new(), self, [345, 9])
		rewardItems.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
		rewardItems.SetOverInItemEvent(Callable(self, "OverInItem"))
		rewardItems.SetOverOutItemEvent(Callable(self, "OverOutItem"))
		rewardItems.ArrangeSlot(0, 3, 2, 32, 32, 0, 0)
		rewardItems.SetSlotBaseImage("d:/ymir work/ui/public/Slot_Base.sub", 1.0, 1.0, 1.0, 1.0)
		for rewardItem in rewardData["reward_items"]:
			var itemVnum = rewardItem[0]
			var itemCount = rewardItem[1]
			item.SelectItem(itemVnum)
			var sz = item.GetItemSize()
			var pos = g.find_blank(sz[0], sz[1])
			g.put(pos, sz[0], sz[1])
			rewardItems.SetItemSlot(pos, itemVnum, itemCount)
		rewardItems.RefreshSlot()
		self.__children["rewardItems"] = rewardItems

	# uireward.py:424 RewardWindow.RewardItemGlobal.SetRewardPlayer
	func SetRewardPlayer(playerName):
		if playerName == "":
			return
		var rewardPlayer = uiReward.CreateWindow(ui.TextLine_.new(), self, [95, 18], playerName, "horizontal:left")
		if player.GetName() == playerName:
			rewardPlayer.SetPackedFontColor(grp.GenerateColor(0.5411, 0.7254, 0.5568, 1.0))
		self.__children["rewardPlayer"] = rewardPlayer

	# uireward.py:432 RewardWindow.RewardItemGlobal.OverInItem
	func OverInItem(index):
		var rewardData = uiReward.global_reward_info[index] if uiReward.global_reward_info.has(index) else null
		if not rewardData:
			return
		var iface = constInfo.GetInterfaceInstance()
		if iface:
			if iface.tooltipItem and index < rewardData["reward_items"].size():
				iface.tooltipItem.SetItemToolTip(rewardData["reward_items"][index][0])

	# uireward.py:441 RewardWindow.RewardItemGlobal.OverOutItem
	func OverOutItem():
		var iface = constInfo.GetInterfaceInstance()
		if iface:
			if iface.tooltipItem:
				iface.tooltipItem.HideToolTip()


# uireward.py:446 RewardWindow.RewardItemSolo
class RewardItemSolo extends ui.ImageBox:
	var __children = {}

	# uireward.py:447 RewardWindow.RewardItemSolo.Destroy
	func Destroy():
		self.__children = {}

	# uireward.py:449 RewardWindow.RewardItemSolo.GetRewardIndex
	func GetRewardIndex():
		return self.__children["rewardIndex"] if self.__children.has("rewardIndex") else 0

	# uireward.py:451 RewardWindow.RewardItemSolo.__init__
	func _init(pageIdx, rewardIndex, rewardData):
		super._init()
		self.LoadReward(pageIdx, rewardIndex, rewardData)

	# uireward.py:454 RewardWindow.RewardItemSolo.LoadReward
	func LoadReward(pageIdx, rewardIndex, rewardData):
		self.LoadImage(uiReward.IMG_DIR + "item_1.tga")
		self.Destroy()
		self.__children["rewardIndex"] = rewardIndex

		self.__children["rewardImage"] = uiReward.CreateWindow(ui.ImageBox.new(), self, [0, 0], uiReward.IMG_ICON_DIR + rewardData["icon_name"] + ".tga")
		self.__children["bar"] = uiReward.CreateWindow(ui.ExpandedImageBox.new(), self, [92, 32], uiReward.IMG_DIR + "bar.tga")

		var lvl_diff = rewardData["level_difference"] if rewardData.has("level_difference") else 0
		var rewardName = uiReward.CreateWindow(ui.TextLine_.new(), self, [95, 55], uiReward.GetMissionName(pageIdx, rewardData["type"], rewardData["subValue"], lvl_diff), "horizontal:left")
		rewardName.SetPackedFontColor(grp.GenerateColor(0.9, 0.4745, 0.4627, 1.0))
		self.__children["rewardName"] = rewardName

		self.SetRewardValue(rewardData["value"])

		var g = uiReward.Grid.new(3, 2)
		g.reset()

		var rewardItems = uiReward.CreateWindow(ui.GridSlotWindow.new(), self, [345, 9])
		rewardItems.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
		rewardItems.SetOverInItemEvent(Callable(self, "OverInItem"))
		rewardItems.SetOverOutItemEvent(Callable(self, "OverOutItem"))
		rewardItems.ArrangeSlot(0, 3, 2, 32, 32, 0, 0)
		rewardItems.SetSlotBaseImage("d:/ymir work/ui/public/Slot_Base.sub", 1.0, 1.0, 1.0, 1.0)
		for rewardItem in rewardData["reward_items"]:
			var itemVnum = rewardItem[0]
			var itemCount = rewardItem[1]
			item.SelectItem(itemVnum)
			var sz = item.GetItemSize()
			var pos = g.find_blank(sz[0], sz[1])
			g.put(pos, sz[0], sz[1])
			rewardItems.SetItemSlot(pos, itemVnum, itemCount)
		rewardItems.RefreshSlot()
		self.__children["rewardItems"] = rewardItems

	# uireward.py:486 RewardWindow.RewardItemSolo.SetRewardValue
	func SetRewardValue(value):
		var maxValue = uiReward.solo_reward_info[self.GetRewardIndex()]["max_value"]

		self.__children["value"] = uiReward.CreateWindow(ui.TextLine_.new(), self, [95, 11], uiReward.NumberToDecimalString(value) + " / " + uiReward.NumberToDecimalString(maxValue))
		if value:
			self.__children["bar"].Show()
			self.__children["bar"].SetScale(float(value) * (1.0 / float(maxValue)), 1.0)
		else:
			self.__children["bar"].Hide()

	# uireward.py:496 RewardWindow.RewardItemSolo.OverInItem
	func OverInItem(index):
		var rewardData = uiReward.global_reward_info[index] if uiReward.global_reward_info.has(index) else null
		if not rewardData:
			return
		var iface = constInfo.GetInterfaceInstance()
		if iface:
			if iface.tooltipItem and index < rewardData["reward_items"].size():
				iface.tooltipItem.SetItemToolTip(rewardData["reward_items"][index][0])

	# uireward.py:505 RewardWindow.RewardItemSolo.OverOutItem
	func OverOutItem():
		var iface = constInfo.GetInterfaceInstance()
		if iface:
			if iface.tooltipItem:
				iface.tooltipItem.HideToolTip()


var __children = {}


# uireward.py:511 RewardWindow.Destroy
func Destroy():
	self.__children = {}


# uireward.py:514 RewardWindow.__init__
func _init():
	super._init()
	self.__LoadWindow()


# uireward.py:518 RewardWindow.__LoadWindow
func __LoadWindow():
	self.Destroy()

	self.AddFlag("movable")
	self.AddFlag("attach")
	self.AddFlag("float")
	self.AddFlag("animate")

	var board = uiReward.CreateWindow(ui.BoardWithTitleBar.new(), self, [0, 0], "", "", [484, 385])
	board.AddFlag("attach")
	board.SetCloseEvent(Callable(self, "Close"))
	self.__children["board"] = board

	var boardImage = uiReward.CreateWindow(ui.ImageBox.new(), board, [8, 30], uiReward.IMG_DIR + "board.tga")
	self.__children["boardImage"] = boardImage

	var scrollBar = uiReward.CreateWindow(uiReward.ScrollBarSpecial.new(false), boardImage, [459, 1], "", "", [9, uiReward.SCROLLBAR_HEIGHT])
	scrollBar.SetScale(uiReward.SCROLLBAR_HEIGHT / 2, uiReward.SCROLLBAR_HEIGHT)
	self.__children["scrollBar"] = scrollBar

	var listBox = uiReward.CreateWindow(ui.ListBoxEx.new(), boardImage, [4, 4], "", "", [boardImage.GetWidth(), boardImage.GetHeight()])
	listBox.SetViewItemCount(4)
	listBox.SetItemSize(450, 81)
	listBox.SetItemStep(83)
	listBox.SetScrollBar(scrollBar)
	self.__children["listBox"] = listBox

	var pageBtnImg = uiReward.CreateWindow(ui.ImageBox.new(), self, [3, 30 + boardImage.GetHeight() + 5], uiReward.IMG_DIR + "page_0.tga")
	self.__children["pageBtnImg"] = pageBtnImg

	var pageBtn = uiReward.CreateWindow(ui.ImageBox.new(), pageBtnImg, [0, 0], uiReward.IMG_DIR + "btn.tga")
	self.__children["pageBtn"] = pageBtn

	self.SetSize(484, 420)
	self.SetCenterPosition()

	for key in uiReward.global_reward_info.keys():
		uiReward.global_reward_info[key]["player_name"] = ""

	for key in uiReward.solo_reward_info.keys():
		uiReward.solo_reward_info[key]["value"] = 0

	self.__SetPage("", 0)


# uireward.py:565 RewardWindow.__SetPage
func __SetPage(_emptyArg, pageIdx):
	self.__children["pageIdx"] = pageIdx

	self.__children["pageBtn"].SetPosition(14 if pageIdx else 75, 8)
	self.__children["pageBtn"].SetEvent(Callable(self, "__SetPage"), "mouse_click", 0 if pageIdx else 1)
	self.__children["pageBtnImg"].LoadImage("%spage_%d.tga" % [uiReward.IMG_DIR, pageIdx])

	var listBox = self.__children["listBox"] if self.__children.has("listBox") else null
	var scrollBar = self.__children["scrollBar"] if self.__children.has("scrollBar") else null
	listBox.RemoveAllItems()

	scrollBar.SetPos(0)

	var totalY = 0
	if pageIdx == 0:
		for key in uiReward.global_reward_info.keys():
			listBox.AppendItem(RewardItemGlobal.new(pageIdx, key, uiReward.global_reward_info[key]))
			totalY += 83
	elif pageIdx == 1:
		for key in uiReward.solo_reward_info.keys():
			listBox.AppendItem(RewardItemSolo.new(pageIdx, key, uiReward.solo_reward_info[key]))
			totalY += 83

	var titles = ["Global Rewards", "Solo Rewards"]
	self.__children["board"].SetTitleName(titles[pageIdx])
	scrollBar.SetScale(uiReward.SCROLLBAR_HEIGHT, totalY if totalY > uiReward.SCROLLBAR_HEIGHT else uiReward.SCROLLBAR_HEIGHT)


# uireward.py:591 RewardWindow.RewardData
func RewardData(isGlobal, isNeedClean, commandText):
	var pageIdx = self.__children["pageIdx"]
	if isGlobal:
		if isNeedClean:
			for key in uiReward.global_reward_info.keys():
				uiReward.global_reward_info[key]["player_name"] = ""

		if commandText != "empty":
			var dataList = str(commandText).split("#")
			for data in dataList:
				var dataSplit = str(data).split("?")
				if dataSplit.size() == 2:
					var idx = int(dataSplit[0])
					if uiReward.global_reward_info.has(idx):
						uiReward.global_reward_info[idx]["player_name"] = dataSplit[1]

					if pageIdx == 0:
						var listBox = self.__children["listBox"] if self.__children.has("listBox") else null
						for child in listBox.itemList:
							if child.GetRewardIndex() == idx:
								child.SetRewardPlayer(dataSplit[1])
								break
	else:
		if isNeedClean:
			for key in uiReward.solo_reward_info.keys():
				uiReward.solo_reward_info[key]["value"] = 0
		if commandText != "empty":
			var dataList = str(commandText).split("#")
			for data in dataList:
				var dataSplit = str(data).split("?")
				if dataSplit.size() == 2:
					var idx = int(dataSplit[0])
					if uiReward.solo_reward_info.has(idx):
						uiReward.solo_reward_info[idx]["value"] = int(dataSplit[1])

					if pageIdx == 1:
						var listBox = self.__children["listBox"] if self.__children.has("listBox") else null
						for child in listBox.itemList:
							if child.GetRewardIndex() == idx:
								child.SetRewardValue(int(dataSplit[1]))
								break


# uireward.py:632 RewardWindow.OnMouseWheel
func OnMouseWheel(length):
	var scrollBar = self.__children["scrollBar"] if self.__children.has("scrollBar") else null
	if scrollBar:
		if scrollBar.IsShow():
			scrollBar.OnMouseWheel(length)
			return true
	return false


# uireward.py:640 RewardWindow.Open
func Open():
	var packetStatus = self.__children["packetStatus"] if self.__children.has("packetStatus") else false
	if not packetStatus:
		net.SendChatPacket("/reward_system update")
		self.__children["packetStatus"] = true
	self.SetTop()
	self.Show()


# uireward.py:648 RewardWindow.Close
func Close():
	self.Hide()


# uireward.py:650 RewardWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
