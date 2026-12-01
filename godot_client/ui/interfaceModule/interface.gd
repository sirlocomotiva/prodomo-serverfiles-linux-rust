# Port of `client/root/interfacemodule.py` class `Interface` (godot_client/PORTING.md).
extends RefCounted

static var _pendingLink = ""
static func _len(x) -> int:
	if x is Array:
		return (x as Array).size()
	if x is Dictionary:
		return (x as Dictionary).size()
	if x is String:
		return (x as String).length()
	return 0

static func _filter(fn: Callable, arr: Array) -> Array:
	var res := []
	for item_ in arr:
		if fn.call(item_):
			res.append(item_)
	return res


static func _map(fn: Callable, arr: Array) -> Array:
	var res := []
	for item_ in arr:
		res.append(fn.call(item_))
	return res

var CHARACTER_STATUS_TAB = 1
var CHARACTER_SKILL_TAB = 2
var DRAGON_SOUL_IS_QUALIFIED
var OpenLinkQuestionDialog
var bigBoard
var dlgExchange
var dlgPassword
var dlgPointReset
var dlgRefineElement
var dlgRefineElementChange
var dlgRefineNew
var dlgRestart
var dlgShop
var dlgSystem
var dlgWhisperWithoutTarget
var equipmentDialogDict
var guildScoreBoardDict
var hyperlinkItemTooltip
var inputDialog
var listGMName
var mallPageDlg
var miniGameList
var onTopWindow
var privateShopAdvertisementBoardDict
var privateShopBuilder
var privateShopTitleBoardDict
var questButtonList
var tipBoard
var tooltipItem
var tooltipSkill
var uiAllianceTargetBoard
var whisperButtonList
var whisperDialogDict
var windowOpenPosition
var wndAttr67Add
var wndAura
var wndBattlePass
var wndBiologistWindow
var wndCards
var wndCardsIcon
var wndCardsInfo
var wndCasketPreview
var wndChangeLook
var wndCharacter
var wndChat
var wndChatLog
var wndCube
var wndCubeRenewal
var wndCubeResult
var wndCustomInventory
var wndDailyGift
var wndDragonSoul
var wndDragonSoulChangeAttr
var wndDragonSoulRefine
var wndDungeonManager
var wndDungeonTrack
var wndEnergyBar
var wndEventOverview
var wndExpandedMoneyTaskBar
var wndExpandedTaskBar
var wndGame
var wndGameButton
var wndGayaG
var wndGayaM
var wndGiftBox
var wndGuild
var wndGuildBuilding
var wndHelp
var wndInventory
var wndItemSelect
var wndMall
var wndMeleyRanking
var wndMessenger
var wndMiniGame
var wndMiniMap
var wndParty
var wndPopupDialog
var wndPremiumPlayers
var wndPremiumPlayersRanking
var wndPrivateShopPanel
var wndPrivateShopSearch
var wndQuestWindow
var wndQuestWindowNewKey
var wndReward
var wndSafebox
var wndSashAbsorption
var wndSashCombine
var wndShamanWindow
var wndShopOffline
var wndSkillSelect
var wndSwitchbot
var wndTaskBar
var wndUICurtain
var wndWeb
var wndWorldBossInfo
var wndeveniment

# interfacemodule.py:80 Interface.__init__
func _init(game):
	systemSetting.SetInterfaceHandler(self)
	if app.__DUNGEON_INFO__:
		self.wndDungeonTrack = null
		self.wndDungeonManager = null
	if app.ENABLE_REWARD_SYSTEM:
		self.wndReward = null
	self.wndGame = game
	self.windowOpenPosition = 0
	if app.WJ_ENABLE_TRADABLE_ICON:
		self.onTopWindow = player.ON_TOP_WND_NONE
	self.dlgWhisperWithoutTarget = null
	self.inputDialog = null
	self.tipBoard = null
	self.bigBoard = null
	if app.ENABLE_ATTR_6TH_7TH:
		self.wndAttr67Add = null
	self.mallPageDlg = null
	if app.ENABLE_CUBE_RENEWAL_WORLDARD:
		self.wndCubeRenewal = null
	self.wndWeb = null
	self.wndTaskBar = null
	self.wndCharacter = null
	self.wndInventory = null
	self.wndExpandedTaskBar = null
	self.wndDragonSoul = null
	self.wndDragonSoulRefine = null
	if app.ENABLE_SHIP_DEFENSE:
		self.uiAllianceTargetBoard = null
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		self.wndDragonSoulChangeAttr = null
	self.wndChat = null
	self.wndMessenger = null
	self.wndMiniMap = null
	self.wndGuild = null
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		self.wndPrivateShopPanel		= null
		self.wndPrivateShopSearch		= null
		self.privateShopTitleBoardDict = {}
	self.wndShopOffline = null
	self.wndGuildBuilding = null
	if app.ENABLE_EVENT_MANAGER:
		self.wndEventOverview = null
	if app.ENABLE_SWITCHBOT:
		self.wndSwitchbot = null
	self.wndCasketPreview = null
	if app.ENABLE_SHAMAN_SYSTEM:
		self.wndShamanWindow = null
	if app.LINK_IN_CHAT:
		self.OpenLinkQuestionDialog = null
	if app.ENABLE_CUSTOM_INVENTORY:
		self.wndCustomInventory = null
	self.wndGiftBox = null
	self.listGMName = {}
	self.wndQuestWindow = {}
	self.wndQuestWindowNewKey = 0
	self.privateShopAdvertisementBoardDict = {}
	self.guildScoreBoardDict = {}
	self.equipmentDialogDict = {}
	if app.ENABLE_MINI_GAME:
		self.wndMiniGame = null
		self.miniGameList = []
	if constInfo.ENABLE_EXPANDED_MONEY_TASKBAR:
		self.wndExpandedMoneyTaskBar = null
	if app.ENABLE_DAILY_GIFT_SYSTEM:
		self.wndDailyGift = null
	if app.ENABLE_BIOLOGIST_RENEWAL_SYSTEM:
		self.wndBiologistWindow = null
	event.SetInterfaceWindow(self)


# interfacemodule.py:155 Interface.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	systemSetting.DestroyInterfaceHandler()
	event.SetInterfaceWindow(null)


# interfacemodule.py:162 Interface.AuraWindowOpen
func AuraWindowOpen(type):
	if self.wndAura.IsShow():
		return
	if self.inputDialog or self.privateShopBuilder.IsShow():
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("ACCE_NOT_OPEN_PRIVATE_SHOP"))
		return
	if self.dlgRefineNew and self.dlgRefineNew.IsShow():
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("ACCE_NOT_OPEN_REFINE"))
		return
	self.wndAura.Open(type)
	if not self.wndInventory.IsShow():
		self.wndInventory.Show()


# interfacemodule.py:174 Interface.AuraWindowClose
func AuraWindowClose():
	if not self.wndAura.IsShow():
		return
	self.wndAura.CloseWindow()


# interfacemodule.py:178 Interface.__MakeUICurtain
func __MakeUICurtain():
	var wndUICurtain = ui.Bar.new("TOP_MOST")
	if wndUICurtain != null:
		wndUICurtain.SetSize(wndMgr.GetScreenWidth(), wndMgr.GetScreenHeight())
	if wndUICurtain != null:
		wndUICurtain.SetColor(0x77000000)
	if wndUICurtain != null:
		wndUICurtain.Hide()
	self.wndUICurtain = wndUICurtain


# interfacemodule.py:185 Interface.__MakeMessengerWindow
func __MakeMessengerWindow():
	self.wndMessenger = uiMessenger.MessengerWindow.new()
	if self.wndMessenger != null:
		self.wndMessenger.SetWhisperButtonEvent(func(n,i=weakref(self)): return i.OpenWhisperDialog(n))
	if self.wndMessenger != null:
		self.wndMessenger.SetGuildButtonEvent(self.ToggleGuildWindow)


# interfacemodule.py:192 Interface.__MakeGuildWindow
func __MakeGuildWindow():
	self.wndGuild = uiGuild.GuildWindow.new()


# interfacemodule.py:195 Interface.__MakeChatWindow
func __MakeChatWindow():
	var wndChat = uiChat.ChatWindow.new()
	if wndChat != null:
		wndChat.SetSize(wndChat.CHAT_WINDOW_WIDTH, 0)
	if wndChat != null:
		wndChat.SetPosition(wndMgr.GetScreenWidth()/2 - wndChat.CHAT_WINDOW_WIDTH/2, wndMgr.GetScreenHeight() - wndChat.EDIT_LINE_HEIGHT - 37)
	if wndChat != null:
		wndChat.SetHeight(200)
	if wndChat != null:
		wndChat.Refresh()
	if wndChat != null:
		wndChat.Show()
	self.wndChat = wndChat
	if self.wndChat != null:
		self.wndChat.BindInterface(self)
	if self.wndChat != null:
		self.wndChat.SetSendWhisperEvent(self.OpenWhisperDialogWithoutTarget)
	if self.wndChat != null:
		self.wndChat.SetOpenChatLogEvent(self.ToggleChatLogWindow)


# interfacemodule.py:210 Interface.__OnClickGiftButton
func __OnClickGiftButton():
	if self.wndGameButton:
		if not self.wndGiftBox.IsShow():
			self.wndGiftBox.Open()
		else:
			self.wndGiftBox.Close()


# interfacemodule.py:217 Interface.ClearGift
func ClearGift():
	if self.wndGameButton:
		self.wndGameButton.HideGiftButton()
	if self.wndGiftBox:
		self.wndGiftBox.Clear()
		self.wndGiftBox.Refresh()


# interfacemodule.py:224 Interface.OpenGift
func OpenGift():
	if self.wndGameButton:
		self.wndGameButton.ShowGiftButton()


# interfacemodule.py:228 Interface.ShowGift
func ShowGift():
	return


# interfacemodule.py:231 Interface.HideGift
func HideGift():
	return


# interfacemodule.py:234 Interface.__MakeTaskBar
func __MakeTaskBar():
	var wndEnergyBar
	var wndTaskBar = uiTaskBar.TaskBar.new()
	if wndTaskBar != null:
		wndTaskBar.LoadWindow()
	self.wndTaskBar = wndTaskBar
	if self.wndTaskBar != null:
		self.wndTaskBar.SetToggleButtonEvent(uiTaskBar.TaskBar.BUTTON_CHARACTER, self.ToggleCharacterWindowStatusPage)
	if self.wndTaskBar != null:
		self.wndTaskBar.SetToggleButtonEvent(uiTaskBar.TaskBar.BUTTON_INVENTORY, self.ToggleInventoryWindow)
	if self.wndTaskBar != null:
		self.wndTaskBar.SetToggleButtonEvent(uiTaskBar.TaskBar.BUTTON_MESSENGER, self.ToggleMessenger)
	if self.wndTaskBar != null:
		self.wndTaskBar.SetToggleButtonEvent(uiTaskBar.TaskBar.BUTTON_SYSTEM, self.ToggleSystemDialog)
	if uiTaskBar.TaskBar.IS_EXPANDED:
		if self.wndTaskBar != null:
			self.wndTaskBar.SetToggleButtonEvent(uiTaskBar.TaskBar.BUTTON_EXPAND, self.ToggleExpandedButton)
		self.wndExpandedTaskBar = uiTaskBar.ExpandedTaskBar.new()
		if self.wndExpandedTaskBar != null:
			self.wndExpandedTaskBar.LoadWindow()
	else:
		if self.wndTaskBar != null:
			self.wndTaskBar.SetToggleButtonEvent(uiTaskBar.TaskBar.BUTTON_CHAT, self.ToggleChat)
	var wndGiftBox = uiGift.GiftDialog.new()
	if wndGiftBox != null:
		wndGiftBox.Hide()
	self.wndGiftBox=wndGiftBox
	self.wndEnergyBar = null
	if app.ENABLE_ENERGY_SYSTEM:
		wndEnergyBar = uiTaskBar.EnergyBar.new()
		if wndEnergyBar != null:
			wndEnergyBar.LoadWindow()
		self.wndEnergyBar = wndEnergyBar
	if constInfo.ENABLE_EXPANDED_MONEY_TASKBAR:
		if self.wndTaskBar != null:
			self.wndTaskBar.SetToggleButtonEvent(uiTaskBar.TaskBar.BUTTON_EXPAND_MONEY, self.ToggleExpandedMoneyButton)
		self.wndExpandedMoneyTaskBar = uiTaskBar.ExpandedMoneyTaskBar.new()
		if self.wndExpandedMoneyTaskBar != null:
			self.wndExpandedMoneyTaskBar.LoadWindow()
		if self.wndInventory:
			if self.wndInventory != null:
				self.wndInventory.SetExpandedMoneyBar(self.wndExpandedMoneyTaskBar)


# interfacemodule.py:269 Interface.ActXOnExtend
func ActXOnExtend():
	if not constInfo.ENABLE_EXPANDED_MONEY_TASKBAR:
		return
	if self.wndExpandedMoneyTaskBar:
		if self.wndExpandedMoneyTaskBar.IsShow():
			self.wndExpandedMoneyTaskBar.Close()
		else:
			self.wndExpandedMoneyTaskBar.Show()


# interfacemodule.py:279 Interface.__MakeParty
func __MakeParty():
	var wndParty = uiParty.PartyWindow.new()
	if wndParty != null:
		wndParty.Hide()
	self.wndParty = wndParty


# interfacemodule.py:284 Interface.__MakeGameButtonWindow
func __MakeGameButtonWindow():
	var wndGameButton = uiGameButton.GameButtonWindow.new()
	if wndGameButton != null:
		wndGameButton.SetTop()
	if wndGameButton != null:
		wndGameButton.Show()
	if wndGameButton != null:
		wndGameButton.SetButtonEvent("STATUS", self.__OnClickStatusPlusButton)
	if wndGameButton != null:
		wndGameButton.SetButtonEvent("SKILL", self.__OnClickSkillPlusButton)
	if wndGameButton != null:
		wndGameButton.SetButtonEvent("QUEST", self.__OnClickQuestButton)
	if wndGameButton != null:
		wndGameButton.SetButtonEvent("BUILD", self.__OnClickBuildButton)
	if wndGameButton != null:
		wndGameButton.SetButtonEvent("GIFT", self.__OnClickGiftButton)
	self.wndGameButton = wndGameButton


# interfacemodule.py:296 Interface.ToggleShaman
func ToggleShaman():
	if self.wndShamanWindow.IsShow():
		self.wndShamanWindow.Hide()
	else:
		self.wndShamanWindow.Show()


# interfacemodule.py:301 Interface.UpdateShamanSkills
func UpdateShamanSkills(data):
	if self.wndShamanWindow:
		self.wndShamanWindow.UpdateData(data)


# interfacemodule.py:304 Interface.UpdateShamanPremium
func UpdateShamanPremium(data):
	if self.wndShamanWindow:
		self.wndShamanWindow.SetPremium(int(data))


# interfacemodule.py:307 Interface.HideShaman
func HideShaman():
	if self.wndShamanWindow:
		self.wndShamanWindow.Hide()


# interfacemodule.py:310 Interface.__IsChatOpen
func __IsChatOpen():
	return true


