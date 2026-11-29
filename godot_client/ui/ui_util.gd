class_name UiUtil
extends RefCounted
## Pure GDScript utility helpers for UI layout math, locale string formatting,
## slicing, loose numeric/bool equality, CP1250 decoding, and runtime VFS lookup
## (ADR-0011).

const CP_1250 := 1250
static var _cp1250_high: PackedInt32Array = []
static var _clock_start := -1


## Floor integer division when both operands are ints; float division otherwise.
static func div(a: Variant, b: Variant) -> Variant:
	if typeof(a) == TYPE_INT and typeof(b) == TYPE_INT:
		var ia: int = a
		var ib: int = b
		@warning_ignore("integer_division")
		var q := ia / ib
		if (ia % ib != 0) and ((ia < 0) != (ib < 0)):
			q -= 1
		return q
	return float(a) / float(b)


## Floor int division returning int directly.
static func idiv(a: int, b: int) -> int:
	@warning_ignore("integer_division")
	var q := a / b
	if (a % b != 0) and ((a < 0) != (b < 0)):
		q -= 1
	return q


## Modulo taking the divisor's sign; if left operand is String, formats with args.
static func mod(a: Variant, b: Variant) -> Variant:
	if typeof(a) == TYPE_STRING or typeof(a) == TYPE_STRING_NAME:
		return String(a) % (b if typeof(b) == TYPE_ARRAY else [b])
	if typeof(a) == TYPE_INT and typeof(b) == TYPE_INT:
		var ia: int = a
		var ib: int = b
		var r := ia % ib
		if r != 0 and ((r < 0) != (ib < 0)):
			r += ib
		return r
	var r := fmod(float(a), float(b))
	if r != 0.0 and ((r < 0.0) != (float(b) < 0.0)):
		r += float(b)
	return r


## Euclidean modulo on ints (result takes sign of b).
static func imod(a: int, b: int) -> int:
	var r := a % b
	if r != 0 and ((r < 0) != (b < 0)):
		r += b
	return r


## Printf-style `fmt % args` for legacy locale_game / locale_interface format strings:
## `[true, text]` or `[false, message]`.
static func percent(fmt: String, args: Variant) -> Array:
	var values: Array = args if typeof(args) == TYPE_ARRAY else [args]
	var out := PackedStringArray()
	var next := 0
	var i := 0
	var n := fmt.length()
	while i < n:
		var c := fmt[i]
		if c != "%":
			out.append(c)
			i += 1
			continue
		i += 1
		if i >= n:
			return [false, "ValueError: incomplete format"]
		if fmt[i] == "(":
			return [false, "not ported: a mapping key in a format"]
		var flags := ""
		while i < n and "-+ #0".contains(fmt[i]):
			flags += fmt[i]
			i += 1
		var width := 0
		if i < n and fmt[i] == "*":
			return [false, "not ported: a '*' width in a format"]
		while i < n and fmt[i] >= "0" and fmt[i] <= "9":
			width = width * 10 + fmt[i].to_int()
			i += 1
		var precision := -1
		if i < n and fmt[i] == ".":
			i += 1
			precision = 0
			while i < n and fmt[i] >= "0" and fmt[i] <= "9":
				precision = precision * 10 + fmt[i].to_int()
				i += 1
		while i < n and "hlL".contains(fmt[i]):
			i += 1
		if i >= n:
			return [false, "ValueError: incomplete format"]
		var conv := fmt[i]
		i += 1
		if conv == "%":
			out.append("%")
			continue
		if next >= values.size():
			return [false, "TypeError: not enough arguments for format string"]
		var v: Variant = values[next]
		next += 1
		var sign := ""
		var body := ""
		var numeric := true
		match conv:
			"s":
				numeric = false
				match typeof(v):
					TYPE_STRING:
						body = v
					TYPE_INT:
						body = str(v)
					TYPE_BOOL:
						body = "True" if v else "False"
					TYPE_NIL:
						body = "None"
					_:
						return [false, "not ported: %%s of a %s" % type_string(typeof(v))]
				if precision >= 0:
					body = body.substr(0, precision)
			"d", "i", "u", "x", "X", "o":
				if not (typeof(v) in [TYPE_INT, TYPE_BOOL, TYPE_FLOAT]):
					return [false, "TypeError: %%%s format: a number is required" % conv]
				var iv := int(v)
				if iv < 0:
					sign = "-"
					iv = -iv
				match conv:
					"x":
						body = "%x" % iv
					"X":
						body = "%X" % iv
					"o":
						body = "%o" % iv
					_:
						body = str(iv)
				if flags.contains("#") and conv != "d" and conv != "i" and conv != "u":
					body = ("0" + conv if conv != "o" else "0") + body
				if precision > body.length():
					body = "0".repeat(precision - body.length()) + body
			"f", "F":
				if not (typeof(v) in [TYPE_INT, TYPE_BOOL, TYPE_FLOAT]):
					return [false, "TypeError: float argument required"]
				var fv := float(v)
				if fv < 0.0:
					sign = "-"
					fv = -fv
				body = ("%." + str(precision if precision >= 0 else 6) + "f") % fv
				if flags.contains("#") and precision == 0:
					body += "."
			"c":
				numeric = false
				if typeof(v) == TYPE_INT:
					body = char(v)
				elif typeof(v) == TYPE_STRING and (v as String).length() == 1:
					body = v
				else:
					return [false, "TypeError: %c requires int or char"]
			_:
				return [false, "ValueError: unsupported format character '%s' (0x%x) at index %d" % [conv, conv.unicode_at(0), i - 1]]
		if numeric and sign.is_empty():
			if flags.contains("+"):
				sign = "+"
			elif flags.contains(" "):
				sign = " "
		var pad := width - sign.length() - body.length()
		if pad <= 0:
			out.append(sign + body)
		elif flags.contains("-"):
			out.append(sign + body + " ".repeat(pad))
		elif flags.contains("0") and numeric:
			out.append(sign + "0".repeat(pad) + body)
		else:
			out.append(" ".repeat(pad) + sign + body)
	if next < values.size():
		return [false, "TypeError: not all arguments converted during string formatting"]
	return [true, "".join(out)]


