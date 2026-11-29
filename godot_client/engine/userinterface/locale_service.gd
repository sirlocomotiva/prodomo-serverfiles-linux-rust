class_name LocaleService
## Port of the locale service of `client/source/UserInterface/Locale.cpp` (the `LocaleService_*`
## functions; `Locale` is taken by an autoload), the live branch of
## the release build (`LOCALE_SERVICE_EUROPE`, so `_LSS_USE_LOCALE_CFG` and
## `_LSS_SERVICE_NAME` = `LSS_EUROPE`, Locale.cpp:202-204): the service name is fixed, and the
## code page, locale name and locale path come from `loca.cfg`.
##
## The original calls `LocaleService_LoadConfig("configs/locale.cfg")` once at startup
## (UserInterface.cpp:937). Until the application port does, the getters load it at their first
## use, which reads the same file the same way.

const LSS_YMIR := "YMIR" # Locale.cpp:10
const LSS_JAPAN := "JAPAN"
const LSS_ENGLISH := "ENGLISH"
const LSS_HONGKONG := "HONGKONG"
const LSS_TAIWAN := "TAIWAN"
const LSS_NEWCIBN := "NEWCIBN"
const LSS_EUROPE := "EUROPE"
const LSS_GLOBAL := "GLOBAL"
const _LSS_SERVICE_NAME := LSS_EUROPE # Locale.cpp:204

static var MULTI_LOCALE_SERVICE := "YMIR" # Locale.cpp:27
static var MULTI_LOCALE_PATH := "locale/ymir"
static var MULTI_LOCALE_NAME := "ymir"
static var MULTI_LOCALE_CODE := 949
static var IS_CHEONMA := false # Locale.cpp:19
static var __SECURITY_KEY_STRING__ := "1234abcd5678efgh" # Locale.cpp:25
static var s_strLocaCfgPath := "user://loca.cfg"
static var _loaded := false


# Locale.cpp:33 LocaleService_LoadConfig. `loca.cfg` wins over `fileName` when it exists; its
# first line is "<code page> <name>" (the other file's is "<id> <code page> <name>"). Read
# through the VFS autoload, which maps the client's loose files to the converted assets.
static func LocaleService_LoadConfig(fileName: String) -> void:
	var bMultiLocale := false
	var szMultiLocale := "loca.cfg"
	var text := ""
	if not s_strLocaCfgPath.is_empty() and FileAccess.file_exists(s_strLocaCfgPath):
		_loaded = true
		bMultiLocale = true
		fileName = s_strLocaCfgPath
		text = FileAccess.get_file_as_string(s_strLocaCfgPath)
	else:
		var vfs := _vfs()
		if vfs == null:
			return
		_loaded = true
		if vfs.call("file_exists", szMultiLocale):
			bMultiLocale = true
			fileName = szMultiLocale
		if not vfs.call("file_exists", fileName):
			return
		text = vfs.call("read_text", fileName)
	var line := text.split("\n")[0].substr(0, 254)
	var fields := line.split(" ", false)
	var fields_clean: PackedStringArray = []
	for f in fields:
		for g in f.split("\t", false):
			fields_clean.append(g.strip_edges())
	var need := 2 if bMultiLocale else 3
	# sscanf leaves `code` and `name` uninitialized when the line does not match and the
	# original copies them anyway (a Defect); a line that does not match leaves the defaults.
	if fields_clean.size() < need or not fields_clean[need - 2].is_valid_int():
		push_error("LocaleService_LoadConfig: %s: the first line does not read as a locale" % fileName)
		return
	MULTI_LOCALE_CODE = int(fields_clean[need - 2])
	MULTI_LOCALE_NAME = fields_clean[need - 1]
	MULTI_LOCALE_PATH = "locale/%s" % MULTI_LOCALE_NAME


# Locale.cpp:244 LocaleService_GetName
static func LocaleService_GetName() -> String:
	return _LSS_SERVICE_NAME


# Locale.cpp:248 LocaleService_GetCodePage
static func LocaleService_GetCodePage() -> int:
	_ensure_loaded()
	return MULTI_LOCALE_CODE


# Locale.cpp:249 LocaleService_GetLocaleName
static func LocaleService_GetLocaleName() -> String:
	_ensure_loaded()
	return MULTI_LOCALE_NAME


# Locale.cpp:250 LocaleService_GetLocalePath
static func LocaleService_GetLocalePath() -> String:
	_ensure_loaded()
	return MULTI_LOCALE_PATH


static func _ensure_loaded() -> void:
	if not _loaded:
		LocaleService_LoadConfig("configs/locale.cfg")


## The VFS autoload, looked up at run time: a `--script` run compiles scripts before the
## autoloads exist.
static func _vfs() -> Object:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	var vfs: Node = tree.root.get_node_or_null("VFS")
	if vfs == null or not bool(vfs.get("is_ready")):
		return null
	return vfs

# --- The player, item and skill port (G4). ---------------------------------------------------

