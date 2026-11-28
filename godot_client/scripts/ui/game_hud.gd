class_name GameHUD
extends Control
## Master In-Game HUD Coordinator for Metin2 Prodomo 5.3.
## Instantiates & layers all core HUD widgets (NameplateLayer, AffectShowerUI, TargetBoardUI,
## MiniMapUI, ChatUI, TaskbarUI), all Slice G windows (InventoryUI, CharacterUI, ShopUI,
## ProdomoPanelsUI, SystemMenuUI), toast/notice banners, and global hotkeys.

var map_outdoor: Node = null
var actor_manager: Node = null
var camera_node: Node = null
var skybox_node: Node = null

# Core Slice F HUD layers
var nameplate_layer: NameplateLayer = null
var affect_shower_ui: AffectShowerUI = null
var target_board_ui: TargetBoardUI = null
var minimap_ui: MiniMapUI = null
var chat_ui: ChatUI = null
var taskbar_ui: TaskbarUI = null

# Slice G Windows container & instances
var windows_layer: Control = null
var inventory_ui: Control = null
var character_ui: Control = null
var shop_ui: Control = null
var prodomo_panels_ui: Control = null
var system_menu_ui: Control = null
var quest_dialog_ui: Control = null

# Big Notice / Pickup toast overlay
var _notice_panel: PanelContainer = null
var _notice_label: RichTextLabel = null
var _notice_timer: float = 0.0
var _blacksmith_check_timer: float = 0.0


func _ready() -> void:
	name = "GameHUD"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_build_core_hud()
	_build_windows()
	_build_notice_banner()
	_wire_interactions()
	_connect_global_signals()


func bind_world(p_map_outdoor: Node, p_actor_manager: Node, p_camera: Node, p_skybox: Node = null) -> void:
	map_outdoor = p_map_outdoor
	actor_manager = p_actor_manager
	camera_node = p_camera
	skybox_node = p_skybox

	if nameplate_layer:
		nameplate_layer.bind_world(actor_manager, camera_node)
	if minimap_ui:
		minimap_ui.bind_world(map_outdoor, actor_manager, camera_node)
	if target_board_ui:
		target_board_ui.bind_actor_manager(actor_manager)
	if taskbar_ui:
		taskbar_ui.bind_actor_manager(actor_manager)
	if chat_ui:
		chat_ui.bind_world(map_outdoor, actor_manager, skybox_node)

	for win in [inventory_ui, character_ui, shop_ui, prodomo_panels_ui, system_menu_ui]:
		if win != null and is_instance_valid(win):
			if win.has_method(&"bind_world"):
				win.call(&"bind_world", map_outdoor, actor_manager, camera_node, skybox_node)
			elif win.has_method(&"bind_actor_manager"):
				win.call(&"bind_actor_manager", actor_manager)


func is_text_input_focused() -> bool:
	if chat_ui != null and chat_ui.is_chat_focused():
		return true
	var vp := get_viewport()
	if vp != null:
		var focus_owner := vp.gui_get_focus_owner()
		if focus_owner is LineEdit or focus_owner is TextEdit:
			return true
	return false


func _process(delta: float) -> void:
	if _notice_timer > 0.0:
		_notice_timer -= delta
		if _notice_panel:
			if _notice_timer <= 0.0:
				_notice_panel.visible = false
			elif _notice_timer < 0.6:
				_notice_panel.modulate.a = clampf(_notice_timer / 0.6, 0.0, 1.0)
			else:
				_notice_panel.modulate.a = 1.0

	if visible and inventory_ui != null and inventory_ui.visible:
		_blacksmith_check_timer += delta
		if _blacksmith_check_timer >= 0.5:
			_blacksmith_check_timer = 0.0
			_update_blacksmith_proximity()


func _build_core_hud() -> void:
	# 1. Floating World Nameplates (lowest HUD layer)
	nameplate_layer = NameplateLayer.new()
	add_child(nameplate_layer)

	# 2. Top-Left Buff/Affect Icons & Tooltips
	affect_shower_ui = AffectShowerUI.new()
	add_child(affect_shower_ui)

	# 3. Top-Center Target Board & Drop Info
	target_board_ui = TargetBoardUI.new()
	add_child(target_board_ui)

	# 4. Top-Right Circular Radar Minimap + World Atlas Popup
	minimap_ui = MiniMapUI.new()
	add_child(minimap_ui)

	# 5. Bottom-Left Chat Box & Command Bar
	chat_ui = ChatUI.new()
	add_child(chat_ui)

	# 6. Bottom Full-Width Taskbar + Floating Stat/Skill Notify Buttons
	taskbar_ui = TaskbarUI.new()
	add_child(taskbar_ui)


