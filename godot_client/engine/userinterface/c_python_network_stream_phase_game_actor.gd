## Port of PythonNetworkStreamPhaseGameActor.cpp: part of CPythonNetworkStream (see c_python_network_stream.gd).
extends "res://engine/userinterface/c_python_network_stream_base.gd"

# GameLib/ActorInstance.h:79 EType (TYPE_ENEMY=0, TYPE_NPC=1, ..., TYPE_PC=6).
const _ACTOR_TYPE_NPC := 1
const _ACTOR_TYPE_PC := 6

# GameType.h:74, :298 INVENTORY=1, c_Equipment_Start=180, c_Equipment_Weapon=184.
const _WINDOW_INVENTORY := 1
const _EQUIPMENT_WEAPON := 184

# GameLib/ItemData.h EItemType / ECostumeSubTypes.
const _ITEM_TYPE_WEAPON := 1
const _ITEM_TYPE_COSTUME := 28
const _COSTUME_WEAPON := 4

# PythonNetworkStreamPhaseGameActor.cpp:95 static SNetworkActorData s_kNetActorData.
static var s_kNetActorData := {}


# PythonNetworkStreamPhaseGameActor.cpp:15 CPythonNetworkStream::__GlobalPositionToLocalPosition
func __GlobalPositionToLocalPosition(rPos: Array) -> void:
	_CallInstance("CPythonBackground", "GlobalPositionToLocalPosition", [rPos])


# PythonNetworkStreamPhaseGameActor.cpp:21 CPythonNetworkStream::__LocalPositionToGlobalPosition
func __LocalPositionToGlobalPosition(rPos: Array) -> void:
	_CallInstance("CPythonBackground", "LocalPositionToGlobalPosition", [rPos])


# PythonNetworkStreamPhaseGameActor.cpp:27 CPythonNetworkStream::__CanActMainInstance
func __CanActMainInstance() -> bool:
	var pkInstMain: Variant = _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null)
	if pkInstMain == null:
		return false
	return bool(_CallMember(pkInstMain, "CInstanceBase", "CanAct", [], false))


# PythonNetworkStreamPhaseGameActor.cpp:37 CPythonNetworkStream::__ClearNetworkActorManager
func __ClearNetworkActorManager() -> void:
	_CallMember(m_rokNetActorMgr, "CNetworkActorManager", "Destroy")


# PythonNetworkStreamPhaseGameActor.cpp:42 __SetWeaponPower (ENABLE_CHANGELOOK_SYSTEM,
# ENABLE_WEAPON_COSTUME_SYSTEM).
static func __SetWeaponPower(_dwWeaponID: int) -> void:
	var minPower := 0
	var maxPower := 0
	var minMagicPower := 0
	var maxMagicPower := 0
	var addPower := 0

	var weaponVnum := int(_CallInstance("CPythonPlayer", "GetItemIndex",
		[{"window_type": _WINDOW_INVENTORY, "cell": _EQUIPMENT_WEAPON}], 0))
	var pkWeapon: Variant = _CallInstance("CItemManager", "GetItemDataPointer", [weaponVnum], null)
	if pkWeapon != null and pkWeapon is Object:
		var wType := int(_CallMember(pkWeapon, "CItemData", "GetType", [], 0))
		if wType == _ITEM_TYPE_WEAPON:
			minPower = int(_CallMember(pkWeapon, "CItemData", "GetValue", [3], 0))
			maxPower = int(_CallMember(pkWeapon, "CItemData", "GetValue", [4], 0))
			minMagicPower = int(_CallMember(pkWeapon, "CItemData", "GetValue", [1], 0))
			maxMagicPower = int(_CallMember(pkWeapon, "CItemData", "GetValue", [2], 0))
			addPower = int(_CallMember(pkWeapon, "CItemData", "GetValue", [5], 0))
		elif wType == _ITEM_TYPE_COSTUME and int(_CallMember(pkWeapon, "CItemData", "GetSubType", [], 0)) == _COSTUME_WEAPON:
			var realVnum := int(_CallInstance("CPythonPlayer", "GetItemIndex",
				[{"window_type": _WINDOW_INVENTORY, "cell": _EQUIPMENT_WEAPON}], 0))
			var pkReal: Variant = _CallInstance("CItemManager", "GetItemDataPointer", [realVnum], null)
			if pkReal != null and pkReal is Object:
				minPower = int(_CallMember(pkReal, "CItemData", "GetValue", [3], 0))
				maxPower = int(_CallMember(pkReal, "CItemData", "GetValue", [4], 0))
				minMagicPower = int(_CallMember(pkReal, "CItemData", "GetValue", [1], 0))
				maxMagicPower = int(_CallMember(pkReal, "CItemData", "GetValue", [2], 0))
				addPower = int(_CallMember(pkReal, "CItemData", "GetValue", [5], 0))
	_CallInstance("CPythonPlayer", "SetWeaponPower", [minPower, maxPower, minMagicPower, maxMagicPower, addPower])


