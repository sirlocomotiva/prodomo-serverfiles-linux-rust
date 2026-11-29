## Port of the "cfg" module (source/UserInterface/PythonConfigModule.cpp).
class_name cfg
extends cfg_constants


# PythonConfigModule.cpp:7 cfgInit
static func Init(szFileName: String) -> void:
	CPythonConfig.Instance().Initialize(szFileName)


# PythonConfigModule.cpp:18 cfgSet
static func Set(bType: int, szKey: String, value: Variant) -> void:
	CPythonConfig.Instance().Write(bType, szKey, value)


# PythonConfigModule.cpp:47 cfgGet
static func Get(bType: int, szKey: String, szDefault: String = "") -> String:
	return CPythonConfig.Instance().GetString(bType, szKey, szDefault)


# PythonConfigModule.cpp:64 cfgRemove
static func Remove(bType: int) -> void:
	CPythonConfig.Instance().RemoveSection(bType)
