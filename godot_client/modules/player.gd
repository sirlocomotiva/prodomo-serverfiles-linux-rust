## Port of the "player" module (source/UserInterface/PythonPlayerModule.cpp).
class_name player
extends player_constants


static func _Cell(a: int, b: Variant = null) -> Dictionary:
	if b == null:
		return GameType.TItemPos(GameType.INVENTORY, a)
	return GameType.TItemPos(a, int(b))


static func _NetStream() -> Variant:
	return CPythonPlayer._NetStream()


static func _CharMgr() -> Variant:
	return CPythonPlayer._CharMgr()


# PythonPlayerModule.cpp:2768 playerGetAutoPotionInfo
static func GetAutoPotionInfo(iType: int) -> Array:
	var info := CPythonPlayer.Instance().GetAutoPotionInfo(iType)
	return [bool(info["bActivated"]), int(info["currentAmount"]), int(info["totalAmount"]), int(info["inventorySlotIndex"])]


# PythonPlayerModule.cpp:2769 playerSetAutoPotionInfo
static func SetAutoPotionInfo(iType: int, bActivated: bool, currentAmount: int, totalAmount: int, inventorySlotIndex: int) -> void:
	CPythonPlayer.Instance().SetAutoPotionInfo(iType, bActivated, currentAmount, totalAmount, inventorySlotIndex)


# PythonPlayerModule.cpp:2770 playerCheckAffect
static func CheckAffect(dwType: int, bApplyOn: int) -> int:
	return int(CPythonPlayer.Instance().CheckAffect(dwType, bApplyOn))


# PythonPlayerModule.cpp:2771 playerGetItemSlotIndex
static func GetItemSlotIndex(dwVnum: int) -> int:
	return CPythonPlayer.Instance().GetItemSlotIndex(dwVnum)


# PythonPlayerModule.cpp:2773-2789 Aura Refine
static func GetAuraItemID(bSlotPos: int) -> int:
	return CPythonPlayer.Instance().GetAuraItemID(bSlotPos)


static func GetAuraItemCount(bSlotPos: int) -> int:
	return CPythonPlayer.Instance().GetAuraItemCount(bSlotPos)


static func GetAuraItemMetinSocket(bSlotPos: int, bSocketIdx: int) -> int:
	return CPythonPlayer.Instance().GetAuraItemMetinSocket(bSlotPos, bSocketIdx)


static func GetAuraItemAttribute(bSlotPos: int, bAttrIdx: int) -> Array:
	return CPythonPlayer.Instance().GetAuraItemAttribute(bSlotPos, bAttrIdx)


static func IsAuraRefineWindowEmpty() -> int:
	return int(CPythonPlayer.Instance().IsAuraRefineWindowEmpty())


static func GetAuraCurrentItemSlotCount() -> int:
	return CPythonPlayer.Instance().GetAuraCurrentItemSlotCount()


static func IsAuraRefineWindowOpen() -> int:
	return int(CPythonPlayer.Instance().IsAuraRefineWindowOpen())


static func GetAuraRefineWindowType() -> int:
	return CPythonPlayer.Instance().GetAuraRefineWindowType()


static func FineMoveAuraItemSlot() -> int:
	return CPythonPlayer.Instance().FineMoveAuraItemSlot()


static func SetAuraActivatedItemSlot(bAuraSlotPos: int, bWindowType: int, wCell: int) -> void:
	CPythonPlayer.Instance().SetAuraActivatedItemSlot(bAuraSlotPos, GameType.TItemPos(bWindowType, wCell))


static func FindActivatedAuraSlot(bWindowType: int, wCell: int) -> int:
	return CPythonPlayer.Instance().FindActivatedAuraSlot(bWindowType, wCell)


static func FindUsingAuraSlot(bAuraSlotPos: int) -> Array:
	var pos := CPythonPlayer.Instance().FindUsingAuraSlot(bAuraSlotPos)
	return [int(pos["window_type"]), int(pos["cell"])]


static func GetAuraRefineInfo(bLevel: int, bRefineInfoIndex: int) -> int:
	var info: Variant = GameType.GetAuraRefineInfo(bLevel)
	if info == null or bRefineInfoIndex < 0 or bRefineInfoIndex >= info.size():
		return 0
	return int(info[bRefineInfoIndex])


static func GetAuraRefineInfoExpPer(bAuraRefineInfoSlot: int) -> int:
	return CPythonPlayer.Instance().GetAuraRefineInfoExpPct(bAuraRefineInfoSlot)


