# Port of `client/root/uiminigamefishevent.py` class `FishEventGamePage` (line 145).
extends "res://ui/ui/script_window.gd"

const SPECIAL_TYPE = 1
const NORMAL_TYPE = 2
const FISH_EVENT_TYPE_MAX = 3
const ITEM_FISH_EVENT_BOX = 25106
const ITEM_FISH_EVENT_BOX_SPECIAL = 25107

var isLoaded: int = 0
var wndMiniGameFish = null
var wndInterface = null
var wndInventory = null
var tooltipItem = null
var fishBoxSlot: Array = []
var fishBoxSlotPos: Array = []
var gridSlot = null
var currentShape: int = 0
var questionDialog = null
var useCountText = null
var useCount: int = 0
var scoreTextEffect = null
var scoreEffects: Array = []
var popupReward = null
var rewardVnum: int = 0
var fishPieceDict: Dictionary = {}


# uiminigamefishevent.py:146 FishEventGamePage.__init__
func _init(p_wndMiniGameFish):
	if not p_wndMiniGameFish:
		push_error("wndMiniGameFish parameter must be set to MiniGameFish")
		return

	super._init()
	self.isLoaded = 0
	self.SetWindowName("FishEventGamePageWindow")
	self.wndMiniGameFish = p_wndMiniGameFish

	if app.WJ_ENABLE_TRADABLE_ICON:
		self.wndInterface = null
		self.wndInventory = null

	self.tooltipItem = null

	self.fishBoxSlot = [0, 0, 0]
	self.fishBoxSlotPos = [-1, -1, -1]

	self.gridSlot = null
	self.currentShape = 0

	self.questionDialog = null

	self.useCountText = null
	self.useCount = 0

	self.scoreTextEffect = null
	self.scoreEffects = [null, null, null]

	self.popupReward = null
	self.rewardVnum = 0

	self.fishPieceDict = {
		app.FISH_EVENT_SHAPE_1: ["D:/Ymir Work/UI/minigame/fish_event/fish_1.sub", [0, 0], [1, 3]],
		app.FISH_EVENT_SHAPE_2: ["D:/Ymir Work/UI/minigame/fish_event/fish_2.sub", [0, 0], [1, 1]],
		app.FISH_EVENT_SHAPE_3: ["D:/Ymir Work/UI/minigame/fish_event/fish_3.sub", [-16, -16], [2, 2]],
		app.FISH_EVENT_SHAPE_4: ["D:/Ymir Work/UI/minigame/fish_event/fish_4.sub", [-16, -16], [2, 2]],
		app.FISH_EVENT_SHAPE_5: ["D:/Ymir Work/UI/minigame/fish_event/fish_5.sub", [-16, -16], [2, 2]],
		app.FISH_EVENT_SHAPE_6: ["D:/Ymir Work/UI/minigame/fish_event/fish_6.sub", [-8, -16], [3, 2]],
		app.FISH_EVENT_SHAPE_7: ["D:/Ymir Work/UI/minigame/fish_event/fish_7.sub", [-8, -16], [3, 2]],
	}

	self.__LoadWindow()


# uiminigamefishevent.py:193 FishEventGamePage.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiminigamefishevent.py:197 FishEventGamePage.BindInterface (WJ_ENABLE_TRADABLE_ICON)
func BindInterface(p_interface):
	self.wndInterface = p_interface


# uiminigamefishevent.py:200 FishEventGamePage.BindInventory (WJ_ENABLE_TRADABLE_ICON)
func BindInventory(inventory):
	self.wndInventory = inventory


# uiminigamefishevent.py:203 FishEventGamePage.SetItemToolTip
func SetItemToolTip(tooltip):
	self.tooltipItem = tooltip


