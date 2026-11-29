# grid.cpp, grid.h: CGrid, a width x height occupancy map in which an item of w x h cells is
# placed at a cell index (row * width + column). The original lives in
# client/source/EterPythonLib/grid.cpp (there is no EterBase copy); it has no `#ifdef`.
class_name CGrid
extends RefCounted

var m_iWidth: int = 0
var m_iHeight: int = 0
# char * m_pGrid: one byte per cell, 0 free and 1 taken.
var m_pGrid: PackedByteArray = PackedByteArray()


# grid.cpp:7 CGrid::CGrid
func _init(w: int, h: int) -> void:
	m_iWidth = w
	m_iHeight = h
	m_pGrid = PackedByteArray()
	m_pGrid.resize(m_iWidth * m_iHeight)
	m_pGrid.fill(0)


# grid.cpp:18 CGrid::Clear
func Clear() -> void:
	m_pGrid.fill(0)


# grid.cpp:23 CGrid::FindBlank: the first index, row by row, where w x h fits; -1 if none.
func FindBlank(w: int, h: int) -> int:
	if w > m_iWidth or h > m_iHeight:
		return -1
	for iRow in range(m_iHeight):
		for iCol in range(m_iWidth):
			var iIndex: int = iRow * m_iWidth + iCol
			if IsEmpty(iIndex, w, h):
				return iIndex
	return -1


# grid.cpp:45 CGrid::Put
func Put(iPos: int, w: int, h: int) -> bool:
	if not IsEmpty(iPos, w, h):
		return false
	for y in range(h):
		var iStart: int = iPos + (y * m_iWidth)
		m_pGrid[iStart] = 1
		var x: int = 1
		while x < w:
			m_pGrid[iStart + x] = 1
			x += 1
	return true


# grid.cpp:63 CGrid::Get: frees w x h cells from iPos.
# Defect fix (ADR-0008): legacy checks only that iPos is inside the grid, then writes w x h
# cells from it, so an item that runs past the last row or column wrote outside the buffer (a
# heap overrun). Here a cell outside the grid is skipped; every cell inside is freed as before.
func Get(iPos: int, w: int, h: int) -> void:
	if iPos < 0 or iPos >= m_iWidth * m_iHeight:
		return
	for y in range(h):
		var iStart: int = iPos + (y * m_iWidth)
		_SetCell(iStart, 0)
		var x: int = 1
		while x < w:
			_SetCell(iStart + x, 0)
			x += 1


func _SetCell(iIndex: int, byValue: int) -> void:
	if iIndex >= 0 and iIndex < m_pGrid.size():
		m_pGrid[iIndex] = byValue


# grid.cpp:79 CGrid::IsEmpty: false when the item would leave the grid or overlaps a taken cell.
# `iPos / m_iWidth` is C division on a non-negative iPos, as GDScript's.
func IsEmpty(iPos: int, w: int, h: int) -> bool:
	if iPos < 0:
		return false
	var iRow: int = iPos / m_iWidth
	if iRow + h > m_iHeight:
		return false
	if iPos + w > iRow * m_iWidth + m_iWidth:
		return false
	for y in range(h):
		var iStart: int = iPos + (y * m_iWidth)
		if m_pGrid[iStart]:
			return false
		var x: int = 1
		while x < w:
			if m_pGrid[iStart + x]:
				return false
			x += 1
	return true


# grid.cpp:109 CGrid::Print
func Print() -> void:
	print("Grid %s" % str(get_instance_id()))
	for y in range(m_iHeight):
		var strRow: String = ""
		for x in range(m_iWidth):
			strRow += "%d" % m_pGrid[y * m_iWidth + x]
		print(strRow)


# grid.cpp:122 CGrid::GetSize
func GetSize() -> int:
	return m_iWidth * m_iHeight