static func GetAuraRefineInfoLevel(bAuraRefineInfoSlot: int) -> int:
	return CPythonPlayer.Instance().GetAuraRefineInfoLevel(bAuraRefineInfoSlot)


# PythonPlayerModule.cpp:2791 playerNPOS
static func NPOS() -> Array:
	var p := GameType.NPOS()
	return [int(p["window_type"]), int(p["cell"])]


# PythonPlayerModule.cpp:2792 playerIsAntiFlagBySlot
static func IsAntiFlagBySlot(a: int, b: Variant = null, c: Variant = null) -> int:
	var cell: Dictionary
	var flag: int
	if c == null:
		cell = GameType.TItemPos(GameType.INVENTORY, a)
		flag = int(b)
	else:
		cell = GameType.TItemPos(a, int(b))
		flag = int(c)
	var vnum := CPythonPlayer.Instance().GetItemIndex(cell)
	var pItem := CItemManager.Instance().GetItemDataPointer(vnum)
	if pItem == null:
		return 0
	return int(pItem.IsAntiFlag(flag & 0xffffffff))


# PythonPlayerModule.cpp:2793 playerGetItemTypeBySlot
static func GetItemTypeBySlot(a: int, b: Variant = null) -> int:
	var vnum := CPythonPlayer.Instance().GetItemIndex(_Cell(a, b))
	var pItem := CItemManager.Instance().GetItemDataPointer(vnum)
	return pItem.GetType() if pItem != null else 0


# PythonPlayerModule.cpp:2794 playerGetItemSubTypeBySlot
static func GetItemSubTypeBySlot(a: int, b: Variant = null) -> int:
	var vnum := CPythonPlayer.Instance().GetItemIndex(_Cell(a, b))
	var pItem := CItemManager.Instance().GetItemDataPointer(vnum)
	return pItem.GetSubType() if pItem != null else 0


# PythonPlayerModule.cpp:2795 playerIsSameItemVnum
static func IsSameItemVnum(dwVnum: int) -> int:
	return 1 if CPythonPlayer.Instance().GetItemSlotIndex(dwVnum) >= 0 else 0


# PythonPlayerModule.cpp:2659 playerGetMainCharacterPart
static func GetMainCharacterPart(iPartIndex: int) -> int:
	var pkMain: Variant = CPythonPlayer.Instance().NEW_GetMainActorPtr()
	if pkMain != null and pkMain.has_method("GetPartData"):
		return int(pkMain.call("GetPartData", iPartIndex))
	return 0

# PythonPlayerModule.cpp:2797 playerPickCloseItem
static func PickCloseItem() -> void:
	CPythonPlayer.Instance().PickCloseItem()


# PythonPlayerModule.cpp:2798 playerPickCloseItemVector
static func PickCloseItemVector() -> void:
	CPythonPlayer.Instance().PickCloseItemVector()


# PythonPlayerModule.cpp:2799 playerSetGameWindow
static func SetGameWindow(pyObject: Variant) -> void:
	CPythonPlayer.Instance().SetGameWindow(pyObject)


# PythonPlayerModule.cpp:2800 playerRegisterEffect
static func RegisterEffect(iEft: int, szFileName: String) -> void:
	CPythonPlayer.Instance().RegisterEffect(iEft, szFileName, false)


# PythonPlayerModule.cpp:2801 playerRegisterCacheEffect
static func RegisterCacheEffect(iEft: int, szFileName: String) -> void:
	CPythonPlayer.Instance().RegisterEffect(iEft, szFileName, true)


# PythonPlayerModule.cpp:2802-2805 Mouse
static func SetMouseState(iMBT: int, iMBS: int) -> void:
	CPythonPlayer.Instance().SetMouseState(iMBT, iMBS)


static func SetMouseFunc(iMBT: int, iMBF: int) -> void:
	CPythonPlayer.Instance().SetMouseFunc(iMBT, iMBF)


static func GetMouseFunc(iMBT: int) -> int:
	return CPythonPlayer.Instance().GetMouseFunc(iMBT)


static func SetMouseMiddleButtonState(iMBS: int) -> void:
	CPythonPlayer.Instance().SetMouseMiddleButtonState(iMBS)


# PythonPlayerModule.cpp:2806-2825 Main character & instance queries
static func SetMainCharacterIndex(iVID: int) -> void:
	CPythonPlayer.Instance().SetMainCharacterIndex(iVID)


static func GetMainCharacterIndex() -> int:
	return CPythonPlayer.Instance().GetMainCharacterIndex()


static func GetMainCharacterName() -> String:
	return CPythonPlayer.Instance().GetName()


