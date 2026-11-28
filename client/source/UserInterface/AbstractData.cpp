#include "StdAfx.h"
#include "AbstractData.h"
#include <vector>

static const DWORD GUILD_SKILL_DRAGONBLOOD = CRaceMotionData::NAME_SKILL + 101;
static const DWORD GUILD_SKILL_DRAGONBLESS = CRaceMotionData::NAME_SKILL + 102;
static const DWORD GUILD_SKILL_BLESSARMOR = CRaceMotionData::NAME_SKILL + 103;
static const DWORD GUILD_SKILL_SPPEDUP = CRaceMotionData::NAME_SKILL + 104;
static const DWORD GUILD_SKILL_DRAGONWRATH = CRaceMotionData::NAME_SKILL + 105;
static const DWORD GUILD_SKILL_MAGICUP = CRaceMotionData::NAME_SKILL + 106;
static const DWORD HORSE_SKILL_WILDATTACK = CRaceMotionData::NAME_SKILL + 121;
static const DWORD HORSE_SKILL_CHARGE = CRaceMotionData::NAME_SKILL + 122;
static const DWORD HORSE_SKILL_SPLASH = CRaceMotionData::NAME_SKILL + 123;

const bool AbstractData::LoadMainData()
{
/*
	Basic values.
*/
	CInstanceBase& IBase = CInstanceBase();
	CFlyingManager& FlyMgr = CFlyingManager::Instance();
	CRaceManager& RaceManager = CRaceManager::Instance();

	static const std::vector<TEffect> m_vecEffectData =
	{
		{ IBase.EFFECT_DUST, "", "d:/ymir work/effect/etc/dust/dust.mse" } ,
		{ IBase.EFFECT_HORSE_DUST, "", "d:/ymir work/effect/etc/dust/running_dust.mse" },
		{ IBase.EFFECT_HIT, "", "d:/ymir work/effect/hit/blow_1/blow_1_low.mse" },

		{ IBase.EFFECT_HPUP_RED, "", "d:/ymir work/effect/etc/recuperation/drugup_red.mse" },
		{ IBase.EFFECT_SPUP_BLUE, "", "d:/ymir work/effect/etc/recuperation/drugup_blue.mse" },
		{ IBase.EFFECT_SPEEDUP_GREEN, "", "d:/ymir work/effect/etc/recuperation/drugup_green.mse" },
		{ IBase.EFFECT_DXUP_PURPLE, "", "d:/ymir work/effect/etc/recuperation/drugup_purple.mse" },

		{ IBase.EFFECT_AUTO_HPUP, "", "d:/ymir work/effect/etc/recuperation/autodrugup_red.mse" },
		{ IBase.EFFECT_AUTO_SPUP, "", "d:/ymir work/effect/etc/recuperation/autodrugup_blue.mse" },

		{ IBase.EFFECT_RAMADAN_RING_EQUIP, "", "d:/ymir work/effect/etc/buff/buff_item1.mse" },

		{ IBase.EFFECT_HALLOWEEN_CANDY_EQUIP, "", "d:/ymir work/effect/etc/buff/buff_item2.mse" },

		{ IBase.EFFECT_HAPPINESS_RING_EQUIP, "", "d:/ymir work/effect/etc/buff/buff_item3.mse" },

		{ IBase.EFFECT_LOVE_PENDANT_EQUIP, "", "d:/ymir work/effect/etc/buff/buff_item4.mse" },

#ifdef ENABLE_SASH_SYSTEM
		{ IBase.EFFECT_SASH_SUCCEDED, "", "d:/ymir work/effect/etc/buff/buff_item6.mse" },
		{ IBase.EFFECT_SASH_EQUIP, "", "d:/ymir work/effect/etc/buff/buff_item7.mse" },
#endif

		{ IBase.EFFECT_PENETRATE, "Bip01", "d:/ymir work/effect/hit/gwantong.mse" },
		//chrmgr.RegisterCacheEffect(chrmgr.EFFECT_BLOCK, {"", "d:/ymir work/effect/etc/" },
		//chrmgr.RegisterCacheEffect(chrmgr.EFFECT_DODGE, {"", "d:/ymir work/effect/etc/" },
		{ IBase.EFFECT_FIRECRACKER, "", "d:/ymir work/effect/etc/firecracker/newyear_firecracker.mse" },
		{ IBase.EFFECT_SPIN_TOP, "", "d:/ymir work/effect/etc/firecracker/paing_i.mse" },
		{ IBase.EFFECT_SELECT, "", "d:/ymir work/effect/etc/click/click_select.mse" },
		{ IBase.EFFECT_TARGET, "", "d:/ymir work/effect/etc/click/click_glow_select.mse" },
		{ IBase.EFFECT_STUN, "Bip01 Head", "d:/ymir work/effect/etc/stun/stun.mse" },
		{ IBase.EFFECT_CRITICAL, "Bip01 R Hand", "d:/ymir work/effect/hit/critical.mse" },


		{ IBase.EFFECT_DAMAGE_TARGET, "", "d:/ymir work/effect/affect/damagevalue/target.mse" },
		{ IBase.EFFECT_DAMAGE_NOT_TARGET, "", "d:/ymir work/effect/affect/damagevalue/nontarget.mse" },
		{ IBase.EFFECT_DAMAGE_SELFDAMAGE, "", "d:/ymir work/effect/affect/damagevalue/damage.mse" },
		{ IBase.EFFECT_DAMAGE_SELFDAMAGE2, "", "d:/ymir work/effect/affect/damagevalue/damage_1.mse" },
		{ IBase.EFFECT_DAMAGE_POISON, "", "d:/ymir work/effect/affect/damagevalue/poison.mse" },
		{ IBase.EFFECT_DAMAGE_MISS, "", "d:/ymir work/effect/affect/damagevalue/miss.mse" },
		{ IBase.EFFECT_DAMAGE_TARGETMISS, "", "d:/ymir work/effect/affect/damagevalue/target_miss.mse" },

		{ IBase.EFFECT_LEVELUP_ON_14_FOR_GERMANY, "","season1/effect/paymessage_warning.mse" },
		{ IBase.EFFECT_LEVELUP_UNDER_15_FOR_GERMANY, "", "season1/effect/paymessage_decide.mse"  },

		{ IBase.EFFECT_PERCENT_DAMAGE1, "", "d:/ymir work/effect/hit/percent_damage1.mse" },
		{ IBase.EFFECT_PERCENT_DAMAGE2, "", "d:/ymir work/effect/hit/percent_damage2.mse" },
		{ IBase.EFFECT_PERCENT_DAMAGE3, "", "d:/ymir work/effect/hit/percent_damage3.mse" },
	};


	static std::vector<TSRaceData> RaceData =
	{
		{ RACE_WARRIOR_W,		"warrior_w.msm",			"d:/ymir work/pc2/warrior/intro/" },
		{ RACE_WARRIOR_M,		"warrior_m.msm",			"d:/ymir work/pc/warrior/intro/" },
		{ RACE_ASSASSIN_W,		"assassin_w.msm",			"d:/ymir work/pc/assassin/intro/" },
		{ RACE_ASSASSIN_M,		"assassin_m.msm",			"d:/ymir work/pc2/assassin/intro/" },
		{ RACE_SURA_W,			"sura_w.msm",				"d:/ymir work/pc2/sura/intro/" },
		{ RACE_SURA_M,			"sura_m.msm",				"d:/ymir work/pc/sura/intro/" },
		{ RACE_SHAMAN_W,		"shaman_w.msm",				"d:/ymir work/pc/shaman/intro/" },
		{ RACE_SHAMAN_M,		"shaman_m.msm",				"d:/ymir work/pc2/shaman/intro/" },
	};

	std::vector<TSIntroMotions> IntroMotions =
	{
		{ CRaceMotionData::NAME_INTRO_WAIT, "wait.msa", 0 },
		{ CRaceMotionData::NAME_INTRO_SELECTED, "selected.msa", 0 },
		{ CRaceMotionData::NAME_INTRO_NOT_SELECTED, "not_selected.msa", 0 },
	};

//Create the Races
	char szFileName[FILE_MAX_NUM];
	for (auto& it : RaceData)
	{
		RaceManager.CreateRace(it.dwRace);
		RaceManager.SelectRace(it.dwRace);

		CRaceData* rcData = RaceManager.GetSelectedRaceDataPointer();
		if (!rcData)
			return false;

		if (!rcData->LoadRaceData(it.MSMFile))
		{
			return false;
		}

		rcData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
		for (const auto& it2 : IntroMotions)
		{
			snprintf(szFileName, sizeof(szFileName), "%s%s", it.IntroMotion, it2.MotionFileName);
			rcData->RegisterMotionData(CRaceMotionData::MODE_GENERAL, it2.MotionIndex, szFileName, it2.Percentage);
		}
	}

	for (const auto& it : m_vecEffectData)
	{
		IBase.RegisterEffect(it.uiType, it.stBone, it.stEffect, true);
	}

//Initialization of Fly Effects
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_EXP,				CFlyingManager::INDEX_FLY_TYPE_NORMAL,			"d:/ymir work/effect/etc/gathering/ga_piece_yellow_small2.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_HP_MEDIUM,		CFlyingManager::INDEX_FLY_TYPE_NORMAL,			"d:/ymir work/effect/etc/gathering/ga_piece_red_small.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_HP_BIG,			CFlyingManager::INDEX_FLY_TYPE_NORMAL,			"d:/ymir work/effect/etc/gathering/ga_piece_red_big.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_SP_SMALL,			CFlyingManager::INDEX_FLY_TYPE_NORMAL,			"d:/ymir work/effect/etc/gathering/ga_piece_blue_warrior_small.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_SP_MEDIUM,		CFlyingManager::INDEX_FLY_TYPE_NORMAL,			"d:/ymir work/effect/etc/gathering/ga_piece_blue_small.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_SP_BIG,			CFlyingManager::INDEX_FLY_TYPE_NORMAL,			"d:/ymir work/effect/etc/gathering/ga_piece_blue_big.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_FIREWORK1,		CFlyingManager::INDEX_FLY_TYPE_FIRE_CRACKER,	"d:/ymir work/effect/etc/firecracker/firecracker_1.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_FIREWORK2,		CFlyingManager::INDEX_FLY_TYPE_FIRE_CRACKER,	"d:/ymir work/effect/etc/firecracker/firecracker_2.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_FIREWORK3,		CFlyingManager::INDEX_FLY_TYPE_FIRE_CRACKER,	"d:/ymir work/effect/etc/firecracker/firecracker_3.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_FIREWORK4,		CFlyingManager::INDEX_FLY_TYPE_FIRE_CRACKER,	"d:/ymir work/effect/etc/firecracker/firecracker_4.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_FIREWORK5,		CFlyingManager::INDEX_FLY_TYPE_FIRE_CRACKER,	"d:/ymir work/effect/etc/firecracker/firecracker_5.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_FIREWORK6,		CFlyingManager::INDEX_FLY_TYPE_FIRE_CRACKER,	"d:/ymir work/effect/etc/firecracker/firecracker_6.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_FIREWORK_XMAS,	CFlyingManager::INDEX_FLY_TYPE_FIRE_CRACKER,	"d:/ymir work/effect/etc/firecracker/firecracker_xmas.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_CHAIN_LIGHTNING,	CFlyingManager::INDEX_FLY_TYPE_NORMAL,			"d:/ymir work/pc/shaman/effect/pokroe.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_HP_SMALL,			CFlyingManager::INDEX_FLY_TYPE_NORMAL,			"d:/ymir work/effect/etc/gathering/ga_piece_red_smallest.msf");
	FlyMgr.RegisterIndexedFlyData(CFlyingManager::FLY_SKILL_MUYEONG,	CFlyingManager::INDEX_FLY_TYPE_AUTO_FIRE,		"d:/ymir work/pc/sura/effect/muyeong_fly.msf");

	//Initialization of Emoticon strings
	CPythonNetworkStream& gPythonNetworkStream = CPythonNetworkStream::Instance();
	std::string EmoticonStr = "d:/ymir work/effect/etc/emoticon/";
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 0, "", ((EmoticonStr + "sweat.mse").c_str()), true);
	gPythonNetworkStream.RegisterEmoticonString("(sweat)");
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 1, "", (EmoticonStr + "money.mse").c_str(), true);
	gPythonNetworkStream.RegisterEmoticonString("(money)");
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 2, "", (EmoticonStr + "happy.mse").c_str(), true);
	gPythonNetworkStream.RegisterEmoticonString("(happy)");
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 3, "", (EmoticonStr + "love_s.mse").c_str(), true);
	gPythonNetworkStream.RegisterEmoticonString("(good)");
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 4, "", (EmoticonStr + "love_l.mse").c_str(), true);
	gPythonNetworkStream.RegisterEmoticonString("(love)");
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 5, "", (EmoticonStr + "angry.mse").c_str(), true);
	gPythonNetworkStream.RegisterEmoticonString("(angry)");
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 6, "", (EmoticonStr + "aha.mse").c_str(), true);
	gPythonNetworkStream.RegisterEmoticonString("(aha)");
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 7, "", (EmoticonStr + "gloom.mse").c_str(), true);
	gPythonNetworkStream.RegisterEmoticonString("(gloom)");
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 8, "", (EmoticonStr + "sorry.mse").c_str(), true);
	gPythonNetworkStream.RegisterEmoticonString("(sorry)");
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 9, "", (EmoticonStr + "!_mix_back.mse").c_str(), true);
	gPythonNetworkStream.RegisterEmoticonString("(!)");
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 10, "", (EmoticonStr + "question.mse").c_str(), true);
	gPythonNetworkStream.RegisterEmoticonString("(question)");
	IBase.RegisterEffect(CInstanceBase::EFFECT_EMOTICON + 11, "", (EmoticonStr + "fish.mse").c_str(), true);
	gPythonNetworkStream.RegisterEmoticonString("(fish)");
	return true;
}