# PythonNetworkStreamPhaseGameActor.cpp:82 IsInvisibleRace
static func IsInvisibleRace(raceNum: int) -> bool:
	return raceNum == 20025 or raceNum == 20038 or raceNum == 20039


# PythonNetworkStreamPhaseGameActor.cpp:98 CPythonNetworkStream::RecvCharacterAppendPacket
func RecvCharacterAppendPacket() -> bool:
	var chrAddPacket := RecvPacket("TPacketGCCharacterAdd")
	if chrAddPacket.is_empty():
		return false

	var pos := [int(chrAddPacket["x"]), int(chrAddPacket["y"])]
	__GlobalPositionToLocalPosition(pos)

	var affectFlags: Array = chrAddPacket["dwAffectFlag"]
	var kNetActorData := {
		"m_bType": int(chrAddPacket["bType"]),
		"m_dwMovSpd": int(chrAddPacket["bMovingSpeed"]),
		"m_dwAtkSpd": int(chrAddPacket["bAttackSpeed"]),
		"m_dwRace": int(chrAddPacket["wRaceNum"]),
		"m_dwStateFlags": int(chrAddPacket["bStateFlag"]),
		"m_dwVID": int(chrAddPacket["dwVID"]),
		"m_fRot": float(chrAddPacket["angle"]),
		"m_stName": "",
		"m_kAffectFlags": [int(affectFlags[0]), int(affectFlags[1])],
		"m_lCurX": int(pos[0]),
		"m_lCurY": int(pos[1]),
		"m_sAlignment": 0,
		"m_byPKMode": 0,
		"m_bLanguage": 0,
		"m_dwGuildID": 0,
		"m_dwEmpireID": 0,
		"m_dwArmor": 0,
		"m_dwWeapon": 0,
		"m_dwHair": 0,
		"m_bRefineElementType": 0,
		"m_dwSash": 0,
		"m_dwAura": 0,
		"m_dwMountVnum": 0,
		"m_dwNewIsGuildName": 0,
		"m_dwLevel": 0,
		"m_dwConquerorLevel": 0,
		"m_byPremium": 0,
		"m_iPremiumTime": 0,
	}

	if int(kNetActorData["m_bType"]) != _ACTOR_TYPE_PC and int(kNetActorData["m_bType"]) != _ACTOR_TYPE_NPC:
		var outName: Array = [""]
		if bool(_CallInstance("CPythonNonPlayer", "GetName", [kNetActorData["m_dwRace"], outName], false)):
			kNetActorData["m_stName"] = String(outName[0])
		__RecvCharacterAppendPacket(kNetActorData)
	else:
		s_kNetActorData = kNetActorData

	return true