func _build_windows() -> void:
	windows_layer = Control.new()
	windows_layer.name = "WindowsLayer"
	windows_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	windows_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(windows_layer)

	inventory_ui = _instantiate_window("res://scripts/ui/inventory_ui.gd", "InventoryUI")
	character_ui = _instantiate_window("res://scripts/ui/character_ui.gd", "CharacterUI")
	shop_ui = _instantiate_window("res://scripts/ui/shop_ui.gd", "ShopUI")
	prodomo_panels_ui = _instantiate_window("res://scripts/ui/prodomo_panels_ui.gd", "ProdomoPanelsUI")
	system_menu_ui = _instantiate_window("res://scripts/ui/system_menu_ui.gd", "SystemMenuUI")
	quest_dialog_ui = _instantiate_window("res://scripts/ui/quest_dialog_ui.gd", "QuestDialogUI")

	# GameHUD centrally coordinates Esc priority (close open windows before toggling SystemMenuUI)
	if system_menu_ui != null:
		system_menu_ui.set_process_unhandled_input(false)


func _instantiate_window(script_path: String, node_name: String) -> Control:
	if not ResourceLoader.exists(script_path):
		return null
	var res := load(script_path)
	if res == null or not (res is GDScript):
		return null
	var inst: Variant = (res as GDScript).new()
	if not (inst is Control):
		return null
	var ctrl := inst as Control
	ctrl.name = node_name
	ctrl.visible = false
	windows_layer.add_child(ctrl)
	return ctrl


func _build_notice_banner() -> void:
	_notice_panel = PanelContainer.new()
	_notice_panel.visible = false
	_notice_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_notice_panel.offset_left = -290.0
	_notice_panel.offset_right = 290.0
	_notice_panel.offset_top = 112.0
	_notice_panel.offset_bottom = 148.0
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.06, 0.055, 0.05, 0.80)
	st.border_color = Color(0.85, 0.68, 0.30, 0.92)
	st.set_border_width_all(1)
	st.set_corner_radius_all(4)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 5
	st.content_margin_bottom = 5
	_notice_panel.add_theme_stylebox_override("panel", st)
	add_child(_notice_panel)

	_notice_label = RichTextLabel.new()
	_notice_label.bbcode_enabled = true
	_notice_label.fit_content = true
	_notice_label.scroll_active = false
	_notice_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice_label.add_theme_font_size_override("normal_font_size", 14)
	_notice_panel.add_child(_notice_label)


func _wire_interactions() -> void:
	# Taskbar buttons
	if taskbar_ui:
		taskbar_ui.toggle_character_requested.connect(toggle_character)
		taskbar_ui.toggle_inventory_requested.connect(toggle_inventory)
		taskbar_ui.toggle_prodomo_hub_requested.connect(toggle_prodomo_hub)
		taskbar_ui.toggle_atlas_requested.connect(toggle_atlas)
		taskbar_ui.toggle_system_menu_requested.connect(toggle_system_menu)

	# Minimap EVENT button -> opens Prodomo Hub on Events & Daily tab
	if minimap_ui:
		minimap_ui.event_button_pressed.connect(func() -> void:
			open_prodomo_hub_by_name("Events", 6)
		)

	# Target Board whisper action -> opens chat prefilled with /w <name>
	if target_board_ui and chat_ui:
		target_board_ui.whisper_requested.connect(func(target_name: String) -> void:
			chat_ui.open_chat("/w %s " % target_name)
		)

	# InventoryUI cross-window signals
	if inventory_ui != null:
		if inventory_ui.has_signal(&"selected_cell_changed"):
			inventory_ui.connect(&"selected_cell_changed", func(cell: int) -> void:
				if shop_ui != null and shop_ui.has_method(&"set_selected_inventory_cell"):
					shop_ui.call(&"set_selected_inventory_cell", cell)
			)
		if inventory_ui.has_signal(&"prodomo_tab_requested"):
			inventory_ui.connect(&"prodomo_tab_requested", func(tab_name: String) -> void:
				open_prodomo_hub_by_name(tab_name, 0)
			)
		if inventory_ui.has_signal(&"refine_requested"):
			inventory_ui.connect(&"refine_requested", _on_inventory_refine_requested)

	# CharacterUI emotion trigger -> play animation on main actor
	if character_ui != null and character_ui.has_signal(&"emotion_triggered"):
		character_ui.connect(&"emotion_triggered", _on_character_emotion_triggered)