static func GetMainCharacterPosition() -> Array:
	var p := CPythonPlayer.Instance().GetMainCharacterPosition()
	return [p.x, p.y, p.z]


static func IsMainCharacterIndex(iVID: int) -> int:
	return int(CPythonPlayer.Instance().IsMainCharacterIndex(iVID))

# PythonPlayerModule.cpp:208 playerCanAttackInstance
static func CanAttackInstance(iVID: int) -> int:
	var pMain: Variant = CPythonPlayer.Instance().NEW_GetMainActorPtr()
	var pTarget: Variant = CPythonPlayer.Instance().__GetInstancePtr(iVID)
	if pMain == null or pTarget == null:
		return 0
	if pMain.has_method("IsAttackableInstance"):
		return int(bool(pMain.call("IsAttackableInstance", pTarget)))
	return 0


static func IsActingEmotion() -> int:
	return int(CPythonPlayer.Instance().m_isActingEmotion)


# PythonPlayerModule.cpp:233 playerIsPVPInstance
static func IsPVPInstance(iVID: int) -> int:
	var pMain: Variant = CPythonPlayer.Instance().NEW_GetMainActorPtr()
	var pTarget: Variant = CPythonPlayer.Instance().__GetInstancePtr(iVID)
	if pMain == null or pTarget == null:
		return 0
	if pMain.has_method("IsPVPInstance"):
		return int(bool(pMain.call("IsPVPInstance", pTarget)))
	return 0


# PythonPlayerModule.cpp:249 playerIsSameEmpire
static func IsSameEmpire(iVID: int) -> int:
	var pMain: Variant = CPythonPlayer.Instance().NEW_GetMainActorPtr()
	var pTarget: Variant = CPythonPlayer.Instance().__GetInstancePtr(iVID)
	if pMain == null or pTarget == null:
		return 0
	if pMain.has_method("IsSameEmpire"):
		return int(bool(pMain.call("IsSameEmpire", pTarget)))
	return 0


# PythonPlayerModule.cpp:265 playerIsChallengeInstance
static func IsChallengeInstance(iVID: int) -> int:
	return int(CPythonPlayer.Instance().IsChallengeInstance(iVID))


# PythonPlayerModule.cpp:274 playerIsRevengeInstance
static func IsRevengeInstance(iVID: int) -> int:
	return int(CPythonPlayer.Instance().IsRevengeInstance(iVID))


# PythonPlayerModule.cpp:283 playerIsCantFightInstance
static func IsCantFightInstance(iVID: int) -> int:
	return int(CPythonPlayer.Instance().IsCantFightInstance(iVID))


# PythonPlayerModule.cpp:292 playerGetCharacterDistance
static func GetCharacterDistance(iVID: int) -> float:
	var pMain: Variant = CPythonPlayer.Instance().NEW_GetMainActorPtr()
	var pTarget: Variant = CPythonPlayer.Instance().__GetInstancePtr(iVID)
	if pMain == null or pTarget == null:
		return -1.0
	if pMain.has_method("GetDistance"):
		return float(pMain.call("GetDistance", pTarget))
	return -1.0


# PythonPlayerModule.cpp:308 playerIsInSafeArea
static func IsInSafeArea() -> int:
	var pMain: Variant = CPythonPlayer.Instance().NEW_GetMainActorPtr()
	if pMain == null:
		return 0
	if pMain.has_method("IsInSafe"):
		return int(bool(pMain.call("IsInSafe")))
	return 0


# PythonPlayerModule.cpp:317 playerIsMountingHorse
static func IsMountingHorse() -> int:
	var pMain: Variant = CPythonPlayer.Instance().NEW_GetMainActorPtr()
	if pMain != null and pMain.has_method("IsMountingHorse"):
		return int(bool(pMain.call("IsMountingHorse")))
	return int(CPythonPlayer.Instance().m_isMountingHorse)


static func IsObserverMode() -> int:
	return int(CPythonPlayer.Instance().m_isObserverMode)


# PythonPlayerModule.cpp:332 playerActEmotion
static func ActEmotion(iVID: int) -> void:
	CPythonPlayer.Instance().ActEmotion(iVID)


# PythonPlayerModule.cpp:343 playerShowPlayer
static func ShowPlayer() -> void:
	CPythonPlayer.Instance().m_bPlayerVisible = true
	var pMain: Variant = CPythonPlayer.Instance().NEW_GetMainActorPtr()
	if pMain != null and pMain.has_method("Show"):
		pMain.call("Show")


