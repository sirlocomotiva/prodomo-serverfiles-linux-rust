# Port of `client/root/uicuberenewal.py` class `CubeRenewalSubCategoriaObjects` (line 262).
extends "res://ui/uicuberenewal/cube_renewal_item.gd"



# uicuberenewal.py:263 CubeRenewalSubCategoriaObjects.__init__
func _init(p_getParentEvent: Callable) -> void:
	super(p_getParentEvent)

	self.button.SetUpVisual("d:/ymir work/ui/game/cube/cube_menu_tab3_default.sub")
	self.button.SetOverVisual("d:/ymir work/ui/game/cube/cube_menu_tab3_select.sub")
	self.button.SetDownVisual("d:/ymir work/ui/game/cube/cube_menu_tab3_select.sub")
	self.SetType(3)
	self.text.SetPosition(17, 2)


# uicuberenewal.py:272 CubeRenewalSubCategoriaObjects.LoadInfo
func LoadInfo() -> void:
	item.SelectItem(self.GetVnumReward())
	self.SetName(str(item.GetItemName()) + (" (%d%%)" % int(self.GetPorcentaje())))
	self.CountTotal()


# uicuberenewal.py:277 CubeRenewalSubCategoriaObjects.CountTotal
func CountTotal() -> void:
	var count_items: Array = []
	var count_all_items: int = 0

	for i in range(1, 6):
		if self.GetVnumMaterial(i) != 0:
			var needCount: int = int(self.GetCountMaterial(i))
			if needCount > 0 and player.GetItemCountByVnum(self.GetVnumMaterial(i)) >= needCount:
				var number: int = int(int(player.GetItemCountByVnum(self.GetVnumMaterial(i))) / needCount)
				count_items.append(number)
			count_all_items += 1

	if count_items.size() >= count_all_items and count_items.size() > 0:
		var minVal: int = int(count_items[0])
		for v in count_items:
			if int(v) < minVal:
				minVal = int(v)
		self.SetCountTotal(minVal)
	else:
		self.SetCountTotal(0)


# uicuberenewal.py:294 CubeRenewalSubCategoriaObjects.UpdatePorcentaje
func UpdatePorcentaje() -> void:
	item.SelectItem(self.GetVnumReward())
	var porcentaje_actual: int = 0

	if self.GetPorcentUpdate() != 0:
		if int(self.GetPorcentaje()) + int(self.GetPorcentUpdate()) > 100:
			porcentaje_actual = 100
		else:
			porcentaje_actual = int(self.GetPorcentaje()) + int(self.GetPorcentUpdate())
	else:
		porcentaje_actual = int(self.GetPorcentaje())

	self.SetName(str(item.GetItemName()) + (" (%d%%)" % porcentaje_actual))


# uicuberenewal.py:308 CubeRenewalSubCategoriaObjects.GetPorcentUpdate
func GetPorcentUpdate():
	return self.getParentEvent.call().GetPorcentNew()


# uicuberenewal.py:311 CubeRenewalSubCategoriaObjects.UnSelect
func UnSelect() -> void:
	self.button.SetUp()
	self.button.Enable()


# uicuberenewal.py:315 CubeRenewalSubCategoriaObjects.SetSelect
func SetSelect() -> void:
	self.button.Down()
	self.button.Disable()


# uicuberenewal.py:319 CubeRenewalSubCategoriaObjects.Select
func Select() -> void:
	self.getParentEvent.call().SelectObject(self)
