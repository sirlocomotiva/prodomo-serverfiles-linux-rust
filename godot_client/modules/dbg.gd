## Port of the "dbg" module (source/ScriptLib/PythonDebugModule.cpp). Functions are ported by the ports that need them.
class_name dbg
extends dbg_constants

## PythonDebugModule.cpp:5 dbgLogBox: a message box in the original; the port writes it as an
## error with its caption.
static func LogBox(szMsg: String, szCaption: Variant = null) -> void:
	if szCaption == null:
		push_error(szMsg)
	else:
		push_error("%s: %s" % [szCaption, szMsg])


## PythonDebugModule.cpp:22 dbgTrace
static func Trace(szMsg: String) -> void:
	printraw(szMsg)


## PythonDebugModule.cpp:32 dbgTracen
static func Tracen(szMsg: String) -> void:
	print(szMsg)


## PythonDebugModule.cpp:42 dbgTraceError: `TraceError("%s", szMsg)`.
static func TraceError(szMsg: String) -> void:
	push_error(szMsg)


static var _exception_strings: PackedStringArray = []


## PythonDebugModule.cpp:52 dbgRegisterExceptionString: hands the text to the exception sender
## (`g_pkExceptionSender`), which the crash report includes.
static func RegisterExceptionString(szMsg: String) -> void:
	_exception_strings.append(szMsg)
