extends "res://ui/ui/thin_board.gd"
## Port of `TargetBoard.InfoBoard` from `client/root/uitarget.py:29`.



# uitarget.py:30 ItemListBoxItem
class ItemListBoxItem extends "res://ui/ui/list_box_ex_new.gd".Item:

	var image = null
	var nameLine = null
	var rarity = null

	func _init(width = 0) -> void:
		super._init()
		image = ui.ExpandedImageBox.new()
		image.SetParent(self)
		image.Show()

		nameLine = ui.TextLine_.new()
		nameLine.SetParent(self)
		nameLine.SetPosition(32 + 5, 0)
		nameLine.Show()

		if app.ENABLE_SEND_TARGET_INFO_EXTENDED:
			rarity = ui.TextLine_.new()
			rarity.SetParent(self)
			rarity.SetPosition(32 + 5, 11)
			rarity.Show()

		SetSize(width, 32 + 5)

	func LoadImage(img, pName = null):
		image.LoadImage(img)
		SetSize(GetWidth(), image.GetHeight() + 5 * (image.GetHeight() / 32))
		if pName != null:
			SetText(pName)

	func SetText(text):
		nameLine.SetText(text)

	func SetRarity(pRarity):
		if pRarity <= 0 or rarity == null:
			return
		var real_rarity = pRarity / 10000
		rarity.SetText(str(GetRarity(real_rarity)))

	func GetRarity(pRarity):
		if pRarity >= 100:
			return "|cFFFFFFFFGarantat|r"
		elif pRarity < 100 and pRarity >= 70:
			return "|cFFFFFFFFCommon|r"
		elif pRarity < 70 and pRarity >= 50:
			return "|cFF32CD32Uncommon|r"
		elif pRarity < 50 and pRarity >= 30:
			return "|cFF9400D3Mythic|r"
		elif pRarity < 30 and pRarity >= 11:
			return "|cFF1E90FFRare|r"
		elif pRarity <= 10:
			return "|cFFFFD700Legendary|r"
		return ""

	func RefreshHeight():
		super.RefreshHeight()
		image.SetRenderingRect(0.0, 0.0 - float(removeTop) / float(GetHeight()), 0.0, 0.0 - float(removeBottom) / float(GetHeight()))
		image.SetPosition(0, -removeTop)


const MAX_ITEM_COUNT = 5
const EXP_BASE_LVDELTA = [
	1, 5, 10, 20, 30, 50, 70, 80, 85, 90, 92, 94, 96, 98, 100,
	100, 105, 110, 115, 120, 125, 130, 135, 140, 145, 150, 155, 160, 165, 170, 180,
]
const RESISTS = [29, 30, 31, 32, 33, 34]
const STONE_START_VNUM = 28030
const STONE_LAST_VNUM = 28042
const BOARD_WIDTH = 250

var RACE_FLAG_TO_NAME = {}
var SUB_RACE_FLAG_TO_NAME = {}
var AFFECT_DICT = {}
var MOB_RESISTS_MAX_NUM = 6

var race = 0
var hasItems = false
var itemTooltip = null
var stoneImg = null
var stoneVnum = null
var lastStoneVnum = 0
var nextStoneIconChange = 0.0
var scrollBar = null
var yPos = 7
var children = []