# interfacemodule.py:313 Interface.__MakeWindows
func __MakeWindows():
	var wndDragonSoul
	var wndDragonSoulRefine
	var wndDragonSoulChangeAttr
	var wndAttr67Add
	var wndAura
	var wndCharacter = uiCharacter.CharacterWindow.new()
	var wndInventory = uiInventory.InventoryWindow.new()
	if wndInventory != null:
		wndInventory.BindInterfaceClass(self)
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		wndDragonSoul = uiDragonSoul.DragonSoulWindow.new()
		wndDragonSoulRefine = uiDragonSoul.DragonSoulRefineWindow.new()
	else:
		wndDragonSoul = null
		wndDragonSoulRefine = null
	var wndMiniMap = uiMiniMap.MiniMap.new()
	if app.ENABLE_EVENT_MANAGER:
		if wndMiniMap != null:
			wndMiniMap.BindInterfaceClass(self)
	var wndSafebox = uiSafebox.SafeboxWindow.new()
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		wndDragonSoulChangeAttr = uiDragonSoul.DragonSoulChangeAttrWindow.new()
		self.wndDragonSoulChangeAttr = wndDragonSoulChangeAttr
	if app.ENABLE_DAILY_GIFT_SYSTEM:
		self.wndDailyGift = uidailygift.DailyGiftWindow.new()
	if app.WJ_ENABLE_TRADABLE_ICON:
		if wndSafebox != null:
			wndSafebox.BindInterface(self)
	if app.ENABLE_CUSTOM_INVENTORY:
		self.wndCustomInventory = uiCustomInventory.CustomInventoryWindow.new()
		if self.wndCustomInventory != null:
			self.wndCustomInventory.BindInterfaceClass(self)
	var wndMall = uiSafebox.MallWindow.new()
	self.wndMall = wndMall
	var wndChatLog = uiChat.ChatLogWindow.new()
	if wndChatLog != null:
		wndChatLog.BindInterface(self)
	self.wndCharacter = wndCharacter
	self.wndInventory = wndInventory
	self.wndDragonSoul = wndDragonSoul
	self.wndDragonSoulRefine = wndDragonSoulRefine
	self.wndMiniMap = wndMiniMap
	if self.wndMiniMap != null:
		self.wndMiniMap.BindInterfaceClass(self)
	self.wndSafebox = wndSafebox
	self.wndChatLog = wndChatLog
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		if self.wndDragonSoul != null:
			self.wndDragonSoul.SetInventoryWindows(self.wndInventory)
		if self.wndDragonSoul != null:
			self.wndDragonSoul.SetDragonSoulChangeAttrWindow(self.wndDragonSoulChangeAttr)
		if self.wndDragonSoulChangeAttr != null:
			self.wndDragonSoulChangeAttr.SetInventoryWindows(self.wndInventory, self.wndDragonSoul)
		if self.wndInventory != null:
			self.wndInventory.SetDragonSoulChangeAttrWindow(self.wndDragonSoulChangeAttr)
	if app.ENABLE_ATTR_6TH_7TH:
		wndAttr67Add = uiAttr67Add.Attr67AddWindow.new()
		if app.WJ_ENABLE_TRADABLE_ICON:
			if wndAttr67Add != null:
				wndAttr67Add.BindInterface(self)
			if wndAttr67Add != null:
				wndAttr67Add.SetInven(self.wndInventory)
		self.wndAttr67Add = wndAttr67Add
	if app.ENABLE_BIOLOGIST_RENEWAL_SYSTEM:
		self.wndBiologistWindow = uiBiologistRenewal.BiologistWindow.new()
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		if self.wndDragonSoul != null:
			self.wndDragonSoul.SetDragonSoulRefineWindow(self.wndDragonSoulRefine)
		if self.wndDragonSoulRefine != null:
			self.wndDragonSoulRefine.SetInventoryWindows(self.wndInventory, self.wndDragonSoul)
		if self.wndInventory != null:
			self.wndInventory.SetDragonSoulRefineWindow(self.wndDragonSoulRefine)
	if app.ENABLE_EVENT_MANAGER:
		self.wndEventOverview = uiEvent.EventOverview.new()
	if app.ENABLE_SWITCHBOT:
		self.wndSwitchbot = uiSwitchbot.SwitchbotWindow.new()
	self.wndCasketPreview = uiCasket.CasketDialog.new()
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		self.wndPrivateShopPanel = uiPrivateShop.PrivateShopPanel.new()
		if self.wndPrivateShopPanel != null:
			self.wndPrivateShopPanel.BindInterfaceClass(self)
		if self.wndPrivateShopPanel != null:
			self.wndPrivateShopPanel.BindInventoryClass(self.wndInventory)
		if self.wndPrivateShopPanel != null:
			self.wndPrivateShopPanel.BindDragonSoulInventoryClass(self.wndDragonSoul)
		if self.wndDragonSoul != null:
			self.wndDragonSoul.BindPrivateShopClass(self.wndPrivateShopPanel)
		if self.wndDragonSoul != null:
			self.wndDragonSoul.BindPrivateShopSearchClass(self.wndPrivateShopSearch)
		self.wndPrivateShopSearch = uiPrivateShopSearch.PrivateShopSeachWindow.new()
		if self.wndPrivateShopSearch != null:
			self.wndPrivateShopSearch.BindInterfaceClass(self)
		if self.wndInventory != null:
			self.wndInventory.BindWindow(self.wndPrivateShopPanel)
		if self.wndInventory != null:
			self.wndInventory.BindPrivateShopClass(self.wndPrivateShopPanel)
		if self.wndInventory != null:
			self.wndInventory.BindPrivateShopSearchClass(self.wndPrivateShopSearch)
	if app.ENABLE_AURA_SYSTEM:
		wndAura = uiAura.AuraWindow.new()
		self.wndAura = wndAura
	if app.ENABLE_SHAMAN_SYSTEM:
		self.wndShamanWindow = uiShamanSystem.ShamanSystemWindow.new()


# interfacemodule.py:416 Interface.__MakeDialogs
func __MakeDialogs():
	self.dlgExchange = uiExchange.ExchangeDialog.new()
	if app.WJ_ENABLE_TRADABLE_ICON:
		if self.dlgExchange != null:
			self.dlgExchange.BindInterface(self)
		if self.dlgExchange != null:
			self.dlgExchange.SetInven(self.wndInventory)
	if self.wndInventory != null:
		self.wndInventory.BindWindow(self.dlgExchange)
	if self.dlgExchange != null:
		self.dlgExchange.LoadDialog()
	if self.dlgExchange != null:
		self.dlgExchange.SetCenterPosition()
	if self.dlgExchange != null:
		self.dlgExchange.Hide()
	self.dlgPointReset = uiPointReset.PointResetDialog.new()
	if self.dlgPointReset != null:
		self.dlgPointReset.LoadDialog()
	if self.dlgPointReset != null:
		self.dlgPointReset.Hide()
	self.dlgShop = uiShop.ShopDialog.new()
	if app.WJ_ENABLE_TRADABLE_ICON:
		if self.dlgShop != null:
			self.dlgShop.BindInterface(self)
	if self.dlgShop != null:
		self.dlgShop.LoadDialog()
	if self.dlgShop != null:
		self.dlgShop.Hide()
	self.dlgRestart = uiRestart.RestartDialog.new()
	if self.dlgRestart != null:
		self.dlgRestart.LoadDialog()
	if self.dlgRestart != null:
		self.dlgRestart.Hide()
	self.dlgSystem = uiSystem.SystemDialog.new()
	if self.dlgSystem != null:
		self.dlgSystem.LoadDialog()
	if self.dlgSystem != null:
		self.dlgSystem.Hide()
	self.dlgPassword = uiSafebox.PasswordDialog.new()
	if self.dlgPassword != null:
		self.dlgPassword.Hide()
	self.hyperlinkItemTooltip = uiToolTip.HyperlinkItemToolTip.new()
	if self.hyperlinkItemTooltip != null:
		self.hyperlinkItemTooltip.Hide()
	self.tooltipItem = uiToolTip.ItemToolTip.new()
	if self.tooltipItem != null:
		self.tooltipItem.Hide()
	self.tooltipSkill = uiToolTip.SkillToolTip.new()
	if self.tooltipSkill != null:
		self.tooltipSkill.Hide()
	self.privateShopBuilder = uiPrivateShopBuilder.PrivateShopBuilder.new()
	if self.privateShopBuilder != null:
		self.privateShopBuilder.Hide()
	self.dlgRefineNew = uiRefine.RefineDialogNew.new()
	if app.WJ_ENABLE_TRADABLE_ICON:
		if self.dlgRefineNew != null:
			self.dlgRefineNew.SetInven(self.wndInventory)
		if self.wndInventory != null:
			self.wndInventory.BindWindow(self.dlgRefineNew)
	if self.dlgRefineNew != null:
		self.dlgRefineNew.Hide()
	if app.ENABLE_REFINE_ELEMENT:
		self.dlgRefineElement = uiRefineElement.RefineElementDialog.new()
		if self.dlgRefineElement != null:
			self.dlgRefineElement.LoadWindow()
		if self.dlgRefineElement != null:
			self.dlgRefineElement.Hide()
		self.dlgRefineElementChange = uiRefineElement.RefineElementChangeDialog.new()
		if self.dlgRefineElementChange != null:
			self.dlgRefineElementChange.LoadWindow()
		if self.dlgRefineElementChange != null:
			self.dlgRefineElementChange.Hide()
	self.wndBattlePass = uiBattlePass.BattlePassWindow.new()
	if self.wndBattlePass != null:
		self.wndBattlePass.Hide()


# interfacemodule.py:477 Interface.__MakeHelpWindow
func __MakeHelpWindow():
	self.wndHelp = uiHelp.HelpWindow.new()
	if self.wndHelp != null:
		self.wndHelp.LoadDialog()
	if self.wndHelp != null:
		self.wndHelp.SetCloseEvent(self.CloseHelpWindow)
	if self.wndHelp != null:
		self.wndHelp.Hide()


# interfacemodule.py:483 Interface.__MakeTipBoard
func __MakeTipBoard():
	if app.__RENEWAL_NOTICE__:
		self.tipBoard = uiTip.TipBoardNew.new()
	else:
		self.tipBoard = uiTip.TipBoard.new()
	if self.tipBoard != null:
		self.tipBoard.Hide()
	self.bigBoard = uiTip.BigBoard.new()
	if self.bigBoard != null:
		self.bigBoard.Hide()


# interfacemodule.py:493 Interface.__MakeMeleyRanking
func __MakeMeleyRanking():
	self.wndMeleyRanking = uidragonlairranking.Window_.new()
	if self.wndMeleyRanking != null:
		self.wndMeleyRanking.LoadWindow()
	if self.wndMeleyRanking != null:
		self.wndMeleyRanking.Hide()


# interfacemodule.py:497 Interface.__MakeWebWindow
func __MakeWebWindow():
	if constInfo.IN_GAME_SHOP_ENABLE:
		self.wndWeb = uiWeb.WebWindow.new()
		if self.wndWeb != null:
			self.wndWeb.LoadWindow()
		if self.wndWeb != null:
			self.wndWeb.Hide()


# interfacemodule.py:504 Interface.__MakeCubeWindow
func __MakeCubeWindow():
	self.wndCube = uiCube.CubeWindow.new()
	if self.wndCube != null:
		self.wndCube.LoadWindow()
	if self.wndCube != null:
		self.wndCube.Hide()


# interfacemodule.py:509 Interface.__MakeChangeLookWindow
func __MakeChangeLookWindow():
	self.wndChangeLook = uichangelook.Window_.new()
	if self.wndChangeLook != null:
		self.wndChangeLook.LoadWindow()
	if self.wndChangeLook != null:
		self.wndChangeLook.Hide()
	if self.wndInventory:
		if self.wndInventory != null:
			self.wndInventory.SetChangeLookWindow(self.wndChangeLook)


# interfacemodule.py:515 Interface.__MakeSashWindow
func __MakeSashWindow():
	self.wndSashCombine = uisash.CombineWindow.new()
	if self.wndSashCombine != null:
		self.wndSashCombine.LoadWindow()
	if self.wndSashCombine != null:
		self.wndSashCombine.Hide()
	self.wndSashAbsorption = uisash.AbsorbWindow.new()
	if self.wndSashAbsorption != null:
		self.wndSashAbsorption.LoadWindow()
	if self.wndSashAbsorption != null:
		self.wndSashAbsorption.Hide()
	if self.wndInventory:
		if self.wndInventory != null:
			self.wndInventory.SetSashWindow(self.wndSashCombine, self.wndSashAbsorption)


# interfacemodule.py:524 Interface.__MakeCubeResultWindow
func __MakeCubeResultWindow():
	self.wndCubeResult = uiCube.CubeResultWindow.new()
	if self.wndCubeResult != null:
		self.wndCubeResult.LoadWindow()
	if self.wndCubeResult != null:
		self.wndCubeResult.Hide()


# interfacemodule.py:530 Interface.__MakeCardsInfoWindow
func __MakeCardsInfoWindow():
	self.wndCardsInfo = uiCards.CardsInfoWindow.new()
	if self.wndCardsInfo != null:
		self.wndCardsInfo.LoadWindow()
	if self.wndCardsInfo != null:
		self.wndCardsInfo.Hide()


# interfacemodule.py:534 Interface.__MakeWorldBossInfoWindow
func __MakeWorldBossInfoWindow():
	self.wndWorldBossInfo = uiWorldBoss.WorldBoss.new()
	if self.wndWorldBossInfo != null:
		self.wndWorldBossInfo.LoadWindow()
	if self.wndWorldBossInfo != null:
		self.wndWorldBossInfo.Hide()


# interfacemodule.py:539 Interface.__MakeCardsWindow
func __MakeCardsWindow():
	self.wndCards = uiCards.CardsWindow.new()
	if self.wndCards != null:
		self.wndCards.LoadWindow()
	if self.wndCards != null:
		self.wndCards.Hide()


# interfacemodule.py:544 Interface.__MakeCardsIconWindow
func __MakeCardsIconWindow():
	self.wndCardsIcon = uiCards.IngameWindow.new()
	if self.wndCardsIcon != null:
		self.wndCardsIcon.LoadWindow()
	if self.wndCardsIcon != null:
		self.wndCardsIcon.Hide()


# interfacemodule.py:549 Interface.__BoardEveniment
func __BoardEveniment():
	self.wndeveniment = uieveniment.Eveniment.new()
	if self.wndeveniment != null:
		self.wndeveniment.LoadWindow()
	if self.wndeveniment != null:
		self.wndeveniment.Hide()


# interfacemodule.py:556 Interface.__MakeItemSelectWindow
func __MakeItemSelectWindow():
	self.wndItemSelect = uiselectitem.SelectItemWindow.new()
	if self.wndItemSelect != null:
		self.wndItemSelect.Hide()


# interfacemodule.py:561 Interface.__MakePremiumPlayersWindow
func __MakePremiumPlayersWindow():
	self.wndPremiumPlayers = uiPremiumPlayers.PremiumPlayersWindow.new()
	if self.wndPremiumPlayers != null:
		self.wndPremiumPlayers.LoadWindow()
	if self.wndPremiumPlayers != null:
		self.wndPremiumPlayers.BindInterfaceClass(self)
	if self.wndPremiumPlayers != null:
		self.wndPremiumPlayers.Hide()
	self.wndPremiumPlayersRanking = uiPremiumPlayers.Ranking.new()
	if self.wndPremiumPlayersRanking != null:
		self.wndPremiumPlayersRanking.LoadWindow()
	if self.wndPremiumPlayersRanking != null:
		self.wndPremiumPlayersRanking.BindInterfaceClass(self.wndPremiumPlayers)
	if self.wndPremiumPlayersRanking != null:
		self.wndPremiumPlayersRanking.Hide()


# interfacemodule.py:570 Interface.__MakeCubeRenewal
func __MakeCubeRenewal():
	self.wndCubeRenewal = uicuberenewal.CubeRenewalWindows.new()
	if self.wndCubeRenewal != null:
		self.wndCubeRenewal.Hide()


# interfacemodule.py:574 Interface.__MakeSkillSelectWindow
func __MakeSkillSelectWindow():
	self.wndSkillSelect = uiSkillSelectNew.SkillSelectWindowNew.new()
	if self.wndSkillSelect != null:
		self.wndSkillSelect.LoadWindow()
	if self.wndSkillSelect != null:
		self.wndSkillSelect.Hide()


# interfacemodule.py:579 Interface.__MakeGayaGui
func __MakeGayaGui():
	self.wndGayaG = uisystemgems.SelectGems.new()
	if self.wndGayaG != null:
		self.wndGayaG.LoadWindow()
	if self.wndGayaG != null:
		self.wndGayaG.Hide()
	self.wndGayaM = uisystemgems.SelectGemsShop.new()
	if self.wndGayaM != null:
		self.wndGayaM.LoadWindow()
	if self.wndGayaM != null:
		self.wndGayaM.Hide()