## Brace-style `{}` / `{0}` formatting for locale_game strings: `[true, text]` or `[false, message]`.
static func format(fmt: String, args: Array) -> Array:
	var out := PackedStringArray()
	var auto := -1
	var explicit := false
	var i := 0
	var n := fmt.length()
	while i < n:
		var c := fmt[i]
		if c == "{":
			if i + 1 < n and fmt[i + 1] == "{":
				out.append("{")
				i += 2
				continue
			var close := fmt.find("}", i + 1)
			if close < 0:
				return [false, "ValueError: Single '{' encountered in format string"]
			var field := fmt.substr(i + 1, close - i - 1)
			var index: int
			if field.is_empty():
				if explicit:
					return [false, "ValueError: cannot switch from manual field specification to automatic field numbering"]
				auto += 1
				index = auto
			elif field.is_valid_int() and not field.begins_with("-") and not field.begins_with("+"):
				if auto >= 0:
					return [false, "ValueError: cannot switch from automatic field numbering to manual field specification"]
				explicit = true
				index = field.to_int()
			else:
				return [false, "not ported: the replacement field '{%s}'" % field]
			if index >= args.size():
				return [false, "IndexError: tuple index out of range"]
			out.append(_str(args[index]))
			i = close + 1
			continue
		if c == "}":
			if i + 1 < n and fmt[i + 1] == "}":
				out.append("}")
				i += 2
				continue
			return [false, "ValueError: Single '}' encountered in format string"]
		out.append(c)
		i += 1
	return [true, "".join(out)]


static func _str(value: Variant) -> String:
	match typeof(value):
		TYPE_BOOL:
			return "True" if value else "False"
		TYPE_NIL:
			return "None"
		_:
			return str(value)


## Slice a String or Array with negative/null bounds clamped.
static func slice(x: Variant, lo: Variant, hi: Variant) -> Variant:
	var n: int = len(x)
	var a: int = 0 if lo == null else int(lo)
	var b: int = n if hi == null else int(hi)
	if a < 0:
		a = max(0, n + a)
	if b < 0:
		b = max(0, n + b)
	a = min(a, n)
	b = min(b, n)
	if typeof(x) == TYPE_STRING:
		return (x as String).substr(a, max(0, b - a))
	if b <= a:
		return []
	return (x as Array).slice(a, b)


## `[key, value]` pairs of a Dictionary in insertion order.
static func items(d: Dictionary) -> Array:
	var out := []
	for k in d:
		out.append([k, d[k]])
	return out


## Remove index `k` from an Array or erase key `k` from a Dictionary.
static func delitem(x: Variant, k: Variant) -> void:
	if typeof(x) == TYPE_ARRAY:
		(x as Array).remove_at(k)
	else:
		(x as Dictionary).erase(k)


## High-resolution monotonic seconds since first call.
static func clock() -> float:
	var now := Time.get_ticks_usec()
	if _clock_start < 0:
		_clock_start = now
	return float(now - _clock_start) / 1000000.0


## Runtime lookup for the VFS autoload (safe under headless `--script` compilation).
static func vfs() -> Object:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("VFS")


## Equality across mixed Variant types (numeric/bool compare by value; mismatched types are false).
static func eq(a: Variant, b: Variant) -> bool:
	var ta := typeof(a)
	var tb := typeof(b)
	if ta == tb:
		return a == b
	var na := ta == TYPE_INT or ta == TYPE_FLOAT or ta == TYPE_BOOL
	var nb := tb == TYPE_INT or tb == TYPE_FLOAT or tb == TYPE_BOOL
	if na and nb:
		return float(a) == float(b)
	if (ta == TYPE_STRING or ta == TYPE_STRING_NAME) and (tb == TYPE_STRING or tb == TYPE_STRING_NAME):
		return String(a) == String(b)
	return false


## Instantiate a Script or invoke a Callable with zero arguments.
static func call0(f: Variant) -> Variant:
	if f is Script:
		return (f as Script).new()
	return (f as Callable).call()


## Decode bytes with single-byte code page 1250 (Windows Central European); null for unsupported pages.
static func decode_bytes(raw: PackedByteArray, codepage: int) -> Variant:
	if codepage != CP_1250:
		return null
	var table := _cp1250_table()
	var chars := PackedStringArray()
	chars.resize(raw.size())
	for i in raw.size():
		var b := raw[i]
		chars[i] = char(b) if b < 0x80 else char(table[b - 0x80])
	return "".join(chars)


static func _cp1250_table() -> PackedInt32Array:
	if _cp1250_high.is_empty():
		_cp1250_high = load("res://autoload/vfs.gd").CP1250_HIGH
	return _cp1250_high
