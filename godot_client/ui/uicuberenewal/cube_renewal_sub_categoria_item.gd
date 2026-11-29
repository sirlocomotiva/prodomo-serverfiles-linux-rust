# Port of `client/root/uicuberenewal.py` class `CubeRenewalSubCategoriaItem` (line 207).
extends "res://ui/uicuberenewal/cube_renewal_item.gd"


var OpenFunc: bool = false
var SubCategoriaObjects: Array = []


# uicuberenewal.py:209 CubeRenewalSubCategoriaItem.__init__
func _init(p_getParentEvent: Callable) -> void:
	self.OpenFunc = false
	self.SubCategoriaObjects = []

	super(p_getParentEvent)

	self.button.SetUpVisual("d:/ymir work/ui/game/cube/cube_menu_tab2.sub")
	self.button.SetOverVisual("d:/ymir work/ui/game/cube/cube_menu_tab2.sub")
	self.button.SetDownVisual("d:/ymir work/ui/game/cube/cube_menu_tab2.sub")

	self.image.SetPosition(7, 4)
	self.text.SetPosition(25, 2)
	self.text.SetPackedFontColor(0xffa28b5f)
	self.SetType(2)


# uicuberenewal.py:226 CubeRenewalSubCategoriaItem.LoadInfo
func LoadInfo() -> void:
	item.SelectItem(self.GetVnumReward())
	self.SetName(str(item.GetItemName()))


# uicuberenewal.py:230 CubeRenewalSubCategoriaItem.AppendSubCategoriaObjects
func AppendSubCategoriaObjects(date_cube_idx: int) -> void:
	var subcategoriaobj = uicuberenewal.CubeRenewalSubCategoriaObjects.new(self.getParentEvent)
	subcategoriaobj.AppendIndex(date_cube_idx)
	subcategoriaobj.LoadInfo()
	self.SubCategoriaObjects.append(subcategoriaobj)


# uicuberenewal.py:236 CubeRenewalSubCategoriaItem.IsSameVnum
func IsSameVnum(vnum) -> bool:
	return self.GetVnumReward() == vnum


# uicuberenewal.py:239 CubeRenewalSubCategoriaItem.Open
func Open() -> void:
	self.image.LoadImage("d:/ymir work/ui/game/cube/cube_menu_tab2_minus.sub")
	self.OpenFunc = true


# uicuberenewal.py:243 CubeRenewalSubCategoriaItem.Close
func Close() -> void:
	self.image.LoadImage("d:/ymir work/ui/game/cube/cube_menu_tab2_plus.sub")
	self.OpenFunc = false
	for obj in self.SubCategoriaObjects:
		obj.Hide()


# uicuberenewal.py:248 CubeRenewalSubCategoriaItem.IsOpen
func IsOpen() -> bool:
	return self.OpenFunc


# uicuberenewal.py:251 CubeRenewalSubCategoriaItem.GetListSubCategoriasObjects
func GetListSubCategoriasObjects() -> Array:
	return self.SubCategoriaObjects


# uicuberenewal.py:254 CubeRenewalSubCategoriaItem.Select
func Select() -> void:
	if self.OpenFunc:
		self.Close()
	else:
		self.Open()

	self.getParentEvent.call().OnRefresh()
