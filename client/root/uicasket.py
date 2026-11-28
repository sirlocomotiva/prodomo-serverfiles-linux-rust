import ui
import player
import net
import item
import uiToolTip


CHEST_ITEMS = {}

class CasketDialog(ui.ScriptWindow):
	
	MAX_SHOW = 4
	class CasketItem(ui.BoxedBoard):
		ITEM_SIZE = (134, 134)
		ITEM_Y = 200
		
		def __init__(self, iVnum, iCount):
			super(CasketDialog.CasketItem, self).__init__()
			self.SetSize(*self.ITEM_SIZE)
			
			item.SelectItem(iVnum)
			self.__Vnum = iVnum
			
			self.__BackName = ui.BoxedBoard()
			self.__BackName.SetParent(self)
			self.__BackName.SetPosition(0, 100)
			self.__BackName.SetSize(134, 34)
			self.__BackName.Show()
			
			self.__ItemName = ui.TextLine()
			self.__ItemName.SetParent(self.__BackName)
			self.__ItemName.SetPosition(0, 0)
			self.__ItemName.SetText(item.GetItemName())
			self.__ItemName.SetOutline()
			self.__ItemName.SetFeather()
			self.__ItemName.SetLimitWidth(134)
			self.__ItemName.SetMultiLine()
			self.__ItemName.SetWindowHorizontalAlignCenter()
			self.__ItemName.SetHorizontalAlignCenter()
			self.__ItemName.SetText("{}x {}".format(iCount, item.GetItemName()))
			self.__ItemName.Show()
			
			ySize = item.GetItemSize()[1]*32
			
			self.__ItemImage = ui.SlotWindow()
			self.__ItemImage.SetParent(self)
			self.__ItemImage.SetWindowHorizontalAlignCenter()
			self.__ItemImage.SetWindowVerticalAlignCenter()
			self.__ItemImage.SetPosition(0, -16)
			self.__ItemImage.AppendSlot(0, 0, 0, 32, ySize)
			self.__ItemImage.SetSize(32, ySize)
			self.__ItemImage.SetOverInItemEvent(ui.__mem_func__(self.__OverInItem))
			self.__ItemImage.SetOverOutItemEvent(ui.__mem_func__(self.__OverOutItem))
			self.__ItemImage.SetItemSlot(0, self.__Vnum, 0)
			self.__ItemImage.RefreshSlot()
			self.__ItemImage.Show()
			
			self.__ItemToolTip = uiToolTip.ItemToolTip()
			
		def __OverInItem(self):
			if self.__ItemToolTip:
				self.__ItemToolTip.SetItemToolTip(self.__Vnum)
				self.__ItemToolTip.ShowToolTip()
				
		def __OverOutItem(self):
			if self.__ItemToolTip:
				self.__ItemToolTip.HideToolTip()
				
		def __del__(self):
			super(CasketDialog.CasketItem, self).__del__()
			self.__BackName, self.__ItemImage, self.__ItemName = None, None, None
			self.__ToolTip = None
			self.__Vnum = 0
			
	def __init__(self):
		super(CasketDialog, self).__init__()
		self.__Clear()
		self.__LoadWindow()
		
	def __del__(self):
		super(CasketDialog, self).__del__()
	
	def __LoadWindow(self):
		PythonScriptLoader = ui.PythonScriptLoader()
		PythonScriptLoader.LoadScriptFile(self, "UIScript/casketwindow.py")

		self.GetChild("TitleBar").SetCloseEvent(self.Hide)
		self.__ItemSlot = self.GetChild("ItemSlot")
		
		self.__PrevButton = self.GetChild("PrevButton")
		self.__NextButton = self.GetChild("NextButton")
		
		self.__PrevButton.SetEvent(ui.__mem_func__(self.__PageBack))
		self.__NextButton.SetEvent(ui.__mem_func__(self.__PageForward))
		
		self.__ArrowImg = self.GetChild("ItemArrow")
		
		toolTip = uiToolTip.ItemToolTip()
		toolTip.SetParent(self)
		toolTip.SetPosition(0, 30)
		toolTip.SetFollow(False)
		toolTip.SetWindowHorizontalAlignCenter()
		self.__ToolTip = toolTip
		
	def __Clear(self):
		self.__ActualItems = list()
		self.__ActualPage = 0
		self.__ActualSlot = -1
		self.__ActualVnum = 0
		self.__ItemSlot = None
		self.__PrevButton = None
		self.__NextButton = None
		self.__ToolTip = None
		self.__ArrowImg = None
		self.__IsByVnum = False
		
	def __PageForward(self):
		nextPage = self.__GetCurrentPage()+self.MAX_SHOW
		if nextPage < self.__GetPageCount():
			self.__SetPage(nextPage)

	def __PageBack(self):
		nextPage = self.__GetCurrentPage()-self.MAX_SHOW
		if nextPage >= 0:
			self.__SetPage(nextPage)

	def __GetCurrentPage(self):
		return self.__ActualPage

	def __SetPage(self, page):
		for element in self.__ActualItems[self.__ActualPage:self.__ActualPage+self.MAX_SHOW]:
			element.Hide()
			
		self.__ActualPage = page
		self.__RefreshPage()

	def __GetPageCount(self):
		return len(self.__ActualItems)
		
	def __RefreshPage(self):
		i = 0
		for element in self.__ActualItems[self.__ActualPage:self.__ActualPage+self.MAX_SHOW]:
			element.SetPosition(24+(self.CasketItem.ITEM_SIZE[0]*i), self.CasketItem.ITEM_Y)
			element.Show()
			i += 1
	
	def Destroy(self):
		self.__Clear()
		self.ClearDictionary()
		self.Hide()
	
	def OnPressEscapeKey(self):
		self.Hide()
		return True
		
	def	LoadItem(self, iSlot):
		self.__ActualPage = 0
		self.__ActualSlot = iSlot
		self.__ActualVnum = player.GetItemIndex(iSlot)
		self.__IsByVnum = False
		self.Build()
	
	def LoadItemByVnum(self, iVnum):
		self.__ActualPage = 0
		self.__ActualVnum = iVnum
		self.__IsByVnum = True
		self.BuildByVnum()
	
	def	AddItem(self, base_vnum, vnum, count):
		if not base_vnum in CHEST_ITEMS:
			CHEST_ITEMS[base_vnum] = []

		CHEST_ITEMS[base_vnum].append([vnum, count])
	
	def BuildByVnum(self):
		self.__ActualItems = list()
		
		if self.__ActualVnum == 0:
			return
			
		if self.__ActualVnum in CHEST_ITEMS:
			for vnum, count in CHEST_ITEMS[self.__ActualVnum]:
				element = self.CasketItem(vnum, count)
				element.SetParent(self)
				self.__ActualItems.append(element)
			
			self.__ToolTip.ClearToolTip()
			self.__ToolTip.SetItemToolTip(self.__ActualVnum)
			self.__ToolTip.SetWindowHorizontalAlignCenter()
			self.__ToolTip.Show()
			
			self.__ArrowImg.SetPosition(0, self.__ToolTip.GetHeight() + self.__ArrowImg.GetHeight()/2 + 30)
			self.__ItemSlot.SetItemSlot(0, self.__ActualVnum, 0)
			self.__ItemSlot.RefreshSlot()
			
			self.SetTop()
			self.Show()
		else:
			net.SendChatPacket("/fetch_casket_items {}".format(self.__ActualVnum))
		
		self.__RefreshPage()
		
	def Build(self):
		if self.__IsByVnum == True:
			self.BuildByVnum()
			return
			
		self.__ActualItems = list()
		
		if self.__ActualSlot == -1 or self.__ActualVnum == 0:
			return
			
		if self.__ActualVnum in CHEST_ITEMS:
			for vnum, count in CHEST_ITEMS[self.__ActualVnum]:
				element = self.CasketItem(vnum, count)
				element.SetParent(self)
				self.__ActualItems.append(element)
			
			self.__ToolTip.ClearToolTip()
			self.__ToolTip.SetInventoryItem(self.__ActualSlot)
			self.__ToolTip.SetWindowHorizontalAlignCenter()
			self.__ToolTip.Show()
			
			self.__ArrowImg.SetPosition(0, self.__ToolTip.GetHeight() + self.__ArrowImg.GetHeight()/2 + 30)
			self.__ItemSlot.SetItemSlot(0, self.__ActualVnum, 0)
			self.__ItemSlot.RefreshSlot()
			
			self.SetTop()
			self.Show()
		else:
			net.SendChatPacket("/fetch_casket_items {}".format(self.__ActualVnum))
		
		self.__RefreshPage()
		