func _connect_global_signals() -> void:
	if PlayerState:
		if not PlayerState.chat_received.is_connected(_on_chat_received_notice):
			PlayerState.chat_received.connect(_on_chat_received_notice)
		if not PlayerState.pickup_effect.is_connected(_on_pickup_effect):
			PlayerState.pickup_effect.connect(_on_pickup_effect)


func _on_chat_received_notice(chat_type: int, text: String, _sender: String) -> void:
	if chat_type == PlayerState.ChatType.BIG_NOTICE or chat_type == PlayerState.ChatType.NOTICE:
		show_notice_banner(text, 3.8)


func _on_pickup_effect(vnum: int, count: int) -> void:
	if vnum == 1:
		show_notice_banner("[color=#ffdd55]+%s Yang[/color]" % TaskbarUI._format_number(count), 2.0)
	else:
		var iname: String = ItemDB.get_item_name(vnum) if ItemDB else ("Item #%d" % vnum)
		var msg := "Obtained [color=#ffdd66]%s x%d[/color]" % [iname, count] if count > 1 else "Obtained [color=#ffdd66]%s[/color]" % iname
		show_notice_banner(msg, 2.2)


func show_notice_banner(bbcode_or_metin2: String, duration: float = 3.2) -> void:
	if _notice_panel == null or _notice_label == null:
		return
	var txt: String = Locale.format_metin2_bbcode(bbcode_or_metin2) if Locale else bbcode_or_metin2
	_notice_label.text = "[center]%s[/center]" % txt
	_notice_panel.visible = true
	_notice_panel.modulate.a = 1.0
	_notice_timer = duration


func _on_inventory_refine_requested(inv_cell: int) -> void:
	if not PlayerState or not PlayerState.inventory.has(inv_cell):
		return
	var item: Dictionary = PlayerState.inventory[inv_cell]
	var vnum: int = int(item.get("vnum", 0))
	if vnum <= 0:
		return
	var plus_lvl: int = vnum % 10
	if plus_lvl >= 9:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "This item is already at +9 maximum upgrade level.")
		return
	var next_vnum: int = vnum + 1
	var cost: int = 10000 * (plus_lvl + 1)
	var chance: int = clampi(95 - plus_lvl * 8, 25, 95)
	if shop_ui != null and shop_ui.has_method(&"open_refine"):
		shop_ui.call(&"open_refine", inv_cell, vnum, next_vnum, cost, chance)
	elif NetClient:
		NetClient.send_refine_item(inv_cell)


func _on_character_emotion_triggered(emotion_id: String, anim_name: String) -> void:
	if actor_manager != null and actor_manager.has_method(&"get_main_actor"):
		var main_actor: Variant = actor_manager.call(&"get_main_actor")
		if main_actor != null and is_instance_valid(main_actor):
			if main_actor.has_method(&"play_emotion"):
				main_actor.call(&"play_emotion", anim_name)
			elif main_actor.has_method(&"play_animation"):
				main_actor.call(&"play_animation", anim_name)
	if PlayerState:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "%s performs %s." % [PlayerState.player_name, emotion_id.capitalize()])


func _update_blacksmith_proximity() -> void:
	if inventory_ui == null or not (&"is_blacksmith_nearby" in inventory_ui):
		return
	var near := false
	if actor_manager != null and actor_manager.has_method(&"get_all_actors"):
		var ppos := PlayerState.world_pos if PlayerState else Vector3.ZERO
		if actor_manager.has_method(&"get_main_actor"):
			var ma: Variant = actor_manager.call(&"get_main_actor")
			if ma is Node3D and is_instance_valid(ma):
				ppos = (ma as Node3D).global_position
		var actors_dict: Dictionary = actor_manager.call(&"get_all_actors")
		for vid_key in actors_dict.keys():
			var a: Variant = actors_dict[vid_key]
			if a is Node3D and is_instance_valid(a):
				if int(a.get("race")) == 20016:
					if (a as Node3D).global_position.distance_to(ppos) <= 14.0:
						near = true
						break
	inventory_ui.set(&"is_blacksmith_nearby", near)


