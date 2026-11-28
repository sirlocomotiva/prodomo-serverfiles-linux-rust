#pragma once
#include "../GameLib/ItemData.h"

struct SAffects
{
	enum
	{
		AFFECT_MAX_NUM = 32,
	};

	SAffects() : dwAffects(0) {}
	SAffects(const DWORD & c_rAffects)
	{
		__SetAffects(c_rAffects);
	}
	int operator = (const DWORD & c_rAffects)
	{
		__SetAffects(c_rAffects);
	}

	BOOL IsAffect(BYTE byIndex)
	{
		return dwAffects & (1 << byIndex);
	}

	void __SetAffects(const DWORD & c_rAffects)
	{
		dwAffects = c_rAffects;
	}

	DWORD dwAffects;
};

#if defined(ENABLE_ATTR_6TH_7TH)
enum EAttr67
{
	ATTR67_ADD_SLOT_MAX = 1,
};
#endif


extern std::string g_strGuildSymbolPathName;

const DWORD c_Name_Max_Length = 64;
const DWORD c_FileName_Max_Length = 128;
const DWORD c_Short_Name_Max_Length = 32;

const DWORD c_Inventory_Page_Column = 5;
const DWORD c_Inventory_Page_Row = 9;
const DWORD c_Inventory_Page_Size = c_Inventory_Page_Column*c_Inventory_Page_Row; // x*y
#ifdef ENABLE_EXTEND_INVEN_SYSTEM
const DWORD c_Inventory_Page_Count = 4;
#else
const DWORD c_Inventory_Page_Count = 2;
#endif
const DWORD c_ItemSlot_Count = c_Inventory_Page_Size * c_Inventory_Page_Count;
const DWORD c_Equipment_Count = 12;

const DWORD c_Equipment_Start = c_ItemSlot_Count;

#ifdef ENABLE_EXTEND_INVEN_SYSTEM
const DWORD INVENTORY_OPEN_KEY_VNUM = 72319;
const DWORD INVENTORY_OPEN_KEY_VNUM2 = 72320;
const DWORD c_Inventory_Open_Page_Count = 2;
const DWORD c_Inventory_Locked_Page_Count = c_Inventory_Page_Count-c_Inventory_Open_Page_Count;
const DWORD c_Inventory_Need_Key_Start = 2;
const DWORD c_Inventory_Need_Key_Increase = 3;
#endif

const DWORD c_Equipment_Body	= c_Equipment_Start + 0;
const DWORD c_Equipment_Head	= c_Equipment_Start + 1;
const DWORD c_Equipment_Shoes	= c_Equipment_Start + 2;
const DWORD c_Equipment_Wrist	= c_Equipment_Start + 3;
const DWORD c_Equipment_Weapon	= c_Equipment_Start + 4;
const DWORD c_Equipment_Neck	= c_Equipment_Start + 5;
const DWORD c_Equipment_Ear		= c_Equipment_Start + 6;
const DWORD c_Equipment_Unique1	= c_Equipment_Start + 7;
const DWORD c_Equipment_Unique2	= c_Equipment_Start + 8;
const DWORD c_Equipment_Arrow	= c_Equipment_Start + 9;
const DWORD c_Equipment_Shield	= c_Equipment_Start + 10;

// 새로 추가된 신규 반지 & 벨트
// 장착형 아이템에 할당할 수 있는 위치가 기존 장비, 채기랍 퀘스트 보상, 코스튬 시스템 등으로 인해서 공간이 잘려있다.
// 이게 다 채기랍 보상 버프를 장착아이템처럼 구현한 ㅅㄲ 때문에 난리났따... ㅆㅂ
//
// 정리하면, 기존 장비창들은 서버DB상 아이템 포지션이 90 ~ 102 이고,
// 2013년 초에 새로 추가되는 슬롯들은 111 ~ 부터 시작한다. 착용 장비에서 최대로 사용할 수 있는 값은 121 까지이고, 122부터는 용혼석에서 사용한다.
#ifdef ENABLE_NEW_EQUIPMENT_SYSTEM
	constexpr DWORD c_New_Equipment_Start = 205;
	constexpr DWORD c_New_Equipment_Count = 32;
	constexpr DWORD c_Equipment_Ring1 = c_New_Equipment_Start + 0;
	constexpr DWORD c_Equipment_Ring2 = c_New_Equipment_Start + 1;
	constexpr DWORD c_Equipment_Belt = c_New_Equipment_Start + 2;

	const DWORD c_Equipment_Fire = c_New_Equipment_Start + CItemData::WEAR_TALISMAN_FIRE;
	const DWORD c_Equipment_Ice = c_New_Equipment_Start + CItemData::WEAR_TALISMAN_ICE;
	const DWORD c_Equipment_Earth = c_New_Equipment_Start + 6;
	const DWORD c_Equipment_Dark = c_New_Equipment_Start + 7;
	const DWORD c_Equipment_Wind = c_New_Equipment_Start + 8;
	const DWORD c_Equipment_Elec = c_New_Equipment_Start + 9;
	