# uitarget.py:169 __init__
func _init() -> void:
	super._init()
	RACE_FLAG_TO_NAME = {
		1 << 0: localeInfo.Get("TARGET_INFO_RACE_ANIMAL"),
		1 << 1: localeInfo.Get("TARGET_INFO_RACE_UNDEAD"),
		1 << 2: localeInfo.Get("TARGET_INFO_RACE_DEVIL"),
		1 << 3: localeInfo.Get("TARGET_INFO_RACE_HUMAN"),
		1 << 4: localeInfo.Get("TARGET_INFO_RACE_ORC"),
		1 << 5: localeInfo.Get("TARGET_INFO_RACE_MILGYO"),
	}
	SUB_RACE_FLAG_TO_NAME = {
		1 << 11: localeInfo.Get("TARGET_INFO_RACE_ELEC"),
		1 << 12: localeInfo.Get("TARGET_INFO_RACE_FIRE"),
		1 << 13: localeInfo.Get("TARGET_INFO_RACE_ICE"),
		1 << 14: localeInfo.Get("TARGET_INFO_RACE_WIND"),
		1 << 15: localeInfo.Get("TARGET_INFO_RACE_EARTH"),
		1 << 16: localeInfo.Get("TARGET_INFO_RACE_DARK"),
	}
	AFFECT_DICT = {
		item.APPLY_RESIST_SWORD: localeInfo.Get("TARGET_INFO_RESIST_SWORD"),
		item.APPLY_RESIST_TWOHAND: localeInfo.Get("TARGET_INFO_RESIST_TWOHAND"),
		item.APPLY_RESIST_DAGGER: localeInfo.Get("TARGET_INFO_RESIST_DAGGER"),
		item.APPLY_RESIST_BELL: localeInfo.Get("TARGET_INFO_RESIST_BELL"),
		item.APPLY_RESIST_FAN: localeInfo.Get("TARGET_INFO_RESIST_FAN"),
		item.APPLY_RESIST_BOW: localeInfo.Get("TARGET_INFO_RESIST_BOW"),
	}

	HideCorners(LT)
	HideCorners(RT)
	HideLine(T)

	race = 0
	hasItems = false
	itemTooltip = uiToolTip.ItemToolTip.new()
	itemTooltip.HideToolTip()

	stoneImg = null
	stoneVnum = null
	lastStoneVnum = 0
	nextStoneIconChange = 0.0
	scrollBar = null

	SetSize(BOARD_WIDTH, 0)
	MOB_RESISTS_MAX_NUM = len(RESISTS)


# uitarget.py:194 __UpdatePosition
func __UpdatePosition(targetBoard):
	SetPosition(targetBoard.GetLeft() + (targetBoard.GetWidth() - GetWidth()) / 2, targetBoard.GetBottom() - 17)


# uitarget.py:197 Open
func Open(targetBoard, pRace):
	__LoadInformation(pRace)
	SetSize(BOARD_WIDTH, yPos + 10)
	__UpdatePosition(targetBoard)
	Show()


# uitarget.py:205 Refresh
func Refresh():
	__LoadInformation(race)
	SetSize(BOARD_WIDTH, yPos + 10)


# uitarget.py:209 Close
func Close():
	if itemTooltip != null:
		itemTooltip.HideToolTip()
	Hide()


# uitarget.py:213 __LoadInformation
func __LoadInformation(pRace):
	yPos = 7
	children = []
	race = pRace
	stoneImg = null
	stoneVnum = null
	nextStoneIconChange = 0.0

	__LoadInformation_Default(pRace)
	__LoadInformation_Race(pRace)
	__LoadInformation_Resists(pRace)
	__LoadInformation_Drops(pRace)


# uitarget.py:226 __LoadInformation_Default_GetHitRate
func __LoadInformation_Default_GetHitRate(pRace):
	var attacker_dx = nonplayer.GetMonsterDX(pRace)
	var attacker_level = nonplayer.GetMonsterLevel(pRace)
	var self_dx = player.GetStatus(player.DX)
	var self_level = player.GetStatus(player.LEVEL)

	var iARSrc = mini(90, (attacker_dx * 4 + attacker_level * 2) / 6)
	var iERSrc = mini(90, (self_dx * 4 + self_level * 2) / 6)

	var fAR = (float(iARSrc) + 210.0) / 300.0
	var fER = (float(iERSrc) * 2.0 + 5.0) / (float(iERSrc) + 95.0) * 3.0 / 10.0
	return fAR - fER


