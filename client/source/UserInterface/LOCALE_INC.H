#pragma once


#define APP_TITLE "pdf-server-git"

#define DEFAULT_DEFINE_YMIR																	// Default define from Ymir;
#define PRODOMO_VERSION_4																	// Prodomo server_files_v4 binary_locale_ext_23/7/2024/6:15PM
#define PRODOMO_VERSION_5																	// Prodomo server_files_v5 binary_locale_ext_23/7/2024/6:15PM
#define PRODOMO_FIX																			// Prodomo server_files_v5 binary_locale_ext_23/7/2024/6:15PM
#define PRODOMO_LICENCE																		// licence active for user __ until __



#ifdef DEFAULT_DEFINE_YMIR
#define LOCALE_SERVICE_EUROPE																// __YM_Locale_Service__
#define ENABLE_COSTUME_SYSTEM																//  __YM_Costume_System__
#define ENABLE_ENERGY_SYSTEM																// __YM_Energy_System__
#define ENABLE_DRAGON_SOUL_SYSTEM															// __YM_Dragon_Soul__
#define ENABLE_NEW_EQUIPMENT_SYSTEM															// __YM_Equipment__
#endif


#ifdef PRODOMO_VERSION_4
#define ENABLE_USE_COSTUME_ATTR																// __GF_Attr__
#define ENABLE_SASH_SYSTEM																	// __GF_Sash&Acce_System__
#define ENABLE_CHANGELOOK_SYSTEM															// __GF_Transmutation__
#define ENABLE_QUEST_RENEWAL																// __GF_Quest_Renewal__
#define ENABLE_QUEST_WIDTH_EXPANSION														// __GF_Quest_Width__
#define ENABLE_CUBE_RENEWAL_WORLDARD														// __GF_Cube_Renewal__
#define ENABLE_MINI_GAME																	// __GF_New_Minigames__
#define ENABLE_FISH_EVENT																	// __GF_New_Minigames__
#define ENABLE_GRAPHIC_ON_OFF																// __GF_Reversed_Settings__
#define WJ_ENABLE_TRADABLE_ICON																// __GF_Tradable_Icon__
#define __BL_ENABLE_PICKUP_ITEM_EFFECT__													// __GF_Pickup_Effect__
#define __EXTENDED_SAFEBOX__																// __GF_Safebox__
#define ENABLE_LVL115_ARMOR_EFFECT															// __GF_Armor_Effect__
#define ENABLE_ATLAS_MARK_INFO																// __GF_Atlas_Mark__
#define ENABLE_GF_ATLAS_MARK_INFO															// __GF_Atlas_Mark__
#define ENABLE_STONE_ON_MINIMAP																//  __GF_Atlas_Mark__
#define ENABLE_DETALII_RESCRISE																// __GF_View_Character_Bonuses__
#define ENABLE_PACK_GET_CHECK																// __Renewal_Pack_Check__
#define ENABLE_CANSEEHIDDENTHING_FOR_GM														// __Renewal_/inv__
#define ENABLE_PROTOSTRUCT_AUTODETECT														// __Renewal_Items&Mobs_Proto__
#define ENABLE_SLOT_WINDOW_EX																// __Renewal_Slot_Window__
#define ENABLE_EXTENDED_SOCKETS																// __Renewal_6_slots_sockets__
#define ENABLE_TOP_PLAYERS_EFFECT															// __Renewal_Top_Player_Effect__
#define WJ_SHOW_MOB_INFO																	// __Show_Mob_Info__
#ifdef WJ_SHOW_MOB_INFO																		// __Show_Mob_Info__
#define ENABLE_SHOW_MOBAIFLAG																// __Show_Mob_Info__
#define ENABLE_SHOW_MOBLEVEL																// __Show_Mob_Info__
#define ENABLE_NEW_MODULE_CONFIG															// __GF_Config__
#endif
#define ENABLE_NEW_EXCHANGE_WINDOW															// __GF_Exchange_Window__
#define ENABLE_FOV_OPTION																	// __GF_Fov__
#define ENABLE_HIGH_LIGHT_IMAGE																// __GF_High_Light__
#define ENABLE_MOVE_CHANNEL																	// __Renewal_Move_Channel(1&2&3&4)__
#define ENABLE_SEND_TARGET_INFO																// __Renewal_Target_Info__
#define ENABLE_VIEW_TARGET_PLAYER_HP														// __Renewal_Target_Info__
#define ENABLE_VIEW_TARGET_DECIMAL_HP														// __Renewal_Target_Info__
#define ENABLE_SEND_TARGET_INFO_EXTENDED													// __Renewal_Target_Info__
#define ENABLE_REFINE_RENEWAL																// __Renewal_Refine__
#define ENABLE_BIOLOGIST_RENEWAL_SYSTEM														// __Renewal_Biologist__
#define ENABLE_MULTIFARM_BLOCK																// __Renewal_Hwid_MultiFarm_Block__
#define ENABLE_ADVANCE_SKILL_SELECT															// __Renewal_Skill_Select_Window__
#define OFFLINE_MESSAGE_REWORKED															// __Renewal_Offline_Messages__
#define LINK_IN_CHAT																		// __Renewal_Chat__
#define ENABLE_DAILY_GIFT_SYSTEM															// __Renewal_Daily_Gift__
#define ENABLE_HIDE_COSTUME_SYSTEM															// __Renewal_Hide_Costume__
#define RENEW_SCALE																			// __Renewal_Scale_Boss&Metin__
#define __RENEWAL_NOTICE__																	// __Renewal_Notice__
#define RENEWAL_PICKUP_AFFECT																// __Renewal_Pickup__
#define ENABLE_MESSENGER_TEAM																// __Renewal_Messenger__
#define ENABLE_RENEWAL_SHOPEX																// __Renewal_ShopEx__
#define ENABLE_DISCORD_RPC																	// __Renewal__Discord_Rpc__
#define ENABLE_REMOVE_LIMIT_GOLD															// __Unsigned_Long_Long_Limit_Gold__
#define ENABLE_EFFECT_WINGS_NEW																// __Renewal_Mde_Mse_Wings__
#define ENABLE_SHINING_SYSTEM																// __Renewal_Client_Shining__
#define ENABLE_AFFECT_RENEWAL																//  __Reworked_Affect_Renewal__
#define ENABLE_MOUNT_COSTUME_SYSTEM															// __Renewal_Mount_Costume__
#define ENABLE_WEAPON_COSTUME_SYSTEM														// __Renewal_Weapon_Costume__
#endif