#ifdef ENABLE_GLOVE_SYSTEM	
	const DWORD c_Equipment_Glove = c_New_Equipment_Start + 10;
#endif
#endif

enum EDragonSoulDeckType
{
	DS_DECK_1,
	DS_DECK_2,
	DS_DECK_MAX_NUM = 2,
};

enum EDragonSoulGradeTypes
{
	DRAGON_SOUL_GRADE_NORMAL,
	DRAGON_SOUL_GRADE_BRILLIANT,
	DRAGON_SOUL_GRADE_RARE,
	DRAGON_SOUL_GRADE_ANCIENT,
	DRAGON_SOUL_GRADE_LEGENDARY,
#ifdef ENABLE_DRAGONSOUL_ALCHEMY_PLUS
	DRAGON_SOUL_GRADE_MYTHIC,
#endif
	DRAGON_SOUL_GRADE_MAX,

};

enum EDragonSoulStepTypes
{
	DRAGON_SOUL_STEP_LOWEST,
	DRAGON_SOUL_STEP_LOW,
	DRAGON_SOUL_STEP_MID,
	DRAGON_SOUL_STEP_HIGH,
	DRAGON_SOUL_STEP_HIGHEST,
	DRAGON_SOUL_STEP_MAX,
};


#if defined(ENABLE_DAILY_GIFT_SYSTEM)
enum EDailyGift
{
	DAILY_GIFT_CLOSE = 0,
	DAILY_GIFT_OPEN = 1,
	DAILY_GIFT_COLLECT = 2,
	DAILY_GIFT_COLLECT_USE_TICKET = 3,
	DAILY_GIFT_RESET = 4, // Unused

	DAILY_GIFT_WEEK_DAYS = 7,
};
#endif

#if defined(ENABLE_INVENTORY_PROTECTED_SYSTEM)
enum EConfigurationClient
{
	INVENTORY_PROTECTED_PASSWORD_MAX_LEN = 6,
};
#endif

#ifdef ENABLE_COSTUME_SYSTEM
	const DWORD c_Costume_Slot_Start	= c_Equipment_Start + 19;	// [주의] 숫자(19) 하드코딩 주의. 현재 서버에서 코스츔 슬롯은 19부터임. 서버 common/length.h 파일의 EWearPositions 열거형 참고.
	const DWORD	c_Costume_Slot_Body = c_Costume_Slot_Start + 0;
	const DWORD	c_Costume_Slot_Hair = c_Costume_Slot_Start + 1;
	const DWORD c_Costume_Slot_Mount = c_Costume_Slot_Start + 2;
	const DWORD c_Costume_Slot_Weapon = c_Costume_Slot_Start + 3;
	const DWORD c_Costume_Slot_Sash = c_Costume_Slot_Start + 4;
	const DWORD c_Costume_Slot_Aura = c_Costume_Slot_Start + 5;
	const DWORD c_Costume_Slot_Sash_Skin = c_Costume_Slot_Start + 10;
#ifdef ENABLE_PET_SLOT
	const DWORD	c_Costume_Slot_Pet = c_Costume_Slot_Start + 9;
#endif
	const DWORD c_Costume_Slot_Count = 11;
	const DWORD c_Costume_Slot_End		= c_Costume_Slot_Start + c_Costume_Slot_Count;
#endif


