extends RefCounted
## Executes a parsed layout file into its globals with Python 2.7 semantics (see `pyscript.gd`
## for the subset). Runtime errors read `file:line: <Python exception>: <message>`, the
## constructs outside the subset `file:line: unsupported <construct>`.
##
## Values: `int`, `float`, `bool` (Python's `bool` is an `int`: it adds, divides and indexes as
## 0 and 1), `String` (`str`), `null` (`None`), `Dictionary` (`dict`, insertion-ordered),
## `Array` (`tuple` and `list`), `PyModule` (an imported module), `PyBuiltin` (`float`) and
## `Callable` (a function a module exports).
##
## Tuples and lists are both `Array`s, so the tree a loader reads cannot tell them apart. That
## is safe for `ui.PythonScriptLoader`: it only iterates, indexes and takes the length of a
## sequence (`LoadChildren`, `LoadElement*`), and never asks its type. While a file runs the
## difference does matter, so the evaluator keeps it: every list it creates is registered in
## `_lists`, and `+`, `+=`, item assignment and `==` behave as Python's tuple or list would
## (`list += x` extends the list in place, which an alias sees; `tuple += x` builds a new one).

const P = preload("res://ui/pyscript/py_parser.gd")

## An imported module: attribute reads go through the module lookup.
class PyModule extends RefCounted:
	var name: String

	func _init(module_name: String) -> void:
		name = module_name


## A builtin function of the subset.
class PyBuiltin extends RefCounted:
	var name: String

	func _init(builtin_name: String) -> void:
		name = builtin_name


## The modules `utils.Sandbox` lets a layout import (`ui.py` `LoadScriptFile`:
## `Sandbox(True, ["uiScriptLocale", "localeInfo", "sys", "item", "app", "player", "utils"])`).
## Every other module is set to `None` in `sys.modules` and `sys.path` is emptied, so importing
## it raises `ImportError`.
const SANDBOX_MODULES: Array[String] = [
	"uiScriptLocale", "localeInfo", "sys", "item", "app", "player", "utils",
]

var filename: String
var globals: Dictionary
## `func(module: String, attr: String) -> Array`: `[true, value]` or `[false, message]`. An
## empty `attr` asks whether the module exists.
var module_getattr: Callable
var error: String = ""

var _lists: Array = []
var _float_builtin := PyBuiltin.new("float")


func _init(file_name: String, script_globals: Dictionary, getattr_fn: Callable) -> void:
	filename = file_name
	globals = script_globals
	module_getattr = getattr_fn


func _fail(line: int, message: String) -> Variant:
	if error.is_empty():
		error = "%s:%d: %s" % [filename, line, message]
	return null


func run(body: Array) -> bool:
	for stmt in body:
		if not _exec(stmt):
			return false
	return true


func _exec(stmt: Array) -> bool:
	var line: int = stmt[1]
	match stmt[0]:
		P.S_IMPORT:
			for name: String in stmt[2]:
				if not (name in SANDBOX_MODULES):
					_fail(line, "ImportError: No module named %s" % name)
					return false
				var found: Array = module_getattr.call(name, "")
				if not found[0]:
					_fail(line, "ImportError: %s" % found[1])
					return false
				globals[name] = PyModule.new(name)
			return true
		P.S_ASSIGN:
			var value: Variant = _eval(stmt[3])
			if not error.is_empty():
				return false
			return _store(stmt[2], value)
		P.S_AUGASSIGN:
			return _augassign(stmt)
		P.S_IF:
			for branch: Array in stmt[2]:
				var test: Variant = _eval(branch[0])
				if not error.is_empty():
					return false
				if truth(test):
					return run(branch[1])
			if stmt[3] != null:
				return run(stmt[3])
			return true
		P.S_EXPR:
			_eval(stmt[2])
			return error.is_empty()
	_fail(line, "unsupported statement")
	return false


## Python evaluates an augmented subscript target's container and index once, reads the item,
## evaluates the right side, then stores (`Python/compile.c` `compiler_augassign`).
func _augassign(stmt: Array) -> bool:
	var target: Array = stmt[2]
	var line: int = stmt[1]
	var container: Variant = null
	var index: Variant = null
	var current: Variant
	if target[0] == P.E_NAME:
		current = _load_name(target)
	else:
		container = _eval(target[2])
		if not error.is_empty():
			return false
		index = _eval(target[3])
		if not error.is_empty():
			return false
		current = _getitem(container, index, line)
	if not error.is_empty():
		return false
	var value: Variant = _eval(stmt[4])
	if not error.is_empty():
		return false
	var result: Variant
	if typeof(current) == TYPE_ARRAY and _is_list(current):
		# list.__iadd__ extends in place with any sequence and returns the same list.
		if typeof(value) != TYPE_ARRAY:
			_fail(line, "TypeError: '%s' object is not iterable" % type_name(value))
			return false
		(current as Array).append_array(value)
		result = current
	else:
		result = _binop("+", current, value, line)
		if not error.is_empty():
			return false
	if target[0] == P.E_NAME:
		globals[target[2]] = result
		return true
	return _setitem(container, index, result, line)


