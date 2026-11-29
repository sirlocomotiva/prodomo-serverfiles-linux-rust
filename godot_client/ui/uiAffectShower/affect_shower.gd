extends "res://ui/ui/window.gd"
## Port of `AffectShower` from `client/root/uiaffectshower.py:456`.

const LovePointImage = preload("res://ui/uiAffectShower/love_point_image.gd")
const SungMaAffectImage = preload("res://ui/uiAffectShower/sung_ma_affect_image.gd")
const HorseImage = preload("res://ui/uiAffectShower/horse_image.gd")
const AutoPotionImage = preload("res://ui/uiAffectShower/auto_potion_image.gd")
const MultiFarmImage = preload("res://ui/uiAffectShower/multi_farm_image.gd")
const AffectImage = preload("res://ui/uiAffectShower/affect_image.gd")
const NewSetBonus = preload("res://ui/uiAffectShower/new_set_bonus.gd")

const MALL_DESC_IDX_START = 1000
const IMAGE_STEP = 25
const BLEND_IDX_START = 2000
const WATER_IDX_START = 2200
const AFFECT_MAX_NUM = 32
const INFINITE_AFFECT_DURATION = 0x1FFFFFFF

var AFFECT_DATA_DICT = {}
var pickupQuestionDialog = null
var serverPlayTime = 0
var clientPlayTime = 0
var lastUpdateTime = 0
var affectImageDict = {}
var living_affectImageDict = {}
var sungmaImage = null
var multiFarmBlockDialog = null
var farmStatusImage = null
var horseImage = null
var lovePointImage = null
var autoPotionImageHP = null
var autoPotionImageSP = null
var setBonusImage = null


