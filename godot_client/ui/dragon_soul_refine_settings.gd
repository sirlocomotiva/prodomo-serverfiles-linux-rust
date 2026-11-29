class_name dragon_soul_refine_settings
## Port of `client/root/dragon_soul_refine_settings.py` (godot_client/PORTING.md).

static var default_grade_fee: Array = [30000, 50000, 70000, 100000, 200000] # dragon_soul_refine_settings.py:4
static var default_step_need_count: Array = [4, 3, 2, 1] # dragon_soul_refine_settings.py:5
static var default_step_fee: Array = [20000, 30000, 40000, 50000] # dragon_soul_refine_settings.py:6
static var strength_fee: Dictionary = {} # dragon_soul_refine_settings.py:8

# dragon_soul_refine_settings.py:14 (app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS)
static var change_attr_flame_vnum: int = 30524 # dragon_soul_refine_settings.py:15
static var change_attr_need_yang: Array = [50000, 150000, 450000, 13500000, 4050000] # dragon_soul_refine_settings.py:16
static var default_fire_need_count: Array = [1, 3, 9, 27, 81] # dragon_soul_refine_settings.py:17
static var default_grade_need_count: Array = [] # dragon_soul_refine_settings.py:18
static var default_strength_max_table: Array = [] # dragon_soul_refine_settings.py:19
static var default_refine_info: Dictionary = {} # dragon_soul_refine_settings.py:37
static var dragon_soul_refine_info: Dictionary = {} # dragon_soul_refine_settings.py:45


static func _static_init() -> void:
	strength_fee = {
		item.MATERIAL_DS_REFINE_NORMAL: 10000,
		item.MATERIAL_DS_REFINE_BLESSED: 20000,
		item.MATERIAL_DS_REFINE_HOLLY: 30000,
	}
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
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
		"grade_need_count": default_grade_need_count,
		"grade_fee": default_grade_fee,
		"step_need_count": default_step_need_count,
		"step_fee": default_step_fee,
		"strength_max_table": default_strength_max_table,
	}
	dragon_soul_refine_info = {
		11: default_refine_info,
		12: default_refine_info,
		13: default_refine_info,
		14: default_refine_info,
		15: default_refine_info,
		16: default_refine_info,
	}
