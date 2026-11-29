## Port of `client/root/system.py` (godot_client/PORTING.md): early client bootstrap,
## trace/error file redirection, pack file reader, path helpers, exception formatting,
## and launching the main script (`prototype.py`).
class_name system
extends RefCounted

# system.py:68, 345, 347, 349
static var NEW_PACK_FILE: bool = true
static var __DEBUG__: int = 0
static var __COMMAND_LINE__: String = ""
static var loginMark: String = "-cs"
static var g_bDebugMode: bool = false

# system.py:5-6
static var path: PackedStringArray = PackedStringArray(["lib"])

# system.py:47-48
static var stdout: Variant = null
static var stderr: Variant = null


# system.py:8 TraceFile
class TraceFile:
	extends RefCounted

	# system.py:9 TraceFile.write
	func write(msg: String) -> void:
		dbg.Trace(msg)


# system.py:12 TraceErrorFile
class TraceErrorFile:
	extends RefCounted

	# system.py:13 TraceErrorFile.write
	func write(msg: String) -> void:
		dbg.TraceError(msg)
		dbg.RegisterExceptionString(msg)


# system.py:17 LogBoxFile
class LogBoxFile:
	extends RefCounted
	var stderrSave: Variant = null
	var msg: String = ""

	# system.py:18 LogBoxFile.__init__
	func _init() -> void:
		stderrSave = system.stderr
		msg = ""

	# system.py:25 LogBoxFile.restore
	func restore() -> void:
		system.stderr = stderrSave

	# system.py:28 LogBoxFile.write
	func write(text: String) -> void:
		msg = msg + text

	# system.py:31 LogBoxFile.show
	func show() -> void:
		dbg.LogBox(msg, "Error")


# system.py:56 pack_file_iterator
class pack_file_iterator:
	extends RefCounted
	var _pack_file: pack_file = null

	# system.py:57 pack_file_iterator.__init__
	func _init(p_packfile: pack_file) -> void:
		_pack_file = p_packfile

	# system.py:60 pack_file_iterator.next -> String, or "" at EOF
	func next() -> String:
		if _pack_file == null:
			return ""
		return _pack_file.readline()


# system.py:71 pack_file
class pack_file:
	extends RefCounted
	var data: String = ""
	var raw_bytes: PackedByteArray = PackedByteArray()
	var mode: String = "rb"
	var closed: bool = false
	var tell_size: int = 0
	var is_open: bool = false

	# system.py:72 pack_file.__init__
	func _init(filename: String, p_mode: String = "rb") -> void:
		assert(p_mode == "r" or p_mode == "rb")
		mode = p_mode
		closed = false
		tell_size = 0
		if not pack.Exist(filename):
			is_open = false
			return
		data = pack.Get(filename)
		if system.NEW_PACK_FILE and data.is_empty() and FileAccess.file_exists(filename):
			data = FileAccess.get_file_as_string(filename)
		raw_bytes = data.to_utf8_buffer()
		if mode == "r":
			data = "\n".join(data.split("\r\n"))
		is_open = true

	# system.py:87 pack_file.__iter__
	func iter() -> pack_file_iterator:
		return pack_file_iterator.new(self)

	# system.py:90 pack_file.read
	func read(length: int = 0) -> String:
		if data.is_empty():
			return ""
		if length > 0:
			var tmp := data.substr(0, length)
			if system.NEW_PACK_FILE:
				tell_size += tmp.length()
			data = data.substr(length)
			return tmp
		var all := data
		if system.NEW_PACK_FILE:
			tell_size += all.length()
		data = ""
		return all

	# system.py:106 pack_file.readline
	func readline() -> String:
		if data.is_empty():
			return ""
		var idx := data.find("\n")
		if idx < 0:
			return read(0)
		return read(idx + 1)

	# system.py:109 pack_file.readlines
	func readlines() -> PackedStringArray:
		var out := PackedStringArray()
		while true:
			var line := readline()
			if line.is_empty():
				break
			out.append(line)
		return out

	# system.py:113 pack_file.tell
	func tell() -> int:
		return tell_size

	# system.py:115 pack_file.close
	func close() -> void:
		closed = true
		data = ""
		raw_bytes = PackedByteArray()

	# system.py:118 pack_file.flush
	func flush() -> void:
		pass

	# system.py:120 pack_file.seek
	func seek(_offset: int = 0) -> void:
		pass


# system.py:124 open
static func open_file(filename: String, mode: String = "rb") -> Variant:
	if pack.Exist(filename) and (mode == "r" or mode == "rb"):
		return pack_file.new(filename, mode)
	if mode == "w" or mode == "wb":
		return FileAccess.open(filename, FileAccess.WRITE)
	return FileAccess.open(filename, FileAccess.READ)


# system.py:200 splitext
static func splitext(p: String) -> Array:
	var root := ""
	var ext := ""
	for i in p.length():
		var c := p.substr(i, 1)
		if c == "/":
			root = root + ext + c
			ext = ""
		elif c == ".":
			if not ext.is_empty():
				root = root + ext
				ext = c
			else:
				ext = c
		elif not ext.is_empty():
			ext = ext + c
		else:
			root = root + c
	return [root, ext]


# system.py:216 __IsCompiledFile__
static func __IsCompiledFile__(sFileName: String) -> int:
	var parts := splitext(sFileName)
	var sExt := String(parts[1]).to_lower()
	if sExt == ".pyc" or sExt == ".pyo":
		return 1
	return 0


# system.py:295 GetExceptionString
static func GetExceptionString(excTitle: String, excType: String = "Error", excMsg: String = "") -> String:
	return "\n\n%s - %s:%s\n" % [excTitle, excType, excMsg]


# system.py:317 ShowException
static func ShowException(excTitle: String) -> int:
	var excText := GetExceptionString(excTitle)
	dbg.TraceError(excText)
	app.Abort()
	return 0


# system.py:324 RunMainScript
static func RunMainScript(script_name: String, run_loop: bool = true) -> Variant:
	if stdout == null:
		stdout = TraceFile.new()
	if stderr == null:
		stderr = TraceErrorFile.new()

	var stem := String(splitext(script_name.get_file())[0]).to_lower()
	if stem == "prototype":
		if run_loop:
			prototype.RunApp()
			return prototype.mainStream
		var stream: Variant = prototype.StartApp()
		if stream == null and not prototype.last_error.is_empty():
			var msg: String = prototype.last_error
			dbg.TraceError(msg)
			dbg.LogBox(msg)
			app.Abort()
		return stream
	if app.RunPythonFile(script_name) == 0:
		var msg := GetExceptionString("Run", "IOError", "Cannot run script: %s" % script_name)
		dbg.TraceError(msg)
		dbg.LogBox(msg)
		app.Abort()
		return null
	return true


# system.py:344-355 module top-level bootstrap
static func Boot(command_line: String = "", run_loop: bool = true) -> Variant:
	stdout = TraceFile.new()
	stderr = TraceErrorFile.new()
	g_bDebugMode = (__DEBUG__ != 0)
	__COMMAND_LINE__ = command_line
	app.__COMMAND_LINE__ = command_line
	return RunMainScript("prototype.py", run_loop)