const DWORD c_Wear_Max = 64;
const DWORD c_DragonSoul_Equip_Start = c_ItemSlot_Count + c_Wear_Max;
const DWORD c_DragonSoul_Equip_Slot_Max = 6;
const DWORD c_DragonSoul_Equip_End = c_DragonSoul_Equip_Start + c_DragonSoul_Equip_Slot_Max * DS_DECK_MAX_NUM;

// NOTE: 2013년 2월 5일 현재... 용혼석 데크는 2개가 존재하는데, 향후 확장 가능성이 있어서 3개 데크 여유분을 할당 해 둠. 그 뒤 공간은 벨트 인벤토리로 사용
const DWORD c_DragonSoul_Equip_Reserved_Count = c_DragonSoul_Equip_Slot_Max * 3;

#ifdef ENABLE_NEW_EQUIPMENT_SYSTEM
	// 벨트 아이템이 제공하는 인벤토리
	const DWORD c_Belt_Inventory_Slot_Start = c_DragonSoul_Equip_End + c_DragonSoul_Equip_Reserved_Count;
	const DWORD c_Belt_Inventory_Width = 4;
	const DWORD c_Belt_Inventory_Height= 4;
	const DWORD c_Belt_Inventory_Slot_Count = c_Belt_Inventory_Width * c_Belt_Inventory_Height;
	const DWORD c_Belt_Inventory_Slot_End = c_Belt_Inventory_Slot_Start + c_Belt_Inventory_Slot_Count;
#if defined (ENABLE_CUSTOM_INVENTORY)
	const DWORD c_Custom_Inventory_Page_Size = 45;
	const DWORD c_Custom_Inventory_Page_Count = 4;
	const DWORD c_Custom_Inventory_Category_Num = 6;
	const DWORD c_Custom_Inventory_Max_Num = c_Custom_Inventory_Page_Size * c_Custom_Inventory_Page_Count;

	const DWORD c_Custom_Inventory_Slot_Start = c_Belt_Inventory_Slot_End;
	const DWORD c_Custom_Inventory_Slot_End = c_Custom_Inventory_Slot_Start + (c_Custom_Inventory_Max_Num * c_Custom_Inventory_Category_Num);

	const DWORD c_Inventory_Count = c_Custom_Inventory_Slot_End;
#else
	const DWORD c_Inventory_Count = c_Belt_Inventory_Slot_End;
#endif
#else
	const DWORD c_Inventory_Count = c_DragonSoul_Equip_End;
#endif

// 용혼석 전용 인벤토리
const DWORD c_DragonSoul_Inventory_Start = 0;
const DWORD c_DragonSoul_Inventory_Box_Size = 32;
const DWORD c_DragonSoul_Inventory_Count = CItemData::DS_SLOT_NUM_TYPES * DRAGON_SOUL_GRADE_MAX * c_DragonSoul_Inventory_Box_Size;
const DWORD c_DragonSoul_Inventory_End = c_DragonSoul_Inventory_Start + c_DragonSoul_Inventory_Count;

#if defined(ENABLE_CONQUEROR_LEVEL)
enum ELevelTypes
{
	LEVEL_TYPE_BASE,
	LEVEL_TYPE_CONQUEROR,
	LEVEL_TYPE_MAX
};
#endif
enum ESlotType
{
	SLOT_TYPE_NONE,
	SLOT_TYPE_INVENTORY,
	SLOT_TYPE_SKILL,
	SLOT_TYPE_EMOTION,
	SLOT_TYPE_SHOP,
	SLOT_TYPE_EXCHANGE_OWNER,
	SLOT_TYPE_EXCHANGE_TARGET,
	SLOT_TYPE_QUICK_SLOT,
	SLOT_TYPE_SAFEBOX,
	SLOT_TYPE_PRIVATE_SHOP,
	SLOT_TYPE_MALL,
	SLOT_TYPE_DRAGON_SOUL_INVENTORY,
	// SLOT_UNSUED,
	// SLOT_UNSUED1,
	// SLOT_UNSUED2,
	// SLOT_UNSUED3,
	// SLOT_UNSUED4,
#ifdef ENABLE_FISH_EVENT
	SLOT_TYPE_FISH_EVENT,
#endif
#ifdef ENABLE_AURA_SYSTEM
	SLOT_TYPE_AURA,
#endif
#ifdef ENABLE_SWITCHBOT
	SLOT_TYPE_SWITCHBOT,
#endif
	SLOT_TYPE_MAX,
};