# interfacemodule.py:590 Interface.MakeInterface
func MakeInterface():
	self.__MakeMessengerWindow()
	self.__MakeGuildWindow()
	self.__MakeChatWindow()
	self.__MakeParty()
	self.__MakeWindows()
	self.__MakeDialogs()
	self.__MakeGayaGui()
	self.__MakeUICurtain()
	self.__MakeTaskBar()
	self.__MakeGameButtonWindow()
	self.__MakeHelpWindow()
	self.__MakeTipBoard()
	self.__MakeWebWindow()
	if app.ENABLE_MELEY_LAIR_DUNGEON:
		self.__MakeMeleyRanking()
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		if self.wndDragonSoulChangeAttr != null:
			self.wndDragonSoulChangeAttr.SetItemToolTip(self.tooltipItem)
	if app.ENABLE_CUBE_RENEWAL_WORLDARD:
		self.__MakeCubeRenewal()
	if app.ENABLE_SASH_SYSTEM:
		self.__MakeSashWindow()
	if app.ENABLE_AURA_SYSTEM:
		if self.wndAura != null:
			self.wndAura.SetItemToolTip(self.tooltipItem)
	if app.ENABLE_CHANGELOOK_SYSTEM:
		self.__MakeChangeLookWindow()
	self.__MakeCubeWindow()
	if app.ENABLE_PREMIUM_PLAYERS:
		self.__MakePremiumPlayersWindow()
	if app.ENABLE_ADVANCE_SKILL_SELECT:
		self.__MakeSkillSelectWindow()
	self.__MakeCubeResultWindow()
	self.__MakeCardsInfoWindow()
	self.__MakeWorldBossInfoWindow()
	self.__MakeCardsWindow()
	self.__MakeCardsIconWindow()
	self.__BoardEveniment()
	self.__MakeItemSelectWindow()
	self.questButtonList = []
	self.whisperButtonList = []
	self.whisperDialogDict = {}
	self.privateShopAdvertisementBoardDict = {}
	if self.wndInventory != null:
		self.wndInventory.SetItemToolTip(self.tooltipItem)
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		if self.wndDragonSoul != null:
			self.wndDragonSoul.SetItemToolTip(self.tooltipItem)
		if self.wndDragonSoulRefine != null:
			self.wndDragonSoulRefine.SetItemToolTip(self.tooltipItem)
	if self.wndSafebox != null:
		self.wndSafebox.SetItemToolTip(self.tooltipItem)
	if self.wndCube != null:
		self.wndCube.SetItemToolTip(self.tooltipItem)
	if app.ENABLE_SASH_SYSTEM:
		if self.wndSashCombine != null:
			self.wndSashCombine.SetItemToolTip(self.tooltipItem)
		if self.wndSashAbsorption != null:
			self.wndSashAbsorption.SetItemToolTip(self.tooltipItem)
	if app.ENABLE_CHANGELOOK_SYSTEM:
		if self.wndChangeLook != null:
			self.wndChangeLook.SetItemToolTip(self.tooltipItem)
	if self.wndCubeResult != null:
		self.wndCubeResult.SetItemToolTip(self.tooltipItem)
	if app.ENABLE_SWITCHBOT:
		if self.wndSwitchbot != null:
			self.wndSwitchbot.SetItemToolTip(self.tooltipItem)
	if self.wndCube != null:
		self.wndCube.SetInven(self.wndInventory)
	if self.wndMall != null:
		self.wndMall.SetItemToolTip(self.tooltipItem)
	if self.wndCharacter != null:
		self.wndCharacter.SetSkillToolTip(self.tooltipSkill)
	if self.wndTaskBar != null:
		self.wndTaskBar.SetItemToolTip(self.tooltipItem)
	if self.wndTaskBar != null:
		self.wndTaskBar.SetSkillToolTip(self.tooltipSkill)
	if self.wndGuild != null:
		self.wndGuild.SetSkillToolTip(self.tooltipSkill)
	if app.ENABLE_SHAMAN_SYSTEM:
		if self.wndShamanWindow != null:
			self.wndShamanWindow.SetSkillToolTip(self.tooltipSkill)
	if app.ENABLE_DAILY_GIFT_SYSTEM:
		if self.wndDailyGift != null:
			self.wndDailyGift.SetItemToolTip(self.tooltipItem)
	if self.wndItemSelect != null:
		self.wndItemSelect.SetItemToolTip(self.tooltipItem)
	if self.dlgShop != null:
		self.dlgShop.SetItemToolTip(self.tooltipItem)
	if self.dlgExchange != null:
		self.dlgExchange.SetItemToolTip(self.tooltipItem)
	if self.wndeveniment != null:
		self.wndeveniment.SetItemToolTip(self.tooltipItem)
	if self.privateShopBuilder != null:
		self.privateShopBuilder.SetItemToolTip(self.tooltipItem)
	if app.ENABLE_CUSTOM_INVENTORY:
		if self.wndCustomInventory != null:
			self.wndCustomInventory.SetItemToolTip(self.tooltipItem)
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		if self.wndPrivateShopPanel != null:
			self.wndPrivateShopPanel.SetItemToolTip(self.tooltipItem)
		if self.wndPrivateShopSearch != null:
			self.wndPrivateShopSearch.SetItemToolTip(self.tooltipItem)
		self.privateShopTitleBoardDict = {}
	self.__InitWhisper()
	self.DRAGON_SOUL_IS_QUALIFIED = false
	if app.ENABLE_MINI_GAME:
		self.IntegrationEventBanner()


# interfacemodule.py:689 Interface.AnswerOpenLink
func AnswerOpenLink(answer):
	if not self.OpenLinkQuestionDialog:
		return
	self.OpenLinkQuestionDialog.Close()
	self.OpenLinkQuestionDialog = null
	if not answer:
		return
	var link = self._pendingLink
	# Defect: os.system(link) is Windows-only and command-injectable; use OS.shell_open.
	OS.shell_open(link.trim_prefix("start "))


# interfacemodule.py:698 Interface.MakeHyperlinkTooltip
func MakeHyperlinkTooltip(hyperlink):
	var type
	var OpenLinkQuestionDialog
	var tokens = hyperlink.split(":")
	if tokens and _len(tokens):
		type = tokens[0]
		if "item" == type:
			self.hyperlinkItemTooltip.SetHyperlinkItem(tokens)
		elif "msg" == type and str(tokens[1]) != player.GetMainCharacterName():
			self.OpenWhisperDialog(str(tokens[1]))
		elif app.LINK_IN_CHAT and "web" == type and str(tokens[1]).begins_with("httpXxX") or "web" == type and str(tokens[1]).begins_with("httpsXxX"):
				OpenLinkQuestionDialog = uiCommon.QuestionDialog2.new()
				OpenLinkQuestionDialog.SetText1(localeInfo.Get("CHAT_OPEN_LINK_DANGER"))
				OpenLinkQuestionDialog.SetText2(localeInfo.Get("CHAT_OPEN_LINK"))
				OpenLinkQuestionDialog.SetAcceptEvent(func(arg=true): return self.AnswerOpenLink(arg))
				OpenLinkQuestionDialog.SetCancelEvent(func(arg=false): return self.AnswerOpenLink(arg))
				self._pendingLink = "start " + tokens[1].replace("XxX", "://").replace("&","^&")
				OpenLinkQuestionDialog.Open()
				self.OpenLinkQuestionDialog = OpenLinkQuestionDialog
		elif app.LINK_IN_CHAT and "sysweb" == type:
			# Defect: os.system("start " + ...) is Windows-only and command-injectable; use OS.shell_open.
			OS.shell_open(tokens[1].replace("XxX", "://"))


# interfacemodule.py:721 Interface.Close
func Close():
	var eachQuestWindow
	if self.dlgWhisperWithoutTarget:
		if self.dlgWhisperWithoutTarget != null:
			self.dlgWhisperWithoutTarget.Destroy()
	if uiQuest.QuestDialog.QuestCurtain != null:
		uiQuest.QuestDialog.QuestCurtain.Close()
	if self.wndQuestWindow:
		for key in self.wndQuestWindow:
			eachQuestWindow = self.wndQuestWindow[key]
			eachQuestWindow.nextCurtainMode = -1
			eachQuestWindow.CloseSelf()
			eachQuestWindow = null
	self.wndQuestWindow = {}
	if self.wndGiftBox:
		if self.wndGiftBox != null:
			self.wndGiftBox.Clear()
		if self.wndGiftBox != null:
			self.wndGiftBox.Hide()
		if self.wndGiftBox != null:
			self.wndGiftBox.Destroy()
	if self.wndChat:
		if self.wndChat != null:
			self.wndChat.Destroy()
	if self.wndeveniment:
		if self.wndeveniment != null:
			self.wndeveniment.Destroy()
	if self.wndCasketPreview:
		if self.wndCasketPreview != null:
			self.wndCasketPreview.Destroy()
	if app.ENABLE_SWITCHBOT:
		if self.wndSwitchbot:
			if self.wndSwitchbot != null:
				self.wndSwitchbot.Destroy()
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		if self.wndPrivateShopPanel:
			if self.wndPrivateShopPanel != null:
				self.wndPrivateShopPanel.Hide()
			if self.wndPrivateShopPanel != null:
				self.wndPrivateShopPanel.Destroy()
		if self.wndPrivateShopSearch:
			if self.wndPrivateShopSearch != null:
				self.wndPrivateShopSearch.Hide()
			if self.wndPrivateShopSearch != null:
				self.wndPrivateShopSearch.Destroy()
		self.privateShopTitleBoardDict = {}
	if app.__DUNGEON_INFO__:
		if self.wndDungeonTrack:
			if self.wndDungeonTrack != null:
				self.wndDungeonTrack.Close()
			if self.wndDungeonTrack != null:
				self.wndDungeonTrack.Destroy()
			self.wndDungeonTrack = null
		if self.wndDungeonManager:
			if self.wndDungeonManager != null:
				self.wndDungeonManager.Destroy()
			self.wndDungeonManager = null
	if app.ENABLE_REWARD_SYSTEM:
		if self.wndReward:
			if self.wndReward != null:
				self.wndReward.Close()
			if self.wndReward != null:
				self.wndReward.Destroy()
			self.wndReward = null
	if self.wndTaskBar:
		if self.wndTaskBar != null:
			self.wndTaskBar.Destroy()
	if self.wndExpandedTaskBar:
		if self.wndExpandedTaskBar != null:
			self.wndExpandedTaskBar.Destroy()
	if self.wndEnergyBar:
		if self.wndEnergyBar != null:
			self.wndEnergyBar.Destroy()
	if self.wndCharacter:
		if self.wndCharacter != null:
			self.wndCharacter.Destroy()
	if self.wndInventory:
		if self.wndInventory != null:
			self.wndInventory.Hide()
		if self.wndInventory != null:
			self.wndInventory.Destroy()
	if self.wndDragonSoul:
		if self.wndDragonSoul != null:
			self.wndDragonSoul.Hide()
		if self.wndDragonSoul != null:
			self.wndDragonSoul.Destroy()
	if self.wndDragonSoulRefine:
		if self.wndDragonSoulRefine != null:
			self.wndDragonSoulRefine.Destroy()
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		if self.wndDragonSoulChangeAttr:
			if self.wndDragonSoulChangeAttr != null:
				self.wndDragonSoulChangeAttr.Destroy()
	if app.ENABLE_AURA_SYSTEM:
		if self.wndAura:
			if self.wndAura != null:
				self.wndAura.Destroy()
	if self.dlgExchange:
		if self.dlgExchange != null:
			self.dlgExchange.Destroy()
	if self.dlgPointReset:
		if self.dlgPointReset != null:
			self.dlgPointReset.Destroy()
	if self.dlgShop:
		if self.dlgShop != null:
			self.dlgShop.Destroy()
	if self.dlgRestart:
		if self.dlgRestart != null:
			self.dlgRestart.Destroy()
	if self.dlgSystem:
		if self.dlgSystem != null:
			self.dlgSystem.Destroy()
	if self.dlgPassword:
		if self.dlgPassword != null:
			self.dlgPassword.Destroy()
	if self.wndMiniMap:
		if self.wndMiniMap != null:
			self.wndMiniMap.Destroy()
	if self.wndSafebox:
		if self.wndSafebox != null:
			self.wndSafebox.Destroy()
	if self.wndWeb:
		if self.wndWeb != null:
			self.wndWeb.Destroy()
		self.wndWeb = null
	if self.wndMall:
		if self.wndMall != null:
			self.wndMall.Destroy()
	if self.wndParty:
		if self.wndParty != null:
			self.wndParty.Destroy()
	if app.ENABLE_MELEY_LAIR_DUNGEON:
		if self.wndMeleyRanking:
			if self.wndMeleyRanking != null:
				self.wndMeleyRanking.Destroy()
	if self.wndHelp:
		if self.wndHelp != null:
			self.wndHelp.Destroy()
	if self.wndCardsInfo:
		if self.wndCardsInfo != null:
			self.wndCardsInfo.Destroy()
	if self.wndWorldBossInfo:
		if self.wndWorldBossInfo != null:
			self.wndWorldBossInfo.Destroy()
	if self.wndCards:
		if self.wndCards != null:
			self.wndCards.Destroy()
	if self.wndCardsIcon:
		if self.wndCardsIcon != null:
			self.wndCardsIcon.Destroy()
	if self.wndCube:
		if self.wndCube != null:
			self.wndCube.Destroy()
	if app.ENABLE_SASH_SYSTEM:
		if self.wndSashCombine:
			if self.wndSashCombine != null:
				self.wndSashCombine.Destroy()
		if self.wndSashAbsorption:
			if self.wndSashAbsorption != null:
				self.wndSashAbsorption.Destroy()
	if app.ENABLE_CHANGELOOK_SYSTEM:
		if self.wndChangeLook:
			if self.wndChangeLook != null:
				self.wndChangeLook.Destroy()
	if self.wndCubeResult:
		if self.wndCubeResult != null:
			self.wndCubeResult.Destroy()
	if self.wndMessenger:
		if self.wndMessenger != null:
			self.wndMessenger.Destroy()
	if self.wndGuild:
		if self.wndGuild != null:
			self.wndGuild.Destroy()
	if self.wndGayaG:
		if self.wndGayaG != null:
			self.wndGayaG.Hide()
		if self.wndGayaG != null:
			self.wndGayaG.Destroy()
	if self.wndGayaG:
		if self.wndGayaG != null:
			self.wndGayaG.Hide()
		if self.wndGayaG != null:
			self.wndGayaG.Destroy()
	if self.privateShopBuilder:
		if self.privateShopBuilder != null:
			self.privateShopBuilder.Destroy()
	if self.dlgRefineNew:
		if self.dlgRefineNew != null:
			self.dlgRefineNew.Destroy()
	if app.ENABLE_REFINE_ELEMENT:
		if self.dlgRefineElement:
			if self.dlgRefineElement != null:
				self.dlgRefineElement.Destroy()
		if self.dlgRefineElementChange:
			if self.dlgRefineElementChange != null:
				self.dlgRefineElementChange.Destroy()
	if self.wndGuildBuilding:
		if self.wndGuildBuilding != null:
			self.wndGuildBuilding.Destroy()
	if app.ENABLE_ATTR_6TH_7TH:
		if self.wndAttr67Add:
			if self.wndAttr67Add != null:
				self.wndAttr67Add.Destroy()
	if self.wndGameButton:
		if self.wndGameButton != null:
			self.wndGameButton.Destroy()
	if app.ENABLE_EVENT_MANAGER:
		if self.wndEventOverview:
			if self.wndEventOverview != null:
				self.wndEventOverview.Hide()
			if self.wndEventOverview != null:
				self.wndEventOverview.Destroy()
	if self.mallPageDlg:
		self.mallPageDlg.Destroy()
	if app.ENABLE_SHAMAN_SYSTEM:
		if self.wndShamanWindow:
			if self.wndShamanWindow != null:
				self.wndShamanWindow.Destroy()
	if self.wndItemSelect:
		if self.wndItemSelect != null:
			self.wndItemSelect.Destroy()
	if app.ENABLE_CUSTOM_INVENTORY:
		if self.wndCustomInventory:
			if self.wndCustomInventory != null:
				self.wndCustomInventory.Hide()
			if self.wndCustomInventory != null:
				self.wndCustomInventory.Destroy()
	if app.ENABLE_PREMIUM_PLAYERS:
		if self.wndPremiumPlayers:
			if self.wndPremiumPlayers != null:
				self.wndPremiumPlayers.Destroy()
		if self.wndPremiumPlayersRanking:
			if self.wndPremiumPlayersRanking != null:
				self.wndPremiumPlayersRanking.Destroy()
	if app.ENABLE_ADVANCE_SKILL_SELECT:
		if self.wndSkillSelect:
			if self.wndSkillSelect != null:
				self.wndSkillSelect.Destroy()
	if app.ENABLE_BIOLOGIST_RENEWAL_SYSTEM:
		if self.wndBiologistWindow:
			if self.wndBiologistWindow != null:
				self.wndBiologistWindow.Destroy()
	if self.wndShopOffline:
		if self.wndShopOffline != null:
			self.wndShopOffline.Destroy()
		if self.wndShopOffline != null:
			self.wndShopOffline.Hide()
	if constInfo.ENABLE_EXPANDED_MONEY_TASKBAR:
		if self.wndExpandedMoneyTaskBar:
			if self.wndExpandedMoneyTaskBar != null:
				self.wndExpandedMoneyTaskBar.Destroy()
	if app.ENABLE_CUBE_RENEWAL_WORLDARD:
		if self.wndCubeRenewal:
			if self.wndCubeRenewal != null:
				self.wndCubeRenewal.Destroy()
			if self.wndCubeRenewal != null:
				self.wndCubeRenewal.Close()
	if app.ENABLE_DAILY_GIFT_SYSTEM:
		if self.wndDailyGift:
			if self.wndDailyGift != null:
				self.wndDailyGift.Destroy()
	if self.wndBattlePass:
		if self.wndBattlePass != null:
			self.wndBattlePass.Hide()
		if self.wndBattlePass != null:
			self.wndBattlePass.Destroy()
	if self.wndChatLog != null:
		self.wndChatLog.Destroy()
	for btn in self.questButtonList:
		btn.SetEvent(0)
	for btn in self.whisperButtonList:
		btn.SetEvent(0)
	for dlg in self.whisperDialogDict.values():
		if dlg != null:
			dlg.Destroy()
	for brd in self.guildScoreBoardDict.values():
		brd.Destroy()
	for dlg in self.equipmentDialogDict.values():
		if dlg != null:
			dlg.Destroy()
	if app.ENABLE_CUBE_RENEWAL_WORLDARD:
		pass
	if self.wndExpandedTaskBar:
		pass
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		if self.wndDragonSoulChangeAttr:
			pass
	if self.wndDragonSoul:
		pass
	if self.wndDragonSoulRefine:
		pass
	if app.ENABLE_MELEY_LAIR_DUNGEON:
		pass
	if app.ENABLE_CHANGELOOK_SYSTEM:
		pass
	if app.ENABLE_SASH_SYSTEM:
		pass
	if app.ENABLE_ATTR_6TH_7TH:
		if self.wndAttr67Add:
			pass
	if app.ENABLE_EVENT_MANAGER:
		pass
	if app.ENABLE_SWITCHBOT:
		pass
	if app.ENABLE_PREMIUM_PLAYERS:
		pass
	if app.ENABLE_MINI_GAME:
		if self.wndMiniGame:
			if self.wndMiniGame != null:
				self.wndMiniGame.Destroy()
	if app.ENABLE_BIOLOGIST_RENEWAL_SYSTEM:
		pass
	if constInfo.ENABLE_EXPANDED_MONEY_TASKBAR:
		if self.wndExpandedMoneyTaskBar:
			pass
	if app.ENABLE_CUSTOM_INVENTORY:
		if self.wndCustomInventory:
			pass
	if app.ENABLE_ADVANCE_SKILL_SELECT:
		pass
	if app.ENABLE_DAILY_GIFT_SYSTEM:
		pass
	if app.ENABLE_SHAMAN_SYSTEM:
		pass
	self.questButtonList = []
	self.whisperButtonList = []
	self.whisperDialogDict = {}
	self.privateShopAdvertisementBoardDict = {}
	self.guildScoreBoardDict = {}
	self.equipmentDialogDict = {}
	uiChat.DestroyChatInputSetWindow()


