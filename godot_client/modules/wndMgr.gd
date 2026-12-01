## Port of the "wndMgr" module (EterPythonLib/PythonWindowManagerModule.cpp): one static func per
## entry of the method table (PythonWindowManagerModule.cpp:2925-3166), with the Python name.
##
## A window handle is the CWindow object a Register* call returns (the original returns the
## pointer as an int). A call whose arguments the original refuses (`Py_BuildException`) reports
## the error with push_error and returns null, the GDScript form of the raised exception.
##
## Defect fix (ADR-0008): legacy casts the handle to the class a function expects (`(CTextLine
## *)pWindow`, `(CSlotWindow *)pWindow`, ...) without checking it, so a wrong handle wrote through
## a mistyped pointer. Here each cast checks the class first and a mismatch is an error. Where
## the original checks `IsType` itself, the same check and the same error stand.
##
## The slot windows (CSlotWindow, CGridSlotWindow) are another, later port; their functions find
## the class by name (CWindowManager.GetGlobalClass) and call the original method names on it.
class_name wndMgr
extends wndMgr_constants


static func _Exception(strFunc: String, strMsg: String = "bad arguments") -> Variant:
	push_error("wndMgr.%s: %s" % [strFunc, strMsg])
	return null


# PythonWindowManagerModule.cpp:6 PyTuple_GetWindow: a null handle fails.
static func _GetWindow(hWnd: Variant) -> CWindow:
	if hWnd is CWindow:
		return hWnd
	return null


# The checked form of the original's C-style cast to `kClass`.
static func _Cast(hWnd: Variant, kClass: Script) -> CWindow:
	var pWin: CWindow = _GetWindow(hWnd)
	if pWin and is_instance_of(pWin, kClass):
		return pWin
	return null


# `pWin->IsType(UI::<strClass>::Type())` then the cast, for the slot window classes.
static func _GetSlotWindow(hWnd: Variant, strClass: String = "CSlotWindow") -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return null
	var kScript: Script = CWindowManager.GetGlobalClass(strClass)
	if kScript == null:
		return null
	if not pWin.IsType(kScript.call("Type")):
		return null
	return pWin


# PythonWindowManagerModule.cpp:85 wndMgrSetMouseHandler
static func SetMouseHandler(poHandler: Object) -> Variant:
	CWindowManager.Instance().SetMouseHandler(poHandler)
	return null


# PythonWindowManagerModule.cpp:538 wndMgrSetScreenSize
static func SetScreenSize(width: Variant, height: Variant) -> Variant:
	CWindowManager.Instance().SetScreenSize(int(width), int(height))
	return null


# PythonWindowManagerModule.cpp:725 wndMgrGetScreenWidth
static func GetScreenWidth() -> int:
	return CWindowManager.Instance().GetScreenWidth()


# PythonWindowManagerModule.cpp:730 wndMgrGetScreenHeight
static func GetScreenHeight() -> int:
	return CWindowManager.Instance().GetScreenHeight()


# PythonWindowManagerModule.cpp:1818 wndMgrAttachIcon
static func AttachIcon(iType: Variant, iIndex: Variant, iSlotNumber: Variant, iWidth: Variant,
		iHeight: Variant) -> Variant:
	CWindowManager.Instance().AttachIcon(int(iType), int(iIndex), int(iSlotNumber), int(iWidth),
			int(iHeight))
	return null


# PythonWindowManagerModule.cpp:1840 wndMgrDeattachIcon
static func DeattachIcon() -> Variant:
	CWindowManager.Instance().DeattachIcon()
	return null


# PythonWindowManagerModule.cpp:1846 wndMgrSetAttachingFlag
static func SetAttachingFlag(bFlag: Variant) -> Variant:
	CWindowManager.Instance().SetAttachingFlag(int(bFlag) != 0)
	return null


# PythonWindowManagerModule.cpp:74 wndMgrGetAspect
static func GetAspect() -> float:
	return CWindowManager.Instance().GetAspect()


# PythonWindowManagerModule.cpp:715 wndMgrGetHyperlink: the hyperlink under the mouse, from the
# text instance port (CGraphicTextInstance::Hyperlink_GetText, at most 1023 characters).
static func GetHyperlink() -> String:
	return CGraphicTextInstance.Hyperlink_GetText()


# PythonWindowManagerModule.cpp:79 wndMgrOnceIgnoreMouseLeftButtonUpEvent
static func OnceIgnoreMouseLeftButtonUpEvent() -> Variant:
	CWindowManager.Instance().OnceIgnoreMouseLeftButtonUpEvent()
	return null


