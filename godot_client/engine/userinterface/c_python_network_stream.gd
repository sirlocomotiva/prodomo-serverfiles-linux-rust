## Port of CPythonNetworkStream (source/UserInterface/PythonNetworkStream.cpp and .h): the leaf of
## the class, which every other file names. The class is split by .cpp file into an inheritance
## chain (each file's header says what it holds):
##
##   CNetworkStream
##   <- c_python_network_stream_base.gd (PythonNetworkStream.cpp, the intro phases, Event.cpp)
##   <- c_python_network_stream_phase_game_actor.gd (PythonNetworkStreamPhaseGameActor.cpp)
##   <- c_python_network_stream_phase_game_item.gd (PythonNetworkStreamPhaseGameItem.cpp)
##   <- c_python_network_stream_phase_game.gd (PythonNetworkStreamPhaseGame.cpp)
##   <- CPythonNetworkStream (this file: the singleton and the constructor)
class_name CPythonNetworkStream
extends "res://engine/userinterface/c_python_network_stream_phase_game.gd"

static var ms_singleton: CPythonNetworkStream = null


## CSingleton<CPythonNetworkStream>::Instance.
static func Instance() -> CPythonNetworkStream:
	if ms_singleton == null:
		CPythonNetworkStream.new()
	return ms_singleton


# PythonNetworkStream.cpp:903 CPythonNetworkStream::CPythonNetworkStream
func _init() -> void:
	super()
	ms_singleton = self
	for entry: Array in MAIN_PACKET_HEADER_MAP:
		s_packetHeaderMap[int(entry[0])] = [int(entry[1]), bool(entry[2])]
	m_rokNetActorMgr = _NewObject("CNetworkActorManager")
	m_kInsultChecker = _NewObject("CInsultChecker")

	m_akSimplePlayerInfo = []
	for i in Packet.PLAYER_PER_ACCOUNT4:
		m_akSimplePlayerInfo.append(_ZeroSimplePlayer())

	m_phaseProcessFunc = Callable()

	m_dwEmpireID = 0
	m_dwGuildID = 0

	m_dwMainActorVID = 0
	m_dwMainActorRace = 0
	m_dwMainActorEmpire = 0
	m_dwMainActorSkillGroup = 0
	m_poHandler = null
	m_dwLastGamePingTime = 0

	m_dwLoginKey = 0
	m_isWaitLoginKey = false
	m_isStartGame = false
	m_isEnableChatInsultFilter = false
	m_bComboSkillFlag = false
	m_strPhase = "OffLine"
	SetLoadingState(false)

	m_bChannelNumber = 0
	m_iMapIndex = 0

	__InitializeGamePhase()
	__InitializeMarkAuth()

	__DirectEnterMode_Initialize()
	__BettingGuildWar_Initialize()

	m_apoPhaseWnd = []
	m_apoPhaseWnd.resize(PHASE_WINDOW_NUM)
	m_poSerCommandParserWnd = null
	m_bWorldBossRequestInfo = false
	SetOffLinePhase()