# uiaffectshower.py:469 build AFFECT_DATA_DICT
func _build_affect_data_dict():
	var d = {
		chr.AFFECT_POISON: [localeInfo.Get("SKILL_TOXICDIE"), "d:/ymir work/ui/skill/common/affect/poison.sub"],
		chr.AFFECT_SLOW: [localeInfo.Get("SKILL_SLOW"), "d:/ymir work/ui/skill/common/affect/slow.sub"],
		chr.AFFECT_STUN: [localeInfo.Get("SKILL_STUN"), "d:/ymir work/ui/skill/common/affect/stun.sub"],
		chr.AFFECT_GEOMGYEONG: [localeInfo.Get("SKILL_GEOMGYEONG"), "d:/ymir work/ui/game/affshower/1_skill.tga"],
		chr.AFFECT_JEONGWI: [localeInfo.Get("SKILL_JEONGWI"), "d:/ymir work/ui/game/affshower/2_skill.tga"],
		chr.AFFECT_CHEONGEUN: [localeInfo.Get("SKILL_CHEONGEUN"), "d:/ymir work/ui/game/affshower/3_skill.tga"],
		chr.AFFECT_FALLEN_CHEONGEUN: [localeInfo.Get("SKILL_CHEONGEUN"), "d:/ymir work/ui/game/affshower/3_skill.tga"],
		chr.AFFECT_GYEONGGONG: [localeInfo.Get("SKILL_GYEONGGONG"), "d:/ymir work/ui/game/affshower/4_skill.tga"],
		chr.AFFECT_EUNHYEONG: [localeInfo.Get("SKILL_EUNHYEONG"), "d:/ymir work/ui/game/affshower/5_skill.tga"],
		chr.AFFECT_GONGPO: [localeInfo.Get("SKILL_GONGPO"), "d:/ymir work/ui/game/affshower/6_skill.tga"],
		chr.AFFECT_MUYEONG: [localeInfo.Get("SKILL_MUYEONG"), "d:/ymir work/ui/game/affshower/7_skill.tga"],
		chr.AFFECT_HEUKSIN: [localeInfo.Get("SKILL_HEUKSIN"), "d:/ymir work/ui/game/affshower/8_skill.tga"],
		chr.AFFECT_GWIGEOM: [localeInfo.Get("SKILL_GWIGEOM"), "d:/ymir work/ui/game/affshower/9_skill.tga"],
		chr.AFFECT_JUMAGAP: [localeInfo.Get("SKILL_JUMAGAP"), "d:/ymir work/ui/game/affshower/10_skill.tga"],
		chr.AFFECT_PABEOP: [localeInfo.Get("SKILL_PABEOP"), "d:/ymir work/ui/game/affshower/11_skill.tga"],
		chr.AFFECT_JEUNGRYEOK: [localeInfo.Get("SKILL_JEUNGRYEOK"), "d:/ymir work/ui/game/affshower/12_skill.tga"],
		chr.AFFECT_GICHEON: [localeInfo.Get("SKILL_GICHEON"), "d:/ymir work/ui/game/affshower/13_skill.tga"],
		chr.AFFECT_BOHO: [localeInfo.Get("SKILL_BOHO"), "d:/ymir work/ui/game/affshower/14_skill.tga"],
		chr.AFFECT_KWAESOK: [localeInfo.Get("SKILL_KWAESOK"), "d:/ymir work/ui/game/affshower/15_skill.tga"],
		chr.AFFECT_HOSIN: [localeInfo.Get("SKILL_HOSIN"), "d:/ymir work/ui/game/affshower/16_skill.tga"],
		28: [localeInfo.Get("SKILL_FIRE"), "d:/ymir work/ui/skill/sura/hwayeom_03.sub"],
		chr.AFFECT_CHINA_FIREWORK: [localeInfo.Get("SKILL_POWERFUL_STRIKE"), "icon/item/50107.tga"],
		chr.AFFECT_ATT_SPEED_POTION: [localeInfo.Get("SKILL_INC_ATKSPD"), "d:/ymir work/ui/game/affshower/27102.tga"],
		chr.AFFECT_MOV_SPEED_POTION: [localeInfo.Get("SKILL_INC_MOVSPD"), "d:/ymir work/ui/game/affshower/27105.tga"],
		chr.AFFECT_FISH_MIND: [localeInfo.Get("SKILL_FISHMIND"), "d:/ymir work/ui/game/affshower/27610.tga"],
		chr.NEW_AFFECT_EXP_BONUS: [localeInfo.Get("TOOLTIP_MALL_EXPBONUS_STATIC"), "d:/ymir work/ui/game/affshower/70005.tga"],
		chr.NEW_AFFECT_ITEM_BONUS: [localeInfo.Get("TOOLTIP_MALL_ITEMBONUS_STATIC"), "d:/ymir work/ui/game/affshower/70043.tga"],
		chr.NEW_AFFECT_SAFEBOX: [localeInfo.Get("TOOLTIP_MALL_SAFEBOX"), "d:/ymir work/ui/game/affshower/71009.tga"],
		chr.NEW_AFFECT_AUTOLOOT: [localeInfo.Get("TOOLTIP_MALL_AUTOLOOT"), "d:/ymir work/ui/game/affshower/70002.tga"],
		chr.NEW_AFFECT_FISH_MIND: [localeInfo.Get("TOOLTIP_MALL_FISH_MIND"), "d:/ymir work/ui/game/affshower/27610.tga"],
		chr.NEW_AFFECT_MARRIAGE_FAST: [localeInfo.Get("TOOLTIP_MALL_MARRIAGE_FAST"), "d:/ymir work/ui/game/affshower/71068.tga"],
		chr.NEW_AFFECT_GOLD_BONUS: [localeInfo.Get("TOOLTIP_MALL_GOLDBONUS_STATIC"), "d:/ymir work/ui/game/affshower/71017.tga"],
		chr.NEW_AFFECT_NO_DEATH_PENALTY: [localeInfo.Get("TOOLTIP_APPLY_NO_DEATH_PENALTY"), "d:/ymir work/ui/game/affshower/71004.tga"],
		chr.NEW_AFFECT_SKILL_BOOK_BONUS: [localeInfo.Get("TOOLTIP_APPLY_SKILL_BOOK_BONUS"), "d:/ymir work/ui/game/affshower/71094.tga"],
		chr.NEW_AFFECT_SKILL_BOOK_NO_DELAY: [localeInfo.Get("TOOLTIP_APPLY_SKILL_BOOK_NO_DELAY"), "d:/ymir work/ui/game/affshower/71001.tga"],
		chr.NEW_AFFECT_AUTO_HP_RECOVERY: [localeInfo.Get("TOOLTIP_AUTO_POTION_REST"), "d:/ymir work/ui/game/affshower/72725.tga"],
		chr.NEW_AFFECT_AUTO_SP_RECOVERY: [localeInfo.Get("TOOLTIP_AUTO_POTION_REST"), "d:/ymir work/ui/game/affshower/72729.tga"],
		MALL_DESC_IDX_START + player.POINT_MALL_ATTBONUS: [localeInfo.Get("TOOLTIP_MALL_ATTBONUS_STATIC"), "d:/ymir work/ui/game/affshower/71028.tga"],
		MALL_DESC_IDX_START + player.POINT_MALL_DEFBONUS: [localeInfo.Get("TOOLTIP_MALL_DEFBONUS_STATIC"), "d:/ymir work/ui/game/affshower/71030.tga"],
		MALL_DESC_IDX_START + player.POINT_MALL_EXPBONUS: [localeInfo.Get("TOOLTIP_MALL_EXPBONUS"), "d:/ymir work/ui/game/affshower/70005.tga"],
		MALL_DESC_IDX_START + player.POINT_MALL_ITEMBONUS: [localeInfo.Get("TOOLTIP_MALL_ITEMBONUS"), "d:/ymir work/ui/game/affshower/70043.tga"],
		MALL_DESC_IDX_START + player.POINT_MALL_GOLDBONUS: [localeInfo.Get("TOOLTIP_MALL_GOLDBONUS"), "d:/ymir work/ui/game/affshower/71017.tga"],
		MALL_DESC_IDX_START + player.POINT_CRITICAL_PCT: [localeInfo.Get("TOOLTIP_APPLY_CRITICAL_PCT"), "d:/ymir work/ui/game/affshower/71044.tga"],
		MALL_DESC_IDX_START + player.POINT_PENETRATE_PCT: [localeInfo.Get("TOOLTIP_APPLY_PENETRATE_PCT"), "d:/ymir work/ui/game/affshower/71045.tga"],
		MALL_DESC_IDX_START + player.POINT_MAX_HP_PCT: [localeInfo.Get("TOOLTIP_MAX_HP_PCT"), "d:/ymir work/ui/game/affshower/71027.tga"],
		MALL_DESC_IDX_START + player.POINT_MAX_SP_PCT: [localeInfo.Get("TOOLTIP_MAX_SP_PCT"), "d:/ymir work/ui/game/affshower/71029.tga"],
		BLEND_IDX_START + 40: [localeInfo.Get("TOOLTIP_APPLY_CRITICAL_PCT"), "d:/ymir work/ui/game/affshower/50821.tga"],
		BLEND_IDX_START + 41: [localeInfo.Get("TOOLTIP_APPLY_PENETRATE_PCT"), "d:/ymir work/ui/game/affshower/50822.tga"],
		BLEND_IDX_START + 17: [localeInfo.Get("TOOLTIP_ATT_SPEED"), "d:/ymir work/ui/game/affshower/50823.tga"],
		BLEND_IDX_START + 77: [localeInfo.Get("TOOLTIP_RESIST_MAGIC"), "d:/ymir work/ui/game/affshower/50824.tga"],
		BLEND_IDX_START + 95: [localeInfo.Get("TOOLTIP_ATT_GRADE"), "d:/ymir work/ui/game/affshower/50825.tga"],
		BLEND_IDX_START + 96: [localeInfo.Get("TOOLTIP_DEF_GRADE"), "d:/ymir work/ui/game/affshower/50826.tga"],
		WATER_IDX_START + 41: [localeInfo.Get("TOOLTIP_APPLY_PENETRATE_PCT"), "d:/ymir work/ui/game/affshower/50813.tga"],
		WATER_IDX_START + 40: [localeInfo.Get("TOOLTIP_APPLY_CRITICAL_PCT"), "d:/ymir work/ui/game/affshower/50814.tga"],
		WATER_IDX_START + 95: [localeInfo.Get("TOOLTIP_ATT_GRADE"), "d:/ymir work/ui/game/affshower/50817.tga"],
		WATER_IDX_START + 96: [localeInfo.Get("TOOLTIP_DEF_GRADE"), "d:/ymir work/ui/game/affshower/50818.tga"],
		WATER_IDX_START + 77: [localeInfo.Get("TOOLTIP_MAGIC_DEF_GRADE"), "d:/ymir work/ui/game/affshower/50819.tga"],
		WATER_IDX_START + 17: [localeInfo.Get("TOOLTIP_ATT_SPEED"), "d:/ymir work/ui/game/affshower/50820.tga"],
	}
	if app.RENEWAL_PICKUP_AFFECT:
		d[chr.NEW_AFFECT_PICKUP_ENABLE] = [localeInfo.Get("NEW_AFFECT_PICKUP_ENABLE"), "icon/affectshower/pickup_active.tga"]
		d[chr.NEW_AFFECT_PICKUP_DEACTIVE] = [localeInfo.Get("NEW_AFFECT_PICKUP_DEACTIVE"), "icon/affectshower/pickup_deactive.tga"]
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		d[chr.NEW_AFFECT_DRAGON_SOUL_DECK1] = [localeInfo.Get("TOOLTIP_DRAGON_SOUL_DECK1"), "d:/ymir work/ui/game/affshower/dragonsoul.tga"]
		d[chr.NEW_AFFECT_DRAGON_SOUL_DECK2] = [localeInfo.Get("TOOLTIP_DRAGON_SOUL_DECK2"), "d:/ymir work/ui/game/affshower/dragonsoul.tga"]
	if app.ENABLE_AFFECT_RENEWAL:
		d[chr.AFFECT_BLEND_POTION_1] = [localeInfo.Get("TOOLTIP_AFFECT_BLEND_POTION_1"), "d:/ymir work/ui/game/affshower/50821.tga"]
		d[chr.AFFECT_BLEND_POTION_2] = [localeInfo.Get("TOOLTIP_AFFECT_BLEND_POTION_2"), "d:/ymir work/ui/game/affshower/50822.tga"]
		d[chr.AFFECT_BLEND_POTION_3] = [localeInfo.Get("TOOLTIP_AFFECT_BLEND_POTION_3"), "d:/ymir work/ui/game/affshower/50823.tga"]
		d[chr.AFFECT_BLEND_POTION_4] = [localeInfo.Get("TOOLTIP_AFFECT_BLEND_POTION_4"), "d:/ymir work/ui/game/affshower/50824.tga"]
		d[chr.AFFECT_BLEND_POTION_5] = [localeInfo.Get("TOOLTIP_AFFECT_BLEND_POTION_5"), "d:/ymir work/ui/game/affshower/50825.tga"]
		d[chr.AFFECT_BLEND_POTION_6] = [localeInfo.Get("TOOLTIP_AFFECT_BLEND_POTION_6"), "d:/ymir work/ui/game/affshower/50826.tga"]
		d[chr.AFFECT_BLEND_POTION_7] = [localeInfo.Get("TOOLTIP_AFFECT_BLEND_POTION_7"), "d:/ymir work/ui/game/affshower/50831.tga"]
		d[chr.AFFECT_ENERGY] = [localeInfo.Get("TOOLTIP_AFFECT_ENERGY"), "d:/ymir work/ui/game/affshower/energy.tga"]
		d[chr.AFFECT_DRAGON_GOD_1] = [localeInfo.Get("TOOLTIP_AFFECT_DRAGON_GOD_1"), "d:/ymir work/ui/game/affshower/71027.tga"]
		d[chr.AFFECT_DRAGON_GOD_2] = [localeInfo.Get("TOOLTIP_AFFECT_DRAGON_GOD_2"), "d:/ymir work/ui/game/affshower/71028.tga"]
		d[chr.AFFECT_DRAGON_GOD_3] = [localeInfo.Get("TOOLTIP_AFFECT_DRAGON_GOD_3"), "d:/ymir work/ui/game/affshower/71029.tga"]
		d[chr.AFFECT_DRAGON_GOD_4] = [localeInfo.Get("TOOLTIP_AFFECT_DRAGON_GOD_4"), "d:/ymir work/ui/game/affshower/71030.tga"]
		d[chr.AFFECT_CRITICAL] = [localeInfo.Get("TOOLTIP_AFFECT_CRITICAL"), "d:/ymir work/ui/game/affshower/71044.tga"]
		d[chr.AFFECT_PENETRATE] = [localeInfo.Get("TOOLTIP_AFFECT_PENETRATE"), "d:/ymir work/ui/game/affshower/71045.tga"]
		d[chr.AFFECT_ATTACK_SPEED] = [localeInfo.Get("TOOLTIP_AFFECT_ATTACK_SPEED"), "d:/ymir work/ui/game/affshower/27102.tga"]
		d[chr.AFFECT_MOVE_SPEED] = [localeInfo.Get("TOOLTIP_AFFECT_MOVE_SPEED"), "d:/ymir work/ui/game/affshower/27105.tga"]
		d[chr.AFFECT_WIND_SHOES] = [localeInfo.Get("TOOLTIP_AFFECT_WIND_SHOES"), "d:/ymir work/ui/game/affshower/72701.tga"]
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		d[chr.NEW_AFFECT_PREMIUM_PRIVATE_SHOP] = [localeInfo.Get("TOOLTIP_AFFECT_PREMIUM_PRIVATE_SHOP"), "d:/ymir work/ui/skill/common/affect/premium_private_shop.sub"]
	if app.ENABLE_MULTIFARM_BLOCK:
		d[chr.NEW_AFFECT_MULTI_FARM] = [localeInfo.Get("MULTI_FARM_PREMIUM_EFFECT"), "d:/ymir work/ui/game/farm/can_farm_premimum.tga"]
	if app.ENABLE_WORLD_BOSS_EVENT:
		d[chr.NEW_AFFECT_WORLD_BOSS_REWARD] = [localeInfo.Get("TOOLTIP_AFFECT_WORLD_BOSS_REWARD"), "d:/ymir work/ui/skill/common/affect/world_boss_reward_buff.sub"]
		d[chr.NEW_AFFECT_WORLD_BOSS_DAILY_REWARD] = [localeInfo.Get("TOOLTIP_AFFECT_WORLD_BOSS_DAILY_REWARD"), "d:/ymir work/ui/skill/common/affect/world_boss_reward_buff.sub"]
	AFFECT_DATA_DICT = d


