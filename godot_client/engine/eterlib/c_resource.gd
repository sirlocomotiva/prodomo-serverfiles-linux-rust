# EterLib/Resource.cpp: CResource, a file the resource manager loads once and shares.
# CReferenceObject (EterLib/ReferenceObject.cpp) is folded in: the first reference loads the file
# (OnConstruct), as the original does.
class_name CResource
extends RefCounted

# Resource.h:9 EState
const STATE_EMPTY := 0
const STATE_ERROR := 1
const STATE_EXIST := 2
const STATE_LOAD := 3
const STATE_FREE := 4

static var ms_bDeleteImmediately := false

var m_stFileName: String = ""
var m_dwLoadCostMiliiSecond: int = 0
var me_state: int = STATE_EMPTY
var m_refCount: int = 0


# Resource.cpp:11 CResource::CResource
func _init(c_szFileName: String = "") -> void:
	SetFileName(c_szFileName)


# Resource.cpp:20 CResource::SetDeleteImmediately
static func SetDeleteImmediately(isSet: bool = false) -> void:
	ms_bDeleteImmediately = isSet


# ReferenceObject.cpp:12 CReferenceObject::AddReference
func AddReference() -> void:
	if m_refCount == 0:
		OnConstruct()
	m_refCount += 1


# ReferenceObject.cpp:19 CReferenceObject::GetReferenceCount
func GetReferenceCount() -> int:
	return m_refCount


# ReferenceObject.cpp:24 CReferenceObject::AddReferenceOnly
func AddReferenceOnly() -> void:
	m_refCount += 1


# ReferenceObject.cpp:29 CReferenceObject::Release
func Release() -> void:
	if m_refCount > 1:
		m_refCount -= 1
		return
	m_refCount = 0
	OnSelfDestruct()


# Resource.cpp:25 CResource::OnConstruct
func OnConstruct() -> void:
	Load()


# Resource.cpp:30 CResource::OnSelfDestruct. The resource manager's deferred delete
# (ReserveDeletingResource) only frees memory; the port keeps the loaded resource in the cache.
func OnSelfDestruct() -> void:
	if ms_bDeleteImmediately:
		Clear()


# Resource.cpp:38 CResource::Load. CEterPackManager::Get is the VFS.
func Load() -> void:
	if me_state != STATE_EMPTY:
		return
	var c_szFileName := GetFileName()
	var dwStart := Time.get_ticks_msec()
	if CResourceManager.Instance().IsFileExist(c_szFileName):
		var fileData: PackedByteArray = CResourceManager._ReadFile(c_szFileName)
		m_dwLoadCostMiliiSecond = Time.get_ticks_msec() - dwStart
		if OnLoad(fileData.size(), fileData):
			me_state = STATE_EXIST
		else:
			print("CResource::Load Error %s" % c_szFileName)
			me_state = STATE_ERROR
			return
	else:
		if OnLoad(0, null):
			me_state = STATE_EXIST
		else:
			print("CResource::Load file not exist %s" % c_szFileName)
			me_state = STATE_ERROR


# Resource.cpp:76 CResource::Reload
func Reload() -> void:
	Clear()
	print("CResource::Reload %s" % GetFileName())
	if CResourceManager.Instance().IsFileExist(GetFileName()):
		var fileData: PackedByteArray = CResourceManager._ReadFile(GetFileName())
		if OnLoad(fileData.size(), fileData):
			me_state = STATE_EXIST
		else:
			me_state = STATE_ERROR
	else:
		if OnLoad(0, null):
			me_state = STATE_EXIST
		else:
			me_state = STATE_ERROR


# Resource.cpp:107 CResource::StringToType (GetCRC32 of the name; only distinctness matters)
static func StringToType(c_szType: String) -> int:
	return c_szType.hash()


# Resource.cpp:112 CResource::ConvertPathName: '/' to '\\', lower case.
static func ConvertPathName(c_szPathName: String) -> String:
	return c_szPathName.replace("/", "\\").to_lower()


# Resource.cpp:128 CResource::SetFileName
func SetFileName(c_szFileName: String) -> void:
	m_stFileName = c_szFileName


func GetFileName() -> String:
	return m_stFileName


func GetFileNameString() -> String:
	return m_stFileName


func GetLoadCostMilliSecond() -> int:
	return m_dwLoadCostMiliiSecond


# Resource.cpp:135 CResource::Clear
func Clear() -> void:
	OnClear()
	me_state = STATE_EMPTY


# Resource.cpp:141 CResource::IsType
func IsType(type: int) -> bool:
	return OnIsType(type)


# Resource.cpp:146 CResource::Type
static func Type() -> int:
	return StringToType("CResource")


# Resource.cpp:152 CResource::OnIsType
func OnIsType(type: int) -> bool:
	return CResource.Type() == type


# Resource.cpp:160 CResource::IsData
func IsData() -> bool:
	return me_state != STATE_EMPTY


# Resource.cpp:165 CResource::IsEmpty
func IsEmpty() -> bool:
	return OnIsEmpty()


# Resource.cpp:170 CResource::CreateDeviceObjects
func CreateDeviceObjects() -> bool:
	return true


# Resource.cpp:175 CResource::DestroyDeviceObjects
func DestroyDeviceObjects() -> void:
	pass


# The pure virtuals (Resource.h:47-54).
func OnLoad(_iSize: int, _c_pvBuf: Variant) -> bool:
	return false


func OnClear() -> void:
	pass


func OnIsEmpty() -> bool:
	return true
