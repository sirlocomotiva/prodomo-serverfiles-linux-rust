# EterLib/ResourceManager.cpp: CResourceManager, the cache of loaded resources keyed by the
# lower-cased, backslashed file name (the original keys by its CRC32). CEterPackManager is the VFS
# autoload. The registration of the file types is CPythonResource's constructor
# (ScriptLib/Resource.cpp:90); the graphics types are registered on first use here, and another
# port registers its own (gr2, mde, mdatr) with RegisterResourceNewFunctionPointer.
class_name CResourceManager
extends RefCounted

static var _instance: CResourceManager = null

var m_pResMap: Dictionary = {}
var m_pResNewFuncMap: Dictionary = {}
var m_pResNewFuncByTypeMap: Dictionary = {}


static func Instance() -> CResourceManager:
	if _instance == null:
		_instance = CResourceManager.new()
		# ScriptLib/Resource.cpp:90 CPythonResource::CPythonResource
		_instance.RegisterResourceNewFunctionPointer("sub", func(n: String) -> CResource: return CGraphicSubImage.new(n))
		_instance.RegisterResourceNewFunctionPointer("dds", func(n: String) -> CResource: return CGraphicImage.new(n))
		_instance.RegisterResourceNewFunctionPointer("jpg", func(n: String) -> CResource: return CGraphicImage.new(n))
		_instance.RegisterResourceNewFunctionPointer("tga", func(n: String) -> CResource: return CGraphicImage.new(n))
		_instance.RegisterResourceNewFunctionPointer("png", func(n: String) -> CResource: return CGraphicImage.new(n))
		_instance.RegisterResourceNewFunctionPointer("bmp", func(n: String) -> CResource: return CGraphicImage.new(n))
		_instance.RegisterResourceNewFunctionPointer("fnt", func(n: String) -> CResource: return CGraphicText.new(n))
	return _instance


static func _Vfs() -> Node:
	var loop := Engine.get_main_loop()
	if loop is SceneTree:
		return (loop as SceneTree).root.get_node_or_null("VFS")
	return null


## CEterPackManager::Get: the file's bytes (empty when missing).
static func _ReadFile(c_szFileName: String) -> PackedByteArray:
	var vfs := _Vfs()
	if vfs == null:
		return PackedByteArray()
	return vfs.read_bytes(c_szFileName)


# ResourceManager.cpp:188 CResourceManager::RegisterResourceNewFunctionPointer
func RegisterResourceNewFunctionPointer(c_szFileExt: String, pNewFunc: Callable) -> void:
	m_pResNewFuncMap[c_szFileExt] = pNewFunc


# ResourceManager.cpp:193 CResourceManager::RegisterResourceNewFunctionByTypePointer
func RegisterResourceNewFunctionByTypePointer(iType: int, pNewFunc: Callable) -> void:
	m_pResNewFuncByTypeMap[iType] = pNewFunc


# ResourceManager.cpp:199 CResourceManager::InsertResourcePointer
func InsertResourcePointer(dwFileCRC: String, pResource: CResource) -> CResource:
	if m_pResMap.has(dwFileCRC):
		push_error("CResource::InsertResourcePointer: %s is already registered" % pResource.GetFileName())
		return m_pResMap[dwFileCRC]
	m_pResMap[dwFileCRC] = pResource
	return pResource


# ResourceManager.cpp:354 CResourceManager::__GetFileCRC: the lower-cased name with '/' turned
# into '\\', which is both the key and the name the resource is created with.
static func __GetFileCRC(c_szFileName: String) -> String:
	return c_szFileName.replace("/", "\\").to_lower()


# ResourceManager.cpp:233 CResourceManager::GetTypeResourcePointer
func GetTypeResourcePointer(c_szFileName: String, iType: int = -1) -> CResource:
	if c_szFileName.is_empty():
		return null
	var c_pszFile := __GetFileCRC(c_szFileName)
	var pResource: CResource = FindResourcePointer(c_pszFile)
	if pResource:
		return pResource
	var newFunc: Callable = Callable()
	if iType != -1:
		newFunc = m_pResNewFuncByTypeMap.get(iType, Callable())
	else:
		var dot := c_pszFile.rfind(".")
		if dot >= 0:
			newFunc = m_pResNewFuncMap.get(c_pszFile.substr(dot + 1, 8), Callable())
	if not newFunc.is_valid():
		push_error("ResourceManager::GetResourcePointer: NOT SUPPORT FILE %s" % c_pszFile)
		return null
	return InsertResourcePointer(c_pszFile, newFunc.call(c_pszFile))


# ResourceManager.cpp:283 CResourceManager::GetResourcePointer. The missing-file trace is the
# _DEBUG branch and is not ported.
func GetResourcePointer(c_szFileName: String) -> CResource:
	if c_szFileName.is_empty():
		push_error("CResourceManager::GetResourcePointer: filename error!")
		return null
	var c_pszFile := __GetFileCRC(c_szFileName)
	var pResource: CResource = FindResourcePointer(c_pszFile)
	if pResource:
		return pResource
	var newFunc: Callable = Callable()
	var dot := c_pszFile.rfind(".")
	if dot >= 0:
		newFunc = m_pResNewFuncMap.get(c_pszFile.substr(dot + 1, 8), Callable())
	if not newFunc.is_valid():
		push_error("ResourceManager::GetResourcePointer: NOT SUPPORT FILE %s" % c_pszFile)
		return null
	return InsertResourcePointer(c_pszFile, newFunc.call(c_pszFile))


# ResourceManager.cpp:334 CResourceManager::FindResourcePointer
func FindResourcePointer(dwFileCRC: String) -> CResource:
	return m_pResMap.get(dwFileCRC, null)


# ResourceManager.cpp:344 CResourceManager::isResourcePointerData
func isResourcePointerData(dwFileCRC: String) -> bool:
	if not m_pResMap.has(dwFileCRC):
		return false
	return (m_pResMap[dwFileCRC] as CResource).IsData()


# ResourceManager.cpp:484 CResourceManager::IsFileExist
func IsFileExist(c_szFileName: String) -> bool:
	var vfs := _Vfs()
	if vfs == null:
		return false
	return vfs.file_exists(c_szFileName)


# ResourceManager.cpp:182 CResourceManager::Destroy
func Destroy() -> void:
	for pResource: CResource in m_pResMap.values():
		pResource.Clear()
	m_pResMap.clear()