func _store(target: Array, value: Variant) -> bool:
	if target[0] == P.E_NAME:
		globals[target[2]] = value
		return true
	var container: Variant = _eval(target[2])
	if not error.is_empty():
		return false
	var index: Variant = _eval(target[3])
	if not error.is_empty():
		return false
	return _setitem(container, index, value, target[1])


func _load_name(node: Array) -> Variant:
	var name: String = node[2]
	if globals.has(name):
		return globals[name]
	# The builtins of the subset; every other builtin is outside it.
	match name:
		"True":
			return true
		"False":
			return false
		"None":
			return null
		"float":
			return _float_builtin
	return _fail(node[1], "NameError: name '%s' is not defined" % name)


func _eval(node: Array) -> Variant:
	var line: int = node[1]
	match node[0]:
		P.E_CONST:
			return node[2]
		P.E_NAME:
			return _load_name(node)
		P.E_TUPLE:
			var items: Array = []
			for item: Array in node[2]:
				var v: Variant = _eval(item)
				if not error.is_empty():
					return null
				items.append(v)
			return items
		P.E_LIST:
			var items: Array = []
			for item: Array in node[2]:
				var v: Variant = _eval(item)
				if not error.is_empty():
					return null
				items.append(v)
			_lists.append(items)
			return items
		P.E_DICT:
			var d := {}
			var keys: Array = node[2]
			var values: Array = node[3]
			for i in keys.size():
				# Python 2.7 evaluates an item's value before its key (STORE_MAP).
				var v: Variant = _eval(values[i])
				if not error.is_empty():
					return null
				var k: Variant = _eval(keys[i])
				if not error.is_empty():
					return null
				if not _check_key(k, keys[i][1]):
					return null
				d[k] = v
			return d
		P.E_BINOP:
			var a: Variant = _eval(node[3])
			if not error.is_empty():
				return null
			var b: Variant = _eval(node[4])
			if not error.is_empty():
				return null
			return _binop(node[2], a, b, line)
		P.E_UNARY:
			var v: Variant = _eval(node[3])
			if not error.is_empty():
				return null
			match typeof(v):
				TYPE_INT, TYPE_BOOL:
					return -int(v) if node[2] == "-" else int(v)
				TYPE_FLOAT:
					return -float(v) if node[2] == "-" else float(v)
			return _fail(line, "TypeError: bad operand type for unary %s: '%s'" % [node[2], type_name(v)])
		P.E_BOOLOP:
			# `and` / `or` short-circuit and return the deciding operand, not a bool.
			var result: Variant = null
			for operand: Array in node[3]:
				result = _eval(operand)
				if not error.is_empty():
					return null
				if truth(result) == (node[2] == "or"):
					return result
			return result
		P.E_NOT:
			var v: Variant = _eval(node[2])
			if not error.is_empty():
				return null
			return not truth(v)
		P.E_COMPARE:
			var left: Variant = _eval(node[2])
			if not error.is_empty():
				return null
			var ops: Array = node[3]
			var comparators: Array = node[4]
			for i in ops.size():
				var right: Variant = _eval(comparators[i])
				if not error.is_empty():
					return null
				var ok: Variant = _compare(ops[i], left, right, line)
				if not error.is_empty():
					return null
				if not ok:
					return false
				left = right
			return true
		P.E_ATTRIBUTE:
			var obj: Variant = _eval(node[2])
			if not error.is_empty():
				return null
			if typeof(obj) == TYPE_STRING and node[3] == "format":
				# `"...".format(...)`: scripts/prodomo_loading/prodomo_loading_ui.py builds its
				# image paths with it (introloading.py's LoadingWindow.Open).
				return _str_format.bind(line, obj)
			if not (obj is PyModule):
				return _fail(line, "unsupported attribute access on '%s'" % type_name(obj))
			var found: Array = module_getattr.call((obj as PyModule).name, node[3])
			if not found[0]:
				return _fail(line, "AttributeError: %s" % found[1])
			return found[1]
		P.E_SUBSCRIPT:
			var obj: Variant = _eval(node[2])
			if not error.is_empty():
				return null
			var index: Variant = _eval(node[3])
			if not error.is_empty():
				return null
			return _getitem(obj, index, line)
		P.E_CALL:
			var fn: Variant = _eval(node[2])
			if not error.is_empty():
				return null
			var args: Array = []
			for arg: Array in node[3]:
				var v: Variant = _eval(arg)
				if not error.is_empty():
					return null
				args.append(v)
			return _call(fn, args, line)
	return _fail(line, "unsupported expression")