# uiminigamefishevent.py:206 FishEventGamePage.__LoadWindow
func __LoadWindow():
	if self.isLoaded == 1:
		return
	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/minigamefishgamepage.py")

	self.GetChild("titlebar").SetCloseEvent(Callable(self, "Close"))
	self.GetChild("help_button").SetEvent(Callable(self, "__ClickHelpButton"))

	self.gridSlot = self.GetChild("GameSlot")
	self.gridSlot.SetSelectEmptySlotEvent(Callable(self, "__SelectEmptyGameSlot"))
	self.gridSlot.SetUnselectEmptySlotEvent(Callable(self, "__UnselectEmptyGameSlot"))
	self.gridSlot.SetUnselectItemSlotEvent(Callable(self, "__UnselectItemGameSlotEvent"))

	self.useCountText = self.GetChild("use_count_text")
	self.useCountText.SetText(str(self.useCount))

	for i in range(self.scoreEffects.size()):
		self.scoreEffects[i] = self.GetChild("score_completion_effect%d" % int(i + 1))
		self.scoreEffects[i].Hide()
		self.scoreEffects[i].SetEndFrameEvent(Callable(self, "__ScoreEffectEndFrameEvent").bind(i))

	self.scoreTextEffect = self.GetChild("score_completion_text_effect")
	self.scoreTextEffect.SetEndFrameEvent(Callable(self, "__ScoreTextEffectEndFrameEvent"))
	self.scoreTextEffect.Hide()

	var specialItemSlot = self.GetChild("SpecialItemSlot")
	specialItemSlot.SetSelectEmptySlotEvent(Callable(self, "__SelectEmptySlot"), SPECIAL_TYPE)
	specialItemSlot.SetOverInItemEvent(Callable(self, "OverInItem"), SPECIAL_TYPE)
	specialItemSlot.SetOverOutItemEvent(Callable(self, "OverOutItem"))
	specialItemSlot.SetSelectItemSlotEvent(Callable(self, "SelectItemSlot"), SPECIAL_TYPE)
	specialItemSlot.SetUnselectItemSlotEvent(Callable(self, "__UnselectItemSlot"), SPECIAL_TYPE)
	self.fishBoxSlot[SPECIAL_TYPE] = specialItemSlot

	var normalItemSlot = self.GetChild("NormalItemSlot")
	normalItemSlot.SetSelectEmptySlotEvent(Callable(self, "__SelectEmptySlot"), NORMAL_TYPE)
	normalItemSlot.SetOverInItemEvent(Callable(self, "OverInItem"), NORMAL_TYPE)
	normalItemSlot.SetOverOutItemEvent(Callable(self, "OverOutItem"))
	normalItemSlot.SetSelectItemSlotEvent(Callable(self, "SelectItemSlot"), NORMAL_TYPE)
	normalItemSlot.SetUnselectItemSlotEvent(Callable(self, "__UnselectItemSlot"), NORMAL_TYPE)
	self.fishBoxSlot[NORMAL_TYPE] = normalItemSlot


# uiminigamefishevent.py:257 FishEventGamePage.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uiminigamefishevent.py:261 FishEventGamePage.Show
func Show():
	super.Show()
	self.SetTop()
	if mouseModule.mouseController != null:
		mouseModule.mouseController.DeattachObjectPostProcess()

	for i in range(player.INVENTORY_PAGE_SIZE * player.INVENTORY_PAGE_COUNT):
		if player.GetItemIndex(i) == ITEM_FISH_EVENT_BOX_SPECIAL:
			self.__AddFishEventSlot(SPECIAL_TYPE, i)
			break

	for i in range(player.INVENTORY_PAGE_SIZE * player.INVENTORY_PAGE_COUNT):
		if player.GetItemIndex(i) == ITEM_FISH_EVENT_BOX:
			self.__AddFishEventSlot(NORMAL_TYPE, i)
			break


# uiminigamefishevent.py:276 FishEventGamePage.Close
func Close():
	if mouseModule.mouseController != null:
		if player.SLOT_TYPE_FISH_EVENT == mouseModule.mouseController.GetAttachedType():
			return

	if app.WJ_ENABLE_TRADABLE_ICON:
		if self.wndInterface:
			self.wndInterface.SetOnTopWindow(player.ON_TOP_WND_NONE)
			self.wndInterface.RefreshMarkInventoryBag()

	self.ClearFishBoxSlot()

	app.ShowCursor()

	if self.tooltipItem:
		self.tooltipItem.HideToolTip()

	if self.popupReward:
		self.popupReward.Close()

	super.Hide()


# uiminigamefishevent.py:299 FishEventGamePage.Destroy
func Destroy():
	self.ClearFishBoxSlot()

	if mouseModule.mouseController != null:
		if player.SLOT_TYPE_FISH_EVENT == mouseModule.mouseController.GetAttachedType():
			self.__DropAccept()

	self.isLoaded = 0
	self.wndMiniGameFish = null

	self.fishBoxSlot.clear()
	self.fishBoxSlotPos.clear()
	self.scoreEffects.clear()

	if app.WJ_ENABLE_TRADABLE_ICON:
		self.wndInterface = null
		self.wndInventory = null

	self.tooltipItem = null

	self.gridSlot = null
	self.currentShape = 0
	self.popupReward = null
	self.useCountText = null
	self.scoreTextEffect = null
	self.rewardVnum = 0

	self.ClearDictionary()