# uiaffectshower.py:569 __init__
func _init() -> void:
	super._init()
	_build_affect_data_dict()
	serverPlayTime = 0
	clientPlayTime = 0
	lastUpdateTime = 0
	affectImageDict = {}
	if app.ENABLE_CONQUEROR_LEVEL:
		sungmaImage = null
	if app.ENABLE_MULTIFARM_BLOCK:
		multiFarmBlockDialog = null
		farmStatusImage = null
	horseImage = null
	lovePointImage = null
	autoPotionImageHP = AutoPotionImage.new()
	autoPotionImageSP = AutoPotionImage.new()
	SetPosition(7, 10)
	Show()
	if app.__NEW_SET_BONUS__:
		setBonusImage = NewSetBonus.new(self)


# uiaffectshower.py:594 CheckSetBonus
func CheckSetBonus():
	if setBonusImage == null:
		return
	if setBonusImage.IsCanShow():
		setBonusImage.Show()
	else:
		setBonusImage.Hide()


# uiaffectshower.py:601 ClearAllAffects
func ClearAllAffects():
	horseImage = null
	lovePointImage = null
	if app.__NEW_SET_BONUS__:
		setBonusImage = null
	affectImageDict = {}
	if app.ENABLE_CONQUEROR_LEVEL:
		sungmaImage = null
	if app.ENABLE_MULTIFARM_BLOCK:
		multiFarmBlockDialog = null
		farmStatusImage = null
	__ArrangeImageList()