#ifdef ENABLE_AURA_SYSTEM
const BYTE c_AuraMaxLevel = 250;

enum EAuraRefineInfoSlot
{
	AURA_REFINE_INFO_SLOT_CURRENT,
	AURA_REFINE_INFO_SLOT_NEXT,
	AURA_REFINE_INFO_SLOT_EVOLVED,
	AURA_REFINE_INFO_SLOT_MAX
};

enum EAuraWindowType
{
	AURA_WINDOW_TYPE_ABSORB,
	AURA_WINDOW_TYPE_GROWTH,
	AURA_WINDOW_TYPE_EVOLVE,
	AURA_WINDOW_TYPE_MAX,
};

enum EAuraSlotType
{
	AURA_SLOT_MAIN,
	AURA_SLOT_SUB,
	AURA_SLOT_RESULT,
	AURA_SLOT_MAX
};

enum EAuraRefineInfoType
{
	AURA_REFINE_INFO_STEP,
	AURA_REFINE_INFO_LEVEL_MIN,
	AURA_REFINE_INFO_LEVEL_MAX,
	AURA_REFINE_INFO_NEED_EXP,
	AURA_REFINE_INFO_MATERIAL_VNUM,
	AURA_REFINE_INFO_MATERIAL_COUNT,
	AURA_REFINE_INFO_NEED_GOLD,
	AURA_REFINE_INFO_EVOLVE_PCT,
	AURA_REFINE_INFO_MAX
};
#endif

enum EWindows
{
	RESERVED_WINDOW,
	INVENTORY,				
	EQUIPMENT,
	SAFEBOX,
	MALL,
	DRAGON_SOUL_INVENTORY,
#if defined(ENABLE_ATTR_6TH_7TH)
	ATTR67_ADD,
#endif
#ifdef ENABLE_AURA_SYSTEM
	AURA_REFINE,
#endif
#ifdef ENABLE_SWITCHBOT
	SWITCHBOT,
#endif
	BELT_INVENTORY,
	GROUND,					// unused ymir shit

	WINDOW_TYPE_MAX,
};

#ifdef WJ_ENABLE_TRADABLE_ICON
enum ETopWindowTypes
{
	ON_TOP_WND_NONE,
	ON_TOP_WND_SHOP,
	ON_TOP_WND_EXCHANGE,
	ON_TOP_WND_SAFEBOX,
	ON_TOP_WND_PRIVATE_SHOP,
#ifdef ENABLE_FISH_EVENT
	ON_TOP_WND_FISH_EVENT,
#endif
	ON_TOP_WND_ITEM_COMB,
	ON_TOP_WND_PET_FEED,
	ON_TOP_WND_ATTR67,
	ON_TOP_WND_MAX,
};
#endif

#if defined(ENABLE_RENEWAL_SHOPEX)
enum STableExTypes
{
	SHOPEX_GOLD = 1,
	SHOPEX_SECONDARY,
	SHOPEX_ITEM,
	SHOPEX_EXP,
	SHOPEX_MAX,
};
#endif



#ifdef ENABLE_FISH_EVENT
enum EFishEventInfo
{
	FISH_EVENT_SHAPE_NONE,
	FISH_EVENT_SHAPE_1,
	FISH_EVENT_SHAPE_2,			
	FISH_EVENT_SHAPE_3,			
	FISH_EVENT_SHAPE_4,			
	FISH_EVENT_SHAPE_5,			
	FISH_EVENT_SHAPE_6,			
	FISH_EVENT_SHAPE_7,
	FISH_EVENT_SHAPE_MAX_NUM,
};
#endif

enum EDSInventoryMaxNum
{
	DS_INVENTORY_MAX_NUM = c_DragonSoul_Inventory_Count,
	DS_REFINE_WINDOW_MAX_NUM = 15,
};