# uitarget.py:241 __LoadInformation_Default
func __LoadInformation_Default(pRace):
	AppendSeperator()
	AppendTextLine(localeInfo.Get("TARGET_INFO_MAX_HP") % localeInfo.NumberToString2(nonplayer.GetMonsterMaxHP(pRace)))

	var monsterLevel = nonplayer.GetMonsterLevel(pRace)
	var fHitRate = __LoadInformation_Default_GetHitRate(pRace)
	var dam = nonplayer.GetMonsterDamage(pRace)
	var iDamMin = int((dam[0] + nonplayer.GetMonsterST(pRace)) * 2 * fHitRate) + monsterLevel * 2
	var iDamMax = int((dam[1] + nonplayer.GetMonsterST(pRace)) * 2 * fHitRate) + monsterLevel * 2
	var iDef = player.GetStatus(player.DEF_GRADE) * (100 + player.GetStatus(player.DEF_BONUS)) / 100
	var fDamMulti = nonplayer.GetMonsterDamageMultiply(pRace)
	iDamMin = int(maxi(0, iDamMin - iDef) * fDamMulti)
	iDamMax = int(maxi(0, iDamMax - iDef) * fDamMulti)
	if iDamMin < 1:
		iDamMin = 1
	if iDamMax < 5:
		iDamMax = 5
	AppendTextLine(localeInfo.Get("TARGET_INFO_DAMAGE") % [str(iDamMin), str(iDamMax)])

	var idx = mini(len(EXP_BASE_LVDELTA) - 1, maxi(0, (monsterLevel + 15) - player.GetStatus(player.LEVEL)))
	var iExp = nonplayer.GetMonsterExp(pRace) * EXP_BASE_LVDELTA[idx] / 100
	AppendTextLine(localeInfo.Get("TARGET_INFO_EXP") % localeInfo.NumberToString2(int(iExp)))

	var GoldMin = nonplayer.GetMonsterGoldMin(pRace)
	var GoldMax = nonplayer.GetMonsterGoldMax(pRace)
	AppendTextLine(
		(localeInfo.Get("TARGET_INFO_GOLD_MIN") % ("Yang : " + str(localeInfo.NumberToString2(int(GoldMin)))))
		+ " ~ "
		+ (localeInfo.Get("TARGET_INFO_GOLD_MAX") % str(localeInfo.NumberToString2(int(GoldMax))))
	)

	var RegenCycle = nonplayer.GetMonsterRegenCycle(pRace)
	var RegenPercent = nonplayer.GetMonsterRegenPercent(pRace)
	AppendTextLine(localeInfo.Get("TARGET_INFO_REGEN") % [RegenPercent, RegenCycle])


# uitarget.py:277 __LoadInformation_Race
func __LoadInformation_Race(pRace):
	var dwRaceFlag = nonplayer.GetMonsterRaceFlag(pRace)
	AppendSeperator()

	var mainrace = ""
	var subrace = ""
	for i in range(17):
		var curFlag = 1 << i
		if (dwRaceFlag & curFlag) == curFlag:
			if RACE_FLAG_TO_NAME.has(curFlag):
				mainrace += str(RACE_FLAG_TO_NAME[curFlag]) + ", "
			elif SUB_RACE_FLAG_TO_NAME.has(curFlag):
				subrace += str(SUB_RACE_FLAG_TO_NAME[curFlag]) + ", "
	if nonplayer.IsMonsterStone(pRace):
		mainrace += str(localeInfo.Get("TARGET_INFO_RACE_METIN")) + ", "
	if mainrace == "":
		mainrace = localeInfo.Get("TARGET_INFO_NO_RACE")
	else:
		mainrace = mainrace.substr(0, len(mainrace) - 2)
	if subrace == "":
		subrace = localeInfo.Get("TARGET_INFO_NO_RACE")
	else:
		subrace = subrace.substr(0, len(subrace) - 2)

	AppendTextLine(localeInfo.Get("TARGET_INFO_MAINRACE") % mainrace)
	AppendTextLine(localeInfo.Get("TARGET_INFO_SUBRACE") % subrace)


