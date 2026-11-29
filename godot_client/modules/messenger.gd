## Port of the "messenger" module (source/UserInterface/PythonMessenger.cpp:169).
class_name messenger
extends messenger_constants


# PythonMessenger.cpp:128 messengerRemoveFriend
static func RemoveFriend(szKey: String) -> void:
	CPythonMessenger.Instance().RemoveFriend(szKey)


# PythonMessenger.cpp:138 messengerIsFriendByName
static func IsFriendByName(szName: String) -> int:
	return 1 if CPythonMessenger.Instance().IsFriendByName(szName) else 0


# PythonMessenger.cpp:147 messengerDestroy
static func Destroy() -> void:
	CPythonMessenger.Instance().Destroy()


# PythonMessenger.cpp:153 messengerRefreshGuildMember
static func RefreshGuildMember() -> void:
	CPythonMessenger.Instance().RefreshGuildMember()


# PythonMessenger.cpp:159 messengerSetMessengerHandler
static func SetMessengerHandler(poEventHandler: Object) -> void:
	CPythonMessenger.Instance().SetMessengerHandler(poEventHandler)
