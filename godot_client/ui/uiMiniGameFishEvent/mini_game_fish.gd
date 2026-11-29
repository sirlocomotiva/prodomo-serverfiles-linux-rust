# Port of `client/root/uiminigamefishevent.py` class `MiniGameFish` (line 706).
extends "res://ui/ui/window.gd"

const FishEventGameWaitingPage = preload("res://ui/uiMiniGameFishEvent/fish_event_game_waiting_page.gd")
const FishEventGamePage = preload("res://ui/uiMiniGameFishEvent/fish_event_game_page.gd")


const ITEM_FISH_EVENT_BOX = 25106
const ITEM_FISH_EVENT_BOX_SPECIAL = 25107

var isLoaded: int = 0
var wndWaitingPage = null
var wndGamePage = null


# uiminigamefishevent.py:710 MiniGameFish.__init__
func _init():
	super._init()
	self.SetWindowName("MiniGameFishWindow")
	self.wndWaitingPage = FishEventGameWaitingPage.new(self)
	self.wndGamePage = FishEventGamePage.new(self)


# uiminigamefishevent.py:716 MiniGameFish.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiminigamefishevent.py:719 MiniGameFish.Destroy
func Destroy():
	self.isLoaded = 0

	if self.wndWaitingPage:
		self.wndWaitingPage.Destroy()
		self.wndWaitingPage = null

	if self.wndGamePage:
		self.wndGamePage.Destroy()
		self.wndGamePage = null


# uiminigamefishevent.py:730 MiniGameFish.Open
func Open():
	if self.wndGamePage:
		if self.wndGamePage.IsShow():
			return

	if self.wndWaitingPage:
		self.wndWaitingPage.Show()


# uiminigamefishevent.py:738 MiniGameFish.Close
func Close():
	if self.wndWaitingPage:
		if self.wndWaitingPage.IsShow():
			self.wndWaitingPage.Close()

	if self.wndGamePage:
		if self.wndGamePage.IsShow():
			self.wndGamePage.Close()


# uiminigamefishevent.py:747 MiniGameFish.MiniGameFishUse
func MiniGameFishUse(shape, useCount):
	if self.wndGamePage:
		self.wndGamePage.MiniGameFishUse(shape, useCount)


# uiminigamefishevent.py:751 MiniGameFish.MiniGameFishAdd
func MiniGameFishAdd(pos, shape):
	if self.wndGamePage:
		self.wndGamePage.MiniGameFishAdd(pos, shape)


# uiminigamefishevent.py:755 MiniGameFish.MiniGameFishReward
func MiniGameFishReward(vnum):
	if self.wndGamePage:
		self.wndGamePage.MiniGameFishReward(vnum)


# uiminigamefishevent.py:759 MiniGameFish.MiniGameFishCount
func MiniGameFishCount(count):
	if self.wndGamePage:
		self.wndGamePage.MiniGameFishCount(count)


# uiminigamefishevent.py:763 MiniGameFish.CantFishEventSlot
func CantFishEventSlot(InvenSlot):
	var ItemVnum = player.GetItemIndex(InvenSlot)
	if ItemVnum in [ITEM_FISH_EVENT_BOX, ITEM_FISH_EVENT_BOX_SPECIAL]:
		return false

	return true


# uiminigamefishevent.py:770 MiniGameFish.SetItemToolTip
func SetItemToolTip(tooltip):
	if self.wndGamePage:
		self.wndGamePage.SetItemToolTip(tooltip)


# uiminigamefishevent.py:774 MiniGameFish.BindInterface
func BindInterface(p_interface):
	if self.wndGamePage:
		self.wndGamePage.BindInterface(p_interface)


# uiminigamefishevent.py:778 MiniGameFish.BindInventory
func BindInventory(inventory):
	if self.wndGamePage:
		self.wndGamePage.BindInventory(inventory)