# uitarget.py:304 __LoadInformation_Resists
func __LoadInformation_Resists(pRace):
	var stringaki = []
	for y in range(MOB_RESISTS_MAX_NUM):
		var resVal = nonplayer.GetMonsterResistsPercent(pRace, y)
		if resVal != 0:
			stringaki.append(AFFECT_DICT[RESISTS[y]] % resVal)
	if len(stringaki) != 0:
		AppendSeperator()
		AppendTextLine(localeInfo.Get("TARGET_INFO_RESISTS"))
		var i = 0
		while i < len(stringaki):
			var chunk = stringaki.slice(i, mini(i + 2, len(stringaki)))
			AppendTextLine(", ".join(chunk))
			i += 2


# uitarget.py:316 __LoadInformation_Drops
func __LoadInformation_Drops(pRace):
	AppendSeperator()
	var monsterInfoData = uiTarget.MONSTER_INFO_DATA

	if monsterInfoData.has(pRace):
		if len(monsterInfoData[pRace]["items"]) == 0:
			AppendTextLine(localeInfo.Get("TARGET_INFO_NO_ITEM_TEXT"))
			if scrollBar != null:
				scrollBar.Hide()
		else:
			var itemListBox = ui.ListBoxExNew.new(32 + 5, MAX_ITEM_COUNT)
			itemListBox.SetSize(GetWidth() - 15 * 2 - ui.ScrollBar_.SCROLLBAR_WIDTH, (32 + 5) * MAX_ITEM_COUNT)
			var height = 0
			for curItem in monsterInfoData[pRace]["items"]:
				if curItem.has("vnum_list"):
					height += AppendItem(itemListBox, curItem["vnum_list"], curItem["count"], curItem.get("rarity", 0))
				else:
					height += AppendItem(itemListBox, curItem["vnum"], curItem["count"], curItem.get("rarity", 0))
			if height < itemListBox.GetHeight():
				itemListBox.SetSize(itemListBox.GetWidth(), height)
			AppendWindow(itemListBox, 15)
			itemListBox.SetBasePos(0)

			if len(monsterInfoData[pRace]["items"]) > itemListBox.GetViewItemCount():
				var itemScrollBar = ui.ScrollBar_.new()
				itemScrollBar.SetParent(self)
				itemScrollBar.SetPosition(itemListBox.GetRight() + 6, itemListBox.GetTop())
				itemScrollBar.SetScrollBarSize(32 * MAX_ITEM_COUNT + 5 * (MAX_ITEM_COUNT - 1))
				if height > 0:
					itemScrollBar.SetMiddleBarSize(float(MAX_ITEM_COUNT) / float(height / (32 + 5)))
				itemScrollBar.Show()
				scrollBar = itemScrollBar
				itemListBox.SetScrollBar(itemScrollBar)
	else:
		AppendTextLine(localeInfo.Get("TARGET_INFO_NO_ITEM_TEXT"))
		if scrollBar != null:
			scrollBar.Hide()


# uitarget.py:359 AppendTextLine
func AppendTextLine(text):
	var textLine = ui.TextLine_.new()
	textLine.SetParent(self)
	textLine.SetWindowHorizontalAlignCenter()
	textLine.SetHorizontalAlignCenter()
	textLine.SetText(text)
	textLine.SetPosition(0, yPos)
	textLine.Show()
	children.append(textLine)
	yPos += 17


# uitarget.py:371 AppendSeperator
func AppendSeperator():
	var img = ui.ImageBox.new()
	img.LoadImage("d:/ymir work/ui/seperator.tga")
	AppendWindow(img)
	img.SetPosition(img.GetLeft(), img.GetTop() - 15)
	yPos -= 15