# uiaffectshower.py:614 ClearAffects
func ClearAffects():
	living_affectImageDict = {}
	for key in affectImageDict:
		var image = affectImageDict[key]
		if not image.IsSkillAffect():
			living_affectImageDict[key] = image
	affectImageDict = living_affectImageDict
	__ArrangeImageList()


# uiaffectshower.py:622 BINARY_NEW_AddAffect
func BINARY_NEW_AddAffect(pType, pointIdx, value, duration):
	if app.ENABLE_AFFECT_RENEWAL:
		if pType < 500 and\
			pType != chr.AFFECT_BLEND_POTION_1 and\
			pType != chr.AFFECT_BLEND_POTION_2 and\
			pType != chr.AFFECT_BLEND_POTION_3 and\
			pType != chr.AFFECT_BLEND_POTION_4 and\
			pType != chr.AFFECT_BLEND_POTION_5 and\
			pType != chr.AFFECT_BLEND_POTION_6 and\
			pType != chr.AFFECT_BLEND_POTION_7 and\
			pType != chr.AFFECT_ENERGY and\
			pType != chr.AFFECT_DRAGON_GOD_1 and\
			pType != chr.AFFECT_DRAGON_GOD_2 and\
			pType != chr.AFFECT_DRAGON_GOD_3 and\
			pType != chr.AFFECT_DRAGON_GOD_4 and\
			pType != chr.AFFECT_CRITICAL and\
			pType != chr.AFFECT_PENETRATE and\
			pType != chr.AFFECT_ATTACK_SPEED and\
			pType != chr.AFFECT_MOVE_SPEED and\
			pType != chr.AFFECT_WIND_SHOES:
			return
	else:
		if pType < 500:
			return

	var affect
	if pType == chr.NEW_AFFECT_MALL:
		affect = MALL_DESC_IDX_START + pointIdx
	elif pType == 531:
		affect = BLEND_IDX_START + pointIdx
	elif pType == 516:
		affect = WATER_IDX_START + pointIdx
	else:
		affect = pType

	if affectImageDict.has(affect):
		return
	if not AFFECT_DATA_DICT.has(affect):
		return

	if affect == chr.NEW_AFFECT_NO_DEATH_PENALTY or\
		affect == chr.NEW_AFFECT_SKILL_BOOK_BONUS or\
		affect == chr.NEW_AFFECT_AUTO_SP_RECOVERY or\
		affect == chr.NEW_AFFECT_AUTO_HP_RECOVERY or\
		affect == chr.NEW_AFFECT_SKILL_BOOK_NO_DELAY:
		duration = 0

	var affectData = AFFECT_DATA_DICT[affect]
	var description = affectData[0]
	var filename = affectData[1]

	if pointIdx == player.POINT_MALL_ITEMBONUS or pointIdx == player.POINT_MALL_GOLDBONUS:
		value = 1.0 + float(value) / 100.0

	if affect != chr.NEW_AFFECT_AUTO_SP_RECOVERY and affect != chr.NEW_AFFECT_AUTO_HP_RECOVERY:
		if description is Callable:
			description = description.call(float(value))
		elif description is String and "%" in description:
			description = description % float(value)

	var image = AffectImage.new()
	image.SetParent(self)
	image.LoadImage(filename)
	image.SetDescription(description)
	image.SetDuration(duration)
	image.SetAffect(affect)
	if affect == chr.NEW_AFFECT_EXP_BONUS_EURO_FREE or\
		affect == chr.NEW_AFFECT_EXP_BONUS_EURO_FREE_UNDER_15 or\
		INFINITE_AFFECT_DURATION < duration:
		image.SetClock(false)
		image.UpdateDescription()
	elif affect == chr.NEW_AFFECT_AUTO_SP_RECOVERY or affect == chr.NEW_AFFECT_AUTO_HP_RECOVERY:
		image.UpdateAutoPotionDescription()
	else:
		image.UpdateDescription()

	image.SetScale(0.9, 0.9)
	image.SetSkillAffectFlag(false)
	image.Show()
	affectImageDict[affect] = image
	__ArrangeImageList()

	if app.RENEWAL_PICKUP_AFFECT:
		if affect == chr.NEW_AFFECT_PICKUP_ENABLE or affect == chr.NEW_AFFECT_PICKUP_DEACTIVE:
			image.SetEvent(Callable(self, "__OnClickPickup"), "mouse_click", affect)