# interfacemodule.py:1120 Interface.OnUseSkill
func OnUseSkill(slotIndex, coolTime):
	if self.wndCharacter != null:
		self.wndCharacter.OnUseSkill(slotIndex, coolTime)
	if self.wndTaskBar != null:
		self.wndTaskBar.OnUseSkill(slotIndex, coolTime)
	if self.wndGuild != null:
		self.wndGuild.OnUseSkill(slotIndex, coolTime)


# interfacemodule.py:1125 Interface.OnActivateSkill
func OnActivateSkill(slotIndex):
	if self.wndCharacter != null:
		self.wndCharacter.OnActivateSkill(slotIndex)
	if self.wndTaskBar != null:
		self.wndTaskBar.OnActivateSkill(slotIndex)


# interfacemodule.py:1129 Interface.OnDeactivateSkill
func OnDeactivateSkill(slotIndex):
	if self.wndCharacter != null:
		self.wndCharacter.OnDeactivateSkill(slotIndex)
	if self.wndTaskBar != null:
		self.wndTaskBar.OnDeactivateSkill(slotIndex)


# interfacemodule.py:1133 Interface.OnChangeCurrentSkill
func OnChangeCurrentSkill(skillSlotNumber):
	if self.wndTaskBar != null:
		self.wndTaskBar.OnChangeCurrentSkill(skillSlotNumber)


# interfacemodule.py:1136 Interface.SelectMouseButtonEvent
func SelectMouseButtonEvent(dir, event_):
	if self.wndTaskBar != null:
		self.wndTaskBar.SelectMouseButtonEvent(dir, event)


# interfacemodule.py:1140 Interface.RefreshAlignment
func RefreshAlignment():
	if self.wndCharacter != null:
		self.wndCharacter.RefreshAlignment()


# interfacemodule.py:1143 Interface.RefreshStatus
func RefreshStatus():
	if self.wndTaskBar != null:
		self.wndTaskBar.RefreshStatus()
	if self.wndCharacter != null:
		self.wndCharacter.RefreshStatus()
	if self.wndInventory != null:
		self.wndInventory.RefreshStatus()
	if self.wndExpandedMoneyTaskBar != null:
		self.wndExpandedMoneyTaskBar.RefreshStatus()
	if self.wndEnergyBar:
		if self.wndEnergyBar != null:
			self.wndEnergyBar.RefreshStatus()
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		if self.wndDragonSoul != null:
			self.wndDragonSoul.RefreshStatus()
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		if self.wndPrivateShopPanel.IsShow():
			if self.wndPrivateShopPanel != null:
				self.wndPrivateShopPanel.Refresh()


# interfacemodule.py:1156 Interface.RefreshStamina
func RefreshStamina():
	if self.wndTaskBar != null:
		self.wndTaskBar.RefreshStamina()


# interfacemodule.py:1159 Interface.ExInvenItemUseMsg
func ExInvenItemUseMsg(enough_count):
	self.wndInventory.OpenExInvenFallShortCountMsgDlg(enough_count)


# interfacemodule.py:1161 Interface.RefreshSkill
func RefreshSkill():
	if self.wndCharacter != null:
		self.wndCharacter.RefreshSkill()
	if self.wndTaskBar != null:
		self.wndTaskBar.RefreshSkill()


# interfacemodule.py:1165 Interface.RefreshInventory
func RefreshInventory():
	if self.wndTaskBar != null:
		self.wndTaskBar.RefreshQuickSlot()
	if self.wndInventory != null:
		self.wndInventory.RefreshItemSlot()
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		if self.wndDragonSoul != null:
			self.wndDragonSoul.RefreshItemSlot()
	if app.ENABLE_AURA_SYSTEM:
		if player.IsAuraRefineWindowOpen():
			if self.wndAura and self.wndAura.IsShow():
				if self.wndAura != null:
					self.wndAura.RefreshAuraWindow()
	if app.ENABLE_CUSTOM_INVENTORY:
		if self.wndCustomInventory:
			if self.wndCustomInventory != null:
				self.wndCustomInventory.RefreshItemSlot()


# interfacemodule.py:1181 Interface.RefreshCharacter
func RefreshCharacter():
	if self.wndCharacter != null:
		self.wndCharacter.RefreshCharacter()
	if self.wndTaskBar != null:
		self.wndTaskBar.RefreshQuickSlot()


# interfacemodule.py:1185 Interface.RefreshQuest
func RefreshQuest():
	if self.wndCharacter != null:
		self.wndCharacter.RefreshQuest()


# interfacemodule.py:1188 Interface.RefreshSafebox
func RefreshSafebox():
	if self.wndSafebox != null:
		self.wndSafebox.RefreshSafebox()


# interfacemodule.py:1192 Interface.RefreshMall
func RefreshMall():
	if self.wndMall != null:
		self.wndMall.RefreshMall()


# interfacemodule.py:1195 Interface.OpenItemMall
func OpenItemMall():
	if not self.mallPageDlg:
		self.mallPageDlg = uiShop.MallPageDialog.new()
	self.mallPageDlg.Open()


# interfacemodule.py:1202 Interface.RefreshMessenger
func RefreshMessenger():
	if self.wndMessenger != null:
		self.wndMessenger.RefreshMessenger()


# interfacemodule.py:1205 Interface.RefreshGuildInfoPage
func RefreshGuildInfoPage():
	if self.wndGuild != null:
		self.wndGuild.RefreshGuildInfoPage()


# interfacemodule.py:1208 Interface.RefreshGuildBoardPage
func RefreshGuildBoardPage():
	if self.wndGuild != null:
		self.wndGuild.RefreshGuildBoardPage()


# interfacemodule.py:1211 Interface.RefreshGuildMemberPage
func RefreshGuildMemberPage():
	if self.wndGuild != null:
		self.wndGuild.RefreshGuildMemberPage()


# interfacemodule.py:1214 Interface.RefreshGuildMemberPageGradeComboBox
func RefreshGuildMemberPageGradeComboBox():
	if self.wndGuild != null:
		self.wndGuild.RefreshGuildMemberPageGradeComboBox()


# interfacemodule.py:1217 Interface.RefreshGuildSkillPage
func RefreshGuildSkillPage():
	if self.wndGuild != null:
		self.wndGuild.RefreshGuildSkillPage()


# interfacemodule.py:1220 Interface.RefreshGuildGradePage
func RefreshGuildGradePage():
	if self.wndGuild != null:
		self.wndGuild.RefreshGuildGradePage()


# interfacemodule.py:1223 Interface.DeleteGuild
func DeleteGuild():
	self.wndMessenger.ClearGuildMember()
	self.wndGuild.DeleteGuild()


# interfacemodule.py:1227 Interface.OnBlockMode
func OnBlockMode(mode):
	if self.dlgSystem != null:
		self.dlgSystem.OnBlockMode(mode)


# interfacemodule.py:1232 Interface.OpenPointResetDialog
func OpenPointResetDialog():
	self.dlgPointReset.Show()
	self.dlgPointReset.SetTop()


# interfacemodule.py:1236 Interface.ClosePointResetDialog
func ClosePointResetDialog():
	if self.dlgPointReset != null:
		self.dlgPointReset.Close()


# interfacemodule.py:1240 Interface.OpenShopDialog
func OpenShopDialog(vid):
	self.wndInventory.Show()
	self.wndInventory.SetTop()
	self.dlgShop.Open(vid)
	self.dlgShop.SetTop()


# interfacemodule.py:1246 Interface.CloseShopDialog
func CloseShopDialog():
	if self.dlgShop != null:
		self.dlgShop.Close()


# interfacemodule.py:1249 Interface.RefreshShopDialog
func RefreshShopDialog():
	if self.dlgShop != null:
		self.dlgShop.Refresh()


# interfacemodule.py:1253 Interface.OpenCharacterWindowQuestPage
func OpenCharacterWindowQuestPage():
	self.wndCharacter.Show()
	self.wndCharacter.SetState("QUEST")


# interfacemodule.py:1257 Interface.OpenQuestWindow
func OpenQuestWindow(skin, idx):
	if OS.get_environment("PRODOMO_W2B_TRAP") == "1":
		print("W2BTRAP open_quest skin=%s idx=%s keys=%s" % [str(skin), str(idx), str(self.wndQuestWindow.keys())])
	var wnds = []
	var q = uiQuest.QuestDialog.new(skin, idx)
	q.SetWindowName("QuestWindow" + str(idx))
	q.Show()
	if skin:
		q.Lock()
		wnds = self.__HideWindows()
		q.AddOnDoneEvent(func(tmp_self, args=wnds): return self.__ShowWindows(args))
	if skin:
		q.AddOnCloseEvent(q.Unlock)
	var _quest_key = self.wndQuestWindowNewKey
	q.AddOnCloseEvent(func(): return self.RemoveQuestDialog(_quest_key))
	self.wndQuestWindow[_quest_key] = q
	self.wndQuestWindowNewKey = self.wndQuestWindowNewKey + 1
	if OS.get_environment("PRODOMO_W2B_TRAP") == "1":
		print("W2BTRAP open_quest_done keys=%s" % str(self.wndQuestWindow.keys()))


# interfacemodule.py:1281 Interface.RemoveQuestDialog
func RemoveQuestDialog(key):
	self.wndQuestWindow.erase(key)


# interfacemodule.py:1285 Interface.StartExchange
func StartExchange():
	self.dlgExchange.OpenDialog()
	self.dlgExchange.Refresh()


# interfacemodule.py:1289 Interface.EndExchange
func EndExchange():
	self.dlgExchange.CloseDialog()


# interfacemodule.py:1292 Interface.RefreshExchange
func RefreshExchange():
	if self.dlgExchange != null:
		self.dlgExchange.Refresh()


# interfacemodule.py:1295 Interface.CantTradableItemExchange
func CantTradableItemExchange(dstSlotIndex, srcSlotIndex):
	self.dlgExchange.CantTradableItem(dstSlotIndex, srcSlotIndex)


# interfacemodule.py:1298 Interface.AddPartyMember
func AddPartyMember(pid, name):
	self.wndParty.AddPartyMember(pid, name)
	self.__ArrangeQuestButton()


# interfacemodule.py:1303 Interface.UpdatePartyMemberInfo
func UpdatePartyMemberInfo(pid):
	self.wndParty.UpdatePartyMemberInfo(pid)


# interfacemodule.py:1306 Interface.RemovePartyMember
func RemovePartyMember(pid):
	self.wndParty.RemovePartyMember(pid)
	self.__ArrangeQuestButton()


# interfacemodule.py:1312 Interface.LinkPartyMember
func LinkPartyMember(pid, vid):
	self.wndParty.LinkPartyMember(pid, vid)


# interfacemodule.py:1315 Interface.UnlinkPartyMember
func UnlinkPartyMember(pid):
	self.wndParty.UnlinkPartyMember(pid)


# interfacemodule.py:1318 Interface.UnlinkAllPartyMember
func UnlinkAllPartyMember():
	self.wndParty.UnlinkAllPartyMember()


# interfacemodule.py:1321 Interface.ExitParty
func ExitParty():
	self.wndParty.ExitParty()
	self.__ArrangeQuestButton()


# interfacemodule.py:1327 Interface.PartyHealReady
func PartyHealReady():
	self.wndParty.PartyHealReady()


# interfacemodule.py:1330 Interface.ChangePartyParameter
func ChangePartyParameter(distributionMode):
	self.wndParty.ChangePartyParameter(distributionMode)


# interfacemodule.py:1335 Interface.AskSafeboxPassword
func AskSafeboxPassword():
	if self.wndSafebox.IsShow():
		return
	self.dlgPassword.SetTitle(localeInfo.Get("PASSWORD_TITLE"))
	self.dlgPassword.SetSendMessage("/safebox_password ")
	self.dlgPassword.ShowDialog()
	if OS.get_environment("PRODOMO_W2B_TRAP") == "1":
		print("W2BTRAP ask_safebox shown=%s" % str(self.dlgPassword.IsShow()))


# interfacemodule.py:1346 Interface.OpenSafeboxWindow
func OpenSafeboxWindow(size):
	self.dlgPassword.CloseDialog()
	self.wndSafebox.ShowWindow(size)


# interfacemodule.py:1350 Interface.RefreshSafeboxMoney
func RefreshSafeboxMoney():
	if self.wndSafebox != null:
		self.wndSafebox.RefreshSafeboxMoney()


# interfacemodule.py:1353 Interface.CommandCloseSafebox
func CommandCloseSafebox():
	self.wndSafebox.CommandCloseSafebox()


# interfacemodule.py:1357 Interface.AskMallPassword
func AskMallPassword():
	if self.wndMall.IsShow():
		return
	self.dlgPassword.SetTitle(localeInfo.Get("MALL_PASSWORD_TITLE"))
	self.dlgPassword.SetSendMessage("/mall_password ")
	self.dlgPassword.ShowDialog()


# interfacemodule.py:1364 Interface.OpenMallWindow
func OpenMallWindow(size):
	self.dlgPassword.CloseDialog()
	self.wndMall.ShowWindow(size)


# interfacemodule.py:1368 Interface.CommandCloseMall
func CommandCloseMall():
	self.wndMall.CommandCloseMall()


# interfacemodule.py:1373 Interface.OnStartGuildWar
func OnStartGuildWar(guildSelf, guildOpp):
	self.wndGuild.OnStartGuildWar(guildSelf, guildOpp)
	var guildWarScoreBoard = uiGuild.GuildWarScoreBoard.new()
	guildWarScoreBoard.Open(guildSelf, guildOpp)
	guildWarScoreBoard.Show()
	self.guildScoreBoardDict[uiGuild.GetGVGKey(guildSelf, guildOpp)] = guildWarScoreBoard