# PythonPlayerModule.cpp:351 playerHidePlayer
static func HidePlayer() -> void:
	CPythonPlayer.Instance().m_bPlayerVisible = false
	var pMain: Variant = CPythonPlayer.Instance().NEW_GetMainActorPtr()
	if pMain != null and pMain.has_method("Hide"):
		pMain.call("Hide")


# PythonPlayerModule.cpp:360 playerComboAttack
static func ComboAttack() -> void:
	CPythonPlayer.Instance().NEW_Attack()
static func SetAutoCameraRotationSpeed(fRotSpeed: float) -> void:
	CPythonPlayer.Instance().SetAutoCameraRotationSpeed(fRotSpeed)


static func SetAttackKeyState(isPress: bool) -> void:
	CPythonPlayer.Instance().SetAttackKeyState(isPress)


static func SetSingleDIKKeyState(eDIKKey: int, isPress: bool) -> void:
	CPythonPlayer.Instance().SetSingleDIKKeyState(eDIKKey, isPress)


static func EndKeyWalkingImmediately() -> void:
	CPythonPlayer.Instance().EndKeyWalkingImmediately()


static func StartMouseWalking() -> void:
	CPythonPlayer.Instance().StartMouseWalking()


static func EndMouseWalking() -> void:
	CPythonPlayer.Instance().EndMouseWalking()


static func ResetCameraRotation() -> void:
	CPythonPlayer.Instance().ResetCameraRotation()


static func SetQuickCameraMode(isEnable: bool) -> void:
	CPythonPlayer.Instance().SetQuickCameraMode(isEnable)


# PythonPlayerModule.cpp:2840-2849 Skills
static func SetSkill(iSlotIndex: int, iSkillIndex: int) -> void:
	CPythonPlayer.Instance().SetSkill(iSlotIndex, iSkillIndex)


static func GetSkillIndex(iSlotIndex: int) -> int:
	return CPythonPlayer.Instance().GetSkillIndex(iSlotIndex)


static func GetSkillSlotIndex(iSkillIndex: int) -> int:
	return CPythonPlayer.Instance().FindSkillSlotIndexBySkillIndex(iSkillIndex)


static func GetSkillGrade(iSlotIndex: int) -> int:
	return CPythonPlayer.Instance().GetSkillGrade(iSlotIndex)


static func GetSkillLevel(iSlotIndex: int) -> int:
	return CPythonPlayer.Instance().GetSkillLevel(iSlotIndex)


static func GetSkillCurrentEfficientPercentage(iSlotIndex: int) -> float:
	return CPythonPlayer.Instance().GetSkillCurrentEfficientPercentage(iSlotIndex)


static func GetSkillNextEfficientPercentage(iSlotIndex: int) -> float:
	return CPythonPlayer.Instance().GetSkillNextEfficientPercentage(iSlotIndex)


static func ClickSkillSlot(iSlotIndex: int) -> void:
	CPythonPlayer.Instance().ClickSkillSlot(iSlotIndex)


static func ChangeCurrentSkillNumberOnly(iSlotIndex: int) -> void:
	CPythonPlayer.Instance().ChangeCurrentSkillNumberOnly(iSlotIndex)


static func ClearSkillDict() -> void:
	CPythonPlayer.Instance().ClearSkillDict()


# PythonPlayerModule.cpp:2851-2862 Items
static func GetItemIndex(a: int, b: Variant = null) -> int:
	return CPythonPlayer.Instance().GetItemIndex(_Cell(a, b))


static func GetItemFlags(a: int, b: Variant = null) -> int:
	return CPythonPlayer.Instance().GetItemFlags(_Cell(a, b))


static func GetItemCount(a: int, b: Variant = null) -> int:
	return CPythonPlayer.Instance().GetItemCount(_Cell(a, b))


static func GetItemCountByVnum(dwVnum: int) -> int:
	return CPythonPlayer.Instance().GetItemCountByVnum(dwVnum)


static func GetItemMetinSocket(a: int, b: int, c: Variant = null) -> int:
	if c == null:
		return CPythonPlayer.Instance().GetItemMetinSocket(GameType.TItemPos(GameType.INVENTORY, a), b)
	return CPythonPlayer.Instance().GetItemMetinSocket(GameType.TItemPos(a, b), int(c))


static func GetItemAttribute(a: int, b: int, c: Variant = null) -> Array:
	if c == null:
		return CPythonPlayer.Instance().GetItemAttribute(GameType.TItemPos(GameType.INVENTORY, a), b)
	return CPythonPlayer.Instance().GetItemAttribute(GameType.TItemPos(a, b), int(c))