# uiaffectshower.py:750 OnChangePickup
func OnChangePickup(answer):
	if pickupQuestionDialog == null:
		return
	if answer:
		net.SendChatPacket("/pickup_affect")
	pickupQuestionDialog.Close()
	pickupQuestionDialog = null


# uiaffectshower.py:758 __OnClickPickup
func __OnClickPickup(_emptyArg, affect):
	if pickupQuestionDialog != null:
		pickupQuestionDialog.Close()
	var dlg = uiCommon.QuestionDialog.new()
	if affect == chr.NEW_AFFECT_PICKUP_ENABLE:
		dlg.SetText(localeInfo.Get("PICKUP_DEACTIVE_DIALOG"))
	elif affect == chr.NEW_AFFECT_PICKUP_DEACTIVE:
		dlg.SetText(localeInfo.Get("PICKUP_ACTIVE_DIALOG"))
	dlg.SetAcceptEvent(Callable(self, "OnChangePickup").bind(true))
	dlg.SetCancelEvent(Callable(self, "OnChangePickup").bind(false))
	dlg.Open()
	pickupQuestionDialog = dlg


# uiaffectshower.py:776 BINARY_NEW_RemoveAffect
func BINARY_NEW_RemoveAffect(pType, pointIdx):
	var affect
	if pType == chr.NEW_AFFECT_MALL:
		affect = MALL_DESC_IDX_START + pointIdx
	elif pType == 531:
		affect = BLEND_IDX_START + pointIdx
	elif pType == 516:
		affect = WATER_IDX_START + pointIdx
	else:
		affect = pType
	__RemoveAffect(affect)
	__ArrangeImageList()


