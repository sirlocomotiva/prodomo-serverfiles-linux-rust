#pragma once

// npc load
#define NPCLIST "npclist.txt"

// guild building load.
constexpr uint8_t GUILD_MATERIAL_NUM = 3;

class CPlayerSettingsModule
{
	public:
		enum EConfig
		{
			DUST_GAP = 250,
			HORSE_DUST_GAP = 500,
			RACE_WARRIOR_M = 0,
			RACE_ASSASSIN_W = 1,
			RACE_SURA_M = 2,
			RACE_SHAMAN_W = 3,
			RACE_WARRIOR_W = 4,
			RACE_ASSASSIN_M = 5,
			RACE_SURA_W = 6,
			RACE_SHAMAN_M = 7,
			COMBO_TYPE_1 = 0,
			COMBO_TYPE_2 = 1,
			COMBO_TYPE_3 = 2,
			COMBO_INDEX_1 = 0,
			COMBO_INDEX_2 = 1,
			COMBO_INDEX_3 = 2,
			COMBO_INDEX_4 = 3,
			COMBO_INDEX_5 = 4,
			COMBO_INDEX_6 = 5,
			FILE_MAX_NUM = 70,
			BONE_MAX_NUM = 24,
		};

		enum EGuildMaterialItems
		{
			MATERIAL_STONE_ID = 90010,
			MATERIAL_LOG_ID,
			MATERIAL_PLYWOOD_ID,
		};

		static const uint8_t getGuildMaterialIndex(const int32_t& vnum)
		{
			switch (vnum)
			{
			case MATERIAL_STONE_ID:
			case MATERIAL_LOG_ID:
			case MATERIAL_PLYWOOD_ID:
				return vnum - 90010;
			}

			return -1;
		}
	public:
		typedef std::array<BYTE, 3> RGB;
		typedef std::map<int, RGB> TNameColorDict;
		typedef std::map<int, RGB> TPrestigeColor;

	private:

		typedef struct SEffect
		{
			UINT uiType;
			char stBone[BONE_MAX_NUM];
			char stEffect[FILE_MAX_NUM];
		} TEffect;

		typedef struct SRaceData
		{
			DWORD dwRace;
			char stMSM[FILE_MAX_NUM];
			char stIntroMotion[FILE_MAX_NUM];
		} TRaceData;

		typedef struct SMotion
		{
			int wMotionIndex;
			char stName[FILE_MAX_NUM];
			BYTE byPercentage;
		} TMotion;

		typedef struct SFly
		{
			DWORD dwIndex;
			BYTE byType;
			char stName[FILE_MAX_NUM];
		} TFly;

		typedef struct SSound
		{
			DWORD dwType;
			char stName[FILE_MAX_NUM];
		} TSound;

	private:
		enum EGuildBuildingListToken {
			GUIILD_BUILDING_TOKEN_VNUM,
			GUIILD_BUILDING_TOKEN_TYPE,
			GUIILD_BUILDING_TOKEN_NAME,
			GUIILD_BUILDING_TOKEN_LOCAL_NAME,
			GUIILD_BUILDING_NO_USE_TOKEN_SIZE_1,
			GUIILD_BUILDING_NO_USE_TOKEN_SIZE_2,
			GUIILD_BUILDING_NO_USE_TOKEN_SIZE_3,
			GUIILD_BUILDING_NO_USE_TOKEN_SIZE_4,
			GUIILD_BUILDING_TOKEN_X_ROT_LIMIT,
			GUIILD_BUILDING_TOKEN_Y_ROT_LIMIT,
			GUIILD_BUILDING_TOKEN_Z_ROT_LIMIT,
			GUIILD_BUILDING_TOKEN_PRICE,
			GUIILD_BUILDING_TOKEN_MATERIAL,
			GUIILD_BUILDING_TOKEN_NPC,
			GUIILD_BUILDING_TOKEN_GROUP,
			GUIILD_BUILDING_TOKEN_DEPEND_GROUP,
			GUIILD_BUILDING_TOKEN_ENABLE_FLAG,
			GUIILD_BUILDING_LIMIT_TOKEN_COUNT,
		} EGuildBuildingListToken;

	std::map<std::string_view, std::string> m_buildingTypeToFolder {
		{"HEADQUARTER", "headquarter"},
		{"FACILITY", "facility"},
		{"OBJECT", "object"},
		{"WALL", "fence"},
	};

	public:
		const static bool LoadInitData();
		const static bool ApplicationStart();
		const static bool LoadGameEffect();
		const static bool InitNonPlayers(const char* c_szFileName);
		const static bool InitNameColor();
		const static bool InitTitleColor();
		const static bool InitPrestigeColor();
		const static bool __RegisterDungeonMapNames();
		bool RegisterGuildBuildingList(const char* filepath);
		const static bool RegisterEmotionAnis(char stFolder[FILE_MAX_NUM]);
		const static bool LoadGeneralMotion(char stFolder[FILE_MAX_NUM]);
		const static bool LoadGameWarrior(DWORD dwRace, char stFolder[FILE_MAX_NUM]);
		const static bool LoadGameAssassin(DWORD dwRace, char stFolder[FILE_MAX_NUM]);
		const static bool LoadGameSura(DWORD dwRace, char stFolder[FILE_MAX_NUM]);
		const static bool LoadGameShaman(DWORD dwRace, char stFolder[FILE_MAX_NUM]);
		const static bool LoadGameSound();
		const static bool LoadGameSkill();
};
