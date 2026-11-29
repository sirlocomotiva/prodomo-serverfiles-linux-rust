# Port of CPythonMessenger (client/source/UserInterface/PythonMessenger.h/.cpp)
class_name CPythonMessenger
extends RefCounted

# PythonMessenger.h:9 EMessengerGroupIndex
const MESSENGER_GRUOP_INDEX_FRIEND := 0
const MESSENGER_GRUOP_INDEX_GUILD := 1
const MESSENGER_GROUP_INDEX_TEAM := 2  # ENABLE_MESSENGER_TEAM

static var _instance: CPythonMessenger

# Set<String> -> Dictionary<String, bool>
var m_FriendNameMap: Dictionary = {}
var m_TeamNameMap: Dictionary = {}  # ENABLE_MESSENGER_TEAM
# Map<String, int> -> Dictionary<String, int> (0 = offline, 1 = online)
var m_GuildMemberStateMap: Dictionary = {}
var m_poMessengerHandler: Object = null


static func Instance() -> CPythonMessenger:
	if _instance == null:
		_instance = CPythonMessenger.new()
	return _instance


# PythonMessenger.cpp:117 CPythonMessenger::CPythonMessenger
func _init() -> void:
	m_poMessengerHandler = null


static func _call_handler(handler: Object, method_name: String, args: Array) -> void:
	if handler == null:
		return
	if handler.has_method(method_name):
		handler.callv(method_name, args)


# PythonMessenger.cpp:4 CPythonMessenger::RemoveFriend
func RemoveFriend(c_szKey: String) -> void:
	m_FriendNameMap.erase(c_szKey)
	# FIX_DELETE_FRIEND_REFRESH
	if m_poMessengerHandler != null:
		_call_handler(m_poMessengerHandler, "OnRemoveList", [MESSENGER_GRUOP_INDEX_FRIEND, c_szKey])


# PythonMessenger.cpp:14 CPythonMessenger::OnFriendLogin
func OnFriendLogin(c_szKey: String) -> void:
	m_FriendNameMap[c_szKey] = true
	if m_poMessengerHandler != null:
		_call_handler(m_poMessengerHandler, "OnLogin", [MESSENGER_GRUOP_INDEX_FRIEND, c_szKey])


# PythonMessenger.cpp:22 CPythonMessenger::OnFriendLogout
func OnFriendLogout(c_szKey: String) -> void:
	m_FriendNameMap[c_szKey] = true
	if m_poMessengerHandler != null:
		_call_handler(m_poMessengerHandler, "OnLogout", [MESSENGER_GRUOP_INDEX_FRIEND, c_szKey])


# PythonMessenger.cpp:31 CPythonMessenger::OnTeamLogin (ENABLE_MESSENGER_TEAM)
func OnTeamLogin(c_szKey: String) -> void:
	m_TeamNameMap[c_szKey] = true
	# Defect: PythonMessenger.cpp:35 did not check m_poMessengerHandler before calling.
	if m_poMessengerHandler != null:
		_call_handler(m_poMessengerHandler, "OnLogin", [MESSENGER_GROUP_INDEX_TEAM, c_szKey])


# PythonMessenger.cpp:38 CPythonMessenger::OnTeamLogout (ENABLE_MESSENGER_TEAM)
func OnTeamLogout(c_szKey: String) -> void:
	m_TeamNameMap[c_szKey] = true
	if m_poMessengerHandler != null:
		_call_handler(m_poMessengerHandler, "OnLogout", [MESSENGER_GROUP_INDEX_TEAM, c_szKey])


# PythonMessenger.cpp:47 CPythonMessenger::IsFriendByKey
func IsFriendByKey(c_szKey: String) -> bool:
	return m_FriendNameMap.has(c_szKey)


# PythonMessenger.cpp:52 CPythonMessenger::IsFriendByName
func IsFriendByName(c_szName: String) -> bool:
	return IsFriendByKey(c_szName)


# PythonMessenger.cpp:57 CPythonMessenger::AppendGuildMember
func AppendGuildMember(c_szName: String) -> void:
	if m_GuildMemberStateMap.has(c_szName):
		return
	LogoutGuildMember(c_szName)


# PythonMessenger.cpp:65 CPythonMessenger::RemoveGuildMember
func RemoveGuildMember(c_szName: String) -> void:
	m_GuildMemberStateMap.erase(c_szName)
	if m_poMessengerHandler != null:
		_call_handler(m_poMessengerHandler, "OnRemoveList", [MESSENGER_GRUOP_INDEX_GUILD, c_szName])


# PythonMessenger.cpp:73 CPythonMessenger::RemoveAllGuildMember
func RemoveAllGuildMember() -> void:
	m_GuildMemberStateMap.clear()
	if m_poMessengerHandler != null:
		_call_handler(m_poMessengerHandler, "OnRemoveAllList", [MESSENGER_GRUOP_INDEX_GUILD])


# PythonMessenger.cpp:81 CPythonMessenger::LoginGuildMember
func LoginGuildMember(c_szName: String) -> void:
	m_GuildMemberStateMap[c_szName] = 1
	if m_poMessengerHandler != null:
		_call_handler(m_poMessengerHandler, "OnLogin", [MESSENGER_GRUOP_INDEX_GUILD, c_szName])


# PythonMessenger.cpp:88 CPythonMessenger::LogoutGuildMember
func LogoutGuildMember(c_szName: String) -> void:
	m_GuildMemberStateMap[c_szName] = 0
	if m_poMessengerHandler != null:
		_call_handler(m_poMessengerHandler, "OnLogout", [MESSENGER_GRUOP_INDEX_GUILD, c_szName])


# PythonMessenger.cpp:95 CPythonMessenger::RefreshGuildMember
func RefreshGuildMember() -> void:
	# Defect: PythonMessenger.cpp:97 did not guard null m_poMessengerHandler before loop.
	if m_poMessengerHandler == null:
		return
	for member_name in m_GuildMemberStateMap.keys():
		if int(m_GuildMemberStateMap[member_name]) != 0:
			_call_handler(m_poMessengerHandler, "OnLogin", [MESSENGER_GRUOP_INDEX_GUILD, str(member_name)])
		else:
			_call_handler(m_poMessengerHandler, "OnLogout", [MESSENGER_GRUOP_INDEX_GUILD, str(member_name)])


# PythonMessenger.cpp:106 CPythonMessenger::Destroy
func Destroy() -> void:
	m_FriendNameMap.clear()
	m_GuildMemberStateMap.clear()


# PythonMessenger.cpp:112 CPythonMessenger::SetMessengerHandler
func SetMessengerHandler(poHandler: Object) -> void:
	m_poMessengerHandler = poHandler
