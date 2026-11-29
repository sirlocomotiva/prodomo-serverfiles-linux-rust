class_name py
## Python 2 semantics the ported `root/*.py` modules rely on where GDScript differs
## (godot_client/PORTING.md, "Python 2 to GDScript").


## `a / b` on two ints in Python 2: the floor of the quotient. GDScript truncates toward zero.
static func div(a: int, b: int) -> int:
	var q := a / b
	if (a % b != 0) and ((a < 0) != (b < 0)):
		q -= 1
	return q


## `a % b` on two ints in Python: the result takes the sign of `b`.
static func mod(a: int, b: int) -> int:
	var r := a % b
	if r != 0 and ((r < 0) != (b < 0)):
		r += b
	return r


## `fmt % args` on a Python 2 byte string (`Objects/stringobject.c` `PyString_Format`):
## `[true, text]` or `[false, "<Exception>: <message>"]`. A tuple (an `Array`) gives the
## arguments, any other value is the single argument. Conversions `s d i u f F x X o c %`, flags
## `- + space # 0`, a width and a precision; a mapping key (`%(name)s`), a `*` width, `%r`,
## `%e`, `%g` and `%s` of a float are not ported and are refused.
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


## `fmt.format(*args)` (Python 2.7 `str.format`, `Objects/stringlib/string_format.h`) for the
## replacement fields the client's texts use: `{}` (auto-numbered), `{0}` (explicit), and `{{`
## / `}}` for a literal brace; a value is formatted as `str(value)`. A field name with an
## attribute or index, a conversion (`!r`) or a format spec (`:...`) is not ported and gives
## `[false, message]`, as do mixing auto and explicit numbering and a missing argument
## (IndexError). Otherwise `[true, text]`.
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


## Python 2's `str(value)` for the values the texts take: an int, a string, a bool
## (`True`/`False`), None.
static func _str(value: Variant) -> String:
	match typeof(value):
		TYPE_BOOL:
			return "True" if value else "False"
		TYPE_NIL:
			return "None"
		_:
			return str(value)