# uiminigamefishevent.py:333 FishEventGamePage.__ClickHelpButton
func __ClickHelpButton():
	if mouseModule.mouseController != null:
		if player.SLOT_TYPE_FISH_EVENT == mouseModule.mouseController.GetAttachedType():
			return

	if self.wndMiniGameFish:
		if self.wndMiniGameFish.wndWaitingPage:
			self.wndMiniGameFish.wndWaitingPage.Show()
			self.Close()


# uiminigamefishevent.py:343 FishEventGamePage.OnTop (WJ_ENABLE_TRADABLE_ICON)
func OnTop():
	if not self.wndInterface:
		return

	self.wndInterface.SetOnTopWindow(player.ON_TOP_WND_FISH_EVENT)
	self.wndInterface.RefreshMarkInventoryBag()


# uiminigamefishevent.py:350 FishEventGamePage.OverInItem
func OverInItem(_slotIndex, p_type):
	if self.tooltipItem and self.fishBoxSlotPos[p_type] != -1:
		self.tooltipItem.SetInventoryItem(self.fishBoxSlotPos[p_type])


# uiminigamefishevent.py:354 FishEventGamePage.OverOutItem
func OverOutItem():
	if self.tooltipItem:
		self.tooltipItem.HideToolTip()


# uiminigamefishevent.py:358 FishEventGamePage.__UnselectItemSlot
func __UnselectItemSlot(_slotIndex, p_type):
	if mouseModule.mouseController != null and mouseModule.mouseController.isAttached():
		return

	if self.questionDialog:
		if self.questionDialog.IsShow():
			return

	self.ClearFishBoxSlot(p_type)


# uiminigamefishevent.py:368 FishEventGamePage.__UnselectEmptyGameSlot
func __UnselectEmptyGameSlot(_slotIndex):
	if mouseModule.mouseController == null or not mouseModule.mouseController.isAttached():
		return

	self.DropQuestionDialog()


# uiminigamefishevent.py:374 FishEventGamePage.__UnselectItemGameSlotEvent
func __UnselectItemGameSlotEvent(_slotIndex):
	if mouseModule.mouseController == null or not mouseModule.mouseController.isAttached():
		return

	self.DropQuestionDialog()


# uiminigamefishevent.py:380 FishEventGamePage.__AddFishEventSlot
func __AddFishEventSlot(p_type, pos):
	if self.fishBoxSlotPos[p_type] != -1:
		return

	self.fishBoxSlotPos[p_type] = pos
	self.fishBoxSlot[p_type].SetItemSlot(0, player.GetItemIndex(player.INVENTORY, pos), player.GetItemCount(player.INVENTORY, pos))
	self.fishBoxSlot[p_type].ActivateSlot(0)
	self.fishBoxSlot[p_type].RefreshSlot()


# uiminigamefishevent.py:389 FishEventGamePage.__SelectEmptySlot
func __SelectEmptySlot(_slotIndex, p_type):
	if mouseModule.mouseController == null or not mouseModule.mouseController.isAttached():
		return

	var attachedSlotType = mouseModule.mouseController.GetAttachedType()
	var attachedSlotPos = mouseModule.mouseController.GetRealAttachedSlotNumber()
	var attachedItemIndex = mouseModule.mouseController.GetAttachedItemIndex()

	if player.SLOT_TYPE_INVENTORY != attachedSlotType:
		return

	mouseModule.mouseController.DeattachObject()
	if attachedSlotPos >= player.INVENTORY_PAGE_SIZE * player.INVENTORY_PAGE_COUNT:
		return

	if NORMAL_TYPE == p_type:
		if ITEM_FISH_EVENT_BOX != attachedItemIndex:
			return
	elif SPECIAL_TYPE == p_type:
		if ITEM_FISH_EVENT_BOX_SPECIAL != attachedItemIndex:
			return
	else:
		return

	self.fishBoxSlotPos[p_type] = attachedSlotPos
	self.fishBoxSlot[p_type].SetItemSlot(0, attachedItemIndex, player.GetItemCount(player.INVENTORY, attachedSlotPos))
	self.fishBoxSlot[p_type].ActivateSlot(0)
	self.fishBoxSlot[p_type].RefreshSlot()


