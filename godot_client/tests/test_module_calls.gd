extends SceneTree
## Every call a ported file makes to a C++ module (`wndMgr.Register(...)`, `net.SendChatPacket(...)`)
## names a function that exists, in the port or in the original.
## Run: Godot --headless --path godot_client --script res://tests/test_module_calls.gd
##
## Verifies every `<module>.<Function>(` call in `ui/` and `engine/` resolves to a real ported
## GDScript `static func` (or a recorded latent Defect), and enforces ADR-0011: zero references
## to `PyModules`, `PyScript`, `PythonScriptLoader`, or `res://ui/pyscript/` anywhere in `ui/`,
## `engine/`, `modules/`, or `scripts/`.

const SCAN := ["res://ui", "res://engine"]

var _failed := 0


func _init() -> void:
	call_deferred("_run")


func _fail(message: String) -> void:
	_failed += 1
	print("FAIL %s" % message)


func _run() -> void:
	var modules := _module_names()
	var table := _cpp_table()
	var ported := {}
	for module in modules:
		ported[module] = _ported_functions(module)

	# Controls: the table and the ports must have been read, or every call would sort wrongly.
	if not table.has("wndMgr.Register"):
		_fail("control: the C++ method table lacks wndMgr.Register (%d rows read)" % table.size())
	if table.has("wndMgr.SetButtonScale"):
		_fail("control: the C++ method table has wndMgr.SetButtonScale, which the original lacks")
	if not (ported.get("wndMgr", {}) as Dictionary).has("Register"):
		_fail("control: modules/wndMgr.gd does not define Register")
	var sample := _calls_in("var a = wndMgr.Register(self, \"UI\")\n# wndMgr.Hide(x)\n"
			+ "net.Send(1) # app.Foo()\nx(\"#\", grp.SetColor(1))\n", modules)
	if sample != [["wndMgr", "Register", 1], ["net", "Send", 3], ["grp", "SetColor", 4]]:
		_fail("control: the call reader read %s" % [sample])
	var shadow := _local_names("func f(a, item: int):\n\tvar cfg := 1\n\tfor chr in x:\n")
	if not (shadow.has("item") and shadow.has("cfg") and shadow.has("chr")) or shadow.has("net"):
		_fail("control: the local reader read %s" % [shadow.keys()])

	var files: PackedStringArray = []
	for root in SCAN:
		_collect(root, files)
	var counts := {"ported": 0, "unported": 0, "latent": 0, "shadowed": 0}
	var unported := {}
	for path in files:
		var text := FileAccess.get_file_as_string(path)
		var locals := _local_names(text)
		for call: Array in _calls_in(text, modules):
			var key := "%s.%s" % [call[0], call[1]]
			if locals.has(call[0]):
				# A local of the module's name (`var item`, as the Python had): ambiguous.
				counts["shadowed"] += 1
			elif (ported[call[0]] as Dictionary).has(call[1]):
				counts["ported"] += 1
			elif table.has(key):
				counts["unported"] += 1
				unported[key] = int(unported.get(key, 0)) + 1
			elif text.contains("Defect (latent)") and _latent_names(text).has(key):
				counts["latent"] += 1
			else:
				_fail("%s:%d calls %s, which neither the port nor the original defines"
						% [path, call[2], key])
	# ADR-0011 gate: zero Python runtime/emulation references anywhere in client runtime scripts.
	var runtime_files: PackedStringArray = []
	for root_dir in ["res://ui", "res://engine", "res://modules", "res://scripts"]:
		_collect(root_dir, runtime_files)
	var banned_re := RegEx.create_from_string("\\b(PyModules|PyScript|PythonScriptLoader)\\b|res://ui/pyscript/|ui\\._py\\b")
	for path in runtime_files:
		var text := FileAccess.get_file_as_string(path)
		var lines := text.split("\n")
		for i in lines.size():
			var code := _code_part(lines[i])
			var m := banned_re.search(code)
			if m != null:
				_fail("ADR-0011 violation: %s:%d references '%s'" % [path, i + 1, m.get_string(0)])

	var names := unported.keys()
	names.sort()
	for key in names:
		print("UNPORTED %s (%d calls)" % [key, unported[key]])
	print(("module calls: %d files, %d ported, %d not yet ported (%d functions), %d latent defects,"
			+ " %d through a local of a module's name") % [files.size(), counts["ported"],
			counts["unported"], names.size(), counts["latent"], counts["shadowed"]])
	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 else 1)