static func GetISellItemPrice(a: int, b: Variant = null) -> int:
	var cell := _Cell(a, b)
	var vnum := CPythonPlayer.Instance().GetItemIndex(cell)
	var pItem := CItemManager.Instance().GetItemDataPointer(vnum)
	if pItem == null:
		return 0
	var price := pItem.GetISellItemPrice()
	if not pItem.IsFlag(CItemData.ITEM_FLAG_COUNT_PER_1GOLD):
		price *= maxi(1, CPythonPlayer.Instance().GetItemCount(cell))
	return price


static func MoveItem(SrcCell: Dictionary, DstCell: Dictionary) -> void:
	CPythonPlayer.Instance().MoveItemData(SrcCell, DstCell)


static func SendClickItemPacket(dwIID: int) -> void:
	CPythonPlayer.Instance().SendClickItemPacket(dwIID)


# PythonPlayerModule.cpp:2866-2884 Identity, Premium, Protected
static func GetName() -> String:
	return CPythonPlayer.Instance().GetName()


static func GetJob() -> int:
	return CPythonPlayer.Instance().GetJob()


static func GetRace() -> int:
	return CPythonPlayer.Instance().GetRace()


static func GetPlayTime() -> int:
	return CPythonPlayer.Instance().GetPlayTime()


static func SetPlayTime(dwPlayTime: int) -> void:
	CPythonPlayer.Instance().SetPlayTime(dwPlayTime)

# PythonPlayerModule.cpp:2614 playerSendPremiumPlayersOpenRequest
static func SendPremiumPlayersOpenRequest() -> void:
	var net: Variant = _NetStream()
	if net != null and net.has_method("SendPremiumPlayersOpenRequest"):
		net.call("SendPremiumPlayersOpenRequest")


# PythonPlayerModule.cpp:2621 playerSendPremiumPlayersListRequest
static func SendPremiumPlayersListRequest() -> void:
	var net: Variant = _NetStream()
	if net != null and net.has_method("SendPremiumPlayersListRequest"):
		net.call("SendPremiumPlayersListRequest")


# PythonPlayerModule.cpp:2628 playerSendPremiumPlayersActivateRequest
static func SendPremiumPlayersActivateRequest() -> void:
	var net: Variant = _NetStream()
	if net != null and net.has_method("SendPremiumPlayersActivateRequest"):
		net.call("SendPremiumPlayersActivateRequest")


# PythonPlayerModule.cpp:2635 playerIsPremium
static func IsPremium() -> int:
	return int(CPythonPlayer.Instance().IsPremium())


# PythonPlayerModule.cpp:2645 playerGetPremiumTime
static func GetPremiumTime() -> int:
	return CPythonPlayer.Instance().GetPremiumTime()
static func ActivateProtectedSystem(szPassword: String, bActivated: bool) -> void:
	CPythonPlayer.Instance().ActivateProtectedSystem(szPassword, bActivated)


static func ChangeProtectedSystemPassword(szPasswordNow: String, szPasswordNew: String) -> void:
	CPythonPlayer.Instance().ChangeProtectedSystemPassword(szPasswordNow, szPasswordNew)


static func IsSecured() -> bool:
	return CPythonPlayer.Instance().GetStatus(CPythonPlayer.POINT_SECURED_STATE) > 0


# PythonPlayerModule.cpp:2887-2915 Skill cooldowns, status, currencies, world boss, guild
static func IsSkillCoolTime(iSlotIndex: int) -> int:
	return int(CPythonPlayer.Instance().IsSkillCoolTime(iSlotIndex))


static func GetSkillCoolTime(iSlotIndex: int) -> Array:
	return CPythonPlayer.Instance().GetSkillCoolTime(iSlotIndex)


static func IsSkillActive(iSlotIndex: int) -> int:
	return int(CPythonPlayer.Instance().IsSkillActive(iSlotIndex))


static func UseGuildSkill(iSkillSlotIndex: int) -> void:
	CPythonPlayer.Instance().UseGuildSkill(iSkillSlotIndex)


static func AffectIndexToSkillIndex(iAffectIndex: int) -> int:
	return CPythonPlayer.Instance().AffectIndexToSkillIndex(iAffectIndex)


static func GetEXP() -> int:
	return CPythonPlayer.Instance().GetStatus(player_constants.EXP)


static func GetStatus(iType: int) -> int:
	return CPythonPlayer.Instance().GetStatus(iType)


static func SetStatus(iType: int, iValue: int) -> void:
	CPythonPlayer.Instance().SetStatus(iType, iValue)


