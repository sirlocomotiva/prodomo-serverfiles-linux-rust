class_name TextFileLoader
extends RefCounted
## Faithful port of EterLib/TextFileLoader (CTextFileLoader).
## Parses hierarchical Metin2 scripts: .msm, .msa, .mse, .msf, .msenv, .prb/.prt/.pre/.pra/.prd,
## Setting.txt, AreaData.txt, AreaAmbienceData.txt, TextureSet.

class GroupNode:
	var name: String = ""
	var props: Dictionary = {} # lowercased key -> Array[String] tokens
	var children: Array[GroupNode] = []

	func get_tokens(key: String) -> Array:
		return props.get(key.to_lower(), [])

	func get_string(key: String, default_val: String = "") -> String:
		var t: Array = props.get(key.to_lower(), [])
		return str(t[0]) if t.size() >= 1 else default_val

	func get_int(key: String, default_val: int = 0) -> int:
		var t: Array = props.get(key.to_lower(), [])
		return int(t[0]) if t.size() >= 1 else default_val

	func get_float(key: String, default_val: float = 0.0) -> float:
		var t: Array = props.get(key.to_lower(), [])
		return float(t[0]) if t.size() >= 1 else default_val

	func get_bool(key: String, default_val: bool = false) -> bool:
		return get_int(key, 1 if default_val else 0) != 0

	func get_vec2(key: String, default_val: Vector2 = Vector2.ZERO) -> Vector2:
		var t: Array = props.get(key.to_lower(), [])
		if t.size() >= 2:
			return Vector2(float(t[0]), float(t[1]))
		return default_val

	func get_vec3(key: String, default_val: Vector3 = Vector3.ZERO) -> Vector3:
		var t: Array = props.get(key.to_lower(), [])
		if t.size() >= 3:
			return Vector3(float(t[0]), float(t[1]), float(t[2]))
		return default_val

	func get_color(key: String, default_val: Color = Color.WHITE) -> Color:
		var t: Array = props.get(key.to_lower(), [])
		if t.size() >= 4:
			return Color(float(t[0]), float(t[1]), float(t[2]), float(t[3]))
		elif t.size() >= 3:
			return Color(float(t[0]), float(t[1]), float(t[2]), 1.0)
		return default_val

	func get_child(child_name: String) -> GroupNode:
		var low := child_name.to_lower()
		for c in children:
			if c.name == low:
				return c
		return null

	func get_children_prefix(prefix: String) -> Array[GroupNode]:
		var low := prefix.to_lower()
		var res: Array[GroupNode] = []
		for c in children:
			if c.name.begins_with(low):
				res.append(c)
		return res


var root: GroupNode = GroupNode.new()
var source_path: String = ""


static func load_from_vfs(path: String) -> TextFileLoader:
	var tree := Engine.get_main_loop() as SceneTree
	var vfs: Node = tree.root.get_node_or_null("VFS") if (tree != null and tree.root != null) else null
	var txt: String = str(vfs.call("read_text", path)) if vfs != null else ""
	if txt.is_empty():
		return null
	var loader := TextFileLoader.new()
	loader.source_path = path
	if _try_parse_modern_json(loader, txt):
		return loader
	loader.parse_text(txt)
	return loader


## Modern-asset shim: `.msm`/`.msa`/`.mse` VFS paths now resolve to converted
## JSON (`{format: metin2_msm|msa|mse, source, tree: {name, props, [lines],
## children}}`, keys already lowercased). Builds the identical GroupNode tree
## (single string->[string], arrays->str list, raw `lines` rows restored verbatim
## as `__lines__`, `[key, *values]` rows synthesized otherwise so time-event
## tables and file lists read exactly like legacy text). All other extensions
## stay pure-text parsed and untouched.
static func _try_parse_modern_json(loader: TextFileLoader, txt: String) -> bool:
	if not txt.strip_edges().begins_with("{"):
		return false
	var parser := JSON.new()
	if parser.parse(txt) != OK:
		return false
	var data: Variant = parser.data
	if not (data is Dictionary):
		return false
	var fmt := str((data as Dictionary).get("format", "")).to_lower()
	if fmt != "metin2_msm" and fmt != "metin2_msa" and fmt != "metin2_mse":
		return false
	var tree_var: Variant = (data as Dictionary).get("tree", null)
	if not (tree_var is Dictionary):
		return false
	loader.root = _json_to_group_node(tree_var as Dictionary)
	return loader.root != null