#ifdef ENABLE_REFINE_ELEMENT
enum ERefineElement
{
	REFINE_ELEMENT_MAX = 3,
	ELEMENT_MIN_REFINE_LEVEL = 7,
	REFINE_ELEMENT_UPGRADE_YANG = 3000000,
	REFINE_ELEMENT_DOWNGRADE_YANG = 10000000,
	REFINE_ELEMENT_CHANGE_YANG = 10000000,
	
	REFINE_ELEMENT_TYPE_UPGRADE = 0,
	REFINE_ELEMENT_TYPE_DOWNGRADE = 1,
	REFINE_ELEMENT_TYPE_CHANGE = 2,
	REFINE_ELEMENT_TYPE_UPGRADE_SUCCES = 10,
	REFINE_ELEMENT_TYPE_UPGRADE_FAIL = 11,
	REFINE_ELEMENT_TYPE_DOWNGRADE_SUCCES = 12,
	REFINE_ELEMENT_TYPE_CHANGE_SUCCES = 13,

	REFINE_ELEMENT_RANDOM_VALUE_MIN = 1,
	REFINE_ELEMENT_RANDOM_VALUE_MAX = 8,
	REFINE_ELEMENT_RANDOM_BONUS_VALUE_MIN = 2,
	REFINE_ELEMENT_RANDOM_BONUS_VALUE_MAX = 12,
};
#endif

#ifdef ENABLE_SWITCHBOT
enum ESwitchbotValues
{
	SWITCHBOT_SLOT_COUNT = 5,
	SWITCHBOT_ALTERNATIVE_COUNT = 2,
	MAX_NORM_ATTR_NUM = 5,
};

enum EAttributeSet
{
	ATTRIBUTE_SET_WEAPON,
	ATTRIBUTE_SET_BODY,
	ATTRIBUTE_SET_WRIST,
	ATTRIBUTE_SET_FOOTS,
	ATTRIBUTE_SET_NECK,
	ATTRIBUTE_SET_HEAD,
	ATTRIBUTE_SET_SHIELD,
	ATTRIBUTE_SET_EAR,
	ATTRIBUTE_SET_MAX_NUM,
};

#endif


#pragma pack (push, 1)
#define WORD_MAX 0xffff


typedef struct SItemPos
{
	BYTE window_type;
	WORD cell;
    SItemPos ()
    {
		window_type =     INVENTORY;
		cell = WORD_MAX;
    }
	SItemPos (BYTE _window_type, WORD _cell)
    {
        window_type = _window_type;
        cell = _cell;
    }

	bool IsValidCell()
	{
		switch (window_type)
		{
		case INVENTORY:
			return cell < c_Inventory_Count;
			break;
		case EQUIPMENT:
			return cell < c_DragonSoul_Equip_End;
			break;
		case DRAGON_SOUL_INVENTORY:
			return cell < (DS_INVENTORY_MAX_NUM);
			break;
#if defined(ENABLE_ATTR_6TH_7TH)
		case ATTR67_ADD:
			return cell < ATTR67_ADD_SLOT_MAX;
#endif
#ifdef ENABLE_SWITCHBOT
		case SWITCHBOT:
			return cell < SWITCHBOT_SLOT_COUNT;
			break;
#endif
		default:
			return false;
		}
	}
	bool IsEquipCell()
	{
		switch (window_type)
		{
		case INVENTORY:
		case EQUIPMENT:
			return (c_Equipment_Start + c_Wear_Max > cell) && (c_Equipment_Start <= cell);
			break;

		case BELT_INVENTORY:
		case DRAGON_SOUL_INVENTORY:
			return false;
			break;

		default:
			return false;
		}
	}

#ifdef ENABLE_NEW_EQUIPMENT_SYSTEM
	bool IsBeltInventoryCell()
	{
		bool bResult = c_Belt_Inventory_Slot_Start <= cell && c_Belt_Inventory_Slot_End > cell;
		return bResult;
	}
#endif
	bool IsNPOS()
	{
		return (window_type == RESERVED_WINDOW && cell == WORD_MAX);
	}
	bool operator==(const struct SItemPos& rhs) const
	{
		return (window_type == rhs.window_type) && (cell == rhs.cell);
	}
	bool operator!=(const struct SItemPos& rhs) const
	{
		return (window_type != rhs.window_type) || (cell != rhs.cell);
	}
	bool operator<(const struct SItemPos& rhs) const
	{
		return (window_type < rhs.window_type) || ((window_type == rhs.window_type) && (cell < rhs.cell));
	}
} TItemPos;

