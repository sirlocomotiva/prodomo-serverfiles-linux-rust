# PythonGridSlotWindow.cpp, PythonGridSlotWindow.h: UI::CGridSlotWindow, a slot window whose
# slots form an x by y grid, with items that cover several cells (the inventory, the safebox,
# the exchange).
#
# Switches, live in the release build: ENABLE_EXTEND_INVEN_SYSTEM (the attached slot number is
# folded onto one 45-slot page), the picked-area switch (SetPickedAreaRender) and
# ENABLE_FISH_EVENT (attached type 12, the fish puzzle pieces of irregular shape).
#
# The C++ out-parameter lookups answer the TSlot or null; GetPickedSlotList fills the Array it
# is given, as it fills the std::list.
class_name CGridSlotWindow
extends CSlotWindow

# The fish puzzle's attached type and its irregular pieces (ENABLE_FISH_EVENT):
# PythonGridSlotWindow.cpp:69 and :159 compare against these literals.
const _FISH_ATTACHED_TYPE := 12

var m_dwxCount: int = 0
var m_dwyCount: int = 0
var bPickedAreaRender: bool = true
var m_SlotVector: Array[TSlot] = []


# PythonGridSlotWindow.cpp:527 CGridSlotWindow::CGridSlotWindow. The original leaves m_dwxCount,
# m_dwyCount and bPickedAreaRender uninitialised until the first ArrangeGridSlot; here they start
# at __Initialize's values.
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)


# PythonGridSlotWindow.cpp:513 CGridSlotWindow::Type
static func Type() -> int:
	return "CGridSlotWindow".hash()


# PythonGridSlotWindow.cpp:519 CGridSlotWindow::OnIsType
func OnIsType(dwType: int) -> bool:
	if CGridSlotWindow.Type() == dwType:
		return true
	return super.OnIsType(dwType)


# PythonGridSlotWindow.h:21 SetPickedAreaRender
func SetPickedAreaRender(bFlag: bool) -> void:
	bPickedAreaRender = bFlag


# PythonGridSlotWindow.h:22 GetPickedAreaRender
func GetPickedAreaRender() -> bool:
	return bPickedAreaRender


# ENABLE_EXTEND_INVEN_SYSTEM (PythonGridSlotWindow.cpp:27-37 and :226-236): the attached slot
# number folded onto the first 45-slot page.
static func _FoldInventoryPage(dwSlotNumber: int) -> int:
	if dwSlotNumber > 44:
		if dwSlotNumber < 90:
			dwSlotNumber -= 45
		elif dwSlotNumber < 135:
			dwSlotNumber -= 90
		elif dwSlotNumber < 180:
			dwSlotNumber -= 135
		elif dwSlotNumber < 225:
			dwSlotNumber -= 180
	return dwSlotNumber


# ENABLE_FISH_EVENT (PythonGridSlotWindow.cpp:69-77 and :159-167): the cells of the picked area
# an irregular fish piece does not cover are dropped. The original erases inside a `for` that
# also steps the iterator, so the cell after each erased one is skipped and `pos` counts the
# visits, not the cells; that order is kept.
# Defect fix (ADR-0008): when the last cell is erased the original steps past `end()` (undefined
# behaviour); here the walk ends there.
static func _FishEraseCells(SlotList: Array, dwAttachedIndex: int) -> void:
	var it: int = 0
	var pos: int = 0
	while it < SlotList.size():
		if ((dwAttachedIndex == 6 and (pos == 1 or pos == 3))
				or (dwAttachedIndex == 3 and pos == 2)
				or (dwAttachedIndex == 4 and pos == 1)):
			SlotList.remove_at(it)
		it += 1
		pos += 1


static func _IsFishPiece(dwAttachedType: int, dwAttachedIndex: int) -> bool:
	return dwAttachedType == _FISH_ATTACHED_TYPE and (dwAttachedIndex == 3
			or dwAttachedIndex == 4 or dwAttachedIndex == 6)