# PythonNetworkStreamPhaseGameActor.cpp:175 CPythonNetworkStream::RecvCharacterAdditionalInfo
func RecvCharacterAdditionalInfo() -> bool:
	var chrInfoPacket := RecvPacket("TPacketGCCharacterAdditionalInfo")
	if chrInfoPacket.is_empty():
		return false

	var kNetActorData: Dictionary = s_kNetActorData.duplicate(true)
	var dwRace := int(kNetActorData.get("m_dwRace", 0))
	if IsInvisibleRace(dwRace):
		return true

	if int(kNetActorData.get("m_dwVID", -1)) == int(chrInfoPacket["dwVID"]):
		var pktName := Packet.CString(chrInfoPacket["name"])
		if (20101 <= dwRace and dwRace <= 20232) or (34001 <= dwRace and dwRace <= 40305) \
				or dwRace == 30000 or dwRace == 10 or dwRace == 11:
			kNetActorData["m_stName"] = pktName
		else:
			var outName: Array = [""]
			if int(kNetActorData.get("m_bType", 0)) == _ACTOR_TYPE_NPC \
					and bool(_CallInstance("CPythonNonPlayer", "GetName", [dwRace, outName], false)):
				kNetActorData["m_stName"] = String(outName[0])
			else:
				kNetActorData["m_stName"] = pktName

		var awPart: Array = chrInfoPacket["awPart"]
		kNetActorData["m_dwGuildID"] = int(chrInfoPacket["dwGuildID"])
		kNetActorData["m_dwLevel"] = int(chrInfoPacket["dwLevel"])
		kNetActorData["m_dwConquerorLevel"] = int(chrInfoPacket["dwConquerorLevel"])
		kNetActorData["m_sAlignment"] = int(chrInfoPacket["sAlignment"])
		kNetActorData["m_byPKMode"] = int(chrInfoPacket["bPKMode"])
		kNetActorData["m_dwEmpireID"] = int(chrInfoPacket["bEmpire"])
		kNetActorData["m_dwArmor"] = int(awPart[CHR_EQUIPPART_ARMOR])
		kNetActorData["m_dwWeapon"] = int(awPart[CHR_EQUIPPART_WEAPON])
		kNetActorData["m_dwHair"] = int(awPart[CHR_EQUIPPART_HAIR])
		kNetActorData["m_bRefineElementType"] = int(chrInfoPacket["bRefineElementType"])
		kNetActorData["m_dwSash"] = int(awPart[CHR_EQUIPPART_SASH])
		kNetActorData["m_dwAura"] = int(awPart[CHR_EQUIPPART_AURA])
		kNetActorData["m_dwMountVnum"] = int(chrInfoPacket["dwMountVnum"])
		kNetActorData["m_dwNewIsGuildName"] = int(chrInfoPacket["dwNewIsGuildName"])
		kNetActorData["m_byPremium"] = int(chrInfoPacket["byPremium"])
		kNetActorData["m_iPremiumTime"] = int(chrInfoPacket["iPremiumTime"])
		kNetActorData["m_bLanguage"] = int(chrInfoPacket["bLanguage"])
		__RecvCharacterAppendPacket(kNetActorData)
	else:
		push_error("TPacketGCCharacterAdditionalInfo name=%s vid=%d race=%d Error" % [
			Packet.CString(chrInfoPacket["name"]), int(chrInfoPacket["dwVID"]), dwRace])
	return true


# PythonNetworkStreamPhaseGameActor.cpp:240 CPythonNetworkStream::RecvCharacterAppendPacketNew
func RecvCharacterAppendPacketNew() -> bool:
	push_error("TPacketGCCharacterAdd2 is packet that doesn't write.")
	var chrAddPacket := RecvPacket("TPacketGCCharacterAdd2")
	if chrAddPacket.is_empty():
		return false
	if IsInvisibleRace(int(chrAddPacket["wRaceNum"])):
		return true

	var pos := [int(chrAddPacket["x"]), int(chrAddPacket["y"])]
	__GlobalPositionToLocalPosition(pos)

	var awPart: Array = chrAddPacket["awPart"]
	var affectFlags: Array = chrAddPacket["dwAffectFlag"]
	var kNetActorData := {
		"m_dwLevel": 0,
		"m_bType": int(chrAddPacket["bType"]),
		"m_dwGuildID": int(chrAddPacket["dwGuild"]),
		"m_dwEmpireID": int(chrAddPacket["bEmpire"]),
		"m_dwMovSpd": int(chrAddPacket["bMovingSpeed"]),
		"m_dwAtkSpd": int(chrAddPacket["bAttackSpeed"]),
		"m_dwRace": int(chrAddPacket["wRaceNum"]),
		"m_dwArmor": int(awPart[CHR_EQUIPPART_ARMOR]),
		"m_dwWeapon": int(awPart[CHR_EQUIPPART_WEAPON]),
		"m_dwHair": int(awPart[CHR_EQUIPPART_HAIR]),
		"m_dwSash": int(awPart[CHR_EQUIPPART_SASH]),
		"m_dwStateFlags": int(chrAddPacket["bStateFlag"]),
		"m_dwVID": int(chrAddPacket["dwVID"]),
		"m_dwMountVnum": int(chrAddPacket["dwMountVnum"]),
		"m_dwNewIsGuildName": int(chrAddPacket["dwNewIsGuildName"]),
		"m_fRot": float(chrAddPacket["angle"]),
		"m_kAffectFlags": [int(affectFlags[0]), int(affectFlags[1])],
		"m_lCurX": int(pos[0]),
		"m_lCurY": int(pos[1]),
		"m_sAlignment": int(chrAddPacket["sAlignment"]),
		"m_byPKMode": int(chrAddPacket["bPKMode"]),
		"m_stName": Packet.CString(chrAddPacket["name"]),
	}
	__RecvCharacterAppendPacket(kNetActorData)
	return true


