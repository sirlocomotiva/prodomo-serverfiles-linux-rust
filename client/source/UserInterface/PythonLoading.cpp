#include "StdAfx.h"

#include "../EterPack/EterPackManager.h"

#include "PythonApplication.h"
#include "PythonPlayer.h"
#include "PythonLoading.h"
#include "PythonLoading.hpp"

#define __LOADING_PERFORMANCE_CHECK__
std::mutex CPythonLoading::ms_mutex;

CPythonLoading::CPythonLoading()
{
	ms_thread_load = false;
	ms_thread_joined = false;
}

CPythonLoading::~CPythonLoading()
{
	EndThreadLoading();
}

void CPythonLoading::BeginThreadLoading()
{
	if (!ms_thread_load)
	{
		ms_thread = std::thread([&] { __LoadData(); });
		ms_thread_load = true;
	}

	Sleep(g_iSafeSleep);
}

void CPythonLoading::JoinThreadLoading()
{
	if (ms_thread.joinable() && !ms_thread_joined)
	{
		ms_thread.join();
		ms_thread_joined = true;
	}
}

void CPythonLoading::EndThreadLoading()
{
	if (ms_thread.joinable())
		ms_thread.join();

	ms_thread_load = false;
	ms_thread_joined = false;

	CResourceManager::Instance().Destroy();
	CResourceManager::Instance().DestroyDeletingList();
}

void CPythonLoading::__LoadData()
{
	std::lock_guard<std::mutex> lock(ms_mutex);

#if defined(__LOADING_PERFORMANCE_CHECK__)
	DWORD dwInitSoundTime = ELTimer_GetMSec();
#endif
	__Initialize();

#if defined(__LOADING_PERFORMANCE_CHECK__)
	DWORD dwLoadSoundTime = ELTimer_GetMSec();
#endif
	__LoadSound();

#if defined(__LOADING_PERFORMANCE_CHECK__)
	DWORD dwLoadNPCTime = ELTimer_GetMSec();
#endif
	__LoadNPCList();

#if defined(__LOADING_PERFORMANCE_CHECK__)
	DWORD dwLoadRaceHeightTime = ELTimer_GetMSec();
#endif
#if defined(__LOADING_PERFORMANCE_CHECK__)
	DWORD dwLoadRaceTime = ELTimer_GetMSec();
#endif
	__LoadRace();

#if defined(__LOADING_PERFORMANCE_CHECK__)
	DWORD dwLoadEffectTime = ELTimer_GetMSec();
#endif
	__LoadEffect();

#if defined(__LOADING_PERFORMANCE_CHECK__)
	DWORD dwRegisterDungeonMapNameTime = ELTimer_GetMSec();
#endif
	__RegisterDungeonMapName();

#if defined(__LOADING_PERFORMANCE_CHECK__)
	DWORD dwRegisterTitleNameTime = ELTimer_GetMSec();
#endif
	__RegisterTitleName();

#if defined(__LOADING_PERFORMANCE_CHECK__)
	DWORD dwRegisterColorTime = ELTimer_GetMSec();
#endif
	__RegisterColor();

#if defined(__LOADING_PERFORMANCE_CHECK__)
	DWORD dwRegisterEmotionIconTime = ELTimer_GetMSec();
#endif
	__RegisterEmotionIcon();

#if defined(__LOADING_PERFORMANCE_CHECK__)
	DWORD dwLastLoadTime = ELTimer_GetMSec();
	if (dwLastLoadTime - dwInitSoundTime > 10)
	{
		static FILE* pFile = fopen("perf_all_load.txt", "a");
		fprintf(pFile, "Initialize Load Time : %d\n", dwLoadSoundTime - dwInitSoundTime);
		fprintf(pFile, "Sound Load Time : %d\n", dwLoadNPCTime - dwLoadSoundTime);
		fprintf(pFile, "NPC Load Time : %d\n", dwLoadRaceHeightTime - dwLoadNPCTime);
		fprintf(pFile, "Race Height Load Time : %d\n", dwLoadRaceTime - dwLoadRaceHeightTime);
		fprintf(pFile, "Race Load Time : %d\n", dwLoadEffectTime - dwLoadRaceTime);
		fprintf(pFile, "Effect Load Time : %d\n", dwRegisterDungeonMapNameTime - dwLoadEffectTime);
		fprintf(pFile, "Register Dungeon Map Name Load Time : %d\n", dwRegisterTitleNameTime - dwRegisterDungeonMapNameTime);
		fprintf(pFile, "Register Color Load Time : %d\n", dwRegisterEmotionIconTime - dwRegisterColorTime);
		fprintf(pFile, "Register Emotion Icon Load Time : %d\n", dwLastLoadTime - dwRegisterEmotionIconTime);
		fprintf(pFile, "Total Load Time : %d\n", dwLastLoadTime - dwInitSoundTime);
		fprintf(pFile, "----------------------------------\n");
		fflush(pFile);
	}
#endif
}

void CPythonLoading::__Initialize()
{
	CInstanceBase::SetDustGap(DUST_GAP);
	CInstanceBase::SetHorseDustGap(HORSE_DUST_GAP);
	CPythonPlayer::Instance().RegisterEffect(CPythonPlayer::EFFECT_PICK, "d:/ymir work/effect/etc/click/click.mse", true);
}

void CPythonLoading::__LoadSound()
{
	for (const SSoundData& it : g_vUseSoundData)
		CPythonItem::Instance().SetUseSoundFileName(it.dwItemType, it.stFileName);
	
	for (const SSoundData& it : g_vDropSoundData)
		CPythonItem::Instance().SetDropSoundFileName(it.dwItemType, it.stFileName);
}

