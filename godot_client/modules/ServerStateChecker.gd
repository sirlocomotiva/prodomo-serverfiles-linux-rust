## Port of the "ServerStateChecker" module (source/UserInterface/ServerStateCheckerModule.cpp). Functions are ported by the ports that need them.
class_name ServerStateChecker
extends ServerStateChecker_constants


# ServerStateCheckerModule.cpp:4 ServerStateCheckerCreate
static func Create(poWnd: Variant) -> void:
	CServerStateChecker.Instance().Create(poWnd)


# ServerStateCheckerModule.cpp:14 ServerStateCheckerUpdate
static func Update() -> void:
	CServerStateChecker.Instance().Update()


# ServerStateCheckerModule.cpp:20 ServerStateCheckerRequest
static func Request() -> void:
	CServerStateChecker.Instance().Request()


# ServerStateCheckerModule.cpp:26 ServerStateCheckerAddChannel
static func AddChannel(nServerIndex: int, szAddr: String, nPort: int) -> void:
	CServerStateChecker.Instance().AddChannel(nServerIndex, szAddr, nPort)


# ServerStateCheckerModule.cpp:45 ServerStateCheckerInitialize: the original reads no argument,
# so `ServerStateChecker.Initialize(self)` (intrologin.py:242) passes one it ignores.
static func Initialize(_poIgnored: Variant = null) -> void:
	CServerStateChecker.Instance().Initialize()
