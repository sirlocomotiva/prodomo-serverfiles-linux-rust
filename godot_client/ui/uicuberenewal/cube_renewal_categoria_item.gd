# Port of `client/root/uicuberenewal.py` class `CubeRenewalCategoriaItem` (line 142).
extends "res://ui/uicuberenewal/cube_renewal_item.gd"

var OpenFunc: bool = false
var SubCategorias: Array = []


# uicuberenewal.py:144 CubeRenewalCategoriaItem.__init__
func _init(p_getParentEvent: Callable) -> void:
	self.OpenFunc = false
	self.SubCategorias = []
	self.index = -1

	super(p_getParentEvent)

	self.button.SetUpVisual("d:/ymir work/ui/game/cube/cube_menu_tab1.sub")
	self.button.SetOverVisual("d:/ymir work/ui/game/cube/cube_menu_tab1.sub")
	self.button.SetDownVisual("d:/ymir work/ui/game/cube/cube_menu_tab1.sub")
	self.SetType(1)


# uicuberenewal.py:157 CubeRenewalCategoriaItem.SetCategoria
func SetCategoria(p_index: int, p_name: String) -> void:
	self.SetName(p_name)
	self.IndexCategoria(p_index)


# uicuberenewal.py:161 CubeRenewalCategoriaItem.AppendSubCategorias
func AppendSubCategorias(date_cube_idx: int) -> void:
	var subcategorias = uicuberenewal.CubeRenewalSubCategoriaItem.new(self.getParentEvent)
	subcategorias.AppendIndex(date_cube_idx)
	subcategorias.LoadInfo()
	subcategorias.Select()
	self.SubCategorias.append(subcategorias)


# uicuberenewal.py:168 CubeRenewalCategoriaItem.GetListSubCategorias
func GetListSubCategorias() -> Array:
	return self.SubCategorias


# uicuberenewal.py:171 CubeRenewalCategoriaItem.IndexCategoria
func IndexCategoria(p_index: int) -> void:
	self.index = p_index


# uicuberenewal.py:174 CubeRenewalCategoriaItem.GetIndexCategoria
func GetIndexCategoria() -> int:
	return self.index


# uicuberenewal.py:177 CubeRenewalCategoriaItem.FindVnumSubCategoria
func FindVnumSubCategoria(key):
	for member in self.SubCategorias:
		if member.IsSameVnum(key):
			return member
	return null


# uicuberenewal.py:184 CubeRenewalCategoriaItem.Open
func Open() -> void:
	self.image.LoadImage("d:/ymir work/ui/game/cube/cube_menu_tab1_minus.sub")
	self.OpenFunc = true


# uicuberenewal.py:188 CubeRenewalCategoriaItem.Close
func Close() -> void:
	self.image.LoadImage("d:/ymir work/ui/game/cube/cube_menu_tab1_plus.sub")
	self.OpenFunc = false
	for sub in self.SubCategorias:
		sub.Hide()


# uicuberenewal.py:193 CubeRenewalCategoriaItem.IsOpen
func IsOpen() -> bool:
	return self.OpenFunc


# uicuberenewal.py:196 CubeRenewalCategoriaItem.Select
func Select() -> void:
	if self.OpenFunc:
		self.Close()
	else:
		self.Open()

	for x in self.GetListSubCategorias():
		x.Select()

	self.getParentEvent.call().OnRefresh()
