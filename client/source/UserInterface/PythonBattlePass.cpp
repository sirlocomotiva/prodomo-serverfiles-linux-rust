#include "StdAfx.h"

#ifdef ENABLE_BATTLE_PASS
#include "PythonNetworkStream.h"
#include "../eterPack/EterPackManager.h"
#include "PythonBattlePass.h"

#ifdef max
#undef max
#endif

#ifdef min
#undef min
#endif

#include <rapidjson/document.h>
#include <rapidjson/istreamwrapper.h>
#include <rapidjson/error/en.h>

EBattlePassMissionTypes getMissionType(const std::string& missionTypeString) {
	static const std::map<std::string, EBattlePassMissionTypes> missionTypeMap = {
		{"KILL", MISSION_TYPE_KILL},
		{"SELL", MISSION_TYPE_SELL},
		{"DESTROY", MISSION_TYPE_ITEM_DESTROY},
		{"DROP", MISSION_TYPE_ITEM_DROP},
		{"CRAFT", MISSION_TYPE_CRAFT},
		{"CHEST_OPEN", MISSION_TYPE_CHEST_OPEN},
		{"USE_ITEM", MISSION_TYPE_USE_ITEM},
		{"FINISH_DUNGEON", MISSION_TYPE_FINISH_DUNGEON},
		{"POLYMORPH", MISSION_TYPE_POLYMORPH},
		{"MESSAGES", MISSION_TYPE_MESSAGES},
		{"PLAYTIME", MISSION_TYPE_PLAYTIME}
	};

	auto it = missionTypeMap.find(missionTypeString);
	if (it != missionTypeMap.end()) {
		return it->second;
	}
	// Default value if mission type string is not found
	return MISSION_TYPE_KILL;
}

EBattlePassMissionTypeSpecific getMissionTypeSpecific(const std::string& missionTypeSpecificString) {
	if (missionTypeSpecificString == "SPECIFIC") {
		return MISSION_TYPE_SPECIFIC;
	}
	else if (missionTypeSpecificString == "GLOBAL") {
		return MISSION_TYPE_GLOBAL;
	}

	return MISSION_TYPE_SPECIFIC;
}

EBattlePassMissionTime getMissionTime(const std::string& missionTimeString) {
	if (missionTimeString == "DAILY") {
		return MISSION_TIME_DAILY;
	}
	else if (missionTimeString == "WEEKLY") {
		return MISSION_TIME_WEEKLY;
	}

	return MISSION_TIME_DAILY;
}

CPythonBattlePass::CPythonBattlePass()
{
	missionMap.clear();
	playerBattlePass.clear();
}

CPythonBattlePass::~CPythonBattlePass()
{
	missionMap.clear();
	playerBattlePass.clear();
}