# --- Window Toggle & Tab Helpers ---

func toggle_inventory() -> void:
	if inventory_ui == null:
		return
	inventory_ui.visible = not inventory_ui.visible
	if inventory_ui.visible:
		inventory_ui.move_to_front()
		if inventory_ui.has_method(&"refresh_all"):
			inventory_ui.call(&"refresh_all")


func toggle_character(tab_idx: int = 0) -> void:
	if character_ui == null:
		return
	var tab_ctrl := _find_tab_container(character_ui)
	if character_ui.visible and tab_ctrl != null and tab_ctrl.current_tab == tab_idx:
		character_ui.visible = false
	else:
		character_ui.visible = true
		character_ui.move_to_front()
		_select_window_tab(character_ui, tab_idx, "")
		if character_ui.has_method(&"refresh_all"):
			character_ui.call(&"refresh_all")


func toggle_prodomo_hub(tab_idx: int = 0) -> void:
	if prodomo_panels_ui == null:
		# Lazy retry in case script was loaded after initial build
		prodomo_panels_ui = _instantiate_window("res://scripts/ui/prodomo_panels_ui.gd", "ProdomoPanelsUI")
	if prodomo_panels_ui == null:
		return
	var tab_ctrl := _find_tab_container(prodomo_panels_ui)
	if prodomo_panels_ui.visible and tab_ctrl != null and tab_ctrl.current_tab == tab_idx:
		prodomo_panels_ui.visible = false
	else:
		prodomo_panels_ui.visible = true
		prodomo_panels_ui.move_to_front()
		_select_window_tab(prodomo_panels_ui, tab_idx, "")
		if prodomo_panels_ui.has_method(&"refresh_all"):
			prodomo_panels_ui.call(&"refresh_all")


func open_prodomo_hub_by_name(tab_keyword: String, fallback_idx: int = 0) -> void:
	if prodomo_panels_ui == null:
		prodomo_panels_ui = _instantiate_window("res://scripts/ui/prodomo_panels_ui.gd", "ProdomoPanelsUI")
	if prodomo_panels_ui == null:
		return
	prodomo_panels_ui.visible = true
	prodomo_panels_ui.move_to_front()
	_select_window_tab(prodomo_panels_ui, fallback_idx, tab_keyword)
	if prodomo_panels_ui.has_method(&"refresh_all"):
		prodomo_panels_ui.call(&"refresh_all")


func toggle_atlas() -> void:
	if minimap_ui:
		minimap_ui.toggle_atlas()


func toggle_system_menu() -> void:
	if system_menu_ui == null:
		return
	if system_menu_ui.has_method(&"toggle_menu"):
		system_menu_ui.call(&"toggle_menu")
	else:
		system_menu_ui.visible = not system_menu_ui.visible
	if system_menu_ui.visible:
		system_menu_ui.move_to_front()


func close_all_windows() -> void:
	if chat_ui and chat_ui.is_chat_focused():
		chat_ui.close_chat()
	if minimap_ui:
		minimap_ui.close_atlas()
	for win in [inventory_ui, character_ui, shop_ui, prodomo_panels_ui, system_menu_ui]:
		if win != null and is_instance_valid(win):
			win.visible = false
	if quest_dialog_ui != null and is_instance_valid(quest_dialog_ui) and quest_dialog_ui.visible:
		if quest_dialog_ui.has_method(&"close_dialog"):
			quest_dialog_ui.call(&"close_dialog", false)
		else:
			quest_dialog_ui.visible = false


func _select_window_tab(win: Control, tab_idx: int, keyword: String) -> void:
	if not keyword.is_empty():
		if win.has_method(&"open_tab_by_name"):
			win.call(&"open_tab_by_name", keyword)
			return
		var tc := _find_tab_container(win)
		if tc != null:
			var kw := keyword.to_lower()
			for i in range(tc.get_tab_count()):
				var ttitle := tc.get_tab_title(i).to_lower()
				var cname := tc.get_tab_control(i).name.to_lower()
				if ttitle.contains(kw) or cname.contains(kw):
					tc.current_tab = i
					return
	if win.has_method(&"open_tab"):
		win.call(&"open_tab", tab_idx)
		return
	var tc2 := _find_tab_container(win)
	if tc2 != null and tc2.get_tab_count() > 0:
		tc2.current_tab = clampi(tab_idx, 0, tc2.get_tab_count() - 1)