# uiaffectshower.py:790 SetAffect
func SetAffect(affect):
	__AppendAffect(affect)
	__ArrangeImageList()


# uiaffectshower.py:794 ResetAffect
func ResetAffect(affect):
	__RemoveAffect(affect)
	__ArrangeImageList()


# uiaffectshower.py:798 SetLoverInfo
func SetLoverInfo(pName, lovePoint):
	var image = LovePointImage.new()
	image.SetParent(self)
	image.SetLoverInfo(pName, lovePoint)
	lovePointImage = image
	__ArrangeImageList()


# uiaffectshower.py:807 SetMultiFarmPlayer
func SetMultiFarmPlayer(playerName):
	if farmStatusImage != null:
		farmStatusImage.players.append(playerName)


# uiaffectshower.py:811 __OnClickMultiFarm
func __OnClickMultiFarm(_emptyArg):
	var dlg = uiCommon.QuestionDialog.new()
	if farmStatusImage.multiFarmStatus:
		dlg.SetText(localeInfo.Get("MULTI_FARM_DEACTIVE_TEXT"))
	else:
		dlg.SetText(localeInfo.Get("MULTI_FARM_ACTIVE_TEXT"))
	dlg.SetAcceptEvent(Callable(self, "OnCloseMultiFarm").bind(true))
	dlg.SetCancelEvent(Callable(self, "OnCloseMultiFarm").bind(false))
	dlg.Open()
	multiFarmBlockDialog = dlg


