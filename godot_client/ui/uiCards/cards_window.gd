# Port of `client/root/uicards.py` class `CardsWindow` (line 143).
extends "res://ui/ui/script_window.gd"

const CARDS_ICONS = {
	1: "d:/ymir work/ui/minigame/rumi/card/card_blue_%d.sub",
	2: "d:/ymir work/ui/minigame/rumi/card/card_red_%d.sub",
	3: "d:/ymir work/ui/minigame/rumi/card/card_yellow_%d.sub",
}

var safemode = 0
var questionDialog = null
var titleBar = null
var handSlot = null
var fieldSlot = null
var deckSlot = null
var score_completion_effect1 = null
var score_completion_effect2 = null
var score_completion_effect3 = null
var score_completion_text_effect = null
var deck_flush_effect = null
var cards_count = null
var total_points = null
var field_points = null
var exitButton = null


# uicards.py:148 CardsWindow.__init__
func _init():
	super._init()
	self.safemode = 0
	self.questionDialog = null


# uicards.py:153 CardsWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uicards.py:156 CardsWindow.LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/minigamerumigamepage.py")

	self.titleBar = self.GetChild("titlebar")
	self.handSlot = self.GetChild("HandCardSlot")
	self.fieldSlot = self.GetChild("FieldCardSlot")
	self.deckSlot = self.GetChild("DeckCardSlot")
	self.score_completion_effect1 = self.GetChild("score_completion_effect1")
	self.score_completion_effect2 = self.GetChild("score_completion_effect2")
	self.score_completion_effect3 = self.GetChild("score_completion_effect3")
	self.score_completion_text_effect = self.GetChild("score_completion_text_effect")
	self.deck_flush_effect = self.GetChild("deck_flush_effect")
	self.cards_count = self.GetChild("card_cnt_text")
	self.total_points = self.GetChild("total_score")
	self.field_points = self.GetChild("score_number_text")
	self.exitButton = self.GetChild("game_exit_button")

	self.titleBar.SetCloseEvent(Callable(self, "__OnCloseButtonClick"))
	self.handSlot.SAFE_SetButtonEvent("LEFT", "EXIST", Callable(self, "SetSelectItemSlotEvent"))
	self.handSlot.SAFE_SetButtonEvent("RIGHT", "EXIST", Callable(self, "SetUnselectItemSlotEvent"))
	self.fieldSlot.SAFE_SetButtonEvent("LEFT", "EXIST", Callable(self, "SetSelectItemSlotEvent2"))
	self.score_completion_effect1.SetOnEndFrame(Callable(self, "__OnEndFrame"))
	self.deckSlot.SAFE_SetButtonEvent("LEFT", "ALWAYS", Callable(self, "SetPickCardFromDeck"))
	self.exitButton.SetEvent(Callable(self, "__EndGame"))
	self.HideEffects()


# uicards.py:194 CardsWindow.SetPickCardFromDeck
func SetPickCardFromDeck(_slotIndex):
	if int(self.cards_count.GetText()) < 1:
		return
	net.SendChatPacket("/cards p")


# uicards.py:198 CardsWindow.SetSelectItemSlotEvent
func SetSelectItemSlotEvent(slotIndex):
	net.SendChatPacket("/cards a " + str(slotIndex))


# uicards.py:200 CardsWindow.SetSelectItemSlotEvent2
func SetSelectItemSlotEvent2(slotIndex):
	net.SendChatPacket("/cards r " + str(slotIndex))


# uicards.py:202 CardsWindow.SetUnselectItemSlotEvent
func SetUnselectItemSlotEvent(slotIndex):
	if UiUtil.eq(self.safemode, 1):
		var qd = uiCommon.QuestionDialog.new()
		qd.SetText(localeInfo.Get("MINI_GAME_RUMI_DISCARD_QUESTION"))
		qd.SetAcceptEvent(Callable(self, "DestroyCard").bind(slotIndex))
		qd.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
		qd.Open()
		self.questionDialog = qd
	else:
		self.DestroyCard(slotIndex)


# uicards.py:213 CardsWindow.__EndGame
func __EndGame():
	var qd = uiCommon.QuestionDialog2.new()
	qd.SetText1(localeInfo.Get("MINI_GAME_RUMI_EXIT_QUESTION"))
	qd.SetText2(localeInfo.Get("MINI_GAME_RUMI_EXIT_QUESTION2"))
	qd.SetAcceptEvent(Callable(self, "OnEndGame"))
	qd.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
	qd.Open()
	self.questionDialog = qd


# uicards.py:222 CardsWindow.OnEndGame
func OnEndGame():
	net.SendChatPacket("/cards e")
	self.OnCloseQuestionDialog()
	self.Close()


# uicards.py:226 CardsWindow.DestroyCard
func DestroyCard(index):
	net.SendChatPacket("/cards d " + str(index))
	self.OnCloseQuestionDialog()


# uicards.py:230 CardsWindow.OnCloseQuestionDialog
func OnCloseQuestionDialog():
	if self.questionDialog:
		self.questionDialog.Close()

	self.questionDialog = null


