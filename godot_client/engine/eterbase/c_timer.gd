class_name CTimer
extends RefCounted
## EterBase/Timer.cpp: the client's frame clock (`CTimer`, a CSingleton) and the `ELTimer_*`
## free functions of the same file. `timeGetTime()` is `Time.get_ticks_msec()`; a DWORD
## difference wraps at 32 bits, as in the original.

static var _instance: CTimer = null

# Timer.cpp:4-8, the file's statics.
static var gs_dwBaseTime: int = 0
static var gs_dwServerTime: int = 0
static var gs_dwClientTime: int = 0
static var gs_dwFrameTime: int = 0

var m_bUseRealTime: bool = true
var m_dwBaseTime: int = 0
var m_dwCurrentTime: int = 0
var m_fCurrentTime: float = 0.0
var m_dwElapsedTime: int = 0
var m_index: int = 0


## `CTimer::instance()` (Singleton.h), created on first use.
static func Instance() -> CTimer:
	if _instance == null:
		_instance = CTimer.new()
	return _instance


# Timer.cpp:12 ELTimer_Init
static func ELTimer_Init() -> bool:
	gs_dwBaseTime = Time.get_ticks_msec() & 0xFFFFFFFF
	return true


# Timer.cpp:28 ELTimer_GetMSec
static func ELTimer_GetMSec() -> int:
	return ((Time.get_ticks_msec() & 0xFFFFFFFF) - gs_dwBaseTime) & 0xFFFFFFFF


# Timer.cpp:36 ELTimer_SetServerMSec
static func ELTimer_SetServerMSec(dwServerTime: int) -> void:
	if 0 != dwServerTime:
		gs_dwServerTime = dwServerTime & 0xFFFFFFFF
		gs_dwClientTime = Instance().GetCurrentMillisecond()


# Timer.cpp:47 ELTimer_GetServerMSec
static func ELTimer_GetServerMSec() -> int:
	return (Instance().GetCurrentMillisecond() - gs_dwClientTime + gs_dwServerTime) & 0xFFFFFFFF


# Timer.cpp:53 ELTimer_GetFrameMSec
static func ELTimer_GetFrameMSec() -> int:
	return gs_dwFrameTime


# Timer.cpp:58 ELTimer_GetServerFrameMSec
static func ELTimer_GetServerFrameMSec() -> int:
	return (ELTimer_GetFrameMSec() - gs_dwClientTime + gs_dwServerTime) & 0xFFFFFFFF


# Timer.cpp:63 ELTimer_SetFrameMSec
static func ELTimer_SetFrameMSec() -> void:
	gs_dwFrameTime = ELTimer_GetMSec()


# Timer.cpp:68 CTimer::CTimer
func _init() -> void:
	ELTimer_Init()
	m_dwCurrentTime = 0
	m_bUseRealTime = true
	m_index = 0
	m_dwElapsedTime = 0
	m_fCurrentTime = 0.0


# Timer.cpp:89 CTimer::SetBaseTime
func SetBaseTime() -> void:
	m_dwCurrentTime = 0


# Timer.cpp:94 CTimer::Advance
func Advance() -> void:
	if not m_bUseRealTime:
		m_index += 1
		if m_index == 1:
			m_index = -1
		m_dwCurrentTime = (m_dwCurrentTime + 16 + (m_index & 1)) & 0xFFFFFFFF
		m_fCurrentTime = m_dwCurrentTime / 1000.0
	else:
		var currentTime: int = ELTimer_GetMSec()
		if m_dwCurrentTime == 0:
			m_dwCurrentTime = currentTime
		m_dwElapsedTime = (currentTime - m_dwCurrentTime) & 0xFFFFFFFF
		m_dwCurrentTime = currentTime


# Timer.cpp:118 CTimer::Adjust
func Adjust(iTimeGap: int) -> void:
	m_dwCurrentTime = (m_dwCurrentTime + iTimeGap) & 0xFFFFFFFF


# Timer.cpp:123 CTimer::GetCurrentSecond
func GetCurrentSecond() -> float:
	if m_bUseRealTime:
		return ELTimer_GetMSec() / 1000.0
	return m_fCurrentTime


# Timer.cpp:131 CTimer::GetCurrentMillisecond
func GetCurrentMillisecond() -> int:
	if m_bUseRealTime:
		return ELTimer_GetMSec()
	return m_dwCurrentTime


# Timer.cpp:139 CTimer::GetElapsedSecond
func GetElapsedSecond() -> float:
	return GetElapsedMilliecond() / 1000.0


# Timer.cpp:144 CTimer::GetElapsedMilliecond
func GetElapsedMilliecond() -> int:
	if not m_bUseRealTime:
		return 16 + (m_index & 1)
	return m_dwElapsedTime


# Timer.cpp:152 CTimer::UseCustomTime
func UseCustomTime() -> void:
	m_bUseRealTime = false