# PythonNetworkStreamPhaseGameActor.cpp:283 CPythonNetworkStream::RecvCharacterUpdatePacket
func RecvCharacterUpdatePacket() -> bool:
	var chrUpdatePacket := RecvPacket("TPacketGCCharacterUpdate")
	if chrUpdatePacket.is_empty():
		return false

	var awPart: Array = chrUpdatePacket["awPart"]
	var affectFlags: Array = chrUpdatePacket["dwAffectFlag"]
	var kNetUpdateActorData := {
		"m_dwGuildID": int(chrUpdatePacket["dwGuildID"]),
		"m_dwMovSpd": int(chrUpdatePacket["bMovingSpeed"]),
		"m_dwAtkSpd": int(chrUpdatePacket["bAttackSpeed"]),
		"m_dwArmor": int(awPart[CHR_EQUIPPART_ARMOR]),
		"m_dwWeapon": int(awPart[CHR_EQUIPPART_WEAPON]),
		"m_dwHair": int(awPart[CHR_EQUIPPART_HAIR]),
		"m_bRefineElementType": int(chrUpdatePacket["bRefineElementType"]),
		"m_dwSash": int(awPart[CHR_EQUIPPART_SASH]),
		"m_dwAura": int(awPart[CHR_EQUIPPART_AURA]),
		"m_dwVID": int(chrUpdatePacket["dwVID"]),
		"m_kAffectFlags": [int(affectFlags[0]), int(affectFlags[1])],
		"m_sAlignment": int(chrUpdatePacket["sAlignment"]),
		"m_dwLevel": int(chrUpdatePacket["dwLevel"]),
		"m_dwConquerorLevel": int(chrUpdatePacket["dwConquerorLevel"]),
		"m_byPKMode": int(chrUpdatePacket["bPKMode"]),
		"m_dwStateFlags": int(chrUpdatePacket["bStateFlag"]),
		"m_dwMountVnum": int(chrUpdatePacket["dwMountVnum"]),
		"m_dwNewIsGuildName": int(chrUpdatePacket["dwNewIsGuildName"]),
		"m_byPremium": int(chrUpdatePacket["byPremium"]),
		"m_iPremiumTime": int(chrUpdatePacket["iPremiumTime"]),
		"m_bLanguage": int(chrUpdatePacket["bLanguage"]),
	}
	__RecvCharacterUpdatePacket(kNetUpdateActorData)
	return true