# uicards.py:236 CardsWindow.__OnEndFrame
func __OnEndFrame():
	self.HideEffects()


# uicards.py:239 CardsWindow.UpdateCardsInfo
func UpdateCardsInfo(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, hand_4, hand_4_v, hand_5, hand_5_v, cards_left, points):
	if hand_1 == 0:
		self.handSlot.ClearSlot(0)
	else:
		self.handSlot.SetCardSlot(0, 10, CARDS_ICONS[hand_1] % int(hand_1_v))
	if hand_2 == 0:
		self.handSlot.ClearSlot(1)
	else:
		self.handSlot.SetCardSlot(1, 10, CARDS_ICONS[hand_2] % int(hand_2_v))
	if hand_3 == 0:
		self.handSlot.ClearSlot(2)
	else:
		self.handSlot.SetCardSlot(2, 10, CARDS_ICONS[hand_3] % int(hand_3_v))
	if hand_4 == 0:
		self.handSlot.ClearSlot(3)
	else:
		self.handSlot.SetCardSlot(3, 10, CARDS_ICONS[hand_4] % int(hand_4_v))
	if hand_5 == 0:
		self.handSlot.ClearSlot(4)
	else:
		self.handSlot.SetCardSlot(4, 10, CARDS_ICONS[hand_5] % int(hand_5_v))
	self.cards_count.SetText(str(cards_left))
	self.total_points.SetText(str(points))
	self.UpdateDeckSlot()


# uicards.py:264 CardsWindow.UpdateCardsFieldInfo
func UpdateCardsFieldInfo(slot1, slot1_v, slot2, slot2_v, slot3, slot3_v, points):
	if slot1 == 0:
		self.fieldSlot.ClearSlot(0)
	else:
		self.fieldSlot.SetCardSlot(0, 10, CARDS_ICONS[slot1] % int(slot1_v))
	if slot2 == 0:
		self.fieldSlot.ClearSlot(1)
	else:
		self.fieldSlot.SetCardSlot(1, 10, CARDS_ICONS[slot2] % int(slot2_v))
	if slot3 == 0:
		self.fieldSlot.ClearSlot(2)
	else:
		self.fieldSlot.SetCardSlot(2, 10, CARDS_ICONS[slot3] % int(slot3_v))
	self.field_points.SetText(str(points))


# uicards.py:279 CardsWindow.UpdateDeckSlot
func UpdateDeckSlot():
	var cnt = int(self.cards_count.GetText())
	if cnt > 16:
		self.deckSlot.SetCardSlot(2, 10, "d:/ymir work/ui/minigame/rumi/deck/deck3.sub")
		self.deckSlot.SetCardSlot(1, 10, "d:/ymir work/ui/minigame/rumi/deck/deck2.sub")
	elif cnt <= 16 and cnt > 8:
		self.deckSlot.ClearSlot(2)
		self.deckSlot.SetCardSlot(1, 10, "d:/ymir work/ui/minigame/rumi/deck/deck2.sub")
	elif cnt <= 8 and cnt > 0:
		self.deckSlot.ClearSlot(2)
		self.deckSlot.ClearSlot(1)
		self.deckSlot.SetCardSlot(0, 10, "d:/ymir work/ui/minigame/rumi/deck/deck1.sub")
	else:
		self.deckSlot.ClearSlot(0)
		self.deckSlot.ClearSlot(1)
		self.deckSlot.ClearSlot(2)


# uicards.py:296 CardsWindow.CardsPutReward
func CardsPutReward(_slot1, _slot1_v, _slot2, _slot2_v, _slot3, _slot3_v, _points):
	self.score_completion_effect1.ResetFrame()
	self.score_completion_effect1.Show()
	self.score_completion_effect2.ResetFrame()
	self.score_completion_effect2.Show()
	self.score_completion_effect3.ResetFrame()
	self.score_completion_effect3.Show()
	self.score_completion_text_effect.ResetFrame()
	self.score_completion_text_effect.Show()


# uicards.py:306 CardsWindow.HideEffects
func HideEffects():
	self.score_completion_effect1.Hide()
	self.score_completion_effect2.Hide()
	self.score_completion_effect3.Hide()
	self.score_completion_text_effect.Hide()
	self.deck_flush_effect.Hide()
	self.field_points.SetText("0")


# uicards.py:314 CardsWindow.Destroy
func Destroy():
	self.ClearDictionary()
	self.titleBar = null
	self.handSlot = null
	self.fieldSlot = null
	self.deckSlot = null
	self.score_completion_effect1 = null
	self.score_completion_effect2 = null
	self.score_completion_effect3 = null
	self.score_completion_text_effect = null
	self.deck_flush_effect = null
	self.cards_count = null
	self.total_points = null
	self.field_points = null
	self.safemode = null
	self.questionDialog = null


# uicards.py:331 CardsWindow.Open
func Open(p_safemode):
	self.safemode = p_safemode
	self.Show()


# uicards.py:335 CardsWindow.Close
func Close():
	self.Hide()


# uicards.py:338 CardsWindow.__OnCloseButtonClick
func __OnCloseButtonClick():
	self.Close()


# uicards.py:341 CardsWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
