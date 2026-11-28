import ui
import player
import mouseModule
import net
import app
import snd
import item
import chat
import uiCommon
import uiPrivateShopBuilder # Blocks on item move etc.
import localeInfo
import constInfo
import ime
import grp
import wndMgr
import systemSetting
import uisafebox
import uiToolTip
import chr

# if app.ENABLE_CHANGELOOK_SYSTEM:
	# import changelook

if app.ENABLE_SASH_SYSTEM:
	import uisash
	
ITEM_FLAG_APPLICABLE = 1 << 14

class CategoryButton(ui.RadioButton):
	def __init__(self, itemVnum):
		ui.RadioButton.__init__(self)
		self.SetSize(40, 29)
		
		item.SelectItem(itemVnum)
		
		self.itemImage = ui.ExpandedImageBox()
		self.itemImage.SetParent(self)
		self.itemImage.LoadImage(item.GetIconImageFileName())
		self.itemImage.SetWindowVerticalAlignCenter()
		self.itemImage.SetWindowHorizontalAlignCenter()
		self.itemImage.SetScale(0.75, 0.75)
		self.itemImage.SetPosition(0, 0)
		self.itemImage.AddFlag("not_pick")
		self.itemImage.Show()

	def __del__(self):
		ui.RadioButton.__del__(self)
		
		del self.itemImage	

