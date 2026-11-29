class_name uiAura
## Port of `client/root/uiaura.py` (godot_client/PORTING.md).

const USE_AURA_WINDOW_LIMIT_RANGE: int = 1000 # uiaura.py:13


# uiaura.py:15 AuraWindow
class AuraWindow extends "res://ui/ui/script_window.gd":
	var auraRefineWindowType: int = 0
	var isLoaded: int = 0
	var toolTipItem = null
	var questionDialog = null
	var xAuraWindowStart = 0
	var yAuraWindowStart = 0
	var wndItem = null
	var AuraToolTip1 = null
	var AuraToolTip2 = null
	var AuraToolTip3 = null
	var AuraToolTip4 = null
	var AuraToolTip5 = null
	var AuraToolTip6 = null
	var _pendingAttachedSlotWindow: int = 0
	var _pendingAttachedSlotPos: int = 0
	var _pendingSelectedSlotPos: int = 0

	# uiaura.py:16 AuraWindow.__init__
	func _init() -> void:
		if not app.ENABLE_AURA_SYSTEM:
			push_error("AuraWindow: ENABLE_AURA_SYSTEM is disabled")
			return
		super()
		self.Initialize()

	# uiaura.py:25 AuraWindow.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uiaura.py:28 AuraWindow.Destroy
	func Destroy() -> void:
		self.ClearDictionary()
		if self.questionDialog:
			self.questionDialog.Close()
		self.Initialize()

	# uiaura.py:35 AuraWindow.Initialize
	func Initialize() -> void:
		self.auraRefineWindowType = player.AURA_WINDOW_TYPE_MAX
		self.isLoaded = 0
		self.toolTipItem = null
		self.questionDialog = null
		self.xAuraWindowStart = 0
		self.yAuraWindowStart = 0

	# uiaura.py:43 AuraWindow.__LoadWindow
	func __LoadWindow(winType: int) -> void:
		var pyScriptFileNames: Dictionary = {
			player.AURA_WINDOW_TYPE_ABSORB: "UIScript/AuraAbsorbWindow.py",
			player.AURA_WINDOW_TYPE_GROWTH: "UIScript/AuraRefineWindow.py",
			player.AURA_WINDOW_TYPE_EVOLVE: "UIScript/AuraRefineWindow.py",
		}
		var titleNames: Dictionary = {
			player.AURA_WINDOW_TYPE_ABSORB: str(localeInfo.Get("AURA_TITLE_ABSORB")),
			player.AURA_WINDOW_TYPE_GROWTH: str(localeInfo.Get("AURA_TITLE_GROWTH")),
			player.AURA_WINDOW_TYPE_EVOLVE: str(localeInfo.Get("AURA_TITLE_EVOLUTION")),
		}

		if pyScriptFileNames.has(winType):
			var pyScrLoader = ui.UILayoutLoader.new()
			pyScrLoader.LoadScriptFile(self, pyScriptFileNames[winType])
		else:
			push_error("AuraWindow.__LoadWindow.InvalidWindow[%d]" % winType)
			return

		var itemWnd = self.GetChild("AuraSlot")
		self.GetChild("CancelButton").SetEvent(self.Cancel)
		self.GetChild("AcceptButton").SetEvent(self.Accept)
		self.GetChild("TitleBar").SetCloseEvent(self.Cancel)
		self.GetChild("TitleName").SetText(titleNames[winType])

		self.AuraToolTip1 = self.GetChild2("AuraToolTip1")
		self.AuraToolTip2 = self.GetChild2("AuraToolTip2")
		self.AuraToolTip3 = self.GetChild2("AuraToolTip3")
		self.AuraToolTip4 = self.GetChild2("AuraToolTip4")
		self.AuraToolTip5 = self.GetChild2("AuraToolTip5")
		self.AuraToolTip6 = self.GetChild2("AuraToolTip6")

		itemWnd.SetOverInItemEvent(self.OverInItem)
		itemWnd.SetOverOutItemEvent(self.OverOutItem)
		itemWnd.SetUnselectItemSlotEvent(self.UseItemSlot)
		itemWnd.SetUseSlotEvent(self.UseItemSlot)
		itemWnd.SetSelectEmptySlotEvent(self.SelectEmptySlot)
		itemWnd.SetSelectItemSlotEvent(self.SelectItemSlot)
		itemWnd.Show()
		self.wndItem = itemWnd

	# uiaura.py:94 AuraWindow.ClearAuraLevelUpWindowToolTip
	func ClearAuraLevelUpWindowToolTip() -> void:
		if self.auraRefineWindowType == player.AURA_WINDOW_TYPE_GROWTH or self.auraRefineWindowType == player.AURA_WINDOW_TYPE_EVOLVE:
			if self.AuraToolTip1:
				self.AuraToolTip1.SetText("")
			if self.AuraToolTip2:
				self.AuraToolTip2.SetText("")
			if self.AuraToolTip3:
				self.AuraToolTip3.SetText("")
			if self.AuraToolTip4:
				self.AuraToolTip4.SetText("")
			if self.AuraToolTip5:
				self.AuraToolTip5.SetText("")
			if self.AuraToolTip6:
				self.AuraToolTip6.SetText("")

	# uiaura.py:103 AuraWindow.CloseWindow
	func CloseWindow() -> void:
		wndMgr.OnceIgnoreMouseLeftButtonUpEvent()

		if self.toolTipItem:
			self.toolTipItem.HideToolTip()
		if self.questionDialog:
			self.questionDialog.Close()

		self.ClearAuraLevelUpWindowToolTip()
		self.Hide()
		self.isLoaded = 0

	# uiaura.py:115 AuraWindow.Open
	func Open(winType: int) -> void:
		if self.isLoaded == 0:
			self.isLoaded = 1
			self.__LoadWindow(winType)
			self.auraRefineWindowType = winType
			self.SetCenterPosition()
			self.SetTop()
			self.Show()
			var pos = player.GetMainCharacterPosition()
			self.xAuraWindowStart = pos[0]
			self.yAuraWindowStart = pos[1]

	# uiaura.py:125 AuraWindow.Accept
	func Accept() -> void:
		if player.IsAuraRefineWindowEmpty():
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_ITEM_NEED_REGISTER")))
			return
		net.SendAuraRefineAccept(self.auraRefineWindowType)

	# uiaura.py:132 AuraWindow.Cancel
	func Cancel() -> void:
		net.SendAuraRefineCancel()

	# uiaura.py:135 AuraWindow.SetItemToolTip
	func SetItemToolTip(itemTooltip) -> void:
		self.toolTipItem = itemTooltip

	# uiaura.py:138 AuraWindow.__ShowToolTip
	func __ShowToolTip(slotIndex: int) -> void:
		if self.toolTipItem:
			self.toolTipItem.SetAuraWindowItem(slotIndex)

	# uiaura.py:142 AuraWindow.OverInItem
	func OverInItem(slotIndex: int) -> void:
		self.wndItem.SetUsableItem(false)
		self.__ShowToolTip(slotIndex)

	# uiaura.py:146 AuraWindow.OverOutItem
	func OverOutItem() -> void:
		self.wndItem.SetUsableItem(false)
		if self.toolTipItem:
			self.toolTipItem.HideToolTip()

	# uiaura.py:151 AuraWindow.SelectEmptySlot
	func SelectEmptySlot(selectedSlotPos: int) -> void:
		if selectedSlotPos == (player.AURA_SLOT_MAX - 1):
			return

		if mouseModule.mouseController.isAttached():
			var attachedSlotType = mouseModule.mouseController.GetAttachedType()
			var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
			var attachedSlotWindow = player.SlotTypeToInvenType(attachedSlotType)

			var itemVnum = player.GetItemIndex(attachedSlotWindow, attachedSlotPos)
			var itemType: int
			var itemSubType: int
			if app.ENABLE_EXTEND_INVEN_SYSTEM:
				itemType = player.GetItemTypeBySlot(attachedSlotWindow, attachedSlotPos)
				itemSubType = player.GetItemSubTypeBySlot(attachedSlotWindow, attachedSlotPos)
				if attachedSlotWindow == player.EQUIPMENT:
					chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_IMPOSSIBLE_EQUIPITEM")))
					return
			else:
				item.SelectItem(itemVnum)
				itemType = item.GetItemType()
				itemSubType = item.GetItemSubType()
				if attachedSlotPos >= player.EQUIPMENT_SLOT_START:
					chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_IMPOSSIBLE_EQUIPITEM")))
					return

			if player.SLOT_TYPE_AURA != attachedSlotType:
				if player.RESERVED_WINDOW == attachedSlotWindow:
					return

				var possablecheckin: bool = false
				var winType = player.GetAuraRefineWindowType()
				if winType == player.AURA_WINDOW_TYPE_ABSORB:
					if selectedSlotPos == player.AURA_SLOT_MAIN:
						if itemType == item.ITEM_TYPE_COSTUME:
							if itemSubType == item.COSTUME_TYPE_AURA:
								if player.GetItemMetinSocket(attachedSlotWindow, attachedSlotPos, player.ITEM_SOCKET_AURA_DRAIN_ITEM_VNUM) == 0:
									possablecheckin = true
								else:
									chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_IMPOSSIBLE_ABSORBITEM")))
									return
							else:
								chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_POSSIBLE_AURAITEM")))
								return
						else:
							chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_POSSIBLE_AURAITEM")))
							return
					elif selectedSlotPos == player.AURA_SLOT_SUB:
						if item.IsWeddingItem(itemVnum) == 1:
							chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_IMPOSSIBLE_ABSORBITEM")))
							return
						if itemType == item.ITEM_TYPE_ARMOR:
							if itemSubType in [item.ARMOR_SHIELD, item.ARMOR_WRIST, item.ARMOR_NECK, item.ARMOR_EAR]:
								if player.FindUsingAuraSlot(player.AURA_SLOT_MAIN) != player.NPOS():
									possablecheckin = true
								else:
									chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_POSSIBLE_REGISTER_AURAITEM")))
									return
							else:
								chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_IMPOSSIBLE_REFINEITEM")))
								return
						else:
							chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_IMPOSSIBLE_ABSORBITEM")))
							return

				elif winType == player.AURA_WINDOW_TYPE_GROWTH:
					if selectedSlotPos == player.AURA_SLOT_MAIN:
						if itemType == item.ITEM_TYPE_COSTUME:
							if itemSubType == item.COSTUME_TYPE_AURA:
								var socketLevelValue: int = int(player.GetItemMetinSocket(attachedSlotWindow, attachedSlotPos, player.ITEM_SOCKET_AURA_CURRENT_LEVEL))
								var curLevel: int = int(socketLevelValue / 100000) - 1000
								var curExp: int = socketLevelValue % 100000
								if curLevel >= player.AURA_MAX_LEVEL:
									chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_MAX_LEVEL")))
									return
								if curExp >= player.GetAuraRefineInfo(curLevel, player.AURA_REFINE_INFO_NEED_EXP):
									chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_IMPOSSIBLE_GROWTHITEM")))
									return
								possablecheckin = true
							else:
								chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_POSSIBLE_AURAITEM")))
								return
						else:
							chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_POSSIBLE_AURAITEM")))
							return
					elif selectedSlotPos == player.AURA_SLOT_SUB:
						if player.FindUsingAuraSlot(player.AURA_SLOT_MAIN) != player.NPOS():
							if itemType == item.ITEM_TYPE_RESOURCE:
								if itemSubType == item.RESOURCE_AURA:
									possablecheckin = true
								else:
									chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_POSSIBLE_AURARESOURCE")))
									return
							else:
								chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_POSSIBLE_AURARESOURCE")))
								return
						else:
							chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_POSSIBLE_REGISTER_AURAITEM")))
							return

				elif winType == player.AURA_WINDOW_TYPE_EVOLVE:
					if selectedSlotPos == player.AURA_SLOT_MAIN:
						if itemType == item.ITEM_TYPE_COSTUME:
							if itemSubType == item.COSTUME_TYPE_AURA:
								var socketLevelValue: int = int(player.GetItemMetinSocket(attachedSlotWindow, attachedSlotPos, player.ITEM_SOCKET_AURA_CURRENT_LEVEL))
								var curLevel: int = int(socketLevelValue / 100000) - 1000
								var curExp: int = socketLevelValue % 100000
								if curLevel >= player.AURA_MAX_LEVEL:
									chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_MAX_LEVEL")))
									return
								if curLevel != player.GetAuraRefineInfo(curLevel, player.AURA_REFINE_INFO_LEVEL_MAX) or curExp < player.GetAuraRefineInfo(curLevel, player.AURA_REFINE_INFO_NEED_EXP):
									chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_IMPOSSIBLE_EVOLUTION_ITEM")))
									return
								possablecheckin = true
							else:
								chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_POSSIBLE_AURAITEM")))
								return
						else:
							chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_POSSIBLE_AURAITEM")))
							return
					elif selectedSlotPos == player.AURA_SLOT_SUB:
						var cell = player.FindUsingAuraSlot(player.AURA_SLOT_MAIN)
						if cell != player.NPOS():
							var socketLevelValue: int = int(player.GetItemMetinSocket(cell[0], cell[1], player.ITEM_SOCKET_AURA_CURRENT_LEVEL))
							var curLevel: int = int(socketLevelValue / 100000) - 1000
							if itemVnum == player.GetAuraRefineInfo(curLevel, player.AURA_REFINE_INFO_MATERIAL_VNUM):
								if player.GetItemCount(attachedSlotWindow, attachedSlotPos) >= player.GetAuraRefineInfo(curLevel, player.AURA_REFINE_INFO_MATERIAL_COUNT):
									possablecheckin = true
								else:
									chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_IMPOSSIBLE_EVOLUTION_ITEMCOUNT")))
									return
							else:
								chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_IMPOSSIBLE_EVOLUTION_ITEM")))
								return
						else:
							chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("AURA_POSSIBLE_REGISTER_AURAITEM")))
							return

				# Defect: uiaura.py:296 mis-indented the check-in dispatch inside the EVOLVE branch instead of checking `possablecheckin`.
				if possablecheckin:
					if winType == player.AURA_WINDOW_TYPE_ABSORB:
						if selectedSlotPos == player.AURA_SLOT_SUB:
							var dlg = uiCommon.QuestionDialog.new()
							dlg.SetText(str(localeInfo.Get("AURA_NOTICE_DEL_ABSORDITEM")))
							dlg.SetAcceptEvent(self.OnAuraAcceptEvent)
							dlg.SetCancelEvent(self.OnAuraCloseEvent)
							dlg.Open()
							self._pendingAttachedSlotWindow = attachedSlotWindow
							self._pendingAttachedSlotPos = attachedSlotPos
							self._pendingSelectedSlotPos = selectedSlotPos
							self.questionDialog = dlg
						else:
							net.SendAuraRefineCheckIn(attachedSlotWindow, attachedSlotPos, player.AURA_REFINE, selectedSlotPos, self.auraRefineWindowType)
					elif winType == player.AURA_WINDOW_TYPE_GROWTH:
						net.SendAuraRefineCheckIn(attachedSlotWindow, attachedSlotPos, player.AURA_REFINE, selectedSlotPos, self.auraRefineWindowType)
					elif winType == player.AURA_WINDOW_TYPE_EVOLVE:
						net.SendAuraRefineCheckIn(attachedSlotWindow, attachedSlotPos, player.AURA_REFINE, selectedSlotPos, self.auraRefineWindowType)

					snd.PlaySound("sound/ui/drop.wav")

			mouseModule.mouseController.DeattachObject()

	# uiaura.py:320 AuraWindow.OnAuraAcceptEvent
	func OnAuraAcceptEvent() -> void:
		net.SendAuraRefineCheckIn(self._pendingAttachedSlotWindow, self._pendingAttachedSlotPos, player.AURA_REFINE, self._pendingSelectedSlotPos, self.auraRefineWindowType)
		if self.questionDialog:
			self.questionDialog.Close()
		self.questionDialog = null

	# uiaura.py:325 AuraWindow.OnAuraCloseEvent
	func OnAuraCloseEvent() -> void:
		if self.questionDialog:
			self.questionDialog.Close()
		self.questionDialog = null

	# uiaura.py:329 AuraWindow.UseItemSlot
	func UseItemSlot(selectedSlotPos: int) -> void:
		if selectedSlotPos == (player.AURA_SLOT_MAX - 1):
			return
		mouseModule.mouseController.DeattachObject()
		net.SendAuraRefineCheckOut(selectedSlotPos, self.auraRefineWindowType)

	# uiaura.py:336 AuraWindow.SelectItemSlot
	func SelectItemSlot(selectedSlotPos: int) -> void:
		if selectedSlotPos == (player.AURA_SLOT_MAX - 1):
			return

		if mouseModule.mouseController.isAttached():
			var attachedSlotType = mouseModule.mouseController.GetAttachedType()
			if app.ENABLE_EXTEND_INVEN_SYSTEM:
				# Defect (latent): `player.SLOT_TYPE_BELT_INVENTORY` is undefined in Reference client.
				var validSlotTypes = [player.SLOT_TYPE_INVENTORY, player.SLOT_TYPE_DRAGON_SOUL_INVENTORY]
				if attachedSlotType in validSlotTypes:
					snd.PlaySound("sound/ui/drop.wav")
			else:
				if player.SLOT_TYPE_INVENTORY == attachedSlotType:
					snd.PlaySound("sound/ui/drop.wav")
			mouseModule.mouseController.DeattachObject()
		else:
			var curCursorNum = app.GetCursor()
			if app.SELL == curCursorNum:
				chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("SAFEBOX_SELL_DISABLE_SAFEITEM")))
			elif app.BUY == curCursorNum:
				chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("SHOP_BUY_INFO")))
			else:
				var selectedItemID = player.GetAuraItemID(selectedSlotPos)
				mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_AURA, player.AURA_REFINE, selectedSlotPos, selectedItemID)
				snd.PlaySound("sound/ui/pick.wav")

	# uiaura.py:364 AuraWindow.RefreshAuraWindow
	func RefreshAuraWindow() -> void:
		var auraItemSize: int = int(player.GetAuraCurrentItemSlotCount())
		self.ClearAuraLevelUpWindowToolTip()
		for i in range(player.AURA_SLOT_MAX):
			self.wndItem.ClearSlot(i)
		for i in range(auraItemSize):
			var itemCount = player.GetAuraItemCount(i)
			if 1 == itemCount:
				itemCount = 0
			var auraVnum = player.GetAuraItemID(i)
			self.wndItem.SetItemSlot(i, auraVnum, itemCount)
			if self.auraRefineWindowType == player.AURA_WINDOW_TYPE_GROWTH:
				if i == player.AURA_SLOT_MAIN:
					if auraVnum != 0:
						var curLevel = player.GetAuraRefineInfoLevel(player.AURA_REFINE_INFO_SLOT_CURRENT)
						var curStep = player.GetAuraRefineInfo(curLevel, player.AURA_REFINE_INFO_STEP)
						var curDrainPct: float = 1.0 * float(curLevel) / 10.0
						var curExpPct = player.GetAuraRefineInfoExpPer(player.AURA_REFINE_INFO_SLOT_CURRENT)

						self.AuraToolTip1.SetText(str(localeInfo.Get("AURA_TOOLTIP_NOW")))
						self.AuraToolTip2.SetText(str(localeInfo.Get("AURA_TOOLTIP_LEVEL")) % [curLevel, curStep, curDrainPct])
						self.AuraToolTip3.SetText(str(localeInfo.Get("AURA_TOOLTIP_EXP")) % [curExpPct])

				if i == player.AURA_SLOT_SUB:
					if auraVnum != 0:
						var nextLevel = player.GetAuraRefineInfoLevel(player.AURA_REFINE_INFO_SLOT_NEXT)
						var nextStep = player.GetAuraRefineInfo(nextLevel, player.AURA_REFINE_INFO_STEP)
						var nextDrainPct: float = 1.0 * float(nextLevel) / 10.0
						var nextExpPct = player.GetAuraRefineInfoExpPer(player.AURA_REFINE_INFO_SLOT_NEXT)

						self.AuraToolTip4.SetText(str(localeInfo.Get("AURA_TOOLTIP_NEXT")))
						# Defect: uiaura.py:396 used `curStep` instead of `nextStep` (which was computed on line 391).
						self.AuraToolTip5.SetText(str(localeInfo.Get("AURA_TOOLTIP_LEVEL")) % [nextLevel, nextStep, nextDrainPct])
						self.AuraToolTip6.SetText(str(localeInfo.Get("AURA_TOOLTIP_EXP")) % [nextExpPct])

			if self.auraRefineWindowType == player.AURA_WINDOW_TYPE_EVOLVE:
				if i == player.AURA_SLOT_MAIN:
					if auraVnum != 0:
						var curLevel = player.GetAuraRefineInfoLevel(player.AURA_REFINE_INFO_SLOT_CURRENT)
						var needMaterialVnum = player.GetAuraRefineInfo(curLevel, player.AURA_REFINE_INFO_MATERIAL_VNUM)
						var needMaterialCount = player.GetAuraRefineInfo(curLevel, player.AURA_REFINE_INFO_MATERIAL_COUNT)
						var needGold = player.GetAuraRefineInfo(curLevel, player.AURA_REFINE_INFO_NEED_GOLD)
						var evolPer = player.GetAuraRefineInfo(curLevel, player.AURA_REFINE_INFO_EVOLVE_PCT)

						var nextLevel = player.GetAuraRefineInfoLevel(player.AURA_REFINE_INFO_SLOT_EVOLVED)
						var nextStep = player.GetAuraRefineInfo(nextLevel, player.AURA_REFINE_INFO_STEP)
						var nextDrainPct: float = 1.0 * float(nextLevel) / 10.0

						self.AuraToolTip1.SetText(str(localeInfo.Get("AURA_TOOLTIP_NEXT")))
						self.AuraToolTip2.SetText(str(localeInfo.Get("AURA_TOOLTIP_LEVEL")) % [nextLevel, nextStep, nextDrainPct])
						self.AuraToolTip3.SetText(str(localeInfo.Get("AURA_TOOLTIP_EVOLUTION_PER")) % [evolPer])

						self.AuraToolTip4.SetText(str(localeInfo.Get("AURA_TOOLTIP_RESOURCE")))
						self.AuraToolTip5.SetText(str(localeInfo.Get("AURA_TOOLTIP_RESOURCE_ITEM")) % [item.GetItemNameByVnum(needMaterialVnum), needMaterialCount])
						self.AuraToolTip6.SetText(str(localeInfo.Get("AURA_TOOLTIP_NEED_YANG")) % [needGold])

		self.wndItem.RefreshSlot()

	# uiaura.py:422 AuraWindow.OnUpdate
	func OnUpdate() -> void:
		var pos = player.GetMainCharacterPosition()
		if abs(pos[0] - self.xAuraWindowStart) > uiAura.USE_AURA_WINDOW_LIMIT_RANGE or abs(pos[1] - self.yAuraWindowStart) > uiAura.USE_AURA_WINDOW_LIMIT_RANGE:
			self.Cancel()

	# uiaura.py:427 AuraWindow.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		self.Cancel()
		return true
