#pragma once

#include "../GameLib/RaceData.h"
#include "../GameLib/RaceMotionData.h"

#include <mutex>
#include <future>
#include <thread>
#include <chrono>
#include <regex>
#include "PythonLoadingUtils.hpp"

class CPythonLoading : public CSingleton<CPythonLoading>
{
public:
	CPythonLoading();
	virtual ~CPythonLoading();

	void BeginThreadLoading();
	void JoinThreadLoading();
	void EndThreadLoading();
	void RegisterSkills(const BYTE c_bJob, const BYTE c_bSkillGroupIndex, const BYTE c_bEmpire);

private:
	static void __LoadData();

	static void __Initialize();
	static void __LoadSound();
	static void __LoadEffect();
	static void __LoadNPCList();
	static void __LoadRaceHeight();

	static void __LoadRace();
	static void __LoadWarriorEx(const std::string& c_stPathName);
	static void __LoadAssassinEx(const std::string& c_stPathName);
	static void __LoadSuraEx(const std::string& c_stPathName);
	static void __LoadShamanEx(const std::string& c_stPathName);
	static void __LoadWolfmanEx(const std::string& c_stPathName);

	static void __LoadComboType(CRaceData* pRaceData, WORD wMotionMode);
	static void __LoadHorseComboType(CRaceData* pRaceData, WORD wMotionMode);

	static void __SetIntroMotions(CRaceData* pRaceData, const std::string& c_stPathName);
	static void __SetGeneralMotion(CRaceData* pRaceData, const std::string& c_stPathName);
	static void __SetNewGeneralMotion(CRaceData* pRaceData, const std::string& c_stPathName);

	static void __LoadMotionData(CRaceData* pRaceData, MotionDataVector& vMotionData, WORD wMotionMode, const std::string& rstFullPath);
	static void __RegisterCacheMotionData(CRaceData* pRaceData, WORD wMotionMode, WORD wMotionIndex, const std::string& c_stFileName, BYTE bPercentage);

	static void __RegisterEmotionAnis(CRaceData* pRaceData, const std::string& c_stPathName);
	static void __LoadAction(CRaceData* pRaceData, const std::string& c_stPathName);
	static void __LoadWedding(CRaceData* pRaceData, const std::string& c_stPathName);
	static void __LoadFishing(CRaceData* pRaceData, const std::string& c_stPathName);

	static void __RegisterDungeonMapName();
	static void __RegisterTitleName();
#if defined(ENABLE_SHOW_LIDER_AND_GENERAL_GUILD)
	static void __RegisterGuildLeaderGradeName();
#endif
	static void __RegisterColor();
	static void __RegisterEmotionIcon();

private:
	static std::mutex ms_mutex;

protected:
	std::thread ms_thread;
	std::atomic<bool> ms_thread_load, ms_thread_joined;
};