bool CPythonBattlePass::Initialize(const char* filename)
{
	if (!missionMap.empty())
		missionMap.clear();

	const VOID* pvData;
	CMappedFile kFile;
	if (!CEterPackManager::Instance().Get(kFile, filename, &pvData))
		return false;

	rapidjson::Document document;
	document.Parse(reinterpret_cast<const char*>(pvData), kFile.Size());

    if (document.HasMember("Settings") && document["Settings"].IsObject()) {
        rapidjson::Value& settings = document["Settings"];

        if (settings.HasMember("maxDailyMissions") && settings["maxDailyMissions"].IsUint())
            battlePassSettings.maxDailyMissions = static_cast<uint8_t>(settings["maxDailyMissions"].GetUint());
        else {
            TraceError("Missing or invalid 'maxDailyMissions' value in JSON.");
            return false;
        }

        if (settings.HasMember("maxWeeklyMissions") && settings["maxWeeklyMissions"].IsUint())
            battlePassSettings.maxWeeklyMissions = static_cast<uint8_t>(settings["maxWeeklyMissions"].GetUint());
        else {
            TraceError("Missing or invalid 'maxWeeklyMissions' value in JSON.");
            return false;
        }

        if (settings.HasMember("endTime") && settings["endTime"].IsUint())
            battlePassSettings.endTime = settings["endTime"].GetUint();
        else {
            TraceError("Missing or invalid 'endTime' value in JSON.");
            return false;
        }

    	if (settings.HasMember("rewardsFree") && settings["rewardsFree"].IsArray()) {
    		rapidjson::Value& rewards = settings["rewardsFree"];

    		for (rapidjson::SizeType i = 0; i < rewards.Size(); i++) {
    			if (rewards[i].IsArray() && rewards[i].Size() == 2 &&
					rewards[i][0].IsUint() && rewards[i][1].IsUint()) {
    				uint32_t rewardId = rewards[i][0].GetUint();
    				uint32_t rewardAmount = rewards[i][1].GetUint();

					battlePassSettings.rewardsFree.push_back(std::make_pair(rewardId, rewardAmount));
					} else {
						TraceError("Invalid reward format at index ", i, " in 'rewards' array.");
						return false;
					}
    		}
    	} else {
    		TraceError("Missing or invalid 'rewards' array in JSON.");
    		return false;
    	}

    	if (settings.HasMember("rewardsPremium") && settings["rewardsPremium"].IsArray()) {
    		rapidjson::Value& rewards = settings["rewardsPremium"];

    		for (rapidjson::SizeType i = 0; i < rewards.Size(); i++) {
    			if (rewards[i].IsArray() && rewards[i].Size() == 2 &&
					rewards[i][0].IsUint() && rewards[i][1].IsUint()) {
    				uint32_t rewardId = rewards[i][0].GetUint();
    				uint32_t rewardAmount = rewards[i][1].GetUint();

    				battlePassSettings.rewardsPremium.push_back(std::make_pair(rewardId, rewardAmount));
					} else {
						TraceError("Invalid reward format at index ", i, " in 'rewards' array.");
						return false;
					}
    		}
    	} else {
    		TraceError("Missing or invalid 'rewards' array in JSON.");
    		return false;
    	}
    }
    else {
        TraceError("Missing or invalid 'Settings' object in JSON.");
        return false;
    }

    if (document.HasMember("missions") && document["missions"].IsArray()) {
        rapidjson::Value& missions = document["missions"];

        for (rapidjson::SizeType i = 0; i < missions.Size(); i++) {
            if (missions[i].IsObject()) {
                TBattlePassParser mission;
                mission.id = i;

                if (missions[i].HasMember("missionType") && missions[i]["missionType"].IsString())
                    mission.missionType = getMissionType(missions[i]["missionType"].GetString());
                else {
                    TraceError("Missing or invalid 'missionType' value in mission ", i, " in JSON.");
                    return false;
                }

                if (missions[i].HasMember("missionSpecific") && missions[i]["missionSpecific"].IsString())
                    mission.missionSpecific = getMissionTypeSpecific(missions[i]["missionSpecific"].GetString());
                else {
                    TraceError("Missing or invalid 'missionSpecific' value in mission ", i, " in JSON.");
                    return false;
                }

                if (missions[i].HasMember("maxProgress") && missions[i]["maxProgress"].IsUint())
                    mission.maxProgress = missions[i]["maxProgress"].GetUint();
                else {
                    TraceError("Missing or invalid 'maxProgress' value in mission ", i, " in JSON.");
                    return false;
                }

                if (missions[i].HasMember("timeInfo") && missions[i]["timeInfo"].IsString())
                    mission.timeInfo = getMissionTime(missions[i]["timeInfo"].GetString());
                else {
                    TraceError("Missing or invalid 'timeInfo' value in mission ", i, " in JSON.");
                    return false;
                }

                if (missions[i].HasMember("points") && missions[i]["points"].IsUint())
                    mission.pointsReward = missions[i]["points"].GetUint();
                else {
                    TraceError("Missing or invalid 'points' value in mission ", i, " in JSON.");
                    return false;
                }

                if (missions[i].HasMember("desc") && missions[i]["desc"].IsString())
                    mission.name = missions[i]["desc"].GetString();
                else {
                    TraceError("Missing or invalid 'desc' value in mission ", i, " in JSON.");
                    return false;
                }

				//TraceError("Loading Mission %s", mission.name);
				 
                missionMap[i] = mission;
            }
        }
    }
    else {
        TraceError("Missing or invalid 'missions' array in JSON.");
        return false;
    }

    return true;
}


void CPythonBattlePass::Destroy()
{
	missionMap.clear(); //Clear map
	playerBattlePass.clear();
}

const TBattlePassParser* CPythonBattlePass::GetBattlePassMap(uint32_t vnum)
{
	auto it = missionMap.find(vnum);
	if (it == missionMap.end())
		return NULL;

	return &it->second;
}

void CPythonBattlePass::UpdateBattlePass(const TPlayerBattlePass& info)
{
	playerBattlePass.push_back(info);
}