static func GetElk() -> int:
	return CPythonPlayer.Instance().GetStatus(player_constants.ELK)


static func GetMoney() -> int:
	return GetElk()


static func GetGaya() -> int:
	return CPythonPlayer.Instance().GetStatus(CPythonPlayer.POINT_GAYA)


static func GetExtendInvenStage() -> int:
	return CPythonPlayer.Instance().GetStatus(CPythonPlayer.POINT_BLACK)


static func IsExtendInvenKey(vnum: int) -> int:
	return 1 if (vnum == CPythonPlayer.INVENTORY_OPEN_KEY_VNUM or vnum == CPythonPlayer.INVENTORY_OPEN_KEY_VNUM2) else 0


static func SetWorldBossEnable(bEnable: bool) -> void:
	CPythonPlayer.Instance().SetWorldBossEnable(bEnable)


static func GetWorldBossEnable() -> bool:
	return CPythonPlayer.Instance().GetWorldBossEnable()


static func GetWorldBossRanking(iLine: int) -> Array:
	var row: Variant = CPythonPlayer.Instance().GetWorldBossRanking(iLine)
	if row == null:
		return ["", "", 0]
	return [str(row["szPlayerName"]), str(row["szGuildName"]), int(row["bEmpire"])]


static func GetWorldBossRankingSize() -> int:
	return CPythonPlayer.Instance().GetWorldBossRankingSize()


static func GetMyWorldBossRanking() -> Array:
	var iLine := CPythonPlayer.Instance().GetMyWorldBossRanking()
	var row: Variant = CPythonPlayer.Instance().GetWorldBossRanking(iLine)
	if row == null or iLine < 0:
		return [0, "", "", 0]
	return [iLine + 1, str(row["szPlayerName"]), str(row["szGuildName"]), int(row["bEmpire"])]


static func GetGuildID() -> int:
	return CPythonPlayer.Instance().GetGuildID()


static func GetGuildName() -> String:
	return CPythonPlayer.Instance().GetGuildName()


# PythonPlayerModule.cpp:697 playerGetAlignmentData
static func GetAlignmentData() -> Array:
	var pInstance: Variant = CPythonPlayer.Instance().NEW_GetMainActorPtr()
	var iAlignmentPoint := 0
	var iAlignmentGrade := 4
	if pInstance != null:
		if pInstance.has_method("GetAlignment"):
			iAlignmentPoint = int(pInstance.call("GetAlignment"))
		if pInstance.has_method("GetAlignmentGrade"):
			iAlignmentGrade = int(pInstance.call("GetAlignmentGrade"))
	return [iAlignmentPoint, iAlignmentGrade]


# PythonPlayerModule.cpp:2916-2927 Quickslots
static func RequestAddLocalQuickSlot(nSlotIndex: int, nWndType: int, nWndItemPos: int) -> void:
	CPythonPlayer.Instance().RequestAddLocalQuickSlot(nSlotIndex, nWndType, nWndItemPos)


static func RequestAddToEmptyLocalQuickSlot(nWndType: int, nWndItemPos: int) -> void:
	CPythonPlayer.Instance().RequestAddToEmptyLocalQuickSlot(nWndType, nWndItemPos)


static func RequestDeleteGlobalQuickSlot(nGlobalSlotIndex: int) -> void:
	CPythonPlayer.Instance().RequestDeleteGlobalQuickSlot(nGlobalSlotIndex)


static func RequestMoveGlobalQuickSlotToLocalQuickSlot(nGlobalSrcSlotIndex: int, nLocalDstSlotIndex: int) -> void:
	CPythonPlayer.Instance().RequestMoveGlobalQuickSlotToLocalQuickSlot(nGlobalSrcSlotIndex, nLocalDstSlotIndex)


static func RequestUseLocalQuickSlot(iLocalPosition: int) -> void:
	CPythonPlayer.Instance().RequestUseLocalQuickSlot(iLocalPosition)


static func LocalQuickSlotIndexToGlobalQuickSlotIndex(iLocalSlotIndex: int) -> int:
	return CPythonPlayer.Instance().LocalQuickSlotIndexToGlobalQuickSlotIndex(iLocalSlotIndex)


static func GetQuickPage() -> int:
	return CPythonPlayer.Instance().GetQuickPage()


static func SetQuickPage(iPageIndex: int) -> void:
	CPythonPlayer.Instance().SetQuickPage(iPageIndex)


static func GetLocalQuickSlot(iSlotIndex: int) -> Array:
	return CPythonPlayer.Instance().GetLocalQuickSlot(iSlotIndex)