#ifdef PRODOMO_VERSION_5
#define ENABLE_AURA_SYSTEM																	// __GF_Aura__
#define ENABLE_ATTR_6TH_7TH																	// __GF_6&7_Attr__
#define ENABLE_DRAGONSOUL_ALCHEMY_PLUS														// __GF_Mythic_Alchemy__
#define ENABLE_REFINE_ELEMENT																// __GF_Refine_Element_Fire&Ice&Lightning&Darkness&Earth&Wind__
#define ENABLE_PET_SLOT																		// __GF_Pet_Slot__
#define ENABLE_CONQUEROR_LEVEL																// __GF_Conqueror(Level&Map&Attr&Items&Bonuses)__
#define ENABLE_GLOVE_SYSTEM																	// __GF_Glove&Yohara__
#define BONUS_PCT																			// __GF__Proto_New_Bonuses__
#define NEW_BONUS																			// __GF_Metin&Boss_Bonus__
#define ENABLE_EXTEND_INVEN_SYSTEM															// __GF_New_Inventory(3&4Blocked)__
#define ENABLE_GAYA_SYSTEM																	// __GF_Gaya_System__
#define ENABLE_EXTEND_INVEN_SYSTEM															// __GF_3&4_Blocked_Inventory__
#define ENABLE_SHIP_DEFENSE																	// __GF_Hydra__
#define VERSION_162_ENABLED																	// __GF_Meley_Lair__
#define ENABLE_MELEY_LAIR_DUNGEON															//__GF_Meley_Lair__
#ifdef ENABLE_MELEY_LAIR_DUNGEON															//__GF_Meley_Lair__
#define MELEY_LAIR_DUNGEON_STATUE 6118														//__GF_Meley_Lair__
#endif
#define __NEW_SET_BONUS__																	// __GF_Costume&Sash&Aura&Item_BonusSet__
#define ELEMENT_TARGET																		// __GF_17.5_ELEMENT_ON_TARGET__
#define ENABLE_SHOW_LIDER_AND_GENERAL_GUILD													// __Show_Leader_Coleader_Guild_System__
#define ENABLE_SHOW_LIDER_AND_GENERAL_GUILD_VALUE1 "Leader - "								// __Show_Leader_Coleader_Guild_System__
#define ENABLE_SHOW_LIDER_AND_GENERAL_GUILD_VALUE2 "Co-Leader - "							// __Show_Leader_Coleader_Guild_System__
#define ENABLE_PREMIUM_PLAYERS																// __Premium_System__
#define __BL_MOUSE_WHEEL_TOP_WINDOW__														// __NEW PICK_UP_FILTER__
#define __BL_CLIP_MASK__																	// __NEW PICK_UP_FILTER__
#define ENABLE_MULTI_LANGUAGE_SYSTEM														// __Renewal_11Languages_MultiLanguage__
#define ENABLE_EXTENDED_WHISPER_DETAILS														// __Renewal_11Languages_MultiLanguage__&&__Whisper_Details_For_MultiLanguage__
#define LOCALE_STRING_RENEWAL																// __GF_Locale_String_Renewal&Adapted_for_MultiLanguage
#define ENABLE_TEXT_LEVEL_REFRESH															// __Renewal_Buffi__
#define ALIGN_SYSTEM_CUSTOM																	// __Renewal_Special_Align__
#define ENABLE_GUILD_BONUSES																// __Renewal_Special_Guild_Bonuses__
#define ENABLE_GLOBAL_CHAT																	// __Renewal_Global_Chat__
#define ENABLE_SPECIAL_DROP_CHAT_RENEWAL
#define ENABLE_7AND8TH_SKILLS
#define ENABLE_MULTI_TEXTLINE																// Multi Text Line with \ntext
#define ENABLE_EXPRESSING_EMOTION
#define ENABLE_EMOTION_HIDE_WEAPON
#define NEW_LOCALE																			// Reworked client_locale functions locale_game,locale_interface,item_proto,mob_proto,client_read
#define __DUNGEON_INFO__																	// New _Dungeon_Info_ with notifications&hide_functions
#define ENABLE_INVENTORY_PROTECTED_SYSTEM