## `str.format` bound to its string: the call's arguments, then the line and the format string
## the attribute read bound (Callable.bind appends).
func _str_format(...bound: Array) -> Variant:
	var fmt: String = bound[-1]
	var line: int = bound[-2]
	var result: Array = py.format(fmt, bound.slice(0, -2))
	if not result[0]:
		return _fail(line, result[1])
	return result[1]


func _call(fn: Variant, args: Array, line: int) -> Variant:
	if fn is PyBuiltin:
		# float(x): the subset converts numbers only.
		if args.size() != 1:
			return _fail(line, "TypeError: float() takes at most 1 argument (%d given)" % args.size())
		match typeof(args[0]):
			TYPE_INT, TYPE_BOOL, TYPE_FLOAT:
				return float(args[0])
		return _fail(line, "unsupported float() of '%s'" % type_name(args[0]))
	if typeof(fn) == TYPE_CALLABLE:
		var c: Callable = fn
		if not c.is_valid():
			return _fail(line, "unsupported call of a function that is not ported")
		return c.callv(args)
	return _fail(line, "TypeError: '%s' object is not callable" % type_name(fn))


func _check_key(k: Variant, line: int) -> bool:
	# `1`, `1.0` and `True` are one key in Python and three in a Dictionary; the subset keeps
	# the key types on which the two agree.
	if typeof(k) == TYPE_STRING or typeof(k) == TYPE_INT:
		return true
	_fail(line, "unsupported dict key of type '%s'" % type_name(k))
	return false


func _getitem(obj: Variant, index: Variant, line: int) -> Variant:
	match typeof(obj):
		TYPE_DICTIONARY:
			if not _check_key(index, line):
				return null
			var d: Dictionary = obj
			if not d.has(index):
				return _fail(line, "KeyError: %s" % repr(index))
			return d[index]
		TYPE_ARRAY:
			var a: Array = obj
			var kind := "list" if _is_list(a) else "tuple"
			if typeof(index) != TYPE_INT and typeof(index) != TYPE_BOOL:
				return _fail(line, "TypeError: %s indices must be integers, not %s" % [kind, type_name(index)])
			var i := int(index)
			if i < 0:
				i += a.size()
			if i < 0 or i >= a.size():
				return _fail(line, "IndexError: %s index out of range" % kind)
			return a[i]
	return _fail(line, "unsupported subscript of '%s'" % type_name(obj))


func _setitem(obj: Variant, index: Variant, value: Variant, line: int) -> bool:
	match typeof(obj):
		TYPE_DICTIONARY:
			if not _check_key(index, line):
				return false
			(obj as Dictionary)[index] = value
			return true
		TYPE_ARRAY:
			var a: Array = obj
			if not _is_list(a):
				_fail(line, "TypeError: 'tuple' object does not support item assignment")
				return false
			if typeof(index) != TYPE_INT and typeof(index) != TYPE_BOOL:
				_fail(line, "TypeError: list indices must be integers, not %s" % type_name(index))
				return false
			var i := int(index)
			if i < 0:
				i += a.size()
			if i < 0 or i >= a.size():
				_fail(line, "IndexError: list assignment index out of range")
				return false
			a[i] = value
			return true
	_fail(line, "unsupported item assignment on '%s'" % type_name(obj))
	return false


