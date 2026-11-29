class_name uiPrivateShopBuilder
## Port of `client/root/uiprivateshopbuilder.py` (godot_client/PORTING.md).

static var g_isBuildingPrivateShop: bool = false # uiprivateshopbuilder.py:16
static var g_itemPriceDict: Dictionary = {} # uiprivateshopbuilder.py:17
static var g_privateShopAdvertisementBoardDict: Dictionary = {} # uiprivateshopbuilder.py:18
static var g_privateShopAdvertisementLastViewed: Dictionary = {} # uiprivateshopbuilder.py:19
static var g_displayedBoardVIDList: Array = [] # uiprivateshopbuilder.py:20

const SHOP_VISIT = true # uiprivateshopbuilder.py:23
const SHOP_VISIT_COLOR = 0xFFf48042 # uiprivateshopbuilder.py:25
const SHOP_NORMAL_COLOR = 0xFFFFFFFF # uiprivateshopbuilder.py:26


# uiprivateshopbuilder.py:30 Clear
static func Clear():
	g_itemPriceDict = {}
	g_isBuildingPrivateShop = false
	g_privateShopAdvertisementBoardDict = {}


# uiprivateshopbuilder.py:41 IsPrivateShopItemPriceList
static func IsPrivateShopItemPriceList():
	return g_itemPriceDict


# uiprivateshopbuilder.py:44 IsBuildingPrivateShop
static func IsBuildingPrivateShop():
	return player.IsOpenPrivateShop() or g_isBuildingPrivateShop


# uiprivateshopbuilder.py:48 SetPrivateShopItemPrice
static func SetPrivateShopItemPrice(itemVNum, itemPrice):
	g_itemPriceDict[int(itemVNum)] = itemPrice


# uiprivateshopbuilder.py:52 GetPrivateShopItemPrice
static func GetPrivateShopItemPrice(itemVNum):
	if g_itemPriceDict.has(itemVNum):
		return g_itemPriceDict[itemVNum]
	return 0


# uiprivateshopbuilder.py:58 DeleteADBoard
static func DeleteADBoard(vid):
	if not g_privateShopAdvertisementBoardDict.has(vid):
		return

	var board = g_privateShopAdvertisementBoardDict[vid]
	if board.lastSeen > 0 and board.lastSeen + PrivateShopAdvertisementBoard.viewedPersistMinutes * 60 > app.GetTime():
		g_privateShopAdvertisementLastViewed[vid] = board.lastSeen

	g_privateShopAdvertisementBoardDict.erase(vid)


# uiprivateshopbuilder.py:70 ClearSign
static func ClearSign():
	# Defect: original iterates over g_privateShopAdvertisementBoardDict while deleting keys in DeleteADBoard.
	if g_privateShopAdvertisementBoardDict is Dictionary:
		for key in g_privateShopAdvertisementBoardDict.keys():
			DeleteADBoard(key)
	g_privateShopAdvertisementBoardDict = {}
	g_displayedBoardVIDList = []
	g_privateShopAdvertisementLastViewed = {}


# uiprivateshopbuilder.py:81 RefreshShopBoards
static func RefreshShopBoards():
	var showSalesText = systemSetting.IsShowSalesText()
	var allBoardVIDList = g_privateShopAdvertisementBoardDict.keys()
	var dictKeys: Array = []

	if showSalesText:
		var boardsDist: Dictionary = {}
		for vid in allBoardVIDList:
			var dist = player.GetCharacterDistance(vid)
			if dist > 3000:
				continue
			boardsDist[vid] = dist

		dictKeys = boardsDist.keys()
		dictKeys.sort_custom(func(a, b): return boardsDist[a] < boardsDist[b])
		if dictKeys.size() > 100:
			dictKeys = dictKeys.slice(0, 100)

	var combined: Array = [player.GetTargetVID(), chr.Pick()]
	combined.append_array(dictKeys)
	dictKeys = combined

	for vid in dictKeys:
		if not g_privateShopAdvertisementBoardDict.has(vid):
			continue

		var board = g_privateShopAdvertisementBoardDict[vid]
		board.Show()

		if board.bg == "purple" and board.lastSeen + board.viewedPersistMinutes * 60 < app.GetTime():
			board.MarkUnseen()

	for vid in g_displayedBoardVIDList:
		if not (vid in dictKeys) and g_privateShopAdvertisementBoardDict.has(vid):
			g_privateShopAdvertisementBoardDict[vid].Hide()

	g_displayedBoardVIDList = dictKeys