#define ENABLE_PREMIUM_PRIVATE_SHOP
#ifdef ENABLE_PREMIUM_PRIVATE_SHOP
#define ENABLE_PRIVATE_SHOP_PREMIUM_TIME
//#define ENABLE_PRIVATE_SHOP_BUNDLE_REQ
// #define ENABLE_PRIVATE_SHOP_CHEQUE
#define ENABLE_PRIVATE_SHOP_LIMITED_DISTANCE_RENDERING
//#define ENABLE_PRIVATE_SHOP_BUILD_LIMITATIONS
#define ENABLE_PRIVATE_SHOP_LOCKED_SLOTS
// #define ENABLE_PRIVATE_SHOP_PRICE_SORT
#define ENABLE_PRIVATE_SHOP_TIME_SORT
#define ENABLE_PRIVATE_SHOP_DIFFERENT_PRICE_RESTRICTION
// #define ENABLE_PRIVATE_SHOP_CHANGE_LOOK
// #define ENABLE_PRIVATE_SHOP_REFINE_ELEMENT
// #define ENABLE_PRIVATE_SHOP_APPLY_RANDOM
#endif
#define ENABLE_SWITCHBOT
#define ENABLE_EVENT_MANAGER
#define __ENABLE_SHAMAN_SYSTEM__
#ifdef __ENABLE_SHAMAN_SYSTEM__
#define SHAMAN_MOB_VNUM 20114
#endif
#define ENABLE_BATTLE_PASS
#define ENABLE_REWARD_SYSTEM
#define ENABLE_WORLD_BOSS_EVENT // World Boss Event
#define ENABLE_CUSTOM_INVENTORY
#endif



#ifdef PRODOMO_FIX
#define heavyeffectfix																		// __Fix__
#define FIX_UPDATE_LEVEL																	// __Fix__
#define FIX_UPDATE_PLAYTIME_AND_ITEMS														// __Fix__
#define FIX_CHAT_HISTORY_UPDATE																// __Fix__
#define FIX_CONNECT																			// __Fix__
#define FIX_DELETE_FRIEND_REFRESH															// __Fix__
#define __ENABLE_STEALTH_FIX__																// __Fix__
#define FIX_UNHANDLED_EMPTY_TEXTURESET														// __Fix__
#define FIX_PLAYERS_LOAD																	// __Fix__
#define ENABLE_FAST_DROP																	// __Fix__
#define DISABLE_FONT_ITALIC_GM																// __Fix__
#define ENABLE_MOVEMENT_FIX																	// __Fix__
#define ENABLE_SOME_FIXES																	// __Fix__
#define ENABLE_CLIENT_MEMORY_LEAK_AND_CPU_USAGE_FIX											// __Fix__
#define ENABLE_ITEM_MOVE_FIX																// __Fix__
#define ENABLE_ANTIFLAG_TOOLTIP																// __Fix__
#endif