# uiminigamefishevent.py:418 FishEventGamePage.__SelectEmptyGameSlot
func __SelectEmptyGameSlot(slotIndex):
	if mouseModule.mouseController == null or not mouseModule.mouseController.isAttached():
		return

	if self.currentShape == 0:
		return

	var attachedSlotType = mouseModule.mouseController.GetAttachedType()
	if player.SLOT_TYPE_FISH_EVENT != attachedSlotType:
		return

	if self.questionDialog:
		self.questionDialog.Close()
		self.questionDialog = null

	if uiCommon != null:
		self.questionDialog = uiCommon.QuestionDialog.new()
		self.questionDialog.SetAcceptEvent(Callable(self, "__AddAccept").bind(slotIndex))
		self.questionDialog.SetCancelEvent(Callable(self, "__QuestionCancel"))
		self.questionDialog.SetText(localeInfo.Get("MINIGAME_FISH_EVENT_ADD_ACCEPT"))
		self.questionDialog.Open()
	mouseModule.mouseController.SetAttachedIconRender(false)

	app.ShowCursor()

	if self.gridSlot:
		self.gridSlot.SetPickedAreaRender(false)


# uiminigamefishevent.py:446 FishEventGamePage.__AddAccept
func __AddAccept(slotIndex):
	self.__QuestionCancel()
	net.SendAddFishBox(slotIndex)
	self.currentShape = 0
	self.DeattachObject()


# uiminigamefishevent.py:452 FishEventGamePage.MiniGameFishAdd
func MiniGameFishAdd(pos, shape):
	var shapeImage = self.fishPieceDict[shape][0]

	var positionInfo = {
		app.FISH_EVENT_SHAPE_1: [0, 6, 12],
		app.FISH_EVENT_SHAPE_2: [0],
		app.FISH_EVENT_SHAPE_3: [0, 6, 7],
		app.FISH_EVENT_SHAPE_4: [0, 1, 7],
		app.FISH_EVENT_SHAPE_5: [0, 1, 6, 7],
		app.FISH_EVENT_SHAPE_6: [0, 1, 7, 8],
		app.FISH_EVENT_SHAPE_7: [0, 1, 2, 6, 7, 8],
	}

	if positionInfo.has(shape):
		self.gridSlot.SetCoverButton(pos, shapeImage, shapeImage, shapeImage, shapeImage, false, false)
		self.gridSlot.SetAlwaysRenderCoverButton(pos)
		var offsets = positionInfo[shape]
		for i in range(offsets.size()):
			self.gridSlot.SetSlot(pos + offsets[i], 1, 1, 1, 0)

		self.gridSlot.RefreshSlot()


# uiminigamefishevent.py:473 FishEventGamePage.MiniGameFishReward
func MiniGameFishReward(vnum):
	self.rewardVnum = vnum
	self.__ClearCompletionEffect()

	for scoreEffect in self.scoreEffects:
		if scoreEffect:
			scoreEffect.Show()

	if self.scoreTextEffect:
		self.scoreTextEffect.Show()


# uiminigamefishevent.py:484 FishEventGamePage.ClearFishBoxSlot
func ClearFishBoxSlot(p_type = FISH_EVENT_TYPE_MAX):
	if app.WJ_ENABLE_TRADABLE_ICON:
		if not self.wndInventory:
			return

	if FISH_EVENT_TYPE_MAX == p_type:
		for index in range(1, FISH_EVENT_TYPE_MAX):
			if index >= self.fishBoxSlot.size() or not self.fishBoxSlot[index]:
				continue

			if self.fishBoxSlotPos[index] == -1:
				continue

			var invenSlotPos = self.fishBoxSlotPos[index]
			if app.WJ_ENABLE_TRADABLE_ICON:
				if invenSlotPos >= player.INVENTORY_PAGE_SIZE:
					invenSlotPos -= (self.wndInventory.GetInventoryPageIndex() * player.INVENTORY_PAGE_SIZE)

			self.fishBoxSlot[index].SetItemSlot(0, 0)
			self.fishBoxSlot[index].DeactivateSlot(0)
			self.fishBoxSlot[index].RefreshSlot()
			self.fishBoxSlotPos[index] = -1

			if app.WJ_ENABLE_TRADABLE_ICON:
				if self.wndInventory.wndItem:
					self.wndInventory.wndItem.SetCanMouseEventSlot(invenSlotPos)
	else:
		if p_type >= self.fishBoxSlot.size() or not self.fishBoxSlot[p_type]:
			return

		if self.fishBoxSlotPos[p_type] == -1:
			return

		var invenSlotPos = self.fishBoxSlotPos[p_type]
		if app.WJ_ENABLE_TRADABLE_ICON:
			if invenSlotPos >= player.INVENTORY_PAGE_SIZE:
				invenSlotPos -= (self.wndInventory.GetInventoryPageIndex() * player.INVENTORY_PAGE_SIZE)

		self.fishBoxSlot[p_type].SetItemSlot(0, 0)
		self.fishBoxSlot[p_type].DeactivateSlot(0)
		self.fishBoxSlot[p_type].RefreshSlot()
		self.fishBoxSlotPos[p_type] = -1

		if app.WJ_ENABLE_TRADABLE_ICON:
			if self.wndInventory.wndItem:
				self.wndInventory.wndItem.SetCanMouseEventSlot(invenSlotPos)