# PythonNetworkStreamPhaseGameActor.cpp:337 CPythonNetworkStream::RecvCharacterUpdatePacketNew
func RecvCharacterUpdatePacketNew() -> bool:
	var chrUpdatePacket := RecvPacket("TPacketGCCharacterUpdate2")
	if chrUpdatePacket.is_empty():
		return false

	var awPart: Array = chrUpdatePacket["awPart"]
	var affectFlags: Array = chrUpdatePacket["dwAffectFlag"]
	var kNetUpdateActorData := {
		"m_dwGuildID": int(chrUpdatePacket["dwGuildID"]),
		"m_dwMovSpd": int(chrUpdatePacket["bMovingSpeed"]),
		"m_dwAtkSpd": int(chrUpdatePacket["bAttackSpeed"]),
		"m_dwArmor": int(awPart[CHR_EQUIPPART_ARMOR]),
		"m_dwWeapon": int(awPart[CHR_EQUIPPART_WEAPON]),
		"m_dwHair": int(awPart[CHR_EQUIPPART_HAIR]),
		"m_dwSash": int(awPart[CHR_EQUIPPART_SASH]),
		"m_dwVID": int(chrUpdatePacket["dwVID"]),
		"m_kAffectFlags": [int(affectFlags[0]), int(affectFlags[1])],
		"m_sAlignment": int(chrUpdatePacket["sAlignment"]),
		"m_dwLevel": int(chrUpdatePacket["dwLevel"]),
		"m_byPKMode": int(chrUpdatePacket["bPKMode"]),
		"m_dwStateFlags": int(chrUpdatePacket["bStateFlag"]),
		"m_dwMountVnum": int(chrUpdatePacket["dwMountVnum"]),
		"m_dwNewIsGuildName": int(chrUpdatePacket["dwNewIsGuildName"]),
	}
	__RecvCharacterUpdatePacket(kNetUpdateActorData)
	return true


# PythonNetworkStreamPhaseGameActor.cpp:372 CPythonNetworkStream::__RecvCharacterAppendPacket
func __RecvCharacterAppendPacket(pkNetActorData: Dictionary) -> void:
	var dwVID := int(pkNetActorData["m_dwVID"])
	if bool(_CallInstance("CPythonPlayer", "IsMainCharacterIndex", [dwVID], false)):
		_CallInstance("CPythonPlayer", "SetRace", [pkNetActorData["m_dwRace"]])
		__SetWeaponPower(int(pkNetActorData["m_dwWeapon"]))

		if _CallInstance("CPythonPlayer", "NEW_GetMainActorPtr", [], null) != null:
			_CallInstance("CPythonBackground", "Update", [pkNetActorData["m_lCurX"], pkNetActorData["m_lCurY"], 0.0])
			_CallInstance("CPythonCharacterManager", "Update")
			var strMapName := String(_CallInstance("CPythonBackground", "GetWarpMapName", [], ""))
			if strMapName == "metin2_map_deviltower1":
				_CallGame("__ShowMapName", [pkNetActorData["m_lCurX"], pkNetActorData["m_lCurY"]])
		else:
			_CallGame("__ShowMapName", [pkNetActorData["m_lCurX"], pkNetActorData["m_lCurY"]])

	_CallMember(m_rokNetActorMgr, "CNetworkActorManager", "AppendActor", [pkNetActorData])

	if GetMainActorVID() == dwVID:
		_CallInstance("CPythonPlayer", "SetTarget", [0])
		if m_bComboSkillFlag:
			_CallInstance("CPythonPlayer", "SetComboSkillFlag", [m_bComboSkillFlag])
		__SetGuildID(int(pkNetActorData["m_dwGuildID"]))


# PythonNetworkStreamPhaseGameActor.cpp:416 CPythonNetworkStream::__RecvCharacterUpdatePacket
func __RecvCharacterUpdatePacket(pkNetUpdateActorData: Dictionary) -> void:
	_CallMember(m_rokNetActorMgr, "CNetworkActorManager", "UpdateActor", [pkNetUpdateActorData])

	var dwVID := int(pkNetUpdateActorData["m_dwVID"])
	if bool(_CallInstance("CPythonPlayer", "IsMainCharacterIndex", [dwVID], false)):
		__SetGuildID(int(pkNetUpdateActorData["m_dwGuildID"]))
		__SetWeaponPower(int(pkNetUpdateActorData["m_dwWeapon"]))

		__RefreshStatus()
		_CallGame("__RefreshAlignmentWindow")
		_CallGame("__RefreshEquipmentWindow")
		_CallGame("__RefreshInventoryWindow")
		# FIX_UPDATE_PLAYTIME_AND_ITEMS
		if m_dwSelectedCharacterIndex >= 0 and m_dwSelectedCharacterIndex < m_akSimplePlayerInfo.size():
			var info: Dictionary = m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]
			info["wHairPart"] = int(pkNetUpdateActorData["m_dwHair"])
			info["wSashPart"] = int(pkNetUpdateActorData.get("m_dwSash", 0))
			info["wMainPart"] = int(pkNetUpdateActorData["m_dwArmor"])
	else:
		_CallInstance("CPythonPlayer", "NotifyCharacterUpdate", [dwVID])