# PythonGridSlotWindow.cpp:7 CGridSlotWindow::OnRenderPickingSlot: the area an attached icon
# would cover, white where it can go and red where it cannot (CheckMoving), or in use mode the
# item under it, yellow when the attached item can be used on it.
func OnRenderPickingSlot() -> void:
	var rkWndMgr: CWindowManager = CWindowManager.Instance()
	if not rkWndMgr.IsAttaching():
		return
	if not GetPickedAreaRender():
		return

	var kSize: Array = rkWndMgr.GetAttachingIconSize()
	var byWidth: int = kSize[0]
	var byHeight: int = kSize[1]

	var SlotList: Array = []
	if GetPickedSlotList(byWidth, byHeight, SlotList):
		var dwSlotNumber: int = _FoldInventoryPage(rkWndMgr.GetAttachingSlotNumber())
		var dwItemIndex: int = rkWndMgr.GetAttachingIndex()

		# UseMode
		if m_isUseMode:
			# the item picked, if any
			var pSlot: TSlot = SlotList[0]
			var pCenterSlot: TSlot = GetSlotPointer(pSlot.dwCenterSlotNumber)
			if pCenterSlot:
				if pCenterSlot.isItem:
					if m_isUsableItem:
						CPythonGraphic.Instance().SetDiffuseColor(1.0, 1.0, 0.0, 0.5)
					else:
						CPythonGraphic.Instance().SetDiffuseColor(1.0, 0.0, 0.0, 0.5)
					CPythonGraphic.Instance().RenderBar2d(m_rect.left + pCenterSlot.ixPosition,
							m_rect.top + pCenterSlot.iyPosition,
							m_rect.left + pCenterSlot.ixPosition
									+ pCenterSlot.byxPlacedItemSize * ITEM_WIDTH,
							m_rect.top + pCenterSlot.iyPosition
									+ pCenterSlot.byyPlacedItemSize * ITEM_HEIGHT)
					return

		# otherwise a move
		var dwAttachedType: int = rkWndMgr.GetAttachingType()
		var dwAttachedIndex: int = rkWndMgr.GetAttachingIndex()

		var SlotListForCheck: Array = SlotList.duplicate()
		if _IsFishPiece(dwAttachedType, dwAttachedIndex):
			_FishEraseCells(SlotListForCheck, dwAttachedIndex)

		if CheckMoving(dwSlotNumber, dwItemIndex, SlotListForCheck):
			CPythonGraphic.Instance().SetDiffuseColor(1.0, 1.0, 1.0, 0.5)
		else:
			CPythonGraphic.Instance().SetDiffuseColor(1.0, 0.0, 0.0, 0.5)

		var Rect := CWindow.RECT.new(m_rect.right, m_rect.bottom, 0, 0)
		var pSlotFish: TSlot = SlotList[0]
		var SecondRect := CWindow.RECT.new(m_rect.right, m_rect.bottom, 0, 0)

		if _IsFishPiece(dwAttachedType, dwAttachedIndex):
			Rect.left = mini(Rect.left, m_rect.left + pSlotFish.ixPosition)
			Rect.top = mini(Rect.top, m_rect.top + pSlotFish.iyPosition)
			Rect.right = maxi(Rect.right, m_rect.left + pSlotFish.ixPosition
					+ (32 if dwAttachedIndex == 3 else 64))
			Rect.bottom = maxi(Rect.bottom, m_rect.top + pSlotFish.iyPosition + 32)

			SecondRect.left = mini(SecondRect.left, m_rect.left + pSlotFish.ixPosition
					+ (0 if dwAttachedIndex == 3 else 32))
			SecondRect.top = mini(SecondRect.top, m_rect.top + pSlotFish.iyPosition + 32)
			SecondRect.right = maxi(SecondRect.right, m_rect.left + pSlotFish.ixPosition
					+ (96 if dwAttachedIndex == 6 else 64))
			SecondRect.bottom = maxi(SecondRect.bottom, m_rect.top + pSlotFish.iyPosition + 64)

			CPythonGraphic.Instance().RenderBar2d(Rect.left, Rect.top, Rect.right, Rect.bottom)
			CPythonGraphic.Instance().RenderBar2d(SecondRect.left, SecondRect.top,
					SecondRect.right, SecondRect.bottom)
		else:
			# Defect fix (ADR-0008): legacy sizes the bottom edge by the slot's placed width
			# (`byxPlacedItemSize * ITEM_HEIGHT`), so over a wide item the area reached below
			# the cells it covers; here the height is the placed height.
			for pSlot: TSlot in SlotList:
				Rect.left = mini(Rect.left, m_rect.left + pSlot.ixPosition)
				Rect.top = mini(Rect.top, m_rect.top + pSlot.iyPosition)
				Rect.right = maxi(Rect.right, m_rect.left + pSlot.ixPosition
						+ pSlot.byxPlacedItemSize * ITEM_WIDTH)
				Rect.bottom = maxi(Rect.bottom, m_rect.top + pSlot.iyPosition
						+ pSlot.byyPlacedItemSize * ITEM_HEIGHT)
			CPythonGraphic.Instance().RenderBar2d(Rect.left, Rect.top, Rect.right, Rect.bottom)