# uiprivateshopbuilder.py:129 PrivateShopAdvertisementBoard
class PrivateShopAdvertisementBoard extends ui.ThinBoard:
	const viewedPersistMinutes = 30

	var dlgShop = null
	var vid = null
	var title: String = ""
	var bg: String = "new"
	var lastSeen = 0
	var textLine = null

	# uiprivateshopbuilder.py:133 PrivateShopAdvertisementBoard.__init__
	func _init(p_dlgShop = null):
		super._init("UI_BOTTOM")
		self.dlgShop = p_dlgShop
		self.vid = null
		self.title = ""
		self.bg = "new"
		self.lastSeen = 0
		self.__MakeTextLine()

	# uiprivateshopbuilder.py:145 PrivateShopAdvertisementBoard.__MakeTextLine
	func __MakeTextLine():
		self.textLine = ui.TextLine_.new()
		self.textLine.SetParent(self)
		self.textLine.SetWindowHorizontalAlignCenter()
		self.textLine.SetWindowVerticalAlignCenter()
		self.textLine.SetHorizontalAlignCenter()
		self.textLine.SetVerticalAlignCenter()
		self.textLine.Show()

	# uiprivateshopbuilder.py:154 PrivateShopAdvertisementBoard.Open
	func Open(p_vid, text):
		self.vid = p_vid
		self.title = str(text)

		self.textLine.SetText(self.title)
		self.textLine.UpdateRect()
		self.SetSize(self.title.length() * 6 + 10 * 2, 10)
		if uiPrivateShopBuilder.g_privateShopAdvertisementLastViewed.has(p_vid):
			self.lastSeen = uiPrivateShopBuilder.g_privateShopAdvertisementLastViewed[p_vid]
		uiPrivateShopBuilder.g_privateShopAdvertisementBoardDict[p_vid] = self

	# uiprivateshopbuilder.py:165 PrivateShopAdvertisementBoard.UpdateTitle
	func UpdateTitle(text):
		self.title = str(text)

	# uiprivateshopbuilder.py:168 PrivateShopAdvertisementBoard.OnMouseLeftButtonDown
	func OnMouseLeftButtonDown():
		if self.dlgShop and self.vid != self.dlgShop.vid:
			self.dlgShop.Close()

	# uiprivateshopbuilder.py:171 PrivateShopAdvertisementBoard.OnMouseLeftButtonUp
	func OnMouseLeftButtonUp():
		if not self.vid:
			return false
		self.MarkSeen()
		net.SendOnClickPacket(self.vid)
		return true

	# uiprivateshopbuilder.py:178 PrivateShopAdvertisementBoard.UpdatePattern
	func UpdatePattern(p_name):
		if self.bg == p_name:
			return
		self.bg = p_name

	# uiprivateshopbuilder.py:183 PrivateShopAdvertisementBoard.MarkUnseen
	func MarkUnseen():
		self.UpdatePattern("new")
		self.textLine.SetPackedFontColor(uiPrivateShopBuilder.SHOP_NORMAL_COLOR)

	# uiprivateshopbuilder.py:187 PrivateShopAdvertisementBoard.MarkSeen
	func MarkSeen():
		self.lastSeen = app.GetTime()
		self.UpdatePattern("purple")
		self.textLine.SetPackedFontColor(uiPrivateShopBuilder.SHOP_VISIT_COLOR)

	# uiprivateshopbuilder.py:191 PrivateShopAdvertisementBoard.Destroy
	func Destroy():
		uiPrivateShopBuilder.DeleteADBoard(self.vid)

	# uiprivateshopbuilder.py:194 PrivateShopAdvertisementBoard.OnUpdate
	func OnUpdate():
		if self.IsShow():
			var pos = chr.GetProjectPosition(self.vid, 220)
			self.SetPosition(pos[0] - int(self.GetWidth() / 2), pos[1] - int(self.GetHeight() / 2))


