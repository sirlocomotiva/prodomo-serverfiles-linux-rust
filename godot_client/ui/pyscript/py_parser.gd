extends RefCounted
## The Python 2 parser for the layout files (see `pyscript.gd` for the subset). It follows the
## Python 2.7 grammar (`Grammar/Grammar`) for the productions the layouts use and refuses every
## other production with `file:line: unsupported <construct>`.
##
## A node is an `Array`: `[kind, line, ...]`, kinds below.

const Tok = preload("res://ui/pyscript/py_tokenizer.gd")

# Statements.
const S_IMPORT := 0 # [k, line, names: Array[String]]
const S_ASSIGN := 1 # [k, line, target, value]
const S_AUGASSIGN := 2 # [k, line, target, op, value]
const S_IF := 3 # [k, line, branches: Array[[test, body]], else_body: Array or null]
const S_EXPR := 4 # [k, line, value]
# Expressions.
const E_CONST := 10 # [k, line, value]
const E_NAME := 11 # [k, line, name]
const E_TUPLE := 12 # [k, line, items]
const E_LIST := 13 # [k, line, items]
const E_DICT := 14 # [k, line, keys, values]
const E_BINOP := 15 # [k, line, op, left, right]
const E_UNARY := 16 # [k, line, op, operand]
const E_BOOLOP := 17 # [k, line, op ("and"/"or"), values]
const E_NOT := 18 # [k, line, operand]
const E_COMPARE := 19 # [k, line, left, ops, comparators]
const E_ATTRIBUTE := 20 # [k, line, value, name]
const E_SUBSCRIPT := 21 # [k, line, value, index]
const E_CALL := 22 # [k, line, func, args]

## Python 2.7 keywords (`Lib/keyword.py`). `None`, `True` and `False` are names in Python 2.
const KEYWORDS: Array[String] = [
	"and", "as", "assert", "break", "class", "continue", "def", "del", "elif", "else", "except",
	"exec", "finally", "for", "from", "global", "if", "import", "in", "is", "lambda", "not", "or",
	"pass", "print", "raise", "return", "try", "while", "with", "yield",
]
## Keywords that only continue a construct; meeting one where a construct starts is a syntax
## error, not an unsupported construct.
const _SYNTAX_KEYWORDS: Array[String] = ["and", "as", "elif", "else", "except", "finally", "in", "is", "or"]
const _COMPARE_OPS: Array[String] = ["<", ">", "==", ">=", "<=", "!=", "<>"]

var filename: String
var error: String = ""

var _tokens: Array
var _i: int = 0


func _init(tokens: Array, file_name: String) -> void:
	_tokens = tokens
	filename = file_name


func _fail(line: int, message: String) -> Variant:
	if error.is_empty():
		error = "%s:%d: %s" % [filename, line, message]
	return null


func _peek() -> Array:
	return _tokens[_i]


func _line() -> int:
	return _tokens[_i][2]


func _is_op(op: String) -> bool:
	var t: Array = _tokens[_i]
	return t[0] == Tok.T_OP and t[1] == op


func _is_name(word: String) -> bool:
	var t: Array = _tokens[_i]
	return t[0] == Tok.T_NAME and t[1] == word


func _expect_op(op: String) -> bool:
	if not _is_op(op):
		_unexpected()
		return false
	_i += 1
	return true


## Refuses the current token: a keyword or operator outside the subset is named as unsupported,
## anything else is a syntax error.
func _unexpected() -> void:
	var t: Array = _tokens[_i]
	match t[0]:
		Tok.T_NAME:
			if t[1] in KEYWORDS and not (t[1] in _SYNTAX_KEYWORDS):
				_fail(t[2], "unsupported '%s'" % t[1])
			else:
				_fail(t[2], "SyntaxError: invalid syntax")
		Tok.T_OP:
			_fail(t[2], "unsupported '%s'" % t[1])
		Tok.T_INDENT:
			_fail(t[2], "IndentationError: unexpected indent")
		Tok.T_DEDENT, Tok.T_NEWLINE, Tok.T_END:
			_fail(t[2], "SyntaxError: invalid syntax")
		_:
			_fail(t[2], "SyntaxError: invalid syntax")