static func GetGlobalQuickSlot(iSlotIndex: int) -> Array:
	return CPythonPlayer.Instance().GetGlobalQuickSlot(iSlotIndex)


static func RemoveQuickSlotByValue(iType: int, iPosition: int) -> void:
	CPythonPlayer.Instance().RemoveQuickSlotByValue(iType, iPosition)


# PythonPlayerModule.cpp:2929-2947 Slot & refine checks
static func isItem(a: int, b: Variant = null) -> int:
	return 1 if CPythonPlayer.Instance().GetItemIndex(_Cell(a, b)) != 0 else 0


static func IsEquipmentSlot(a: int, b: Variant = null) -> int:
	return int(CPythonPlayer.Instance().IsEquipmentSlot(_Cell(a, b)))


static func IsDSEquipmentSlot(a: int, b: Variant = null) -> int:
	return int(CPythonPlayer.Instance().IsDSEquipmentSlot(_Cell(a, b)))


static func IsCostumeSlot(a: int, b: Variant = null) -> int:
	return int(CPythonPlayer.Instance().IsCostumeSlot(_Cell(a, b)))


static func IsValuableItem(a: int, b: Variant = null) -> int:
	return int(CPythonPlayer.Instance().IsValuableItem(_Cell(a, b)))


static func IsOpenPrivateShop() -> int:
	return int(CPythonPlayer.Instance().m_isOpenPrivateShop)


static func IsBeltInventorySlot(a: int, b: Variant = null) -> int:
	return int(CPythonPlayer.Instance().IsBeltInventorySlot(_Cell(a, b)))


static func IsEquippingBelt() -> int:
	return int(CPythonPlayer.Instance().IsEquippingBelt())


static func IsAvailableBeltInventoryCell(a: int, b: Variant = null) -> int:
	return int(CPythonPlayer.Instance().IsAvailableBeltInventoryCell(_Cell(a, b)))


static func GetItemGrade(dwItemIndex: int) -> int:
	return CPythonPlayer.Instance().GetItemGrade(dwItemIndex)


static func CanRefine(iScrollItemIndex: int, a: int, b: Variant = null) -> int:
	return CPythonPlayer.Instance().CanRefine(iScrollItemIndex, _Cell(a, b))


static func CanDetach(iScrollItemIndex: int, a: int, b: Variant = null) -> int:
	return CPythonPlayer.Instance().CanDetach(iScrollItemIndex, _Cell(a, b))


static func CanUnlock(iKeyItemIndex: int, a: int, b: Variant = null) -> int:
	return int(CPythonPlayer.Instance().CanUnlock(iKeyItemIndex, _Cell(a, b)))


static func CanAttachMetin(iMetinItemIndex: int, a: int, b: Variant = null) -> int:
	return CPythonPlayer.Instance().CanAttachMetin(iMetinItemIndex, _Cell(a, b))


static func IsRefineGradeScroll(a: int, b: Variant = null) -> int:
	return int(CPythonPlayer.Instance().IsRefineGradeScroll(_Cell(a, b)))


# PythonPlayerModule.cpp:2949-2955 Target & lifecycle
static func ClearTarget() -> void:
	CPythonPlayer.Instance().ClearTarget()


static func SetTarget(iVID: int) -> void:
	CPythonPlayer.Instance().SetTarget(iVID)


static func OpenCharacterMenu(iVID: int) -> void:
	CPythonPlayer.Instance().OpenCharacterMenu(iVID)


static func Update() -> void:
	CPythonPlayer.Instance().Update()


static func Render() -> void:
	CPythonPlayer.Instance().Render()


static func Clear() -> void:
	CPythonPlayer.Instance().Clear()


# PythonPlayerModule.cpp:2958-2965 Party
static func IsPartyMember(iVID: int) -> int:
	return int(CPythonPlayer.Instance().IsPartyMember(iVID))


static func IsPartyLeader(iVID: int) -> int:
	return int(CPythonPlayer.Instance().IsPartyLeader(iVID))


static func IsPartyLeaderByPID(iPID: int) -> int:
	return int(CPythonPlayer.Instance().IsPartyLeaderByPID(iPID))


static func GetPartyMemberHPPercentage(iPID: int) -> int:
	return CPythonPlayer.Instance().GetPartyMemberHPPercentage(iPID)


static func GetPartyMemberState(iPID: int) -> int:
	return CPythonPlayer.Instance().GetPartyMemberState(iPID)


static func GetPartyMemberAffects(iPID: int) -> Array:
	return CPythonPlayer.Instance().GetPartyMemberAffects(iPID)


