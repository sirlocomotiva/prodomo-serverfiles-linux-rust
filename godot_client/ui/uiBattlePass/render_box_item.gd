# Port of `client/root/uibattlepass.py` class `RenderBoxItem` (line 69).
extends "res://ui/ui/window.gd"


# uibattlepass.py:70 RenderBoxItem.Item
class Item extends ui.Window_:
	var id
	var mainWindow
	var backGround
	var missionImage
	var missionTitle
	var missionCount
	var rewardStars
	var tooltipItem
	var bIsSelected
	var parent

	# uibattlepass.py:71 RenderBoxItem.Item.__init__
	func _init(p_id, p_mainWindow):
		super._init()
		self.SetWindowName("RenderBoxItem")
		self.id = p_id
		self.baseX = 0
		self.baseY = 0

		var prog = battlepass.GetMissionProgress(p_id)
		var progress = prog[0]
		var missionType = prog[2]
		var info = battlepass.GetMissionInfo(p_id)
		var maxProgress = info[0]
		var missionPoints = info[1]
		var missionName = info[2]

		self.mainWindow = p_mainWindow

		if missionType == 0:
			self.backGround = ui.MakeExpandedImageBox(self, "d:/ymir work/ui/game/battle_pass/missions/daily.png", 0, 0, "not_pick")
		else:
			self.backGround = ui.MakeExpandedImageBox(self, "d:/ymir work/ui/game/battle_pass/missions/weekly.png", 0, 0, "not_pick")

		self.missionImage = ui.MakeExpandedImageBox(self.backGround, "d:/ymir work/ui/game/battle_pass/missions/icons/stones.png", 3, 3, "not_pick")
		self.missionImage.SetScale(0.8, 0.8)

		self.missionTitle = ui.MakeTextLineNew(self.backGround, 52, 2, str(missionName))
		if maxProgress == 0:
			self.missionTitle.SetText("Missing Mission %s" % str(p_id))
		self.missionCount = ui.MakeTextLineNew(self.backGround, 100, 27, "%s / %s" % [uiBattlePass.format_number(progress), uiBattlePass.format_number(maxProgress)])
		self.missionCount.SetHorizontalAlignCenter()
		self.missionCount.SetOutline()

		self.rewardStars = ui.MakeTextLineNew(self.backGround, 180, 27, str(missionPoints))
		self.rewardStars.SetHorizontalAlignCenter()
		self.rewardStars.SetOutline()

		self.tooltipItem = uiToolTip.ItemToolTip.new()
		if self.tooltipItem:
			self.tooltipItem.Hide()
		self.bIsSelected = false
		self.parent = null

	# uibattlepass.py:117 RenderBoxItem.Item.SetBasePosition
	func SetBasePosition(x, y):
		self.baseX = x
		self.baseY = y

	# uibattlepass.py:121 RenderBoxItem.Item.GetDungeonID
	func GetDungeonID():
		return self.id

	# uibattlepass.py:124 RenderBoxItem.Item.GetBasePosition
	func GetBasePosition():
		return [self.baseX, self.baseY]

	# uibattlepass.py:127 RenderBoxItem.Item.Show
	func Show():
		super.Show()

	# uibattlepass.py:130 RenderBoxItem.Item.OnRender
	func OnRender():
		var p = self.parent.get_ref() if self.parent is WeakRef else self.parent
		if p == null:
			return
		var posList = p.GetGlobalPosition()
		var yList = posList[1]
		var heightList = p.GetHeight()

		var texts = [self.missionCount, self.rewardStars, self.missionTitle]
		for text in texts:
			if text:
				var posText = text.GetGlobalPosition()
				var yText = posText[1]
				var szText = text.GetTextSize()
				var hText = szText[1]

				if yText < yList or (yText + hText > yList + heightList):
					text.Hide()
				else:
					text.Show()

	# uibattlepass.py:147 RenderBoxItem.Item.SetParent
	func SetParent(p_parent):
		super.SetParent(p_parent)
		self.parent = weakref(p_parent) if p_parent != null else null

	# uibattlepass.py:151 RenderBoxItem.Item.OnUpdate
	func OnUpdate():
		var prog = battlepass.GetMissionProgress(self.id)
		var progress = prog[0]
		var info = battlepass.GetMissionInfo(self.id)
		var maxProgress = info[0]

		self.missionCount.SetText("%s / %s" % [uiBattlePass.format_number(progress), uiBattlePass.format_number(maxProgress)])


var itemList
var selectedDungeon
var globalParent


# uibattlepass.py:158 RenderBoxItem.__init__
func _init():
	super._init()
	self.SetWindowName("ListBoxMissions")
	self.itemList = []
	self.selectedDungeon = 0
	self.globalParent = null


# uibattlepass.py:165 RenderBoxItem.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		self.itemList = []
		self.selectedDungeon = 0
		self.globalParent = null


# uibattlepass.py:173 RenderBoxItem.SetGlobalParent
func SetGlobalParent(p_parent):
	self.globalParent = weakref(p_parent) if p_parent != null else null


# uibattlepass.py:176 RenderBoxItem.OnScroll
func OnScroll(scrollPos):
	var totalHeight = 0
	for itemH in self.itemList:
		totalHeight += itemH.GetHeight()

	totalHeight -= self.GetHeight()

	for i in range(self.itemList.size()):
		var basePos = self.itemList[i].GetBasePosition()
		var xB = basePos[0]
		var yB = basePos[1]
		var setPos = yB - int(scrollPos * totalHeight)
		self.itemList[i].SetPosition(xB, setPos)


# uibattlepass.py:189 RenderBoxItem.AppendWindow
func AppendWindow(itemHeight, p_id, mainWindow):
	var it = Item.new(p_id, mainWindow)
	it.SetParent(self)
	it.SetSize(self.GetWidth(), itemHeight)

	if self.itemList.size() == 0:
		it.SetPosition(0, 0)
		it.SetBasePosition(0, 0)
	else:
		var lastItem = self.itemList[self.itemList.size() - 1]
		var pos = lastItem.GetLocalPosition()
		var y = pos[1]
		it.SetPosition(0, y + lastItem.GetHeight())
		it.SetBasePosition(0, y + lastItem.GetHeight())

	it.Show()
	self.itemList.append(it)


# uibattlepass.py:205 RenderBoxItem.ClearRenderBox
func ClearRenderBox():
	for i in range(self.itemList.size()):
		self.itemList[i].Hide()
		if self.itemList[i].has_method("Destroy"):
			self.itemList[i].Destroy()

	self.itemList = []