## Converts one converted-JSON tree node into a GroupNode.
static func _json_to_group_node(d: Dictionary) -> GroupNode:
	var g := GroupNode.new()
	g.name = str(d.get("name", "root")).to_lower()
	var rows: Array = []
	var props_var: Variant = d.get("props", {})
	if props_var is Dictionary:
		var props: Dictionary = props_var
		for k_var in props.keys():
			var key := str(k_var).to_lower()
			var vals: Array = []
			var v: Variant = props[k_var]
			if v is Array:
				for e in (v as Array):
					vals.append(str(e))
			elif v is String:
				vals.append(v)
			elif v != null:
				vals.append(str(v))
			g.props[key] = vals
			var row: Array = [key]
			row.append_array(vals)
			rows.append(row)
	var lines_var: Variant = d.get("lines", null)
	if lines_var is Array and not (lines_var as Array).is_empty():
		var raw_rows: Array = []
		for r in (lines_var as Array):
			if r is Array:
				var rr: Array = []
				for e in (r as Array):
					rr.append(str(e))
				raw_rows.append(rr)
		if not raw_rows.is_empty():
			g.props["__lines__"] = raw_rows
	elif not rows.is_empty():
		g.props["__lines__"] = rows
	var kids_var: Variant = d.get("children", [])
	if kids_var is Array:
		for c in (kids_var as Array):
			if c is Dictionary:
				g.children.append(_json_to_group_node(c as Dictionary))
	return g


static func tokenize_line(line: String) -> Array[String]:
	var tokens: Array[String] = []
	var i := 0
	var n := line.length()
	while i < n:
		while i < n and (line[i] == " " or line[i] == "\t" or line[i] == "\r"):
			i += 1
		if i >= n:
			break
		if line[i] == "/" and i + 1 < n and line[i + 1] == "/":
			break
		if line[i] == "\"":
			i += 1
			var start := i
			while i < n and line[i] != "\"":
				i += 1
			tokens.append(line.substr(start, i - start))
			if i < n:
				i += 1
		else:
			var start := i
			while i < n and line[i] != " " and line[i] != "\t" and line[i] != "\r":
				i += 1
			tokens.append(line.substr(start, i - start))
	return tokens


func parse_text(txt: String) -> void:
	root = GroupNode.new()
	root.name = "root"
	var stack: Array[GroupNode] = [root]
	var cur: GroupNode = root
	var lines := txt.split("\n")
	var pending_group: GroupNode = null

	for raw_line in lines:
		var tokens := tokenize_line(raw_line)
		if tokens.is_empty():
			continue
		var first := tokens[0].to_lower()
		if first == "{":
			if pending_group != null:
				stack.append(pending_group)
				cur = pending_group
				pending_group = null
			continue
		if first == "}":
			if stack.size() > 1:
				stack.pop_back()
				cur = stack[stack.size() - 1]
			pending_group = null
			continue
		if first == "group" or first == "list":
			var g := GroupNode.new()
			g.name = tokens[1].to_lower() if tokens.size() >= 2 else "unnamed"
			cur.children.append(g)
			pending_group = g
			if tokens.size() >= 3 and tokens[2] == "{":
				stack.append(g)
				cur = g
				pending_group = null
			continue
		if first == "start":
			var g := GroupNode.new()
			g.name = tokens[1].to_lower() if tokens.size() >= 2 else "unnamed"
			cur.children.append(g)
			stack.append(g)
			cur = g
			continue
		if first == "end":
			if stack.size() > 1:
				stack.pop_back()
				cur = stack[stack.size() - 1]
			continue
		# Property line or anonymous list data line
		if cur.name == "list" or tokens.size() == 1:
			var arr: Array = cur.props.get("__lines__", [])
			arr.append(tokens)
			cur.props["__lines__"] = arr
		else:
			var vals := tokens.slice(1)
			# Preserve repeated keys as lines too when needed (e.g., list items)
			cur.props[first] = vals
			var arr_all: Array = cur.props.get("__lines__", [])
			arr_all.append(tokens)
			cur.props["__lines__"] = arr_all


## Parses flat Start/End blocks (AreaData.txt, TextureSet, AreaAmbienceData.txt)
static func parse_start_end_blocks(txt: String) -> Dictionary:
	var header_props: Dictionary = {}
	var blocks: Array[Dictionary] = []
	var cur_name := ""
	var cur_lines: Array[Array] = []
	var in_block := false

	for raw_line in txt.split("\n"):
		var tokens := tokenize_line(raw_line)
		if tokens.is_empty():
			continue
		var first := tokens[0].to_lower()
		if first == "start":
			in_block = true
			cur_name = tokens[1] if tokens.size() >= 2 else ""
			cur_lines = []
		elif first == "end":
			if in_block:
				blocks.append({"name": cur_name, "lines": cur_lines})
				in_block = false
		elif in_block:
			cur_lines.append(tokens)
		else:
			if tokens.size() >= 2:
				header_props[first] = tokens.slice(1)
	return {"header": header_props, "blocks": blocks}