# uiaffectshower.py:822 OnCloseMultiFarm
func OnCloseMultiFarm(answer):
	if multiFarmBlockDialog == null:
		return
	if answer:
		net.SendChatPacket("/multi_farm")
	multiFarmBlockDialog.Close()
	multiFarmBlockDialog = null


# uiaffectshower.py:830 SetMultiFarmInfo
func SetMultiFarmInfo(farmStatus):
	var image = MultiFarmImage.new()
	image.SetParent(self)
	image.SetMultiFarmInfo(farmStatus)
	image.SetEvent(Callable(self, "__OnClickMultiFarm"), "mouse_click")
	image.Show()
	farmStatusImage = image
	__ArrangeImageList()


# uiaffectshower.py:841 ShowLoverState
func ShowLoverState():
	if lovePointImage != null:
		lovePointImage.Show()
		__ArrangeImageList()


# uiaffectshower.py:846 HideLoverState
func HideLoverState():
	if lovePointImage != null:
		lovePointImage.Hide()
		__ArrangeImageList()


# uiaffectshower.py:851 ClearLoverState
func ClearLoverState():
	lovePointImage = null
	__ArrangeImageList()


# uiaffectshower.py:855 OnUpdateLovePoint
func OnUpdateLovePoint(lovePoint):
	if lovePointImage != null:
		lovePointImage.OnUpdateLovePoint(lovePoint)