# uiminigamefishevent.py:534 FishEventGamePage.OnUpdate (WJ_ENABLE_TRADABLE_ICON)
func OnUpdate():
	if self.isLoaded == 0:
		return

	if not self.wndInventory:
		return

	for p_type in range(1, FISH_EVENT_TYPE_MAX):
		if self.fishBoxSlotPos[p_type] == -1:
			continue

		var invenPage = self.wndInventory.GetInventoryPageIndex()
		var minRange = invenPage * player.INVENTORY_PAGE_SIZE
		var maxRange = (invenPage + 1) * player.INVENTORY_PAGE_SIZE
		var invenSlotPos = self.fishBoxSlotPos[p_type]

		if minRange <= invenSlotPos and invenSlotPos < maxRange:
			invenSlotPos = invenSlotPos - minRange
			if self.wndInventory.wndItem:
				self.wndInventory.wndItem.SetCantMouseEventSlot(invenSlotPos)


# uiminigamefishevent.py:556 FishEventGamePage.SelectItemSlot
func SelectItemSlot(_slotIndex, p_type):
	if self.currentShape != 0:
		return

	if mouseModule.mouseController != null:
		mouseModule.mouseController.DeattachObject()

	if self.questionDialog:
		self.questionDialog.Close()
		self.questionDialog = null

	if uiCommon != null:
		self.questionDialog = uiCommon.QuestionDialog.new()
		self.questionDialog.SetAcceptEvent(Callable(self, "__UseAccept").bind(p_type))
		self.questionDialog.SetCancelEvent(Callable(self, "__UseAcceptCancel"))
		self.questionDialog.SetText(localeInfo.Get("MINIGAME_FISH_EVENT_USE_ACCEPT"))
		self.questionDialog.Open()


# uiminigamefishevent.py:573 FishEventGamePage.__UseAccept
func __UseAccept(p_type):
	self.__QuestionCancel()
	if self.fishBoxSlotPos[p_type] != -1:
		net.SendUseFishBox(player.INVENTORY, self.fishBoxSlotPos[p_type])


# uiminigamefishevent.py:578 FishEventGamePage.__UseAcceptCancel
func __UseAcceptCancel():
	if self.questionDialog:
		self.questionDialog.Close()
		self.questionDialog = null


# uiminigamefishevent.py:583 FishEventGamePage.__QuestionCancel
func __QuestionCancel():
	if self.questionDialog:
		self.questionDialog.Close()
		self.questionDialog = null

	if self.gridSlot:
		self.gridSlot.SetPickedAreaRender(true)

	if mouseModule.mouseController != null:
		mouseModule.mouseController.SetAttachedIconRender(true)
	app.HideCursor()


# uiminigamefishevent.py:594 FishEventGamePage.DropQuestionDialog
func DropQuestionDialog():
	if self.questionDialog:
		self.questionDialog.Close()
		self.questionDialog = null

	self.questionDialog = uiCommon.QuestionDialog.new()
	self.questionDialog.SetAcceptEvent(Callable(self, "__DropAccept"))
	self.questionDialog.SetCancelEvent(Callable(self, "__QuestionCancel"))
	self.questionDialog.SetText(localeInfo.Get("MINIGAME_FISH_EVENT_DROP_ACCEPT"))
	self.questionDialog.Open()
	self.questionDialog.SetTop()

	if mouseModule.mouseController != null:
		mouseModule.mouseController.SetAttachedIconRender(false)
	app.ShowCursor()

	if self.gridSlot:
		self.gridSlot.SetPickedAreaRender(false)


# uiminigamefishevent.py:612 FishEventGamePage.__DropAccept
func __DropAccept():
	self.__QuestionCancel()
	self.currentShape = 0
	app.ShowCursor()
	wndMgr.SetDisableDeattach(false)
	self.DeattachObject()


