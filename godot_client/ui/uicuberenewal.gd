class_name uicuberenewal
## Port of `client/root/uicuberenewal.py` (godot_client/PORTING.md).

const CubeRenewalItem = preload("res://ui/uicuberenewal/cube_renewal_item.gd")
const CubeRenewalCategoriaItem = preload("res://ui/uicuberenewal/cube_renewal_categoria_item.gd")
const CubeRenewalSubCategoriaItem = preload("res://ui/uicuberenewal/cube_renewal_sub_categoria_item.gd")
const CubeRenewalSubCategoriaObjects = preload("res://ui/uicuberenewal/cube_renewal_sub_categoria_objects.gd")
const CubeRenewalWindows = preload("res://ui/uicuberenewal/cube_renewal_windows.gd")


# uicuberenewal.py:12 FReturnInfo
static func FReturnInfo(key: String, index: int):
	var d = cube_renewal.GetDates(index)
	var info: Dictionary = {
		"vnum_reward": d[0],
		"count_reward": d[1],
		"item_reward_stackable": d[2],
		"vnum_material_1": d[3],
		"count_material_1": d[4],
		"vnum_material_2": d[5],
		"count_material_2": d[6],
		"vnum_material_3": d[7],
		"count_material_3": d[8],
		"vnum_material_4": d[9],
		"count_material_4": d[10],
		"vnum_material_5": d[11],
		"count_material_5": d[12],
		"gold": d[13],
		"percent": d[14],
		"category": d[15],
	}
	return info[key]
