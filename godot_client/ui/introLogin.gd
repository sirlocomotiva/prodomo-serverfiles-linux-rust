class_name introLogin
## Port of `client/root/intrologin.py`: the connection table and its getters, the language drop
## down, the saved-account store, and the login window.
##
## The saved accounts lived in the Windows registry (`HKEY_CURRENT_USER\SOFTWARE\ProdomoV5`,
## through `_winreg`). The port keeps them in `user://registry.cfg`, one ConfigFile section per
## registry path, with the same value names (`account_<n>_login`): a Divergence the platform
## forces (macOS has no registry). The original also saved `account_<n>_password` as plain text;
## the port saves no password (`LoginWindow.__LoadAccount`, a Defect fixed).

const LangDropDown = preload("res://ui/introLogin/lang_drop_down.gd") # intrologin.py:49
const LoginWindow = preload("res://ui/introLogin/login_window.gd") # intrologin.py:208

## intrologin.py:5 CONNECTION_DATA. A static variable, so that a test or an Operator build can
## point the client at another server, as editing the module would.
static var CONNECTION_DATA := {
	"ip": "188.212.103.4",
	"auth": 30001,
	"guildmark": 30003,
	"name": "LoT2",
	"channels": [30003, 30007, 30011, 30015],
	"max_saved_account": 8,
	"max_show_account": 4,
	"max_account_pages": 2,
	"register_url": "https://prodomo.to/register",
}

const LOGIN_PATH_PRODOMO = "d:/ymir work/ui/login/" # intrologin.py:47

const REGISTRY_PATH = "SOFTWARE\\ProdomoV5" # intrologin.py:188
const REGISTRY_FILE = "user://registry.cfg"


# intrologin.py:17 GetIP
static func GetIP():
	return CONNECTION_DATA["ip"]


# intrologin.py:20 GetAuthPort
static func GetAuthPort():
	return CONNECTION_DATA["auth"]


# intrologin.py:23 GetGuildMarkPort
static func GetGuildMarkPort():
	return CONNECTION_DATA["guildmark"]


# intrologin.py:26 GetServerName
static func GetServerName():
	return CONNECTION_DATA["name"]


# intrologin.py:29 GetPortByChannel
static func GetPortByChannel(index):
	return CONNECTION_DATA["channels"][index]


# intrologin.py:32 GetChannelsLength
static func GetChannelsLength():
	return len(CONNECTION_DATA["channels"])


# intrologin.py:35 GetMaxAccounts
static func GetMaxAccounts():
	return CONNECTION_DATA.get("max_saved_account")


# intrologin.py:38 GetMaxShowAccounts
static func GetMaxShowAccounts():
	return CONNECTION_DATA.get("max_show_account")


# intrologin.py:41 GetMaxAccountPages
static func GetMaxAccountPages():
	return CONNECTION_DATA.get("max_account_pages")


# intrologin.py:44 GetCreateAccountUrl
static func GetCreateAccountUrl():
	return CONNECTION_DATA.get("register_url")


# intrologin.py:189 AddRegistryKey: true when written, false where WindowsError was raised.
static func AddRegistryKey(name, value):
	var config := ConfigFile.new()
	var err := config.load(REGISTRY_FILE)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		return false
	config.set_value(REGISTRY_PATH, name, str(value))
	return config.save(REGISTRY_FILE) == OK


# intrologin.py:199 GetRegistryKey: the value as a string, or `default` where the key or the
# value is missing.
static func GetRegistryKey(name, default = null):
	var config := ConfigFile.new()
	if config.load(REGISTRY_FILE) != OK:
		return default
	if not config.has_section_key(REGISTRY_PATH, name):
		return default
	return str(config.get_value(REGISTRY_PATH, name))