# PythonNetworkStreamPhaseGameActor.cpp:447 CPythonNetworkStream::RecvCharacterDeletePacket
func RecvCharacterDeletePacket() -> bool:
	var chrDelPacket := RecvPacket("TPacketGCCharacterDelete")
	if chrDelPacket.is_empty():
		push_error("CPythonNetworkStream::RecvCharacterDeletePacket - Recv Error")
		return false

	_CallMember(m_rokNetActorMgr, "CNetworkActorManager", "RemoveActor", [chrDelPacket["dwVID"]])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_PrivateShop_Disappear", [chrDelPacket["dwVID"]])
	return true


# PythonNetworkStreamPhaseGameActor.cpp:469 CPythonNetworkStream::RecvCharacterMovePacket
func RecvCharacterMovePacket() -> bool:
	var kMovePacket := RecvPacket("TPacketGCMove")
	if kMovePacket.is_empty():
		return false

	var pos := [int(kMovePacket["lX"]), int(kMovePacket["lY"])]
	__GlobalPositionToLocalPosition(pos)

	var kNetMoveActorData := {
		"m_dwArg": int(kMovePacket["bArg"]),
		"m_dwFunc": int(kMovePacket["bFunc"]),
		"m_dwTime": int(kMovePacket["dwTime"]),
		"m_dwVID": int(kMovePacket["dwVID"]),
		"m_fRot": float(int(kMovePacket["bRot"])) * 5.0,
		"m_lPosX": int(pos[0]),
		"m_lPosY": int(pos[1]),
		"m_dwDuration": int(kMovePacket["dwDuration"]),
	}
	_CallMember(m_rokNetActorMgr, "CNetworkActorManager", "MoveActor", [kNetMoveActorData])
	return true


# PythonNetworkStreamPhaseGameActor.cpp:495 CPythonNetworkStream::RecvOwnerShipPacket
func RecvOwnerShipPacket() -> bool:
	var kPacketOwnership := RecvPacket("TPacketGCOwnership")
	if kPacketOwnership.is_empty():
		return false

	_CallMember(m_rokNetActorMgr, "CNetworkActorManager", "SetActorOwner",
		[kPacketOwnership["dwOwnerVID"], kPacketOwnership["dwVictimVID"]])
	return true


# PythonNetworkStreamPhaseGameActor.cpp:508 CPythonNetworkStream::RecvSyncPositionPacket
# Defect: the original computes `(kPacketSyncPos.wSize - sizeof(kPacketSyncPos)) / sizeof(kSyncPos)`
# as unsigned UINT, which underflows if wSize < sizeof(kPacketSyncPos); guarded here.
func RecvSyncPositionPacket() -> bool:
	var kPacketSyncPos := RecvPacket("TPacketGCSyncPosition")
	if kPacketSyncPos.is_empty():
		return false

	var headSize := Packet.SizeOf("TPacketGCSyncPosition")
	var elemSize := Packet.SizeOf("TPacketGCSyncPositionElement")
	var rem := int(kPacketSyncPos["wSize"]) - headSize
	if rem < 0:
		return false

	var uSyncPosCount := rem / elemSize
	for _i in uSyncPosCount:
		var kSyncPos := RecvPacket("TPacketGCSyncPositionElement")
		if kSyncPos.is_empty():
			return false
		var pos := [int(kSyncPos["lX"]), int(kSyncPos["lY"])]
		__GlobalPositionToLocalPosition(pos)
		_CallMember(m_rokNetActorMgr, "CNetworkActorManager", "SyncActor",
			[kSyncPos["dwVID"], pos[0], pos[1]])

	var trailing := rem % elemSize
	if trailing > 0:
		Recv(trailing)
	return true