# PythonGridSlotWindow.cpp:143 CGridSlotWindow::GetPickedSlotPointer. Without an attached icon,
# CSlotWindow's. With one, the area it would cover is picked, and the answer is the item those
# cells belong to (its base slot), or the top-left cell of the area when the attached item is
# that item itself.
func GetPickedSlotPointer() -> TSlot:
	var rkWndMgr: CWindowManager = CWindowManager.Instance()
	if not rkWndMgr.IsAttaching():
		return super.GetPickedSlotPointer()

	var kSize: Array = rkWndMgr.GetAttachingIconSize()
	var byWidth: int = kSize[0]
	var byHeight: int = kSize[1]

	var SlotList: Array = []
	if not GetPickedSlotList(byWidth, byHeight, SlotList):
		return null

	# ENABLE_FISH_EVENT
	var dwAttachedType: int = rkWndMgr.GetAttachingType()
	var dwAttachedIndex: int = rkWndMgr.GetAttachingIndex()
	if _IsFishPiece(dwAttachedType, dwAttachedIndex):
		_FishEraseCells(SlotList, dwAttachedIndex)

	var pMinSlot: TSlot = null
	for pSlot: TSlot in SlotList:
		# NOTE: for an item of more than one cell, the top-left slot.
		if not pMinSlot:
			pMinSlot = pSlot
		else:
			if pSlot.dwSlotNumber < pMinSlot.dwSlotNumber \
					and pSlot.dwItemIndex != pMinSlot.dwItemIndex:
				pMinSlot = pSlot
			else:
				if not pMinSlot.isItem and pSlot.isItem \
						and pSlot.dwItemIndex == pMinSlot.dwItemIndex:
					pMinSlot = pSlot

	if not pMinSlot:
		return null

	var pCenterSlot: TSlot = GetSlotPointer(pMinSlot.dwCenterSlotNumber)
	if not pCenterSlot:
		return null

	var ppSlot: TSlot = pCenterSlot

	# an item is being held
	if rkWndMgr.IsAttaching():
		var dwSlotNumber: int = _FoldInventoryPage(rkWndMgr.GetAttachingSlotNumber())
		if dwSlotNumber == pCenterSlot.dwSlotNumber:
			ppSlot = pMinSlot

	return ppSlot