# PythonWindowManagerModule.cpp:96 wndMgrSetCanMouseEventSlot
static func SetCanMouseEventSlot(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWnd: Variant = _GetSlotWindow(hWnd)
	if not pSlotWnd:
		return _Exception("SetCanMouseEventSlot")
	pSlotWnd.SetCanMouseEventSlot(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:114 wndMgrSetCantMouseEventSlot
static func SetCantMouseEventSlot(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWnd: Variant = _GetSlotWindow(hWnd)
	if not pSlotWnd:
		return _Exception("SetCantMouseEventSlot")
	pSlotWnd.SetCantMouseEventSlot(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:132 wndMgrSetUsableSlotOnTopWnd
static func SetUsableSlotOnTopWnd(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWnd: Variant = _GetSlotWindow(hWnd)
	if not pSlotWnd:
		return _Exception("SetUsableSlotOnTopWnd")
	pSlotWnd.SetUsableSlotOnTopWnd(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:150 wndMgrSetUnusableSlotOnTopWnd
static func SetUnusableSlotOnTopWnd(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWnd: Variant = _GetSlotWindow(hWnd)
	if not pSlotWnd:
		return _Exception("SetUnusableSlotOnTopWnd")
	pSlotWnd.SetUnusableSlotOnTopWnd(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:57 wndMgrSetWheelTopWindow (__BL_MOUSE_WHEEL_TOP_WINDOW__)
static func SetWheelTopWindow(hWnd: Variant) -> Variant:
	var pWindow: CWindow = _GetWindow(hWnd)
	if not pWindow:
		return _Exception("SetWheelTopWindow")
	CWindowManager.Instance().SetWheelTopWindow(pWindow)
	return null


# PythonWindowManagerModule.cpp:67 wndMgrClearWheelTopWindow
static func ClearWheelTopWindow() -> Variant:
	CWindowManager.Instance().ClearWheelTopWindow()
	return null


# PythonWindowManagerModule.cpp:2904 wndMgrGetItemIndex
static func GetItemIndex(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("GetItemIndex")
	return int(pSlotWin.GetItemIndex(int(iSlotIndex)))


# PythonWindowManagerModule.cpp:172 wndMgrRegister
static func Register(po: Object, szLayer: String) -> Variant:
	var pWindow: CWindow = CWindowManager.Instance().RegisterWindow(po, szLayer)
	if not pWindow:
		return _Exception("Register")
	return pWindow


# PythonWindowManagerModule.cpp:190 wndMgrRegisterSlotWindow
static func RegisterSlotWindow(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterSlotWindow(po, szLayer)


# PythonWindowManagerModule.cpp:204 wndMgrRegisterGridSlotWindow
static func RegisterGridSlotWindow(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterGridSlotWindow(po, szLayer)


# PythonWindowManagerModule.cpp:218 wndMgrRegisterTextLine
static func RegisterTextLine(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterTextLine(po, szLayer)


# PythonWindowManagerModule.cpp:232 wndMgrRegisterMarkBox
static func RegisterMarkBox(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterMarkBox(po, szLayer)


# PythonWindowManagerModule.cpp:246 wndMgrRegisterImageBox
static func RegisterImageBox(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterImageBox(po, szLayer)


# PythonWindowManagerModule.cpp:260 wndMgrRegisterExpandedImageBox
static func RegisterExpandedImageBox(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterExpandedImageBox(po, szLayer)


# PythonWindowManagerModule.cpp:274 wndMgrRegisterAniImageBox
static func RegisterAniImageBox(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterAniImageBox(po, szLayer)


# PythonWindowManagerModule.cpp:288 wndMgrRegisterButton
static func RegisterButton(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterButton(po, szLayer)


# PythonWindowManagerModule.cpp:302 wndMgrRegisterRadioButton
static func RegisterRadioButton(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterRadioButton(po, szLayer)


# PythonWindowManagerModule.cpp:316 wndMgrRegisterToggleButton
static func RegisterToggleButton(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterToggleButton(po, szLayer)


# PythonWindowManagerModule.cpp:330 wndMgrRegisterDragButton
static func RegisterDragButton(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterDragButton(po, szLayer)


# PythonWindowManagerModule.cpp:344 wndMgrRegisterBox
static func RegisterBox(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterBox(po, szLayer)


# PythonWindowManagerModule.cpp:357 wndMgrRegisterBar
static func RegisterBar(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterBar(po, szLayer)


# PythonWindowManagerModule.cpp:371 wndMgrRegisterLine
static func RegisterLine(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterLine(po, szLayer)


# PythonWindowManagerModule.cpp:385 wndMgrRegisterBar3D
static func RegisterBar3D(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterBar3D(po, szLayer)


# PythonWindowManagerModule.cpp:399 wndMgrRegisterNumberLine
static func RegisterNumberLine(po: Object, szLayer: String) -> Variant:
	return CWindowManager.Instance().RegisterNumberLine(po, szLayer)


# PythonWindowManagerModule.cpp:414 wndMgrDestroy
static func Destroy(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("Destroy")
	CWindowManager.Instance().DestroyWindow(pWin)
	return null


# PythonWindowManagerModule.cpp:766 wndMgrAddFlag. stricmp: the flag name ignores case.
static func AddFlag(hWnd: Variant, pszFlag: String) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("AddFlag")
	if not pszFlag.is_empty():
		match pszFlag.to_lower():
			"movable":
				pWin.AddFlag(CWindow.FLAG_MOVABLE)
			"limit":
				pWin.AddFlag(CWindow.FLAG_LIMIT)
			"dragable":
				pWin.AddFlag(CWindow.FLAG_DRAGABLE)
			"attach":
				pWin.AddFlag(CWindow.FLAG_ATTACH)
			"restrict_x":
				pWin.AddFlag(CWindow.FLAG_RESTRICT_X)
			"restrict_y":
				pWin.AddFlag(CWindow.FLAG_RESTRICT_Y)
			"float":
				pWin.AddFlag(CWindow.FLAG_FLOAT)
			"not_pick":
				pWin.AddFlag(CWindow.FLAG_NOT_PICK)
			"ignore_size":
				pWin.AddFlag(CWindow.FLAG_IGNORE_SIZE)
			"rtl":
				pWin.AddFlag(CWindow.FLAG_RTL)
			"ltr":
				pWin.RemoveFlag(CWindow.FLAG_RTL)
			"window_without_alpha":
				pWin.AddFlag(CWindow.FLAG_IS_BOARD_WITHOUT_ALPHA)
			"animate":
				pWin.AddFlag(CWindow.FLAG_ANIMATED_BOARD)
			_:
				push_error("Unknown window flag %s" % pszFlag)
	return null


# PythonWindowManagerModule.cpp:812 GetFlag. Defect fix (ADR-0008): legacy spells the movable
# flag "moveable" here and "movable" in AddFlag, so RemoveFlag(hWnd, "movable") was refused as an
# unknown flag; the name is AddFlag's. (No root script calls RemoveFlag.)
static func _GetFlag(pszFlag: String) -> int:
	match pszFlag.to_lower():
		"movable":
			return CWindow.FLAG_MOVABLE
		"dragable":
			return CWindow.FLAG_DRAGABLE
		"attach":
			return CWindow.FLAG_ATTACH
		"restrict_x":
			return CWindow.FLAG_RESTRICT_X
		"restrict_y":
			return CWindow.FLAG_RESTRICT_Y
		"float":
			return CWindow.FLAG_FLOAT
		"not_pick":
			return CWindow.FLAG_NOT_PICK
		"ignore_size":
			return CWindow.FLAG_IGNORE_SIZE
		"rtl":
			return CWindow.FLAG_RTL
		"animate":
			return CWindow.FLAG_ANIMATED_BOARD
	return 0


# PythonWindowManagerModule.cpp:839 wndMgrRemoveFlag
static func RemoveFlag(hWnd: Variant, pszFlag: String) -> Variant:
	var win: CWindow = _GetWindow(hWnd)
	if not win:
		return _Exception("RemoveFlag")
	if not pszFlag.is_empty():
		var flag: int = _GetFlag(pszFlag)
		if not flag:
			push_error("Unknown window flag %s" % pszFlag)
		else:
			win.RemoveFlag(flag)
	return null


# PythonWindowManagerModule.cpp:529 wndMgrIsRTL
static func IsRTL(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("IsRTL")
	return 1 if pWin.IsFlag(CWindow.FLAG_RTL) else 0


# PythonWindowManagerModule.cpp:477 wndMgrSetName
static func SetName(hWnd: Variant, szName: String) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("SetName")
	pWin.SetName(szName)
	return null


# PythonWindowManagerModule.cpp:606 wndMgrGetName
static func GetName(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("GetName")
	return pWin.GetName()


# PythonWindowManagerModule.cpp:490 wndMgrSetTop
static func SetTop(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("SetTop")
	CWindowManager.Instance().SetTop(pWin)
	return null


# PythonWindowManagerModule.cpp:500 wndMgrShow
static func Show(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("Show")
	pWin.Show()
	return null


# PythonWindowManagerModule.cpp:510 wndMgrHide
static func Hide(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("Hide")
	pWin.Hide()
	return null


# PythonWindowManagerModule.cpp:520 wndMgrIsShow
static func IsShow(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("IsShow")
	return 1 if pWin.IsShow() else 0


# PythonWindowManagerModule.cpp:551 wndMgrSetParent
static func SetParent(hWnd: Variant, hParent: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	var pParentWin: CWindow = _GetWindow(hParent)
	if not pWin or not pParentWin:
		return _Exception("SetParent")
	CWindowManager.Instance().SetParent(pWin, pParentWin)
	return null


# PythonWindowManagerModule.cpp:564 wndMgrSetPickAlways
static func SetPickAlways(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("SetPickAlways")
	CWindowManager.Instance().SetPickAlways(pWin)
	return null


# PythonWindowManagerModule.cpp:424 wndMgrIsFocus
static func IsFocus(hWnd: Variant) -> Variant:
	var pWindow: CWindow = _GetWindow(hWnd)
	if not pWindow:
		return _Exception("IsFocus")
	return 1 if pWindow == CWindowManager.Instance().GetActivateWindow() else 0


# PythonWindowManagerModule.cpp:433 wndMgrSetFocus
static func SetFocus(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("SetFocus")
	CWindowManager.Instance().ActivateWindow(pWin)
	return null


# PythonWindowManagerModule.cpp:443 wndMgrKillFocus: with a window, only when it has the focus;
# without one (or with a null handle), whatever has it.
static func KillFocus(hWnd: Variant = null) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if pWin:
		if pWin == CWindowManager.Instance().GetActivateWindow():
			CWindowManager.Instance().DeactivateWindow()
	else:
		CWindowManager.Instance().DeactivateWindow()
	return null


# PythonWindowManagerModule.cpp:461 wndMgrLock
static func Lock(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("Lock")
	CWindowManager.Instance().LockWindow(pWin)
	return null


# PythonWindowManagerModule.cpp:471 wndMgrUnlock
# The C++ reads no argument; ui.py's Window.Unlock passes self.hWnd, which Python ignored, so
# the port takes it and ignores it too.
static func Unlock(_ignored: Variant = null) -> Variant:
	CWindowManager.Instance().UnlockWindow()
	return null


# PythonWindowManagerModule.cpp:574 wndMgrSetWndSize
static func SetWindowSize(hWnd: Variant, width: Variant, height: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("SetWindowSize")
	pWin.SetSize(int(width), int(height))
	return null


# PythonWindowManagerModule.cpp:590 wndMgrSetWndPosition
static func SetWindowPosition(hWnd: Variant, x: Variant, y: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("SetWindowPosition")
	pWin.SetPosition(int(x), int(y))
	return null


# PythonWindowManagerModule.cpp:615 wndMgrGetWndWidth (CWindow::GetWidth, the window's width
# even for an image box)
static func GetWindowWidth(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("GetWindowWidth")
	return pWin._CWindow_GetWidth()


# PythonWindowManagerModule.cpp:624 wndMgrGetWndHeight
static func GetWindowHeight(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("GetWindowHeight")
	return pWin._CWindow_GetHeight()


# PythonWindowManagerModule.cpp:633 wndMgrGetWndLocalPosition
static func GetWindowLocalPosition(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("GetWindowLocalPosition")
	return pWin.GetPosition()


# PythonWindowManagerModule.cpp:645 wndMgrGetWndGlobalPosition
static func GetWindowGlobalPosition(hWnd: Variant) -> Variant:
	var pWindow: CWindow = _GetWindow(hWnd)
	if not pWindow:
		return _Exception("GetWindowGlobalPosition")
	var rRect: CWindow.RECT = pWindow.GetRect()
	return [rRect.left, rRect.top]


# PythonWindowManagerModule.cpp:655 wndMgrGetWindowRect: (left, top, width, height)
static func GetWindowRect(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("GetWindowRect")
	var rRect: CWindow.RECT = pWin.GetRect()
	return [rRect.left, rRect.top, rRect.right - rRect.left, rRect.bottom - rRect.top]


# PythonWindowManagerModule.cpp:665 wndMgrSetWindowHorizontalAlign (CWindow's, through a
# CWindow *, even for a text line)
static func SetWindowHorizontalAlign(hWnd: Variant, iAlign: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("SetWindowHorizontalAlign")
	pWin._CWindow_SetHorizontalAlign(int(iAlign))
	return null


# PythonWindowManagerModule.cpp:679 wndMgrSetWindowVerticalAlign
static func SetWindowVerticalAlign(hWnd: Variant, iAlign: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("SetWindowVerticalAlign")
	pWin._CWindow_SetVerticalAlign(int(iAlign))
	return null


# PythonWindowManagerModule.cpp:757 wndMgrGetChildCount
static func GetChildCount(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("GetChildCount")
	return pWin.GetChildCount()


# PythonWindowManagerModule.cpp:747 wndMgrIsPickedWindow
static func IsPickedWindow(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("IsPickedWindow")
	var pPickedWin: CWindow = CWindowManager.Instance().GetPointWindow()
	return 1 if pWin == pPickedWin else 0


# PythonWindowManagerModule.cpp:693 wndMgrIsIn: whether the window is the one the mouse points
# at (not a rectangle test).
# The C++ reads only argument 0; ui.py's Window.IsIn passes checkChilds too, which Python
# ignored, so the port takes it and ignores it too.
static func IsIn(hWnd: Variant, _ignored: Variant = null) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("IsIn")
	return 1 if pWin == CWindowManager.Instance().GetPointWindow() else 0


# PythonWindowManagerModule.cpp:704 wndMgrGetMouseLocalPosition
static func GetMouseLocalPosition(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("GetMouseLocalPosition")
	return pWin.GetMouseLocalPosition()


# PythonWindowManagerModule.cpp:735 wndMgrGetMousePosition
static func GetMousePosition() -> Array:
	return CWindowManager.Instance().GetMousePosition()


# PythonWindowManagerModule.cpp:742 wndMgrIsDragging
static func IsDragging() -> int:
	return 1 if CWindowManager.Instance().IsDragging() else 0


# PythonWindowManagerModule.cpp:861 wndMgrSetLimitBias
static func SetLimitBias(hWnd: Variant, l: Variant, r: Variant, t: Variant,
		b: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("SetLimitBias")
	pWin.SetLimitBias(int(l), int(r), int(t), int(b))
	return null


# PythonWindowManagerModule.cpp:884 wndMgrUpdateRect
static func UpdateRect(hWnd: Variant) -> Variant:
	var pWin: CWindow = _GetWindow(hWnd)
	if not pWin:
		return _Exception("UpdateRect")
	pWin.UpdateRect()
	return null


# PythonWindowManagerModule.cpp:894 wndMgrAppendSlot
static func AppendSlot(hWnd: Variant, iIndex: Variant, ixPosition: Variant, iyPosition: Variant,
		ixCellSize: Variant, iyCellSize: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("AppendSlot")
	pSlotWin.AppendSlot(int(iIndex), int(ixPosition), int(iyPosition), int(ixCellSize),
			int(iyCellSize))
	return null


# PythonWindowManagerModule.cpp:929 wndMgrArrangeSlot
static func ArrangeSlot(hWnd: Variant, iStartIndex: Variant, ixCellCount: Variant,
		iyCellCount: Variant, ixCellSize: Variant, iyCellSize: Variant, ixBlank: Variant,
		iyBlank: Variant) -> Variant:
	var pGridSlotWin: Variant = _GetSlotWindow(hWnd, "CGridSlotWindow")
	if not pGridSlotWin:
		return _Exception("ArrangeSlot", "not a grid window")
	pGridSlotWin.ArrangeGridSlot(int(iStartIndex), int(ixCellCount), int(iyCellCount),
			int(ixCellSize), int(iyCellSize), int(ixBlank), int(iyBlank))
	return null


# PythonWindowManagerModule.cpp:1262 wndMgrClearSlot
static func ClearSlot(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("ClearSlot")
	pSlotWin.ClearSlot(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:1281 wndMgrClearAllSlot
static func ClearAllSlot(hWnd: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("ClearAllSlot")
	pSlotWin.ClearAllSlot()
	return null


# PythonWindowManagerModule.cpp:1296 wndMgrHasSlot
static func HasSlot(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("HasSlot")
	return int(pSlotWin.HasSlot(int(iSlotIndex)))


# The optional diffuse colour tuple of SetSlot and SetCardSlot: missing is white; present, it
# must hold four numbers. Returns null for a malformed tuple.
static func _GetDiffuseColor(pTuple: Variant) -> Variant:
	if pTuple == null:
		return Color(1.0, 1.0, 1.0, 1.0)
	if not (pTuple is Array) or (pTuple as Array).size() != 4:
		return null
	return Color(float(pTuple[0]), float(pTuple[1]), float(pTuple[2]), float(pTuple[3]))


# PythonWindowManagerModule.cpp:1314 wndMgrSetSlot. `iImageHandle` is the image the item module
# hands out (a CGraphicImage pointer in the original), passed through unchanged.
static func SetSlot(hWnd: Variant, iSlotIndex: Variant, iItemIndex: Variant, iWidth: Variant,
		iHeight: Variant, iImageHandle: Variant, pTuple: Variant = null) -> Variant:
	var diffuseColor: Variant = _GetDiffuseColor(pTuple)
	if diffuseColor == null:
		return _Exception("SetSlot")
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetSlot")
	pSlotWin.SetSlot(int(iSlotIndex), int(iItemIndex), int(iWidth), int(iHeight), iImageHandle,
			diffuseColor)
	return null


# PythonWindowManagerModule.cpp:1371 wndMgrSetCardSlot
static func SetCardSlot(hWnd: Variant, iSlotIndex: Variant, iItemIndex: Variant, iWidth: Variant,
		iHeight: Variant, c_szFileName: String, pTuple: Variant = null) -> Variant:
	var diffuseColor: Variant = _GetDiffuseColor(pTuple)
	if diffuseColor == null:
		return _Exception("SetCardSlot")
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetCardSlot")
	pSlotWin.SetCardSlot(int(iSlotIndex), int(iItemIndex), int(iWidth), int(iHeight),
			c_szFileName, diffuseColor)
	return null


# PythonWindowManagerModule.cpp:2610 wndMgrSetSlotID
static func SetSlotID(hWnd: Variant, iSlotIndex: Variant, id: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetSlotID")
	pSlotWin.SetSlotID(int(iSlotIndex), int(id))
	return null


# PythonWindowManagerModule.cpp:1428 wndMgrSetSlotCount
static func SetSlotCount(hWnd: Variant, iSlotIndex: Variant, iCount: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetSlotCount")
	pSlotWin.SetSlotCount(int(iSlotIndex), int(iCount))
	return null


# PythonWindowManagerModule.cpp:2685 wndMgrSetSlotDiffuseColor. The type is read as a BYTE.
static func SetSlotDiffuseColor(hWnd: Variant, iSlotIndex: Variant, blType: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetSlotDiffuseColor")
	pSlotWin.SetNewSlotDiffuseColor(int(iSlotIndex), int(blType) & 0xff)
	return null


# PythonWindowManagerModule.cpp:2707 wndMgrSetSlotFlashEffect
static func SetSlotFlashEffect(hWnd: Variant, iSlotIndex: Variant, bActive: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetSlotFlashEffect")
	pSlotWin.SetNewSlotFlashEffect(int(iSlotIndex), true if bActive else false)
	return null


# PythonWindowManagerModule.cpp:20 wndMgrSetClippingMaskRect (__BL_CLIP_MASK__)
static func SetClippingMaskRect(hWnd: Variant, left: Variant, top: Variant, right: Variant,
		bottom: Variant) -> Variant:
	var pWindow: CWindow = _GetWindow(hWnd)
	if not pWindow:
		return _Exception("SetClippingMaskRect")
	pWindow.SetClippingMaskRect(CWindow.RECT.new(int(left), int(top), int(right), int(bottom)))
	return null


# PythonWindowManagerModule.cpp:40 wndMgrSetClippingMaskWindow (__BL_CLIP_MASK__)
static func SetClippingMaskWindow(hWnd: Variant, hMaskWnd: Variant) -> Variant:
	var pWindow: CWindow = _GetWindow(hWnd)
	var pMaskWindow: CWindow = _GetWindow(hMaskWnd)
	if not pWindow or not pMaskWindow:
		return _Exception("SetClippingMaskWindow")
	pWindow.SetClippingMaskWindow(pMaskWindow)
	return null


# PythonWindowManagerModule.cpp:2851 wndMgrIsDisable: CButton::IsDisable, which answers TRUE for an
# enabled button (a Quirk, kept; c_button.gd).
static func IsDisable(hWnd: Variant) -> Variant:
	var pWindow: CWindow = _Cast(hWnd, CButton)
	if not pWindow:
		return _Exception("IsDisable")
	return 1 if (pWindow as CButton).IsDisable() else 0


# PythonWindowManagerModule.cpp:2860 wndMgrSetButtonDiffuseColor
static func SetButtonDiffuseColor(hWnd: Variant, fr: Variant, fg: Variant, fb: Variant,
		fa: Variant) -> Variant:
	var pWindow: CWindow = _Cast(hWnd, CButton)
	if not pWindow:
		return _Exception("SetButtonDiffuseColor")
	(pWindow as CButton).SetDiffuseColor(float(fr), float(fg), float(fb), float(fa))
	return null


# PythonWindowManagerModule.cpp:1451 wndMgrSetSlotCountNew
static func SetSlotCountNew(hWnd: Variant, iSlotIndex: Variant, iGrade: Variant,
		iCount: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetSlotCountNew")
	pSlotWin.SetSlotCountNew(int(iSlotIndex), int(iGrade), int(iCount))
	return null


# PythonWindowManagerModule.cpp:1478 wndMgrSetSlotCoolTime. The elapsed time is optional (0).
static func SetSlotCoolTime(hWnd: Variant, iSlotIndex: Variant, fCoolTime: Variant,
		fElapsedTime: Variant = 0.0) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetSlotCoolTime")
	pSlotWin.SetSlotCoolTime(int(iSlotIndex), float(fCoolTime), float(fElapsedTime))
	return null


# PythonWindowManagerModule.cpp:1504 wndMgrSetToggleSlot: does nothing (the original asserts in a
# debug build only).
static func SetToggleSlot(_hWnd: Variant = null, _a: Variant = null, _b: Variant = null) -> Variant:
	return null


# PythonWindowManagerModule.cpp:1510 wndMgrActivateSlot
static func ActivateSlot(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("ActivateSlot")
	pSlotWin.ActivateNewSlot(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:1532 wndMgrDeactivateSlot
static func DeactivateSlot(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("DeactivateSlot")
	pSlotWin.DeactivateNewSlot(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:1554 wndMgrEnableSlot
static func EnableSlot(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("EnableSlot")
	pSlotWin.EnableSlot(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:1572 wndMgrDisableSlot
static func DisableSlot(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("DisableSlot")
	pSlotWin.DisableSlot(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:1590 wndMgrShowSlotBaseImage
static func ShowSlotBaseImage(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("ShowSlotBaseImage")
	pSlotWin.ShowSlotBaseImage(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:1608 wndMgrHideSlotBaseImage
static func HideSlotBaseImage(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("HideSlotBaseImage")
	pSlotWin.HideSlotBaseImage(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:1626 wndMgrSetSlotType
static func SetSlotType(hWnd: Variant, iType: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetSlotType")
	pSlotWin.SetSlotType(int(iType))
	return null


# PythonWindowManagerModule.cpp:1645 wndMgrSetSlotStyle
static func SetSlotStyle(hWnd: Variant, iStyle: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetSlotStyle")
	pSlotWin.SetSlotStyle(int(iStyle))
	return null


# PythonWindowManagerModule.cpp:975 wndMgrSetSlotBaseImage
static func SetSlotBaseImage(hWnd: Variant, szFileName: String, fr: Variant, fg: Variant,
		fb: Variant, fa: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetSlotBaseImage", "not a slot window")
	pSlotWin.SetSlotBaseImage(szFileName, float(fr), float(fg), float(fb), float(fa))
	return null


# PythonWindowManagerModule.cpp:1010 wndMgrSetCoverButton
static func SetCoverButton(hWnd: Variant, iSlotIndex: Variant, szUpImageName: String,
		szOverImageName: String, szDownImageName: String, szDisableImageName: String,
		iLeftButtonEnable: Variant, iRightButtonEnable: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetCoverButton")
	pSlotWin.SetCoverButton(int(iSlotIndex), szUpImageName, szOverImageName, szDownImageName,
			szDisableImageName, int(iLeftButtonEnable), int(iRightButtonEnable))
	return null


# PythonWindowManagerModule.cpp:1046 wndMgrEnableCoverButton
static func EnableCoverButton(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("EnableCoverButton")
	pSlotWin.EnableCoverButton(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:1062 wndMgrDisableCoverButton
static func DisableCoverButton(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("DisableCoverButton")
	pSlotWin.DisableCoverButton(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:1078 wndMgrIsDisableCoverButton
static func IsDisableCoverButton(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("IsDisableCoverButton")
	return int(pSlotWin.IsDisableCoverButton(int(iSlotIndex)))


# PythonWindowManagerModule.cpp:1092 wndMgrSetAlwaysRenderCoverButton
static func SetAlwaysRenderCoverButton(hWnd: Variant, iSlotIndex: Variant,
		bAlwaysRender: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetAlwaysRenderCoverButton")
	pSlotWin.SetAlwaysRenderCoverButton(int(iSlotIndex), true if bAlwaysRender else false)
	return null


# PythonWindowManagerModule.cpp:1113 wndMgrAppendSlotButton
static func AppendSlotButton(hWnd: Variant, szUpImageName: String, szOverImageName: String,
		szDownImageName: String) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("AppendSlotButton")
	pSlotWin.AppendSlotButton(szUpImageName, szOverImageName, szDownImageName)
	return null


# PythonWindowManagerModule.cpp:1135 wndMgrAppendRequirementSignImage
static func AppendRequirementSignImage(hWnd: Variant, szImageName: String) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("AppendRequirementSignImage")
	pSlotWin.AppendRequirementSignImage(szImageName)
	return null


# PythonWindowManagerModule.cpp:1151 wndMgrShowSlotButton
static func ShowSlotButton(hWnd: Variant, iSlotNumber: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("ShowSlotButton")
	pSlotWin.ShowSlotButton(int(iSlotNumber))
	return null


# PythonWindowManagerModule.cpp:1167 wndMgrHideAllSlotButton
static func HideAllSlotButton(hWnd: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("HideAllSlotButton")
	pSlotWin.HideAllSlotButton()
	return null


# PythonWindowManagerModule.cpp:1179 wndMgrShowRequirementSign
static func ShowRequirementSign(hWnd: Variant, iSlotNumber: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("ShowRequirementSign")
	pSlotWin.ShowRequirementSign(int(iSlotNumber))
	return null


# PythonWindowManagerModule.cpp:1195 wndMgrHideRequirementSign
static func HideRequirementSign(hWnd: Variant, iSlotNumber: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("HideRequirementSign")
	pSlotWin.HideRequirementSign(int(iSlotNumber))
	return null


# PythonWindowManagerModule.cpp:1211 wndMgrRefreshSlot
static func RefreshSlot(hWnd: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("RefreshSlot")
	pSlotWin.RefreshSlot()
	return null


# PythonWindowManagerModule.cpp:1226 wndMgrSetUseMode
static func SetUseMode(hWnd: Variant, iFlag: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetUseMode")
	pSlotWin.SetUseMode(int(iFlag))
	return null


# PythonWindowManagerModule.cpp:1244 wndMgrSetUsableItem
static func SetUsableItem(hWnd: Variant, iFlag: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SetUsableItem")
	pSlotWin.SetUsableItem(int(iFlag))
	return null


# PythonWindowManagerModule.cpp:1664 wndMgrSelectSlot
static func SelectSlot(hWnd: Variant, iIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("SelectSlot")
	pSlotWin.SelectSlot(int(iIndex))
	return null


# PythonWindowManagerModule.cpp:1683 wndMgrClearSelected
static func ClearSelected(hWnd: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("ClearSelected")
	pSlotWin.ClearSelected()
	return null


# PythonWindowManagerModule.cpp:1698 wndMgrGetSelectedSlotCount
static func GetSelectedSlotCount(hWnd: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("GetSelectedSlotCount")
	return int(pSlotWin.GetSelectedSlotCount())


# PythonWindowManagerModule.cpp:1711 wndMgrGetSelectedSlotNumber
static func GetSelectedSlotNumber(hWnd: Variant, iSlotNumber: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("GetSelectedSlotNumber")
	return int(pSlotWin.GetSelectedSlotNumber(int(iSlotNumber)))


# PythonWindowManagerModule.cpp:1727 wndMgrIsSelectedSlot (CSlotWindow::isSelectedSlot)
static func IsSelectedSlot(hWnd: Variant, iSlotNumber: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("IsSelectedSlot")
	return int(pSlotWin.isSelectedSlot(int(iSlotNumber)))


# PythonWindowManagerModule.cpp:1743 wndMgrGetSlotCount
static func GetSlotCount(hWnd: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("GetSlotCount")
	return int(pSlotWin.GetSlotCount())


# PythonWindowManagerModule.cpp:1756 wndMgrLockSlot
static func LockSlot(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("LockSlot")
	pSlotWin.LockSlot(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:1773 wndMgrUnlockSlot
static func UnlockSlot(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("UnlockSlot")
	pSlotWin.UnlockSlot(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:1789 wndBarSetColor: a Bar3D takes three colours, every other
# window one, through the virtual CWindow::SetColor (a no-op on windows that do not override it).
static func SetColor(hWnd: Variant, iColor: Variant, iRightColor: Variant = null,
		iCenterColor: Variant = null) -> Variant:
	var pWindow: CWindow = _GetWindow(hWnd)
	if not pWindow:
		return _Exception("SetColor")
	if pWindow.IsType(CBar3D.Type()):
		if iRightColor == null or iCenterColor == null:
			return _Exception("SetColor")
		(pWindow as CBar3D).SetColor(int(iColor), int(iRightColor), int(iCenterColor))
	else:
		pWindow.SetColor(int(iColor))
	return null


# The checked `(UI::CTextLine *)pWindow` cast of the wndText functions.
static func _TextLine(hWnd: Variant) -> CTextLine:
	return _Cast(hWnd, CTextLine) as CTextLine


# PythonWindowManagerModule.cpp:1857 wndTextSetMax
static func SetMax(hWnd: Variant, iMax: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetMax")
	pWindow.SetMax(int(iMax))
	return null


# PythonWindowManagerModule.cpp:1869 wndTextSetHorizontalAlign (the text's alignment)
static func SetHorizontalAlign(hWnd: Variant, iType: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetHorizontalAlign")
	pWindow.SetHorizontalAlign(int(iType))
	return null


# PythonWindowManagerModule.cpp:1881 wndTextSetVerticalAlign
static func SetVerticalAlign(hWnd: Variant, iType: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetVerticalAlign")
	pWindow.SetVerticalAlign(int(iType))
	return null


# PythonWindowManagerModule.cpp:1893 wndTextSetSecret
static func SetSecret(hWnd: Variant, iFlag: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetSecret")
	pWindow.SetSecret(int(iFlag))
	return null


# PythonWindowManagerModule.cpp:1905 wndTextSetOutline
static func SetOutline(hWnd: Variant, iFlag: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetOutline")
	pWindow.SetOutline(int(iFlag))
	return null


# PythonWindowManagerModule.cpp:1917 wndTextSetFeather
static func SetFeather(hWnd: Variant, iFlag: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetFeather")
	pWindow.SetFeather(int(iFlag))
	return null


# PythonWindowManagerModule.cpp:1929 wndTextSetMultiLine
static func SetMultiLine(hWnd: Variant, iFlag: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetMultiLine")
	pWindow.SetMultiLine(int(iFlag))
	return null


# PythonWindowManagerModule.cpp:2007 wndTextSetText
static func SetText(hWnd: Variant, szText: String) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetText")
	pWindow.SetText(szText)
	return null


# PythonWindowManagerModule.cpp:1941 wndTextSetFontName
static func SetFontName(hWnd: Variant, szFontName: String) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetFontName")
	pWindow.SetFontName(szFontName)
	return null


# PythonWindowManagerModule.cpp:1953 wndTextSetFontColor: (hWnd, color) or (hWnd, r, g, b), the
# latter packed as bytes B, G, R, A=255 of a little-endian DWORD, each `(BYTE)(255.0f * f)`.
static func SetFontColor(hWnd: Variant, a1: Variant, a2: Variant = null,
		a3: Variant = null) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetFontColor")
	if a2 == null and a3 == null:
		pWindow.SetFontColor(int(a1) & 0xffffffff)
	elif a2 != null and a3 != null:
		var fr: float = float(a1)
		var fg: float = float(a2)
		var fb: float = float(a3)
		var fa: float = 1.0
		var dwColor: int = (int(255.0 * fa) & 0xff) << 24
		dwColor |= (int(255.0 * fr) & 0xff) << 16
		dwColor |= (int(255.0 * fg) & 0xff) << 8
		dwColor |= int(255.0 * fb) & 0xff
		pWindow.SetFontColor(dwColor)
	else:
		return _Exception("SetFontColor")
	return null


# PythonWindowManagerModule.cpp:1995 wndTextSetLimitWidth
static func SetLimitWidth(hWnd: Variant, fWidth: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetLimitWidth")
	pWindow.SetLimitWidth(float(fWidth))
	return null


# PythonWindowManagerModule.cpp:2019 wndTextGetText
static func GetText(hWnd: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("GetText")
	return pWindow.GetText()


# PythonWindowManagerModule.cpp:2028 wndTextGetTextSize
static func GetTextSize(hWnd: Variant) -> Variant:
	var pkTextLine: CTextLine = _TextLine(hWnd)
	if not pkTextLine:
		return _Exception("GetTextSize")
	return pkTextLine.GetTextSize()


# PythonWindowManagerModule.cpp:2044 wndTextShowCursor
# The C++ reads only argument 0; ui.py's EditLine.OnSetFocus passes TRUE too, which Python
# ignored, so the port takes it and ignores it too.
static func ShowCursor(hWnd: Variant, _ignored: Variant = null) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("ShowCursor")
	pWindow.ShowCursor()
	return null


# PythonWindowManagerModule.cpp:2054 wndTextHideCursor
static func HideCursor(hWnd: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("HideCursor")
	pWindow.HideCursor()
	return null


# PythonWindowManagerModule.cpp:2064 wndTextGetCursorPosition
static func GetCursorPosition(hWnd: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("GetCursorPosition")
	return pWindow.GetCursorPosition()


# PythonWindowManagerModule.cpp:2072 wndNumberSetNumber
static func SetNumber(hWnd: Variant, szNumber: String) -> Variant:
	var pWindow: CNumberLine = _Cast(hWnd, CNumberLine) as CNumberLine
	if not pWindow:
		return _Exception("SetNumber")
	pWindow.SetNumber(szNumber)
	return null


# PythonWindowManagerModule.cpp:2086 wndNumberSetNumberHorizontalAlignCenter
static func SetNumberHorizontalAlignCenter(hWnd: Variant) -> Variant:
	var pWindow: CNumberLine = _Cast(hWnd, CNumberLine) as CNumberLine
	if not pWindow:
		return _Exception("SetNumberHorizontalAlignCenter")
	pWindow.SetHorizontalAlign(CWindow.HORIZONTAL_ALIGN_CENTER)
	return null


# PythonWindowManagerModule.cpp:2097 wndNumberSetNumberHorizontalAlignRight
static func SetNumberHorizontalAlignRight(hWnd: Variant) -> Variant:
	var pWindow: CNumberLine = _Cast(hWnd, CNumberLine) as CNumberLine
	if not pWindow:
		return _Exception("SetNumberHorizontalAlignRight")
	pWindow.SetHorizontalAlign(CWindow.HORIZONTAL_ALIGN_RIGHT)
	return null


# PythonWindowManagerModule.cpp:2108 wndNumberSetPath
static func SetPath(hWnd: Variant, szPath: String) -> Variant:
	var pWindow: CNumberLine = _Cast(hWnd, CNumberLine) as CNumberLine
	if not pWindow:
		return _Exception("SetPath")
	pWindow.SetPath(szPath)
	return null


# PythonWindowManagerModule.cpp:2135 wndMarkBox_SetImage: does nothing.
static func MarkBox_SetImage(_hWnd: Variant = null, _a: Variant = null) -> Variant:
	return null


# PythonWindowManagerModule.cpp:2122 wndMarkBox_SetImageFilename
static func MarkBox_SetImageFilename(hWnd: Variant, szFileName: String) -> Variant:
	var pWindow: CMarkBox = _Cast(hWnd, CMarkBox) as CMarkBox
	if not pWindow:
		return _Exception("MarkBox_SetImageFilename")
	pWindow.LoadImage(szFileName)
	return null


# PythonWindowManagerModule.cpp:2141 wndMarkBox_Load: does nothing.
static func MarkBox_Load(_hWnd: Variant = null) -> Variant:
	return null


# PythonWindowManagerModule.cpp:2147 wndMarkBox_SetIndex
static func MarkBox_SetIndex(hWnd: Variant, nIndex: Variant) -> Variant:
	var pWindow: CMarkBox = _Cast(hWnd, CMarkBox) as CMarkBox
	if not pWindow:
		return _Exception("MarkBox_SetIndex")
	pWindow.SetIndex(int(nIndex))
	return null


# PythonWindowManagerModule.cpp:2161 wndMarkBox_SetScale
static func MarkBox_SetScale(hWnd: Variant, fScale: Variant) -> Variant:
	var pWindow: CMarkBox = _Cast(hWnd, CMarkBox) as CMarkBox
	if not pWindow:
		return _Exception("MarkBox_SetScale")
	pWindow.SetScale(float(fScale))
	return null


# PythonWindowManagerModule.cpp:2176 wndMarkBox_SetDiffuseColor
static func MarkBox_SetDiffuseColor(hWnd: Variant, fr: Variant, fg: Variant, fb: Variant,
		fa: Variant) -> Variant:
	var pWindow: CMarkBox = _Cast(hWnd, CMarkBox) as CMarkBox
	if not pWindow:
		return _Exception("MarkBox_SetDiffuseColor")
	pWindow.SetDiffuseColor(float(fr), float(fg), float(fb), float(fa))
	return null


# PythonWindowManagerModule.cpp:2200 wndImageLoadImage
static func LoadImage(hWnd: Variant, szFileName: String) -> Variant:
	var pWindow: CImageBox = _Cast(hWnd, CImageBox) as CImageBox
	if not pWindow:
		return _Exception("LoadImage")
	if not pWindow.LoadImage(szFileName):
		return _Exception("LoadImage", "Failed to load image (filename: %s)" % szFileName)
	return null


# PythonWindowManagerModule.cpp:2215 wndImageSetDiffuseColor
static func SetDiffuseColor(hWnd: Variant, fr: Variant, fg: Variant, fb: Variant,
		fa: Variant) -> Variant:
	var pWindow: CImageBox = _Cast(hWnd, CImageBox) as CImageBox
	if not pWindow:
		return _Exception("SetDiffuseColor")
	pWindow.SetDiffuseColor(float(fr), float(fg), float(fb), float(fa))
	return null


# PythonWindowManagerModule.cpp:2238 wndImageGetWidth (the image's width)
static func GetWidth(hWnd: Variant) -> Variant:
	var pWindow: CImageBox = _Cast(hWnd, CImageBox) as CImageBox
	if not pWindow:
		return _Exception("GetWidth")
	return pWindow.GetWidth()


# PythonWindowManagerModule.cpp:2247 wndImageGetHeight
static func GetHeight(hWnd: Variant) -> Variant:
	var pWindow: CImageBox = _Cast(hWnd, CImageBox) as CImageBox
	if not pWindow:
		return _Exception("GetHeight")
	return pWindow.GetHeight()


# PythonWindowManagerModule.cpp:2256 wndImageSetScale
static func SetScale(hWnd: Variant, fx: Variant, fy: Variant) -> Variant:
	var pWindow: CExpandedImageBox = _Cast(hWnd, CExpandedImageBox) as CExpandedImageBox
	if not pWindow:
		return _Exception("SetScale")
	pWindow.SetScale(float(fx), float(fy))
	return null


# PythonWindowManagerModule.cpp:2272 wndImageSetOrigin
static func SetOrigin(hWnd: Variant, fx: Variant, fy: Variant) -> Variant:
	var pWindow: CExpandedImageBox = _Cast(hWnd, CExpandedImageBox) as CExpandedImageBox
	if not pWindow:
		return _Exception("SetOrigin")
	pWindow.SetOrigin(float(fx), float(fy))
	return null


# PythonWindowManagerModule.cpp:2288 wndImageSetRotation
static func SetRotation(hWnd: Variant, fRotation: Variant) -> Variant:
	var pWindow: CExpandedImageBox = _Cast(hWnd, CExpandedImageBox) as CExpandedImageBox
	if not pWindow:
		return _Exception("SetRotation")
	pWindow.SetRotation(float(fRotation))
	return null


# PythonWindowManagerModule.cpp:2301 wndImageSetRenderingRect: an expanded or an animated image
# box; any other window is left alone.
static func SetRenderingRect(hWnd: Variant, fLeft: Variant, fTop: Variant, fRight: Variant,
		fBottom: Variant) -> Variant:
	var pWindow: CWindow = _GetWindow(hWnd)
	if not pWindow:
		return _Exception("SetRenderingRect")
	if pWindow.IsType(CExpandedImageBox.Type()):
		(pWindow as CExpandedImageBox).SetRenderingRect(float(fLeft), float(fTop), float(fRight),
				float(fBottom))
	elif pWindow.IsType(CAniImageBox.Type()):
		(pWindow as CAniImageBox).SetRenderingRect(float(fLeft), float(fTop), float(fRight),
				float(fBottom))
	return null


# PythonWindowManagerModule.cpp:2326 wndImageSetRenderingMode
static func SetRenderingMode(hWnd: Variant, iMode: Variant) -> Variant:
	var pWindow: CWindow = _GetWindow(hWnd)
	if not pWindow:
		return _Exception("SetRenderingMode")
	if pWindow.IsType(CExpandedImageBox.Type()):
		(pWindow as CExpandedImageBox).SetRenderingMode(int(iMode))
	return null


# PythonWindowManagerModule.cpp:2340 wndImageSetDelay: read as a float, truncated by the
# SetDelay(int) call.
static func SetDelay(hWnd: Variant, fDelay: Variant) -> Variant:
	var pWindow: CAniImageBox = _Cast(hWnd, CAniImageBox) as CAniImageBox
	if not pWindow:
		return _Exception("SetDelay")
	pWindow.SetDelay(int(float(fDelay)))
	return null


# PythonWindowManagerModule.cpp:2353 wndImageAppendImage
static func AppendImage(hWnd: Variant, szFileName: String) -> Variant:
	var pWindow: CAniImageBox = _Cast(hWnd, CAniImageBox) as CAniImageBox
	if not pWindow:
		return _Exception("AppendImage")
	pWindow.AppendImage(szFileName)
	return null


# PythonWindowManagerModule.cpp:2887 wndSetAniImgScale
static func SetAniImgScale(hWnd: Variant, fScaleX: Variant, fScaleY: Variant) -> Variant:
	var pWindow: CAniImageBox = _Cast(hWnd, CAniImageBox) as CAniImageBox
	if not pWindow:
		return _Exception("SetAniImgScale")
	pWindow.SetAniImgScale(float(fScaleX), float(fScaleY))
	return null


# The checked `(UI::CButton *)pWindow` cast of the wndButton functions.
static func _Button(hWnd: Variant) -> CButton:
	return _Cast(hWnd, CButton) as CButton


# PythonWindowManagerModule.cpp:2367 wndButtonSetUpVisual
static func SetUpVisual(hWnd: Variant, szFileName: String) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("SetUpVisual")
	pWindow.SetUpVisual(szFileName)
	return null


# PythonWindowManagerModule.cpp:2380 wndButtonSetOverVisual
static func SetOverVisual(hWnd: Variant, szFileName: String) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("SetOverVisual")
	pWindow.SetOverVisual(szFileName)
	return null


# PythonWindowManagerModule.cpp:2393 wndButtonSetDownVisual
static func SetDownVisual(hWnd: Variant, szFileName: String) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("SetDownVisual")
	pWindow.SetDownVisual(szFileName)
	return null


# PythonWindowManagerModule.cpp:2406 wndButtonSetDisableVisual
static func SetDisableVisual(hWnd: Variant, szFileName: String) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("SetDisableVisual")
	pWindow.SetDisableVisual(szFileName)
	return null


# PythonWindowManagerModule.cpp:2419 wndButtonGetUpVisualFileName
static func GetUpVisualFileName(hWnd: Variant) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("GetUpVisualFileName")
	return pWindow.GetUpVisualFileName()


# PythonWindowManagerModule.cpp:2427 wndButtonGetOverVisualFileName
static func GetOverVisualFileName(hWnd: Variant) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("GetOverVisualFileName")
	return pWindow.GetOverVisualFileName()


# PythonWindowManagerModule.cpp:2435 wndButtonGetDownVisualFileName
static func GetDownVisualFileName(hWnd: Variant) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("GetDownVisualFileName")
	return pWindow.GetDownVisualFileName()


# PythonWindowManagerModule.cpp:2443 wndButtonFlash
static func Flash(hWnd: Variant) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("Flash")
	pWindow.Flash()
	return null


# PythonWindowManagerModule.cpp:2453 wndButtonEnable
static func Enable(hWnd: Variant) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("Enable")
	pWindow.Enable()
	return null


# PythonWindowManagerModule.cpp:2463 wndButtonDisable
static func Disable(hWnd: Variant) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("Disable")
	pWindow.Disable()
	return null


# PythonWindowManagerModule.cpp:2473 wndButtonDown
static func Down(hWnd: Variant) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("Down")
	pWindow.Down()
	return null


# PythonWindowManagerModule.cpp:2483 wndButtonSetUp
static func SetUp(hWnd: Variant) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("SetUp")
	pWindow.SetUp()
	return null


# PythonWindowManagerModule.cpp:2516 wndButtonIsDown
static func IsDown(hWnd: Variant) -> Variant:
	var pWindow: CButton = _Button(hWnd)
	if not pWindow:
		return _Exception("IsDown")
	return 1 if pWindow.IsPressed() else 0


# PythonWindowManagerModule.cpp:2526 wndMgrSetPickedAreaRender
static func SetPickedAreaRender(hWnd: Variant, iFlag: Variant) -> Variant:
	var pGridSlotWin: Variant = _GetSlotWindow(hWnd, "CGridSlotWindow")
	if not pGridSlotWin:
		return _Exception("SetPickedAreaRender", "not a grid window")
	pGridSlotWin.SetPickedAreaRender(true if int(iFlag) else false)
	return null


# PythonWindowManagerModule.cpp:2548 wndMgrDeleteCoverButton
static func DeleteCoverButton(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("DeleteCoverButton")
	pSlotWin.DeleteCoverButton(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:2564 wndMgrSetDisableDeattach (ENABLE_FISH_EVENT)
static func SetDisableDeattach(bFlag: Variant) -> Variant:
	CWindowManager.Instance().SetDisableDeattach(true if int(bFlag) else false)
	return null


# PythonWindowManagerModule.cpp:2574 wndImageResetFrame
static func ResetFrame(hWnd: Variant) -> Variant:
	var pWindow: CAniImageBox = _Cast(hWnd, CAniImageBox) as CAniImageBox
	if not pWindow:
		return _Exception("ResetFrame")
	pWindow.ResetFrame()
	return null


# PythonWindowManagerModule.cpp:2493 wndButtonSetRestrictMovementArea
static func SetRestrictMovementArea(hWnd: Variant, ix: Variant, iy: Variant, iwidth: Variant,
		iheight: Variant) -> Variant:
	var pWindow: CDragButton = _Cast(hWnd, CDragButton) as CDragButton
	if not pWindow:
		return _Exception("SetRestrictMovementArea")
	pWindow.SetRestrictMovementArea(int(ix), int(iy), int(iwidth), int(iheight))
	return null


# PythonWindowManagerModule.cpp:2588 wndMgrSetOutlineFlag
static func SetOutlineFlag(iFlag: Variant) -> Variant:
	CWindow.g_bOutlineBoxEnable = 1 if int(iFlag) != 0 else 0
	return null


# PythonWindowManagerModule.cpp:2599 wndMgrShowOverInWindowName
static func ShowOverInWindowName(iFlag: Variant) -> Variant:
	CWindowManager.g_bShowOverInWindowName = int(iFlag) != 0
	return null


# PythonWindowManagerModule.cpp:2634 wndMgrActivateEffect
static func ActivateEffect(hWnd: Variant, iSlotIndex: Variant, r: Variant, g: Variant,
		b: Variant, a: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("ActivateEffect")
	pSlotWin.ActivateEffect(int(iSlotIndex), float(r), float(g), float(b), float(a))
	return null


# PythonWindowManagerModule.cpp:2665 wndMgrDeactivateEffect
static func DeactivateEffect(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("DeactivateEffect")
	pSlotWin.DeactivateEffect(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:2731 wndMgrAppendHighLightImage
static func AppendHighLightImage(hWnd: Variant, iIndex: Variant, szFileName: String,
		fAlphaSpeed: Variant, fRotationSpeed: Variant, fCurAlpha: Variant,
		iDiffuse: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("AppendHighLightImage", "not a slot window")
	pSlotWin.AppendHighLightImage(int(iIndex), szFileName, float(fAlphaSpeed),
			float(fRotationSpeed), float(fCurAlpha), int(iDiffuse))
	return null


# PythonWindowManagerModule.cpp:2774 wndMgrEnableHighLightImage
static func EnableHighLightImage(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("EnableHighLightImage")
	pSlotWin.EnableHighLightImage(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:2790 wndMgrDisableHighLightImage
static func DisableHighLightImage(hWnd: Variant, iSlotIndex: Variant) -> Variant:
	var pSlotWin: Variant = _GetSlotWindow(hWnd)
	if not pSlotWin:
		return _Exception("DisableHighLightImage")
	pSlotWin.DisableHighLightImage(int(iSlotIndex))
	return null


# PythonWindowManagerModule.cpp:2808 wndTextGetTextLineCount (ENABLE_MULTI_TEXTLINE)
static func GetTextLineCount(hWnd: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("GetTextLineCount")
	return pWindow.GetTextLineCount()


# PythonWindowManagerModule.cpp:2817 wndTextDisableEnterToken (ENABLE_MULTI_TEXTLINE)
static func DisableEnterToken(hWnd: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("DisableEnterToken")
	pWindow.DisableEnterToken()
	return null


# PythonWindowManagerModule.cpp:2827 wndTextSetLineHeight (ENABLE_MULTI_TEXTLINE)
static func SetLineHeight(hWnd: Variant, iLineHeight: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("SetLineHeight")
	pWindow.SetLineHeight(int(iLineHeight))
	return null


# PythonWindowManagerModule.cpp:2841 wndTextGetLineHeight (ENABLE_MULTI_TEXTLINE): a one-element
# tuple, `Py_BuildValue("(i)")`, as the original returns it.
static func GetLineHeight(hWnd: Variant) -> Variant:
	var pWindow: CTextLine = _TextLine(hWnd)
	if not pWindow:
		return _Exception("GetLineHeight")
	return [pWindow.GetLineHeight()]