# uitarget.py:378 AppendItem
func AppendItem(listBox, vnums, count, pRarity = 0):
	var vnum
	if vnums is int:
		vnum = vnums
	else:
		vnum = vnums[0]

	item.SelectItem(vnum)
	var itemName = item.GetItemName()
	if not (vnums is int) and len(vnums) > 1:
		var sortedVnums = vnums.duplicate()
		sortedVnums.sort()
		var plusIdx = itemName.find("+")
		var realName = itemName.substr(0, plusIdx) if plusIdx >= 0 else itemName
		if item.GetItemType() == item.ITEM_TYPE_METIN:
			realName = localeInfo.Get("TARGET_INFO_STONE_NAME")
			itemName = realName + "+0 - +4"
		else:
			itemName = realName + "+" + str(sortedVnums[0] % 10) + " - +" + str(sortedVnums[len(sortedVnums) - 1] % 10)
		vnum = sortedVnums[len(sortedVnums) - 1]
		vnums = sortedVnums

	var myItem = ItemListBoxItem.new(listBox.GetWidth())
	myItem.LoadImage(item.GetIconImageFileName())
	if count <= 1:
		myItem.SetText(itemName)
	else:
		myItem.SetText("%dx %s" % [count, itemName])
	if app.ENABLE_SEND_TARGET_INFO_EXTENDED:
		myItem.SetRarity(pRarity)
	myItem.SAFE_SetOverInEvent(Callable(self, "OnShowItemTooltip"), vnum)
	myItem.SAFE_SetOverOutEvent(Callable(self, "OnHideItemTooltip"))
	listBox.AppendItem(myItem)

	if item.GetItemType() == item.ITEM_TYPE_METIN:
		stoneImg = myItem
		stoneVnum = vnums
		var lastV = vnums[len(vnums) - 1] if not (vnums is int) else vnums
		lastStoneVnum = STONE_LAST_VNUM + (lastV % 1000) / 100 * 100

	return myItem.GetHeight()


# uitarget.py:415 OnShowItemTooltip
func OnShowItemTooltip(vnum):
	if itemTooltip == null:
		return
	item.SelectItem(vnum)
	if item.GetItemType() == item.ITEM_TYPE_METIN:
		itemTooltip.isStone = true
		itemTooltip.isBook = false
		itemTooltip.isBook2 = false
		itemTooltip.SetItemToolTip(lastStoneVnum)
	else:
		itemTooltip.isStone = false
		itemTooltip.isBook = true
		itemTooltip.isBook2 = true
		itemTooltip.SetItemToolTip(vnum)


# uitarget.py:428 OnHideItemTooltip
func OnHideItemTooltip():
	if itemTooltip != null:
		itemTooltip.HideToolTip()


# uitarget.py:431 AppendWindow
func AppendWindow(wnd, x = 0, width = 0, height = 0):
	if width == 0:
		width = wnd.GetWidth()
	if height == 0:
		height = wnd.GetHeight()
	wnd.SetParent(self)
	if x == 0:
		wnd.SetPosition((GetWidth() - width) / 2, yPos)
	else:
		wnd.SetPosition(x, yPos)
	wnd.Show()
	children.append(wnd)
	yPos += height + 5


# uitarget.py:447 OnUpdate
func OnUpdate():
	if stoneImg != null and stoneVnum != null and app.GetTime() >= nextStoneIconChange:
		var nextImg = lastStoneVnum + 1
		if nextImg % 100 > STONE_LAST_VNUM % 100:
			nextImg -= (STONE_LAST_VNUM - STONE_START_VNUM) + 1
		lastStoneVnum = nextImg
		nextStoneIconChange = app.GetTime() + 2.5

		item.SelectItem(nextImg)
		var itemName = item.GetItemName()
		var plusIdx = itemName.find("+")
		var realName = (itemName.substr(0, plusIdx) if plusIdx >= 0 else itemName) + "+0 - +4"
		stoneImg.LoadImage(item.GetIconImageFileName(), realName)

		if itemTooltip != null and itemTooltip.IsShow() and itemTooltip.isStone:
			itemTooltip.SetItemToolTip(nextImg)