const bool AbstractData::LoadActions(char stFolder[FILE_MAX_NUM])
{
	CRaceManager& RaceManager = CRaceManager::Instance();

	CRaceData* rcData = RaceManager.GetSelectedRaceDataPointer();
	if (!rcData)
		return false;

	std::vector<TSIntroMotions> RegiActions =
	{
		{ CRaceMotionData::NAME_CLAP, "clap.msa", 0 },
		{ CRaceMotionData::NAME_CHEERS_1, "cheers_1.msa", 0 },
		{ CRaceMotionData::NAME_CHEERS_2, "cheers_2.msa", 0 },
		{ CRaceMotionData::NAME_DANCE_1, "dance_1.msa", 0 },
		{ CRaceMotionData::NAME_DANCE_2, "dance_2.msa", 0 },
		{ CRaceMotionData::NAME_DANCE_3, "dance_3.msa", 0 },
		{ CRaceMotionData::NAME_DANCE_4, "dance_4.msa", 0 },
		{ CRaceMotionData::NAME_DANCE_5, "dance_5.msa", 0 },
		{ CRaceMotionData::NAME_DANCE_6, "dance_6.msa", 0 },
		{ CRaceMotionData::NAME_CONGRATULATION, "congratulation.msa", 0 },
		{ CRaceMotionData::NAME_FORGIVE, "forgive.msa", 0 },
		{ CRaceMotionData::NAME_ANGRY, "angry.msa", 0 },
		{ CRaceMotionData::NAME_ATTRACTIVE, "attractive.msa", 0 },
		{ CRaceMotionData::NAME_SAD, "sad.msa", 0 },
		{ CRaceMotionData::NAME_SHY, "shy.msa", 0 },
		{ CRaceMotionData::NAME_CHEERUP, "cheerup.msa", 0 },
		{ CRaceMotionData::NAME_BANTER, "banter.msa", 0 },
		{ CRaceMotionData::NAME_JOY, "joy.msa", 0 },
		{ CRaceMotionData::NAME_FRENCH_KISS_WITH_WARRIOR, "french_kiss_with_warrior.msa", 0 },
		{ CRaceMotionData::NAME_FRENCH_KISS_WITH_ASSASSIN, "french_kiss_with_assassin.msa", 0 },
		{ CRaceMotionData::NAME_FRENCH_KISS_WITH_SURA, "french_kiss_with_sura.msa", 0 },
		{ CRaceMotionData::NAME_FRENCH_KISS_WITH_SHAMAN, "french_kiss_with_shaman.msa", 0 },
		{ CRaceMotionData::NAME_KISS_WITH_WARRIOR, "kiss_with_warrior.msa", 0 },
		{ CRaceMotionData::NAME_KISS_WITH_ASSASSIN, "kiss_with_assassin.msa", 0 },
		{ CRaceMotionData::NAME_KISS_WITH_SURA, "kiss_with_sura.msa", 0 },
		{ CRaceMotionData::NAME_KISS_WITH_SHAMAN, "kiss_with_shaman.msa", 0 },
		{ CRaceMotionData::NAME_SLAP_HIT_WITH_WARRIOR, "slap_hit.msa", 0 },
		{ CRaceMotionData::NAME_SLAP_HIT_WITH_ASSASSIN, "slap_hit.msa", 0 },
		{ CRaceMotionData::NAME_SLAP_HIT_WITH_SURA, "slap_hit.msa", 0 },
		{ CRaceMotionData::NAME_SLAP_HIT_WITH_SHAMAN, "slap_hit.msa", 0 },
		{ CRaceMotionData::NAME_SLAP_HURT_WITH_WARRIOR, "slap_hurt.msa", 0 },
		{ CRaceMotionData::NAME_SLAP_HURT_WITH_ASSASSIN, "slap_hurt.msa", 0 },
		{ CRaceMotionData::NAME_SLAP_HURT_WITH_SURA, "slap_hurt.msa", 0 },
		{ CRaceMotionData::NAME_SLAP_HURT_WITH_SHAMAN, "slap_hurt.msa", 0 }
	};

	char szFileName[FILE_MAX_NUM];
	rcData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const auto& it : RegiActions)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "action/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_GENERAL, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->RegisterMotionMode(CRaceMotionData::MODE_WEDDING_DRESS);
	for (const auto& it : RegiActions)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "action/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_WEDDING_DRESS, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<SIntroMotion> WeddingDress =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 0 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "walk.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_WEDDING_DRESS);
	for (const auto& it : WeddingDress)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "wedding/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_WEDDING_DRESS, it.MotionIndex, szFileName, it.Percentage);
	}

	return true;
}