func _find_tab_container(node: Node) -> TabContainer:
	if node is TabContainer:
		return node as TabContainer
	for ch in node.get_children():
		var found := _find_tab_container(ch)
		if found != null:
			return found
	return null


# --- Global In-Game Hotkeys ---

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if not (event is InputEventKey):
		return
	var k := event as InputEventKey
	if not k.pressed or k.echo:
		return

	# When typing in any LineEdit/TextEdit (chat, Atlas search, Private Shop search), block HUD hotkeys
	if is_text_input_focused():
		if k.keycode == KEY_ESCAPE:
			if chat_ui and chat_ui.is_chat_focused():
				chat_ui.close_chat()
			else:
				var fo := get_viewport().gui_get_focus_owner()
				if fo != null:
					fo.release_focus()
			get_viewport().set_input_as_handled()
		return

	# Ignore modified combos like Ctrl+H (handled by ActorManager) or Alt/Meta OS shortcuts
	if k.ctrl_pressed or k.alt_pressed or k.meta_pressed:
		return

	match k.keycode:
		KEY_ENTER, KEY_KP_ENTER:
			if chat_ui:
				chat_ui.open_chat()
				get_viewport().set_input_as_handled()
		KEY_I:
			toggle_inventory()
			get_viewport().set_input_as_handled()
		KEY_C:
			toggle_character(0)
			get_viewport().set_input_as_handled()
		KEY_V:
			toggle_character(1)
			get_viewport().set_input_as_handled()
		KEY_M:
			toggle_atlas()
			get_viewport().set_input_as_handled()
		KEY_F5:
			toggle_prodomo_hub(0)
			get_viewport().set_input_as_handled()
		KEY_ESCAPE:
			_handle_escape_key()
			get_viewport().set_input_as_handled()
		KEY_1:
			_trigger_quickslot(0)
			get_viewport().set_input_as_handled()
		KEY_2:
			_trigger_quickslot(1)
			get_viewport().set_input_as_handled()
		KEY_3:
			_trigger_quickslot(2)
			get_viewport().set_input_as_handled()
		KEY_4:
			_trigger_quickslot(3)
			get_viewport().set_input_as_handled()
		KEY_F1:
			_trigger_quickslot(4)
			get_viewport().set_input_as_handled()
		KEY_F2:
			_trigger_quickslot(5)
			get_viewport().set_input_as_handled()
		KEY_F3:
			_trigger_quickslot(6)
			get_viewport().set_input_as_handled()
		KEY_F4:
			_trigger_quickslot(7)
			get_viewport().set_input_as_handled()


func _trigger_quickslot(idx: int) -> void:
	if actor_manager != null and actor_manager.has_method(&"trigger_quickslot"):
		actor_manager.call(&"trigger_quickslot", idx)


func _handle_escape_key() -> void:
	# 1. Close System Menu if currently open
	if system_menu_ui != null and system_menu_ui.visible:
		if system_menu_ui.has_method(&"close_menu"):
			system_menu_ui.call(&"close_menu")
		else:
			system_menu_ui.visible = false
		return
	# 2. Close World Atlas if open
	if minimap_ui != null and minimap_ui.is_atlas_open():
		minimap_ui.close_atlas()
		return
	# 2b. Close active Quest/NPC Script Dialog if open
	if quest_dialog_ui != null and quest_dialog_ui.visible:
		if quest_dialog_ui.has_method(&"close_dialog"):
			quest_dialog_ui.call(&"close_dialog", true)
		else:
			quest_dialog_ui.visible = false
		return
	# 3. Close topmost open game window (Shop -> Prodomo Hub -> Character -> Inventory)
	if shop_ui != null and shop_ui.visible:
		if shop_ui.has_method(&"close_shop"):
			shop_ui.call(&"close_shop")
		shop_ui.visible = false
		return
	if prodomo_panels_ui != null and prodomo_panels_ui.visible:
		prodomo_panels_ui.visible = false
		return
	if character_ui != null and character_ui.visible:
		character_ui.visible = false
		return
	if inventory_ui != null and inventory_ui.visible:
		inventory_ui.visible = false
		return
	# 4. Clear active target if one is selected
	if PlayerState and PlayerState.target_vid != 0:
		PlayerState.clear_target()
		if NetClient:
			NetClient.send_target(0)
		return
	# 5. Otherwise open System Menu
	toggle_system_menu()