# Locale.cpp:433 LocaleService_IsYMIR
static func LocaleService_IsYMIR() -> bool:
	return LocaleService_GetName().to_lower() == LSS_YMIR.to_lower() \
			or LocaleService_GetLocaleName().to_lower() == "ymir"


# Locale.cpp:195 LocaleService_IsCHEONMA
static func LocaleService_IsCHEONMA() -> bool:
	return LocaleService_IsYMIR()


# Locale.cpp:142 LocaleService_GetSkillPower
static func LocaleService_GetSkillPower(level: int) -> int:
	const SKILL_POWER_NUM := 50
	level &= 0xffffffff
	if level >= SKILL_POWER_NUM:
		return 0
	if LocaleService_IsCHEONMA():
		const CHEONMA_SKILL_POWERS := [
			0,
			5, 7, 9, 11, 13,
			15, 17, 19, 20, 22,
			24, 26, 28, 30, 32,
			34, 36, 38, 40, 50,
			52, 55, 58, 61, 63,
			66, 69, 72, 75, 80,
			82, 84, 87, 90, 95,
			100, 110, 120, 130, 150,
			150,
		]
		# Quirk: the arrays have SKILL_POWER_NUM (50) entries and 42 initialisers; the rest
		# are zero.
		return CHEONMA_SKILL_POWERS[level] if level < CHEONMA_SKILL_POWERS.size() else 0
	const INTERNATIONAL_SKILL_POWERS := [
		0,
		5, 6, 8, 10, 12,
		14, 16, 18, 20, 22,
		24, 26, 28, 30, 32,
		34, 36, 38, 40, 50,
		52, 54, 56, 58, 60,
		63, 66, 69, 72, 82,
		85, 88, 91, 94, 98,
		102, 106, 110, 115, 125,
		125,
	]
	return INTERNATIONAL_SKILL_POWERS[level] if level < INTERNATIONAL_SKILL_POWERS.size() else 0


# Locale.cpp:184 LocaleService_GetSecurityKey
static func LocaleService_GetSecurityKey() -> String:
	return __SECURITY_KEY_STRING__


# Locale.cpp:190 LocaleService_SetCHEONMA
# Quirk: LocaleService_IsCHEONMA (Locale.cpp:195) ignores IS_CHEONMA and returns LocaleService_IsYMIR().
static func LocaleService_SetCHEONMA(isEnable: bool) -> void:
	IS_CHEONMA = isEnable


# Locale.cpp:261 LocaleService_GetLoca (ENABLE_MULTI_LANGUAGE_SYSTEM)
static func LocaleService_GetLoca() -> String:
	return LocaleService_GetLocaleName()


# Locale.cpp:262 LocaleService_SaveLoca (ENABLE_MULTI_LANGUAGE_SYSTEM)
# Writes to s_strLocaCfgPath ("user://loca.cfg" by default; macOS bundles are read-only).
static func LocaleService_SaveLoca(iCodePage: int, szLocale: String) -> bool:
	_loaded = true
	MULTI_LOCALE_CODE = iCodePage
	MULTI_LOCALE_NAME = szLocale
	MULTI_LOCALE_PATH = "locale/%s" % MULTI_LOCALE_NAME
	if s_strLocaCfgPath.is_empty():
		return false
	var dir_path := s_strLocaCfgPath.get_base_dir()
	if not dir_path.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path))
	var f := FileAccess.open(s_strLocaCfgPath, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string("%d %s" % [iCodePage, szLocale])
	f.close()
	return true


# Locale.cpp:282 LocaleService_ForceSetLocale
static func LocaleService_ForceSetLocale(name: String, localePath: String) -> void:
	_loaded = true
	MULTI_LOCALE_NAME = name
	MULTI_LOCALE_PATH = localePath
	if name.to_lower() == "ymir":
		__SECURITY_KEY_STRING__ = "testtesttesttest"
	if name.to_lower() == "we_korea":
		__SECURITY_KEY_STRING__ = "1234abcd5678efgh"


# Locale.cpp:434-439 LocaleService_Is*
static func LocaleService_IsJAPAN() -> bool:
	return LocaleService_GetName().to_lower() == LSS_JAPAN.to_lower() \
			or LocaleService_GetLocaleName().to_lower() == "japan"


static func LocaleService_IsENGLISH() -> bool:
	return LocaleService_GetName().to_lower() == LSS_ENGLISH.to_lower()


static func LocaleService_IsEUROPE() -> bool:
	return LocaleService_GetName().to_lower() == LSS_EUROPE.to_lower()


static func LocaleService_IsHONGKONG() -> bool:
	return LocaleService_GetName().to_lower() == LSS_HONGKONG.to_lower()


static func LocaleService_IsTAIWAN() -> bool:
	return LocaleService_GetName().to_lower() == LSS_TAIWAN.to_lower()


static func LocaleService_IsNEWCIBN() -> bool:
	return LocaleService_GetName().to_lower() == LSS_NEWCIBN.to_lower()