# uiminigamefishevent.py:619 FishEventGamePage.MiniGameFishCount
func MiniGameFishCount(p_useCount):
	self.useCount = p_useCount
	if self.useCountText:
		self.useCountText.SetText(str(self.useCount))


# uiminigamefishevent.py:624 FishEventGamePage.MiniGameFishUse
func MiniGameFishUse(shape, p_useCount):
	self.currentShape = shape

	for index in range(1, FISH_EVENT_TYPE_MAX):
		var item_count = player.GetItemCount(player.INVENTORY, self.fishBoxSlotPos[index])
		var item_vnum = player.GetItemIndex(player.INVENTORY, self.fishBoxSlotPos[index])

		if item_count == 0:
			self.ClearFishBoxSlot(index)
		else:
			self.fishBoxSlot[index].SetItemSlot(0, item_vnum, item_count)
			self.fishBoxSlot[index].RefreshSlot()

	app.HideCursor()

	var adjust = self.fishPieceDict[shape][1]
	var adjust_x = adjust[0]
	var adjust_y = adjust[1]
	var sz = self.fishPieceDict[shape][2]
	var width = sz[0]
	var height = sz[1]

	if mouseModule.mouseController != null:
		if shape == app.FISH_EVENT_SHAPE_1:
			mouseModule.mouseController.AttachFishPiece(self, 3000, grpImage.Generate(self.fishPieceDict[shape][0]), adjust_x, adjust_y, width, height)
		elif shape == app.FISH_EVENT_SHAPE_2:
			mouseModule.mouseController.AttachFishPiece(self, 71084, grpImage.Generate(self.fishPieceDict[shape][0]), adjust_x, adjust_y, width, height)
		else:
			mouseModule.mouseController.AttachFishPiece(self, shape, grpImage.Generate(self.fishPieceDict[shape][0]), adjust_x, adjust_y, width, height)

	for p_type in range(1, FISH_EVENT_TYPE_MAX):
		self.fishBoxSlot[p_type].DeactivateSlot(0)

	wndMgr.SetDisableDeattach(true)

	self.useCount = p_useCount
	if self.useCountText:
		self.useCountText.SetText(str(self.useCount))


# uiminigamefishevent.py:659 FishEventGamePage.DeattachObject
func DeattachObject():
	if mouseModule.mouseController != null:
		mouseModule.mouseController.DeattachObjectPostProcess()

	for p_type in range(1, FISH_EVENT_TYPE_MAX):
		var item_count = player.GetItemCount(player.INVENTORY, self.fishBoxSlotPos[p_type])
		if item_count:
			self.fishBoxSlot[p_type].ActivateSlot(0)
		else:
			self.fishBoxSlot[p_type].DeactivateSlot(0)


# uiminigamefishevent.py:669 FishEventGamePage.__ScoreEffectEndFrameEvent
func __ScoreEffectEndFrameEvent(p_type):
	if self.scoreEffects[p_type]:
		self.scoreEffects[p_type].Hide()


# uiminigamefishevent.py:673 FishEventGamePage.__ScoreTextEffectEndFrameEvent
func __ScoreTextEffectEndFrameEvent():
	if self.scoreTextEffect:
		self.scoreTextEffect.Hide()

	self.useCount = 0
	if self.useCountText:
		self.useCountText.SetText(str(self.useCount))

	for slotPos in range(self.gridSlot.GetSlotCount()):
		self.gridSlot.DeleteCoverButton(slotPos)
		self.gridSlot.ClearSlot(slotPos)
	self.gridSlot.RefreshSlot()

	if not self.popupReward:
		self.popupReward = uiCommon.PopupDialog.new()

	item.SelectItem(self.rewardVnum)
	if self.popupReward:
		self.popupReward.SetText(str(localeInfo.Get("MINIGAME_FISH_EVENT_REWARD_MSG")) % item.GetItemName())
		self.popupReward.Open()

	self.rewardVnum = 0


# uiminigamefishevent.py:694 FishEventGamePage.__ClearCompletionEffect
func __ClearCompletionEffect():
	if self.scoreTextEffect:
		self.scoreTextEffect.Hide()
		self.scoreTextEffect.ResetFrame()
		self.scoreTextEffect.SetDelay(6)

	for scoreEffect in self.scoreEffects:
		if scoreEffect:
			scoreEffect.Hide()
			scoreEffect.ResetFrame()
			scoreEffect.SetDelay(6)
