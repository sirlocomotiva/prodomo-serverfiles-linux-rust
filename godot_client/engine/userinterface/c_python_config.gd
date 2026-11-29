## Port of CPythonConfig (client/source/UserInterface/PythonConfig.h/.cpp).
class_name CPythonConfig
extends RefCounted

enum EClassTypes {
	CLASS_GENERAL = 0,
	CLASS_CHAT = 1,
	CLASS_OPTION = 2,
}

static var _instance: CPythonConfig = null

var _config: ConfigFile = null
var m_stFileName: String = ""
var _resolvedPath: String = ""


static func Instance() -> CPythonConfig:
	if _instance == null:
		_instance = CPythonConfig.new()
	return _instance


# PythonConfig.cpp:7 CPythonConfig::CPythonConfig
func _init() -> void:
	_config = null
	m_stFileName = ""
	_resolvedPath = ""


func _resolve_path(file_name: String) -> String:
	if file_name.begins_with("user://") or file_name.begins_with("res://") or file_name.begins_with("/"):
		return file_name
	return "user://" + file_name.replace("\\", "/")


# PythonConfig.cpp:20 CPythonConfig::Initialize
func Initialize(szFileName: String) -> void:
	if _config != null and m_stFileName == szFileName:
		return
	m_stFileName = szFileName
	_resolvedPath = _resolve_path(szFileName)
	_config = ConfigFile.new()
	if FileAccess.file_exists(_resolvedPath):
		_config.load(_resolvedPath)


func GetFilePath() -> String:
	return _resolvedPath


func Save() -> int:
	if _config == null or _resolvedPath.is_empty():
		return ERR_UNCONFIGURED
	var dir_path: String = _resolvedPath.get_base_dir()
	if not dir_path.is_empty() and dir_path != "user://" and dir_path != "res://":
		DirAccess.make_dir_recursive_absolute(dir_path)
	return _config.save(_resolvedPath)


# PythonConfig.cpp:34 CPythonConfig::GetClassNameByType
func GetClassNameByType(eType: int) -> String:
	match eType:
		EClassTypes.CLASS_GENERAL:
			return "GENERAL"
		EClassTypes.CLASS_CHAT:
			return "CHAT"
		EClassTypes.CLASS_OPTION:
			return "OPTION"
	push_error("CPythonConfig::GetClassNameByType: unkown class type %d" % eType)
	return "UNKOWN"


# PythonConfig.cpp:55-94 CPythonConfig::Write
func Write(eType: int, stKey: String, value: Variant) -> void:
	if _config == null:
		push_error("CPythonConfig::Write: not initialized when trying to write key %s" % stKey)
		return
	var section: String = GetClassNameByType(eType)
	if value is bool:
		_config.set_value(section, stKey, "1" if value else "0")
	else:
		_config.set_value(section, stKey, str(value))
	Save()


# PythonConfig.cpp:96 CPythonConfig::GetString
func GetString(eType: int, stKey: String, stDefaultValue: String = "") -> String:
	if _config == null:
		push_error("CPythonConfig::GetString: not initialized when trying to read key %s" % stKey)
		return stDefaultValue
	var section: String = GetClassNameByType(eType)
	if not _config.has_section_key(section, stKey):
		return stDefaultValue
	return str(_config.get_value(section, stKey, stDefaultValue))


# PythonConfig.cpp:106 CPythonConfig::GetInteger
func GetInteger(eType: int, stKey: String, iDefaultValue: int = 0) -> int:
	if _config == null:
		push_error("CPythonConfig::GetInteger: not initialized when trying to read key %s" % stKey)
		return iDefaultValue
	var s: String = GetString(eType, stKey, "")
	if s.is_empty() or not s.is_valid_int():
		return iDefaultValue
	return s.to_int()


# PythonConfig.cpp:116 CPythonConfig::GetBool
func GetBool(eType: int, stKey: String, bDefaultValue: bool = false) -> bool:
	if _config == null:
		push_error("CPythonConfig::GetBool: not initialized when trying to read key %s" % stKey)
		return bDefaultValue
	var s: String = GetString(eType, stKey, "").strip_edges().to_lower()
	if s.is_empty():
		return bDefaultValue
	if s == "1" or s == "true" or s == "yes" or s == "y":
		return true
	if s == "0" or s == "false" or s == "no" or s == "n":
		return false
	return bDefaultValue


# PythonConfig.cpp:127 CPythonConfig::RemoveSection
func RemoveSection(eType: int) -> void:
	if _config == null:
		push_error("CPythonConfig::RemoveSection: not initialized when trying to remove type %d" % eType)
		return
	var section: String = GetClassNameByType(eType)
	if _config.has_section(section):
		_config.erase_section(section)
		Save()