## file_input: (NEWLINE | stmt)* ENDMARKER
func parse_file() -> Variant:
	var body: Array = []
	while _peek()[0] != Tok.T_END:
		if _peek()[0] == Tok.T_NEWLINE:
			_i += 1
			continue
		if not _stmt(body):
			return null
	return body


func _stmt(into: Array) -> bool:
	if _is_name("if"):
		var node: Variant = _if_stmt()
		if node == null:
			return false
		into.append(node)
		return true
	var simple: Variant = _small_stmt()
	if simple == null:
		return false
	into.append(simple)
	if _is_op(";"):
		_unexpected()
		return false
	if _peek()[0] != Tok.T_NEWLINE:
		_unexpected()
		return false
	_i += 1
	return true


## if_stmt: 'if' test ':' suite ('elif' test ':' suite)* ['else' ':' suite]
func _if_stmt() -> Variant:
	var line := _line()
	var branches: Array = []
	var else_body: Variant = null
	_i += 1
	while true:
		var test: Variant = _test()
		if test == null or not _expect_op(":"):
			return null
		var body: Variant = _suite()
		if body == null:
			return null
		branches.append([test, body])
		if _is_name("elif"):
			_i += 1
			continue
		break
	if _is_name("else"):
		_i += 1
		if not _expect_op(":"):
			return null
		else_body = _suite()
		if else_body == null:
			return null
	return [S_IF, line, branches, else_body]


## suite: simple_stmt | NEWLINE INDENT stmt+ DEDENT
func _suite() -> Variant:
	var body: Array = []
	if _peek()[0] != Tok.T_NEWLINE:
		if not _stmt(body):
			return null
		return body
	_i += 1
	if _peek()[0] != Tok.T_INDENT:
		return _fail(_line(), "IndentationError: expected an indented block")
	_i += 1
	while _peek()[0] != Tok.T_DEDENT:
		if _peek()[0] == Tok.T_NEWLINE:
			_i += 1
			continue
		if not _stmt(body):
			return null
	_i += 1
	return body


func _small_stmt() -> Variant:
	var line := _line()
	if _is_name("import"):
		_i += 1
		var names: Array[String] = []
		while true:
			if _peek()[0] != Tok.T_NAME or _peek()[1] in KEYWORDS:
				_unexpected()
				return null
			names.append(_peek()[1])
			_i += 1
			if _is_op("."):
				return _fail(_line(), "unsupported dotted import")
			if _is_name("as"):
				return _fail(_line(), "unsupported 'import ... as'")
			if not _is_op(","):
				break
			_i += 1
		return [S_IMPORT, line, names]
	var t: Array = _peek()
	if t[0] == Tok.T_NAME and t[1] in KEYWORDS and not (t[1] in ["not", "lambda"]):
		_unexpected()
		return null
	var expr: Variant = _testlist()
	if expr == null:
		return null
	if _is_op("="):
		if not _is_target(expr):
			return _fail(_line(), "unsupported assignment target")
		_i += 1
		var value: Variant = _testlist()
		if value == null:
			return null
		if _is_op("="):
			return _fail(_line(), "unsupported chained assignment")
		return [S_ASSIGN, line, expr, value]
	if _is_op("+="):
		if not _is_target(expr):
			return _fail(_line(), "unsupported augmented assignment target")
		_i += 1
		var value: Variant = _testlist()
		if value == null:
			return null
		return [S_AUGASSIGN, line, expr, "+", value]
	if _peek()[0] == Tok.T_OP and String(_peek()[1]).ends_with("=") \
			and not (_peek()[1] in ["==", "<=", ">=", "!="]):
		_unexpected()
		return null
	return [S_EXPR, line, expr]


static func _is_target(node: Array) -> bool:
	return node[0] == E_NAME or node[0] == E_SUBSCRIPT


## testlist: test (',' test)* [','] — a bare comma list is a tuple.
func _testlist() -> Variant:
	var line := _line()
	var first: Variant = _test()
	if first == null:
		return null
	if not _is_op(","):
		return first
	var items: Array = [first]
	while _is_op(","):
		_i += 1
		if not _starts_test():
			break
		var item: Variant = _test()
		if item == null:
			return null
		items.append(item)
	return [E_TUPLE, line, items]


