extends RefCounted
## The Python 2 tokenizer for the layout files `ui.PythonScriptLoader.LoadScriptFile` executes
## (`client/root/ui.py:8338`, `client/root/utils.py` `Sandbox.execfile`: `compile(data,
## filename, 'exec')`). It covers the lexical subset the 146 original layouts use and refuses
## the rest with `file:line: unsupported <construct>`; `pyscript.gd` says which subset.
##
## The source arrives as a `String` already decoded with the locale's code page, one character
## per source byte (a single-byte code page maps bytes to characters one to one, so nothing is
## lost and identifiers, operators and digits stay ASCII). A string literal's characters are
## kept as they are; a byte an escape writes (`\xNN`, `\NNN`) is decoded with the same code page,
## which is what the original's engine does when it draws the byte string.

const T_NAME := 0
const T_NUMBER := 1
const T_STRING := 2
const T_OP := 3
const T_NEWLINE := 4
const T_INDENT := 5
const T_DEDENT := 6
const T_END := 7

const _OPS3: Array[String] = ["**=", "//=", ">>=", "<<="]
const _OPS2: Array[String] = [
	"+=", "-=", "*=", "/=", "%=", "&=", "|=", "^=", "==", "!=", "<>", "<=", ">=", "**", "//",
	"<<", ">>",
]
const _OPS1 := "+-*/%&|^~<>()[]{},:.;=@`"
const _CLOSING := {")": "(", "]": "[", "}": "{"}

var filename: String
var error: String = ""
## Each token is `[type, value, line]`.
var tokens: Array = []

var _src: String
var _decode_byte: Callable
var _pos: int = 0
var _line: int = 1


## `decode_byte(b: int) -> String` decodes one byte >= 0x80 with the locale's code page.
func _init(source: String, file_name: String, decode_byte: Callable) -> void:
	filename = file_name
	_decode_byte = decode_byte
	# Python 2.7 `compile` accepts Windows and Mac newlines and reads each as "\n".
	_src = source.replace("\r\n", "\n").replace("\r", "\n")


func _fail(line: int, message: String) -> bool:
	if error.is_empty():
		error = "%s:%d: %s" % [filename, line, message]
	return false


func _emit(type: int, value: Variant, line: int) -> void:
	tokens.append([type, value, line])


## Tokenizes the whole source; returns false and sets `error` on the first refusal.
func run() -> bool:
	var indents: Array[int] = [0]
	var parens: Array = [] # [char, line]
	var at_line_start := true
	var n := _src.length()
	while true:
		if at_line_start and parens.is_empty():
			at_line_start = false
			var col := 0
			while _pos < n:
				var c := _src[_pos]
				if c == " ":
					col += 1
				elif c == "\t":
					col = (col / 8 + 1) * 8 # Python 2: a tab moves to the next multiple of 8
				elif c == "\f":
					col = 0
				else:
					break
				_pos += 1
			if _pos >= n:
				break
			var first := _src[_pos]
			if first == "#" or first == "\n":
				# A blank or comment-only line changes no indentation.
				while _pos < n and _src[_pos] != "\n":
					_pos += 1
				if _pos < n:
					_pos += 1
					_line += 1
				at_line_start = true
				continue
			if first == "\\" and _pos + 1 < n and _src[_pos + 1] == "\n":
				return _fail(_line, "unsupported line continuation at the start of a line")
			if col > indents[-1]:
				indents.append(col)
				_emit(T_INDENT, null, _line)
			elif col < indents[-1]:
				while col < indents[-1]:
					indents.pop_back()
					_emit(T_DEDENT, null, _line)
				if col != indents[-1]:
					return _fail(_line, "IndentationError: unindent does not match any outer indentation level")
		if _pos >= n:
			break
		var ch := _src[_pos]
		if ch == " " or ch == "\t" or ch == "\f":
			_pos += 1
			continue
		if ch == "#":
			while _pos < n and _src[_pos] != "\n":
				_pos += 1
			continue
		if ch == "\\":
			if _pos + 1 < n and _src[_pos + 1] == "\n":
				_pos += 2
				_line += 1
				continue
			return _fail(_line, "SyntaxError: unexpected character after line continuation character")
		if ch == "\n":
			_pos += 1
			if parens.is_empty():
				_emit(T_NEWLINE, null, _line)
				at_line_start = true
			_line += 1
			continue
		if _is_name_start(ch):
			var start := _pos
			while _pos < n and _is_name_char(_src[_pos]):
				_pos += 1
			var word := _src.substr(start, _pos - start)
			if _pos < n and (_src[_pos] == "'" or _src[_pos] == "\"") \
					and word.to_lower() in ["r", "u", "b", "ur", "br"]:
				return _fail(_line, "unsupported string prefix '%s'" % word)
			_emit(T_NAME, word, _line)
			continue
		if _is_digit(ch) or (ch == "." and _pos + 1 < n and _is_digit(_src[_pos + 1])):
			if not _number():
				return false
			continue
		if ch == "'" or ch == "\"":
			if not _string():
				return false
			continue
		var op := ""
		if _src.substr(_pos, 3) in _OPS3:
			op = _src.substr(_pos, 3)
		elif _src.substr(_pos, 2) in _OPS2:
			op = _src.substr(_pos, 2)
		elif _OPS1.contains(ch):
			op = ch
		else:
			return _fail(_line, "SyntaxError: invalid character %s" % JSON.stringify(ch))
		_pos += op.length()
		if op == "(" or op == "[" or op == "{":
			parens.append([op, _line])
		elif _CLOSING.has(op):
			if parens.is_empty():
				return _fail(_line, "SyntaxError: unmatched '%s'" % op)
			var open: Array = parens.pop_back()
			if open[0] != _CLOSING[op]:
				return _fail(_line, "SyntaxError: closing parenthesis '%s' does not match opening parenthesis '%s'" % [op, open[0]])
		_emit(T_OP, op, _line)
	if not parens.is_empty():
		# CPython names the innermost bracket still open, at the line it was opened on.
		var open_last: Array = parens[-1]
		return _fail(open_last[1], "SyntaxError: '%s' was never closed" % open_last[0])
	if not tokens.is_empty() and tokens[-1][0] != T_NEWLINE and tokens[-1][0] != T_DEDENT:
		_emit(T_NEWLINE, null, _line)
	while indents.size() > 1:
		indents.pop_back()
		_emit(T_DEDENT, null, _line)
	_emit(T_END, null, _line)
	return true