class CustomInventoryWindow(ui.ScriptWindow):
	USE_TYPE_TUPLE = (
		"USE_CLEAN_SOCKET", 
		"USE_ADD_ATTRIBUTE", 
		"USE_ADD_ATTRIBUTE2", 
		"USE_ADD_ACCESSORY_SOCKET", 
		"USE_PUT_INTO_ACCESSORY_SOCKET", 
		"USE_PUT_INTO_BELT_SOCKET", 
		"USE_PUT_INTO_RING_SOCKET", 
		"USE_BIND",
		"USE_UNBIND",
		"USE_ADD_ATTRIBUTE_COSTUME"
	)
	
	WINDOW_NAMES = {
		0	:	"Books",
		1	:	"Stones",
		2	:	"Materials",
		3	:	"Chests",
		4	:	"Special Items",
		5	:	"Costumes",
		6	:	"Safebox",
		7	:	"ItemShop",
	}
	
	questionDialog = None
	tooltipItem = None
	dlgSplitItems = None
	wndInterface = None
	affectShower = None
	if app.ENABLE_SASH_SYSTEM:
		wndSashCombine = None
		wndSashAbsorption = None
	
	sellingSlotNumber = -1
	isLoaded = 0

	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.infoTooltip = uiToolTip.ToolTip()
		self.infoTooltip.ClearToolTip()

		self.gridDict = None
		
		# if app.ENABLE_EXTEND_INVEN_SYSTEM:
			# self.freeSlots = "000000000000"
		
		self.__LoadWindow()

	def __del__(self):
		ui.ScriptWindow.__del__(self)
 
	def Show(self):
		self.__LoadWindow()
		ui.ScriptWindow.Show(self)
		
	def BindInterfaceClass(self, interface):
		self.wndInterface = interface

	def __LoadWindow(self):
		if self.isLoaded == 1:
			return

		self.isLoaded = 1
 
		try:
			pyScrLoader = ui.PythonScriptLoader()
			pyScrLoader.LoadScriptFile(self, "UIScript/CustomInventoryWindow.py")

		except:
			import exception
			exception.Abort("CustomInventoryWindow.LoadWindow.LoadObject")

		try:
			self.GetChild("TitleBar").SetCloseEvent(ui.__mem_func__(self.Close))
			self.GetChild("SetItemsStorage").SetEvent(ui.__mem_func__(self.SetItems))
			
			wndItem = self.GetChild("ItemSlot")

			self.inventoryTab = []
			self.inventoryTab.append(self.GetChild("Inventory_Page_01"))
			self.inventoryTab.append(self.GetChild("Inventory_Page_02"))
			self.inventoryTab.append(self.GetChild("Inventory_Page_03"))
			self.inventoryTab.append(self.GetChild("Inventory_Page_04"))
		except:
			import exception
			exception.Abort("CustomInventoryWindow.LoadWindow.BindObject")

		## Item
		wndItem.SetSelectEmptySlotEvent(ui.__mem_func__(self.SelectEmptySlot))
		wndItem.SetSelectItemSlotEvent(ui.__mem_func__(self.SelectItemSlot))
		wndItem.SetUnselectItemSlotEvent(ui.__mem_func__(self.UseItemSlot))
		wndItem.SetUseSlotEvent(ui.__mem_func__(self.UseItemSlot))
		wndItem.SetOverInItemEvent(ui.__mem_func__(self.OverInItem))
		wndItem.SetOverOutItemEvent(ui.__mem_func__(self.OverOutItem))
		# wndItem.SetLockedSlotEvent(ui.__mem_func__(self.UnlockSlot))

		self.inventoryTab[0].SetEvent(lambda arg = 0 : self.SetInventoryPage(arg))
		self.inventoryTab[1].SetEvent(lambda arg = 1 : self.SetInventoryPage(arg))
		self.inventoryTab[2].SetEvent(lambda arg = 2 : self.SetInventoryPage(arg))
		self.inventoryTab[3].SetEvent(lambda arg = 3 : self.SetInventoryPage(arg))
		self.inventoryTab[0].Down()
		self.inventoryPageIndex = [0] * item.CUSTOM_INVENTORY_CATEGORY_NUM

		self.btnCategory = []
		categoryVnumList = [ 55012, 28000, 31007, 50129, 71027, 85001, 71009, 80016 ]
		for i in xrange(len(categoryVnumList)):
			tempCategory = CategoryButton(categoryVnumList[i])
			tempCategory.SetParent(self)
			if i < 4:
				tempCategory.SetPosition(10 + (i * 42), 352)
			else:
				tempCategory.SetPosition(10 + ((i - 4) * 42), 387)
			tempCategory.SetUpVisual("d:/ymir work/ui/game/custom_inventory/custom_inventory_normal.tga")
			tempCategory.SetOverVisual("d:/ymir work/ui/game/custom_inventory/custom_inventory_over.tga")
			tempCategory.SetDownVisual("d:/ymir work/ui/game/custom_inventory/custom_inventory_down.tga")
			tempCategory.Show()
			
			self.btnCategory.append(tempCategory)

		self.btnCategory[0].SetEvent(lambda arg = 0 : self.SelectCategory(arg))
		self.btnCategory[1].SetEvent(lambda arg = 1 : self.SelectCategory(arg))
		self.btnCategory[2].SetEvent(lambda arg = 2 : self.SelectCategory(arg))
		self.btnCategory[3].SetEvent(lambda arg = 3 : self.SelectCategory(arg))
		self.btnCategory[4].SetEvent(lambda arg = 4 : self.SelectCategory(arg))
		self.btnCategory[5].SetEvent(lambda arg = 5 : self.SelectCategory(arg))
		self.btnCategory[6].SetEvent(lambda arg = 6 : self.SelectCategory(arg))
		self.btnCategory[7].SetEvent(lambda arg = 7 : self.SelectCategory(arg))
	
		self.btnCategory[0].Down()
		
		for x in xrange(8):
			self.btnCategory[x].SetShowToolTipEvent(ui.__mem_func__(self.OverInToolTip), x)
			self.btnCategory[x].SetHideToolTipEvent(ui.__mem_func__(self.OverOutToolTip))	
			
		self.categoryPageIndex = 0
		
		# self.dlgSplitItems = uiCommon.SplitItemDialog()
		# self.dlgSplitItems.LoadDialog()
		# self.dlgSplitItems.Hide()
		
		self.wndItem = wndItem


		
		# if app.ENABLE_CHANGELOOK_SYSTEM:		
			# self.listHighlightedLookSlot = []
		
		if app.ENABLE_SASH_SYSTEM:
			self.listHighlightedSashSlot = []
				
		if app.WJ_ENABLE_TRADABLE_ICON:
			self.listCantMouseSlot = []
			
		self.categoryIndex = 0
		self.SelectCategory(4) 
		self.SetInventoryPage(0)
		self.RefreshItemSlot()

	def Destroy(self):
		self.ClearDictionary()

		# self.dlgSplitItems.Destroy()
		# self.dlgSplitItems = 0

		self.tooltipItem = None
		self.wndItem = 0

		self.questionDialog = None
		self.wndInterface = None
		self.boardCategory = None
		self.affectShower = None

		if app.ENABLE_SASH_SYSTEM:
			self.wndSashCombine = None
			self.wndSashAbsorption = None
		

		
		# if app.ENABLE_CHANGELOOK_SYSTEM:		
			# self.listHighlightedLookSlot = []
		
		if app.ENABLE_SASH_SYSTEM:
			self.listHighlightedSashSlot = []
				
		if app.WJ_ENABLE_TRADABLE_ICON:
			self.listCantMouseSlot = []
			
		if self.inventoryTab:
			del self.inventoryTab[:]
		
		if self.btnCategory:
			del self.btnCategory[:]  
			
		# if app.ENABLE_EXTEND_INVEN_SYSTEM:
			# self.freeSlots = "000000000000"
		
	def Hide(self):
		if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS():
			self.OnCloseQuestionDialog()
			return
			
		if self.tooltipItem:
			self.tooltipItem.HideToolTip()           
			
		# if self.dlgSplitItems:
			# self.dlgSplitItems.Close() 
  
		wndMgr.Hide(self.hWnd) 
 
	def Close(self): 
		self.Hide()
		
	# if app.ENABLE_EXTEND_INVEN_SYSTEM:
		# def SetFreeSlots(self, freeSlots):
			# self.freeSlots = freeSlots
			
		# def GetFreeSlotByCategory(self, categoryIndex):
			# if len(self.freeSlots) < 12:
				# return 0
				
			# return int(self.freeSlots[(categoryIndex * 2):((categoryIndex + 1) * 2)])

	def SelectCategory(self, catIndex):
		if catIndex == 6:
			self.RequestOpenSafebox()
			self.btnCategory[catIndex].SetUp()
			return
			
		if catIndex == 7:
			self.RequestOpenMall()
			self.btnCategory[catIndex].SetUp()
			return
			
		self.btnCategory[self.categoryPageIndex].SetUp()
		self.categoryPageIndex = catIndex
		self.btnCategory[self.categoryPageIndex].Down()
				
		self.categoryIndex = catIndex
	
		self.RefreshInventoryPage()
		self.RefreshItemSlot()
		self.GetChild("TitleName").SetText(self.WINDOW_NAMES[self.categoryIndex])
			
	def RefreshInventoryPage(self):
		for page in self.inventoryTab:
			page.SetUp()
					
		self.SetInventoryPage(self.inventoryPageIndex[self.categoryIndex]) # go to current page
		
	def SetInventoryPage(self, page):
		self.inventoryTab[self.inventoryPageIndex[self.categoryIndex]].SetUp()
		self.inventoryPageIndex[self.categoryIndex] = page
		self.inventoryTab[self.inventoryPageIndex[self.categoryIndex]].Down()

		self.RefreshItemSlot()
			
	def RequestOpenSafebox(self):
		net.SendChatPacket("/click_safebox")
		
	def RequestOpenMall(self):
		net.SendChatPacket("/click_mall")
		
	def SetItems(self):
		net.SendChatPacket("/click_sort_special_storage %d" % int(self.categoryPageIndex))
		
	def OverInToolTip(self, arg):	
		(x, y) = self.GetGlobalPosition()
		self.infoTooltip.ClearToolTip()
		self.infoTooltip.SetThinBoardSize(205)
		
		#if self.categoryIndex == 1 and arg == 1:
		#	totalYangPrice = 0
		#	for i in range(item.CUSTOM_INVENTORY_SLOT_START + item.CUSTOM_INVENTORY_MAX_NUM, item.CUSTOM_INVENTORY_SLOT_START + (item.CUSTOM_INVENTORY_MAX_NUM * 2)):
		#		if player.GetItemTypeBySlot(i) == item.ITEM_TYPE_METIN:
		#			totalYangPrice += player.GetItemPrice(player.INVENTORY, i)
		#			
		#	if totalYangPrice:
		#		self.infoTooltip.AppendTextLine(localeInfo.CUSTOM_INVENTORY_TOTAL_SUM)
		#		self.infoTooltip.AppendTextLine(localeInfo.NumberToMoneyString(totalYangPrice))
		#	else:
		#		self.infoTooltip.AppendTextLine(localeInfo.GetVariableValue("SPECIAL_TOOLTIP_CUSTOM_INVENTORY_%d" % arg))
		#else:
		self.infoTooltip.AppendTextLine(localeInfo.GetVariableValue("SPECIAL_TOOLTIP_CUSTOM_INVENTORY_%d" % arg))
			
		self.infoTooltip.SetToolTipPosition(x + (self.GetWidth() / 2), y + self.GetHeight() + self.infoTooltip.GetHeight() - 10)
		self.infoTooltip.Show()
		
	def OverOutToolTip(self):
		self.infoTooltip.Hide()
		
	def OnRunMouseWheel(self, nLen):
		if nLen > 0:
			if self.inventoryPageIndex[self.categoryIndex] > 0:
				self.SetInventoryPage(self.inventoryPageIndex[self.categoryIndex] - 1)
		else:
			if self.inventoryPageIndex[self.categoryIndex] < 3:
				self.SetInventoryPage(self.inventoryPageIndex[self.categoryIndex] + 1)

	def OnPickItem(self, count):
		pass
		# itemSlotIndex = self.dlgSplitItems.itemGlobalSlotIndex
		# selectedItemVNum = player.GetItemIndex(itemSlotIndex)
		# attachedCount = mouseModule.mouseController.GetAttachedItemCount()
		# itemCount = player.GetItemCount(itemSlotIndex)
		
		# if self.dlgSplitItems.IsMultipleSplit():
			# for i in xrange(item.CUSTOM_INVENTORY_PAGE_SIZE * item.CUSTOM_INVENTORY_MAX_NUM):
				# realSlot = self.__InventoryLocalSlotPosToGlobalSlotPos(i)
				# moveSlotIndex = player.GetItemIndex(realSlot)
				# if moveSlotIndex:
					# continue
					
				# if itemCount <= count:
					# return
					
				# self.__SendMoveItemPacket(itemSlotIndex, realSlot, count)
				# itemCount -= count
		# else:
			# mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_INVENTORY, itemSlotIndex, selectedItemVNum, count)
			# mouseModule.mouseController.SetRealAttachedSlotNumber(itemSlotIndex)	
			
			
		#itemSlotIndex = self.dlgSplitItems.GetItemSlot()

		#mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_INVENTORY, itemSlotIndex, player.GetItemIndex(itemSlotIndex), count)

	def __InventoryLocalSlotPosToGlobalSlotPos(self, local):
		return item.CUSTOM_INVENTORY_SLOT_START + (self.categoryIndex * item.CUSTOM_INVENTORY_MAX_NUM) + (self.inventoryPageIndex[self.categoryIndex] * item.CUSTOM_INVENTORY_PAGE_SIZE + local)
		
	def __InventoryGlobalSlotPosToLocalSlotPos(self, globalPos):
		return (globalPos - self.inventoryPageIndex[self.categoryIndex] * item.CUSTOM_INVENTORY_PAGE_SIZE) - (self.categoryIndex * item.CUSTOM_INVENTORY_MAX_NUM) - item.CUSTOM_INVENTORY_SLOT_START
		
	def GetInventoryPageIndex(self):
		return self.inventoryPageIndex[self.categoryIndex]

	def SetItemToolTip(self, tooltipItem):
		self.tooltipItem = tooltipItem
		
	def __SellItem(self, itemSlotPos):
		if not player.IsEquipmentSlot(itemSlotPos):
			itemIndex = player.GetItemIndex(itemSlotPos)
			itemCount = player.GetItemCount(itemSlotPos)
			
			self.sellingSlotNumber = itemSlotPos
			self.sellingSlotitemIndex = itemIndex
			self.sellingSlotitemCount = itemCount

			item.SelectItem(itemIndex)
			itemPrice = player.GetItemPrice(itemSlotPos) # item.GetItemPrice()
			itemName = item.GetItemName()

			self.questionDialog = uiCommon.QuestionDialog()
			self.questionDialog.SetText(localeInfo.DO_YOU_SELL_ITEM(itemName, itemCount, itemPrice))
			self.questionDialog.SetAcceptEvent(ui.__mem_func__(self.SellItem))
			self.questionDialog.SetCancelEvent(ui.__mem_func__(self.OnCloseQuestionDialog))
			self.questionDialog.Open()
			self.questionDialog.count = itemCount
		
			constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)

	def SellItem(self):
		if self.sellingSlotitemIndex == player.GetItemIndex(self.sellingSlotNumber):
			if self.sellingSlotitemCount == player.GetItemCount(self.sellingSlotNumber):
				net.SendShopSellPacketNew(self.sellingSlotNumber, self.questionDialog.count)
				snd.PlaySound("sound/ui/money.wav")
				
		self.OnCloseQuestionDialog()

	def OnCloseQuestionDialog(self):
		if not self.questionDialog:
			return

		self.questionDialog.Close()
		self.questionDialog = None
		constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(0)

	def SelectEmptySlot(self, selectedSlotPos):
		if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
			return

		selectedSlotPos = self.__InventoryLocalSlotPosToGlobalSlotPos(selectedSlotPos)

		if mouseModule.mouseController.isAttached():

			attachedSlotType = mouseModule.mouseController.GetAttachedType()
			attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
			attachedItemCount = mouseModule.mouseController.GetAttachedItemCount()
			attachedItemIndex = mouseModule.mouseController.GetAttachedItemIndex()

			if player.SLOT_TYPE_INVENTORY == attachedSlotType:
				itemCount = player.GetItemCount(attachedSlotPos)
				attachedCount = mouseModule.mouseController.GetAttachedItemCount()
				self.__SendMoveItemPacket(attachedSlotPos, selectedSlotPos, attachedCount)

				if item.IsRefineScroll(attachedItemIndex):
					self.wndItem.SetUseMode(False)

			elif player.SLOT_TYPE_PRIVATE_SHOP == attachedSlotType:
				mouseModule.mouseController.RunCallBack("INVENTORY")

			elif player.SLOT_TYPE_SHOP == attachedSlotType:
				net.SendShopBuyPacket(attachedSlotPos)

			elif player.SLOT_TYPE_SAFEBOX == attachedSlotType:
				net.SendSafeboxCheckoutPacket(attachedSlotPos, selectedSlotPos)

			elif player.SLOT_TYPE_MALL == attachedSlotType:
				net.SendMallCheckoutPacket(attachedSlotPos, selectedSlotPos)
				
			elif player.SLOT_TYPE_MYSHOP == attachedSlotType:
				mouseModule.mouseController.RunCallBack("INVENTORY", player.SLOT_TYPE_INVENTORY, selectedSlotPos)

			mouseModule.mouseController.DeattachObject()
			
	def UnlockSlot(self, itemSlotIndex):
		if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
			return
			
		itemSlotIndex = self.__InventoryLocalSlotPosToGlobalSlotPos(itemSlotIndex)
			
		if not  mouseModule.mouseController.isAttached():
			if self.wndInterface:
				if self.wndInterface.dlgShop:
					if self.wndInterface.dlgShop.IsSellModeEnabled():
						if self.wndInterface.dlgShop.IsItemInSellList(itemSlotIndex, player.INVENTORY):
							self.wndInterface.dlgShop.RemoveItemFromSellList(itemSlotIndex, player.INVENTORY)
			
	def SelectItemSlot(self, itemSlotIndex):
		if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
			return

		itemSlotIndex = self.__InventoryLocalSlotPosToGlobalSlotPos(itemSlotIndex)
		attachedSlotType = mouseModule.mouseController.GetAttachedType()
		attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		attachedItemVID = mouseModule.mouseController.GetAttachedItemIndex()
			
		if mouseModule.mouseController.isAttached():
			if player.SLOT_TYPE_INVENTORY == attachedSlotType:
				self.__DropSrcItemToDestItemInInventory(attachedItemVID, attachedSlotPos, itemSlotIndex)

			mouseModule.mouseController.DeattachObject()		
		else:
			# if app.ENABLE_SHOP_SELL_ADVANCED:
				# if self.wndInterface:
					# if self.wndInterface.dlgShop:
						# if self.wndInterface.dlgShop.IsSellModeEnabled():
							# if self.wndInterface.dlgShop.IsItemInSellList(itemSlotIndex, player.INVENTORY):
								# self.wndInterface.dlgShop.RemoveItemFromSellList(itemSlotIndex, player.INVENTORY)
							# else:
								# if self.wndInterface.dlgShop.CantSellInvenItem(itemSlotIndex, player.INVENTORY):
									# chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.CHECK_3)
									# return
									
								# self.wndInterface.dlgShop.AddItemInSellList(itemSlotIndex, player.INVENTORY)	
							# return
							
			curCursorNum = app.GetCursor()

			itemCount = player.GetItemCount(itemSlotIndex)	
			if app.SELL == curCursorNum:
				self.__SellItem(itemSlotIndex)
				
			elif app.BUY == curCursorNum:
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.SHOP_BUY_INFO)
				
			elif app.IsPressed(app.DIK_LALT):
				link = player.GetItemLink(player.SLOT_TYPE_INVENTORY, itemSlotIndex)
				ime.PasteString(link)
	
			# elif app.IsPressed(app.DIK_LSHIFT):
				# if itemCount > 1:
					# self.dlgSplitItems.SetTitleName(localeInfo.PICK_ITEM_TITLE)
					# self.dlgSplitItems.SetAcceptEvent(ui.__mem_func__(self.OnPickItem))
					# self.dlgSplitItems.Open(itemCount)
					# self.dlgSplitItems.SetItemSlot(itemSlotIndex)
					# self.dlgSplitItems.itemGlobalSlotIndex = itemSlotIndex
					
			elif app.IsPressed(app.DIK_LCONTROL):
				itemIndex = player.GetItemIndex(itemSlotIndex)
				
				if self.wndInterface:
					if self.wndInterface.wndSafebox and self.wndInterface.wndSafebox.IsShow():
						net.SendSafeboxCheckinPacket(player.INVENTORY, itemSlotIndex, -1)
						return
						
					if self.wndInterface.dlgExchange and self.wndInterface.dlgExchange.IsShow():
						net.SendExchangeItemAddPacket(player.INVENTORY, itemSlotIndex, -1)
						return
						
					if self.wndInterface.wndInventory and self.wndInterface.wndInventory.IsShow():
						self.__SendMoveItemPacket(itemSlotIndex, -1, player.GetItemCount(itemSlotIndex))
						return
				else:
					if item.CanAddToQuickSlotItem(itemIndex):
						player.RequestAddToEmptyLocalQuickSlot(player.SLOT_TYPE_INVENTORY, itemSlotIndex)
					else:
						chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.QUICKSLOT_REGISTER_DISABLE_ITEM)
			else:
				selectedItemVNum = player.GetItemIndex(itemSlotIndex)
				itemCount = player.GetItemCount(itemSlotIndex)
				
				mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_INVENTORY, itemSlotIndex, selectedItemVNum, itemCount)

				if self.__IsUsableItemToItem(selectedItemVNum, itemSlotIndex):
					self.wndItem.SetUseMode(True)
				else:
					self.wndItem.SetUseMode(False)

				snd.PlaySound("sound/ui/pick.wav")
				
	def __DropSrcItemToDestItemInInventory(self, srcItemVID, srcItemSlotPos, dstItemSlotPos):
		if srcItemSlotPos == dstItemSlotPos:
			return
			
		if srcItemVID == 27989 or srcItemVID == 76006:
			if player.GetItemIndex(dstItemSlotPos) == srcItemVID:
				self.__SendUseItemToItemPacket(srcItemSlotPos, dstItemSlotPos)
				return

		if srcItemVID == player.GetItemIndex(dstItemSlotPos):
			self.__SendMoveItemPacket(srcItemSlotPos, dstItemSlotPos, 0)

		elif item.IsRefineScroll(srcItemVID):
			self.RefineItem(srcItemSlotPos, dstItemSlotPos)
			self.wndItem.SetUseMode(False)

		elif item.IsDetachScroll(srcItemVID):
			self.DetachMetinFromItem(srcItemSlotPos, dstItemSlotPos)
			
		elif item.IsKey(srcItemVID):
			self.__SendUseItemToItemPacket(srcItemSlotPos, dstItemSlotPos)

		elif (player.GetItemFlags(srcItemSlotPos) & ITEM_FLAG_APPLICABLE) == ITEM_FLAG_APPLICABLE:
			self.__SendUseItemToItemPacket(srcItemSlotPos, dstItemSlotPos)
			
		elif item.GetUseType(srcItemVID) in self.USE_TYPE_TUPLE:
			self.__SendUseItemToItemPacket(srcItemSlotPos, dstItemSlotPos)
			
		else:
			if player.IsEquipmentSlot(dstItemSlotPos):
				if item.IsEquipmentVID(srcItemVID):
					self.__UseItem(srcItemSlotPos)
			else:
				self.__SendMoveItemPacket(srcItemSlotPos, dstItemSlotPos, 0)

	def RefineItem(self, scrollSlotPos, targetSlotPos):
		scrollIndex = player.GetItemIndex(scrollSlotPos)
		targetIndex = player.GetItemIndex(targetSlotPos)

		if player.REFINE_OK != player.CanRefine(scrollIndex, targetSlotPos):
			return
			
		self.__SendUseItemToItemPacket(scrollSlotPos, targetSlotPos)

	def OverOutItem(self):
		self.wndItem.SetUsableItem(False)
		if self.tooltipItem:
			self.tooltipItem.HideToolTip()

	def OverInItem(self, overSlotPos):
		overInvenSlotPos = self.__InventoryLocalSlotPosToGlobalSlotPos(overSlotPos)
		self.wndItem.SetUsableItem(False)

		# self.DelHighlightSlot(overInvenSlotPos)

		if mouseModule.mouseController.isAttached():
			attachedItemType = mouseModule.mouseController.GetAttachedType()
			if player.SLOT_TYPE_INVENTORY == attachedItemType:
				attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
				attachedItemVNum = mouseModule.mouseController.GetAttachedItemIndex()
		
				if self.__CanUseSrcItemToDstItem(attachedItemVNum, attachedSlotPos, overInvenSlotPos):
					self.wndItem.SetUsableItem(True)
					self.ShowToolTip(overInvenSlotPos)
					return
			
		self.ShowToolTip(overInvenSlotPos)

	def __IsUsableItemToItem(self, srcItemVNum, srcSlotPos):
		if item.IsRefineScroll(srcItemVNum):
			return True
		elif item.IsKey(srcItemVNum):
			return True
		elif (player.GetItemFlags(srcSlotPos) & ITEM_FLAG_APPLICABLE) == ITEM_FLAG_APPLICABLE:
			return True
		else:
			if item.GetUseType(srcItemVNum) in self.USE_TYPE_TUPLE:
				return True

		return False

	def __CanUseSrcItemToDstItem(self, srcItemVnum, srcSlotPos, dstSlotPos):
		item.SelectItem(srcItemVnum)

		if srcSlotPos == dstSlotPos:
			return False

		if item.IsRefineScroll(srcItemVnum):
			if player.REFINE_OK == player.CanRefine(srcItemVnum, dstSlotPos):
				return True
				
		elif item.IsKey(srcItemVnum):
			if player.CanUnlock(srcItemVnum, dstSlotPos):
				return True

		elif (player.GetItemFlags(srcSlotPos) & ITEM_FLAG_APPLICABLE) == ITEM_FLAG_APPLICABLE:
			return True

		return False

	def DetachMetinFromItem(self, scrollSlotPos, targetSlotPos):
		scrollIndex = player.GetItemIndex(scrollSlotPos)
		targetIndex = player.GetItemIndex(targetSlotPos)

		# if app.ENABLE_ACCE_COSTUME_SYSTEM and app.ENABLE_CHANGELOOK_SYSTEM:
			# if not player.CanDetach(scrollIndex, targetSlotPos):
				# item.SelectItem(scrollIndex)
				# if item.GetValue(0) == acce.CLEAN_ATTR_VALUE0:
					# chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.ACCE_FAILURE_CLEAN)
				# elif item.GetValue(0) == changelook.CLEAN_ATTR_VALUE0:
					# chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.CHANGE_LOOK_FAILURE_CLEAN)
				# else:
					# chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.REFINE_FAILURE_METIN_INSEPARABLE_ITEM)
				
				# return
		# else:
		if not player.CanDetach(scrollIndex, targetSlotPos):
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.REFINE_FAILURE_METIN_INSEPARABLE_ITEM)
			return

		self.questionDialog = uiCommon.QuestionDialog()
		self.questionDialog.SetText(localeInfo.REFINE_DO_YOU_SEPARATE_METIN)
		
		# if app.ENABLE_ACCE_COSTUME_SYSTEM and app.ENABLE_CHANGELOOK_SYSTEM:
			# item.SelectItem(targetIndex)
			# if item.GetItemType() == item.ITEM_TYPE_COSTUME and item.GetItemSubType() == item.COSTUME_TYPE_SASH:
				# item.SelectItem(scrollIndex)
				# if item.GetValue(0) == acce.CLEAN_ATTR_VALUE0:
					# self.questionDialog.SetText(localeInfo.ACCE_DO_YOU_CLEAN)
					
			# elif item.GetItemType() == item.ITEM_TYPE_WEAPON or item.GetItemType() == item.ITEM_TYPE_ARMOR or item.GetItemType() == item.ITEM_TYPE_COSTUME:
				# item.SelectItem(scrollIndex)
				# if item.GetValue(0) == changelook.CLEAN_ATTR_VALUE0:
					# self.questionDialog.SetText(localeInfo.CHANGE_LOOK_DO_YOU_CLEAN)
					
		self.questionDialog.SetAcceptEvent(ui.__mem_func__(self.OnDetachMetinFromItem))
		self.questionDialog.SetCancelEvent(ui.__mem_func__(self.OnCloseQuestionDialog))
		self.questionDialog.AutoResize()
		self.questionDialog.Open()
		self.questionDialog.sourcePos = scrollSlotPos
		self.questionDialog.targetPos = targetSlotPos

	def OnDetachMetinFromItem(self):
		if None == self.questionDialog:
			return

		self.__SendUseItemToItemPacket(self.questionDialog.sourcePos, self.questionDialog.targetPos)
		self.OnCloseQuestionDialog()
		
	def __SendUseItemToItemPacket(self, srcSlotPos, dstSlotPos):
		if uiPrivateShopBuilder.IsBuildingPrivateShop():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.USE_ITEM_FAILURE_PRIVATE_SHOP)
			return

		net.SendItemUseToItemPacket(srcSlotPos, dstSlotPos)
		
	def ShowToolTip(self, slotIndex):
		if self.tooltipItem:
			self.tooltipItem.SetInventoryItem(slotIndex)

	def OnTop(self):
		if self.tooltipItem:
			self.tooltipItem.SetTop()
			
	def OnPressEscapeKey(self):
		self.Close()
		return True
			
	def UseItemSlot(self, slotIndex):
		curCursorNum = app.GetCursor()
		if app.SELL == curCursorNum:
			return

		if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS():
			return

		slotIndex = self.__InventoryLocalSlotPosToGlobalSlotPos(slotIndex)

				
		# if app.ENABLE_CHANGELOOK_SYSTEM:
			# if self.isShowChangeLookWindow():
				# changelook.Add(player.SLOT_TYPE_INVENTORY, slotIndex, item.CUSTOM_INVENTORY_SLOT_END)
				# return
				
		if app.ENABLE_SASH_SYSTEM:
			if self.isShowSashWindow():
				uisash.Add(player.SLOT_TYPE_INVENTORY, slotIndex, item.CUSTOM_INVENTORY_SLOT_END)
				return
		
		# if app.ENABLE_NEW_STUFFS:
			# if app.IsPressed(app.DIK_LALT) or app.IsPressed(app.DIK_RALT):
				# itemType = player.GetItemTypeBySlot(slotIndex)
				# ItemVnum = player.GetItemIndex(slotIndex)
				
				# if ItemVnum == 27987 or ItemVnum >= 50252 and ItemVnum <= 51646 or itemType in [ item.ITEM_TYPE_GIFTBOX, item.ITEM_TYPE_GACHA ]:
					# itemCount = player.GetItemCount(slotIndex) if itemType in [ item.ITEM_TYPE_GIFTBOX ] or ItemVnum == 27987 or ItemVnum >= 50252 and ItemVnum <= 51646 else min(player.GetItemMetinSocket(slotIndex, 0), 200)

					# sendLimit = 0
					# for i in xrange(itemCount):
						# if sendLimit > 100: # Let's break because we'il kicked. Reason: Too much requests into server.
							# return

						# self.__SendUseItemPacket(slotIndex)
						# sendLimit += 1
					# return

			# if app.IsPressed(app.DIK_LSHIFT) and constInfo.IsChest(player.GetItemIndex(slotIndex)):	
				# net.SendRequestChestDrop(player.GetItemIndex(slotIndex))
				# self.wndInterface.OpenChestDropInfoWnd()
				# return
				
		self.__UseItem(slotIndex)
		mouseModule.mouseController.DeattachObject()
			
		self.OverOutItem()

	def __UseItem(self, slotIndex):
		ItemVnum = player.GetItemIndex(slotIndex)
		item.SelectItem(ItemVnum)


		# if app.ENABLE_MAIN_PREVIEW:
			# import mainPreview
			# if app.IsPressed(app.DIK_LCONTROL):
				# if app.ENABLE_CHANGELOOK_SYSTEM:
					# itemTransmutedVnum = player.GetItemTransmutation(slotIndex)
					# if itemTransmutedVnum:
						# if mainPreview.PreviewItem(itemTransmutedVnum):
							# return
					# else:
						# if mainPreview.PreviewItem(ItemVnum):
							# return
				# else:
					# if mainPreview.PreviewItem(ItemVnum):
						# return

		if item.IsFlag(item.ITEM_FLAG_CONFIRM_WHEN_USE):
			self.questionDialog = uiCommon.QuestionDialog()
			self.questionDialog.SetText(localeInfo.INVENTORY_REALLY_USE_ITEM)
			self.questionDialog.SetAcceptEvent(ui.__mem_func__(self.__UseItemQuestionDialog_OnAccept))
			self.questionDialog.SetCancelEvent(ui.__mem_func__(self.__UseItemQuestionDialog_OnCancel))
			self.questionDialog.slotIndex = slotIndex
			self.questionDialog.Open()
			constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)
		else:
			self.__SendUseItemPacket(slotIndex)
		
	# if app.ENABLE_CHANGELOOK_SYSTEM:
		# def SetChangeLookWindow(self, wndChangeLook):
			# self.wndChangeLook = wndChangeLook

		# def isShowChangeLookWindow(self):
			# if self.wndChangeLook:
				# if self.wndChangeLook.IsShow():
					# return 1
			
			# return 0

	if app.ENABLE_SASH_SYSTEM:
		def SetSashWindow(self, wndSashCombine, wndSashAbsorption):
			self.wndSashCombine = wndSashCombine
			self.wndSashAbsorption = wndSashAbsorption

		def isShowSashWindow(self):
			if self.wndSashCombine:
				if self.wndSashCombine.IsShow():
					return 1

			if self.wndSashAbsorption:
				if self.wndSashAbsorption.IsShow():
					return 1
			
			return 0
			
	def IsDlgQuestionShow(self):
		if self.dlgQuestion.IsShow():
			return True
		else:
			return False
	
	def __UseItemQuestionDialog_OnCancel(self):
		self.OnCloseQuestionDialog()

	def __UseItemQuestionDialog_OnAccept(self):
		self.__SendUseItemPacket(self.questionDialog.slotIndex)
		self.OnCloseQuestionDialog()

	def __SendUseItemToItemPacket(self, srcSlotPos, dstSlotPos):
		if uiPrivateShopBuilder.IsBuildingPrivateShop():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.USE_ITEM_FAILURE_PRIVATE_SHOP)
			return

		net.SendItemUseToItemPacket(srcSlotPos, dstSlotPos)

	def __SendUseItemPacket(self, slotPos):
		if uiPrivateShopBuilder.IsBuildingPrivateShop():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.USE_ITEM_FAILURE_PRIVATE_SHOP)
			return

		net.SendItemUsePacket(slotPos)

	def __SendMoveItemPacket(self, srcSlotPos, dstSlotPos, srcItemCount):
		if uiPrivateShopBuilder.IsBuildingPrivateShop():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.MOVE_ITEM_FAILURE_PRIVATE_SHOP)
			return

		net.SendItemMovePacket(srcSlotPos, dstSlotPos, srcItemCount)
		
	# if app.ENABLE_COVER_BOOK_BY_JOB:
		# def GetSkillIndexStart(self):
			# addValue = 15 if net.GetMainActorSkillGroup() == 2 else 0
			# if self.GetRealRace() == 4:
				# return 170
			# else:
				# return (self.GetRealRace() * 30 + 1) + addValue
					
		# def GetRealRace(self):
			# race = net.GetMainActorRace()
			# if race >= 4:
				# return race-4
			# else:
				# return race

	def BindAffectShower(self, affectShower):
		self.affectShower = affectShower
		
	# if app.ENABLE_EXTEND_INVEN_SYSTEM:
		# def CheckFreeSlots(self, slotIndex):
			# freeSlotByCategory = self.GetFreeSlotByCategory(self.categoryIndex)
			# slotStart = item.CUSTOM_INVENTORY_SLOT_START + (self.categoryIndex * item.CUSTOM_INVENTORY_MAX_NUM)
			# slotEnd = slotStart + (item.CUSTOM_INVENTORY_PAGE_SIZE * 2) + freeSlotByCategory
			# slotNumber = self.__InventoryLocalSlotPosToGlobalSlotPos(slotIndex)
	
			# if slotNumber >= slotEnd:
				# self.wndItem.SetCoverButton(slotIndex, "d:/ymir work/ui/game/quest/slot_button_00.sub", "d:/ymir work/ui/game/quest/slot_button_00.sub", \
										# "d:/ymir work/ui/game/quest/slot_button_00.sub", "d:/ymir work/ui/game/costume_inventory/Locked/locked_slot.png", False, False)
										
				# self.wndItem.SetAlwaysRenderCoverButton(slotIndex, True)
				# self.wndItem.DisableCoverButton(slotIndex)
			# else:
				# self.wndItem.SetCoverButton(slotIndex, "d:/ymir work/ui/game/quest/slot_button_00.sub", "d:/ymir work/ui/game/quest/slot_button_00.sub", \
									# "d:/ymir work/ui/game/quest/slot_button_00.sub", "icon/item/ingame_convert_mark.tga", False, False)
					
				# self.wndItem.SetAlwaysRenderCoverButton(slotIndex, False)
				# self.wndItem.EnableCoverButton(slotIndex)
		
	def GetCustomInventoryCatIndex(self):
		return self.categoryIndex
		
	def RefreshItemSlot(self):
		if not self.wndItem:
			return
			
		getItemVNum		=	player.GetItemIndex
		getItemCount	=	player.GetItemCount
		setItemVnum		=	self.wndItem.SetItemSlot
		

				
		if app.WJ_ENABLE_TRADABLE_ICON:
			if self.wndInterface:
				onTopWindow = self.wndInterface.GetOnTopWindow()
		
		for i in xrange(item.CUSTOM_INVENTORY_PAGE_SIZE):
			self.wndItem.EnableSlot(i)
			slotNumber = self.__InventoryLocalSlotPosToGlobalSlotPos(i)

			itemCount = getItemCount(player.SLOT_TYPE_INVENTORY, slotNumber)
			itemVnum = getItemVNum(player.SLOT_TYPE_INVENTORY, slotNumber)
			
			if 0 == itemCount:
				self.wndItem.ClearSlot(i)
				
				# if app.ENABLE_EXTEND_INVEN_SYSTEM:
					# self.CheckFreeSlots(i)
					
				continue
			elif 1 == itemCount:
				itemCount = 0
				
			# if app.ENABLE_EXTEND_INVEN_SYSTEM:
				# self.CheckFreeSlots(i)

			setItemVnum(i, itemVnum, itemCount)
			
			# if app.ENABLE_CHANGELOOK_SYSTEM:
				# itemTransmutedVnum = player.GetItemTransmutation(slotNumber)
				# if itemTransmutedVnum:
					# self.wndItem.DisableCoverButton(i)
				# else:
					# self.wndItem.EnableCoverButton(i)
		
			# if app.ENABLE_COVER_BOOK_BY_JOB:
				# itemType = player.GetItemTypeBySlot(slotNumber)
				# if itemType == item.ITEM_TYPE_SKILLBOOK or itemType == item.ITEM_TYPE_METIN:
					# metinSocket = [player.GetItemMetinSocket(slotNumber, j) for j in xrange(player.METIN_SOCKET_MAX_NUM)]
					# skillIndex = metinSocket[0] if itemVnum == 50300 else item.GetValue(0)
					# stonePlus = int(itemVnum / 100 % 10) if itemType == item.ITEM_TYPE_METIN else 0
					# skillIndex = -1 if itemType == item.ITEM_TYPE_METIN else skillIndex
					# secondStonePlus = int(itemVnum / 100 % 10) if itemType == item.ITEM_TYPE_METIN else 0
		
					# if skillIndex in [self.GetSkillIndexStart() + k for k in xrange(6)] or stonePlus == 4:
						# self.wndItem.SetCoverButton(i, "d:/ymir work/ui/game/quest/slot_button_00.sub", "d:/ymir work/ui/game/quest/slot_button_00.sub", \
											# "d:/ymir work/ui/game/quest/slot_button_00.sub", "d:/ymir work/ui/good_item_cover.tga", False, False)
						
						# self.wndItem.DisableCoverButton(i)			
					# else:
						# if secondStonePlus == 5:
							# self.wndItem.SetCoverButton(i, "d:/ymir work/ui/game/quest/slot_button_00.sub", "d:/ymir work/ui/game/quest/slot_button_00.sub", \
												# "d:/ymir work/ui/game/quest/slot_button_00.sub", "d:/ymir work/ui/backgound.tga", False, False)
												
							# self.wndItem.DisableCoverButton(i)
						# else:
							# self.wndItem.SetCoverButton(i, "d:/ymir work/ui/game/quest/slot_button_00.sub", "d:/ymir work/ui/game/quest/slot_button_00.sub", \
												# "d:/ymir work/ui/game/quest/slot_button_00.sub", "icon/item/ingame_convert_mark.tga", False, False)
												
							# self.wndItem.EnableCoverButton(i)
			
			# if app.ENABLE_ITEM_BLEND_TIME:
				# if constInfo.IS_BLEND_ITEM(itemVnum):
					# metinSocket = [player.GetItemMetinSocket(slotNumber, j) for j in xrange(player.METIN_SOCKET_MAX_NUM)]
					# isActivated = 0 != (metinSocket[0] % 10)
					
					# if isActivated:
						# self.wndItem.ActivateSlot(i, 0.0, 1.0, 1.0)
					# else:
						# self.wndItem.DeactivateSlot(i)
						
			# if itemVnum == 72321:						
				# if self.affectShower:
					# if self.affectShower.IsActiveAffect(chr.NEW_AFFECT_BLOCK_EXP):
						# self.wndItem.ActivateSlot(i, 0.0, 1.0, 1.0)
					# else:
						# self.wndItem.DeactivateSlot(i)
						
			if constInfo.IS_AUTO_POTION(itemVnum):
				metinSocket = [player.GetItemMetinSocket(slotNumber, j) for j in xrange(player.METIN_SOCKET_MAX_NUM)]
				isActivated = 0 != metinSocket[0]

				if isActivated:
					self.wndItem.ActivateSlot(i)
					potionType = 0;
					if constInfo.IS_AUTO_POTION_HP(itemVnum):
						potionType = player.AUTO_POTION_TYPE_HP
						
					elif constInfo.IS_AUTO_POTION_SP(itemVnum):
						potionType = player.AUTO_POTION_TYPE_SP						
					
					usedAmount = int(metinSocket[1])
					totalAmount = int(metinSocket[2])					
					player.SetAutoPotionInfo(potionType, isActivated, (totalAmount - usedAmount), totalAmount, self.__InventoryLocalSlotPosToGlobalSlotPos(i))
				else:
					self.wndItem.DeactivateSlot(i)
	
			# if app.WJ_ENABLE_TRADABLE_ICON:
				# if itemVnum and self.wndInterface and onTopWindow:
					# if self.wndInterface.MarkUnusableInvenSlotOnTopWnd(onTopWindow, slotNumber, player.SLOT_TYPE_INVENTORY):
						# self.wndItem.SetUnusableSlotOnTopWnd(i)
					# else:
						# self.wndItem.SetUsableSlotOnTopWnd(i)
				# else:
					# self.wndItem.SetUsableSlotOnTopWnd(i)

			# if itemVnum and self.wndInterface:
				# if self.wndInterface.IsCubeMaterial(slotNumber):
					# self.wndItem.ActivateSlot(i)
			

			
		if app.WJ_ENABLE_TRADABLE_ICON:
			self.MouseSlotEventRefresh()

		self.wndItem.RefreshSlot()	

	# if app.ENABLE_CHANGELOOK_SYSTEM:
		# def HighlightSlotLookClear(self):
			# for i in xrange(self.wndItem.GetSlotCount()):
				# slotNumber = self.__InventoryLocalSlotPosToGlobalSlotPos(i)
				# if slotNumber in self.listHighlightedLookSlot:
					# self.wndItem.DeactivateSlot(i)
					# self.listHighlightedLookSlot.remove(slotNumber)	
				
		# def HighlightSlotLook(self, slot):
			# if slot > item.CUSTOM_INVENTORY_SLOT_START + (item.CUSTOM_INVENTORY_MAX_NUM * item.CUSTOM_INVENTORY_CATEGORY_NUM):
				# return
			
			# if not slot in self.listHighlightedLookSlot:
				# self.listHighlightedLookSlot.append(slot)
				
		# def DelHighlightSlotLook(self, inventorylocalslot):
			# if inventorylocalslot in self.listHighlightedLookSlot:
				# localSlot = self.__InventoryGlobalSlotPosToLocalSlotPos(inventorylocalslot)
				# self.wndItem.DeactivateSlot(localSlot)
				# self.listHighlightedLookSlot.remove(inventorylocalslot)
				
	if app.ENABLE_SASH_SYSTEM:
		def HighlightSlotSashClear(self):
			for i in xrange(self.wndItem.GetSlotCount()):
				slotNumber = self.__InventoryLocalSlotPosToGlobalSlotPos(i)
				if slotNumber in self.listHighlightedSashSlot:
					self.wndItem.DeactivateSlot(i)
					self.listHighlightedSashSlot.remove(slotNumber)	
				
		def HighlightSlotSash(self, slot):	
			if not slot in self.listHighlightedSashSlot:
				self.listHighlightedSashSlot.append(slot)
				
		def DelHighlightSlotSash(self, inventorylocalslot):
			if inventorylocalslot in self.listHighlightedSashSlot:
				localSlot = self.__InventoryGlobalSlotPosToLocalSlotPos(inventorylocalslot)
				self.wndItem.DeactivateSlot(localSlot)
				self.listHighlightedSashSlot.remove(inventorylocalslot)
				
	if app.WJ_ENABLE_TRADABLE_ICON:
		def MouseSlotEventRefresh(self):
			for i in xrange(self.wndItem.GetSlotCount()):
				slotNumber = self.__InventoryLocalSlotPosToGlobalSlotPos(i)
				if slotNumber in self.listCantMouseSlot:
					self.wndItem.SetCantMouseEventSlot(i)
					
		def MouseSlotEventClear(self):
			for i in xrange(self.wndItem.GetSlotCount()):
				slotNumber = self.__InventoryLocalSlotPosToGlobalSlotPos(i)
				if slotNumber in self.listCantMouseSlot:
					self.wndItem.SetCanMouseEventSlot(i)
					self.listCantMouseSlot.remove(slotNumber)
					
			for i in range(item.CUSTOM_INVENTORY_SLOT_START, item.CUSTOM_INVENTORY_SLOT_END):
				if i in self.listCantMouseSlot:
					self.listCantMouseSlot.remove(i)

		def SetCantMouseSlot(self, slot):
			if slot > item.CUSTOM_INVENTORY_SLOT_START + (item.CUSTOM_INVENTORY_MAX_NUM * item.CUSTOM_INVENTORY_CATEGORY_NUM):
				return

			if not slot in self.listCantMouseSlot:
				self.listCantMouseSlot.append(slot)

		def SetCanMouseSlot(self, slot):
			if slot > item.CUSTOM_INVENTORY_SLOT_START + (item.CUSTOM_INVENTORY_MAX_NUM * item.CUSTOM_INVENTORY_CATEGORY_NUM):
				return
				
			if slot in self.listCantMouseSlot:
				self.listCantMouseSlot.remove(slot)