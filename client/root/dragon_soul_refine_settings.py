import item
import app

default_grade_fee = [30000, 50000, 70000, 100000, 200000]
default_step_need_count = [4, 3, 2, 1]
default_step_fee = [20000, 30000, 40000, 50000]

strength_fee = {
	item.MATERIAL_DS_REFINE_NORMAL : 10000,
	item.MATERIAL_DS_REFINE_BLESSED : 20000,
	item.MATERIAL_DS_REFINE_HOLLY : 30000,
}

if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:	
	change_attr_flame_vnum = 30524
	change_attr_need_yang = [50000, 150000, 450000, 13500000, 4050000]
	default_fire_need_count = [1, 3, 9, 27, 81]
	default_grade_need_count = [15, 10, 5, 3, 2]
	default_strength_max_table = [
		[2, 2, 3, 3, 4],
		[3, 3, 3, 4, 4],
		[4, 4, 4, 4, 4],
		[4, 4, 4, 4, 5],
		[4, 4, 4, 5, 6],
		[4, 4, 4, 5, 6],
	]
else:
	default_grade_need_count = [15, 10, 5, 3]
	default_strength_max_table = [
		[2, 2, 3, 3, 4],
		[3, 3, 3, 4, 4],
		[4, 4, 4, 4, 4],
		[4, 4, 4, 4, 5],
		[4, 4, 4, 5, 6],
	]
	
default_refine_info = {
	"grade_need_count" : default_grade_need_count,
	"grade_fee" : default_grade_fee,
	"step_need_count" : default_step_need_count,
	"step_fee" : default_step_fee,
	"strength_max_table" : default_strength_max_table,
}

dragon_soul_refine_info = {
	11 : default_refine_info,
	12 : default_refine_info,
	13 : default_refine_info,
	14 : default_refine_info,
	15 : default_refine_info,
	16 : default_refine_info,
}