const bool AbstractData::LoadGeneralMotions(char stFolder[FILE_MAX_NUM])
{
/*
	Initialization of General Motions
*/
	CRaceManager& RaceManager = CRaceManager::Instance();
	CRaceData* rcData = RaceManager.GetSelectedRaceDataPointer();

	if (!rcData)
		return false;

	std::vector<TSIntroMotions> GeneralMotions =
	{
		{ CRaceMotionData::NAME_WAIT,				"wait.msa", 0 },
		{ CRaceMotionData::NAME_WALK,				"walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN,				"run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE,				"damage.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE,				"damage_1.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK,		"damage_2.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK,		"damage_3.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_FLYING,		"damage_flying.msa", 0 },
		{ CRaceMotionData::NAME_STAND_UP,			"falling_stand.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE_FLYING_BACK, "back_damage_flying.msa", 0 },
		{ CRaceMotionData::NAME_STAND_UP_BACK,		"back_falling_stand.msa", 0 },
		{ CRaceMotionData::NAME_DEAD,				"dead.msa", 0 },
		{ CRaceMotionData::NAME_DIG,				"dig.msa", 0 },
	};

	char szFileName[FILE_MAX_NUM];
	rcData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const auto& it : GeneralMotions)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "general/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_GENERAL, it.MotionIndex, szFileName, it.Percentage);
	}

	return true;
}