# interfacemodule.py:1381 Interface.OnEndGuildWar
func OnEndGuildWar(guildSelf, guildOpp):
	self.wndGuild.OnEndGuildWar(guildSelf, guildOpp)
	var key = uiGuild.GetGVGKey(guildSelf, guildOpp)
	if not self.guildScoreBoardDict.has(key):
		return
	self.guildScoreBoardDict[key].Destroy()
	self.guildScoreBoardDict.erase(key)


# interfacemodule.py:1393 Interface.UpdateMemberCount
func UpdateMemberCount(gulidID1, memberCount1, guildID2, memberCount2):
	var key = uiGuild.GetGVGKey(gulidID1, guildID2)
	if not self.guildScoreBoardDict.has(key):
		return
	self.guildScoreBoardDict[key].UpdateMemberCount(gulidID1, memberCount1, guildID2, memberCount2)


# interfacemodule.py:1402 Interface.OnRecvGuildWarPoint
func OnRecvGuildWarPoint(gainGuildID, opponentGuildID, point):
	var key = uiGuild.GetGVGKey(gainGuildID, opponentGuildID)
	if not self.guildScoreBoardDict.has(key):
		return
	var guildBoard = self.guildScoreBoardDict[key]
	guildBoard.SetScore(gainGuildID, opponentGuildID, point)


# interfacemodule.py:1411 Interface.OnChangePKMode
func OnChangePKMode():
	self.wndCharacter.RefreshAlignment()
	self.dlgSystem.OnChangePKMode()


# interfacemodule.py:1416 Interface.OpenRefineDialog
func OpenRefineDialog(targetItemPos, nextGradeItemVnum, cost, prob, type):
	self.dlgRefineNew.Open(targetItemPos, nextGradeItemVnum, cost, prob, type)


# interfacemodule.py:1419 Interface.AppendMaterialToRefineDialog
func AppendMaterialToRefineDialog(vnum, count):
	self.dlgRefineNew.AppendMaterial(vnum, count)


# interfacemodule.py:1422 Interface.CheckRefineDialog
func CheckRefineDialog(isFail):
	self.dlgRefineNew.CheckRefine(isFail)


# interfacemodule.py:1424 Interface.RefineElementProcess
func RefineElementProcess(refineType, srcCell, dstCell):
	if refineType == item.REFINE_ELEMENT_TYPE_UPGRADE:
		if self.dlgRefineElement:
			self.dlgRefineElement.OpenRefine(srcCell, dstCell, item.REFINE_ELEMENT_TYPE_UPGRADE)
	elif refineType == item.REFINE_ELEMENT_TYPE_DOWNGRADE:
		if self.dlgRefineElement:
			self.dlgRefineElement.OpenRefine(srcCell, dstCell, item.REFINE_ELEMENT_TYPE_DOWNGRADE)
	elif refineType == item.REFINE_ELEMENT_TYPE_CHANGE:
		if self.dlgRefineElementChange:
			self.dlgRefineElementChange.Open(srcCell, dstCell)


# interfacemodule.py:1434 Interface.SetAllianceTargetBoard
func SetAllianceTargetBoard(targetBoard):
	self.uiAllianceTargetBoard = targetBoard


# interfacemodule.py:1437 Interface.ShowDefaultWindows
func ShowDefaultWindows():
	if self.wndTaskBar != null:
		self.wndTaskBar.Show()
	if self.wndMiniMap != null:
		self.wndMiniMap.Show()
	if self.wndMiniMap != null:
		self.wndMiniMap.ShowMiniMap()
	if self.wndEnergyBar:
		if self.wndEnergyBar != null:
			self.wndEnergyBar.Show()
	if app.ENABLE_MINI_GAME:
		if self.wndMiniGame:
			if self.wndMiniGame != null:
				self.wndMiniGame.ShowMiniGameDialog()


# interfacemodule.py:1448 Interface.ShowAllWindows
func ShowAllWindows():
	self.wndTaskBar.Show()
	self.wndCharacter.Show()
	self.wndInventory.Show()
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		self.wndDragonSoul.Show()
		self.wndDragonSoulRefine.Show()
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		if self.wndDragonSoulChangeAttr:
			self.wndDragonSoulChangeAttr.Show()
	self.wndChat.Show()
	self.wndMiniMap.Show()
	if self.wndEnergyBar:
		self.wndEnergyBar.Show()
	if self.wndExpandedTaskBar:
		self.wndExpandedTaskBar.Show()
		self.wndExpandedTaskBar.SetTop()
	if app.ENABLE_CUSTOM_INVENTORY:
		if self.wndCustomInventory:
			self.wndCustomInventory.Show()
	if constInfo.ENABLE_EXPANDED_MONEY_TASKBAR:
		if self.wndExpandedMoneyTaskBar:
			self.wndExpandedMoneyTaskBar.Show()
			self.wndExpandedMoneyTaskBar.SetTop()


# interfacemodule.py:1475 Interface.HideAllWindows
func HideAllWindows():
	if self.wndTaskBar:
		if self.wndTaskBar != null:
			self.wndTaskBar.Hide()
	if app.ENABLE_SHIP_DEFENSE:
		if self.uiAllianceTargetBoard:
			self.uiAllianceTargetBoard.Hide()
	if self.wndEnergyBar:
		if self.wndEnergyBar != null:
			self.wndEnergyBar.Hide()
	if app.ENABLE_DETALII_RESCRISE:
		if self.wndCharacter:
			if self.wndCharacter != null:
				self.wndCharacter.Close()
	else:
		if self.wndCharacter:
			if self.wndCharacter != null:
				self.wndCharacter.Hide()
	if self.wndInventory:
		if self.wndInventory != null:
			self.wndInventory.Hide()
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		if self.wndDragonSoulChangeAttr:
			if self.wndDragonSoulChangeAttr != null:
				self.wndDragonSoulChangeAttr.Hide()
	if app.ENABLE_SWITCHBOT:
		if self.wndSwitchbot:
			if self.wndSwitchbot != null:
				self.wndSwitchbot.Hide()
	if constInfo.ENABLE_EXPANDED_MONEY_TASKBAR:
		if self.wndExpandedMoneyTaskBar:
			if self.wndExpandedMoneyTaskBar != null:
				self.wndExpandedMoneyTaskBar.Hide()
	if app.ENABLE_DETALII_RESCRISE:
		if self.wndCharacter:
			if self.wndCharacter != null:
				self.wndCharacter.Close()
	else:
		if self.wndCharacter:
			if self.wndCharacter != null:
				self.wndCharacter.Hide()
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		if self.wndDragonSoul != null:
			self.wndDragonSoul.Hide()
		if self.wndDragonSoulRefine != null:
			self.wndDragonSoulRefine.Hide()
	if app.ENABLE_CUSTOM_INVENTORY:
		if self.wndCustomInventory:
			if self.wndCustomInventory != null:
				self.wndCustomInventory.Hide()
	if self.wndChat:
		if self.wndChat != null:
			self.wndChat.Hide()
	if self.wndMiniMap:
		if self.wndMiniMap != null:
			self.wndMiniMap.Hide()
	if self.wndMessenger:
		if self.wndMessenger != null:
			self.wndMessenger.Hide()
	if self.wndGuild:
		if self.wndGuild != null:
			self.wndGuild.Hide()
	if app.ENABLE_BIOLOGIST_RENEWAL_SYSTEM:
		if self.wndBiologistWindow:
			if self.wndBiologistWindow != null:
				self.wndBiologistWindow.Hide()
	if app.ENABLE_SHAMAN_SYSTEM:
		if self.wndShamanWindow:
			if self.wndShamanWindow != null:
				self.wndShamanWindow.Hide()
	if self.wndCasketPreview:
		if self.wndCasketPreview != null:
			self.wndCasketPreview.Hide()
	if app.ENABLE_DAILY_GIFT_SYSTEM:
		if self.wndDailyGift:
			if self.wndDailyGift != null:
				self.wndDailyGift.Hide()
	if self.wndExpandedTaskBar:
		if self.wndExpandedTaskBar != null:
			self.wndExpandedTaskBar.Hide()
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		if self.wndPrivateShopPanel != null:
			self.wndPrivateShopPanel.Hide()
		if self.wndPrivateShopSearch != null:
			self.wndPrivateShopSearch.Hide()
	if app.ENABLE_PREMIUM_PLAYERS:
		if self.wndPremiumPlayers:
			if self.wndPremiumPlayers != null:
				self.wndPremiumPlayers.Hide()
		if self.wndPremiumPlayersRanking:
			if self.wndPremiumPlayersRanking != null:
				self.wndPremiumPlayersRanking.Hide()
	if app.ENABLE_MINI_GAME:
		if self.wndMiniGame:
			if self.wndMiniGame != null:
				self.wndMiniGame.HideMiniGameDialog()
	if app.ENABLE_AURA_SYSTEM:
		if self.wndAura:
			if self.wndAura != null:
				self.wndAura.Hide()


# interfacemodule.py:1579 Interface.ShowMouseImage
func ShowMouseImage():
	self.wndTaskBar.ShowMouseImage()


# interfacemodule.py:1582 Interface.HideMouseImage
func HideMouseImage():
	self.wndTaskBar.HideMouseImage()


# interfacemodule.py:1585 Interface.ToggleCustomInventoryWindow
func ToggleCustomInventoryWindow():
	if not player.IsObserverMode():
		if self.wndCustomInventory.IsShow():
			self.wndCustomInventory.Close()
		else:
			self.wndCustomInventory.Show()
			self.wndCustomInventory.SetTop()


# interfacemodule.py:1592 Interface.ToggleDailyGiftWindow
func ToggleDailyGiftWindow():
	if not player.IsObserverMode():
		if self.wndDailyGift.IsShow():
			self.wndDailyGift.Close()
		else:
			self.wndDailyGift.Open()


# interfacemodule.py:1598 Interface.ClearDailyGift
func ClearDailyGift():
	if self.wndDailyGift:
		self.wndDailyGift.ClearItems()


# interfacemodule.py:1601 Interface.SetDailyGiftCash
func SetDailyGiftCash(cash):
	if self.wndDailyGift:
		self.wndDailyGift.SetCash(cash)


# interfacemodule.py:1604 Interface.AddDailyGift
func AddDailyGift(day, week, itemVnum, itemCount, collectTime, itemCost, collectStatus):
	if self.wndDailyGift:
		self.wndDailyGift.AddItem(day, week, itemVnum, itemCount, collectTime, itemCost, collectStatus)


# interfacemodule.py:1607 Interface.ToggleChat
func ToggleChat():
	if self.wndChat.IsEditMode():
		self.wndChat.CloseChat()
	else:
		if self.wndWeb and self.wndWeb.IsShow():
			pass
		else:
			self.wndChat.OpenChat()


# interfacemodule.py:1617 Interface.IsOpenChat
func IsOpenChat():
	return self.wndChat.IsEditMode()


# interfacemodule.py:1620 Interface.SetChatFocus
func SetChatFocus():
	self.wndChat.SetChatFocus()


# interfacemodule.py:1624 Interface.OpenChangeAttrWindow
func OpenChangeAttrWindow():
	self.wndDragonSoul.Show()
	self.wndDragonSoulChangeAttr.Show()


# interfacemodule.py:1627 Interface.DS_PLUS_AttrSuccess
func DS_PLUS_AttrSuccess():
	self.wndDragonSoulChangeAttr.ChangeAttr_Success()


# interfacemodule.py:1629 Interface.DS_PLUS_AttrFail
func DS_PLUS_AttrFail():
	self.wndDragonSoulChangeAttr.ChangeAttr_Failed()


# interfacemodule.py:1631 Interface.IsActiveDragonSoul
func IsActiveDragonSoul():
	return self.wndDragonSoul.IsActiveDragonSoul()


# interfacemodule.py:1633 Interface.OpenRestartDialog
func OpenRestartDialog():
	self.dlgRestart.OpenDialog()
	self.dlgRestart.SetTop()


# interfacemodule.py:1637 Interface.CloseRestartDialog
func CloseRestartDialog():
	if self.dlgRestart != null:
		self.dlgRestart.Close()


# interfacemodule.py:1640 Interface.ToggleSystemDialog
func ToggleSystemDialog():
	if not self.dlgSystem.IsShow():
		self.dlgSystem.OpenDialog()
		self.dlgSystem.SetTop()
	else:
		self.dlgSystem.Close()


# interfacemodule.py:1647 Interface.OpenSystemDialog
func OpenSystemDialog():
	self.dlgSystem.OpenDialog()
	self.dlgSystem.SetTop()


# interfacemodule.py:1651 Interface.ToggleMessenger
func ToggleMessenger():
	if self.wndMessenger.IsShow():
		self.wndMessenger.Hide()
	else:
		self.wndMessenger.SetTop()
		self.wndMessenger.Show()


# interfacemodule.py:1658 Interface.ToggleMiniMap
func ToggleMiniMap():
	if app.IsPressed(app.DIK_LSHIFT) or app.IsPressed(app.DIK_RSHIFT):
		if not self.wndMiniMap.isShowMiniMap():
			self.wndMiniMap.ShowMiniMap()
			self.wndMiniMap.SetTop()
		else:
			self.wndMiniMap.HideMiniMap()
	else:
		self.wndMiniMap.ToggleAtlasWindow()


# interfacemodule.py:1669 Interface.PressMKey
func PressMKey():
	if app.IsPressed(app.DIK_LALT) or app.IsPressed(app.DIK_RALT):
		self.ToggleMessenger()
	else:
		self.ToggleMiniMap()


# interfacemodule.py:1676 Interface.SetMapName
func SetMapName(mapName):
	self.wndMiniMap.SetMapName(mapName)


# interfacemodule.py:1679 Interface.MiniMapScaleUp
func MiniMapScaleUp():
	self.wndMiniMap.ScaleUp()


# interfacemodule.py:1682 Interface.MiniMapScaleDown
func MiniMapScaleDown():
	self.wndMiniMap.ScaleDown()


# interfacemodule.py:1685 Interface.ToggleCharacterWindow
func ToggleCharacterWindow(state):
	if not player.IsObserverMode():
		if not self.wndCharacter.IsShow():
			self.OpenCharacterWindowWithState(state)
		else:
			if state == self.wndCharacter.GetState():
				self.wndCharacter.OverOutItem()
				if app.ENABLE_DETALII_RESCRISE:
					self.wndCharacter.Close()
				else:
					self.wndCharacter.Hide()
			else:
				self.wndCharacter.SetState(state)


# interfacemodule.py:1699 Interface.OpenCharacterWindowWithState
func OpenCharacterWindowWithState(state):
	if not player.IsObserverMode():
		self.wndCharacter.SetState(state)
		self.wndCharacter.Show()
		self.wndCharacter.SetTop()


# interfacemodule.py:1705 Interface.ToggleCharacterWindowStatusPage
func ToggleCharacterWindowStatusPage():
	self.ToggleCharacterWindow("STATUS")


# interfacemodule.py:1708 Interface.ToggleInventoryWindow
func ToggleInventoryWindow():
	if not player.IsObserverMode():
		if not self.wndInventory.IsShow():
			self.wndInventory.Show()
			self.wndInventory.SetTop()
		else:
			self.wndInventory.OverOutItem()
			self.wndInventory.Close()


# interfacemodule.py:1717 Interface.ToggleExpandedButton
func ToggleExpandedButton():
	if not player.IsObserverMode():
		if not self.wndExpandedTaskBar.IsShow():
			self.wndExpandedTaskBar.Show()
			self.wndExpandedTaskBar.SetTop()
		else:
			self.wndExpandedTaskBar.Close()


# interfacemodule.py:1725 Interface.ToggleExpandedMoneyButton
func ToggleExpandedMoneyButton():
	if not self.wndExpandedMoneyTaskBar.IsShow():
		self.wndExpandedMoneyTaskBar.Show()
		self.wndExpandedMoneyTaskBar.SetTop()
	else:
		self.wndExpandedMoneyTaskBar.Close()


# interfacemodule.py:1731 Interface.DragonSoulActivate
func DragonSoulActivate(deck):
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		self.wndDragonSoul.ActivateDragonSoulByExtern(deck)


# interfacemodule.py:1735 Interface.DragonSoulDeactivate
func DragonSoulDeactivate():
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		self.wndDragonSoul.DeactivateDragonSoul()