# uiprivateshopbuilder.py:198 PrivateShopBuilder
class PrivateShopBuilder extends ui.ScriptWindow:
	var itemStock: Dictionary = {}
	var tooltipItem = null
	var priceInputBoard = null
	var _priceItemVNum: int = 0
	var _priceSourceWindowType: int = 0
	var _priceSourceSlotPos: int = 0
	var _priceTargetSlotPos: int = 0
	var days = 0
	var interface = null
	var title: String = ""

	var nameLine = null
	var itemSlot = null
	var btnOk = null
	var btnClose = null
	var titleBar = null

	# uiprivateshopbuilder.py:200 PrivateShopBuilder.__init__
	func _init():
		super._init()
		self.__LoadWindow()
		self.itemStock = {}
		self.tooltipItem = null
		self.priceInputBoard = null
		self.days = 0
		self.interface = null
		self.title = ""

	# uiprivateshopbuilder.py:214 PrivateShopBuilder.__LoadWindow
	func __LoadWindow():
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "UIScript/PrivateShopBuilder.py")

		self.nameLine = self.GetChild("NameLine")
		self.itemSlot = self.GetChild("ItemSlot")
		self.btnOk = self.GetChild("OkButton")
		self.btnClose = self.GetChild("CloseButton")
		self.titleBar = self.GetChild("TitleBar")

		self.btnOk.SetEvent(Callable(self, "OnOk"))
		self.btnClose.SetEvent(Callable(self, "OnClose"))
		self.titleBar.SetCloseEvent(Callable(self, "OnClose"))

		self.itemSlot.SetSelectEmptySlotEvent(Callable(self, "OnSelectEmptySlot"))
		self.itemSlot.SetSelectItemSlotEvent(Callable(self, "OnSelectItemSlot"))
		self.itemSlot.SetOverInItemEvent(Callable(self, "OnOverInItem"))
		self.itemSlot.SetOverOutItemEvent(Callable(self, "OnOverOutItem"))

	# uiprivateshopbuilder.py:242 PrivateShopBuilder.Destroy
	func Destroy():
		self.ClearDictionary()
		self.nameLine = null
		self.itemSlot = null
		self.btnOk = null
		self.btnClose = null
		self.titleBar = null
		self.priceInputBoard = null

	# uiprivateshopbuilder.py:253 PrivateShopBuilder.Open
	func Open(p_title, p_days = 0):
		self.days = p_days
		self.title = str(p_title)

		var dispTitle = self.title
		if dispTitle.length() > 25:
			dispTitle = dispTitle.substr(0, 22) + "..."

		self.itemStock = {}
		shop.ClearPrivateShopStock()
		self.nameLine.SetText(dispTitle)
		self.SetCenterPosition()
		self.Refresh()
		self.Show()
		self.SetTop()

		uiPrivateShopBuilder.g_isBuildingPrivateShop = true

	# uiprivateshopbuilder.py:272 PrivateShopBuilder.Close
	func Close():
		uiPrivateShopBuilder.g_isBuildingPrivateShop = false

		self.priceInputBoard = null
		self.title = ""
		self.itemStock = {}
		shop.ClearPrivateShopStock()
		self.Hide()

	# uiprivateshopbuilder.py:283 PrivateShopBuilder.SetItemToolTip
	func SetItemToolTip(p_tooltipItem):
		self.tooltipItem = p_tooltipItem

	# uiprivateshopbuilder.py:286 PrivateShopBuilder.Refresh
	func Refresh():
		for i in range(shop.SHOP_SLOT_COUNT):
			if not self.itemStock.has(i):
				self.itemSlot.ClearSlot(i)
				continue

			var pos = self.itemStock[i]
			var itemCount = player.GetItemCount(pos[0], pos[1])
			if itemCount <= 1:
				itemCount = 0
			self.itemSlot.SetItemSlot(i, player.GetItemIndex(pos[0], pos[1]), itemCount)

		self.itemSlot.RefreshSlot()

	# uiprivateshopbuilder.py:306 PrivateShopBuilder.OnSelectEmptySlot
	func OnSelectEmptySlot(selectedSlotPos):
		if mouseModule.mouseController.isAttached():
			var attachedSlotType = mouseModule.mouseController.GetAttachedType()
			var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
			mouseModule.mouseController.DeattachObject()

			if player.SLOT_TYPE_INVENTORY != attachedSlotType and player.SLOT_TYPE_DRAGON_SOUL_INVENTORY != attachedSlotType:
				return

			var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
			var itemVNum = player.GetItemIndex(attachedInvenType, attachedSlotPos)
			var count = player.GetItemCount(attachedInvenType, attachedSlotPos)
			item.SelectItem(itemVNum)

			if item.IsAntiFlag(item.ANTIFLAG_GIVE) or item.IsAntiFlag(item.ANTIFLAG_MYSHOP):
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PRIVATE_SHOP_CANNOT_SELL_ITEM"))
				return

			var board = uiCommon.MoneyInputDialog.new()
			board.SetTitle(localeInfo.Get("PRIVATE_SHOP_INPUT_PRICE_DIALOG_TITLE"))
			board.SetAcceptEvent(Callable(self, "AcceptInputPrice"))
			board.SetCancelEvent(Callable(self, "CancelInputPrice"))
			board.Open()

			var itemPrice = self.ReadFilePrice(itemVNum, count)
			if itemPrice > 0:
				board.SetValue(itemPrice)

			self.priceInputBoard = board
			self._priceItemVNum = itemVNum
			self._priceSourceWindowType = attachedInvenType
			self._priceSourceSlotPos = attachedSlotPos
			self._priceTargetSlotPos = selectedSlotPos

	# uiprivateshopbuilder.py:348 PrivateShopBuilder.OnSelectItemSlot
	func OnSelectItemSlot(selectedSlotPos):
		if mouseModule.mouseController.isAttached():
			snd.PlaySound("sound/ui/loginfail.wav")
			mouseModule.mouseController.DeattachObject()
		else:
			if not self.itemStock.has(selectedSlotPos):
				return

			var pos = self.itemStock[selectedSlotPos]
			shop.DelPrivateShopItemStock(pos[0], pos[1])
			snd.PlaySound("sound/ui/drop.wav")

			self.itemStock.erase(selectedSlotPos)
			self.Refresh()

	# uiprivateshopbuilder.py:367 PrivateShopBuilder.ReadFilePrice
	func ReadFilePrice(vnum, count):
		var dirPath = "user://lib/shops"
		DirAccess.make_dir_recursive_absolute(dirPath)
		var oldPrice: int = 0
		var filePath = dirPath + "/" + str(vnum) + "_" + str(count) + ".txt"
		if FileAccess.file_exists(filePath):
			var f = FileAccess.open(filePath, FileAccess.READ)
			if f != null:
				var line = f.get_line().strip_edges()
				if line.is_valid_int():
					oldPrice = int(line)
				f.close()
		return oldPrice

	# uiprivateshopbuilder.py:378 PrivateShopBuilder.SaveFilePrice
	func SaveFilePrice(vnum, count, price):
		var dirPath = "user://lib/shops"
		DirAccess.make_dir_recursive_absolute(dirPath)
		var filePath = dirPath + "/" + str(vnum) + "_" + str(count) + ".txt"
		var f = FileAccess.open(filePath, FileAccess.WRITE)
		if f != null:
			f.store_string(str(price))
			f.close()

	# uiprivateshopbuilder.py:387 PrivateShopBuilder.AcceptInputPrice
	func AcceptInputPrice():
		if not self.priceInputBoard:
			return true

		var text = str(self.priceInputBoard.GetText())
		if text.is_empty():
			return true

		if not text.is_valid_int():
			return true

		var price = int(text)
		if price <= 0:
			return true

		var attachedInvenType = self._priceSourceWindowType
		var sourceSlotPos = self._priceSourceSlotPos
		var targetSlotPos = self._priceTargetSlotPos

		for privatePos in self.itemStock.keys():
			var pair = self.itemStock[privatePos]
			if pair[0] == attachedInvenType and pair[1] == sourceSlotPos:
				shop.DelPrivateShopItemStock(pair[0], pair[1])
				self.itemStock.erase(privatePos)

		if not uiPrivateShopBuilder.IsPrivateShopItemPriceList().is_empty():
			uiPrivateShopBuilder.SetPrivateShopItemPrice(self._priceItemVNum, price)

		shop.AddPrivateShopItemStock(attachedInvenType, sourceSlotPos, targetSlotPos, price)
		var count = player.GetItemCount(attachedInvenType, sourceSlotPos)
		var vnum = player.GetItemIndex(attachedInvenType, sourceSlotPos)
		self.SaveFilePrice(vnum, count, price)
		self.itemStock[targetSlotPos] = [attachedInvenType, sourceSlotPos]
		snd.PlaySound("sound/ui/drop.wav")

		self.Refresh()

		self.priceInputBoard.Close()
		self.priceInputBoard = null
		return true

	# uiprivateshopbuilder.py:431 PrivateShopBuilder.CancelInputPrice
	func CancelInputPrice():
		if self.priceInputBoard:
			self.priceInputBoard.Close()
		self.priceInputBoard = null
		return true

	# uiprivateshopbuilder.py:435 PrivateShopBuilder.OnOk
	func OnOk():
		if self.title.is_empty():
			return

		if self.itemStock.is_empty():
			return

		shop.BuildPrivateShop(self.title, self.days)
		self.Close()

	# uiprivateshopbuilder.py:446 PrivateShopBuilder.OnClose
	func OnClose():
		self.Close()

	# uiprivateshopbuilder.py:449 PrivateShopBuilder.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Close()
		return true

	# uiprivateshopbuilder.py:453 PrivateShopBuilder.OnOverInItem
	func OnOverInItem(slotIndex):
		if self.tooltipItem:
			if self.itemStock.has(slotIndex):
				var pair = self.itemStock[slotIndex]
				self.tooltipItem.SetPrivateShopBuilderItem(pair[0], pair[1], slotIndex)

	# uiprivateshopbuilder.py:459 PrivateShopBuilder.OnOverOutItem
	func OnOverOutItem():
		if self.tooltipItem:
			self.tooltipItem.HideToolTip()