void CPythonLoading::__LoadEffect()
{
	for (const SEffectData& it : g_vEffectData)
		CInstanceBase::RegisterEffect(it.iEftType, it.stEftAttachBone.c_str(), it.stEftFileName.c_str(), it.bCache);
	
	for (const SFlyEffectData& it : g_vFlyEffectData)
		CFlyingManager::Instance().RegisterIndexedFlyData(it.dwIndex, it.byType, it.stFileName.c_str());
	
	for (const SEmoticonEffectData& it : g_vEmotionEffectData)
	{
		CInstanceBase::RegisterEffect(it.iEftType, it.stEftAttachBone.c_str(), it.stEftFileName.c_str(), it.bCache);
		CPythonNetworkStream::Instance().RegisterEmoticonString(it.stCommand.c_str());
	}
}

void CPythonLoading::__LoadNPCList()
{
	CMappedFile kMappedFile;
	const void* pvData;
	
	if (!CEterPackManager::Instance().Get(kMappedFile, g_stNPCList_FileName.c_str(), &pvData))
	{
		Tracef("CPythonLoading::LoadNPCList(): Failed to load file %s", g_stNPCList_FileName.c_str());
		return;
	}

	CMemoryTextFileLoader kMemTextFileLoader;
	kMemTextFileLoader.Bind(kMappedFile.Size(), pvData);
	
	CTokenVector kTokenVector;
	for (DWORD dwLine = 0; dwLine < kMemTextFileLoader.GetLineCount(); ++dwLine)
	{
		if (!kMemTextFileLoader.SplitLineByTab(dwLine, &kTokenVector))
			continue;
	
		if (kTokenVector.size() < NPC_TOKEN_TYPE_MODEL_NAME)
		{
			Tracef("CPythonLoading::LoadNPCList(): Strange Token Count [Line:%d / TokenCount:%d]\n", dwLine, kTokenVector.size());
			continue;
		}
	
		DWORD dwVnum = std::stol(kTokenVector[NPC_TOKEN_TYPE_VNUM].c_str());
	
		std::string& stModelName = kTokenVector[NPC_TOKEN_TYPE_MODEL_NAME];
		stModelName.erase(remove(stModelName.begin(), stModelName.end(), ' '), stModelName.end());
	
		if (dwVnum == 0 && kTokenVector.size() > NPC_TOKEN_TYPE_MODEL_NAME)
		{
			std::string& stModelSrcName = kTokenVector[NPC_LIST_TOKEN_MODEL_SRC_NAME];
			stModelSrcName.erase(remove(stModelSrcName.begin(), stModelSrcName.end(), ' '), stModelSrcName.end());
	
			CRaceManager::Instance().RegisterRaceSrcName(stModelName.c_str(), stModelSrcName.c_str());
		}
		else
		{
			CRaceManager::Instance().RegisterRaceName(dwVnum, stModelName.c_str());
		}
	}
}

void CPythonLoading::__LoadRace()
{
	for (const SRaceData& it : g_vRaceData)
	{
		CRaceManager::Instance().CreateRace(it.dwRaceIndex);
		CRaceManager::Instance().SelectRace(it.dwRaceIndex);

		CRaceData* pRaceData = nullptr;
		if (!CRaceManager::Instance().GetRaceDataPointer(it.dwRaceIndex, &pRaceData))
		{
			TraceError("CPythonLoading::LoadRace(): No race data selected by %d.", it.dwRaceIndex);
			break;
		}

		if (!pRaceData->LoadRaceData(it.stFileName.c_str()))
		{
			TraceError("CPythonLoading::LoadRace(): Failed to load race (vnum %d) data %s", it.dwRaceIndex, it.stFileName.c_str());
			break;
		}

		switch (it.dwRaceIndex)
		{
		case CRaceData::RACE_WARRIOR_M:
		case CRaceData::RACE_WARRIOR_W:
			__LoadWarriorEx(it.stPathName.c_str());
			break;

		case CRaceData::RACE_ASSASSIN_M:
		case CRaceData::RACE_ASSASSIN_W:
			__LoadAssassinEx(it.stPathName.c_str());
			break;

		case CRaceData::RACE_SURA_M:
		case CRaceData::RACE_SURA_W:
			__LoadSuraEx(it.stPathName.c_str());
			break;

		case CRaceData::RACE_SHAMAN_M:
		case CRaceData::RACE_SHAMAN_W:
			__LoadShamanEx(it.stPathName.c_str());
			break;

		default:
			break;
		}
	}
}