## The module names: one `modules/<module>.gd` each.
func _module_names() -> PackedStringArray:
	var out: PackedStringArray = []
	for file in DirAccess.get_files_at("res://modules"):
		if file.ends_with(".gd"):
			out.append(file.get_basename())
	return out


## `static func` names defined in `modules/<module>.gd`.
func _ported_functions(module: String) -> Dictionary:
	var out := {}
	var re := RegEx.create_from_string("(?m)^static func ([A-Za-z_][A-Za-z0-9_]*)\\s*\\(")
	for m in re.search_all(FileAccess.get_file_as_string("res://modules/%s.gd" % module)):
		out[m.get_string(1)] = true
	return out


## `module.Function` for every row of the generated C++ method table.
func _cpp_table() -> Dictionary:
	var out := {}
	var path := ProjectSettings.globalize_path("res://").path_join("../docs/parity/client/modules.md")
	var text := FileAccess.get_file_as_string(path)
	var re := RegEx.create_from_string("(?m)^\\| `mod\\.([A-Za-z_][A-Za-z0-9_]*\\.[A-Za-z_][A-Za-z0-9_]*)` \\|")
	for m in re.search_all(text):
		out[m.get_string(1)] = true
	return out


## `[module, function, line]` for each call in `text` outside a whole-line comment.
func _calls_in(text: String, modules: PackedStringArray) -> Array:
	var out: Array = []
	var re := RegEx.create_from_string(
			"(?<![A-Za-z0-9_.])(%s)\\.([A-Za-z_][A-Za-z0-9_]*)\\s*\\(" % "|".join(modules))
	var lines := text.split("\n")
	for i in lines.size():
		var line := lines[i]
		for m in re.search_all(_code_part(line)):
			out.append([m.get_string(1), m.get_string(2), i + 1])
	return out


## `line` up to its comment: a `#` outside a string literal.
func _code_part(line: String) -> String:
	var quote := ""
	var i := 0
	while i < line.length():
		var c := line[i]
		if quote != "":
			if c == "\\":
				i += 1
			elif c == quote:
				quote = ""
		elif c == "\"" or c == "'":
			quote = c
		elif c == "#":
			return line.substr(0, i)
		i += 1
	return line


## Names the file declares as locals: `var x`, `for x in`, and function parameters.
func _local_names(text: String) -> Dictionary:
	var out := {}
	var var_re := RegEx.create_from_string("(?<!static )\\b(?:var|for)\\s+([A-Za-z_][A-Za-z0-9_]*)")
	for m in var_re.search_all(text):
		out[m.get_string(1)] = true
	var func_re := RegEx.create_from_string("func\\s+[A-Za-z_][A-Za-z0-9_]*\\s*\\(([^)]*)\\)")
	var name_re := RegEx.create_from_string("^\\s*([A-Za-z_][A-Za-z0-9_]*)")
	for m in func_re.search_all(text):
		for param in m.get_string(1).split(","):
			var n := name_re.search(param)
			if n != null:
				out[n.get_string(1)] = true
	return out


## `module.Function` names a `Defect (latent)` comment of the file names.
func _latent_names(text: String) -> Dictionary:
	var out := {}
	var re := RegEx.create_from_string("`([A-Za-z_][A-Za-z0-9_]*\\.[A-Za-z_][A-Za-z0-9_]*)`")
	for line in text.split("\n"):
		if line.contains("Defect (latent)"):
			for m in re.search_all(line):
				out[m.get_string(1)] = true
	return out


func _collect(dir_path: String, out: PackedStringArray) -> void:
	for file in DirAccess.get_files_at(dir_path):
		if file.ends_with(".gd"):
			out.append(dir_path.path_join(file))
	for sub in DirAccess.get_directories_at(dir_path):
		_collect(dir_path.path_join(sub), out)