## Whether the current token can begin a `test`.
func _starts_test() -> bool:
	var t: Array = _peek()
	match t[0]:
		Tok.T_NAME:
			return not (t[1] in KEYWORDS) or t[1] == "not" or t[1] == "lambda"
		Tok.T_NUMBER, Tok.T_STRING:
			return true
		Tok.T_OP:
			return t[1] in ["(", "[", "{", "-", "+", "~", "`"]
	return false


## test: or_test ['if' or_test 'else' test] | lambdef
func _test() -> Variant:
	if _is_name("lambda"):
		_unexpected()
		return null
	var node: Variant = _or_test()
	if node == null:
		return null
	if _is_name("if"):
		return _fail(_line(), "unsupported conditional expression")
	return node


func _or_test() -> Variant:
	var line := _line()
	var first: Variant = _and_test()
	if first == null or not _is_name("or"):
		return first
	var values: Array = [first]
	while _is_name("or"):
		_i += 1
		var next: Variant = _and_test()
		if next == null:
			return null
		values.append(next)
	return [E_BOOLOP, line, "or", values]


func _and_test() -> Variant:
	var line := _line()
	var first: Variant = _not_test()
	if first == null or not _is_name("and"):
		return first
	var values: Array = [first]
	while _is_name("and"):
		_i += 1
		var next: Variant = _not_test()
		if next == null:
			return null
		values.append(next)
	return [E_BOOLOP, line, "and", values]


func _not_test() -> Variant:
	if _is_name("not"):
		var line := _line()
		_i += 1
		var operand: Variant = _not_test()
		if operand == null:
			return null
		return [E_NOT, line, operand]
	return _comparison()


## comparison: expr (comp_op expr)*, a chain; `in`, `not in`, `is` stay outside the subset.
func _comparison() -> Variant:
	var line := _line()
	var left: Variant = _expr()
	if left == null:
		return null
	var ops: Array[String] = []
	var comparators: Array = []
	while true:
		if _is_name("in") or _is_name("is") or _is_name("not"):
			return _fail(_line(), "unsupported comparison '%s'" % _peek()[1])
		if _peek()[0] == Tok.T_OP and _peek()[1] in _COMPARE_OPS:
			ops.append(_peek()[1])
			_i += 1
			var right: Variant = _expr()
			if right == null:
				return null
			comparators.append(right)
			continue
		break
	if ops.is_empty():
		return left
	return [E_COMPARE, line, left, ops, comparators]


## expr: xor_expr ('|' xor_expr)*; the bitwise and shift levels are outside the subset, so
## an operator of theirs after an arithmetic expression is refused.
func _expr() -> Variant:
	var node: Variant = _arith()
	if node == null:
		return null
	if _peek()[0] == Tok.T_OP and _peek()[1] in ["|", "^", "&", "<<", ">>"]:
		_unexpected()
		return null
	return node


## arith_expr: term (('+'|'-') term)*
func _arith() -> Variant:
	var left: Variant = _term()
	if left == null:
		return null
	while _is_op("+") or _is_op("-"):
		var line := _line()
		var op: String = _peek()[1]
		_i += 1
		var right: Variant = _term()
		if right == null:
			return null
		left = [E_BINOP, line, op, left, right]
	return left


## term: factor (('*'|'/'|'%'|'//') factor)*; `%` and `//` are outside the subset.
func _term() -> Variant:
	var left: Variant = _factor()
	if left == null:
		return null
	while true:
		if _is_op("%") or _is_op("//"):
			_unexpected()
			return null
		if not (_is_op("*") or _is_op("/")):
			break
		var line := _line()
		var op: String = _peek()[1]
		_i += 1
		var right: Variant = _factor()
		if right == null:
			return null
		left = [E_BINOP, line, op, left, right]
	return left


## factor: ('+'|'-'|'~') factor | power
func _factor() -> Variant:
	if _is_op("+") or _is_op("-"):
		var line := _line()
		var op: String = _peek()[1]
		_i += 1
		var operand: Variant = _factor()
		if operand == null:
			return null
		return [E_UNARY, line, op, operand]
	if _is_op("~"):
		_unexpected()
		return null
	return _power()