# uiaffectshower.py:859 SetHorseState
func SetHorseState(level, health, battery):
	if level == 0:
		horseImage = null
	else:
		var image = HorseImage.new()
		image.SetParent(self)
		image.SetState(level, health, battery)
		image.Show()
		horseImage = image
		__ArrangeImageList()


# uiaffectshower.py:871 SetPlayTime
func SetPlayTime(playTime):
	serverPlayTime = playTime
	clientPlayTime = app.GetTime()


# uiaffectshower.py:885 SetSungMaAffectImage
func SetSungMaAffectImage(pStr, pHp, pMove, pImmune):
	var image = SungMaAffectImage.new(pStr, pHp, pMove, pImmune)
	image.SetParent(self)
	image.SetSungmaValue(pStr, pHp, pMove, pImmune)
	image.Show()
	sungmaImage = image
	__ArrangeImageList()


# uiaffectshower.py:894 __AppendAffect
func __AppendAffect(affect):
	if affectImageDict.has(affect):
		return
	if not AFFECT_DATA_DICT.has(affect):
		return

	var affectData = AFFECT_DATA_DICT[affect]
	var aName = affectData[0]
	var filename = affectData[1]

	var skillIndex = player.AffectIndexToSkillIndex(affect)
	if 0 != skillIndex:
		aName = skill.GetSkillName(skillIndex)

	var image = AffectImage.new()
	image.SetParent(self)
	if (skillIndex >= 94 and skillIndex <= 96) or skillIndex == 110 or skillIndex == 111:
		image.SetSkillAffectFlag(false)
	else:
		image.SetSkillAffectFlag(true)

	image.LoadImage(filename)
	image.SetToolTipText(aName, 0, 40)
	image.SetScale(0.9, 0.9)
	image.Show()
	affectImageDict[affect] = image


# uiaffectshower.py:928 __RemoveAffect
func __RemoveAffect(affect):
	if not affectImageDict.has(affect):
		return
	affectImageDict.erase(affect)
	__ArrangeImageList()


# uiaffectshower.py:946 __ArrangeImageList
func __ArrangeImageList():
	var xPos = 0
	var yPos = 0
	var xMax = 0
	var countRow = 0

	if app.ENABLE_MULTIFARM_BLOCK:
		if setBonusImage != null and setBonusImage.IsShow():
			setBonusImage.SetPosition(xPos, 0)
			xPos += IMAGE_STEP

	if lovePointImage != null and lovePointImage.IsShow():
		lovePointImage.SetPosition(xPos, yPos)
		xPos += IMAGE_STEP
		countRow += 1

	if app.ENABLE_MULTIFARM_BLOCK:
		if farmStatusImage != null and farmStatusImage.IsShow():
			farmStatusImage.SetPosition(xPos, 0)
			xPos += IMAGE_STEP

	if horseImage != null:
		horseImage.SetPosition(xPos, yPos)
		xPos += IMAGE_STEP
		countRow += 1

	if app.ENABLE_CONQUEROR_LEVEL:
		if sungmaImage != null:
			sungmaImage.SetPosition(xPos, 0)
			xPos += IMAGE_STEP
			countRow += 1

	for image in affectImageDict.values():
		image.SetPosition(xPos, yPos)
		xPos += IMAGE_STEP
		countRow += 1
		if xMax < xPos:
			xMax = xPos
		if countRow == 10:
			xPos = 0
			yPos += IMAGE_STEP
			countRow = 0

	SetSize(xMax, yPos + 26)


# uiaffectshower.py:999 OnUpdate
func OnUpdate():
	if app.GetGlobalTime() - lastUpdateTime > 500:
		lastUpdateTime = app.GetGlobalTime()
		for image in affectImageDict.values():
			if image.GetAffect() == chr.NEW_AFFECT_AUTO_HP_RECOVERY or image.GetAffect() == chr.NEW_AFFECT_AUTO_SP_RECOVERY:
				image.UpdateAutoPotionDescription()
				continue
			if not image.IsSkillAffect():
				image.UpdateDescription()