static func RemovePartyMember(iPID: int) -> void:
	CPythonPlayer.Instance().RemovePartyMember(iPID)


static func ExitParty() -> void:
	CPythonPlayer.Instance().ExitParty()


# PythonPlayerModule.cpp:2968-3000 PK, Emotions, Debug, Item setters, DS refine, Level
static func GetPKMode() -> int:
	return CPythonPlayer.Instance().m_iPKMode


static func RegisterEmotionIcon(iIndex: int, szFileName: String) -> void:
	CPythonPlayer.Instance().RegisterEmotionIcon(iIndex, szFileName)


static func GetEmotionIconImage(iIndex: int) -> CGraphicImage:
	return CPythonPlayer.Instance().GetEmotionIconImage(iIndex)


static func SetWeaponAttackBonusFlag(iFlag: int) -> void:
	CPythonPlayer.Instance().SetWeaponAttackBonusFlag(iFlag != 0)


static func ToggleCoolTime() -> int:
	return int(CPythonPlayer.Instance().ToggleCoolTime())


static func ToggleLevelLimit() -> int:
	return int(CPythonPlayer.Instance().ToggleLevelLimit())


static func GetTargetVID() -> int:
	return CPythonPlayer.Instance().GetTargetVID()


static func SetItemData(iSlotIndex: int, iItemID: int, iItemCount: int = 1) -> void:
	CPythonPlayer.Instance().SetItemData(GameType.TItemPos(GameType.INVENTORY, iSlotIndex), {
		"vnum": iItemID,
		"count": iItemCount,
	})


static func SetItemMetinSocket(a: int, b: int, c: int, d: Variant = null) -> void:
	if d == null:
		CPythonPlayer.Instance().SetItemMetinSocket(GameType.TItemPos(GameType.INVENTORY, a), b, c)
	else:
		CPythonPlayer.Instance().SetItemMetinSocket(GameType.TItemPos(a, b), c, int(d))


static func SetItemAttribute(a: int, b: int, c: int, d: int, e: Variant = null) -> void:
	if e == null:
		CPythonPlayer.Instance().SetItemAttribute(GameType.TItemPos(GameType.INVENTORY, a), b, c, d)
	else:
		CPythonPlayer.Instance().SetItemAttribute(GameType.TItemPos(a, b), c, d, int(e))


static func SetItemCount(a: int, b: int, c: Variant = null) -> void:
	if c == null:
		CPythonPlayer.Instance().SetItemCount(GameType.TItemPos(GameType.INVENTORY, a), b)
	else:
		CPythonPlayer.Instance().SetItemCount(GameType.TItemPos(a, b), int(c))


static func GetItemLink(a: int, b: Variant = null) -> String:
	return CPythonPlayer.Instance().GetItemLink(_Cell(a, b))


static func SlotTypeToInvenType(iSlotType: int) -> int:
	return GameType.SlotTypeToInvenType(iSlotType)

# PythonPlayerModule.cpp:2211 playerSendDragonSoulRefine
# Defect: original checks `i > DS_REFINE_WINDOW_MAX_NUM` (off-by-one); fixed to `i < 0 or i >= 15`.
static func SendDragonSoulRefine(iSubHeader: int, arg1: Variant = null, arg2: Variant = null) -> void:
	var poses: Array = []
	for _i in 15:
		poses.append(GameType.NPOS())
	if arg1 is Dictionary:
		for k: Variant in (arg1 as Dictionary).keys():
			var idx := int(k)
			if idx < 0 or idx >= 15:
				return
			var v: Variant = (arg1 as Dictionary)[k]
			if v is Array and (v as Array).size() >= 2:
				poses[idx] = GameType.TItemPos(int(v[0]), int(v[1]))
	elif arg1 != null and arg2 != null:
		poses[0] = GameType.TItemPos(GameType.RESERVED_WINDOW, int(arg1))
		poses[1] = GameType.TItemPos(GameType.RESERVED_WINDOW, int(arg2))
	var net: Variant = _NetStream()
	if net != null and net.has_method("SendDragonSoulRefinePacket"):
		net.call("SendDragonSoulRefinePacket", iSubHeader & 0xff, poses)

static func GetItemTransmutation(a: int, b: Variant = null) -> int:
	return CPythonPlayer.Instance().GetItemTransmutation(_Cell(a, b))


static func GetItemRefineElement(a: int, b: Variant = null) -> int:
	return CPythonPlayer.Instance().GetItemRefineElement(_Cell(a, b))


static func GetLevel() -> int:
	return CPythonPlayer.Instance().GetStatus(player_constants.LEVEL)