# PythonGridSlotWindow.cpp:249 CGridSlotWindow::GetPickedSlotList: the cells an icon of
# iWidth x iHeight would cover with the mouse on it, shifted back inside the grid. In use mode
# a single picked cell brings every cell of its item.
func GetPickedSlotList(iWidth: int, iHeight: int, pSlotPointerList: Array) -> bool:
	var kPos: Array = GetMouseLocalPosition()
	var lx: int = kPos[0]
	var ly: int = kPos[1]

	if lx < 0:
		return false
	if ly < 0:
		return false
	if lx >= _CWindow_GetWidth():
		return false
	if ly >= _CWindow_GetHeight():
		return false

	pSlotPointerList.clear()

	var kGrid: Array = GetPickedGridSlotPosition(lx, ly)
	if not kGrid.is_empty():
		var ix: int = kGrid[0]
		var iy: int = kGrid[1]
		var ixHalfStep: int = (iWidth / 2)

		var ixStart: int = ix - (ixHalfStep - (ixHalfStep % 2))
		var ixEnd: int = ix + ixHalfStep

		# FIXME (original): find the right formula - [levites]
		var iyStart: int = 0
		var iyEnd: int = 0

		if 1 == iHeight:
			iyStart = iy
			iyEnd = iy
		elif 2 == iHeight:
			iyStart = iy
			iyEnd = iy + 1
		elif 3 == iHeight:
			iyStart = iy - 1
			iyEnd = iy + 1

		if 1 == iWidth:
			ixStart = ix
			ixEnd = ix
		elif 2 == iWidth:
			ixStart = ix
			ixEnd = ix + 1
		elif 3 == iWidth:
			ixStart = ix - 1
			ixEnd = ix + 1

		if ixStart < 0:
			ixEnd += -ixStart
			ixStart = 0

		if iyStart < 0:
			iyEnd += -iyStart
			iyStart = 0

		if (ixEnd & 0xffffffff) >= m_dwxCount:
			var ixTemporary: int = ixEnd - m_dwxCount + 1
			ixStart -= ixTemporary
			ixEnd -= ixTemporary

		if (iyEnd & 0xffffffff) >= m_dwyCount:
			var iyTemporary: int = iyEnd - m_dwyCount + 1
			iyStart -= iyTemporary
			iyEnd -= iyTemporary

		for i in range(ixStart, ixEnd + 1):
			for j in range(iyStart, iyEnd + 1):
				var pSlot: TSlot = GetGridSlotPointer(i, j)
				if pSlot:
					pSlotPointerList.push_back(pSlot)

		# the exception for refine scrolls and the like
		if m_isUseMode and 1 == pSlotPointerList.size():
			var pMainSlot: TSlot = pSlotPointerList[0]
			for pSlot: TSlot in m_SlotVector:
				if pSlot.dwCenterSlotNumber == pMainSlot.dwCenterSlotNumber:
					if not pSlotPointerList.has(pSlot):
						pSlotPointerList.push_back(pSlot)

		if not pSlotPointerList.is_empty():
			return true

	return false


# PythonGridSlotWindow.cpp:371 CGridSlotWindow::GetGridSlotPointer. The index is a DWORD, so a
# negative column wraps as in the original.
func GetGridSlotPointer(ix: int, iy: int) -> TSlot:
	var dwSlotIndex: int = (ix + iy * m_dwxCount) & 0xffffffff
	if dwSlotIndex >= m_SlotVector.size():
		return null
	return m_SlotVector[dwSlotIndex]


# PythonGridSlotWindow.cpp:382 CGridSlotWindow::GetPickedGridSlotPosition: [x, y] of the first
# cell (column by column) holding the point, or [] when none does.
func GetPickedGridSlotPosition(ixLocal: int, iyLocal: int) -> Array:
	for x in range(m_dwxCount):
		for y in range(m_dwyCount):
			var pSlot: TSlot = GetGridSlotPointer(x, y)
			if not pSlot:
				continue
			if ixLocal >= pSlot.ixPosition:
				if iyLocal >= pSlot.iyPosition:
					if ixLocal <= pSlot.ixPosition + pSlot.ixCellSize:
						if iyLocal <= pSlot.iyPosition + pSlot.iyCellSize:
							return [x, y]
	return []