void CPythonLoading::__LoadWarriorEx(const std::string& c_stPathName)
{
	CRaceData* pRaceData = CRaceManager::Instance().GetSelectedRaceDataPointer();
	if (pRaceData == nullptr)
		return;

	// GENERAL MODE
	{
		__SetIntroMotions(pRaceData, c_stPathName);
		__SetGeneralMotion(pRaceData, c_stPathName);

		pRaceData->SetMotionRandomWeight(CRaceMotionData::MODE_GENERAL, CRaceMotionData::NAME_WAIT, 0, 70);

		MotionDataVector vGeneralMotionData
		{
			{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 30 },
			{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack.msa", 50 },
			{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack_1.msa", 50 },
		};

		__LoadMotionData(pRaceData, vGeneralMotionData, CRaceMotionData::MODE_GENERAL, (c_stPathName + "general/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_GENERAL);
	}

	// SKILL
	{
		MotionDataVector vSkillMotionData;
		vSkillMotionData.clear();

		std::vector<SkillGradeMotionData> vSkillGradeMotionData
		{
			{ 1, "samyeon" },
			{ 2, "palbang" },
			{ 3, "jeongwi" },
			{ 4, "geomgyeong" },
			{ 5, "tanhwan" },
			{ 6, "gihyeol" },
			{ 16, "gigongcham" },
			{ 17, "gyeoksan" },
			{ 18, "daejin" },
			{ 19, "cheongeun" },
			{ 20, "geompung" },
			{ 21, "noegeom" },

		};

		// Skill Grade Motions
		for (BYTE bSkillEffectIndex = 0; bSkillEffectIndex < CPythonSkill::SKILL_EFFECT_COUNT; bSkillEffectIndex++)
		{
			for (SkillGradeMotionData& it : vSkillGradeMotionData)
			{
				std::string stEndString = "";
				if (bSkillEffectIndex != 0)
					stEndString = "_" + std::to_string(bSkillEffectIndex + 1);

				SMotionData MotionData;
				MotionData.wMotionIndex = CRaceMotionData::NAME_SKILL + (bSkillEffectIndex * CPythonSkill::SKILL_GRADEGAP) + it.first;
				MotionData.stFileName = std::string(it.second + stEndString + ".msa");
				MotionData.bPercentage = 0;

				vSkillMotionData.emplace_back(MotionData);
			}
		}

		// Guild Skill Motions
		for (const SMotionData& it : g_vGuildSkillMotionData)
			vSkillMotionData.emplace_back(it);

		__LoadMotionData(pRaceData, vSkillMotionData, CRaceMotionData::MODE_GENERAL, (c_stPathName + "skill/"));
	}

	// EMOTION
	__RegisterEmotionAnis(pRaceData, c_stPathName);

	// ONEHAND_SWORD BATTLE
	{
		MotionDataVector vOneHandSwordMotionData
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
			{ CRaceMotionData::NAME_COMBO_ATTACK_5, "combo_05.msa", 0 },
			{ CRaceMotionData::NAME_COMBO_ATTACK_6, "combo_06.msa", 0 },
			{ CRaceMotionData::NAME_COMBO_ATTACK_7, "combo_07.msa", 0 },
		};

		__LoadMotionData(pRaceData, vOneHandSwordMotionData, CRaceMotionData::MODE_ONEHAND_SWORD, (c_stPathName + "onehand_sword/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_ONEHAND_SWORD);
	}

	// TWOHAND_SWORD BATTLE
	{
		MotionDataVector vTwoHandSwordMotionData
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

		__LoadMotionData(pRaceData, vTwoHandSwordMotionData, CRaceMotionData::MODE_TWOHAND_SWORD, (c_stPathName + "twohand_sword/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_TWOHAND_SWORD);
	}

	// FISHING
	__LoadFishing(pRaceData, c_stPathName);

	// HORSE
	{
		MotionDataVector vHorseMotionData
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

		__LoadMotionData(pRaceData, vHorseMotionData, CRaceMotionData::MODE_HORSE, (c_stPathName + "horse/"));

		// HORSE_ONEHAND_SWORD
		{
			MotionDataVector vHorseOneHandSwordMotionData
			{
				{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
				{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
				{ HORSE_SKILL_SPLASH, "skill_splash.msa", 0 },
			};

			__LoadMotionData(pRaceData, vHorseOneHandSwordMotionData, CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, (c_stPathName + "horse_onehand_sword/"));
			__LoadHorseComboType(pRaceData, CRaceMotionData::MODE_HORSE_ONEHAND_SWORD);
		}

		// HORSE_TWOHAND_SWORD
		{
			MotionDataVector vHorseTwoHandSwordMotionData
			{
				{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
				{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
				{ HORSE_SKILL_SPLASH, "skill_splash.msa", 0 },
			};

			__LoadMotionData(pRaceData, vHorseTwoHandSwordMotionData, CRaceMotionData::MODE_HORSE_TWOHAND_SWORD, (c_stPathName + "horse_twohand_sword/"));
			__LoadHorseComboType(pRaceData, CRaceMotionData::MODE_HORSE_TWOHAND_SWORD);
		}
	}

	// BONE
	pRaceData->RegisterAttachingBoneName(CRaceData::EParts::PART_WEAPON, "equip_right_hand");
#if defined(ENABLE_SASH_SYSTEM)
	pRaceData->RegisterAttachingBoneName(CRaceData::EParts::PART_SASH, "Bip01 Spine2");
#endif
}

void CPythonLoading::__LoadAssassinEx(const std::string& c_stPathName)
{
	CRaceData* pRaceData = CRaceManager::Instance().GetSelectedRaceDataPointer();
	if (pRaceData == nullptr)
		return;

	// GENERAL MODE
	{
		__SetIntroMotions(pRaceData, c_stPathName);
		__SetGeneralMotion(pRaceData, c_stPathName);

		pRaceData->SetMotionRandomWeight(CRaceMotionData::MODE_GENERAL, CRaceMotionData::NAME_WAIT, 0, 70);

		MotionDataVector vGeneralMotionData
		{
			{ CRaceMotionData::NAME_WAIT, "wait_1.msa", 30 },
			{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack.msa", 50 },
			{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack_1.msa", 50 },
		};

		__LoadMotionData(pRaceData, vGeneralMotionData, CRaceMotionData::MODE_GENERAL, (c_stPathName + "general/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_GENERAL);
	}

	// SKILL
	{
		MotionDataVector vSkillMotionData;
		vSkillMotionData.clear();

		std::vector<SkillGradeMotionData> vSkillGradeMotionData
		{
			{ 1, "amseup" },
			{ 2, "gungsin" },
			{ 3, "charyun" },
			{ 4, "eunhyeong" },
			{ 5, "sangong" },
			{ 6, "seomjeon" },
			{ 16, "yeonsa" },
			{ 17, "gwangyeok" },
			{ 18, "hwajo" },
			{ 19, "gyeonggong" },
			{ 20, "dokgigung" },
			{ 21, "seomgwang" },
		};

		// Skill Grade Motions
		for (BYTE bSkillEffectIndex = 0; bSkillEffectIndex < CPythonSkill::SKILL_EFFECT_COUNT; bSkillEffectIndex++)
		{
			for (SkillGradeMotionData& it : vSkillGradeMotionData)
			{
				std::string stEndString = "";
				if (bSkillEffectIndex != 0)
					stEndString = "_" + std::to_string(bSkillEffectIndex + 1);

				SMotionData MotionData;
				MotionData.wMotionIndex = CRaceMotionData::NAME_SKILL + (bSkillEffectIndex * CPythonSkill::SKILL_GRADEGAP) + it.first;
				MotionData.stFileName = std::string(it.second + stEndString + ".msa");
				MotionData.bPercentage = 0;

				vSkillMotionData.emplace_back(MotionData);
			}
		}

		// Guild Skill Motions
		for (const SMotionData& it : g_vGuildSkillMotionData)
			vSkillMotionData.emplace_back(it);

		__LoadMotionData(pRaceData, vSkillMotionData, CRaceMotionData::MODE_GENERAL, (c_stPathName + "skill/"));
	}

	// EMOTION
	__RegisterEmotionAnis(pRaceData, c_stPathName);

	// ONEHAND_SWORD BATTLE
	{
		MotionDataVector vOneHandSwordMotionData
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

		__LoadMotionData(pRaceData, vOneHandSwordMotionData, CRaceMotionData::MODE_ONEHAND_SWORD, (c_stPathName + "onehand_sword/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_ONEHAND_SWORD);
	}

	// DUALHAND_SWORD BATTLE
	{
		MotionDataVector vDualHandSwordMotionData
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

		__LoadMotionData(pRaceData, vDualHandSwordMotionData, CRaceMotionData::MODE_DUALHAND_SWORD, (c_stPathName + "dualhand_sword/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_DUALHAND_SWORD);
	}

	// BOW BATTLE
	{
		MotionDataVector vBowMotionData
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

		__LoadMotionData(pRaceData, vBowMotionData, CRaceMotionData::MODE_BOW, (c_stPathName + "bow/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_BOW);
	}

	// FISHING
	__LoadFishing(pRaceData, c_stPathName);

	// HORSE
	{
		MotionDataVector vHorseMotionData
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

		__LoadMotionData(pRaceData, vHorseMotionData, CRaceMotionData::MODE_HORSE, (c_stPathName + "horse/"));

		// HORSE_ONEHAND_SWORD
		{
			MotionDataVector vHorseOneHandSwordMotionData
			{
				{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
				{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
				{ HORSE_SKILL_SPLASH, "skill_splash.msa", 0 },
			};

			__LoadMotionData(pRaceData, vHorseOneHandSwordMotionData, CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, (c_stPathName + "horse_onehand_sword/"));
			__LoadHorseComboType(pRaceData, CRaceMotionData::MODE_HORSE_ONEHAND_SWORD);
		}

		// HORSE_DUALHAND_SWORD
		{
			MotionDataVector vHorseTwoHandSwordMotionData
			{
				{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
				{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
				{ HORSE_SKILL_SPLASH, "skill_splash.msa", 0 },
			};

			__LoadMotionData(pRaceData, vHorseTwoHandSwordMotionData, CRaceMotionData::MODE_HORSE_DUALHAND_SWORD, (c_stPathName + "horse_dualhand_sword/"));
			__LoadHorseComboType(pRaceData, CRaceMotionData::MODE_HORSE_DUALHAND_SWORD);
		}

		// HORSE_BOW
		{
			MotionDataVector vHorseBowMotionData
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

			__LoadMotionData(pRaceData, vHorseBowMotionData, CRaceMotionData::MODE_HORSE_BOW, (c_stPathName + "horse_bow/"));
			__LoadHorseComboType(pRaceData, CRaceMotionData::MODE_HORSE_BOW);
		}
	}

	// BONE
	pRaceData->RegisterAttachingBoneName(CRaceData::PART_WEAPON, "equip_right");
	pRaceData->RegisterAttachingBoneName(CRaceData::PART_WEAPON_LEFT, "equip_left");
#if defined(ENABLE_SASH_SYSTEM)
	pRaceData->RegisterAttachingBoneName(CRaceData::PART_SASH, "Bip01 Spine2");
#endif
}

void CPythonLoading::__LoadSuraEx(const std::string& c_stPathName)
{
	CRaceData* pRaceData = CRaceManager::Instance().GetSelectedRaceDataPointer();
	if (pRaceData == nullptr)
		return;

	// GENERAL MODE
	{
		__SetIntroMotions(pRaceData, c_stPathName);
		__SetGeneralMotion(pRaceData, c_stPathName);

		MotionDataVector vGeneralMotionData
		{
			{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack.msa", 50 },
			{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack_1.msa", 50 },
		};

		__LoadMotionData(pRaceData, vGeneralMotionData, CRaceMotionData::MODE_GENERAL, (c_stPathName + "general/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_GENERAL);
	}

	// SKILL
	{
		MotionDataVector vSkillMotionData;
		vSkillMotionData.clear();

		std::vector<SkillGradeMotionData> vSkillGradeMotionData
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

		// Skill Grade Motions
		for (BYTE bSkillEffectIndex = 0; bSkillEffectIndex < CPythonSkill::SKILL_EFFECT_COUNT; bSkillEffectIndex++)
		{
			for (SkillGradeMotionData& it : vSkillGradeMotionData)
			{
				std::string stEndString = "";
				if (bSkillEffectIndex != 0)
					stEndString = "_" + std::to_string(bSkillEffectIndex + 1);

				SMotionData MotionData;
				MotionData.wMotionIndex = CRaceMotionData::NAME_SKILL + (bSkillEffectIndex * CPythonSkill::SKILL_GRADEGAP) + it.first;
				MotionData.stFileName = std::string(it.second + stEndString + ".msa");
				MotionData.bPercentage = 0;

				vSkillMotionData.emplace_back(MotionData);
			}
		}

		// Guild Skill Motions
		for (const SMotionData& it : g_vGuildSkillMotionData)
			vSkillMotionData.emplace_back(it);

		__LoadMotionData(pRaceData, vSkillMotionData, CRaceMotionData::MODE_GENERAL, (c_stPathName + "skill/"));
	}

	// EMOTION
	__RegisterEmotionAnis(pRaceData, c_stPathName);

	// ONEHAND_SWORD BATTLE
	{
		MotionDataVector vOneHandSwordMotionData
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

		__LoadMotionData(pRaceData, vOneHandSwordMotionData, CRaceMotionData::MODE_ONEHAND_SWORD, (c_stPathName + "onehand_sword/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_ONEHAND_SWORD);
	}

	// FISHING
	__LoadFishing(pRaceData, c_stPathName);

	// HORSE
	{
		MotionDataVector vHorseMotionData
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
			{ HORSE_SKILL_SPLASH, "skill_splash.msa", 0 },
		};

		__LoadMotionData(pRaceData, vHorseMotionData, CRaceMotionData::MODE_HORSE, (c_stPathName + "horse/"));

		// HORSE_ONEHAND_SWORD
		{
			MotionDataVector vHorseOneHandSwordMotionData
			{
				{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
				{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
			};

			__LoadMotionData(pRaceData, vHorseOneHandSwordMotionData, CRaceMotionData::MODE_HORSE_ONEHAND_SWORD, (c_stPathName + "horse_onehand_sword/"));
			__LoadHorseComboType(pRaceData, CRaceMotionData::MODE_HORSE_ONEHAND_SWORD);
		}
	}

	// BONE
	pRaceData->RegisterAttachingBoneName(CRaceData::PART_WEAPON, "equip_right");
#if defined(ENABLE_SASH_SYSTEM)
	pRaceData->RegisterAttachingBoneName(CRaceData::PART_SASH, "Bip01 Spine2");
#endif
}

void CPythonLoading::__LoadShamanEx(const std::string& c_stPathName)
{
	CRaceData* pRaceData = CRaceManager::Instance().GetSelectedRaceDataPointer();
	if (pRaceData == nullptr)
		return;

	// GENERAL MODE
	{
		__SetIntroMotions(pRaceData, c_stPathName);
		__SetGeneralMotion(pRaceData, c_stPathName);

		MotionDataVector vGeneralMotionData
		{
			{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack.msa", 50 },
			{ CRaceMotionData::NAME_COMBO_ATTACK_1, "attack_1.msa", 50 },
		};

		__LoadMotionData(pRaceData, vGeneralMotionData, CRaceMotionData::MODE_GENERAL, (c_stPathName + "general/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_GENERAL);
	}

	// SKILL
	{
		MotionDataVector vSkillMotionData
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
		};

		std::vector<SkillGradeMotionData> vSkillGradeMotionData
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

		// Grade Skills
		for (BYTE bSkillEffectIndex = 1; bSkillEffectIndex < CPythonSkill::SKILL_EFFECT_COUNT; bSkillEffectIndex++)
		{
			for (SkillGradeMotionData& it : vSkillGradeMotionData)
			{
				std::string stEndString = "_" + std::to_string(bSkillEffectIndex + 1);

				SMotionData MotionData;
				MotionData.wMotionIndex = CRaceMotionData::NAME_SKILL + (bSkillEffectIndex * CPythonSkill::SKILL_GRADEGAP) + it.first;
				MotionData.stFileName = std::string(it.second + stEndString + ".msa");
				MotionData.bPercentage = 0;

				vSkillMotionData.emplace_back(MotionData);
			}
		}

		// Guild Skill Motions
		for (const SMotionData& it : g_vGuildSkillMotionData)
			vSkillMotionData.emplace_back(it);

		__LoadMotionData(pRaceData, vSkillMotionData, CRaceMotionData::MODE_GENERAL, (c_stPathName + "skill/"));
	}

	// EMOTION
	__RegisterEmotionAnis(pRaceData, c_stPathName);

	// FAN BATTLE
	{
		MotionDataVector vFanMotionData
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

		__LoadMotionData(pRaceData, vFanMotionData, CRaceMotionData::MODE_FAN, (c_stPathName + "fan/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_FAN);
	}

	// BELL BATTLE
	{
		MotionDataVector vBellMotionData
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

		__LoadMotionData(pRaceData, vBellMotionData, CRaceMotionData::MODE_BELL, (c_stPathName + "bell/"));
		__LoadComboType(pRaceData, CRaceMotionData::MODE_BELL);
	}

	// FISHING
	__LoadFishing(pRaceData, c_stPathName);

	// HORSE
	{
		MotionDataVector vHorseMotionData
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
			{ HORSE_SKILL_SPLASH, "skill_splash.msa", 0 },									 
		};

		__LoadMotionData(pRaceData, vHorseMotionData, CRaceMotionData::MODE_HORSE, (c_stPathName + "horse/"));

		// HORSE_FAN
		{
			MotionDataVector vHorseFanMotionData
			{
				{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
				{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
			};

			__LoadMotionData(pRaceData, vHorseFanMotionData, CRaceMotionData::MODE_HORSE_FAN, (c_stPathName + "horse_fan/"));
			__LoadHorseComboType(pRaceData, CRaceMotionData::MODE_HORSE_FAN);
		}

		// HORSE_BELL
		{
			MotionDataVector vHorseBellMotionData
			{
				{ CRaceMotionData::NAME_COMBO_ATTACK_1, "combo_01.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_2, "combo_02.msa", 0 },
				{ CRaceMotionData::NAME_COMBO_ATTACK_3, "combo_03.msa", 0 },
				{ HORSE_SKILL_WILDATTACK, "skill_wildattack.msa", 0 },
			};

			__LoadMotionData(pRaceData, vHorseBellMotionData, CRaceMotionData::MODE_HORSE_BELL, (c_stPathName + "horse_bell/"));
			__LoadHorseComboType(pRaceData, CRaceMotionData::MODE_HORSE_BELL);
		}
	}

	// BONE
	pRaceData->RegisterAttachingBoneName(CRaceData::PART_WEAPON, "equip_right");
	pRaceData->RegisterAttachingBoneName(CRaceData::PART_WEAPON_LEFT, "equip_left");
#if defined(ENABLE_SASH_SYSTEM)
	pRaceData->RegisterAttachingBoneName(CRaceData::PART_SASH, "Bip01 Spine2");
#endif
}

void CPythonLoading::__LoadMotionData(CRaceData* pRaceData, MotionDataVector& vMotionData, WORD wMotionMode, const std::string& rstFullPath)
{
	if (vMotionData.empty())
		return;
	
	CRaceManager::Instance().SetPathName(rstFullPath.c_str());
	pRaceData->RegisterMotionMode(wMotionMode);
	for (const SMotionData& it : vMotionData)
		__RegisterCacheMotionData(pRaceData, wMotionMode, it.wMotionIndex, it.stFileName.c_str(), it.bPercentage);
}

void CPythonLoading::__RegisterCacheMotionData(CRaceData* pRaceData, WORD wMotionMode, WORD wMotionIndex, const std::string& c_stFileName, BYTE bPercentage)
{
	const char* c_szFullFileName = CRaceManager::Instance().GetFullPathFileName(c_stFileName.c_str());
	const CGraphicThing* c_pMotionThing = pRaceData->RegisterMotionData(wMotionMode, wMotionIndex, c_szFullFileName, bPercentage);
	if (c_pMotionThing && g_bCacheMotionData)
		CResourceManager::Instance().LoadStaticCache(c_pMotionThing->GetFileName());
}

void CPythonLoading::__SetIntroMotions(CRaceData* pRaceData, const std::string& c_stPathName)
{
	CRaceManager::Instance().SetPathName((c_stPathName + "intro/").c_str());
	pRaceData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const SMotionData& it : g_vIntroMotionData)
		__RegisterCacheMotionData(pRaceData, CRaceMotionData::MODE_GENERAL, it.wMotionIndex, it.stFileName.c_str(), it.bPercentage);
}

void CPythonLoading::__SetGeneralMotion(CRaceData* pRaceData, const std::string& c_stPathName)
{
	CRaceManager::Instance().SetPathName((c_stPathName + "general/").c_str());
	pRaceData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const SMotionData& it : g_vGeneralMotionData)
		__RegisterCacheMotionData(pRaceData, CRaceMotionData::MODE_GENERAL, it.wMotionIndex, it.stFileName, it.bPercentage);
}

void CPythonLoading::__SetNewGeneralMotion(CRaceData* pRaceData, const std::string& c_stPathName)
{
	CRaceManager::Instance().SetPathName((c_stPathName + "general/").c_str());
	pRaceData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	for (const SMotionData& it : g_vNewGeneralMotionData)
		__RegisterCacheMotionData(pRaceData, CRaceMotionData::MODE_GENERAL, it.wMotionIndex, it.stFileName, it.bPercentage);
}

// NOTE : Loads Actions and Wedding Actions
void CPythonLoading::__RegisterEmotionAnis(CRaceData* pRaceData, const std::string& c_stPathName)
{
	__LoadAction(pRaceData, c_stPathName);
	__LoadWedding(pRaceData, c_stPathName);
}

void CPythonLoading::__LoadAction(CRaceData* pRaceData, const std::string& c_stPathName)
{
	CRaceManager::Instance().SetPathName((c_stPathName + "action/").c_str());
	pRaceData->RegisterMotionMode(CRaceMotionData::MODE_GENERAL);
	
	// Actions
	for (const SMotionData& it : g_vActionMotionData)
		__RegisterCacheMotionData(pRaceData, CRaceMotionData::MODE_GENERAL, it.wMotionIndex, it.stFileName, it.bPercentage);
	
	// Wedding Actions
	pRaceData->RegisterMotionMode(CRaceMotionData::MODE_WEDDING_DRESS);
	for (const SMotionData& it : g_vActionMotionData)
		__RegisterCacheMotionData(pRaceData, CRaceMotionData::MODE_WEDDING_DRESS, it.wMotionIndex, it.stFileName, it.bPercentage);
}

void CPythonLoading::__LoadWedding(CRaceData* pRaceData, const std::string& c_stPathName)
{
	CRaceManager::Instance().SetPathName((c_stPathName + "wedding/").c_str());
	pRaceData->RegisterMotionMode(CRaceMotionData::MODE_WEDDING_DRESS);
	
	// Wedding
	for (const SMotionData& it : g_vWeddingMotionData)
		__RegisterCacheMotionData(pRaceData, CRaceMotionData::MODE_WEDDING_DRESS, it.wMotionIndex, it.stFileName, it.bPercentage);
}

void CPythonLoading::__LoadFishing(CRaceData* pRaceData, const std::string& c_stPathName)
{
	CRaceManager::Instance().SetPathName((c_stPathName + "fishing/").c_str());
	pRaceData->RegisterMotionMode(CRaceMotionData::MODE_FISHING);
	
	for (const SMotionData& it : g_vFishingMotionData)
		__RegisterCacheMotionData(pRaceData, CRaceMotionData::MODE_FISHING, it.wMotionIndex, it.stFileName, it.bPercentage);
}

void CPythonLoading::__LoadComboType(CRaceData* pRaceData, WORD wMotionMode)
{
	switch (wMotionMode)
	{
	case CRaceMotionData::MODE_GENERAL:
	{
		// Combo Type 1
		pRaceData->ReserveComboAttack(wMotionMode, COMBO_TYPE_1, 1);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	}
	break;
	case CRaceMotionData::MODE_ONEHAND_SWORD:
	case CRaceMotionData::MODE_TWOHAND_SWORD:
	case CRaceMotionData::MODE_FAN:
	case CRaceMotionData::MODE_BELL:
	{
		// Combo Type 1
		pRaceData->ReserveComboAttack(wMotionMode, COMBO_TYPE_1, 4);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_4);
		// Combo Type 2
		pRaceData->ReserveComboAttack(wMotionMode, COMBO_TYPE_2, 5);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_2, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_2, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_2, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_2, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_2, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_7);
		// Combo Type 3
		pRaceData->ReserveComboAttack(wMotionMode, COMBO_TYPE_3, 6);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_6);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_6, CRaceMotionData::NAME_COMBO_ATTACK_4);
	}
	break;
	case CRaceMotionData::MODE_DUALHAND_SWORD:
	{
		// Combo Type 1
		pRaceData->ReserveComboAttack(wMotionMode, COMBO_TYPE_1, 4);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_4);
		// Combo Type 2
		pRaceData->ReserveComboAttack(wMotionMode, COMBO_TYPE_2, 5);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_2, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_2, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_2, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_2, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_2, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_7);
		// Combo Type 3
		pRaceData->ReserveComboAttack(wMotionMode, COMBO_TYPE_3, 6);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_4, CRaceMotionData::NAME_COMBO_ATTACK_5);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_5, CRaceMotionData::NAME_COMBO_ATTACK_6);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_3, COMBO_INDEX_6, CRaceMotionData::NAME_COMBO_ATTACK_8);
	}
	break;
	case CRaceMotionData::MODE_BOW:
	{
		// Combo Type 1
		pRaceData->ReserveComboAttack(wMotionMode, COMBO_TYPE_1, 1);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	}
	break;
	}
}

void CPythonLoading::__LoadHorseComboType(CRaceData* pRaceData, WORD wMotionMode)
{
	switch (wMotionMode)
	{
	case CRaceMotionData::MODE_HORSE_ONEHAND_SWORD:
	case CRaceMotionData::MODE_HORSE_TWOHAND_SWORD:
	case CRaceMotionData::MODE_HORSE_DUALHAND_SWORD:
	case CRaceMotionData::MODE_HORSE_FAN:
	case CRaceMotionData::MODE_HORSE_BELL:
	{
		// Horse Combo Type 1
		pRaceData->ReserveComboAttack(wMotionMode, COMBO_TYPE_1, 3);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_2, CRaceMotionData::NAME_COMBO_ATTACK_2);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_3, CRaceMotionData::NAME_COMBO_ATTACK_3);
	}
	break;
	case CRaceMotionData::MODE_HORSE_BOW:
	{
		// Horse Combo Type 1
		pRaceData->ReserveComboAttack(wMotionMode, COMBO_TYPE_1, 3);
		pRaceData->RegisterComboAttack(wMotionMode, COMBO_TYPE_1, COMBO_INDEX_1, CRaceMotionData::NAME_COMBO_ATTACK_1);
	}
	break;
	}
}

void CPythonLoading::__RegisterDungeonMapName()
{
	CPythonBackground& rkBackground = CPythonBackground::Instance();
	if (!rkBackground.IsMapReady())
		return;
	
	for (const std::string& stMapName : g_vDungeonMapName)
		rkBackground.RegisterDungeonMapName(stMapName.c_str());
}

void CPythonLoading::__RegisterTitleName()
{
	BYTE bIndex = 0;
	for (const std::string& stTitle : g_vTitleName)
		CInstanceBase::RegisterTitleName(bIndex++, GetLocaleInfoString(stTitle));
}

void CPythonLoading::__RegisterColor()
{
	for (const std::pair<const BYTE, D3DCOLORVALUE>& it : g_mNameColor)
		CInstanceBase::RegisterNameColor(it.first, it.second.r, it.second.g, it.second.b);

	for (const std::pair<const BYTE, D3DCOLORVALUE>& it : g_mTitleNameColor)
		CInstanceBase::RegisterTitleColor(it.first, it.second.r, it.second.g, it.second.b);
}

void CPythonLoading::__RegisterEmotionIcon()
{
	for (const std::pair<const WORD, std::string>& it : g_vEmotionIcon)
	{
		CGraphicImage* pImage = dynamic_cast<CGraphicImage*>(CResourceManager::Instance().GetResourcePointer(it.second.c_str()));
		m_kMap_iEmotionIndex_pkIconImage.emplace(std::make_pair(it.first, pImage));
	}
}

void CPythonLoading::RegisterSkills(const BYTE c_bJob, const BYTE c_bSkillGroupIndex, const BYTE c_bEmpire)
{
	if (c_bJob < 0 || c_bJob >= NRaceData::JOB_MAX_NUM)
		return;

	// Player Skills
	if (g_vMapPlayerSkillIndex.find(c_bJob) != g_vMapPlayerSkillIndex.end() &&
		g_vMapPlayerSkillIndex.at(c_bJob).find(c_bSkillGroupIndex) != g_vMapPlayerSkillIndex.at(c_bJob).end())
	{
		const SkillIndexVector& c_vPlayerSkillIndex = g_vMapPlayerSkillIndex.at(c_bJob).at(c_bSkillGroupIndex);
		for (std::size_t nIndex = 0; nIndex < c_vPlayerSkillIndex.size(); nIndex++)
		{
			// 7번 8번 스킬은 여기서 설정하면 안됨
			if (nIndex != 6 && nIndex != 7)
				CPythonPlayer::Instance().SetSkill(nIndex + 1, c_vPlayerSkillIndex[nIndex]);
		}
	}

	// Support Skills
	const SkillIndexVector& c_vSupportSkillIndex = g_vSupportSkillIndex;
	for (std::size_t nIndex = 0; nIndex < c_vSupportSkillIndex.size(); nIndex++)
		CPythonPlayer::Instance().SetSkill(nIndex + 100 + 1, c_vSupportSkillIndex[nIndex]);

	// Language Skill
	if (c_bEmpire != 0)
	{
		SkillIndexVector vLanguageSkillList;
		vLanguageSkillList.clear();

		for (BYTE nIndex = 0; nIndex < 3; nIndex++)
		{
			if ((nIndex + 1) != c_bEmpire)
				vLanguageSkillList.emplace_back(c_iSkillIndex_Language1 + nIndex);
		}

		for (std::size_t nIndex = 0; nIndex < vLanguageSkillList.size(); nIndex++)
		{
			CPythonPlayer::Instance().SetSkill(107 + nIndex, vLanguageSkillList[nIndex]);
		}
	}

	// Guild Skills
	{
		// Passive
		const SkillIndexVector& c_vPassiveGuildSkillIndex = g_vMapGuildSkillIndex.at("PASSIVE");
		for (std::size_t nIndex = 0; nIndex < c_vPassiveGuildSkillIndex.size(); nIndex++)
			CPythonPlayer::Instance().SetSkill(200 + nIndex, c_vPassiveGuildSkillIndex[nIndex]);

		// Active
		const SkillIndexVector& c_vActiveGuildSkillIndex = g_vMapGuildSkillIndex.at("ACTIVE");
		for (std::size_t nIndex = 0; nIndex < c_vActiveGuildSkillIndex.size(); nIndex++)
			CPythonPlayer::Instance().SetSkill(210 + nIndex, c_vActiveGuildSkillIndex[nIndex]);
	}
}

PyObject* loadingRegisterSkill(PyObject* poSelf, PyObject* poArgs)
{
	BYTE bRace;
	if (!PyTuple_GetByte(poArgs, 0, &bRace))
		return Py_BuildException();

	BYTE bSkillGroup;
	if (!PyTuple_GetByte(poArgs, 1, &bSkillGroup))
		return Py_BuildException();

	BYTE bEmpire;
	if (!PyTuple_GetByte(poArgs, 2, &bEmpire))
		return Py_BuildException();

	CPythonLoading::Instance().RegisterSkills(static_cast<BYTE>(RaceToJob(bRace)), bSkillGroup, bEmpire);
	return Py_BuildNone();
}

void initLoading()
{
	static PyMethodDef s_methods[] =
	{
		{ "RegisterSkill", loadingRegisterSkill, METH_VARARGS, },
		{ nullptr, nullptr, 0 },
	};

	PyObject* poModule = Py_InitModule("loading", s_methods);

	PyModule_AddIntConstant(poModule, "JOB_WARRIOR", NRaceData::JOB_WARRIOR);
	PyModule_AddIntConstant(poModule, "JOB_ASSASSIN", NRaceData::JOB_ASSASSIN);
	PyModule_AddIntConstant(poModule, "JOB_SURA", NRaceData::JOB_SURA);
	PyModule_AddIntConstant(poModule, "JOB_SHAMAN", NRaceData::JOB_SHAMAN);

	PyModule_AddIntConstant(poModule, "RACE_WARRIOR_M", CRaceData::RACE_WARRIOR_M);
	PyModule_AddIntConstant(poModule, "RACE_ASSASSIN_W", CRaceData::RACE_ASSASSIN_W);
	PyModule_AddIntConstant(poModule, "RACE_SURA_M", CRaceData::RACE_SURA_M);
	PyModule_AddIntConstant(poModule, "RACE_SHAMAN_W", CRaceData::RACE_SHAMAN_W);
	PyModule_AddIntConstant(poModule, "RACE_WARRIOR_W", CRaceData::RACE_WARRIOR_W);
	PyModule_AddIntConstant(poModule, "RACE_ASSASSIN_M", CRaceData::RACE_ASSASSIN_M);
	PyModule_AddIntConstant(poModule, "RACE_SURA_W", CRaceData::RACE_SURA_W);
	PyModule_AddIntConstant(poModule, "RACE_SHAMAN_M", CRaceData::RACE_SHAMAN_M);

	PyModule_AddIntConstant(poModule, "RACE_MAX_NUM", CRaceData::RACE_MAX_NUM);
}