PyObject* battlepassGetPlayerInfo(PyObject* poSelf, PyObject* poArgs)
{
	int vnum;
	if (!PyTuple_GetInteger(poArgs, 0, &vnum))
		return Py_BuildException();

	const auto& [points, isPremium] = CPythonBattlePass::Instance().GetPointsAndPremium();
	return Py_BuildValue("ii", points, static_cast<uint8_t>(isPremium));
}

PyObject* battlepassGetMissionInfo(PyObject* poSelf, PyObject* poArgs)
{
	int vnum;
	if (!PyTuple_GetInteger(poArgs, 0, &vnum))
		return Py_BuildException();

	const TBattlePassParser* mission = CPythonBattlePass::Instance().GetBattlePassMap(vnum);
	if (!mission)
		return Py_BuildValue("iis", 0, 0, "None");

	return Py_BuildValue("iis", mission->maxProgress, mission->pointsReward, mission->name.c_str());
}

PyObject* battlepassGetMissions(PyObject* poSelf, PyObject* poArgs)
{
	const auto battlepassList = CPythonBattlePass::Instance().GetPlayerBattlePass();

	const auto list = PyList_New(battlepassList.size());

	int32_t i = 0;
	for (const auto& battlepass : battlepassList) {
		const auto dict = PyDict_New();
		PyDict_SetItem(dict, PyString_FromString("id"), Py_BuildValue("I", battlepass.missionID));
		PyDict_SetItem(dict, PyString_FromString("type"), Py_BuildValue("I", battlepass.type));

		PyList_SET_ITEM(list, i++, dict);
	}

	return Py_BuildValue("O", list);
}

PyObject* battlepassGetMissionProgress(PyObject* poSelf, PyObject* poArgs)
{
	uint16_t vnum;
	if (!PyTuple_GetInteger(poArgs, 0, &vnum))
		return Py_BuildException();

	const auto battlepassList = CPythonBattlePass::Instance().GetPlayerBattlePass();
    auto it = std::find_if(battlepassList.begin(), battlepassList.end(), [vnum](const TPlayerBattlePass& elem) {
        return elem.missionID == vnum;
    });

	if (it != battlepassList.end()) {
		return Py_BuildValue("iii", it->progress, it->endTime, it->type);
	}

	return Py_BuildValue("iii", 0, 0, 0);
}

PyObject* battlepassRewardsFree(PyObject* poSelf, PyObject* poArgs)
{
	const auto battlepassList = CPythonBattlePass::Instance().GetBattlePassSettings();

	const auto list = PyList_New(battlepassList.rewardsFree.size());

	int32_t i = 0;
	for (const auto& battlepass : battlepassList.rewardsFree) {
		const auto dict = PyDict_New();
		PyDict_SetItem(dict, PyString_FromString("vnum"), Py_BuildValue("I", battlepass.first));
		PyDict_SetItem(dict, PyString_FromString("count"), Py_BuildValue("I", battlepass.second));

		PyList_SET_ITEM(list, i++, dict);
	}

	return Py_BuildValue("O", list);
}

PyObject* battlepassRewardsPremium(PyObject* poSelf, PyObject* poArgs)
{
	const auto battlepassList = CPythonBattlePass::Instance().GetBattlePassSettings();

	const auto list = PyList_New(battlepassList.rewardsPremium.size());

	int32_t i = 0;
	for (const auto& battlepass : battlepassList.rewardsPremium) {
		const auto dict = PyDict_New();
		PyDict_SetItem(dict, PyString_FromString("vnum"), Py_BuildValue("I", battlepass.first));
		PyDict_SetItem(dict, PyString_FromString("count"), Py_BuildValue("I", battlepass.second));

		PyList_SET_ITEM(list, i++, dict);
	}

	return Py_BuildValue("O", list);
}
void initBattlePass()
{
	static PyMethodDef s_methods[] =
	{
		{ "GetMissionInfo",					battlepassGetMissionInfo,	METH_VARARGS },
		{ "GetMissions",					battlepassGetMissions,		METH_VARARGS },

		{ "GetRewardsFree",					battlepassRewardsFree,	METH_VARARGS },
		{ "GetRewardsPremium",					battlepassRewardsPremium,	METH_VARARGS },

		{ "GetMissionProgress",					battlepassGetMissionProgress,	METH_VARARGS },
		{ "GetPlayerInfo",					battlepassGetPlayerInfo,	METH_VARARGS },
		{ NULL, NULL, NULL },
	};

	PyObject * poModule = Py_InitModule("battlepass", s_methods);

}
#endif
