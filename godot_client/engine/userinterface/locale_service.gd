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
static var _loaded := false


# Locale.cpp:33 LocaleService_LoadConfig. `loca.cfg` wins over `fileName` when it exists; its
# first line is "<code page> <name>" (the other file's is "<id> <code page> <name>"). Read
# through the VFS autoload, which maps the client's loose files to the converted assets.
static func LocaleService_LoadConfig(fileName: String) -> void:
	_loaded = true
	var bMultiLocale := false
	var szMultiLocale := "loca.cfg"
	var vfs := _vfs()
	if vfs == null:
		push_error("LocaleService_LoadConfig: the VFS autoload is not running")
		return
	if vfs.call("file_exists", szMultiLocale):
		bMultiLocale = true
		fileName = szMultiLocale
	if not vfs.call("file_exists", fileName):
		return
	var text: String = vfs.call("read_text", fileName)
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
	return tree.root.get_node_or_null("VFS")