# PythonGridSlotWindow.cpp:405 CGridSlotWindow::ArrangeGridSlot: numbers the cells row by row
# from dwStartIndex, appends them column by column, and sizes the window to the grid.
func ArrangeGridSlot(dwStartIndex: int, dwxCount: int, dwyCount: int, ixSlotSize: int,
		iySlotSize: int, ixTemporarySize: int, iyTemporarySize: int) -> void:
	Destroy()

	m_dwxCount = dwxCount
	m_dwyCount = dwyCount

	m_SlotVector.clear()
	m_SlotVector.resize(dwxCount * dwyCount)

	for x in range(dwxCount):
		for y in range(dwyCount):
			var dwIndex: int = dwStartIndex + x + y * dwxCount
			var ixPosition: int = x * (ixSlotSize + ixTemporarySize)
			var iyPosition: int = y * (iySlotSize + iyTemporarySize)
			AppendSlot(dwIndex, ixPosition, iyPosition, ixSlotSize, iySlotSize)
			m_SlotVector[x + y * dwxCount] = m_SlotList[m_SlotList.size() - 1]

	var iWidth: int = dwxCount * (ixSlotSize + ixTemporarySize)
	var iHeight: int = dwyCount * (iySlotSize + iyTemporarySize)
	SetSize(iWidth, iHeight)


# PythonGridSlotWindow.cpp:432 CGridSlotWindow::OnRefreshSlot: every cell an item covers takes
# the item's slot number (dwCenterSlotNumber) and item index. The cells are found by index, so
# an item that runs past the last column marks the first cells of the next row, as in the
# original (the server never places one there).
func OnRefreshSlot() -> void:
	for x in range(m_dwxCount):
		for y in range(m_dwyCount):
			var pSlot: TSlot = GetGridSlotPointer(x, y)
			if not pSlot:
				continue
			pSlot.dwCenterSlotNumber = pSlot.dwSlotNumber

	for x in range(m_dwxCount):
		for y in range(m_dwyCount):
			var pSlot: TSlot = GetGridSlotPointer(x, y)
			if not pSlot:
				continue
			if pSlot.isItem:
				for xSub in range(pSlot.byxPlacedItemSize):
					for ySub in range(pSlot.byyPlacedItemSize):
						var pSubSlot: TSlot = GetGridSlotPointer(x + xSub, y + ySub)
						if not pSubSlot:
							continue
						pSubSlot.dwCenterSlotNumber = pSlot.dwSlotNumber
						pSubSlot.dwItemIndex = pSlot.dwItemIndex
			else:
				pSlot.dwItemIndex = 0


# PythonGridSlotWindow.cpp:473 CGridSlotWindow::CheckMoving: false when a cell of the area
# belongs to another item than the one being moved (dwSlotNumber is where it was picked up).
func CheckMoving(dwSlotNumber: int, dwItemIndex: int, c_rSlotList: Array) -> bool:
	if m_dwSlotStyle != SLOT_STYLE_PICK_UP:
		return true
	for pSlot: TSlot in c_rSlotList:
		if dwSlotNumber != pSlot.dwCenterSlotNumber:
			if 0 != pSlot.dwItemIndex or pSlot.dwCenterSlotNumber != pSlot.dwSlotNumber:
				if dwItemIndex != pSlot.dwItemIndex:
					return false
	return true


# PythonGridSlotWindow.cpp:495 CGridSlotWindow::Destroy
func Destroy() -> void:
	_CSlotWindow_Destroy()
	m_SlotVector.clear()
	_CGridSlotWindow___Initialize()


# PythonGridSlotWindow.cpp:504 CGridSlotWindow::__Initialize. It hides CSlotWindow::__Initialize,
# which CSlotWindow's constructor and Destroy call statically; GDScript would dispatch those
# calls here, so this one has its own name.
func _CGridSlotWindow___Initialize() -> void:
	m_dwxCount = 0
	m_dwyCount = 0
	bPickedAreaRender = true