# interfacemodule.py:1739 Interface.Highligt_Item
func Highligt_Item(inven_type, inven_pos):
	if player.DRAGON_SOUL_INVENTORY == inven_type:
		if app.ENABLE_DRAGON_SOUL_SYSTEM:
			self.wndDragonSoul.HighlightSlot(inven_pos)
	elif player.INVENTORY == inven_type:
		if app.BL_ENABLE_PICKUP_ITEM_EFFECT:
			self.wndInventory.HighlightSlot(inven_pos)


# interfacemodule.py:1747 Interface.DragonSoulGiveQuilification
func DragonSoulGiveQuilification():
	self.DRAGON_SOUL_IS_QUALIFIED = true


# interfacemodule.py:1750 Interface.ToggleDragonSoulWindow
func ToggleDragonSoulWindow():
	if not player.IsObserverMode():
		if app.ENABLE_DRAGON_SOUL_SYSTEM:
			if not self.wndDragonSoul.IsShow():
				if self.DRAGON_SOUL_IS_QUALIFIED:
					self.wndDragonSoul.Show()
				else:
					self.wndPopupDialog.SetText(localeInfo.Get("DRAGON_SOUL_UNQUALIFIED"))
					self.wndPopupDialog.Open()


# interfacemodule.py:1767 Interface.ToggleDragonSoulWindowWithNoInfo
func ToggleDragonSoulWindowWithNoInfo():
	if not player.IsObserverMode():
		if app.ENABLE_DRAGON_SOUL_SYSTEM:
			if not self.wndDragonSoul.IsShow():
				if self.DRAGON_SOUL_IS_QUALIFIED:
					self.wndDragonSoul.Show()
			else:
				self.wndDragonSoul.Close()


# interfacemodule.py:1776 Interface.FailDragonSoulRefine
func FailDragonSoulRefine(reason, inven_type, inven_pos):
	if not player.IsObserverMode():
		if app.ENABLE_DRAGON_SOUL_SYSTEM:
			if self.wndDragonSoulRefine.IsShow():
				self.wndDragonSoulRefine.RefineFail(reason, inven_type, inven_pos)


# interfacemodule.py:1782 Interface.SucceedDragonSoulRefine
func SucceedDragonSoulRefine(inven_type, inven_pos):
	if not player.IsObserverMode():
		if app.ENABLE_DRAGON_SOUL_SYSTEM:
			if self.wndDragonSoulRefine.IsShow():
				self.wndDragonSoulRefine.RefineSucceed(inven_type, inven_pos)


# interfacemodule.py:1788 Interface.OpenDragonSoulRefineWindow
func OpenDragonSoulRefineWindow():
	if not player.IsObserverMode():
		if app.ENABLE_DRAGON_SOUL_SYSTEM:
			if not self.wndDragonSoulRefine.IsShow():
				self.wndDragonSoulRefine.Show()
				if null != self.wndDragonSoul:
					if not self.wndDragonSoul.IsShow():
						self.wndDragonSoul.Show()


# interfacemodule.py:1797 Interface.CloseDragonSoulRefineWindow
func CloseDragonSoulRefineWindow():
	if not player.IsObserverMode():
		if app.ENABLE_DRAGON_SOUL_SYSTEM:
			if self.wndDragonSoulRefine.IsShow():
				if self.wndDragonSoulRefine != null:
					self.wndDragonSoulRefine.Close()


# interfacemodule.py:1803 Interface.ToggleGuildWindow
func ToggleGuildWindow():
	if not self.wndGuild.IsShow():
		if self.wndGuild.CanOpen():
			self.wndGuild.Open()
		else:
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("GUILD_YOU_DO_NOT_JOIN"))
	else:
		self.wndGuild.OverOutItem()
		self.wndGuild.Hide()


# interfacemodule.py:1813 Interface.ToggleChatLogWindow
func ToggleChatLogWindow():
	if self.wndChatLog.IsShow():
		self.wndChatLog.Hide()
	else:
		self.wndChatLog.Show()


# interfacemodule.py:1820 Interface.ToggleSwitchbotWindow
func ToggleSwitchbotWindow():
	if self.wndSwitchbot.IsShow():
		self.wndSwitchbot.Close()
	else:
		self.wndSwitchbot.Open()


# interfacemodule.py:1825 Interface.RefreshSwitchbotWindow
func RefreshSwitchbotWindow():
	if self.wndSwitchbot and self.wndSwitchbot.IsShow():
		if self.wndSwitchbot != null:
			self.wndSwitchbot.RefreshSwitchbotWindow()


# interfacemodule.py:1828 Interface.RefreshSwitchbotItem
func RefreshSwitchbotItem(slot):
	if self.wndSwitchbot and self.wndSwitchbot.IsShow():
		if self.wndSwitchbot != null:
			self.wndSwitchbot.RefreshSwitchbotItem(slot)


# interfacemodule.py:1831 Interface.CheckGameButton
func CheckGameButton():
	if self.wndGameButton:
		self.wndGameButton.CheckGameButton()


# interfacemodule.py:1835 Interface.__OnClickStatusPlusButton
func __OnClickStatusPlusButton():
	self.ToggleCharacterWindow("STATUS")


# interfacemodule.py:1838 Interface.__OnClickSkillPlusButton
func __OnClickSkillPlusButton():
	self.ToggleCharacterWindow("SKILL")


# interfacemodule.py:1841 Interface.__OnClickQuestButton
func __OnClickQuestButton():
	self.ToggleCharacterWindow("QUEST")


# interfacemodule.py:1846 Interface.__OnClickBuildButton
func __OnClickBuildButton():
	self.BUILD_OpenWindow()


# Defect (ADR-0008): client/root/game.py:568 calls self.interface.OpenHelpWindow(), omitted in interfacemodule.py.
func OpenHelpWindow():
	if self.wndUICurtain != null:
		self.wndUICurtain.Show()
	if self.wndHelp != null:
		self.wndHelp.Open()


# interfacemodule.py:1851 Interface.CloseHelpWindow
func CloseHelpWindow():
	if self.wndUICurtain != null:
		self.wndUICurtain.Hide()
	if self.wndHelp != null:
		self.wndHelp.Close()


# interfacemodule.py:1855 Interface.OpenMeleyRanking
func OpenMeleyRanking():
	self.wndMeleyRanking.Open()


# interfacemodule.py:1857 Interface.RankMeleyRanking
func RankMeleyRanking(line, name, members, time):
	self.wndMeleyRanking.AddRank(line, name, members, time)


# interfacemodule.py:1859 Interface.OpenWebWindow
func OpenWebWindow(url):
	self.wndWeb.Open(url)
	self.wndChat.CloseChat()


# interfacemodule.py:1865 Interface.BINARY_CUBE_RENEWAL_OPEN
func BINARY_CUBE_RENEWAL_OPEN():
	self.wndCubeRenewal.Show()


# interfacemodule.py:1867 Interface.CloseWbWindow
func CloseWbWindow():
	if self.wndWeb != null:
		self.wndWeb.Close()


# interfacemodule.py:1870 Interface.OpenCardsInfoWindow
func OpenCardsInfoWindow():
	self.wndCardsInfo.Open()


# interfacemodule.py:1872 Interface.OpenWorldBossInfoWindow
func OpenWorldBossInfoWindow():
	self.wndWorldBossInfo.Open()


# interfacemodule.py:1875 Interface.OpenCardsWindow
func OpenCardsWindow(safemode):
	self.wndCards.Open(safemode)


# interfacemodule.py:1878 Interface.UpdateCardsInfo
func UpdateCardsInfo(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, hand_4, hand_4_v, hand_5, hand_5_v, cards_left, points):
	self.wndCards.UpdateCardsInfo(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, hand_4, hand_4_v, hand_5, hand_5_v, cards_left, points)


# interfacemodule.py:1881 Interface.UpdateCardsFieldInfo
func UpdateCardsFieldInfo(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, points):
	self.wndCards.UpdateCardsFieldInfo(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, points)


# interfacemodule.py:1884 Interface.CardsPutReward
func CardsPutReward(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, points):
	self.wndCards.CardsPutReward(hand_1, hand_1_v, hand_2, hand_2_v, hand_3, hand_3_v, points)


# interfacemodule.py:1887 Interface.CardsShowIcon
func CardsShowIcon():
	self.wndCardsIcon.Show()


# interfacemodule.py:1892 Interface.OpenGuiGaya
func OpenGuiGaya():
	self.wndGayaG.Open()


# interfacemodule.py:1895 Interface.GayaCheck
func GayaCheck():
	self.wndGayaG.SucceedGaya()


# interfacemodule.py:1898 Interface.OpenGuiGayaMarket
func OpenGuiGayaMarket():
	self.wndGayaM.Open()


# interfacemodule.py:1901 Interface.GayaMarketItems
func GayaMarketItems(vnums, gaya, count):
	self.wndGayaM.Information(vnums,gaya,count)
	self.wndGayaM.LoadInformation()


# interfacemodule.py:1905 Interface.GayaMarketSlotsDesblock
func GayaMarketSlotsDesblock(slot0, slot1, slot2, slot3, slot4, slot5):
	self.wndGayaM.SlotsDesblock(slot0,slot1,slot2,slot3,slot4,slot5)


# interfacemodule.py:1908 Interface.GayaMarketClear
func GayaMarketClear():
	self.wndGayaM.Clear()


# interfacemodule.py:1911 Interface.GayaTime
func GayaTime(time):
	self.wndGayaM.Time(time)


# interfacemodule.py:1916 Interface.ActSash
func ActSash(iAct, bWindow):
	if iAct == 1:
		if bWindow == true:
			if not self.wndSashCombine.IsOpened():
				self.wndSashCombine.Open()
			if not self.wndInventory.IsShow():
				self.wndInventory.Show()
		else:
			if not self.wndSashAbsorption.IsOpened():
				self.wndSashAbsorption.Open()
			if not self.wndInventory.IsShow():
				self.wndInventory.Show()
		self.wndInventory.RefreshBagSlotWindow()
	elif iAct == 2:
		if bWindow == true:
			if self.wndSashCombine.IsOpened():
				self.wndSashCombine.Close()
		else:
			if self.wndSashAbsorption.IsOpened():
				self.wndSashAbsorption.Close()
		self.wndInventory.RefreshBagSlotWindow()
	elif iAct == 3 or iAct == 4:
		if bWindow == true:
			if self.wndSashCombine.IsOpened():
				self.wndSashCombine.Refresh(iAct)
		else:
			if self.wndSashAbsorption.IsOpened():
				self.wndSashAbsorption.Refresh(iAct)
		self.wndInventory.RefreshBagSlotWindow()


# interfacemodule.py:1945 Interface.ActChangeLook
func ActChangeLook(iAct):
	if iAct == 1:
		if not self.wndChangeLook.IsOpened():
			self.wndChangeLook.Open()
		if not self.wndInventory.IsShow():
			self.wndInventory.Show()
		self.wndInventory.RefreshBagSlotWindow()
	elif iAct == 2:
		if self.wndChangeLook.IsOpened():
			self.wndChangeLook.Close()
		self.wndInventory.RefreshBagSlotWindow()
	elif iAct == 3 or iAct == 4:
		if self.wndChangeLook.IsOpened():
			self.wndChangeLook.Refresh()
		self.wndInventory.RefreshBagSlotWindow()


# interfacemodule.py:1960 Interface.OpenCubeWindow
func OpenCubeWindow():
	self.wndCube.Open()
	if not self.wndInventory.IsShow():
		self.wndInventory.Show()


# interfacemodule.py:1966 Interface.ShowBoardEvent
func ShowBoardEvent():
	self.wndeveniment.Show()


# interfacemodule.py:1969 Interface.UpdateCubeInfo
func UpdateCubeInfo(gold, itemVnum, count):
	self.wndCube.UpdateInfo(gold, itemVnum, count)


# interfacemodule.py:1972 Interface.CloseCubeWindow
func CloseCubeWindow():
	if self.wndCube != null:
		self.wndCube.Close()


# interfacemodule.py:1975 Interface.FailedCubeWork
func FailedCubeWork():
	self.wndCube.Refresh()


# interfacemodule.py:1978 Interface.SucceedCubeWork
func SucceedCubeWork(itemVnum, count):
	self.wndCube.Clear()
	print("ĹĄďż˝ďż˝ ďż˝ďż˝ďż˝ďż˝ ďż˝ďż˝ďż˝ďż˝! [%d:%d]" % [itemVnum, count])
	if 0:
		self.wndCubeResult.callv("SetPosition", self.wndCube.GetGlobalPosition())
		self.wndCubeResult.SetCubeResultItem(itemVnum, count)
		self.wndCubeResult.Open()
		self.wndCubeResult.SetTop()


# interfacemodule.py:1989 Interface.__HideWindows
func __HideWindows():
	var hideWindows = [self.wndTaskBar, self.wndCharacter, self.wndInventory, self.wndMiniMap, self.wndGuild, self.wndMessenger, self.wndChat, self.wndParty, self.wndGameButton]
	if self.wndEnergyBar:
		hideWindows.append(self.wndEnergyBar)
	if app.ENABLE_MINI_GAME:
		if self.wndMiniGame:
			hideWindows.append(self.wndMiniGame)
	if self.wndExpandedTaskBar:
		hideWindows.append(self.wndExpandedTaskBar)
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		hideWindows.append_array([self.wndPrivateShopPanel, self.wndPrivateShopSearch])
	if app.ENABLE_REFINE_ELEMENT:
		if self.dlgRefineElement:
			hideWindows.append(self.dlgRefineElement)
		if self.dlgRefineElementChange:
			hideWindows.append(self.dlgRefineElementChange)
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		hideWindows.append_array([self.wndDragonSoul, self.wndDragonSoulRefine])
	if constInfo.ENABLE_EXPANDED_MONEY_TASKBAR:
		if self.wndExpandedMoneyTaskBar:
			hideWindows.append(self.wndExpandedMoneyTaskBar)
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		if self.wndDragonSoulChangeAttr:
			hideWindows.append(self.wndDragonSoulChangeAttr)
	if app.ENABLE_ATTR_6TH_7TH:
		if self.wndAttr67Add:
			hideWindows.append(self.wndAttr67Add)
	if app.ENABLE_SWITCHBOT and self.wndSwitchbot:
		hideWindows.append(self.wndSwitchbot)
	if self.wndCasketPreview:
		hideWindows.append(self.wndCasketPreview)
	if app.ENABLE_DAILY_GIFT_SYSTEM and self.wndDailyGift:
		hideWindows.append(self.wndDailyGift)
	if app.ENABLE_BIOLOGIST_RENEWAL_SYSTEM and self.wndBiologistWindow:
		hideWindows.append(self.wndBiologistWindow)
	if app.ENABLE_CUSTOM_INVENTORY:
		if self.wndCustomInventory:
			hideWindows.append(self.wndCustomInventory)
	if app.ENABLE_PREMIUM_PLAYERS:
		if self.wndPremiumPlayers:
			hideWindows.append(self.wndPremiumPlayers)
		if self.wndPremiumPlayersRanking:
			hideWindows.append(self.wndPremiumPlayersRanking)
	if app.ENABLE_SHAMAN_SYSTEM and self.wndShamanWindow:
		hideWindows.append(self.wndShamanWindow)
	hideWindows = _filter(func(x): return x.IsShow(), hideWindows)
	_map(func(x): return x.Hide(), hideWindows)
	self.HideAllQuestButton()
	self.HideAllWhisperButton()
	if self.wndChat.IsEditMode():
		self.wndChat.CloseChat()
	return hideWindows


# interfacemodule.py:2076 Interface.__ShowWindows
func __ShowWindows(wnds):
	_map(func(x): return x.Show(), wnds)
	if not interfaceModule.IsQBHide:
		self.ShowAllQuestButton()
	else:
		self.HideAllQuestButton()
	self.ShowAllWhisperButton()


# interfacemodule.py:2087 Interface.BINARY_OpenAtlasWindow
func BINARY_OpenAtlasWindow():
	if self.wndMiniMap:
		self.wndMiniMap.ShowAtlas()


# interfacemodule.py:2091 Interface.BINARY_SetObserverMode
func BINARY_SetObserverMode(flag):
	self.wndGameButton.SetObserverMode(flag)


# interfacemodule.py:2095 Interface.BINARY_OpenSelectItemWindow
func BINARY_OpenSelectItemWindow():
	self.wndItemSelect.Open()


