## Port of the "profiler" module (source/UserInterface/PythonProfilerModule.cpp).
class_name profiler
extends profiler_constants

static var _stack: Array = []
static var _durations_usec: Dictionary = {}


# PythonProfilerModule.cpp:4 profilerPush
static func Push(szName: String) -> void:
	_stack.append({"name": szName, "start_usec": Time.get_ticks_usec()})


# PythonProfilerModule.cpp:13 profilerPop
static func Pop(szName: String) -> void:
	var now: int = Time.get_ticks_usec()
	for i in range(_stack.size() - 1, -1, -1):
		var entry: Dictionary = _stack[i]
		if str(entry.get("name", "")) == szName:
			var elapsed: int = now - int(entry.get("start_usec", now))
			_durations_usec[szName] = elapsed
			_stack.remove_at(i)
			return


static func GetLastDurationUsec(szName: String) -> int:
	return int(_durations_usec.get(szName, -1))


static func GetStackDepth() -> int:
	return _stack.size()


static func Clear() -> void:
	_stack.clear()
	_durations_usec.clear()
