class_name stringCommander
## Port of `client/root/stringcommander.py` (godot_client/PORTING.md).


# stringcommander.py:3 CallBackFunction
class CallBackFunction extends RefCounted:
	var _func: Callable
	var argCount: int = 1

	# stringcommander.py:22 CallBackFunction.__init__
	func _init(mfunc: Callable) -> void:
		self._func = mfunc
		# Python's co_argcount includes `self`; GDScript's get_argument_count() does not.
		self.argCount = mfunc.get_argument_count() + 1

	# stringcommander.py:30 CallBackFunction.__call__
	func callv_args(args: Array):
		if not self._func.is_valid():
			return null
		if self.argCount > 1:
			return self._func.callv(args)
		return self._func.call()

	# stringcommander.py:33 CallBackFunction.GetArgumentCount
	func GetArgumentCount() -> int:
		return self.argCount


# stringcommander.py:36 Analyzer
class Analyzer extends RefCounted:
	var cmdDict: Dictionary = {}

	# stringcommander.py:37 Analyzer.__init__
	func _init() -> void:
		self.cmdDict = {}

	# stringcommander.py:40 Analyzer.SAFE_RegisterCallBack
	func SAFE_RegisterCallBack(cmd: String, callBackFunc: Callable) -> void:
		self.cmdDict[cmd] = CallBackFunction.new(callBackFunc)

	# stringcommander.py:43 Analyzer.Run
	func Run(line: String) -> int:
		var raw_tokens := line.strip_edges().split(" ", false)
		var tokens: Array = []
		for t in raw_tokens:
			for sub in t.split("\t", false):
				tokens.append(sub)
		if tokens.is_empty():
			return 1

		var cmd: String = tokens.pop_front()
		if not self.cmdDict.has(cmd):
			return 0

		var callBackFunc: CallBackFunction = self.cmdDict[cmd]
		var need_args := callBackFunc.GetArgumentCount() - 1
		if tokens.size() < need_args:
			push_error("Analyzer.Run(line=%s) - cmd=%s, curArgCount[%d]<needArgCount[%d]" % [line, cmd, tokens.size(), need_args])
			return 0

		callBackFunc.callv_args(tokens.slice(0, need_args))
		return 1