# interfacemodule.py:2102 Interface.OpenPrivateShopInputNameDialog
func OpenPrivateShopInputNameDialog():
	if app.ENABLE_AURA_SYSTEM:
		if self.wndAura and self.wndAura.IsShow():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("AURA_OPEN_OTHER_WINDOW"))
			return
	var inputDialog = uiCommon.InputDialog.new()
	inputDialog.SetTitle(localeInfo.Get("PRIVATE_SHOP_INPUT_NAME_DIALOG_TITLE"))
	inputDialog.SetMaxLength(32)
	inputDialog.SetAcceptEvent(self.OpenPrivateShopBuilder)
	inputDialog.SetCancelEvent(self.ClosePrivateShopInputNameDialog)
	inputDialog.Open()
	self.inputDialog = inputDialog


# interfacemodule.py:2120 Interface.ClosePrivateShopInputNameDialog
func ClosePrivateShopInputNameDialog():
	self.inputDialog = null
	return true


# interfacemodule.py:2124 Interface.OpenPrivateShopBuilder
func OpenPrivateShopBuilder():
	if app.ENABLE_AURA_SYSTEM:
		if self.wndAura and self.wndAura.IsShow():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("AURA_OPEN_OTHER_WINDOW"))
			return
	if not self.inputDialog:
		return true
	if not _len(self.inputDialog.GetText()):
		return true
	self.privateShopBuilder.Open(self.inputDialog.GetText())
	self.ClosePrivateShopInputNameDialog()
	return true


# interfacemodule.py:2141 Interface.AppearPrivateShop
func AppearPrivateShop(vid, text):
	var board = uiPrivateShopBuilder.PrivateShopAdvertisementBoard.new()
	board.Open(vid, text)
	self.privateShopAdvertisementBoardDict[vid] = board


# interfacemodule.py:2148 Interface.DisappearPrivateShop
func DisappearPrivateShop(vid):
	if not self.privateShopAdvertisementBoardDict.has(vid):
		return
	self.privateShopAdvertisementBoardDict.erase(vid)
	uiPrivateShopBuilder.DeleteADBoard(vid)


# interfacemodule.py:2159 Interface.OpenEquipmentDialog
func OpenEquipmentDialog(vid):
	if self.equipmentDialogDict.has(vid):
		self.equipmentDialogDict[vid].Destroy()
		self.CloseEquipmentDialog(vid)
	var dlg = uiEquipmentDialog.EquipmentDialog.new()
	dlg.SetItemToolTip(self.tooltipItem)
	dlg.SetCloseEvent(self.CloseEquipmentDialog)
	dlg.Open(vid)
	self.equipmentDialogDict[vid] = dlg


# interfacemodule.py:2171 Interface.SetEquipmentDialogItem
func SetEquipmentDialogItem(vid, slotIndex, vnum, count, transmutation, elementrefine):
	if not vid in self.equipmentDialogDict:
		return
	self.equipmentDialogDict[vid].SetEquipmentDialogItem(slotIndex, vnum, count, transmutation, elementrefine)


# interfacemodule.py:2177 Interface.SetEquipmentDialogSocket
func SetEquipmentDialogSocket(vid, slotIndex, socketIndex, value):
	if not vid in self.equipmentDialogDict:
		return
	self.equipmentDialogDict[vid].SetEquipmentDialogSocket(slotIndex, socketIndex, value)


# interfacemodule.py:2182 Interface.SetEquipmentDialogAttr
func SetEquipmentDialogAttr(vid, slotIndex, attrIndex, type, value):
	if not vid in self.equipmentDialogDict:
		return
	self.equipmentDialogDict[vid].SetEquipmentDialogAttr(slotIndex, attrIndex, type, value)


# interfacemodule.py:2187 Interface.CloseEquipmentDialog
func CloseEquipmentDialog(vid):
	if not vid in self.equipmentDialogDict:
		return
	self.equipmentDialogDict.erase(vid)


# interfacemodule.py:2196 Interface.BINARY_ClearQuest
func BINARY_ClearQuest(index):
	var btn = self.__FindQuestButton(index)
	if not UiUtil.eq(0, btn):
		self.__DestroyQuestButton(btn)


# interfacemodule.py:2201 Interface.RecvQuest
func RecvQuest(index, name):
	self.BINARY_RecvQuest(index, name, "file", localeInfo.GetLetterImageName())


# interfacemodule.py:2206 Interface.BINARY_RecvQuest
func BINARY_RecvQuest(index, name, iconType, iconName):
	var buttonImageFileName
	var btn = self.__FindQuestButton(index)
	if not UiUtil.eq(0, btn):
		self.__DestroyQuestButton(btn)
	btn = uiWhisper.WhisperButton.new()
	if "item"==iconType:
		item.SelectItem(int(iconName))
		buttonImageFileName = item.GetIconImageFileName()
	else:
		buttonImageFileName = iconName
	if iconName and not (iconType in ["item", "file"]):
		btn.SetUpVisual("d:/ymir work/ui/game/quest/questicon/%s" % [iconName.replace("open", "close")])
		btn.SetOverVisual("d:/ymir work/ui/game/quest/questicon/%s" % [iconName])
		btn.SetDownVisual("d:/ymir work/ui/game/quest/questicon/%s" % [iconName])
	else:
		if localeInfo.IsEUROPE():
			btn.SetUpVisual(localeInfo.GetLetterCloseImageName())
			btn.SetOverVisual(localeInfo.GetLetterOpenImageName())
			btn.SetDownVisual(localeInfo.GetLetterOpenImageName())
		else:
			btn.SetUpVisual(buttonImageFileName)
			btn.SetOverVisual(buttonImageFileName)
			btn.SetDownVisual(buttonImageFileName)
			btn.Flash()
	if not app.ENABLE_QUEST_RENEWAL:
		if localeInfo.IsARABIC():
			btn.SetToolTipText(name, -20, 35)
			btn.ToolTipText.SetHorizontalAlignRight()
		else:
			btn.SetToolTipText(name, -20, 35)
			btn.ToolTipText.SetHorizontalAlignLeft()
		btn.SetEvent(self.__StartQuest, btn)
		btn.Show()
	else:
		btn.SetEvent(self.__StartQuest, btn)
	btn.index = index
	btn.name = name
	self.questButtonList.insert(0, btn)
	self.__ArrangeQuestButton()


# interfacemodule.py:2258 Interface.__ArrangeQuestButton
func __ArrangeQuestButton():
	var xPos
	var screenWidth = wndMgr.GetScreenWidth()
	var screenHeight = wndMgr.GetScreenHeight()
	if self.wndParty.IsShow():
		xPos = 100 + 30
	else:
		xPos = 20
	if localeInfo.IsARABIC():
		xPos = xPos + 15
	var yPos = 170 * screenHeight / 600
	var yCount = (screenHeight - 330) / 63
	var count = 0
	for btn in self.questButtonList:
		if app.ENABLE_QUEST_RENEWAL:
			btn.SetToolTipText(str(_len(self.questButtonList)))
			btn.ToolTipText.SetHorizontalAlignCenter()
		btn.SetPosition(xPos + (int(count/yCount) * 100), yPos + (count%yCount * 63))
		count += 1
		if interfaceModule.IsQBHide:
			btn.Hide()
		else:
			if app.ENABLE_QUEST_RENEWAL and count > 0:
				btn.Hide()
			else:
				btn.Show()


# interfacemodule.py:2293 Interface.__StartQuest
func __StartQuest(btn):
	if app.ENABLE_QUEST_RENEWAL:
		self.__OnClickQuestButton()
		self.HideAllQuestButton()
	else:
		event.QuestButtonClick(btn.index)
		self.__DestroyQuestButton(btn)


# interfacemodule.py:2301 Interface.__FindQuestButton
func __FindQuestButton(index):
	for btn in self.questButtonList:
		if btn.index == index:
			return btn
	return 0


# interfacemodule.py:2308 Interface.__DestroyQuestButton
func __DestroyQuestButton(btn):
	btn.SetEvent(0)
	self.questButtonList.erase(btn)
	self.__ArrangeQuestButton()


# interfacemodule.py:2313 Interface.HideAllQuestButton
func HideAllQuestButton():
	for btn in self.questButtonList:
		btn.Hide()


# interfacemodule.py:2317 Interface.ShowAllQuestButton
func ShowAllQuestButton():
	for btn in self.questButtonList:
		btn.Show()
		if app.ENABLE_QUEST_RENEWAL:
			break


# interfacemodule.py:2328 Interface.__InitWhisper
func __InitWhisper():
	chat.InitWhisper(self)


# interfacemodule.py:2333 Interface.OpenWhisperDialogWithoutTarget
func OpenWhisperDialogWithoutTarget():
	var dlgWhisper
	if not self.dlgWhisperWithoutTarget:
		dlgWhisper = uiWhisper.WhisperDialog.new(self.MinimizeWhisperDialog, self.CloseWhisperDialog)
		dlgWhisper.BindInterface(self)
		dlgWhisper.LoadDialog()
		dlgWhisper.OpenWithoutTarget(self.RegisterTemporaryWhisperDialog)
		dlgWhisper.SetPosition(self.windowOpenPosition*30,self.windowOpenPosition*30)
		dlgWhisper.Show()
		self.dlgWhisperWithoutTarget = dlgWhisper
		self.windowOpenPosition = (self.windowOpenPosition+1) % 5
	else:
		self.dlgWhisperWithoutTarget.SetTop()
		self.dlgWhisperWithoutTarget.OpenWithoutTarget(self.RegisterTemporaryWhisperDialog)


# interfacemodule.py:2350 Interface.RegisterTemporaryWhisperDialog
func RegisterTemporaryWhisperDialog(name):
	var oldDialog
	if not self.dlgWhisperWithoutTarget:
		return
	var btn = self.__FindWhisperButton(name)
	if not UiUtil.eq(0, btn):
		self.__DestroyWhisperButton(btn)
	elif self.whisperDialogDict.has(name):
		oldDialog = self.whisperDialogDict[name]
		oldDialog.Destroy()
		self.whisperDialogDict.erase(name)
	self.whisperDialogDict[name] = self.dlgWhisperWithoutTarget
	self.dlgWhisperWithoutTarget.OpenWithTarget(name)
	self.dlgWhisperWithoutTarget = null
	self.__CheckGameMaster(name)


# interfacemodule.py:2370 Interface.RecieveWhisperDetails
func RecieveWhisperDetails(name, country):
	var btn
	if self.whisperDialogDict.has(name):
		self.whisperDialogDict[name].SetCountryFlag(country)
	else:
		btn = self.__FindWhisperButton(name)
		if not UiUtil.eq(0, btn):
			btn.countryID = country


# interfacemodule.py:2378 Interface.OpenWhisperDialog
func OpenWhisperDialog(name):
	var dlg
	var btn
	if not self.whisperDialogDict.has(name):
		dlg = self.__MakeWhisperDialog(name)
		dlg.OpenWithTarget(name)
		dlg.chatLine.SetFocus()
		dlg.Show()
		self.__CheckGameMaster(name)
		btn = self.__FindWhisperButton(name)
		if not UiUtil.eq(0, btn):
			self.__DestroyWhisperButton(btn)


# interfacemodule.py:2391 Interface.RecvWhisper
func RecvWhisper(name):
	var btn
	var dlg
	if not self.whisperDialogDict.has(name):
		btn = self.__FindWhisperButton(name)
		if UiUtil.eq(0, btn):
			btn = self.__MakeWhisperButton(name)
			btn.Flash()
			chat.AppendChat(chat.CHAT_TYPE_NOTICE, localeInfo.Get("RECEIVE_MESSAGE") % [name])
		else:
			btn.Flash()
	elif self.IsGameMasterName(name):
		dlg = self.whisperDialogDict[name]
		dlg.SetGameMasterLook()


# interfacemodule.py:2406 Interface.MakeWhisperButton
func MakeWhisperButton(name):
	self.__MakeWhisperButton(name)


# interfacemodule.py:2410 Interface.ShowWhisperDialog
func ShowWhisperDialog(btn):
	self.__MakeWhisperDialog(btn.name)
	var dlgWhisper = self.whisperDialogDict[btn.name]
	dlgWhisper.OpenWithTarget(btn.name)
	dlgWhisper.Show()
	self.__CheckGameMaster(btn.name)
	self.__DestroyWhisperButton(btn)


# interfacemodule.py:2426 Interface.MinimizeWhisperDialog
func MinimizeWhisperDialog(name):
	if not (name is int and name == 0):
		self.__MakeWhisperButton(name)
	self.CloseWhisperDialog(name)


# interfacemodule.py:2435 Interface.CloseWhisperDialog
func CloseWhisperDialog(name):
	if name is int and name == 0:
		if self.dlgWhisperWithoutTarget:
			if self.dlgWhisperWithoutTarget != null:
				self.dlgWhisperWithoutTarget.Destroy()
			self.dlgWhisperWithoutTarget = null
		return
	var dlgWhisper = self.whisperDialogDict[name]
	if dlgWhisper != null:
		dlgWhisper.Destroy()
	self.whisperDialogDict.erase(name)


# interfacemodule.py:2454 Interface.__ArrangeWhisperButton
func __ArrangeWhisperButton():
	var screenWidth = wndMgr.GetScreenWidth()
	var screenHeight = wndMgr.GetScreenHeight()
	var xPos = screenWidth - 70
	var yPos = 170 * screenHeight / 600
	var yCount = (screenHeight - 330) / 63
	var count = 0
	for button in self.whisperButtonList:
		button.SetPosition(xPos + (int(count/yCount) * -50), yPos + (count%yCount * 63))
		count += 1


# interfacemodule.py:2473 Interface.__FindWhisperButton
func __FindWhisperButton(name):
	for button in self.whisperButtonList:
		if button.name == name:
			return button
	return 0


# interfacemodule.py:2481 Interface.__MakeWhisperDialog
func __MakeWhisperDialog(name):
	var dlgWhisper = uiWhisper.WhisperDialog.new(self.MinimizeWhisperDialog, self.CloseWhisperDialog)
	if dlgWhisper != null:
		dlgWhisper.BindInterface(self)
	if dlgWhisper != null:
		dlgWhisper.LoadDialog()
	if dlgWhisper != null:
		dlgWhisper.SetPosition(self.windowOpenPosition*30,self.windowOpenPosition*30)
	self.whisperDialogDict[name] = dlgWhisper
	self.windowOpenPosition = (self.windowOpenPosition+1) % 5
	return dlgWhisper


# interfacemodule.py:2493 Interface.__MakeWhisperButton
func __MakeWhisperButton(name):
	var whisperButton = uiWhisper.WhisperButton.new()
	whisperButton.SetUpVisual("d:/ymir work/ui/game/windows/btn_mail_up.sub")
	whisperButton.SetOverVisual("d:/ymir work/ui/game/windows/btn_mail_up.sub")
	whisperButton.SetDownVisual("d:/ymir work/ui/game/windows/btn_mail_up.sub")
	if self.IsGameMasterName(name):
		whisperButton.SetToolTipTextWithColor(name, 0xffffa200)
	else:
		whisperButton.SetToolTipText(name)
	whisperButton.ToolTipText.SetHorizontalAlignCenter()
	whisperButton.SetEvent(self.ShowWhisperDialog, whisperButton)
	whisperButton.Show()
	whisperButton.name = name
	if self.whisperButtonList != null:
		self.whisperButtonList.insert(0, whisperButton)
	self.__ArrangeWhisperButton()
	return whisperButton


# interfacemodule.py:2512 Interface.__DestroyWhisperButton
func __DestroyWhisperButton(button):
	button.SetEvent(0)
	self.whisperButtonList.erase(button)
	self.__ArrangeWhisperButton()


# interfacemodule.py:2517 Interface.HideAllWhisperButton
func HideAllWhisperButton():
	for btn in self.whisperButtonList:
		btn.Hide()


# interfacemodule.py:2521 Interface.ShowAllWhisperButton
func ShowAllWhisperButton():
	for btn in self.whisperButtonList:
		btn.Show()


# interfacemodule.py:2525 Interface.__CheckGameMaster
func __CheckGameMaster(name):
	var dlg
	if not self.listGMName.has(name):
		return
	if self.whisperDialogDict.has(name):
		dlg = self.whisperDialogDict[name]
		dlg.SetGameMasterLook()


# interfacemodule.py:2532 Interface.RegisterGameMasterName
func RegisterGameMasterName(name):
	if self.listGMName.has(name):
		return
	self.listGMName[name] = "GM"


# interfacemodule.py:2537 Interface.IsGameMasterName
func IsGameMasterName(name):
	if self.listGMName.has(name):
		return true
	else:
		return false


# interfacemodule.py:2548 Interface.BUILD_OpenWindow
func BUILD_OpenWindow():
	self.wndGuildBuilding = uiGuild.BuildGuildBuildingWindow.new()
	self.wndGuildBuilding.Open()
	self.wndGuildBuilding.wnds = self.__HideWindows()
	self.wndGuildBuilding.SetCloseEvent(self.BUILD_CloseWindow)