## power: atom trailer* ['**' factor]; `**` is outside the subset.
func _power() -> Variant:
	var node: Variant = _atom()
	if node == null:
		return null
	while true:
		var line := _line()
		if _is_op("("):
			_i += 1
			var args: Array = []
			while not _is_op(")"):
				if _is_op("*") or _is_op("**"):
					return _fail(_line(), "unsupported argument unpacking")
				var arg: Variant = _test()
				if arg == null:
					return null
				if _is_op("="):
					return _fail(_line(), "unsupported keyword argument")
				if _is_name("for"):
					return _fail(_line(), "unsupported generator expression")
				args.append(arg)
				if _is_op(","):
					_i += 1
					continue
				if not _is_op(")"):
					_unexpected()
					return null
			_i += 1
			node = [E_CALL, line, node, args]
		elif _is_op("["):
			_i += 1
			if _is_op(":"):
				return _fail(_line(), "unsupported slice")
			var index: Variant = _test()
			if index == null:
				return null
			if _is_op(":") or _is_op(","):
				return _fail(_line(), "unsupported slice")
			if not _expect_op("]"):
				return null
			node = [E_SUBSCRIPT, line, node, index]
		elif _is_op("."):
			_i += 1
			if _peek()[0] != Tok.T_NAME:
				_unexpected()
				return null
			node = [E_ATTRIBUTE, line, node, _peek()[1]]
			_i += 1
		else:
			break
	if _is_op("**"):
		_unexpected()
		return null
	return node


## atom: '(' [testlist] ')' | '[' [listmaker] ']' | '{' [dictmaker] '}' | NAME | NUMBER | STRING+
func _atom() -> Variant:
	var t: Array = _peek()
	var line: int = t[2]
	match t[0]:
		Tok.T_NUMBER:
			_i += 1
			return [E_CONST, line, t[1]]
		Tok.T_STRING:
			# Adjacent literals are one literal.
			var parts := PackedStringArray()
			while _peek()[0] == Tok.T_STRING:
				parts.append(_peek()[1])
				_i += 1
			return [E_CONST, line, "".join(parts)]
		Tok.T_NAME:
			if t[1] in KEYWORDS:
				_unexpected()
				return null
			_i += 1
			return [E_NAME, line, t[1]]
		Tok.T_OP:
			match t[1]:
				"(":
					_i += 1
					if _is_op(")"):
						_i += 1
						return [E_TUPLE, line, []]
					var first: Variant = _test()
					if first == null:
						return null
					if _is_name("for"):
						return _fail(_line(), "unsupported generator expression")
					if _is_op(")"):
						_i += 1
						return first
					var items: Array = [first]
					while _is_op(","):
						_i += 1
						if _is_op(")"):
							break
						var item: Variant = _test()
						if item == null:
							return null
						items.append(item)
					if not _expect_op(")"):
						return null
					return [E_TUPLE, line, items]
				"[":
					_i += 1
					var items: Array = []
					while not _is_op("]"):
						var item: Variant = _test()
						if item == null:
							return null
						if _is_name("for"):
							return _fail(_line(), "unsupported list comprehension")
						items.append(item)
						if _is_op(","):
							_i += 1
							continue
						if not _is_op("]"):
							_unexpected()
							return null
					_i += 1
					return [E_LIST, line, items]
				"{":
					_i += 1
					var keys: Array = []
					var values: Array = []
					while not _is_op("}"):
						var key: Variant = _test()
						if key == null:
							return null
						if not _is_op(":"):
							if _is_op(",") or _is_op("}"):
								return _fail(_line(), "unsupported set display")
							if _is_name("for"):
								return _fail(_line(), "unsupported comprehension")
							_unexpected()
							return null
						_i += 1
						var value: Variant = _test()
						if value == null:
							return null
						if _is_name("for"):
							return _fail(_line(), "unsupported dict comprehension")
						keys.append(key)
						values.append(value)
						if _is_op(","):
							_i += 1
							continue
						if not _is_op("}"):
							_unexpected()
							return null
					_i += 1
					return [E_DICT, line, keys, values]
	_unexpected()
	return null