static func _is_name_start(c: String) -> bool:
	var u := c.unicode_at(0)
	return (u >= 65 and u <= 90) or (u >= 97 and u <= 122) or u == 95


static func _is_name_char(c: String) -> bool:
	return _is_name_start(c) or _is_digit(c)


static func _is_digit(c: String) -> bool:
	var u := c.unicode_at(0)
	return u >= 48 and u <= 57


static func _is_hex(c: String) -> bool:
	var u := c.unicode_at(0)
	return _is_digit(c) or (u >= 65 and u <= 70) or (u >= 97 and u <= 102)


func _number() -> bool:
	var n := _src.length()
	var start := _pos
	if _src[_pos] == "0" and _pos + 1 < n and (_src[_pos + 1] == "x" or _src[_pos + 1] == "X"):
		_pos += 2
		var digits_start := _pos
		while _pos < n and _is_hex(_src[_pos]):
			_pos += 1
		if _pos == digits_start:
			return _fail(_line, "SyntaxError: invalid hexadecimal literal")
		var hex_digits := _src.substr(digits_start, _pos - digits_start)
		if hex_digits.length() > 15:
			return _fail(_line, "unsupported integer literal wider than 60 bits")
		if not _number_end():
			return false
		_emit(T_NUMBER, hex_digits.hex_to_int(), _line)
		return true
	var is_float := false
	while _pos < n and _is_digit(_src[_pos]):
		_pos += 1
	if _pos < n and _src[_pos] == ".":
		is_float = true
		_pos += 1
		while _pos < n and _is_digit(_src[_pos]):
			_pos += 1
	if _pos < n and (_src[_pos] == "e" or _src[_pos] == "E"):
		var save := _pos
		_pos += 1
		if _pos < n and (_src[_pos] == "+" or _src[_pos] == "-"):
			_pos += 1
		if _pos < n and _is_digit(_src[_pos]):
			is_float = true
			while _pos < n and _is_digit(_src[_pos]):
				_pos += 1
		else:
			_pos = save
	var text := _src.substr(start, _pos - start)
	if not _number_end():
		return false
	if is_float:
		var value: Variant = parse_float(text)
		if value == null:
			return _fail(_line, "unsupported float literal '%s' (more than 15 digits or an exponent beyond 22)" % text)
		_emit(T_NUMBER, value, _line)
		return true
	if text.length() > 1 and text[0] == "0":
		return _fail(_line, "unsupported octal integer literal '%s'" % text)
	if text.length() > 18:
		return _fail(_line, "unsupported integer literal wider than 60 bits")
	_emit(T_NUMBER, text.to_int(), _line)
	return true