const TItemPos NPOS(RESERVED_WINDOW, WORD_MAX);
#pragma pack(pop)

const DWORD c_QuickBar_Line_Count = 3;
const DWORD c_QuickBar_Slot_Count = 12;

const float c_Idle_WaitTime = 5.0f;

const int c_Monster_Race_Start_Number = 6;
const int c_Monster_Model_Start_Number = 20001;

const float c_fAttack_Delay_Time = 0.2f;
const float c_fHit_Delay_Time = 0.1f;
const float c_fCrash_Wave_Time = 0.2f;
const float c_fCrash_Wave_Distance = 3.0f;

const float c_fHeight_Step_Distance = 50.0f;

enum
{
	DISTANCE_TYPE_FOUR_WAY,
	DISTANCE_TYPE_EIGHT_WAY,
	DISTANCE_TYPE_ONE_WAY,
	DISTANCE_TYPE_MAX_NUM,
};
const int c_iShow_UI_Window_Limit_Range = 1000;
const float c_fMagic_Script_Version = 1.0f;
const float c_fSkill_Script_Version = 1.0f;
const float c_fMagicSoundInformation_Version = 1.0f;
const float c_fBattleCommand_Script_Version = 1.0f;
const float c_fEmotionCommand_Script_Version = 1.0f;
const float c_fActive_Script_Version = 1.0f;
const float c_fPassive_Script_Version = 1.0f;

// Used by PushMove
const float c_fWalkDistance = 175.0f;
const float c_fRunDistance = 310.0f;

#define FILE_MAX_LEN 128

enum
{
#ifndef ENABLE_EXTENDED_SOCKETS
	ITEM_SOCKET_SLOT_MAX_NUM = 3,
#else
	ITEM_SOCKET_SLOT_MAX_NUM = 6,
	ITEM_STONES_MAX_NUM = 3, //If you are extending stones in item, change to 6. If you do not want more than 3 stones, keep 3.
#endif
	// refactored attribute slot begin
	ITEM_ATTRIBUTE_SLOT_NORM_NUM	= 5,
	ITEM_ATTRIBUTE_SLOT_RARE_NUM	= 2,

	ITEM_ATTRIBUTE_SLOT_NORM_START	= 0,
	ITEM_ATTRIBUTE_SLOT_NORM_END	= ITEM_ATTRIBUTE_SLOT_NORM_START + ITEM_ATTRIBUTE_SLOT_NORM_NUM,

	ITEM_ATTRIBUTE_SLOT_RARE_START	= ITEM_ATTRIBUTE_SLOT_NORM_END,
	ITEM_ATTRIBUTE_SLOT_RARE_END	= ITEM_ATTRIBUTE_SLOT_RARE_START + ITEM_ATTRIBUTE_SLOT_RARE_NUM,
	ITEM_ATTRIBUTE_NORM_NUM = 5,
	ITEM_ATTRIBUTE_RARE_NUM = 2,
	ITEM_ATTRIBUTE_SLOT_MAX_NUM = ITEM_ATTRIBUTE_NORM_NUM + ITEM_ATTRIBUTE_RARE_NUM,
	// refactored attribute slot end
};

#pragma pack(push)
#pragma pack(1)


#if defined(ENABLE_ATTR_6TH_7TH)
typedef struct SAttr67AddData
{
	SAttr67AddData() : wRegistItemPos(0), byMaterialCount(0), wSupportItemPos(0), bySupportItemCount(0) {}
	WORD wRegistItemPos;
	BYTE byMaterialCount;
	WORD wSupportItemPos;
	BYTE bySupportItemCount;
} TAttr67AddData;
#endif

typedef struct SQuickSlot
{
	BYTE Type;
	BYTE Position;
} TQuickSlot;

typedef struct TPlayerItemAttribute
{
    BYTE        bType;
    short       sValue;
} TPlayerItemAttribute;

