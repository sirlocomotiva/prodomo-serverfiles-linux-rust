extends RefCounted
## Python 2 operations the translated `ui.py` classes use where GDScript differs and the operand
## types are known only at run time (godot_client/PORTING.md, "Python 2 to GDScript").
## `ui._py` names this script.

const _PY = preload("res://ui/py.gd")


## `a / b`: two ints floor (Python 2); anything with a float divides as floats.
static func div(a: Variant, b: Variant) -> Variant:
	if typeof(a) == TYPE_INT and typeof(b) == TYPE_INT:
		return _PY.div(a, b)
	return float(a) / float(b)


## `a % b`: a String on the left formats (a tuple is the argument list, anything else is one
## argument); two ints take the sign of `b`; floats as Python's `fmod` adjusted to `b`'s sign.
static func mod(a: Variant, b: Variant) -> Variant:
	if typeof(a) == TYPE_STRING or typeof(a) == TYPE_STRING_NAME:
		return String(a) % (b if typeof(b) == TYPE_ARRAY else [b])
	if typeof(a) == TYPE_INT and typeof(b) == TYPE_INT:
		return _PY.mod(a, b)
	var r := fmod(float(a), float(b))
	if r != 0.0 and ((r < 0.0) != (float(b) < 0.0)):
		r += float(b)
	return r


## `x[lo:hi]` on a str, list or tuple; `hi` null is the end. Negative bounds count from the end
## and are clamped, as Python clamps them.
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


## `d.items()`: a list of `[key, value]` pairs in the dictionary's order.
static func items(d: Dictionary) -> Array:
	var out := []
	for k in d:
		out.append([k, d[k]])
	return out


## `del x[k]`: a list loses its element at index `k`, a dict its key `k`.
static func delitem(x: Variant, k: Variant) -> void:
	if typeof(x) == TYPE_ARRAY:
		(x as Array).remove_at(k)
	else:
		(x as Dictionary).erase(k)


static var _clock_start := -1


## `time.clock()` on Windows (Python 2): seconds since the first call, from the performance
## counter.
static func clock() -> float:
	var now := Time.get_ticks_usec()
	if _clock_start < 0:
		_clock_start = now
	return float(now - _clock_start) / 1000000.0


## The VFS autoload (`autoload/vfs.gd`), looked up at run time: a `--script` run compiles its
## scripts before the autoloads exist, so naming `VFS` in a class file would not compile there.
static func vfs() -> Object:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("VFS")


## `a == b` as Python 2 compares: numbers and booleans by value (`1 == True`), values of
## different kinds unequal. GDScript's `==` raises on `1 == true` or `0 == callable`.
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


## `f()` where `f` is a class or a function, as ui.py calls a value it took from a dict
## (`candidateWindowClass()`, `createToolTipWindowDict[type]()`): a class is a Script here and is
## instantiated; anything else is a Callable.
static func call0(f: Variant) -> Variant:
	if f is Script:
		return (f as Script).new()
	return (f as Callable).call()