## A number runs into no letter: `10L` (long), `1j` (imaginary) and `1e` stay outside the subset.
func _number_end() -> bool:
	if _pos < _src.length() and _is_name_char(_src[_pos]):
		return _fail(_line, "unsupported number suffix '%s'" % _src[_pos])
	return true


func _string() -> bool:
	var n := _src.length()
	var start_line := _line
	var quote := _src[_pos]
	var triple := _src.substr(_pos, 3) == quote.repeat(3)
	_pos += 3 if triple else 1
	var out := PackedStringArray()
	while true:
		if _pos >= n:
			if triple:
				return _fail(start_line, "SyntaxError: EOF while scanning triple-quoted string literal")
			return _fail(start_line, "SyntaxError: EOL while scanning string literal")
		var c := _src[_pos]
		if triple and _src.substr(_pos, 3) == quote.repeat(3):
			_pos += 3
			break
		if not triple and c == quote:
			_pos += 1
			break
		if c == "\n":
			if not triple:
				return _fail(start_line, "SyntaxError: EOL while scanning string literal")
			_line += 1
			out.append(c)
			_pos += 1
			continue
		if c != "\\":
			out.append(c)
			_pos += 1
			continue
		# Python 2 byte-string escapes (Python Reference Manual 2.4.1).
		_pos += 1
		if _pos >= n:
			continue
		var e := _src[_pos]
		_pos += 1
		match e:
			"\n":
				_line += 1 # backslash-newline: both are dropped
			"\\", "'", "\"":
				out.append(e)
			"a":
				out.append(char(7))
			"b":
				out.append(char(8))
			"f":
				out.append(char(12))
			"n":
				out.append("\n")
			"r":
				out.append("\r")
			"t":
				out.append("\t")
			"v":
				out.append(char(11))
			"x":
				if _pos + 1 < n and _is_hex(_src[_pos]) and _is_hex(_src[_pos + 1]):
					var b := _src.substr(_pos, 2).hex_to_int()
					if b == 0:
						return _fail(_line, "unsupported NUL byte in a string literal")
					out.append(_byte(b))
					_pos += 2
				else:
					return _fail(_line, "ValueError: invalid \\x escape")
			_:
				if e >= "0" and e <= "7":
					var value := e.to_int()
					var count := 1
					while count < 3 and _pos < n and _src[_pos] >= "0" and _src[_pos] <= "7":
						value = value * 8 + _src[_pos].to_int()
						_pos += 1
						count += 1
					if value & 0xFF == 0:
						return _fail(_line, "unsupported NUL byte in a string literal")
					out.append(_byte(value & 0xFF))
				else:
					out.append("\\")
					out.append(e)
	_emit(T_STRING, "".join(out), start_line)
	return true


func _byte(b: int) -> String:
	if b < 0x80:
		return char(b)
	return _decode_byte.call(b)


## A decimal float literal, correctly rounded, or `null` outside the range this proves.
## `String.to_float` is not correctly rounded (it reads "0.47843137254901963" one unit in the
## last place away from 122/255.0), so the literal is read as an integer D and a power of ten E:
## when D < 2^53 and |E| <= 22 both are exact doubles and one multiplication or division rounds
## once, which is the correctly rounded value (Clinger's fast path). Every float literal in the
## original layouts has at most six digits.
static func parse_float(text: String) -> Variant:
	var mantissa := text
	var exponent := 0
	var e_at := maxi(text.find("e"), text.find("E"))
	if e_at >= 0:
		mantissa = text.substr(0, e_at)
		exponent = text.substr(e_at + 1).to_int()
	var dot := mantissa.find(".")
	if dot >= 0:
		exponent -= mantissa.length() - dot - 1
		mantissa = mantissa.substr(0, dot) + mantissa.substr(dot + 1)
	mantissa = mantissa.lstrip("0")
	if mantissa.is_empty():
		return 0.0
	while mantissa.ends_with("0"):
		mantissa = mantissa.substr(0, mantissa.length() - 1)
		exponent += 1
	if mantissa.length() > 15 or absi(exponent) > 22:
		return null
	var d := float(mantissa.to_int())
	var power := 1.0
	for i in absi(exponent):
		power *= 10.0
	return d * power if exponent >= 0 else d / power
