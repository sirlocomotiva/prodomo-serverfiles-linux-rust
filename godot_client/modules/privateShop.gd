## Port of the "privateShop" module (source/UserInterface/PythonPrivateShopModule.cpp). Functions are ported by the ports that need them.
class_name privateShop
extends privateShop_constants


# PythonPrivateShopModule.cpp:682 privateShopGetAppearanceDecoMaxCount
static func GetAppearanceDecoMaxCount() -> int:
	return CPythonPrivateShop.Instance().GetAppearanceDecoMaxCount()


# PythonPrivateShopModule.cpp:687 privateShopGetTitleDecoMaxCount
static func GetTitleDecoMaxCount() -> int:
	return CPythonPrivateShop.Instance().GetTitleDecoMaxCount()


# PythonPrivateShopModule.cpp:692 privateShopGetAppearanceDeco: (name, vnum), ("", 0) past the end.
static func GetAppearanceDeco(iPos: int) -> Array:
	var pAppearanceDeco: Variant = CPythonPrivateShop.Instance().GetAppearanceDeco(iPos)
	if pAppearanceDeco == null:
		return ["", 0]
	return [pAppearanceDeco["stName"], pAppearanceDeco["dwVnum"]]


# PythonPrivateShopModule.cpp:705 privateShopGetTitleDeco: (name, path, text colour), three empty
# strings past the end.
static func GetTitleDeco(iPos: int) -> Array:
	var pTitleDeco: Variant = CPythonPrivateShop.Instance().GetTitleDeco(iPos)
	if pTitleDeco == null:
		return ["", "", ""]
	return [pTitleDeco["stName"], pTitleDeco["stPath"], pTitleDeco["stTextColor"]]