func _binop(op: String, a: Variant, b: Variant, line: int) -> Variant:
	var ta := typeof(a)
	var tb := typeof(b)
	if _is_number(a) and _is_number(b):
		var floats := ta == TYPE_FLOAT or tb == TYPE_FLOAT
		match op:
			"+":
				return float(a) + float(b) if floats else int(a) + int(b)
			"-":
				return float(a) - float(b) if floats else int(a) - int(b)
			"*":
				return float(a) * float(b) if floats else int(a) * int(b)
			"/":
				if floats:
					if float(b) == 0.0:
						return _fail(line, "ZeroDivisionError: float division by zero")
					return float(a) / float(b)
				if int(b) == 0:
					return _fail(line, "ZeroDivisionError: integer division or modulo by zero")
				# Python 2: `/` on two ints floors.
				return py.div(int(a), int(b))
	if op == "+":
		if ta == TYPE_STRING and tb == TYPE_STRING:
			return (a as String) + (b as String)
		if ta == TYPE_ARRAY and tb == TYPE_ARRAY and _is_list(a) == _is_list(b):
			var joined: Array = (a as Array) + (b as Array)
			if _is_list(a):
				_lists.append(joined)
			return joined
	if op == "*" and (ta == TYPE_STRING or ta == TYPE_ARRAY or tb == TYPE_STRING or tb == TYPE_ARRAY):
		return _fail(line, "unsupported sequence repetition")
	return _fail(line, "TypeError: unsupported operand type(s) for %s: '%s' and '%s'" % [op, type_name(a), type_name(b)])


func _compare(op: String, a: Variant, b: Variant, line: int) -> Variant:
	if op == "==":
		return equal(a, b)
	if op == "!=" or op == "<>":
		return not equal(a, b)
	var ordered := _is_number(a) and _is_number(b)
	if typeof(a) == TYPE_STRING and typeof(b) == TYPE_STRING:
		# Python 2 orders byte strings by byte; decoded text keeps that order only for ASCII.
		ordered = _is_ascii(a) and _is_ascii(b)
	if not ordered:
		return _fail(line, "unsupported ordering comparison of '%s' and '%s'" % [type_name(a), type_name(b)])
	var x: Variant = a
	var y: Variant = b
	if _is_number(a):
		var floats := typeof(a) == TYPE_FLOAT or typeof(b) == TYPE_FLOAT
		x = float(a) if floats else int(a)
		y = float(b) if floats else int(b)
	match op:
		"<":
			return x < y
		">":
			return x > y
		"<=":
			return x <= y
		">=":
			return x >= y
	return _fail(line, "unsupported comparison '%s'" % op)


## Python `==` for the subset's values.
func equal(a: Variant, b: Variant) -> bool:
	if _is_number(a) and _is_number(b):
		if typeof(a) == TYPE_FLOAT or typeof(b) == TYPE_FLOAT:
			return float(a) == float(b)
		return int(a) == int(b)
	if typeof(a) != typeof(b):
		return false
	match typeof(a):
		TYPE_NIL:
			return true
		TYPE_STRING:
			return a == b
		TYPE_ARRAY:
			if _is_list(a) != _is_list(b) or (a as Array).size() != (b as Array).size():
				return false
			for i in (a as Array).size():
				if not equal(a[i], b[i]):
					return false
			return true
		TYPE_DICTIONARY:
			var da: Dictionary = a
			var db: Dictionary = b
			if da.size() != db.size():
				return false
			for k: Variant in da:
				if not db.has(k) or not equal(da[k], db[k]):
					return false
			return true
	return is_same(a, b)


## Python truth value.
static func truth(v: Variant) -> bool:
	match typeof(v):
		TYPE_NIL:
			return false
		TYPE_BOOL:
			return v
		TYPE_INT:
			return v != 0
		TYPE_FLOAT:
			return v != 0.0
		TYPE_STRING:
			return not (v as String).is_empty()
		TYPE_ARRAY:
			return not (v as Array).is_empty()
		TYPE_DICTIONARY:
			return not (v as Dictionary).is_empty()
	return true


static func _is_number(v: Variant) -> bool:
	var t := typeof(v)
	return t == TYPE_INT or t == TYPE_FLOAT or t == TYPE_BOOL


static func _is_ascii(s: String) -> bool:
	for i in s.length():
		if s.unicode_at(i) >= 0x80:
			return false
	return true


func _is_list(a: Variant) -> bool:
	for l: Array in _lists:
		if is_same(l, a):
			return true
	return false


func type_name(v: Variant) -> String:
	match typeof(v):
		TYPE_NIL:
			return "NoneType"
		TYPE_BOOL:
			return "bool"
		TYPE_INT:
			return "int"
		TYPE_FLOAT:
			return "float"
		TYPE_STRING:
			return "str"
		TYPE_ARRAY:
			return "list" if _is_list(v) else "tuple"
		TYPE_DICTIONARY:
			return "dict"
		TYPE_CALLABLE:
			return "function"
	if v is PyModule:
		return "module"
	if v is PyBuiltin:
		return "builtin_function_or_method"
	return "object"


static func repr(v: Variant) -> String:
	if typeof(v) == TYPE_STRING:
		return "'%s'" % v
	return str(v)
