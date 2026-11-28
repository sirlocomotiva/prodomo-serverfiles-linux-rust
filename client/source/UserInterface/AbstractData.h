#pragma once
#include "StdAfx.h"
#include "../EterLib/ResourceManager.h"
#include "../EterLib/GrpImage.h"
#include "InstanceBase.h"
#include "../EffectLib/EffectManager.h"
#include "../EterPack/EterPackManager.h"
#include "PythonSkill.h"
#include "../gamelib/RaceManager.h"
#include "PythonItem.h"
#include "PythonPlayer.h"
#include "PythonSystem.h"
#include "PythonBackground.h"
#include "PythonNonPlayer.h"
#include "PythonNetworkStream.h"
#define RACEHEIGHT "race_height.txt"

enum AbstractConfig
{
	RACE_WARRIOR_M = 0, RACE_ASSASSIN_W = 1, RACE_SURA_M = 2, RACE_SHAMAN_W = 3, RACE_WARRIOR_W = 4, RACE_ASSASSIN_M = 5, RACE_SURA_W = 6, RACE_SHAMAN_M = 7,
	COMBO_TYPE_1 = 0, COMBO_TYPE_2 = 1, COMBO_TYPE_3 = 2, COMBO_INDEX_1 = 0, COMBO_INDEX_2 = 1, COMBO_INDEX_3 = 2, COMBO_INDEX_4 = 3, COMBO_INDEX_5 = 4, COMBO_INDEX_6 = 5,
	FILE_MAX_NUM = 70, BONE_MAX_NUM = 24,
};

class AbstractData
{
	public:
		typedef std::array<BYTE, 3> RGB;
		typedef std::map<int, RGB> TNameColorDict;

	private:
		typedef struct SEffect
		{
			UINT uiType;
			char stBone[BONE_MAX_NUM];
			char stEffect[FILE_MAX_NUM];
		} TEffect;

		typedef struct SEffect2
		{
			UINT uiType;
			char stBone[BONE_MAX_NUM];
			char stEffect[FILE_MAX_NUM];
		} TEffect2;

		typedef struct SRaceData
		{
			DWORD dwRace;
			char MSMFile[FILE_MAX_NUM];
			char IntroMotion[FILE_MAX_NUM];
		} TSRaceData;

		typedef struct SIntroMotion
		{
			int MotionIndex;
			char MotionFileName[FILE_MAX_NUM];
			BYTE Percentage;
		} TSIntroMotions;

		typedef struct SSoundData
		{
			DWORD dwType;
			char SoundName[FILE_MAX_NUM];
		} TSSoundData;

		typedef struct SFly
		{
			DWORD dwIndex;
			BYTE byType;
			char stName[FILE_MAX_NUM];
		} TFly;

		typedef struct SMotion
		{
			int wMotionIndex;
			char stName[FILE_MAX_NUM];
			BYTE byPercentage;
		} TMotion;

	private:
		const static bool LoadMainData();
		const static bool InitSoundData();
		const static bool InitDungeonNames();
		const static bool LoadGameEffect();
		const static bool LoadActions(char stFolder[FILE_MAX_NUM]);
		const static bool LoadGeneralMotions(char stFolder[FILE_MAX_NUM]);
		const static bool LoadPlayableWarrior(DWORD dwRace, char stFolder[FILE_MAX_NUM]);
		const static bool LoadPlayableAssassin(DWORD dwRace, char stFolder[FILE_MAX_NUM]);
		const static bool LoadPlayableSura(DWORD dwRace, char stFolder[FILE_MAX_NUM]);
		const static bool LoadPlayableShaman(DWORD dwRace, char stFolder[FILE_MAX_NUM]);
#ifdef ENABLE_RACE_HEIGHT
		const static bool InitRaceHeight(const char* c_szFileName);
#endif

		const static bool InitNameColor();
		const static bool InitTitleColor();

	public:
		const static bool ApplicationStart();
		static void InitSkillData(DWORD dwRace, BYTE skill_group, BYTE empire);
		const static bool InitNonPlayers(const char* c_szFileName);
};