typedef struct packet_item
{
    DWORD       vnum;
    WORD        count;
#ifdef ENABLE_REFINE_ELEMENT
	DWORD		dwRefineElement;
#endif
#ifdef ENABLE_CHANGELOOK_SYSTEM
	DWORD		transmutation;
#endif
	DWORD		flags;
	DWORD		anti_flags;
	long		alSockets[ITEM_SOCKET_SLOT_MAX_NUM];
    TPlayerItemAttribute aAttr[ITEM_ATTRIBUTE_SLOT_MAX_NUM];
} TItemData;

typedef struct packet_shop_item
{
    DWORD       vnum;
#ifdef ENABLE_REMOVE_LIMIT_GOLD
    unsigned long long       price;
#else
	DWORD		price;
#endif
    WORD        count;
	BYTE		display_pos;
#ifdef ENABLE_REFINE_ELEMENT
	DWORD		dwRefineElement;
#endif
	long		alSockets[ITEM_SOCKET_SLOT_MAX_NUM];
    TPlayerItemAttribute aAttr[ITEM_ATTRIBUTE_SLOT_MAX_NUM];
#ifdef ENABLE_CHANGELOOK_SYSTEM
	DWORD		transmutation;
#endif
#if defined(ENABLE_RENEWAL_SHOPEX)
	BYTE 	price_type;
	DWORD 	price_vnum;
#endif
} TShopItemData;

#ifdef ENABLE_BATTLE_PASS
enum EBattlePassMissionTypes
{
	//Example Specific - kill a dog (101)
	//Example global - kill mobs with +- levels

	MISSION_TYPE_KILL, // specific mob / global
	MISSION_TYPE_SELL, // specific item / global

	MISSION_TYPE_ITEM_DESTROY, // specific item / global
	MISSION_TYPE_ITEM_DROP, // specific item / global

	MISSION_TYPE_CRAFT, // specific item / global
	MISSION_TYPE_CHEST_OPEN, // specific chest / global

	MISSION_TYPE_USE_ITEM, // specific item / globa	l
	MISSION_TYPE_FINISH_DUNGEON, // specific dungeon / global

	//Others
	MISSION_TYPE_POLYMORPH,
	MISSION_TYPE_MESSAGES,

	MISSION_TYPE_PLAYTIME,

};

enum EBattlePassMissionTypeSpecific
{
	MISSION_TYPE_SPECIFIC,
	MISSION_TYPE_GLOBAL,
};

enum EBattlePassMissionTime
{
	MISSION_TIME_DAILY,
	MISSION_TIME_WEEKLY,
};

typedef struct BattlePassParser
{
	uint16_t id;

	uint8_t missionType;
	uint8_t missionSpecific;

	std::vector<uint32_t> vnums;
	uint32_t maxProgress;

	uint8_t timeInfo; // Dalily or weekly

	uint16_t pointsReward;

	std::string name;

} TBattlePassParser;

typedef struct PlayerBattlePass
{
	uint16_t missionID;
	uint32_t progress;

	uint8_t type;

	uint32_t endTime;
} TPlayerBattlePass;


typedef struct BattlePassStruct
{
	uint8_t maxDailyMissions;
	uint8_t maxWeeklyMissions;

	uint32_t endTime;
	std::vector<std::pair<int32_t, int32_t>> rewardsFree;
	std::vector<std::pair<int32_t, int32_t>> rewardsPremium;
} TBattlePassSettings;
#endif

#pragma pack(pop)

inline float GetSqrtDistance(int ix1, int iy1, int ix2, int iy2) // By sqrt
{
	float dx, dy;

	dx = float(ix1 - ix2);
	dy = float(iy1 - iy2);

	return sqrtf(dx*dx + dy*dy);
}

// DEFAULT_FONT
void DefaultFont_Startup();
void DefaultFont_Cleanup();
void DefaultFont_SetName(const char* c_szFontName);
CResource* DefaultFont_GetResource();
CResource* DefaultItalicFont_GetResource();
// END_OF_DEFAULT_FONT

void SetGuildSymbolPath(const char * c_szPathName);
const char * GetGuildSymbolFileName(DWORD dwGuildID);
BYTE SlotTypeToInvenType(BYTE bSlotType);
#ifdef ENABLE_AURA_SYSTEM
int* GetAuraRefineInfo(BYTE bLevel);
#endif
BYTE ApplyTypeToPointType(BYTE bApplyType);