# interfacemodule.py:2554 Interface.BUILD_CloseWindow
func BUILD_CloseWindow():
	self.__ShowWindows(self.wndGuildBuilding.wnds)
	self.wndGuildBuilding = null


# interfacemodule.py:2558 Interface.BUILD_OnUpdate
func BUILD_OnUpdate():
	var _tup_2564
	var x
	var y
	var z
	if not self.wndGuildBuilding:
		return
	if self.wndGuildBuilding.IsPositioningMode():
		_tup_2564 = background.GetPickingPoint()
		x = _tup_2564[0]
		y = _tup_2564[1]
		z = _tup_2564[2]
		self.wndGuildBuilding.SetBuildingPosition(x, y, z)


# interfacemodule.py:2567 Interface.BUILD_OnMouseLeftButtonDown
func BUILD_OnMouseLeftButtonDown():
	if not self.wndGuildBuilding:
		return
	if self.wndGuildBuilding.IsPositioningMode():
		self.wndGuildBuilding.SettleCurrentPosition()
		return true
	elif self.wndGuildBuilding.IsPreviewMode():
		pass
	else:
		return true
	return false


# interfacemodule.py:2582 Interface.BUILD_OnMouseLeftButtonUp
func BUILD_OnMouseLeftButtonUp():
	if not self.wndGuildBuilding:
		return
	if not self.wndGuildBuilding.IsPreviewMode():
		return true
	return false


# interfacemodule.py:2591 Interface.BULID_EnterGuildArea
func BULID_EnterGuildArea(areaID):
	var mainCharacterName = player.GetMainCharacterName()
	var masterName = guild.GetGuildMasterName()
	if mainCharacterName != masterName:
		return
	if areaID != player.GetGuildID():
		return
	self.wndGameButton.ShowBuildButton()


# interfacemodule.py:2605 Interface.BULID_ExitGuildArea
func BULID_ExitGuildArea(areaID):
	self.wndGameButton.HideBuildButton()


# interfacemodule.py:2608 Interface.MiniGameFishUse
func MiniGameFishUse(shape, useCount):
	if self.wndMiniGame:
		self.wndMiniGame.MiniGameFishUse(shape, useCount)


# interfacemodule.py:2611 Interface.MiniGameFishAdd
func MiniGameFishAdd(pos, shape):
	if self.wndMiniGame:
		self.wndMiniGame.MiniGameFishAdd(pos, shape)


# interfacemodule.py:2614 Interface.MiniGameFishReward
func MiniGameFishReward(vnum):
	if self.wndMiniGame:
		self.wndMiniGame.MiniGameFishReward(vnum)


# interfacemodule.py:2617 Interface.MiniGameFishCount
func MiniGameFishCount(count):
	if self.wndMiniGame:
		self.wndMiniGame.MiniGameFishCount(count)


# interfacemodule.py:2620 Interface.SetFishEventStatus
func SetFishEventStatus(isEnable):
	if isEnable:
		self.miniGameList.append( 1 )


# interfacemodule.py:2623 Interface.IntegrationEventBanner
func IntegrationEventBanner():
	# Python `True in self.miniGameList` matches int `1` (SetFishEventStatus) and WorldBoss enable (ADR-0008).
	if self.miniGameList.any(func(v): return bool(v)) or player.GetWorldBossEnable():
		if not self.wndMiniGame:
			self.wndMiniGame = uiMiniGame.MiniGameWindow.new()
			self.wndMiniGame.BindInterface(self)
			if app.ENABLE_FISH_EVENT:
				if self.tooltipItem:
					if self.wndMiniGame:
						self.wndMiniGame.SetItemToolTip(self.tooltipItem)
				if app.WJ_ENABLE_TRADABLE_ICON:
					if self.wndMiniGame:
						self.wndMiniGame.BindInterface(self)
					if self.wndInventory:
						if self.wndMiniGame:
							self.wndMiniGame.BindInventory(self.wndInventory)
		self.wndMiniGame.IntegrationMiniGame(true)
	else:
		if self.wndMiniGame:
			self.wndMiniGame.IntegrationMiniGame(false)


# interfacemodule.py:2644 Interface.IsEditLineFocus
func IsEditLineFocus():
	if self.ChatWindow.chatLine.IsFocus():
		return 1
	if self.ChatWindow.chatToLine.IsFocus():
		return 1
	return 0


# interfacemodule.py:2653 Interface.EmptyFunction
func EmptyFunction():
	pass


# interfacemodule.py:2657 Interface.GetInventoryPageIndex
func GetInventoryPageIndex():
	if self.wndInventory:
		return self.wndInventory.GetInventoryPageIndex()
	else:
		return -1


# interfacemodule.py:2663 Interface.SetOnTopWindow
func SetOnTopWindow(onTopWnd):
	self.onTopWindow = onTopWnd


# interfacemodule.py:2665 Interface.GetOnTopWindow
func GetOnTopWindow():
	return self.onTopWindow


# interfacemodule.py:2667 Interface.RefreshMarkInventoryBag
func RefreshMarkInventoryBag():
	if self.wndInventory != null:
		self.wndInventory.RefreshMarkSlots()


# interfacemodule.py:2669 Interface.RefreshServerInfo
func RefreshServerInfo():
	if self.wndMiniMap:
		if self.wndMiniMap != null:
			self.wndMiniMap.RefreshServerInfo()


# interfacemodule.py:2672 Interface.OpenAttr67AddDlg
func OpenAttr67AddDlg():
	if self.wndAttr67Add.IsShow():
		return
	self.wndAttr67Add.Show()


# interfacemodule.py:2676 Interface.RefreshVisibleCostume
func RefreshVisibleCostume():
	if self.wndInventory != null:
		self.wndInventory.RefreshVisibleCostume()


# interfacemodule.py:2678 Interface.OpenPremiumPlayers
func OpenPremiumPlayers():
	if not self.wndPremiumPlayers.IsShow():
		self.wndPremiumPlayers.Open()
	else:
		self.wndPremiumPlayers.Close()


# interfacemodule.py:2683 Interface.OpenPremiumPlayersRanking
func OpenPremiumPlayersRanking():
	if not self.wndPremiumPlayersRanking.IsShow():
		self.wndPremiumPlayersRanking.Open()
	else:
		self.wndPremiumPlayersRanking.Close()


# interfacemodule.py:2688 Interface.ListPremiumPlayers
func ListPremiumPlayers(byPos, szName):
	self.wndPremiumPlayersRanking.AddRank(byPos, szName)


# interfacemodule.py:2690 Interface.OpenBiologistWindow
func OpenBiologistWindow():
	if not self.wndBiologistWindow.IsShow():
		self.wndBiologistWindow.Open()
	else:
		self.wndBiologistWindow.Close()


# interfacemodule.py:2695 Interface.CloseBiologistWindow
func CloseBiologistWindow():
	if self.wndBiologistWindow:
		if self.wndBiologistWindow != null:
			self.wndBiologistWindow.Close()


# interfacemodule.py:2698 Interface.RefreshBiologistWindow
func RefreshBiologistWindow():
	if self.wndBiologistWindow:
		if self.wndBiologistWindow != null:
			self.wndBiologistWindow.Refresh()


# interfacemodule.py:2701 Interface.CreateSelectiveAffectWindow
func CreateSelectiveAffectWindow(arg):
	if self.wndBiologistWindow:
		self.wndBiologistWindow.CreateSelectiveAffect(arg)


# interfacemodule.py:2704 Interface.BiologistProvidesMaterialSuccesfully
func BiologistProvidesMaterialSuccesfully():
	if self.wndBiologistWindow:
		self.wndBiologistWindow.ProvidesMaterialSuccesfully()


# interfacemodule.py:2707 Interface.BiologistProvidesMaterialFailed
func BiologistProvidesMaterialFailed():
	if self.wndBiologistWindow:
		self.wndBiologistWindow.ProvidesMaterialFailed()


# interfacemodule.py:2710 Interface.OpenSkillSelectWindow
func OpenSkillSelectWindow(job):
	self.wndSkillSelect.Open(job)


# interfacemodule.py:2712 Interface.DungeonInfoQuestIdx
func DungeonInfoQuestIdx(questIdx):
	constInfo.dungeonInfoQuestIdx = int(questIdx)


# interfacemodule.py:2714 Interface.DungeonInfoQuestCMD
func DungeonInfoQuestCMD():
	net.SendQuestInputStringPacket(constInfo.dungeonInfoCMD)
	constInfo.dungeonInfoCMD = ""


# interfacemodule.py:2717 Interface.OpenDungeonInfo
func OpenDungeonInfo():
	if self.wndDungeonTrack != null:
		if self.wndDungeonTrack.IsShow():
			self.wndDungeonTrack.Close()
		else:
			self.wndDungeonTrack.Open()


# interfacemodule.py:2723 Interface.DungeonInfoCooldown
func DungeonInfoCooldown(clean, data):
	var dungeonInfo
	var dungeonList
	var dungeonSplitData
	var bossIdx
	var cooldown
	var dungeonData = uiDungeonTrack.dungeonData
	if int(clean):
		for mobIdx in dungeonData:
			dungeonInfo = dungeonData[mobIdx]
			dungeonInfo["server_cooldown"] = 0
			dungeonInfo["server_completed"] = 0
			dungeonInfo["server_fastest"] = 0
			dungeonInfo["server_damage"] = 0
			dungeonInfo["whisper_info"] = false
	if data != "" and data != "-":
		dungeonList = data.substr(0, _len(data)-1).split("#")
		for dungeonInfo_ in dungeonList:
			dungeonSplitData = dungeonInfo_.split("|")
			if _len(dungeonSplitData) == 5:
				bossIdx = int(dungeonSplitData[0])
				if dungeonData.has(bossIdx):
					if dungeonData[bossIdx]["server_cooldown"] != app.GetGlobalTimeStamp() + int(dungeonSplitData[1]):
						dungeonData[bossIdx]["whisper_info"] = false
					cooldown = int(dungeonSplitData[1])
					if cooldown < 0:
						cooldown = 0
					dungeonData[bossIdx]["server_cooldown"] = app.GetGlobalTimeStamp() + cooldown
					dungeonData[bossIdx]["server_completed"] = int(dungeonSplitData[2])
					dungeonData[bossIdx]["server_fastest"] = int(dungeonSplitData[3])
					dungeonData[bossIdx]["server_damage"] = int(dungeonSplitData[4])
	if self.wndDungeonManager == null:
		self.wndDungeonManager = uiDungeonTrack.DungeonManager.new()
	if self.wndDungeonTrack == null:
		self.wndDungeonTrack = uiDungeonTrack.DungeonTrack.new()
	self.wndDungeonTrack.Refresh()


# interfacemodule.py:2753 Interface.LoadServerData
func LoadServerData(mobIdx, rankIdx, cmd):
	if self.wndDungeonTrack != null:
		self.wndDungeonTrack.LoadServerData(int(mobIdx), int(rankIdx), cmd)


# interfacemodule.py:2756 Interface.OpenPrivateShopPanel
func OpenPrivateShopPanel():
	if self.wndPrivateShopPanel:
		self.wndPrivateShopPanel.Open()
	if not self.wndInventory.IsShow():
		self.wndInventory.Show()


# interfacemodule.py:2761 Interface.ClosePrivateShopPanel
func ClosePrivateShopPanel():
	if self.wndPrivateShopPanel:
		if self.wndPrivateShopPanel != null:
			self.wndPrivateShopPanel.Close(false)


# interfacemodule.py:2764 Interface.RefreshPrivateShopWindow
func RefreshPrivateShopWindow():
	if self.wndPrivateShopPanel:
		if self.wndPrivateShopPanel != null:
			self.wndPrivateShopPanel.Refresh()
		if self.wndPrivateShopPanel != null:
			self.wndPrivateShopPanel.RefreshWindow()


# interfacemodule.py:2768 Interface.TogglePrivateShopPanelWindow
func TogglePrivateShopPanelWindow():
	if not player.IsObserverMode():
		if not self.wndPrivateShopPanel.RequestOpen():
			self.wndPrivateShopPanel.Close()


# interfacemodule.py:2772 Interface.OpenPrivateShopSearch
func OpenPrivateShopSearch(mode):
	if self.wndPrivateShopSearch:
		self.wndPrivateShopSearch.Open(mode)


# interfacemodule.py:2775 Interface.PrivateShopSearchUpdate
func PrivateShopSearchUpdate(index, state):
	if self.wndPrivateShopSearch:
		self.wndPrivateShopSearch.UpdateResult(index, state)


# interfacemodule.py:2778 Interface.PrivateShopSearchRefresh
func PrivateShopSearchRefresh():
	if self.wndPrivateShopSearch:
		self.wndPrivateShopSearch.RefreshPage()


# interfacemodule.py:2781 Interface.AppendMarketItemPrice
func AppendMarketItemPrice(gold, cheque):
	if self.wndPrivateShopPanel and self.wndPrivateShopPanel.IsShow():
		self.wndPrivateShopPanel.AppendMarketItemPrice(gold, cheque)
	elif self.privateShopBuilder and self.privateShopBuilder.IsShow():
		self.privateShopBuilder.AppendMarketItemPrice(gold, cheque)


# interfacemodule.py:2786 Interface.AddPrivateShopTitleBoard
func AddPrivateShopTitleBoard(vid, text, type):
	var board = uiPrivateShop.PrivateShopTitleBoard.new(type)
	board.Open(vid, text)
	self.privateShopAdvertisementBoardDict[vid] = board


# interfacemodule.py:2790 Interface.RemovePrivateShopTitleBoard
func RemovePrivateShopTitleBoard(vid):
	if not self.privateShopAdvertisementBoardDict.has(vid):
		return
	self.privateShopAdvertisementBoardDict.erase(vid)
	uiPrivateShop.DeleteTitleBoard(vid)


# interfacemodule.py:2795 Interface.SetPrivateShopPremiumBuild
func SetPrivateShopPremiumBuild():
	if self.wndPrivateShopPanel:
		self.wndPrivateShopPanel.SetPremiumBuildMode()
		self.wndPrivateShopPanel.RefreshWindow()


# interfacemodule.py:2799 Interface.PrivateShopStateUpdate
func PrivateShopStateUpdate():
	if self.wndPrivateShopPanel:
		self.wndPrivateShopPanel.OnStateUpdate()


# interfacemodule.py:2802 Interface.WorldBossProcess
func WorldBossProcess(type, data):
	self.wndWorldBossInfo.WorldBossProcess(type, data)


# interfacemodule.py:2804 Interface.ToggleBattlePass
func ToggleBattlePass():
	self.wndBattlePass.Open()


# interfacemodule.py:2808 Interface.ToggleInGameEvent
func ToggleInGameEvent():
	if not player.IsObserverMode():
		if not self.wndEventOverview.IsShow():
			self.wndEventOverview.Open()
		else:
			self.wndEventOverview.Close()


# Defect (ADR-0008): client/root/game.py:420 binds F11 to interface.OpenEventCalendar(), which is
# missing in interfacemodule.py; delegate to ToggleInGameEvent() so F11 toggles wndEventOverview cleanly.
func OpenEventCalendar():
	self.ToggleInGameEvent()

# interfacemodule.py:2814 Interface.OpenInGameEvent
func OpenInGameEvent():
	if self.wndEventOverview:
		if not self.wndEventOverview.IsShow():
			self.wndEventOverview.Open()


# interfacemodule.py:2818 Interface.CloseInGameEvent
func CloseInGameEvent():
	if self.wndEventOverview:
		if self.wndEventOverview.IsShow():
			if self.wndEventOverview != null:
				self.wndEventOverview.Close()


# interfacemodule.py:2822 Interface.KingdomWarScore
func KingdomWarScore(score_shinsoo, score_chunjo, score_jinno):
	if self.wndEventOverview:
		self.wndEventOverview.KingdomWarScore(score_shinsoo, score_chunjo, score_jinno)


# interfacemodule.py:2825 Interface.RewardData
func RewardData(isGlobal, isNeedClean, commandText):
	if self.wndReward:
		self.wndReward.RewardData(int(isGlobal), int(isNeedClean), commandText)


# interfacemodule.py:2828 Interface.OpenRewardWindow
func OpenRewardWindow():
	if self.wndReward == null:
		self.wndReward = uiReward.RewardWindow.new()
	if self.wndReward.IsShow():
		self.wndReward.Close()
	else:
		self.wndReward.Open()