const bool AbstractData::LoadPlayableWarrior(DWORD dwRace, char stFolder[FILE_MAX_NUM])
{
	CRaceManager& RaceManager = CRaceManager::Instance();
	RaceManager.SelectRace(dwRace);

	if (!LoadGeneralMotions(stFolder))
		return false;

	CRaceData* rcData = RaceManager.GetSelectedRaceDataPointer();
	if (!rcData)
		return false;

	if (!rcData->SetMotionRandomWeight(CRaceMotionData::MODE_GENERAL, CRaceMotionData::NAME_WAIT, 0, 70))
		return false;

	std::vector<TSIntroMotions> WarriorGeneral =
	{
		{ CRaceMotionData::NAME_WAIT,			"wait_1.msa", 30 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack.msa", 50 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack_1.msa", 50 },
	};

	char szFileName[FILE_MAX_NUM];
	rcData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const auto& it : WarriorGeneral)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "general/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_GENERAL, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> WarriorGuildSkills =
	{
		{ GUILD_SKILL_DRAGONBLOOD,		"guild_yongsinuipi.msa", 0 },
		{ GUILD_SKILL_DRAGONBLESS,		"guild_yongsinuichukbok.msa", 0 },
		{ GUILD_SKILL_BLESSARMOR,		"guild_seonghwigap.msa", 0 },
		{ GUILD_SKILL_SPPEDUP,			"guild_gasokhwa.msa", 0 },
		{ GUILD_SKILL_DRAGONWRATH,		"guild_yongsinuibunno.msa", 0 },
		{ GUILD_SKILL_MAGICUP,			"guild_jumunsul.msa", 0 },
	};

	std::vector<std::pair<BYTE, const char*>> WarriorBasicSkills =
	{
		//Usable skills
		{ 1,		"samyeon" },
		{ 2,		"palbang" },
		{ 3,		"jeongwi" },
		{ 4,		"geomgyeong" },
		{ 5,		"tanhwan" },
		{ 6,		"gihyeol" },
		{ 16,		"gigongcham" },
		{ 17,		"gyeoksan" },
		{ 18,		"daejin" },
		{ 19,		"cheongeun" },
		{ 20,		"geompung" },
		{ 21,		"noegeom" },
	};


	char ExtraName[4] = "";
	for (WORD i = 0; i < CPythonSkill::SKILL_EFFECT_COUNT; i++)
	{
		for (auto& it : WarriorBasicSkills)
		{
			TSIntroMotions motion;

			motion.MotionIndex = CRaceMotionData::NAME_SKILL + (i * CPythonSkill::SKILL_GRADEGAP) + it.first;
			motion.Percentage = 0;

			if (i > 0)
				snprintf(ExtraName, sizeof(ExtraName), "_%d", i + 1);
			else
				snprintf(ExtraName, sizeof(ExtraName), "");

			snprintf(motion.MotionFileName, sizeof(motion.MotionFileName), "%s%s.msa", it.second, ExtraName);
			WarriorGuildSkills.push_back(motion);
		}
	}

	rcData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const auto& it : WarriorGuildSkills)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "skill/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_GENERAL, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_GENERAL, COMBO_TYPE_1, 1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_GENERAL, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	LoadActions(stFolder);

	std::vector<TSIntroMotions> MotionSwordMode =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 50 },
		{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 50 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE, "damage_1.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_2.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_3.msa", 50 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_4, "combo_04.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_5, "combo_05.msa" , 0},
		{ CRaceMotionData::NAME_COMBO_ATTACK_6, "combo_06.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_7, "combo_07.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_ONEHAND_SWORD);
	for (const auto& it : MotionSwordMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "onehand_sword/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_ONEHAND_SWORD, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, 4);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_4);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, 5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_7);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, 6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_6, CRaceMotionData::NAME_COMBO_ATTACK_4);

	std::vector<TSIntroMotions> MotionTwoHandMode =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 70 },
		{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 30 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE, "damage_1.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_2.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_3.msa", 50 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_4, "combo_04.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_5, "combo_05.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_6, "combo_06.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_7, "combo_07.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_TWOHAND_SWORD);
	for (const auto& it : MotionTwoHandMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "twohand_sword/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_TWOHAND_SWORD, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_1, 4);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_4);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_2, 5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_7);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_3, 6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_TWOHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_6, CRaceMotionData::NAME_COMBO_ATTACK_4);

	std::vector<TSIntroMotions> MotionFishingMode =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 0 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_THROW, "throw.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_WAIT, "fishing_wait.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_STOP, "fishing_cancel.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_REACT, "fishing_react.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_CATCH, "fishing_catch.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_FAIL, "fishing_fail.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_FISHING);
	for (const auto& it : MotionFishingMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "fishing/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_FISHING, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> MotionHorseMode =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 90 },
		{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 9 },
		{ CRaceMotionData::NAME_WAIT, "wait_2.msa", 1 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage.msa", 0 },
		{ CRaceMotionData::NAME_DEAD, "dead.msa", 0 },
		{ HORSE_SKILL_CHARGE, "skill_charge.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE);
	for (const auto& it : MotionHorseMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> MotionHorseSwordMode =
	{
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
		{ HORSE_SKILL_SPLASH, "skill_splash.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD);
	for (const auto& it : MotionHorseSwordMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse_onehand_sword/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, 3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);

	std::vector<TSIntroMotions> MotionHorseTwoHandMode =
	{
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
		{ HORSE_SKILL_SPLASH, "skill_splash.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE_TWOHAND_SWORD);
	for (const auto& it : MotionHorseTwoHandMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse_twohand_sword/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE_TWOHAND_SWORD, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_HORSE_TWOHAND_SWORD, COMBO_TYPE_1, 3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_TWOHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_TWOHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_TWOHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterAttachingBoneName(CRaceData::PART_WEAPON, "equip_right_hand");
#ifdef ENABLE_SASH_SYSTEM
	rcData->RegisterAttachingBoneName(CRaceData::PART_SASH, "Bip01 Spine2");
#endif

	return true;
}

const bool AbstractData::LoadPlayableAssassin(DWORD dwRace, char stFolder[FILE_MAX_NUM])
{
	CRaceManager& RaceManager = CRaceManager::Instance();
	RaceManager.SelectRace(dwRace);

	if (!LoadGeneralMotions(stFolder))
		return false;

	CRaceData* rcData = RaceManager.GetSelectedRaceDataPointer();
	if (!rcData)
		return false;

	if (!rcData->SetMotionRandomWeight(CRaceMotionData::MODE_GENERAL, CRaceMotionData::NAME_WAIT, 0, 70))
		return false;

	std::vector<TSIntroMotions> AssassinMotionGeneral =
	{
		{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 30 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack.msa", 50 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack_1.msa", 50 },
	};

	char szFileName[FILE_MAX_NUM];
	rcData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const auto& it : AssassinMotionGeneral)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "general/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_GENERAL, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> AssassinMotionGuildSkill =
	{
		{ GUILD_SKILL_DRAGONBLOOD, "guild_yongsinuipi.msa", 0 },
		{ GUILD_SKILL_DRAGONBLESS, "guild_yongsinuichukbok.msa", 0 },
		{ GUILD_SKILL_BLESSARMOR, "guild_seonghwigap.msa", 0 },
		{ GUILD_SKILL_SPPEDUP, "guild_gasokhwa.msa", 0 },
		{ GUILD_SKILL_DRAGONWRATH, "guild_yongsinuibunno.msa", 0 },
		{ GUILD_SKILL_MAGICUP, "guild_jumunsul.msa", 0 },
	};

	std::vector<std::pair<BYTE, const char*>> AssassinMotionSkill =
	{
		//Usable skills
		{ 1,		"amseup" },
		{ 2,		"gungsin" },
		{ 3,		"charyun" },
		{ 4,		"eunhyeong" },
		{ 5,		"sangong" },
		{ 6,		"seomjeon" },
		{ 16,		"yeonsa" },
		{ 17,		"gwangyeok" },
		{ 18,		"hwajo" },
		{ 19,		"gyeonggong" },
		{ 20,		"dokgigung" },
		{ 21,		"seomgwang" },
	};

	char ExtraName[4] = "";
	for (WORD i = 0; i < CPythonSkill::SKILL_EFFECT_COUNT; i++)
	{
		for (auto& it : AssassinMotionSkill)
		{
			TSIntroMotions motion;

			motion.MotionIndex = CRaceMotionData::NAME_SKILL + (i * CPythonSkill::SKILL_GRADEGAP) + it.first;
			motion.Percentage = 0;

			if (i > 0)
				snprintf(ExtraName, sizeof(ExtraName), "_%d", i + 1);
			else
				snprintf(ExtraName, sizeof(ExtraName), "");

			snprintf(motion.MotionFileName, sizeof(motion.MotionFileName), "%s%s.msa", it.second, ExtraName);
			AssassinMotionGuildSkill.push_back(motion);
		}
	}

	rcData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const auto& it : AssassinMotionGuildSkill)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "skill/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_GENERAL, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_GENERAL, COMBO_TYPE_1, 1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_GENERAL, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	LoadActions(stFolder);

	std::vector<TSIntroMotions> AssassinMotionSwordMode =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 70 },
		{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 30 },
		{ CRaceMotionData::NAME_WALK, "walk.msa" , 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa" , 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE, "damage_1.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_2.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_3.msa", 50 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_4, "combo_04.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_5, "combo_05.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_6, "combo_06.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_7, "combo_07.msa" , 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_ONEHAND_SWORD);
	for (const auto& it : AssassinMotionSwordMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "onehand_sword/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_ONEHAND_SWORD, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, 4);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_4);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, 5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_7);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, 6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_6, CRaceMotionData::NAME_COMBO_ATTACK_4);

	std::vector<TSIntroMotions> AssassinMotionDaggerMode =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 70 },
		{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 30 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE, "damage_1.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_2.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_3.msa", 50 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_4, "combo_04.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_5, "combo_05.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_6, "combo_06.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_7, "combo_07.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_8, "combo_08.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_DUALHAND_SWORD);
	for (const auto& it : AssassinMotionDaggerMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "dualhand_sword/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_DUALHAND_SWORD, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_1, 4);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_4);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_2, 5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_7);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_3, 6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_DUALHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_6, CRaceMotionData::NAME_COMBO_ATTACK_8);

	std::vector<TSIntroMotions> AssassinMotionBowMode =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 70 },
		{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 30},
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 50},
		{ CRaceMotionData::NAME_DAMAGE, "damage_1.msa", 50},
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_2.msa", 50},
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_3.msa", 50},
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_BOW);
	for (const auto& it : AssassinMotionBowMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "bow/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_BOW, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_BOW, COMBO_TYPE_1, 1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BOW, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);

	std::vector<TSIntroMotions> AssassinMotionFishingMode =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 0 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_THROW, "throw.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_WAIT, "fishing_wait.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_STOP, "fishing_cancel.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_REACT, "fishing_react.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_CATCH, "fishing_catch.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_FAIL, "fishing_fail.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_FISHING);
	for (const auto& it : AssassinMotionFishingMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "fishing/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_FISHING, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> AssassinMotionHorseMode =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 90 },
		{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 9 },
		{ CRaceMotionData::NAME_WAIT, "wait_2.msa", 1 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage.msa", 0 },
		{ CRaceMotionData::NAME_DEAD, "dead.msa", 0 },
		{ HORSE_SKILL_CHARGE, "skill_charge.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE);
	for (const auto& it : AssassinMotionHorseMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> AssassinMotionHorseSwordMode =
	{
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
		{ HORSE_SKILL_SPLASH, "skill_splash.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD);
	for (const auto& it : AssassinMotionHorseSwordMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse_onehand_sword/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, 3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);

	std::vector<TSIntroMotions> AssassinMotionHorseDaggerMode =
	{
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
		{ HORSE_SKILL_SPLASH, "skill_splash.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE_DUALHAND_SWORD);
	for (const auto& it : AssassinMotionHorseDaggerMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse_dualhand_sword/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE_DUALHAND_SWORD, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_HORSE_DUALHAND_SWORD, COMBO_TYPE_1, 3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_DUALHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_DUALHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_DUALHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);

	std::vector<TSIntroMotions> AssassinMotionHorseBowMode =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 90 },
		{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 9 },
		{ CRaceMotionData::NAME_WAIT, "wait_2.msa", 1 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 0 },
		{ CRaceMotionData::NAME_DEAD, "dead.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack.msa", 0 },
		{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
		{ HORSE_SKILL_SPLASH, "skill_splash.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE_BOW);
	for (const auto& it : AssassinMotionHorseBowMode)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse_bow/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE_BOW, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_HORSE_BOW, COMBO_TYPE_1, 3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_BOW, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterAttachingBoneName(CRaceData::PART_WEAPON, "equip_right");
	rcData->RegisterAttachingBoneName(CRaceData::PART_WEAPON_LEFT, "equip_left");
#ifdef ENABLE_SASH_SYSTEM
	rcData->RegisterAttachingBoneName(CRaceData::PART_SASH, "Bip01 Spine2");
#endif

	return true;
}

const bool AbstractData::LoadPlayableSura(DWORD dwRace, char stFolder[FILE_MAX_NUM])
{
	CRaceManager& RaceManager = CRaceManager::Instance();
	RaceManager.SelectRace(dwRace);

	if (!LoadGeneralMotions(stFolder))
		return false;

	CRaceData* rcData = RaceManager.GetSelectedRaceDataPointer();
	if (!rcData)
		return false;

	std::vector<TSIntroMotions> SuraMotionGeneral =
	{
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack.msa", 50 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack_1.msa", 50 },
	};

	char szFileName[FILE_MAX_NUM];
	rcData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const auto& it : SuraMotionGeneral)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "general/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_GENERAL, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> SuraMotionGuildSkills =
	{
		{ GUILD_SKILL_DRAGONBLOOD, "guild_yongsinuipi.msa", 0 },
		{ GUILD_SKILL_DRAGONBLESS, "guild_yongsinuichukbok.msa", 0 },
		{ GUILD_SKILL_BLESSARMOR, "guild_seonghwigap.msa", 0 },
		{ GUILD_SKILL_SPPEDUP, "guild_gasokhwa.msa", 0 },
		{ GUILD_SKILL_DRAGONWRATH, "guild_yongsinuibunno.msa", 0 },
		{ GUILD_SKILL_MAGICUP, "guild_jumunsul.msa", 0 },
	};

	std::vector<std::pair<BYTE, const char*>> SuraMotionSkills = 
	{
		{ 1, "swaeryeong" },
		{ 2, "yonggwon" },
		{ 3, "gwigeom" },
		{ 4, "gongpo" },
		{ 5, "jumagap" },
		{ 6, "pabeop" },
		{ 16, "maryeong" },
		{ 17, "hwayeom" },
		{ 18, "muyeong" },
		{ 19, "heuksin" },
		{ 20, "tusok" },
		{ 21, "mahwan" },
	};

	char ExtraName[4] = "";
	for (WORD i = 0; i < CPythonSkill::SKILL_EFFECT_COUNT; i++)
	{
		for (auto& it : SuraMotionSkills)
		{
			TSIntroMotions motion;

			motion.MotionIndex = CRaceMotionData::NAME_SKILL + (i * CPythonSkill::SKILL_GRADEGAP) + it.first;
			motion.Percentage = 0;

			if (i > 0)
				snprintf(ExtraName, sizeof(ExtraName), "_%d", i + 1);
			else
				snprintf(ExtraName, sizeof(ExtraName), "");

			snprintf(motion.MotionFileName, sizeof(motion.MotionFileName), "%s%s.msa", it.second, ExtraName);
			SuraMotionGuildSkills.push_back(motion);
		}
	}

	rcData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const auto& it : SuraMotionGuildSkills)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "skill/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_GENERAL, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_GENERAL, COMBO_TYPE_1, 1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_GENERAL, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	LoadActions(stFolder);

	std::vector<TSIntroMotions> SuraMotionSword =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 0 },
		{ CRaceMotionData::NAME_WALK, "walk.msa" , 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa" , 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE, "damage_1.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_2.msa", 50 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_3.msa", 50 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_4, "combo_04.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_5, "combo_05.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_6, "combo_06.msa" , 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_7, "combo_07.msa" , 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_ONEHAND_SWORD);
	for (const auto& it : SuraMotionSword)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "onehand_sword/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_ONEHAND_SWORD, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, 4);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_4);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, 5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_2, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_7);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, 6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_ONEHAND_SWORD, COMBO_TYPE_3, COMBO_INDEX_6, CRaceMotionData::NAME_COMBO_ATTACK_4);

	std::vector<TSIntroMotions> SuraMotionFishing =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 0 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_THROW, "throw.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_WAIT, "fishing_wait.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_STOP, "fishing_cancel.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_REACT, "fishing_react.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_CATCH, "fishing_catch.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_FAIL, "fishing_fail.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_FISHING);
	for (const auto& it : SuraMotionFishing)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "fishing/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_FISHING, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> SuraMotionHorse =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 90 },
		{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 9 },
		{ CRaceMotionData::NAME_WAIT, "wait_2.msa", 1 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage.msa", 0 },
		{ CRaceMotionData::NAME_DEAD, "dead.msa", 0 },
		{ HORSE_SKILL_CHARGE, "skill_charge.msa", 0 },
		{ HORSE_SKILL_CHARGE, "skill_splash.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE);
	for (const auto& it : SuraMotionHorse)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> SuraMotionHorseSword =
	{
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD);
	for (const auto& it : SuraMotionHorseSword)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse_onehand_sword/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, 3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterAttachingBoneName(CRaceData::PART_WEAPON, "equip_right");
#ifdef ENABLE_SASH_SYSTEM
	rcData->RegisterAttachingBoneName(CRaceData::PART_SASH, "Bip01 Spine2");
#endif

	return true;
}

const bool AbstractData::LoadPlayableShaman(DWORD dwRace, char stFolder[FILE_MAX_NUM])
{
	CRaceManager& RaceManager = CRaceManager::Instance();
	RaceManager.SelectRace(dwRace);

	if (!LoadGeneralMotions(stFolder))
		return false;

	CRaceData* rcData = RaceManager.GetSelectedRaceDataPointer();
	if (!rcData)
		return false;

	std::vector<TSIntroMotions> ShamanMotionGeneral =
	{
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack.msa", 50 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack_1.msa", 50 },
	};

	char szFileName[FILE_MAX_NUM];
	rcData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const auto& it : ShamanMotionGeneral)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "general/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_GENERAL, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> ShamanMotionSkills =
	{
		{ CRaceMotionData::NAME_SKILL + 1, "bipabu.msa" },
		{ CRaceMotionData::NAME_SKILL + 2, "yongpa.msa" },
		{ CRaceMotionData::NAME_SKILL + 3, "paeryong.msa" },
		{ CRaceMotionData::NAME_SKILL + 4, "hosin_target.msa" },
		{ CRaceMotionData::NAME_SKILL + 5, "boho_target.msa" },
		{ CRaceMotionData::NAME_SKILL + 6, "gicheon_target.msa" },
		{ CRaceMotionData::NAME_SKILL + 16, "noejeon.msa" },
		{ CRaceMotionData::NAME_SKILL + 17, "byeorak.msa" },
		{ CRaceMotionData::NAME_SKILL + 18, "pokroe.msa" },
		{ CRaceMotionData::NAME_SKILL + 19, "jeongeop_target.msa" },
		{ CRaceMotionData::NAME_SKILL + 20, "kwaesok_target.msa" },
		{ CRaceMotionData::NAME_SKILL + 21, "jeungryeok_target.msa" },
		{ GUILD_SKILL_DRAGONBLOOD, "guild_yongsinuipi.msa", 0 },
		{ GUILD_SKILL_DRAGONBLESS, "guild_yongsinuichukbok.msa", 0 },
		{ GUILD_SKILL_BLESSARMOR, "guild_seonghwigap.msa", 0 },
		{ GUILD_SKILL_SPPEDUP, "guild_gasokhwa.msa", 0 },
		{ GUILD_SKILL_DRAGONWRATH, "guild_yongsinuibunno.msa", 0 },
		{ GUILD_SKILL_MAGICUP, "guild_jumunsul.msa", 0 },
	};

	std::vector<std::pair<BYTE, const char*>> SkillNames = 
	{
		{ 1, "bipabu" },
		{ 2, "yongpa" },
		{ 3, "paeryong" },
		{ 4, "hosin" },
		{ 5, "boho" },
		{ 6, "gicheon" },
		{ 16, "noejeon" },
		{ 17, "byeorak" },
		{ 18, "pokroe" },
		{ 19, "jeongeop" },
		{ 20, "kwaesok" },
		{ 21, "jeungryeok" },
	};

	char ExtraName[4] = "";
	for (WORD i = 1; i < CPythonSkill::SKILL_EFFECT_COUNT; i++)
	{
		for (auto& it : SkillNames)
		{
			TSIntroMotions motion;

			motion.MotionIndex = CRaceMotionData::NAME_SKILL + (i * CPythonSkill::SKILL_GRADEGAP) + it.first;
			motion.Percentage = 0;

			snprintf(ExtraName, sizeof(ExtraName), "_%d", i + 1);
			snprintf(motion.MotionFileName, sizeof(motion.MotionFileName), "%s%s.msa", it.second, ExtraName);
			ShamanMotionSkills.push_back(motion);
		}
	}

	rcData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const auto& it : ShamanMotionSkills)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "skill/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_GENERAL, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_GENERAL, COMBO_TYPE_1, 1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_GENERAL, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	LoadActions(stFolder);

	std::vector<TSIntroMotions> ShamanMotionFan =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 0 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 50,},
		{ CRaceMotionData::NAME_DAMAGE, "damage_1.msa", 50, },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_2.msa", 50,},
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_3.msa", 50, },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_4, "combo_04.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_5, "combo_05.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_6, "combo_06.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_7, "combo_07.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_FAN);
	for (const auto& it : ShamanMotionFan)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "fan/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_FAN, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_1, 4);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_1, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_4);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_2, 5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_2, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_2, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_2, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_2, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_2, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_7);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_3, 6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_3, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_3, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_3, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_3, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_3, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_FAN, COMBO_TYPE_3, COMBO_INDEX_6, CRaceMotionData::NAME_COMBO_ATTACK_4);

	std::vector<TSIntroMotions> ShamanMotionBell =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 0 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 50,},
		{ CRaceMotionData::NAME_DAMAGE, "damage_1.msa", 50, },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_2.msa", 50,},
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage_3.msa", 50, },
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_4, "combo_04.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_5, "combo_05.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_6, "combo_06.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_7, "combo_07.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_BELL);
	for (const auto& it : ShamanMotionBell)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "bell/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_BELL, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_1, 4);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_1, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_4);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_2, 5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_2, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_2, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_2, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_2, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_2, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_7);
	rcData->ReserveComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_3, 6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_3, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_3, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_3, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_3, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_3, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_6);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_BELL, COMBO_TYPE_3, COMBO_INDEX_6, CRaceMotionData::NAME_COMBO_ATTACK_4);

	std::vector<TSIntroMotions> ShamanMotionFishing =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 0 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_THROW, "throw.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_WAIT, "fishing_wait.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_STOP, "fishing_cancel.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_REACT, "fishing_react.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_CATCH, "fishing_catch.msa", 0 },
		{ CRaceMotionData::NAME_FISHING_FAIL, "fishing_fail.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_FISHING);
	for (const auto& it : ShamanMotionFishing)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "fishing/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_FISHING, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> ShamanMotionHorse =
	{
		{ CRaceMotionData::NAME_WAIT, "wait.msa", 90 },
		{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 9 },
		{ CRaceMotionData::NAME_WAIT, "wait_2.msa", 1 },
		{ CRaceMotionData::NAME_WALK, "walk.msa", 0 },
		{ CRaceMotionData::NAME_RUN, "run.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE, "damage.msa", 0 },
		{ CRaceMotionData::NAME_DAMAGE_BACK, "damage.msa", 0 },
		{ CRaceMotionData::NAME_DEAD, "dead.msa", 0 },
		{ HORSE_SKILL_CHARGE, "skill_charge.msa", 0 },
		{ HORSE_SKILL_CHARGE, "skill_splash.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE);
	for (const auto& it : ShamanMotionHorse)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE, it.MotionIndex, szFileName, it.Percentage);
	}

	std::vector<TSIntroMotions> ShamanMotionHorseFan =
	{
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE_FAN);
	for (const auto& it : ShamanMotionHorseFan)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse_fan/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE_FAN, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_HORSE_FAN, COMBO_TYPE_1, 3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_FAN, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_FAN, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_FAN, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);

	std::vector<TSIntroMotions> ShamanMotionHorseBell =
	{
		{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
		{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
		{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
	};

	rcData->RegisterMotionMode(CRaceMotionData::MODE_HORSE_BELL);
	for (const auto& it : ShamanMotionHorseBell)
	{
		snprintf(szFileName, sizeof(szFileName), "%s%s%s", stFolder, "horse_bell/", it.MotionFileName);
		rcData->RegisterMotionData(CRaceMotionData::MODE_HORSE_BELL, it.MotionIndex, szFileName, it.Percentage);
	}

	rcData->ReserveComboAttack(CRaceMotionData::MODE_HORSE_BELL, COMBO_TYPE_1, 3);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_BELL, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_BELL, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
	rcData->RegisterComboAttack(CRaceMotionData::MODE_HORSE_BELL, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	rcData->RegisterAttachingBoneName(CRaceData::PART_WEAPON, "equip_right");
	rcData->RegisterAttachingBoneName(CRaceData::PART_WEAPON_LEFT, "equip_left");
#ifdef ENABLE_SASH_SYSTEM
	rcData->RegisterAttachingBoneName(CRaceData::PART_SASH, "Bip01 Spine2");
#endif

	return true;
}

const bool AbstractData::InitSoundData()
{
	std::vector<TSSoundData> SimpleSound = 
	{
		{ CPythonItem::USESOUND_DEFAULT, "sound/ui/drop.wav" },
		{ CPythonItem::USESOUND_ACCESSORY, "sound/ui/equip_ring_amulet.wav" },
		{ CPythonItem::USESOUND_ARMOR, "sound/ui/equip_metal_armor.wav" },
		{ CPythonItem::USESOUND_BOW, "sound/ui/equip_bow.wav" },
		{ CPythonItem::USESOUND_WEAPON, "sound/ui/equip_metal_weapon.wav" },
		{ CPythonItem::USESOUND_POTION, "sound/ui/eat_potion.wav" },
		{ CPythonItem::USESOUND_PORTAL, "sound/ui/potal_scroll.wav" },
	};

	CPythonItem& rkItem = CPythonItem::Instance();

	for (const auto& it : SimpleSound)
		rkItem.SetUseSoundFileName(it.dwType, it.SoundName);

	std::vector<TSSoundData> FuckingDropSoundsxD =
	{
		{ CPythonItem::DROPSOUND_DEFAULT,		"sound/ui/drop.wav" },
		{ CPythonItem::DROPSOUND_ACCESSORY,		"sound/ui/equip_ring_amulet.wav" },
		{ CPythonItem::DROPSOUND_ARMOR,			"sound/ui/equip_metal_armor.wav" },
		{ CPythonItem::DROPSOUND_BOW,			"sound/ui/equip_bow.wav" },
		{ CPythonItem::DROPSOUND_WEAPON,		"sound/ui/equip_metal_weapon.wav" },
	};

	for (const auto& it : FuckingDropSoundsxD)
		rkItem.SetDropSoundFileName(it.dwType, it.SoundName);

	return true;
}

const bool AbstractData::InitNonPlayers(const char* c_szFileName)
{
	CMappedFile file;
	const VOID* pvData;
	if (!CEterPackManager::Instance().Get(file, c_szFileName, &pvData))
	{
		TraceError("COptimization::PushNonPlayerInformations(fileName=%s) - Load Error", c_szFileName);
		return false;
	}

	CMemoryTextFileLoader fileLoader;
	fileLoader.Bind(file.Size(), pvData);

	CTokenVector kTokenVector;
	for (uint32_t i = 0; i < fileLoader.GetLineCount(); ++i)
	{
		if (!fileLoader.SplitLineByTab(i, &kTokenVector))
			continue;

		for (auto& token : kTokenVector)
			token.erase(std::remove_if(token.begin(), token.end(), isspace), token.end());

		while (kTokenVector.size() < 4)
			kTokenVector.push_back("");

		const uint32_t dwMobVnum = atoi(kTokenVector.at(0).c_str());
		const std::string& c_rstName = kTokenVector.at(1);
		const std::string& c_rstSrcName = kTokenVector.at(2);

		if (dwMobVnum)
		{
			CRaceManager::Instance().RegisterRaceName(dwMobVnum, c_rstName.c_str());
		}
		else if (!c_rstSrcName.empty())
		{
			CRaceManager::Instance().RegisterRaceSrcName(c_rstName.c_str(), c_rstSrcName.c_str());
		}
		else
		{
			TraceError("AbstractData::InitNonPlayers(fileName=%s) - %d, line #%d", c_szFileName, dwMobVnum, i);
		}
	}
	return true;
}

const bool AbstractData::InitNameColor()
{
	CInstanceBase& IBase = CInstanceBase();
	static const TNameColorDict nameColorDictXD
	{
		{IBase.NAMECOLOR_NORMAL_PC, {255, 215, 76}},
		{IBase.NAMECOLOR_NORMAL_NPC, {122, 231, 93}},
		{IBase.NAMECOLOR_NORMAL_MOB, {235, 22, 9}},
		{IBase.NAMECOLOR_PVP, {238, 54, 223}},
		{IBase.NAMECOLOR_PK, {180, 100, 0}},
		{IBase.NAMECOLOR_PARTY, {128, 192, 255}},
		{IBase.NAMECOLOR_WARP, {136, 218, 241}},
		{IBase.NAMECOLOR_WAYPOINT, {255, 255, 255}},
		{IBase.NAMECOLOR_EMPIRE_MOB, {235, 22, 9}},
		{IBase.NAMECOLOR_EMPIRE_NPC, {122, 231, 93}},
		{IBase.NAMECOLOR_EMPIRE_PC + 1, {157, 0, 0}},
		{IBase.NAMECOLOR_EMPIRE_PC + 2, {222, 160, 47}},
		{IBase.NAMECOLOR_EMPIRE_PC + 3, {23, 30, 138}},
	};

	for (const auto& [NAMECOLOR, RGB] : nameColorDictXD)
	{
		const auto& [r, g, b] = RGB;
		IBase.RegisterNameColor(NAMECOLOR, r, g, b);
	}
	return true;
}

const bool AbstractData::InitTitleColor()
{
	static const TNameColorDict characterTitleColors
	{
		{0, {0, 204, 255}},
		{1, {0, 144, 255}},
		{2, {92, 110, 255}},
		{3, {155, 155, 255}},
		{4, {255, 255, 255}},
		{5, {207, 117, 0}},
		{6, {235, 83, 0}},
		{7, {227, 0, 0}},
		{8, {255, 0, 0}},
	};

	for (const auto& [index, rgbTuple] : characterTitleColors)
	{
		const auto& [r, g, b] = rgbTuple;
		CInstanceBase::RegisterTitleColor(index, r, g, b);
	}
	return true;
}

const bool AbstractData::InitDungeonNames()
{
	CPythonBackground::Instance().RegisterDungeonMapName("metin2_map_spiderdungeon");
	CPythonBackground::Instance().RegisterDungeonMapName("metin2_map_monkeydungeon");
	CPythonBackground::Instance().RegisterDungeonMapName("metin2_map_monkeydungeon_02");
	CPythonBackground::Instance().RegisterDungeonMapName("metin2_map_monkeydungeon_03");
	CPythonBackground::Instance().RegisterDungeonMapName("metin2_map_deviltower1");
	return true;
}

void AbstractData::InitSkillData(DWORD dwRace, BYTE skill_group, BYTE empire)
{

	const uint32_t playerRace = dwRace;
	const uint32_t playerSkillGroup = skill_group;
	const uint8_t playerJob = RaceToJob(playerRace);
	const uint32_t playerEmpire = empire;

	static const std::map<BYTE, std::map<BYTE, std::vector<BYTE>>> skillIndexes
	{
		{NRaceData::JOB_WARRIOR, {
									 {1, {1, 2, 3, 4, 5, 0, 0, 0, 137, 0, 138, 0, 139, 0}},
									 {2, {16, 17, 18, 19, 20, 0, 0, 0, 137, 0, 138, 0, 139, 0}},
								 }},
		{NRaceData::JOB_ASSASSIN, {
									  {1, {31, 32, 33, 34, 35, 0, 0, 0, 137, 0, 138, 0, 139, 0, 140}},
									  {2, {46, 47, 48, 49, 50, 51, 0, 0, 137, 0, 138, 0, 139, 0, 140}},
								  }},
		{NRaceData::JOB_SURA, {
								  {1, {61, 62, 63, 64, 65, 66, 0, 0, 137, 0, 138, 0, 139, 0}},
								  {2, {76, 77, 78, 79, 80, 81, 0, 0, 137, 0, 138, 0, 139, 0}},
							  }},
		{NRaceData::JOB_SHAMAN, {
									{ 1, { 91, 92, 93, 94, 95, 96, 0, 0, 137, 0, 138, 0, 139, 0 } },
									{ 2, { 106, 107, 108, 109, 110, 111, 0, 0, 137, 0, 138, 0, 139, 0 } },
								}},
	};

	constexpr std::array<uint8_t, 12> supportSkillIndexes =
	{
		//{122, 123, 121, 129, 130, 131, 143, 0, 0, 0, 0, 0},
		{122, 123, 121, 124, 125, 129, 130, 131},
	};

	static const std::map<std::string, std::vector<BYTE>> guildSkills
	{
		{"PASSIVE", {151}},
		{"ACTIVE", {152, 153, 154, 155, 156, 157}},
	};

	// Player Skills
	if (skillIndexes.find(playerJob) != skillIndexes.end() &&
		skillIndexes.at(playerJob).find(skill_group) != skillIndexes.at(playerJob).end())
	{
		std::vector<uint8_t> playerSkills = skillIndexes.at(playerJob).at(playerSkillGroup);

		for (size_t slot = 0; slot < playerSkills.size(); ++slot)
		{
			CPythonPlayer::Instance().SetSkill(slot + 1, playerSkills[slot]);
		}
	}

	// Support Skills
	const auto supportSkills = supportSkillIndexes;
	for (size_t slot = 0; slot < supportSkills.size(); ++slot)
	{
		CPythonPlayer::Instance().SetSkill(slot + 100 + 1, supportSkills[slot]);
	}

	//Language Skills
	if (playerEmpire)
	{
		for (size_t i = 0; i < 3; ++i)
		{
			if ((i + 1) != playerEmpire)
			{
				CPythonPlayer::Instance().SetSkill(107 + i, 125 + i);
			}
		}
	}

	// Passive Guild Skills
	auto passiveSkills = guildSkills.at("PASSIVE");
	for (size_t j = 0; j < passiveSkills.size(); ++j)
		CPythonPlayer::Instance().SetSkill(200 + j, passiveSkills[j]);

	// Active Guild Skills
	auto activeSkills = guildSkills.at("ACTIVE");
	for (size_t k = 0; k < activeSkills.size(); ++k)
		CPythonPlayer::Instance().SetSkill(210 + k, activeSkills[k]);
}

const bool AbstractData::ApplicationStart()
{
	LoadMainData();
	InitSoundData();
	InitDungeonNames();
	InitNonPlayers(NPCLIST);

	LoadPlayableWarrior(RACE_WARRIOR_M, "d:/ymir work/pc/warrior/");
	LoadPlayableWarrior(RACE_WARRIOR_W, "d:/ymir work/pc2/warrior/");
	LoadPlayableAssassin(RACE_ASSASSIN_W, "d:/ymir work/pc/assassin/");
	LoadPlayableAssassin(RACE_ASSASSIN_M, "d:/ymir work/pc2/assassin/");
	LoadPlayableSura(RACE_SURA_M, "d:/ymir work/pc/sura/");
	LoadPlayableSura(RACE_SURA_W, "d:/ymir work/pc2/sura/");
	LoadPlayableShaman(RACE_SHAMAN_W, "d:/ymir work/pc/shaman/");
	LoadPlayableShaman(RACE_SHAMAN_M, "d:/ymir work/pc2/shaman/");

#ifdef	ENABLE_RACE_HEIGHT
	InitRaceHeight(RACEHEIGHT);
#endif
	InitNameColor();
	InitTitleColor();
	CPythonPlayer::Instance().RegisterEffect(CPythonPlayer::EFFECT_PICK, "d:/ymir work/effect/etc/click/click.mse", true);
	return true;
}

PyObject* InitSkill(PyObject* poSelf, PyObject* poArgs)
{
	int iRace;
	if (!PyTuple_GetInteger(poArgs, 0, &iRace))
	{
		return Py_BuildException();
	}

	int iGroup;
	if (!PyTuple_GetInteger(poArgs, 1, &iGroup))
	{
		return Py_BuildException();
	}

	int iEmpire;
	if (!PyTuple_GetInteger(poArgs, 2, &iEmpire))
	{
		return Py_BuildException();
	}

	AbstractData::InitSkillData(iRace, iGroup, iEmpire);
	return Py_BuildNone();
}

void AbstractData()
{
	static PyMethodDef abc[] =
	{
		{ "InitSkill",				InitSkill,						METH_VARARGS },
		{ NULL,						NULL,							NULL		 },
	};

	PyObject* poModule = Py_InitModule("absData", abc);
}
