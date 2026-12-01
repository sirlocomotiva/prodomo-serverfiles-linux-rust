//! A player's skills: `UseSkill`'s entry gates, SP cost and cooldown stamp, the
//! melee-skill damage arm on monsters (ledger 230d), the shoot path, the SPLASH
//! walk, and the RANGE/MAGIC pipes (ledger 230e), and skill-up, the self buffs
//! and the grandmaster wire (ledger 230f).
//!
//! A melee skill lands in two client steps (`G/input_main.cpp:1918-2009`,
//! `G/char_skill.cpp:2896-3135`). `CG_USE_SKILL` runs [`GameState::use_skill`],
//! which checks `CanUseSkill`, the stun gate (`CanMove` on the stun affect
//! only — no shop, riding, or polymorph is ported), the row, the level,
//! charges the SP (`kSPCostPoly` on `POINT_SP`; no owner PC row sets
//! `USE_HP_AS_COST`) and stamps the cooldown (`TSkillUseInfo::UseSkill`).
//! `CG_ATTACK` with `bType > 0` runs [`GameState::skill_attack`], which
//! checks `CanUseSkill` again, refuses the 14 shoot-list skills, checks
//! `CheckSkillHitCount` and the 1500 ms skill-term gate, then runs
//! `ComputeSkill`'s `FuncSplashDamage` arm on the monster victim.
//!
//! A shoot-listed skill lands in three: `CG_FLY_TARGETING` stores the main VID
//! and `CG_ADD_FLY_TARGETING` appends more ([`GameState::fly_target`], each
//! relayed around but the shooter), then `CG_SHOOT` runs [`GameState::shoot`]
//! (`CFuncShoot` over the main VID first, then the extras, clearing both):
//! the plain bow arm (type 0, assassins only), the arrow-skill arm (vnum 47),
//! the MELEE/MAGIC skill arms (20/35/81/91), and `YONGBI`'s `OnMove` only.
//!
//! Clocks: legacy stamps wall ms (`get_dword_time()`). The Rewrite stamps
//! Pulses: the cooldown is `ComputeCooltime(cool*1000)` ms counted in Pulses
//! (rounding up, 40 ms a Pulse), and the 1500 ms term gate fires past 37
//! Pulses (`1500*25/1000 = 37.5`, so `delta > 37`). A Divergence under V17(f).
//!
//! Only the 230d melee rows and the 230e splash/range/magic rows cast through
//! `skill_attack`/`shoot` (see [`gamedata::pc_skill_data::PcSkill::is_castable_melee`]
//! and its 230e siblings); the 230f buffs and the heal cast through `use_skill`'s
//! dispatch tail, 230g fans the party-flagged buffs to the near members, and 230h
//! ports the combo toggle and the charge pair; MUYEONG's row is refused at load,
//! so its self-compute arm stays documented (the hide's readers live in
//! `mob_battle::find_victim`).

use std::collections::{BTreeMap, HashMap};
use std::sync::Arc;

use common::cfloat::{f32_to_i32, f64_to_f32, f64_to_i32};
use common::enums::EWearPositions;
use common::point_slot as point;
use common::vid::Vid;
use gamedata::item_kind::{ITEM_WEAPON, WEAPON_ARROW, WEAPON_BOW};
use gamedata::mob_proto::AIFLAG_NOMOVE;
use gamedata::mob_skill_data::{
    SKILL_ATTR_MAGIC, SKILL_ATTR_MELEE, SKILL_ATTR_RANGE, SKILL_FLAG_ATTACK, SKILL_FLAG_CRUSH,
    SKILL_FLAG_CRUSH_LONG, SKILL_FLAG_DISABLE_BY_POINT_UP, SKILL_FLAG_FIRE_CONT,
    SKILL_FLAG_IGNORE_TARGET_RATING, SKILL_FLAG_PARTY, SKILL_FLAG_PENETRATE, SKILL_FLAG_POISON,
    SKILL_FLAG_REMOVE_BAD_AFFECT, SKILL_FLAG_SELFONLY, SKILL_FLAG_SPLASH, SKILL_FLAG_STUN,
    SKILL_FLAG_TOGGLE, SKILL_FLAG_USE_ARROW_DAMAGE,
};
use gamedata::pc_skill_data::SHOOT_LIST;
use world::character::{
    attack_rating, battle_damage_floor, calc_arrow_skill_atk, calc_melee_skill_atk, damage_magic,
    damage_melee, damage_normal_range, damage_range, damage_special, number, skill_magic_attr,
    skill_melee_attr, skill_range_attr, AttackRatingInput, Equipment, Points, PolyAttack, Striker,
    Struck,
};
use world::npc::Npc;

use super::fight::{is_struck, AggroDamage, AFF_STUN_WORD};
use crate::chat_line::Arg;
use crate::item_move::Mover;
use protocol::gc_chat::{CHAT_TYPE_COMMAND, CHAT_TYPE_INFO, CHAT_TYPE_TALKING};

/// The mirror of disappearing (sic, `G/char_item.cpp:5555`): 70026.
const MIRROR_OF_DISAPPER: u32 = 70_026;
/// Its cooldown flag (`:5562,5570`), sic.
const MIRROR_LAST_USE_FLAG: &[u8] = b"mirror_of_disapper.last_use_time";
/// Its cooldown (`:5564`): ten minutes.
const MIRROR_COOLDOWN_SECS: i32 = 10 * 60;
/// Its wait line (`:5566`).
const MIRROR_WAIT_LINE: &[u8] = b"[#Unk]You cannot use this item yet.";
/// `case USE_ABILITY_UP`'s renewal refusal (`G/char_item.cpp:5786,5806`): `[LS;99]`,
/// sent raw, as the refusal keys are.
const ABILITY_RENEWAL_REFUSAL: &[u8] = b"[LS;99]";
/// Its violet refusal (`:5794`), `LC_TEXT` verbatim (`locale_find` with `LOCALE_YMIR`).
const ABILITY_MOV_REFUSAL: &[u8] = b"Folosesti deja licoare violet";
/// Its green refusal (`:5813`).
const ABILITY_ATT_REFUSAL: &[u8] = b"Folosesti deja licoare verde";
/// `PRIVATE_SHOP_MAX_PREMIUM_TIME` (`C/length.h:139`): the longest premium the 507
/// setter holds, a week in seconds.
const SHOP_PREMIUM_MAX_SECS: i32 = 604_800;
/// The seconds from the max at which the setter refuses (`G/char.cpp:12706`).
const SHOP_PREMIUM_REFUSE_WITHIN_SECS: i32 = 60;
/// The near-max refusal (`:12708`), `LC_TEXT` verbatim: trailing space.
const SHOP_PREMIUM_RECENT_LINE: &[u8] =
    b"You have just recently reached maximum premium time for your personal shop. ";
/// The increased line (`:12730`), verbatim: no trailing space.
const SHOP_PREMIUM_INCREASED_LINE: &[u8] = b"You have increased Premium Personal Shop duration.";
/// The reached-max line (`:12734`), verbatim: trailing space.
const SHOP_PREMIUM_MAX_LINE: &[u8] =
    b"You have reached maximum premium time for your personal shop. ";
/// The gold bars' yang (`sGold`, `G/char_item.cpp:3343-3350`): 500 000, 1 000 000,
/// 500 000, 1 000 000, 2 000 000 and 10 000 000, indexed by `vnum - 80003`.
const GOLD_BAR_GOLD: [u32; 6] = [
    500_000, 1_000_000, 500_000, 1_000_000, 2_000_000, 10_000_000,
];
/// The gold bar's window refusal (`:3354`), verbatim.
const GOLD_BAR_WINDOWS_LINE: &[u8] = b"Nu poti folosi lingoul.";
/// The Nog pocket's vnum (`ITEM_NOG_POCKET`, `G/unique_item.h:98`).
const NOG_POCKET_VNUM: u32 = 50_216;
/// The gold bar's cap refusal (`:3359`), verbatim.
const GOLD_BAR_CAP_LINE: &[u8] = b"Nu poti detine mai mult de x Yang.";
/// `SKILL_YEONSA` (`G/skill.h:79`): the shoot arm's arrow-skill list opens here.
const SKILL_YEONSA: u32 = 46;
/// `SKILL_KWANKYEOK`: 47, the only hosted arrow-skill row.
const SKILL_KWANKYEOK: u32 = 47;
/// `SKILL_HWAJO`: 48.
const SKILL_HWAJO: u32 = 48;
/// `SKILL_GIGUNG` (`G/skill.h:84`): 50 (49 is `SKILL_GYEONGGONG`, not a shoot arm).
const SKILL_GIGUNG: u32 = 50;
/// `SKILL_HORSE_WILDATTACK_RANGE`: 140.
pub(super) const SKILL_HORSE_WILDATTACK_RANGE: u32 = 140;
/// `SKILL_YONGBI` (`G/skill.h:109`): 92, whose shoot arm runs `OnMove(true)` only.
const SKILL_YONGBI: u32 = 92;
/// `SKILL_CHAIN` (`G/skill.h:121`): 108.
const SKILL_CHAIN: u32 = 108;
/// `JOB_ASSASSIN`: the only job the plain bow arm shoots for.
pub(super) const JOB_ASSASSIN: u8 = 1;
/// The plain bow shot's SP charge, skipped by skill group 2
/// (`G/char_battle.cpp:3086-3090`).
const BOW_SHOT_SP: i32 = 5;
/// `SKILL_NORMAL` (`C/length.h:761`): master type 0.
pub(super) const SKILL_NORMAL: u8 = 0;
/// `SKILL_MASTER` (`C/length.h:762`): master type 1.
const SKILL_MASTER: u8 = 1;
/// `SKILL_GRAND_MASTER` (`C/length.h:763`): master type 2.
pub(super) const SKILL_GRAND_MASTER: u8 = 2;
/// `SKILL_PERFECT_MASTER` (`C/length.h:764`): master type 3.
const SKILL_PERFECT_MASTER: u8 = 3;
/// `SKILL_ADD_HP` (`G/skill.h:159`): 141, the max-HP passive.
pub(super) const SKILL_ADD_HP: u32 = 141;
/// `SKILL_RESIST_PENETRATE` (`G/skill.h:160`): 142, the resist-penetrate passive.
pub(super) const SKILL_RESIST_PENETRATE: u32 = 142;
/// `SKILL_MONSTER_BONUS` (`G/skill.h:176`, `ENABLE_NEW_PASSIVE_SKILL`): 164, the
/// monster-bonus passive.
pub(super) const SKILL_MONSTER_BONUS: u32 = 164;
/// `SKILL_STONE_BONUS` (`G/skill.h:177`, `ENABLE_NEW_PASSIVE_SKILL`): 165, the
/// stone-bonus passive.
pub(super) const SKILL_STONE_BONUS: u32 = 165;
/// `SKILL_BOSS_BONUS` (`G/skill.h:178`, `ENABLE_NEW_PASSIVE_SKILL`): 166, the
/// boss-bonus passive.
pub(super) const SKILL_BOSS_BONUS: u32 = 166;
/// `SKILL_7_A_ANTI_TANHWAN` (`G/skill.h:129`): 112, opening the 7/8 anti range.
pub(super) const SKILL_ANTI_FIRST: u32 = 112;
/// `SKILL_8_D_ANTI_BYEURAK` (`G/skill.h:137`): 119, closing it.
pub(super) const SKILL_ANTI_LAST: u32 = 119;
/// `SKILL_ANTI_PALBANG` (`G/skill.h:182`): 221, opening the compiled-in
/// `__7AND8TH_SKILLS__` `do_skillup` cases (221-228, `G/cmd_general.cpp:953-960`).
pub(super) const SKILL_NEW_FIRST: u32 = 221;
/// `SKILL_ANTI_BYEURAK` (`G/skill.h:189`): 228, closing them.
pub(super) const SKILL_NEW_LAST: u32 = 228;
/// `SKILL_HELP_PALBANG` (`G/skill.h:190`): 236, opening the help cases
/// (236-243, `G/cmd_general.cpp:961-968`).
pub(super) const SKILL_HELP_FIRST: u32 = 236;
/// `SKILL_HELP_BYEURAK` (`G/skill.h:197`): 243, closing them.
pub(super) const SKILL_HELP_LAST: u32 = 243;
/// `SKILL_MAX_NUM` (`C/length.h:72`): the skill array's width.
pub(super) const SKILL_MAX_NUM: u32 = 255;
/// The `__7AND8TH_SKILLS__` help/anti trigger vnums (`G/skill.h:51-120`): the
/// cast vnum selects the caster's boost (236-243) and the victim's ward
/// (221-228) in `FuncSplashDamage`'s first two arms (`:1641-1751`).
const HELP_ANTI_TRIGGER: [(u32, u32); 8] = [
    (2, 236),
    (31, 237),
    (61, 238),
    (92, 239),
    (16, 240),
    (48, 241),
    (76, 242),
    (107, 243),
];
/// `SKILL_TERROR` (`G/skill.h:92`): 64, whose cooling refusal pre-empts the charge.
const SKILL_TERROR: u32 = 64;
/// `SKILL_EUNHYUNG` (`G/skill.h:74`): 34.
const SKILL_EUNHYUNG: u32 = 34;
/// `SKILL_MUYEONG` (`G/skill.h:100`): 78.
const SKILL_MUYEONG: u32 = 78;
/// `SKILL_HORSE_SUMMON` (`G/skill.h:153`): 131, whose cast only says whether a horse is
/// there.
const SKILL_HORSE_SUMMON: u32 = 131;
/// `SKILL_TYPE_HORSE` (`G/skill.h:43`): the `bType` of the horse rows.
const SKILL_TYPE_HORSE: u8 = 5;
/// The horse-summon skill's answers: no horse (`[LS;966]`) or a horse (`[LS;967]`).
const HORSE_SUMMON_NONE: &[u8] = b"[LS;966]";
const HORSE_SUMMON_THERE: &[u8] = b"[LS;967]";
/// `SKILL_TUSOK` (`G/skill.h:103`): 80, the cure's last removal.
const SKILL_TUSOK: u32 = 80;
/// `SKILL_CHUNKEON` (`G/skill.h:65`): 19, whose buff carries
/// `CHEONGEUN_WITH_FALL` below GRAND.
const SKILL_CHUNKEON: u32 = 19;
/// `AFF_CHEONGEUN_WITH_FALL` (`G/affect.h:249`): flag 34, bit 1 of word 1.
const AFF_CHEONGEUN_WITH_FALL: u32 = 34;
/// `IMMUNE_STUN` (`C/length.h:715`). `IMMUNE_SLOW` has no reader: SLOW's only hosted
/// row (80) is refused, so the SLOW affect arm is documented, not ported (230e).
pub(super) const IMMUNE_STUN: u32 = 1 << 0;
/// `AFFECT_FIRE` (`G/affect.h:41`): 216, counting from `AFFECT_MOV_SPEED = 200`.
const AFFECT_FIRE: u32 = 216;
/// `AFF_FIRE` (`G/affect.h:244`): flag 29, bit 28 of word 0.
const AFF_FIRE: u32 = 29;
/// The CRUSH slide's length for a player caster (`G/char_skill.cpp:1904-1905`).
const CRUSH_SLIDE_PC: f32 = 200.0;
/// `SKILLBOOK_DELAY_MIN/MAX` (`C/length.h:73-74`): the book-read delay window,
/// 18-30 h in `get_global_time()` seconds.
pub(super) const SKILLBOOK_DELAY_MIN: i32 = 64800;
/// `SKILLBOOK_DELAY_MAX` (see [`SKILLBOOK_DELAY_MIN`]).
pub(super) const SKILLBOOK_DELAY_MAX: i32 = 108_000;
/// The book read's experience cost (`:484-490`): 20,000 below the max level.
const BOOK_NEED_EXP: i64 = 20_000;
/// `aiGrandMasterSkillBookCountForLevelUp` (`G/constants.cpp:921`): the `number(1, count)`
/// width by `min(9, level - 30)`; the read climbs on a 2.
const GRAND_BOOK_COUNT: [i32; 10] = [3, 3, 5, 5, 7, 7, 10, 10, 10, 20];
/// `aiGrandMasterSkillBookMinCount` (`G/constants.cpp:926`): below this count the read
/// always fails.
const GRAND_BOOK_MIN: [i32; 10] = [1, 1, 1, 2, 2, 3, 3, 4, 5, 6];
/// `aiGrandMasterSkillBookMaxCount` (`G/constants.cpp:933`): past this count the read
/// always climbs.
const GRAND_BOOK_MAX: [i32; 10] = [5, 7, 9, 11, 13, 15, 20, 25, 30, 35];
/// `SKILLBOOK_NEXTREAD_MIN/MAX` (`G/config.cpp:58-59`): the GRAND read's stamp window,
/// 8-12 h. The config keys are dropped (our config is fixed); the compiled-in legacy
/// defaults are hardcoded (230g).
const GRAND_READ_DELAY_MIN: i32 = 28800;
/// `SKILLBOOK_NEXTREAD_MAX` (see [`GRAND_READ_DELAY_MIN`]).
const GRAND_READ_DELAY_MAX: i32 = 43200;
/// `AFFECT_SKILL_BOOK_BONUS` (`G/affect.h:75`): 512. No item grants it (only
/// the book arms consume it), so the consume arm is coded and dead.
pub(super) const AFFECT_SKILL_BOOK_BONUS: u32 = 512;
/// `AFFECT_SKILL_NO_BOOK_DELAY` (`G/affect.h:76`): 513, likewise ungranted, which the two
/// `pc.*_skill_book_no_delay` calls read and remove.
pub(super) const AFFECT_SKILL_NO_BOOK_DELAY: u32 = 513;
/// `SKILL_LEADERSHIP` (`G/skill.h:142`): 121.
pub(super) const SKILL_LEADERSHIP: u32 = 121;
/// `SKILL_COMBO` (`G/skill.h:143`): 122.
const SKILL_COMBO: u32 = 122;
/// `SKILL_CREATE` (`G/skill.h:144`): 123.
const SKILL_CREATE: u32 = 123;
/// `SKILL_MINING` (`G/skill.h:145`): 124.
const SKILL_MINING: u32 = 124;
/// `SKILL_POLYMORPH` (`G/skill.h:150`): 129.
const SKILL_POLYMORPH: u32 = 129;
/// `SKILL_HORSE` (`G/skill.h:152`): 130.
const SKILL_HORSE: u32 = 130;
/// `SKILL_HORSE_WILDATTACK` (`G/skill.h:154`): 137.
const SKILL_HORSE_WILDATTACK: u32 = 137;
/// `SKILL_HORSE_CHARGE` (`G/skill.h:155`): 138.
const SKILL_HORSE_CHARGE: u32 = 138;
/// `SKILL_TANHWAN` (`G/skill.h:57`): 5, auto-incremented after
/// `SKILL_GEOMKYUNG` = 4. The owner's vnum-5 row is this skill: the "no owner
/// PC row charges" claim 230d/e left in two comments is wrong (230h).
const SKILL_TANHWAN: u32 = 5;
/// `AFF_TANHWAN_DASH` (`G/affect.h:247`): flag 32, bit 31 of word 0.
const AFF_TANHWAN_DASH: u32 = 32;
/// `SKILL_HORSE_ESCAPE` (`G/skill.h:156`): 139.
const SKILL_HORSE_ESCAPE: u32 = 139;
/// `SKILL_LANGUAGE1` (`G/skill.h:147`): 126, opening the language trio the
/// 50311-50313 arm teaches (the empire gate reads `skill - 126 + 1`).
const SKILL_LANGUAGE1: u32 = 126;
use super::motion::{calculate_duration, distance_sqrt, rotation_to_xy};
use super::GameState;
use crate::sync_position::{SyncPositionVictim, SyncPositionVictimKind};

/// Wall ms per Pulse: the cooldown stamp's clock (`PASSES_PER_SEC(1)`).
const MS_PER_PULSE: u64 = 40;

/// The skill-term gate in Pulses: `1500ms * 25/1000 = 37.5`, and the `>` fires
/// past 37 (`G/char_battle.cpp:297-304`).
const SKILL_TERM_PULSES: u64 = 37;

/// `SKILL_FLAG_USE_HP_AS_COST` (`G/skill.h:14`): bit 5, matching the schema's
/// 6th `setFlag` member.
const SKILL_FLAG_USE_HP_AS_COST: u32 = 1 << 5;

/// `TSkillUseInfo` (`G/char.h:509-533`): one skill's cooldown stamp and hit
/// counts. Pulses, not wall ms (see the module docs).
#[derive(Debug, Clone, Default)]
pub(super) struct SkillUse {
    /// `bUsed`.
    used: bool,
    /// `dwNextSkillUsableTime`, in Pulses; `None` past a zero cooldown.
    next_usable: Option<u64>,
    /// `iHitCount`.
    hit_count: i32,
    /// `dwVID`: the main target's VID.
    main_vid: u32,
    /// `TargetVIDMap`: how many `CG_ATTACK`s of this skill each victim's VID
    /// has seen since the cast.
    hits_per_victim: HashMap<u32, u32>,
    /// `isGrandMaster`: the stamp's `bUseGrandMaster` (the packet path passes
    /// true, the `UseSkill` default, `G/char.h:1485`; ledger 230f).
    grand: bool,
}

impl SkillUse {
    /// `TSkillUseInfo::UseSkill` (`G/char_skill.cpp:3229-3258`): false past an
    /// unexpired stamp (zeroing the hit count), else stamped with `cool`
    /// (`None` past a zero cooldown), `hit_count`, and the grand bit.
    fn stamp(
        &mut self,
        now: u64,
        main_vid: u32,
        cool: Option<u64>,
        hit_count: i32,
        grand: bool,
    ) -> bool {
        if self.used && self.next_usable.is_some_and(|due| due > now) {
            self.hit_count = 0;
            return false;
        }
        self.used = true;
        self.next_usable = cool.map(|pulses| now.saturating_add(pulses));
        self.hit_count = hit_count;
        self.main_vid = main_vid;
        self.grand = grand;
        true
    }
    /// Whether the stamp is cooling at `now` (`bUsed` with an unexpired due).
    fn cooling(&self, now: u64) -> bool {
        self.used && self.next_usable.is_some_and(|due| due > now)
    }

    /// `HitOnce` (`G/char_skill.cpp:3216-3227`): false unused, false past an
    /// expired stamp (`MUYEONG` 78 and `HORSE_WILDATTACK` 137 excepted — neither
    /// casts here), true on `-1`, else decremented while open.
    fn hit_once(&mut self, now: u64, vnum: u32) -> bool {
        if !self.used {
            return false;
        }
        if self.next_usable.is_some_and(|due| due < now) && vnum != 78 && vnum != 137 {
            return false;
        }
        if self.hit_count == -1 {
            return true;
        }
        if self.hit_count > 0 {
            self.hit_count -= 1;
            return true;
        }
        false
    }
}

/// What a player keeps of its skills: its levels, its use stamps, and its fly targets.
#[derive(Debug, Clone)]
pub(super) struct PcSkillState {
    /// `m_pSkillLevels[].bLevel` (`G/char.cpp:2275`): all 0 until a skill-up
    /// lands (the store blob, ledger 230f).
    pub(super) levels: [u8; 255],
    /// `m_pSkillLevels[].tNextRead`: the book-climb delay, 0 until a book sets
    /// one (no book is ported; the wire slot carries it, ledger 230f).
    pub(super) next_read: [u32; 255],
    /// `m_SkillUseInfo`, by skill vnum.
    uses: HashMap<u32, SkillUse>,
    /// `m_dwLastSkillTime`, in Pulses.
    last_skill: Option<u64>,
    /// `m_dwFlyTargetID` (`G/char.h:1439`): the main fly VID `CG_FLY_TARGETING`
    /// stored, 0 while none is held.
    fly_main: u32,
    /// `m_vec_dwFlyTargets`: the extra fly VIDs `CG_ADD_FLY_TARGETING`
    /// appended, in arrival order.
    fly_extra: Vec<u32>,
    /// `m_dwAffectedEunhyungLevel` (`G/char.h:1566`): the skill power of 34 at
    /// the last cloaked attack, 0 while uncloaked (ledger 230f).
    affected_eunhyung: u32,
    /// `m_bComboIndex` (`G/char.h:1431`): the combo toggle's level, 0 while off.
    combo_index: u8,
    /// `m_bDisableCooltime` (`G/char.h:1522`): `/cooltime` sets it and it never
    /// clears; a set flag skips the cooling gates.
    no_cooltime: bool,
}

impl Default for PcSkillState {
    fn default() -> Self {
        Self {
            levels: [0; 255],
            next_read: [0; 255],
            uses: HashMap::new(),
            last_skill: None,
            fly_main: 0,
            fly_extra: Vec::new(),
            affected_eunhyung: 0,
            combo_index: 0,
            no_cooltime: false,
        }
    }
}

/// Which typed skill pipe `skill_damage_typed` runs: the one shared MELEE/RANGE/MAGIC
/// branch (`damage_range`/`damage_magic`), or the dodge-gated NORMAL body of the
/// plain bow shot (`damage_normal_range`, which also answers the stolen gold).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum SkillDamageKind {
    /// `DAMAGE_TYPE_NONE` (`SKILL_ATTR_TYPE_NORMAL`, e.g. `SKILL_HORSE_WILDATTACK_RANGE` 140).
    None,
    /// `DAMAGE_TYPE_RANGE`.
    Range,
    /// `DAMAGE_TYPE_MAGIC`.
    Magic,
    /// `DAMAGE_TYPE_NORMAL_RANGE`.
    NormalRange,
}
/// `SkillLevelUp`'s method (`G/char.h:1469-1474`): `BY_POINT` spends, `BY_BOOK`
/// climbs a MASTER (or any type-0), `BY_QUEST` climbs a GRAND. `BY_TRAIN` has
/// no caller anywhere under `server/` and never reaches here.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) enum SkillUpMethod {
    /// `SKILL_UP_BY_POINT`.
    Point,
    /// `SKILL_UP_BY_BOOK`.
    Book,
    /// `SKILL_UP_BY_QUEST`.
    Quest,
}

/// `LearnGrandMasterSkill(vnum)` (`G/char_skill.cpp:341-463`): the 7/8th-skills
/// quest's GRAND read, run by `pc.learn_grand_master_skill` while the script that
/// asked still waits for the answer. `total` is the read count including this one,
/// which the bridge already stamped in the quest flags. The read-time gate is
/// legacy's commented-out block: never read. A type-0 answers 949, a non-GRAND
/// 950/951, below the min count the roll always fails, past the max it always
/// climbs, else `number(1, count) == 2` climbs, and the stamp is always
/// `now + number(28800, 43200)` (`SKILLBOOK_NEXTREAD_MIN/MAX`, `G/config.cpp:58-59`).
/// The tail talks 954/955/956 on a climb, 952/953 else. Answers whether the skill
/// climbed; a climb is queued on the session for the store's `store_skill`.
pub(super) fn grand_master_read(
    session: &mut super::quests::Session<'_>,
    vnum: u32,
    total: i32,
) -> bool {
    let tables = session.skill_tables();
    let Some(row) = tables.get(vnum).map(|skill| skill.record) else {
        return false;
    };
    if !session.learnable(&row) {
        session.say(CHAT_TYPE_INFO, b"[LS;948]");
        return false;
    }
    if row.skill_type == 0 {
        session.say(CHAT_TYPE_INFO, b"[LS;949]");
        return false;
    }
    if master_of(session.slot(vnum)) != SKILL_GRAND_MASTER {
        let over = master_of(session.slot(vnum)) > SKILL_GRAND_MASTER;
        let notice: &[u8] = if over { b"[LS;950]" } else { b"[LS;951]" };
        session.say(CHAT_TYPE_INFO, notice);
        return false;
    }
    let last_level = session.slot(vnum);
    let index = usize::from(last_level.saturating_sub(30).min(9));
    let mut book_count = GRAND_BOOK_COUNT[index];
    if session.has_affect(AFFECT_SKILL_BOOK_BONUS) {
        book_count = if book_count & 1 == 1 {
            book_count / 2 + 1
        } else {
            book_count / 2
        };
        session.take_affect(AFFECT_SKILL_BOOK_BONUS);
    }
    let mut climbed = number(session.dice_mut(), 1, book_count) == 2;
    if total < GRAND_BOOK_MIN[index] {
        climbed = false;
    }
    if total > GRAND_BOOK_MAX[index] {
        climbed = true;
    }
    if climbed {
        session.climb_grand(vnum, &row);
    }
    let delay = number(
        session.dice_mut(),
        GRAND_READ_DELAY_MIN,
        GRAND_READ_DELAY_MAX,
    );
    let stamp = GameState::global_time().saturating_add(u32::try_from(delay).unwrap_or(0));
    session.stamp(vnum, stamp);
    if last_level == session.slot(vnum) {
        session.say(CHAT_TYPE_TALKING, b"[LS;952]");
        session.say(CHAT_TYPE_INFO, b"[LS;953]");
        return false;
    }
    session.say(CHAT_TYPE_TALKING, b"[LS;954]");
    session.say(CHAT_TYPE_TALKING, b"[LS;955]");
    session.say(CHAT_TYPE_INFO, b"[LS;956]");
    true
}

/// The yang a gold bar pays, or `None` for any other vnum (`case 80003` ..
/// `case 80008`, `G/char_item.cpp:3335-3340`).
fn gold_bar_gold(vnum: u32) -> Option<u32> {
    vnum.checked_sub(80_003)
        .and_then(|slot| GOLD_BAR_GOLD.get(usize::try_from(slot).unwrap_or(usize::MAX)))
        .copied()
}

impl GameState {
    /// Share the hosted PC skill rows boot loaded. Without them every cast refuses
    /// (as an unknown vnum does).
    #[must_use]
    pub fn with_pc_skills(mut self, skills: Arc<gamedata::pc_skill_data::PcSkills>) -> Self {
        self.pc_skill_tables = skills;
        self
    }

    /// Share the skill name index boot loaded. Without it every `/setskill`
    /// line answers no such skill.
    #[must_use]
    pub fn with_skill_names(mut self, names: Arc<gamedata::pc_skill_data::SkillNames>) -> Self {
        self.skill_names = names;
        self
    }

    /// Share the hosted guild skill rows boot loaded. Without them every up and cast
    /// refuses (as an unknown vnum does).
    #[must_use]
    pub fn with_guild_skills(
        mut self,
        skills: Arc<gamedata::guild_skill_data::GuildSkills>,
    ) -> Self {
        self.guild_skill_tables = skills;
        self
    }

    /// The skill state of the player under `vid`, creating it.
    pub(super) fn pc_skill_state(&mut self, vid: u32) -> &mut PcSkillState {
        self.pc_skills.entry(vid).or_default()
    }

    /// The skill level of the player under `vid` for `vnum`
    /// (`GetSkillLevel`, `G/char_skill.cpp:3198-3210`): 0 past vnum 254,
    /// clamped to 40.
    pub(super) fn pc_skill_level(&self, vid: u32, vnum: u32) -> u8 {
        if vnum >= 255 {
            return 0;
        }
        self.pc_skills
            .get(&vid)
            .map_or(0, |state| state.levels[vnum as usize].min(40))
    }

    /// Set a skill level in memory (tests only, until skill-up lands).
    #[cfg(test)]
    pub(super) fn set_pc_skill_level(&mut self, vid: u32, vnum: u32, level: u8) {
        if vnum < 255 {
            self.pc_skill_state(vid).levels[vnum as usize] = level.min(40);
        }
    }
    /// `do_skillup` + ``SkillLevelUp``(`vnum`, `SKILL_UP_BY_POINT`)
    /// (`G/cmd_general.cpp:904-972`, `G/char_skill.cpp:723-907`): the `/skillup`
    /// chat line's vnum climbs one level when every gate passes. `rest` is the
    /// line after the command word.
    ///
    /// The parse is `one_argument` + `str_to_number<DWORD>`: the first argument's
    /// leading digits, wrapping mod 2^32 (32-bit `strtoul`), a non-digit start
    /// reading 0. An empty arg returns silently.
    ///
    /// The gates, in legacy order: `CanUseSkill` or the else-switch (horse
    /// 137-140, the 7/8 anti 112-119, 141/142, the 7/8 anti/help 221-228/236-243
    /// — `__7AND8TH_SKILLS__` is ON in `prodomodefines.h:165`), the 112-119
    /// zero-level refusal (the quest/grand shapes are ported and the 7/8 types
    /// sibling refusal on 221-243 (`:737-742`), the unknown-row refusal (a hosted
    /// row, so the 112-119 anti vnums refuse here: none is hosted), the `>= 255`
    /// refusal,
    /// `DISABLE_BY_POINT_UP` point-method gate, the level limit, the prereq arm,
    /// the `FIX_SECONDARY_SKILL` group gate, the spend (`SUB_SKILL` for type 0,
    /// `SKILL` for 1-4/6, `HORSE_SKILL` for 5), the climb (`SetSkillLevel`'s
    /// ladder), and the typed 17/30/40 jump draws (`ENABLE_FORCE2MASTERSKILL` is
    /// ON, so the NORMAL draw jumps straight to 20; the quest-flag arm is
    /// compiled out). `g_bSkillDisable` is a dead test global, always false; a
    /// polymorphed caller hears `[LS;521]`. A landed up spends the point
    /// (its point-change record goes out), climbs the level, recomputes the
    /// points, and sends byte 76 with all 255 slots (`SkillLevelPacket`).
    /// Returns the vnum and its new level when the up lands, for the store's
    /// `store_skill`.
    pub(super) fn skill_up(&mut self, vid: Vid, rest: &[u8]) -> Option<(u8, u8)> {
        let vnum = skill_up_vnum(rest)?;
        // `do_skillup` (`G/cmd_general.cpp:917-922`), after the empty line; the popup chats.
        if self.is_secured(vid) {
            let mover = self.own_mover(vid)?;
            let _sent = self.write_to_client(vid, self.protected_popup(mover));
            return None;
        }
        let (job, group) = {
            let body = self.bodies.get(&vid)?;
            (body.card.job, body.card.skill_group)
        };
        let up = self.skill_level_up(vid, job, group, vnum, SkillUpMethod::Point);
        // `SkillLevelUp`'s polymorph arm (`G/char_skill.cpp:731-736`) talks here,
        // after the parse and the lock, when a morphed caller asked for a vnum the
        // arms would otherwise reach.
        if up.is_none()
            && self
                .points_of(vid.raw())
                .is_some_and(world::character::Points::is_polymorphed)
            && Self::skill_arms_reach(job, group, vnum)
        {
            use protocol::gc_chat::CHAT_TYPE_INFO;
            if let Some(mover) = self.own_mover(vid) {
                self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;521]", &[]);
            }
        }
        up
    }

    /// The `/skillup` dispatch arms (`G/cmd_general.cpp:928-973`): `CanUseSkill` or
    /// the else-switch, before `SkillLevelUp`'s own gates see the vnum.
    fn skill_arms_reach(job: u8, group: u8, vnum: u32) -> bool {
        gamedata::pc_skill_data::can_use(job, group, false, vnum)
            || matches!(
                vnum,
                137..=140
                    | SKILL_ANTI_FIRST..=SKILL_ANTI_LAST
                    | SKILL_ADD_HP
                    | SKILL_RESIST_PENETRATE
                    | SKILL_NEW_FIRST..=SKILL_NEW_LAST
                    | SKILL_HELP_FIRST..=SKILL_HELP_LAST
            )
    }

    /// `SkillLevelUp`'s gate half: the level the up would climb to, or `None`
    /// when any gate refuses. The polymorph arm (`G/char_skill.cpp:731-736`)
    /// is silent here: only `/skillup` talks (`[LS;521]`), the book and quest
    /// climbs pass through `LearnSkillByBook`, whose refusal replaces it.
    fn skill_up_level(
        &self,
        vid: Vid,
        job: u8,
        group: u8,
        vnum: u32,
        method: SkillUpMethod,
    ) -> Option<u8> {
        if self
            .points_of(vid.raw())
            .is_some_and(world::character::Points::is_polymorphed)
        {
            return None;
        }
        let usable = gamedata::pc_skill_data::can_use(job, group, false, vnum)
            || matches!(
            vnum,
            137..=140 | SKILL_ANTI_FIRST..=SKILL_ANTI_LAST | SKILL_ADD_HP | SKILL_RESIST_PENETRATE | SKILL_NEW_FIRST..=SKILL_NEW_LAST | SKILL_HELP_FIRST..=SKILL_HELP_LAST,
            );
        if !usable {
            return None;
        }
        if (SKILL_ANTI_FIRST..=SKILL_ANTI_LAST).contains(&vnum)
            && self.pc_skill_level(vid.raw(), vnum) == 0
        {
            return None;
        }
        // `SkillLevelUp`'s 7/8 gate (`:737-742`): an anti/help vnum the `SkillCanUp`
        // sibling check refuses climbs nothing, even at level 0.
        if (SKILL_NEW_FIRST..=SKILL_HELP_LAST).contains(&vnum) && !self.skill_can_up(vid, vnum) {
            return None;
        }
        let row = self.pc_skill_tables.get(vnum).map(|skill| skill.record)?;
        if vnum >= SKILL_MAX_NUM {
            return None;
        }
        if !self.is_learnable_skill(vid, job, group, &row) {
            return None;
        }
        let level = self.pc_skill_level(vid.raw(), vnum);
        // The master gates (`:773-799`): a typed GRAND climbs by quest only, a
        // PERFECT never; BY_POINT climbs a NORMAL without the disable flag, BY_BOOK
        // a typed MASTER (any type-0 rides the book), BY_QUEST a typed GRAND.
        if row.skill_type != 0 {
            match master_of(level) {
                SKILL_GRAND_MASTER if method != SkillUpMethod::Quest => return None,
                SKILL_PERFECT_MASTER => return None,
                _ => {}
            }
        }
        match method {
            SkillUpMethod::Point => {
                if master_of(level) != SKILL_NORMAL
                    || row.flag & SKILL_FLAG_DISABLE_BY_POINT_UP != 0
                {
                    return None;
                }
            }
            SkillUpMethod::Book => {
                if row.skill_type != 0 && master_of(level) != SKILL_MASTER {
                    return None;
                }
            }
            SkillUpMethod::Quest => {
                if row.skill_type != 0 && master_of(level) != SKILL_GRAND_MASTER {
                    return None;
                }
                if row.skill_type == 0 {
                    return None;
                }
            }
        }
        let pc_level = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points())
            .map_or(0, world::character::Points::level);
        if pc_level < row.level_limit {
            return None;
        }
        if row.pre_skill_vnum != 0
            && master_of(self.pc_skill_level(vid.raw(), row.pre_skill_vnum)) == SKILL_NORMAL
            && self.pc_skill_level(vid.raw(), row.pre_skill_vnum) < row.pre_skill_level
        {
            return None;
        }
        if row.skill_type != 0 && group == 0 {
            return None;
        }
        Some(level)
    }

    /// `SkillLevelUp(vnum, method)`'s spend-and-climb half (`:802-907`): `BY_POINT`
    /// spends the typed point, every method climbs the level with the typed
    /// jump draws, recomputes 141, and sends byte 76.
    fn skill_level_up(
        &mut self,
        vid: Vid,
        job: u8,
        group: u8,
        vnum: u32,
        method: SkillUpMethod,
    ) -> Option<(u8, u8)> {
        let level = self.skill_up_level(vid, job, group, vnum, method)?;
        let row = self.pc_skill_tables.get(vnum).map(|skill| skill.record)?;
        if method == SkillUpMethod::Point {
            let spend = match row.skill_type {
                0 => point::POINT_SUB_SKILL,
                1..=4 | 6 => point::POINT_SKILL,
                5 => point::POINT_HORSE_SKILL,
                _ => return None,
            };
            let charged = {
                let points = self.pc_points_mut(vid.raw())?;
                if points.get_point(spend) < 1 {
                    return None;
                }
                points
                    .point_change(spend, -1, false, false)
                    .unwrap_or_default()
                    .clone()
            };
            self.send_point_records(vid, &charged);
        }
        let mut climbed = level.saturating_add(1).min(40);
        // The typed jump (`:852-888`) reads the master type `SetSkillLevel` just set from
        // the new level (`:204-211`): NORMAL is below 20, so its `>= 17` arm lands 20
        // (`ENABLE_FORCE2MASTERSKILL`, `:31`); MASTER is 20-29 and GRAND 30-39, so their
        // `>= 30` draw (`:875-880`) and `>= 40` set (`:882-887`) never fire.
        if row.skill_type != 0 && master_of(climbed) == SKILL_NORMAL && climbed >= 17 {
            climbed = 20;
        }
        self.pc_skill_state(vid.raw()).levels[vnum as usize] = climbed;
        if vnum == SKILL_ADD_HP {
            self.refresh_passive_hp(vid);
        } else if matches!(
            vnum,
            SKILL_MONSTER_BONUS | SKILL_STONE_BONUS | SKILL_BOSS_BONUS
        ) {
            self.refresh_passive_bonus(vid, vnum);
        }
        self.send_skill_levels(vid);
        let slot = u8::try_from(vnum).ok()?;
        Some((slot, climbed))
    }

    /// `SkillLevelDown` (`G/char_skill.cpp:647-722`): the forget arm's drop. The gates
    /// refuse silently (`m_pSkillLevels` always stands; `g_bSkillDisable` is a dead
    /// false): a morphed caller, an unknown row, an unlearnable skill, a mastered
    /// skill, no group, a vnum past 254, a level of 0 — and, under the compiled-in
    /// `__7AND8TH_SKILLS__`, an anti/help vnum (221-243) at level 1, which never
    /// drops to 0. A landed down refunds one typed point (`SUB_SKILL` for type 0,
    /// `SKILL` for 1-4/6, `HORSE_SKILL` for 5, whose record goes out), drops the
    /// level by one, recomputes the points, and sends byte 76 with all 255 slots
    /// (`SkillLevelPacket`). The general compute refreshes the passives from the
    /// dropped level (no 141-specific call exists on the way down, as none does on the
    /// way up outside the climb); the `ENABLE_REWARD_SYSTEM` tail stays out, as on the
    /// way up. Answers the vnum and its new level when the down lands, for the store's
    /// `store_skill`.
    fn skill_level_down(&mut self, vid: Vid, job: u8, group: u8, vnum: u32) -> Option<(u8, u8)> {
        if self
            .points_of(vid.raw())
            .is_some_and(world::character::Points::is_polymorphed)
        {
            return None;
        }
        let row = self.pc_skill_tables.get(vnum).map(|skill| skill.record)?;
        if !self.is_learnable_skill(vid, job, group, &row) {
            return None;
        }
        let level = self.pc_skill_level(vid.raw(), vnum);
        if master_of(level) != SKILL_NORMAL {
            return None;
        }
        if group == 0 {
            return None;
        }
        if vnum >= SKILL_MAX_NUM {
            return None;
        }
        if level == 0 {
            return None;
        }
        if (SKILL_NEW_FIRST..=SKILL_HELP_LAST).contains(&vnum) && level == 1 {
            return None;
        }
        let refund = match row.skill_type {
            0 => point::POINT_SUB_SKILL,
            1..=4 | 6 => point::POINT_SKILL,
            5 => point::POINT_HORSE_SKILL,
            _ => return None,
        };
        let refunded = {
            let points = self.pc_points_mut(vid.raw())?;
            points
                .point_change(refund, 1, false, false)
                .unwrap_or_default()
                .clone()
        };
        self.send_point_records(vid, &refunded);
        let down = level.saturating_sub(1);
        self.pc_skill_state(vid.raw()).levels[vnum as usize] = down;
        if let Some(points) = self.pc_points_mut(vid.raw()) {
            let recomputed = points.compute_points();
            self.send_point_records(vid, &recomputed);
        }
        self.send_skill_levels(vid);
        let slot = u8::try_from(vnum).ok()?;
        Some((slot, down))
    }

    /// `IsLearnableSkill` (`G/char_skill.cpp:260-339`): the row is known, below row is known, below
    /// 40, a type-0 below its max, a type-5 (140 needs an assassin), else a
    /// grouped row of the job's type, a type-6 anti vnum with no sibling
    /// learned, or a learned new/help vnum (221-228/236-243, the compiled-in
    /// `__7AND8TH_SKILLS__` arm). The 112-119 arms never fire (their rows stay out).
    fn is_learnable_skill(
        &self,
        vid: Vid,
        job: u8,
        group: u8,
        row: &gamedata::records::SkillTableRecord,
    ) -> bool {
        let level = self.pc_skill_level(vid.raw(), row.vnum);
        if level >= 40 {
            return false;
        }
        if row.skill_type == 0 {
            return level < row.max_level;
        }
        if row.skill_type == 5 {
            return row.vnum != SKILL_HORSE_WILDATTACK_RANGE || job == JOB_ASSASSIN;
        }
        if group == 0 {
            return false;
        }
        if row.skill_type.wrapping_sub(1) == job {
            return true;
        }
        if row.skill_type == 6 {
            if (SKILL_ANTI_FIRST..SKILL_ANTI_FIRST + 4).contains(&row.vnum) {
                return (SKILL_ANTI_FIRST..SKILL_ANTI_FIRST + 4)
                    .filter(|sibling| *sibling != row.vnum)
                    .all(|sibling| self.pc_skill_level(vid.raw(), sibling) == 0);
            }
            if (SKILL_ANTI_FIRST + 4..=SKILL_ANTI_LAST).contains(&row.vnum) {
                return (SKILL_ANTI_FIRST + 4..=SKILL_ANTI_LAST)
                    .filter(|sibling| *sibling != row.vnum)
                    .all(|sibling| self.pc_skill_level(vid.raw(), sibling) == 0);
            }
            if (SKILL_NEW_FIRST..=SKILL_NEW_LAST).contains(&row.vnum)
                || (SKILL_HELP_FIRST..=SKILL_HELP_LAST).contains(&row.vnum)
            {
                return level != 0;
            }
        }
        false
    }
    /// `LearnSkillByBook(vnum, prob)` (`:466-645`): the gates (row, learnable,
    /// 20k exp below the max level, typed MASTER, the read-time stamp with the
    /// no-delay consume), then the `prob` arm (bonus-inflated `number(1,100)`
    /// roll, climb by book) or the training arm (exp spend, flag read, bonus
    /// zeroing, the 65 % train roll, the count ladder, `SkillLevelUp` by book,
    /// flag write). `test_server` is always false here, `ENABLE_MASTER_SKILL_
    /// BOOK_NO_STEPS` is off (see `prodomodefines.h`), and the read-time stamp
    /// moves only in the item arm, not here.
    ///
    /// The first answer is whether the read passed its gates: legacy returns
    /// true (and the item arm consumes the book and stamps the read time) even
    /// when the roll fails and nothing climbs (`:633-644` fall through to
    /// `return true`). The second is the climbed slot, for the store's
    /// `store_skill`, or `None` when nothing climbed.
    fn learn_skill_by_book(
        &mut self,
        vid: Vid,
        mover: Mover,
        vnum: u32,
        prob: u8,
    ) -> (bool, Option<(u8, u8)>) {
        let Some(row) = self.pc_skill_tables.get(vnum).map(|skill| skill.record) else {
            return (false, None);
        };
        let (job, group) = match self.bodies.get(&vid) {
            Some(body) => (body.card.job, body.card.skill_group),
            None => return (false, None),
        };
        if !self.is_learnable_skill(vid, job, group, &row) {
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;948]", &[]);
            return (false, None);
        }
        let pc_level = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points())
            .map_or(0, world::character::Points::level);
        let need_exp = if i32::from(pc_level) < self.exp_limits.max_level {
            BOOK_NEED_EXP
        } else {
            0
        };
        let have_exp = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points())
            .map_or(0, world::character::Points::exp);
        if have_exp < need_exp {
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;957]", &[]);
            return (false, None);
        }
        if row.skill_type != 0 && master_of(self.pc_skill_level(vid.raw(), vnum)) != SKILL_MASTER {
            let over = master_of(self.pc_skill_level(vid.raw(), vnum)) > SKILL_MASTER;
            let notice: &[u8] = if over { b"[LS;959]" } else { b"[LS;960]" };
            self.tell(vid, mover, CHAT_TYPE_INFO, notice, &[]);
            return (false, None);
        }
        let now = Self::global_time();
        let next = self
            .pc_skills
            .get(&vid.raw())
            .map_or(0, |state| state.next_read[vnum as usize]);
        if now < next
            && !self.affect_events.get(&vid).is_some_and(|event| {
                Self::has_book_affect(&event.affects, AFFECT_SKILL_NO_BOOK_DELAY)
            })
        {
            self.skill_learn_wait_more_time_message(vid, mover, next - now);
            return (false, None);
        }
        if now < next {
            let _gone = self.remove_pc_affect(vid, AFFECT_SKILL_NO_BOOK_DELAY);
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;377]", &[]);
        }
        let last_level = self.pc_skill_level(vid.raw(), vnum);
        if prob != 0 {
            let mut chance = prob;
            if Self::has_book_affect(
                &self
                    .affect_events
                    .get(&vid)
                    .map_or(Vec::new(), |event| event.affects.clone()),
                AFFECT_SKILL_BOOK_BONUS,
            ) {
                chance = chance.saturating_add(prob / 2);
                let _gone = self.remove_pc_affect(vid, AFFECT_SKILL_BOOK_BONUS);
            }
            if number(&mut self.dice, 1, 100) <= i32::from(chance) {
                let climbed = self.skill_level_up(vid, job, group, vnum, SkillUpMethod::Book);
                // The tail (`G/char_skill.cpp:630-642`) tells the climb after byte 76.
                self.book_read_tail(vid, mover, vnum, last_level);
                return (true, climbed);
            }
            self.book_read_tail(vid, mover, vnum, last_level);
            return (true, None);
        }
        self.train_master_skill(vid, mover, vnum, last_level, need_exp)
    }
    /// The `prob == 0` training arm (`:552-632`): spends the exp, reads the
    /// `traning_master_skill.{vnum}.read_count` flag (0 unset), zeroes the
    /// percent on the book bonus, rolls `number(1,100) > percent`, climbs on a
    /// full count and otherwise bumps the count with a 961-963 talking line and
    /// the 995 remainder. Without quests (`quests: None`) the flag reads 0 and
    /// the count never persists, so a sub-max MASTER read trains but never
    /// climbs — the no-quest shape of legacy's NULL-`GetPC` arm.
    fn train_master_skill(
        &mut self,
        vid: Vid,
        mover: Mover,
        vnum: u32,
        last_level: u8,
        need_exp: i64,
    ) -> (bool, Option<(u8, u8)>) {
        let Ok(character) = self.characters.find_by_vid(vid) else {
            return (false, None);
        };
        let pid = character.player_id();
        if need_exp > 0 {
            let lost = {
                let max_level = self.exp_limits.max_level;
                let Some(points) = self.pc_points_mut(vid.raw()) else {
                    return (false, None);
                };
                points
                    .lose_exp(need_exp, max_level)
                    .map(|record| vec![record])
            };
            if let Some(records) = lost {
                self.send_point_records(vid, &records);
            }
        }
        let flag = format!("traning_master_skill.{vnum}.read_count");
        let read_count = self
            .quests
            .as_ref()
            .and_then(|quests| quests.manager().quest_flag(pid, flag.as_bytes()))
            .unwrap_or(0);
        let mut percent = 65;
        if self
            .affect_events
            .get(&vid)
            .is_some_and(|event| Self::has_book_affect(&event.affects, AFFECT_SKILL_BOOK_BONUS))
        {
            percent = 0;
            let _gone = self.remove_pc_affect(vid, AFFECT_SKILL_BOOK_BONUS);
        }
        if number(&mut self.dice, 1, 100) <= percent {
            self.book_read_tail(vid, mover, vnum, last_level);
            return (true, None);
        }
        let need_bookcount = i32::from(last_level.saturating_sub(20));
        if read_count < need_bookcount {
            if let Some(quests) = self.quests.as_mut() {
                quests
                    .manager_mut()
                    .set_quest_flag(pid, flag.as_bytes(), read_count + 1);
            }
            let talking: &[u8] = match number(&mut self.dice, 1, 3) {
                1 => b"[LS;961]",
                2 => b"[LS;962]",
                _ => b"[LS;963]",
            };
            self.tell(vid, mover, CHAT_TYPE_TALKING, talking, &[]);
            let left = [Arg::Int(i64::from(need_bookcount - read_count))];
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;995;%d]", &left);
            return (true, None);
        }
        if let Some(quests) = self.quests.as_mut() {
            quests.manager_mut().set_quest_flag(pid, flag.as_bytes(), 0);
        }
        let (job, group) = match self.bodies.get(&vid) {
            Some(body) => (body.card.job, body.card.skill_group),
            None => return (false, None),
        };
        let climbed = self.skill_level_up(vid, job, group, vnum, SkillUpMethod::Book);
        self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;964]", &[]);
        (true, climbed)
    }
    /// The `UseItemEx` book arms (`G/char_item.cpp:3282-3331` for `ITEM_SKILLBOOK`,
    /// `:4407-4790` for the `ITEM_USE` books): the item's skill and chance, its gates,
    /// then `LearnSkillByBook`. No polymorph is ported (`m_dwPolymorphRace` is always 0),
    /// so every `IsPolymorphed` gate passes. `values` are the proto's six `alValues`
    /// (`GetValue`), `socket0` the item's socket 0 (only 50300 reads it).
    ///
    /// The first answer is whether a book was read: the caller consumes one and stamps
    /// `next_read[vnum] = now + number(64800, 108000)` (`SKILLBOOK_DELAY_MIN/MAX`,
    /// `C/length.h:73-74`). The second is the climbed slot, for the store.
    /// `None` (with `false`) means no book arm matched: the caller runs the world step.
    /// The skill book's gate half: the skill and chance its arm would read, or
    /// `None` when the arm refuses. The ladder, language, summon, passive,
    /// craft, mining and horse arms below (see `read_skill_book`).
    /// The leadership and combo book arms (`:4407-4479`), which refuse from
    /// inside their ladder: 50301 reads values 0-1 (its poly gate answers 521,
    /// its siblings 1041 — both pass with no polymorph), combo climbs at 30
    /// then 50, twice. `None` means the item is no basic arm.
    fn book_basic_arms(
        &self,
        vid: Vid,
        mover: Mover,
        item_vnum: u32,
        values: [i32; 6],
    ) -> Option<(u32, u8, bool)> {
        match item_vnum {
            50301..=50303 => {
                // `:4410-4415`: the leader trio refuses a morphed reader with 521.
                if self
                    .points_of(vid.raw())
                    .is_some_and(world::character::Points::is_polymorphed)
                {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;521]", &[]);
                    return None;
                }
                let level = self.pc_skill_level(vid.raw(), SKILL_LEADERSHIP);
                if i32::from(level) < values[0] {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;274]", &[]);
                    return None;
                }
                if i32::from(level) >= values[1] {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;284]", &[]);
                    return None;
                }
                Some((SKILL_LEADERSHIP, 0, false))
            }
            50304..=50306 => {
                // `:4437-4442`: the combo trio refuses a morphed reader with 1041.
                if self
                    .points_of(vid.raw())
                    .is_some_and(world::character::Points::is_polymorphed)
                {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;1041]", &[]);
                    return None;
                }
                let level = self.pc_skill_level(vid.raw(), SKILL_COMBO);
                let pc_level = self.pc_level(vid);
                if level == 0 && pc_level < 30 {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;295]", &[]);
                    return None;
                }
                if level == 1 && pc_level < 50 {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;305]", &[]);
                    return None;
                }
                if level >= 2 {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;316]", &[]);
                    return None;
                }
                Some((
                    SKILL_COMBO,
                    u8::try_from(values[0].clamp(0, 100)).unwrap_or(100),
                    false,
                ))
            }
            _ => None,
        }
    }

    fn book_arm_gates(
        &self,
        vid: Vid,
        mover: Mover,
        item_vnum: u32,
        values: [i32; 6],
    ) -> Option<(u32, u8, bool)> {
        if let Some(armed) = self.book_basic_arms(vid, mover, item_vnum, values) {
            return Some(armed);
        }
        if !(50311..=50313).contains(&item_vnum)
            && item_vnum != 50061
            && !(50314..=50316).contains(&item_vnum)
            && !(50323..=50326).contains(&item_vnum)
            && !(50335..=50340).contains(&item_vnum)
            && !(50902..=50904).contains(&item_vnum)
            && item_vnum != 50600
            && item_vnum != 50060
        {
            return None;
        }
        if self.book_morph_refused(vid, mover, item_vnum) {
            return None;
        }
        let pct = values[1].clamp(0, 100);
        let armed: Option<(u32, u8)> = match item_vnum {
            // `:4481-4509`: the language trio; the empire gate refuses a book of the
            // reader's own tongue (`skill - 126 + 1 == empire`).
            50311..=50313 => {
                let skill = values[0];
                if skill <= 0 {
                    return None;
                }
                let vnum = u32::try_from(skill).unwrap_or(0);
                let empire = self.bodies.get(&vid).map_or(0, |body| body.card.empire);
                if self.pc_skill_level(vid.raw(), vnum) >= 20
                    || vnum.wrapping_sub(SKILL_LANGUAGE1).wrapping_add(1) == u32::from(empire)
                {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;328]", &[]);
                    return None;
                }
                Some((vnum, u8::try_from(pct).unwrap_or(100)))
            }
            // `:4511-4539`: the summon book (50061: value 0 is 131).
            50061 => {
                let skill = values[0];
                if skill <= 0 {
                    return None;
                }
                let vnum = u32::try_from(skill).unwrap_or(0);
                if self.pc_skill_level(vid.raw(), vnum) >= 10 {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;948]", &[]);
                    return None;
                }
                Some((vnum, u8::try_from(pct).unwrap_or(100)))
            }
            // `:4541-4633`: the passive ladder (low, high, chance, PC level). 50323/50324
            // are `ITEM_GIFTBOX` on the owner's data, so they never reach this arm (230g).
            50314..=50316 | 50323..=50326 | 50335..=50340 => {
                let skill = match item_vnum {
                    50314..=50316 => SKILL_POLYMORPH,
                    50323..=50324 => SKILL_ADD_HP,
                    50325..=50326 => SKILL_RESIST_PENETRATE,
                    50335..=50336 => SKILL_MONSTER_BONUS,
                    50337..=50338 => SKILL_STONE_BONUS,
                    _ => SKILL_BOSS_BONUS,
                };
                if self.pc_level(vid) < values[3] {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;350]", &[]);
                    return None;
                }
                if self.pc_skill_level(vid.raw(), skill) >= 40 {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;948]", &[]);
                    return None;
                }
                if i32::from(self.pc_skill_level(vid.raw(), skill)) < values[0] {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;274]", &[]);
                    return None;
                }
                if i32::from(self.pc_skill_level(vid.raw(), skill)) >= values[1] {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;371]", &[]);
                    return None;
                }
                Some((skill, u8::try_from(values[2].clamp(0, 100)).unwrap_or(100)))
            }
            // `:4635-4671` (123) and `:4673-4701` (124): below 40 only.
            50902..=50904 => {
                if self.pc_skill_level(vid.raw(), SKILL_CREATE) >= 40 {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;948]", &[]);
                    return None;
                }
                Some((SKILL_CREATE, u8::try_from(pct).unwrap_or(100)))
            }
            50600 => {
                if self.pc_skill_level(vid.raw(), SKILL_MINING) >= 40 {
                    self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;948]", &[]);
                    return None;
                }
                Some((SKILL_MINING, u8::try_from(pct).unwrap_or(100)))
            }
            // `:4703-4762`: the horse book runs its own body (see `read_horse_book`).
            50060 => Some((0, u8::try_from(pct).unwrap_or(100))),
            _ => None,
        };
        let (vnum, prob) = armed?;
        Some((vnum, prob, item_vnum == 50060))
    }

    /// Every later book arm refuses a morphed reader first: the passive ladder
    /// (`:4562-4567`) with 521, the language, summon, craft, mining, and horse
    /// arms with 1041 (`:4491-4496`, `:4517-4522`, and `:4650` on). Answers
    /// whether the read refused.
    fn book_morph_refused(&self, vid: Vid, mover: Mover, item_vnum: u32) -> bool {
        if !self
            .points_of(vid.raw())
            .is_some_and(world::character::Points::is_polymorphed)
        {
            return false;
        }
        let notice: &[u8] = if (50314..=50316).contains(&item_vnum)
            || (50323..=50326).contains(&item_vnum)
            || (50335..=50340).contains(&item_vnum)
        {
            b"[LS;521]"
        } else {
            b"[LS;1041]"
        };
        self.tell(vid, mover, CHAT_TYPE_INFO, notice, &[]);
        true
    }

    pub(super) fn read_skill_book(
        &mut self,
        vid: Vid,
        mover: Mover,
        item_vnum: u32,
        socket0: i32,
        values: [i32; 6],
    ) -> (bool, Option<(u8, u8)>) {
        let proto = match self.protos.get(item_vnum) {
            Some(proto) => proto.clone(),
            None => return (false, None),
        };
        if proto.item_type == gamedata::item_kind::ITEM_SKILLBOOK {
            // `:3282-3288`: a morphed reader refuses with 1041, the book kept.
            if self
                .points_of(vid.raw())
                .is_some_and(world::character::Points::is_polymorphed)
            {
                self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;1041]", &[]);
                return (false, None);
            }
            // `:3282-3331`: 50300 reads the socket, every other book value 0.
            let skill = if item_vnum == 50300 {
                socket0
            } else {
                values[0]
            };
            if skill <= 0 {
                // Legacy destroys the book (`RemoveItem`) and refuses. The Rewrite keeps it:
                // silently destroying a player's item is a Divergence (230g).
                return (false, None);
            }
            let vnum = u32::try_from(skill).unwrap_or(0);
            // `TrainSkill` first (`G/char_item.cpp:3310-3311`): a standing follower
            // reads the book as training.
            if self.shaman_train_book(vid, mover, vnum) {
                return (true, None);
            }
            let (read, climbed) = self.learn_skill_by_book(vid, mover, vnum, 0);
            if read {
                self.stamp_next_read(vid, vnum);
            }
            return (read, climbed);
        }
        if proto.item_type != gamedata::item_kind::ITEM_USE
            || proto.sub_type != gamedata::item_kind::USE_SPECIAL
        {
            return (false, None);
        }
        let Some((vnum, prob, horse)) = self.book_arm_gates(vid, mover, item_vnum, values) else {
            return (false, None);
        };
        if horse {
            return self.read_horse_book(vid, mover, i32::from(prob));
        }
        let (read, climbed) = self.learn_skill_by_book(vid, mover, vnum, prob);
        if read {
            self.stamp_next_read(vid, vnum);
        }
        (read, climbed)
    }

    /// `case ITEM_SKILLFORGET` (`G/char_item.cpp:3262-3279`): the socket names the skill,
    /// `SkillLevelDown` drops it, and 78 tells the forget while 88 tells the refusal
    /// (the down's gates are all silent, the morph gate included — a morphed forgetter
    /// hears 88, not 1041). A socket of 0 or less refuses silently with the book kept,
    /// as with skill books: legacy destroys it, and silently destroying a player's item
    /// is the same Divergence (230g). Answers the forget and, when it lands, the slot
    /// and level for the store.
    pub(super) fn forget_skill(
        &mut self,
        vid: Vid,
        mover: Mover,
        socket0: i32,
    ) -> (bool, Option<(u8, u8)>) {
        if socket0 <= 0 {
            return (false, None);
        }
        let vnum = u32::try_from(socket0).unwrap_or(0);
        let (job, group) = match self.bodies.get(&vid) {
            Some(body) => (body.card.job, body.card.skill_group),
            None => return (false, None),
        };
        if let Some((slot, down)) = self.skill_level_down(vid, job, group, vnum) {
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;78]", &[]);
            (true, Some((slot, down)))
        } else {
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;88]", &[]);
            (false, None)
        }
    }

    /// `SetSkillNextReadTime(vnum, now + number(64800, 108000))` after a read the gates
    /// passed. It sends nothing (`G/char_skill.cpp:70-74`): the client sees the stamp in the
    /// next byte 76.
    fn stamp_next_read(&mut self, vid: Vid, vnum: u32) {
        if vnum >= 255 {
            return;
        }
        let delay = number(&mut self.dice, SKILLBOOK_DELAY_MIN, SKILLBOOK_DELAY_MAX);
        let stamp = Self::global_time().saturating_add(u32::try_from(delay).unwrap_or(0));
        self.pc_skill_state(vid.raw()).next_read[vnum as usize] = stamp;
    }

    /// The horse book's own body (`:4703-4762`): level 50, the read-time gate with the
    /// no-delay consume, the triple cap (`POINT_HORSE_SKILL` past 19, either riding trio
    /// past 59), the chance roll, `POINT_HORSE_SKILL + 1` with the read stamp on success,
    /// 382 on failure. `test_server` is always false here. Consumes always (the caller
    /// consumes on `true`); stamps only on success.
    fn read_horse_book(&mut self, vid: Vid, mover: Mover, pct: i32) -> (bool, Option<(u8, u8)>) {
        if self.pc_level(vid) < 50 {
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;376]", &[]);
            return (false, None);
        }
        let now = Self::global_time();
        let next = self
            .pc_skills
            .get(&vid.raw())
            .map_or(0, |state| state.next_read[SKILL_HORSE as usize]);
        if now < next {
            if self.affect_events.get(&vid).is_some_and(|event| {
                Self::has_book_affect(&event.affects, AFFECT_SKILL_NO_BOOK_DELAY)
            }) {
                let _gone = self.remove_pc_affect(vid, AFFECT_SKILL_NO_BOOK_DELAY);
                self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;377]", &[]);
            } else {
                self.skill_learn_wait_more_time_message(vid, mover, next - now);
                return (false, None);
            }
        }
        let horse = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points())
            .map_or(0, |points| points.get_point(point::POINT_HORSE_SKILL));
        let wild = i32::from(self.pc_skill_level(vid.raw(), SKILL_HORSE_WILDATTACK));
        let range = i32::from(self.pc_skill_level(vid.raw(), SKILL_HORSE_WILDATTACK_RANGE));
        let charge = i32::from(self.pc_skill_level(vid.raw(), SKILL_HORSE_CHARGE));
        let escape = i32::from(self.pc_skill_level(vid.raw(), SKILL_HORSE_ESCAPE));
        if horse >= 20 || wild + charge + escape >= 60 || range + charge + escape >= 60 {
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;378]", &[]);
            return (false, None);
        }
        if number(&mut self.dice, 1, 100) <= pct {
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;379]", &[]);
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;380]", &[]);
            self.change_pc_point(vid, point::POINT_HORSE_SKILL, 1, false);
            self.stamp_next_read(vid, SKILL_HORSE);
        } else {
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;382]", &[]);
        }
        (true, None)
    }

    /// The PC level of the player under `vid` (`GetLevel`), 0 while it is gone.
    fn pc_level(&self, vid: Vid) -> i32 {
        self.characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points())
            .map_or(0, |points| i32::from(points.level()))
    }

    /// The shared read tail (`:633-644`): a changed level talks 954/955 and
    /// infos 964, else 952/953. The `CharLog` lines are the operator log's, not
    /// the wire's.
    fn book_read_tail(&self, vid: Vid, mover: Mover, vnum: u32, last_level: u8) {
        if last_level == self.pc_skill_level(vid.raw(), vnum) {
            self.tell(vid, mover, CHAT_TYPE_TALKING, b"[LS;952]", &[]);
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;953]", &[]);
        } else {
            self.tell(vid, mover, CHAT_TYPE_TALKING, b"[LS;954]", &[]);
            self.tell(vid, mover, CHAT_TYPE_TALKING, b"[LS;955]", &[]);
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;964]", &[]);
        }
    }
    /// `SkillLearnWaitMoreTimeMessage(ms)` (`:3264-3300`): the TALKING lines for
    /// the seconds a read still waits (3m/5m/10m/30m/1h/2h/3h/6h/12h/18h ladder;
    /// 978-979 share 3-6h, 981-982 6-12h, 983-984 12-18h, 985-986 past it).
    pub(super) fn skill_learn_wait_more_time_message(&self, vid: Vid, mover: Mover, wait: u32) {
        let lines: &[&[u8]] = if wait < 3 * 60 {
            &[b"[LS;970]"]
        } else if wait < 5 * 60 {
            &[b"[LS;971]"]
        } else if wait < 10 * 60 {
            &[b"[LS;972]"]
        } else if wait < 30 * 60 {
            &[b"[LS;973]", b"[LS;974]"]
        } else if wait < 3600 {
            &[b"[LS;975]"]
        } else if wait < 2 * 3600 {
            &[b"[LS;976]"]
        } else if wait < 3 * 3600 {
            &[b"[LS;977]"]
        } else if wait < 6 * 3600 {
            &[b"[LS;978]", b"[LS;979]"]
        } else if wait < 12 * 3600 {
            &[b"[LS;981]", b"[LS;982]"]
        } else if wait < 18 * 3600 {
            &[b"[LS;983]", b"[LS;984]"]
        } else {
            &[b"[LS;985]", b"[LS;986]"]
        };
        for line in lines {
            self.tell(vid, mover, CHAT_TYPE_TALKING, line, &[]);
        }
    }
    /// Whether the affects hold `kind` with no apply (`FindAffect(kind)`,
    /// `G/char_affect.cpp:129-141`: the default `APPLY_NONE` arm matches any
    /// row of the kind).
    pub(super) fn has_book_affect(affects: &[super::affect::Affect], kind: u32) -> bool {
        affects.iter().any(|affect| affect.kind == kind)
    }
    /// `get_global_time()`: the wall clock in seconds, as the quest bridge
    /// reads it (the uptime gap waits — see `global_time` in `main.rs`).
    pub(super) fn global_time() -> u32 {
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map_or(0, |since| {
                u32::try_from(since.as_secs()).unwrap_or(u32::MAX)
            })
    }

    /// `ComputePoints`' `SKILL_ADD_HP` arm (`G/char.cpp:2956-2966`) after a 141
    /// up: the row's point poly at `k = power / 100` refreshes the passive
    /// max-HP bonus, recomputes the points, and sends the records. (142 reads
    /// at hit time, not from the points.)
    fn refresh_passive_hp(&mut self, vid: Vid) {
        let (job, group) = match self.bodies.get(&vid) {
            Some(body) => (body.card.job, body.card.skill_group),
            None => return,
        };
        let Some(row) = self.pc_skill_tables.get(SKILL_ADD_HP).cloned() else {
            return;
        };
        let level = self.pc_skill_level(vid.raw(), SKILL_ADD_HP);
        let power = self.pc_skill_tables.power(job, group, level, false);
        let bonus = f64_to_i32(
            row.point
                .eval(&BTreeMap::from([("k", f64::from(power) / 100.0)])),
        );
        let Some(points) = self.pc_points_mut(vid.raw()) else {
            return;
        };
        let passive = world::character::PassiveBonuses {
            max_hp: bonus,
            ..world::character::PassiveBonuses::default()
        };
        points.set_passive_bonuses(passive);
        let records = points.compute_points();
        self.send_point_records(vid, &records);
    }

    /// `ComputePoints`' 164-166 arms (`G/char.cpp:2945-3013`, `ENABLE_NEW_PASSIVE_SKILL`)
    /// after a `vnum` up: the row's point poly at `k = power / 100` refreshes that
    /// skill's passive bonus (the other two stay as they were), recomputes the points,
    /// and sends the records. A vnum that is none of the three, or a row the tables
    /// lack, refreshes nothing.
    fn refresh_passive_bonus(&mut self, vid: Vid, vnum: u32) {
        let (job, group) = match self.bodies.get(&vid) {
            Some(body) => (body.card.job, body.card.skill_group),
            None => return,
        };
        let Some(row) = self.pc_skill_tables.get(vnum).cloned() else {
            return;
        };
        let level = self.pc_skill_level(vid.raw(), vnum);
        let power = self.pc_skill_tables.power(job, group, level, false);
        let bonus = f64_to_i32(
            row.point
                .eval(&BTreeMap::from([("k", f64::from(power) / 100.0)])),
        );
        let Some(points) = self.pc_points_mut(vid.raw()) else {
            return;
        };
        let mut passive = points.passive_bonuses();
        match vnum {
            SKILL_MONSTER_BONUS => passive.monster = bonus,
            SKILL_STONE_BONUS => passive.stone = bonus,
            SKILL_BOSS_BONUS => passive.boss = bonus,
            _ => return,
        }
        points.set_passive_bonuses(passive);
        let records = points.compute_points();
        self.send_point_records(vid, &records);
    }

    /// `SkillLevelPacket` (`G/char_skill.cpp:170-181`): byte 76 with all 255 slots
    /// — the stored level, the ladder's master type, and the stored read time.
    pub(super) fn send_skill_levels(&self, vid: Vid) {
        use protocol::gc_nested::{GcSkill, GcSkillLevelNew};
        let state = self.pc_skills.get(&vid.raw());
        let mut skills = crate::loading_phase::skill_levels();
        for (slot, entry) in skills.iter_mut().enumerate() {
            let (level, next_read) =
                state.map_or((0, 0), |state| (state.levels[slot], state.next_read[slot]));
            *entry = GcSkill {
                master_type: master_of(level),
                level,
                next_read: i32::from_ne_bytes(next_read.to_ne_bytes()),
            };
        }
        let frame = GcSkillLevelNew {
            header: GcSkillLevelNew::header(),
            skills,
        };
        let mut out = Vec::new();
        frame.encode_into(&mut out);
        let _sent = self.write_to_client(vid, out);
    }

    /// `k`: `1.0 * GetSkillPower(vnum, level) * bMaxLevel / 100`
    /// (`G/char_skill.cpp:2523`), as `f64`.
    fn pc_skill_k(&self, job: u8, group: u8, vnum: u32, level: u8) -> f64 {
        let power = self.pc_skill_tables.power(job, group, level, false);
        let max = self
            .pc_skill_tables
            .get(vnum)
            .map_or(0, |skill| skill.record.max_level);
        f64::from(power) * f64::from(max) / 100.0
    }

    /// `CSkillProto::IsChargeSkill` (`G/skill.h:244-247`): the TANHWAN pair —
    /// the warrior's 5 and the horse's 138.
    const fn is_charge_skill(vnum: u32) -> bool {
        vnum == SKILL_TANHWAN || vnum == SKILL_HORSE_CHARGE
    }

    /// Whether the player under `vid` holds the TANHWAN dash: the charge
    /// skill's affect with flag 32 (bit 31 of word 0).
    fn has_tanhwan_dash(&self, vid: Vid) -> bool {
        self.affect_flags_of(vid)[0] & (1 << (AFF_TANHWAN_DASH - 1)) != 0
    }

    /// `UseSkill`'s horse-summon arm (`G/char_skill.cpp:2933-2944`): unlearnt, the cast
    /// fails; learnt, the caster hears `[LS;966]` without a horse level and `[LS;967]` with
    /// one, and the cast succeeds with nothing summoned.
    fn horse_summon_skill(&mut self, vid: Vid) -> bool {
        if self.pc_skill_level(vid.raw(), SKILL_HORSE_SUMMON) == 0 {
            return false;
        }
        let level = self
            .pc_points_mut(vid.raw())
            .map_or(0, |points| points.horse().level());
        let line = if level == 0 {
            HORSE_SUMMON_NONE
        } else {
            HORSE_SUMMON_THERE
        };
        if let Some(mover) = self.own_mover(vid) {
            self.tell(vid, mover, CHAT_TYPE_INFO, line, &[]);
        }
        true
    }

    /// `ComputeSkill`'s gates before the row's own (`G/char_skill.cpp:2445-2478`): past
    /// `SKILL_MUYEONG`, a rider off a grade-3 horse computes nothing and the grade-3 rider
    /// only horse rows, which no one else computes; a polymorphed caster computes nothing.
    fn computes_nothing(&self, vid: Vid, vnum: u32, skill_type: u8) -> bool {
        let polymorphed = self
            .points_of(vid.raw())
            .is_some_and(world::character::Points::is_polymorphed);
        if vnum == SKILL_MUYEONG {
            return polymorphed;
        }
        let horse = self.can_use_horse_skill(vid.raw());
        (!horse && self.is_riding(vid.raw()))
            || polymorphed
            || horse != (skill_type == SKILL_TYPE_HORSE)
    }

    /// `CInputMain::UseSkill` + `CHARACTER::UseSkill`'s entry half
    /// (`G/input_main.cpp:2173-2178`, `G/char_skill.cpp:2896-3112`): the
    /// `CanUseSkill`, stun, row and level gates, the revive-invisible removal,
    /// the SP charge, and the cooldown stamp.
    ///
    /// ATTACK rows stop here (their `CG_ATTACK` lands the damage); non-ATTACK
    /// rows return true with nothing further (their buffs wait). A refused
    /// cast sends nothing, as `CInputMain::UseSkill` ignores the answer.
    pub(super) fn use_skill(&mut self, vid: Vid, skill_vnum: u32, target_vid: u32) -> bool {
        let (job, group) = match self.bodies.get(&vid) {
            Some(body) => (body.card.job, body.card.skill_group),
            None => return false,
        };
        let riding = self.is_riding(vid.raw());
        if !gamedata::pc_skill_data::can_use(job, group, riding, skill_vnum) {
            return false;
        }
        // `g_bSkillDisable`, the observer mode, `CanMove`, the polymorph: the middle arm
        // (`G/char_skill.cpp:2914`) refuses, though every caller gates first; only the stun
        // arm of `CanMove` is ported (no private shop).
        if self.is_observing(vid) {
            return false;
        }
        if self.affect_flags_of(vid)[0] & AFF_STUN_WORD != 0 {
            return false;
        }
        let polymorphed = self
            .points_of(vid.raw())
            .is_some_and(world::character::Points::is_polymorphed);
        if polymorphed {
            return false;
        }
        // `UseSkill` (`G/char_skill.cpp:2924-2930`), after the polymorph; the popup chats.
        if self.is_secured(vid) {
            if let Some(mover) = self.own_mover(vid) {
                let _sent = self.write_to_client(vid, self.protected_popup(mover));
            }
            return false;
        }
        // The horse-summon arm (`:2933-2944`): with the skill learnt, the caster hears
        // whether it has a horse, and the cast ends there.
        if skill_vnum == SKILL_HORSE_SUMMON {
            return self.horse_summon_skill(vid);
        }
        // The riding gates (`:2947-2961`): a rider off a grade-3 horse casts nothing, and the
        // grade-3 rider casts only horse rows, which no one else casts.
        let horse_skill = self.can_use_horse_skill(vid.raw());
        if !horse_skill && riding {
            return false;
        }
        let Some(row) = self.pc_skill_tables.get(skill_vnum) else {
            return false;
        };
        if horse_skill != (row.record.skill_type == SKILL_TYPE_HORSE) {
            return false;
        }
        // The level gate (`:2963-2964`), before the charge and the combo arms.
        let level = self.pc_skill_level(vid.raw(), skill_vnum);
        if level == 0 {
            return false;
        }
        // The rod/pick refusal (`:2971-2973`): no mining is ported, so no
        // equipped rod or pick can refuse.
        // `TargetVIDMap.clear()` (`:2977`): a cast past the gates above forgets every
        // victim's hit count, even one the cooldown stamp then refuses.
        if let Some(stamped) = self
            .pc_skills
            .get_mut(&vid.raw())
            .and_then(|state| state.uses.get_mut(&skill_vnum))
        {
            stamped.hits_per_victim.clear();
        }
        // The charge arm (`:2979-2995`): with the DASH held, or a victim that is
        // not the caster, the cast strikes at once. Without the DASH the caster
        // first dashes (the recursive self-cast, which charges and stamps);
        // then the main VID stamps, the skill computes eagerly on the victim,
        // the DASH goes, and the cast ends with no skill-time stamp.
        if Self::is_charge_skill(skill_vnum)
            && (self.has_tanhwan_dash(vid) || (target_vid != 0 && target_vid != vid.raw()))
        {
            if target_vid == 0 {
                return false;
            }
            if !self.has_tanhwan_dash(vid) && !self.use_skill(vid, skill_vnum, vid.raw()) {
                return false;
            }
            self.pc_skill_state(vid.raw())
                .uses
                .entry(skill_vnum)
                .or_default()
                .main_vid = target_vid;
            self.compute_skill(vid, skill_vnum, target_vid);
            let _dashed = self.remove_pc_affect(vid, skill_vnum);
            return true;
        }
        // The combo toggle (`:2996-3006`): the cast ends before the charge and the stamp.
        if skill_vnum == SKILL_COMBO {
            self.toggle_combo(vid, level);
            return true;
        }
        let (toggle, affect_flag) = {
            let skill = self
                .pc_skill_tables
                .get(skill_vnum)
                .expect("the row was read above");
            (
                skill.record.flag & SKILL_FLAG_TOGGLE != 0,
                skill.record.affect_flag,
            )
        };
        // The TOGGLE-off arm (`:3006-3009`): an active toggle is removed and the
        // cast ends here, before the revive removal, the charge and the stamp.
        if toggle && (affect_flag != 0 || skill_vnum == SKILL_MUYEONG) {
            let removed = self.remove_pc_affect(vid, skill_vnum);
            if removed {
                return true;
            }
        }
        self.remove_revive_invisible(vid);
        self.cast_skill(vid, job, group, skill_vnum, target_vid, level)
    }

    /// The combo toggle (`G/char_skill.cpp:2996-3006`): the index flips between 0
    /// and the level, and the client is told. The hack check the motion carries is
    /// anti-cheat and never ported.
    fn toggle_combo(&mut self, vid: Vid, level: u8) {
        let state = self.pc_skill_state(vid.raw());
        state.combo_index = if state.combo_index != 0 { 0 } else { level };
        let index = state.combo_index;
        if let Some(mover) = self.own_mover(vid) {
            self.tell(
                vid,
                mover,
                CHAT_TYPE_COMMAND,
                format!("combo {index}").as_bytes(),
                &[],
            );
        }
    }

    /// `UseSkill`'s charge-and-stamp half (`:3021-3130`): the SP charge (with
    /// 64's pre-charge cooling refusal and the grandmaster cost), the cooldown
    /// stamp, and the dispatch tail (non-ATTACK rows compute here).
    fn cast_skill(
        &mut self,
        vid: Vid,
        job: u8,
        group: u8,
        skill_vnum: u32,
        target_vid: u32,
        level: u8,
    ) -> bool {
        let k = self.pc_skill_k(job, group, skill_vnum, level);
        let skill = self
            .pc_skill_tables
            .get(skill_vnum)
            .expect("the row was read above");
        let cool_secs = f64_to_i32(skill.cooldown.eval(&BTreeMap::from([("k", k)])));
        let hit_count = if skill.record.max_hit == 0 {
            -1
        } else {
            skill.record.max_hit
        };
        let hp_cost = skill.record.flag & SKILL_FLAG_USE_HP_AS_COST != 0;
        let sp_cost = skill.sp_cost.clone();
        let grand_add = skill.grand_add_sp.clone();
        let is_attack = skill.record.flag & SKILL_FLAG_ATTACK != 0;
        // No owner PC row sets `USE_HP_AS_COST`, so the HP arm is refused
        // rather than charged (its rows never reach here — but the flag test
        // keeps the shape for them).
        if hp_cost {
            return false;
        }
        let casting = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points())
            .map_or(0, |points| points.get_point(point::POINT_CASTING_SPEED));
        // `SKILL_TERROR`'s cooling check (`:3032-3037`, outside the disable
        // flag's `if`): even `/cooltime`d, 64 alone refuses before the charge;
        // every other row's cooling refusal comes from the stamp after it.
        if skill_vnum == SKILL_TERROR {
            let cooling = self
                .pc_skills
                .get(&vid.raw())
                .and_then(|state| state.uses.get(&skill_vnum))
                .is_some_and(|stamped| stamped.cooling(self.last_pulse));
            if cooling {
                return false;
            }
        }
        // The grandmaster cost (`:3049-3053`, `:3068-3071`): GRAND+ with the
        // packet's grand bit costs the grand-add poly instead.
        let grand_cost = master_of(level) >= SKILL_GRAND_MASTER
            && self.pc_skill_used_grand(vid.raw(), skill_vnum);
        let records = {
            let Some(points) = self.pc_points_mut(vid.raw()) else {
                return false;
            };
            let vars = BTreeMap::from([
                ("k", k),
                ("maxhp", f64::from(points.max_hp())),
                ("maxv", f64::from(points.max_sp())),
                ("v", f64::from(points.sp())),
            ]);
            let needed = if grand_cost {
                f64_to_i32(grand_add.eval(&vars))
            } else {
                f64_to_i32(sp_cost.eval(&vars))
            };
            if points.sp() < needed {
                return false;
            }
            match points.point_change(point::POINT_SP, -needed, false, false) {
                Ok(records) => records.clone(),
                Err(_) => return false,
            }
        };
        self.send_point_records(vid, &records);
        // The stamp (`:3097-3117`, inside the disable flag's `if`): `/cooltime`d
        // casts skip the stamp row and the last-skill stamp both, so no `UseSkill`
        // both writes, and a cooling row casts again at once.
        if !self
            .pc_skills
            .get(&vid.raw())
            .is_some_and(|state| state.no_cooltime)
        {
            let cool_millis = calculate_duration(casting, cool_secs.saturating_mul(1000));
            let cool = (cool_millis > 0).then(|| ms_to_pulses(cool_millis));
            let now = self.last_pulse;
            let stamped = self
                .pc_skill_state(vid.raw())
                .uses
                .entry(skill_vnum)
                .or_default()
                .stamp(now, target_vid, cool, hit_count, true);
            if !stamped {
                return false;
            }
            self.pc_skill_state(vid.raw()).last_skill = Some(now);
        }
        // The dispatch tail (`:3119-3130`): SELFONLY computes on the caster, PARTY
        // fans to the near members (`ComputeSkillParty`, `:2430-2440`), else a
        // non-ATTACK row computes on the target; ATTACK rows wait for their
        // `CG_ATTACK` — except BYEURAK 107, MUYEONG 78 and the charge rows,
        // which compute eagerly (107/78 are refused at load, so their eager
        // arms are unreachable; 5's first cast dashes below).
        let flag = self
            .pc_skill_tables
            .get(skill_vnum)
            .map_or(0, |skill| skill.record.flag);
        if flag & SKILL_FLAG_SELFONLY != 0 {
            if is_attack {
                self.compute_skill(vid, skill_vnum, vid.raw());
            } else {
                self.compute_skill_affect(vid, skill_vnum, vid.raw(), k, level);
            }
        } else if flag & SKILL_FLAG_PARTY != 0 {
            self.compute_skill_party(vid, skill_vnum, k, level);
        } else if !is_attack {
            self.compute_skill_affect(vid, skill_vnum, target_vid, k, level);
        } else if Self::is_charge_skill(skill_vnum) {
            // The charge's eager self-compute (`:3130` with `:2625-2628`): a
            // second cast never reaches here (the `use_skill` arm intercepts
            // it), so the victim is the caster and the damage arm is skipped —
            // the first cast only dashes (`:2832-2856`).
            self.compute_charge_self(vid, skill_vnum, k, level);
        }
        true
    }
    /// `ACMD(do_cooltime)` (`G/cmd_gm.cpp:2735-2738`): `DisableCooltime`
    /// (`G/char_skill.cpp:3317-3320`) sets the flag, which never clears.
    pub(super) fn disable_cooltime(&mut self, vid: Vid) {
        self.pc_skill_state(vid.raw()).no_cooltime = true;
    }
    /// `CHARACTER::RemoveAffect(dwType)` (`G/char_affect.cpp:864-884`): every affect
    /// of `kind` is uncomputed and its remove packet sent; true when any was.
    /// (The chat-block arm is chat's, not skills'.)
    pub(super) fn remove_pc_affect(&mut self, vid: Vid, kind: u32) -> bool {
        let removed = match self.affect_events.get_mut(&vid) {
            Some(event) => super::affect::take_affects_of_kind(&mut event.affects, kind),
            None => Vec::new(),
        };
        if removed.is_empty() {
            return false;
        }
        for affect in &removed {
            let _stripped = self.compute_affect(vid, affect, false);
            let frame = super::affect::affect_remove_frame(affect);
            let _retired = self.write_to_client(vid, frame);
        }
        let flags_after = self.affect_flags_of(vid);
        self.send_affect_update(vid, flags_after);
        true
    }
    /// `CHARACTER::RemoveBadAffect` (`G/char_affect.cpp:951-960`): the poison
    /// (the affect, then its event — `RemovePoison`, `G/char_resist.cpp:229-233`),
    /// the fire, the stun, the slow, and 80 go — in that order. No player fire
    /// event is ported, so the fire's cancel is vacuous.
    pub(super) fn remove_bad_affect(&mut self, vid: Vid) {
        use crate::loading_phase::{AFFECT_POISON, AFFECT_SLOW, AFFECT_STUN};
        let _poison = self.remove_pc_affect(vid, AFFECT_POISON);
        self.remove_pc_poison(vid);
        let _fire = self.remove_pc_affect(vid, AFFECT_FIRE);
        let _stun = self.remove_pc_affect(vid, AFFECT_STUN);
        let _slow = self.remove_pc_affect(vid, AFFECT_SLOW);
        let _tusok = self.remove_pc_affect(vid, SKILL_TUSOK);
    }
    /// `case USE_INVISIBILITY`'s land (`G/char_item.cpp:5574`): the 300 s
    /// `AFFECT_INVISIBILITY`, `over` as legacy passes `true`.
    pub(super) fn cloak_invisible(&mut self, vid: Vid) {
        use crate::loading_phase::{AFFECT_INVISIBILITY, AFF_INVISIBILITY};
        self.add_pc_affect(
            vid,
            super::affect::Affect::buff(AFFECT_INVISIBILITY, 0, 0, AFF_INVISIBILITY, 300, 0),
            true,
        );
    }
    /// `case fishing::FISH_MIND_PILL_VNUM` (`G/char_item.cpp:4401-4404`): 20 minutes of
    /// `AFFECT_FISH_MIND_PILL` (`208`) on `POINT_NONE` with `AFF_FISH_MIND` (`14`), `over` as
    /// legacy passes `true`.
    pub(super) fn land_fish_mind_pill(&mut self, vid: Vid) {
        use crate::loading_phase::{AFFECT_FISH_MIND_PILL, AFF_FISH_MIND};
        self.add_pc_affect(
            vid,
            super::affect::Affect::buff(AFFECT_FISH_MIND_PILL, 0, 0, AFF_FISH_MIND, 20 * 60, 0),
            true,
        );
    }
    /// The mirror's cooldown (`G/char_item.cpp:5555-5572`): a 70026 use within ten
    /// minutes of the last one is refused with the wait line, the item kept; else
    /// the flag stamps now and the use goes on. Any other vnum passes, and a
    /// character whose quest row never ran passes, as legacy's `NULL` PC does.
    pub(super) fn mirror_use_allowed(
        &mut self,
        vid: Vid,
        at: protocol::item_pos::ItemPos,
        mover: crate::item_move::Mover,
    ) -> bool {
        let Ok(character) = self.characters.find_by_vid(vid) else {
            return true;
        };
        let Some(item) = character.items().item_at(at) else {
            return true;
        };
        if item.vnum != MIRROR_OF_DISAPPER {
            return true;
        }
        let pid = character.player_id();
        let Some(quests) = self.quests.as_mut() else {
            return true;
        };
        let last = quests
            .manager()
            .quest_flag(pid, MIRROR_LAST_USE_FLAG)
            .unwrap_or(0);
        let now = i32::try_from(Self::global_time()).unwrap_or(i32::MAX);
        if now.wrapping_sub(last) < MIRROR_COOLDOWN_SECS {
            use protocol::gc_chat::CHAT_TYPE_INFO;
            self.tell(vid, mover, CHAT_TYPE_INFO, MIRROR_WAIT_LINE, &[]);
            return false;
        }
        quests
            .manager_mut()
            .set_quest_flag(pid, MIRROR_LAST_USE_FLAG, now);
        true
    }

    /// Whether the character under `vid` holds an affect of `kind` (`FindAffect`,
    /// `G/char_affect.cpp:129-142`).
    pub(super) fn holds_affect(&self, vid: Vid, kind: u32) -> bool {
        self.affect_events
            .get(&vid)
            .is_some_and(|event| event.affects.iter().any(|affect| affect.kind == kind))
    }

    /// `case USE_ABILITY_UP`'s speed refusals (`G/char_item.cpp:5783-5819`): a moving
    /// potion refused when the renewal or the potion affect is already held, an
    /// attack-speed one the same, each with legacy's line, the item kept. Any other
    /// apply passes; the step consumes even what lands nothing.
    pub(super) fn ability_use_allowed(
        &mut self,
        vid: Vid,
        at: protocol::item_pos::ItemPos,
        mover: crate::item_move::Mover,
    ) -> bool {
        use protocol::gc_chat::CHAT_TYPE_INFO;

        use crate::loading_phase::{
            AFFECT_ATTACK_SPEED, AFFECT_ATT_SPEED, AFFECT_MOVE_SPEED, AFFECT_MOV_SPEED,
        };
        let apply = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.items().item_at(at))
            .and_then(|item| self.protos.get(item.vnum))
            .filter(|proto| {
                proto.item_type == gamedata::item_kind::ITEM_USE
                    && proto.sub_type == gamedata::item_kind::USE_ABILITY_UP
                    && !(50_801..=50_820).contains(&proto.vnum)
            })
            .map_or(-1, |proto| proto.values[0]);
        // `APPLY_MOV_SPEED` (8, `C/length.h:505`) and `APPLY_ATT_SPEED` (7, `:504`).
        let (renewal, held, refusal) = if apply == 8 {
            (AFFECT_MOVE_SPEED, AFFECT_MOV_SPEED, ABILITY_MOV_REFUSAL)
        } else if apply == 7 {
            (AFFECT_ATTACK_SPEED, AFFECT_ATT_SPEED, ABILITY_ATT_REFUSAL)
        } else {
            return true;
        };
        if self.holds_affect(vid, renewal) {
            self.tell(vid, mover, CHAT_TYPE_INFO, ABILITY_RENEWAL_REFUSAL, &[]);
            return false;
        }
        if self.holds_affect(vid, held) {
            self.tell(vid, mover, CHAT_TYPE_INFO, refusal, &[]);
            return false;
        }
        true
    }

    /// `case USE_ABILITY_UP`'s land (`G/char_item.cpp:5782-5851`): the apply's affect
    /// with value(2)'s value for value(1) seconds, `over`, as legacy passes `true`.
    /// An apply the switch does not name lands nothing; the step consumed anyway.
    pub(super) fn land_ability_up(&mut self, vid: Vid, vnum: u32) {
        use common::point_slot as point;

        use crate::loading_phase::{
            AFFECT_ATT_GRADE, AFFECT_ATT_SPEED, AFFECT_CAST_SPEED, AFFECT_CON, AFFECT_DEF_GRADE,
            AFFECT_DEX, AFFECT_INT, AFFECT_MOV_SPEED, AFFECT_STR, AFF_ATT_SPEED_POTION,
            AFF_MOV_SPEED_POTION,
        };
        let Some(proto) = self.protos.get(vnum) else {
            return;
        };
        // `APPLY_*` (`C/length.h:500-555`): move 8, attack speed 7, STR 5, DEX 6,
        // CON 3, INT 4, cast speed 9, attack grade 53, defence grade 54.
        let (kind, on, flag) = match proto.values[0] {
            8 => (
                AFFECT_MOV_SPEED,
                point::POINT_MOV_SPEED,
                AFF_MOV_SPEED_POTION,
            ),
            7 => (
                AFFECT_ATT_SPEED,
                point::POINT_ATT_SPEED,
                AFF_ATT_SPEED_POTION,
            ),
            5 => (AFFECT_STR, point::POINT_ST, 0),
            6 => (AFFECT_DEX, point::POINT_DX, 0),
            3 => (AFFECT_CON, point::POINT_HT, 0),
            4 => (AFFECT_INT, point::POINT_IQ, 0),
            9 => (AFFECT_CAST_SPEED, point::POINT_CASTING_SPEED, 0),
            53 => (AFFECT_ATT_GRADE, point::POINT_ATT_GRADE_BONUS, 0),
            54 => (AFFECT_DEF_GRADE, point::POINT_DEF_GRADE_BONUS, 0),
            _ => return,
        };
        self.add_pc_affect(
            vid,
            super::affect::Affect::buff(kind, on, proto.values[2], flag, proto.values[1], 0),
            true,
        );
    }

    /// The 50801-50820 proto at `at`, or `None` for anything else: the
    /// "additional effect" branch (`G/char_item.cpp:3371-3521`) reads the values.
    fn euro_free_proto(
        &self,
        vid: Vid,
        at: protocol::item_pos::ItemPos,
    ) -> Option<(u32, [i32; 6])> {
        let (vnum, sub_type, values) = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.items().item_at(at))
            .and_then(|item| self.protos.get(item.vnum))
            .map(|proto| (proto.vnum, proto.sub_type, proto.values))?;
        if !(50_801..=50_820).contains(&vnum) {
            return None;
        }
        (sub_type == gamedata::item_kind::USE_ABILITY_UP
            || sub_type == gamedata::item_kind::USE_AFFECT)
            .then_some((vnum, values))
    }

    /// Whether the character under `vid` holds 516 on `point` (`FindAffect(kind,
    /// point)`, `G/char_affect.cpp:129-142`): the 508xx refusal reads kind and
    /// point, not kind alone.
    fn holds_euro_free(&self, vid: Vid, point: usize) -> bool {
        let on = u8::try_from(point).unwrap_or(u8::MAX);
        self.affect_events.get(&vid).is_some_and(|event| {
            event.affects.iter().any(|affect| {
                affect.kind == crate::loading_phase::AFFECT_EXP_BONUS_EURO_FREE
                    && affect.apply_on == on
            })
        })
    }

    /// The 50801-50820 refusal (`G/char_item.cpp:3388-3392`, `:3429-3432`): a use
    /// whose (516, point) row is already held is refused with `[LS;99]`, the item
    /// kept. The point is `aApplyInfo` of value(0) for `USE_ABILITY_UP`, value(1)
    /// for `USE_AFFECT`; anything else passes.
    pub(super) fn euro_free_use_allowed(
        &mut self,
        vid: Vid,
        at: protocol::item_pos::ItemPos,
        mover: crate::item_move::Mover,
    ) -> bool {
        use protocol::gc_chat::CHAT_TYPE_INFO;
        let Some((vnum, values)) = self.euro_free_proto(vid, at) else {
            return true;
        };
        let apply = if self
            .protos
            .get(vnum)
            .is_some_and(|proto| proto.sub_type == gamedata::item_kind::USE_AFFECT)
        {
            values[1]
        } else {
            values[0]
        };
        let point = u8::try_from(apply)
            .ok()
            .and_then(world::character::point_type);
        if point.is_some_and(|point| self.holds_euro_free(vid, point)) {
            self.tell(vid, mover, CHAT_TYPE_INFO, ABILITY_RENEWAL_REFUSAL, &[]);
            return false;
        }
        true
    }

    /// The 50801-50820 land (`G/char_item.cpp:3394-3411`, `:3434-3438`): 516 on
    /// `aApplyInfo` of value(0) (`USE_ABILITY_UP`, `over`, keyed) or value(1)
    /// (`USE_AFFECT`, appended, keyed), with value(2)'s value for value(1)/value(3)
    /// seconds. The ability arm names ten applies, `APPLY_RESIST_MAGIC` among
    /// them; anything else lands nothing, consumed anyway.
    pub(super) fn land_euro_free(&mut self, vid: Vid, vnum: u32) {
        use crate::loading_phase::{
            AFFECT_EXP_BONUS_EURO_FREE, AFF_ATT_SPEED_POTION, AFF_MOV_SPEED_POTION,
        };
        let Some(proto) = self.protos.get(vnum) else {
            return;
        };
        if !(50_801..=50_820).contains(&vnum) {
            return;
        }
        let ability = proto.sub_type == gamedata::item_kind::USE_ABILITY_UP;
        if !ability && proto.sub_type != gamedata::item_kind::USE_AFFECT {
            return;
        }
        let apply = if ability {
            proto.values[0]
        } else {
            proto.values[1]
        };
        let point = u8::try_from(apply)
            .ok()
            .and_then(world::character::point_type);
        let Some(on) = point else { return };
        // The ability arm's ten (`:3396-3410`): move 8 and attack speed 7 carry
        // their flags; the rest land bare. The affect arm lands whatever the
        // table names.
        let flag = if ability {
            match apply {
                8 => AFF_MOV_SPEED_POTION,
                7 => AFF_ATT_SPEED_POTION,
                5 | 6 | 3 | 4 | 9 | 37 | 53 | 54 => 0,
                _ => return,
            }
        } else {
            0
        };
        let duration = if ability {
            proto.values[1]
        } else {
            proto.values[3]
        };
        self.add_pc_affect_keyed(
            vid,
            super::affect::Affect::buff(
                AFFECT_EXP_BONUS_EURO_FREE,
                on,
                proto.values[2],
                flag,
                duration,
                0,
            ),
            ability,
            true,
        );
    }

    /// The main-switch `USE_AFFECT` values at `at`, or `None` for anything else
    /// (`G/char_item.cpp:6833-6864`): outside the 508xx range, and never 507,
    /// whose premium-shop arm waits on the account store.
    fn timed_affect_values(&self, vid: Vid, at: protocol::item_pos::ItemPos) -> Option<[i32; 6]> {
        self.characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.items().item_at(at))
            .and_then(|item| self.protos.get(item.vnum))
            .filter(|proto| {
                proto.item_type == gamedata::item_kind::ITEM_USE
                    && proto.sub_type == gamedata::item_kind::USE_AFFECT
                    && !(50_801..=50_820).contains(&proto.vnum)
                    && proto.values[0] != 507
            })
            .map(|proto| proto.values)
    }

    /// Whether the character under `vid` holds `kind` on `point`, with point 0
    /// matching any point (`FindAffect(kind, point)`, `G/char_affect.cpp:129-142`).
    fn holds_affect_on(&self, vid: Vid, kind: u32, point: u8) -> bool {
        self.affect_events.get(&vid).is_some_and(|event| {
            event
                .affects
                .iter()
                .any(|affect| affect.kind == kind && (point == 0 || affect.apply_on == point))
        })
    }

    /// The Nog pocket's held refusal (`G/char_item.cpp:3798-3802`): a held 302 row
    /// refuses with `[LS;99]`, the pocket kept. Anything else passes.
    pub(super) fn nog_use_allowed(
        &mut self,
        vid: Vid,
        at: protocol::item_pos::ItemPos,
        mover: crate::item_move::Mover,
    ) -> bool {
        use protocol::gc_chat::CHAT_TYPE_INFO;

        let held_pocket = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.items().item_at(at))
            .is_some_and(|item| item.vnum == NOG_POCKET_VNUM);
        if !held_pocket {
            return true;
        }
        if self.holds_affect(vid, crate::loading_phase::AFFECT_NOG_ABILITY) {
            self.tell(vid, mover, CHAT_TYPE_INFO, b"[LS;99]", &[]);
            return false;
        }
        true
    }

    /// The Nog pocket's three rows (`G/char_item.cpp:3803-3809`): 302 on move speed
    /// with the potion flag, on the mall attack bonus and on the mall experience
    /// bonus — value(1..=3), each for value(0) s, all landed `over`.
    pub(super) fn land_nog_ability(&mut self, vid: Vid, vnum: u32) {
        use crate::loading_phase::AFF_MOV_SPEED_POTION;

        if vnum != NOG_POCKET_VNUM {
            return;
        }
        let Some(proto) = self.protos.get(vnum) else {
            return;
        };
        if proto.item_type != gamedata::item_kind::ITEM_USE {
            return;
        }
        let time = proto.values[0];
        for (on, value, flag) in [
            (
                point::POINT_MOV_SPEED,
                proto.values[1],
                AFF_MOV_SPEED_POTION,
            ),
            (point::POINT_MALL_ATTBONUS, proto.values[2], 0),
            (point::POINT_MALL_EXPBONUS, proto.values[3], 0),
        ] {
            self.add_pc_affect(
                vid,
                super::affect::Affect::buff(
                    crate::loading_phase::AFFECT_NOG_ABILITY,
                    on,
                    value,
                    flag,
                    time,
                    0,
                ),
                false,
            );
        }
    }

    /// `case USE_AFFECT`'s refusals (`G/char_item.cpp:6844-6857`): a held dragon-god
    /// row on the point refuses hard with `[LS;99]`, and a held row of the kind
    /// itself refuses soft with the same line — both tell, both keep the item. The
    /// renewal loop runs because `ENABLE_AFFECT_RENEWAL` is on. Anything else passes.
    pub(super) fn timed_use_allowed(
        &mut self,
        vid: Vid,
        at: protocol::item_pos::ItemPos,
        mover: crate::item_move::Mover,
    ) -> bool {
        use protocol::gc_chat::CHAT_TYPE_INFO;

        use crate::loading_phase::{
            AFFECT_DRAGON_GOD_1, AFFECT_DRAGON_GOD_2, AFFECT_DRAGON_GOD_3, AFFECT_DRAGON_GOD_4,
        };
        let Some(values) = self.timed_affect_values(vid, at) else {
            return true;
        };
        let point = u8::try_from(values[1])
            .ok()
            .and_then(world::character::point_type)
            .and_then(|point| u8::try_from(point).ok())
            .unwrap_or(0);
        for dragon in [
            AFFECT_DRAGON_GOD_1,
            AFFECT_DRAGON_GOD_2,
            AFFECT_DRAGON_GOD_3,
            AFFECT_DRAGON_GOD_4,
        ] {
            if self.holds_affect_on(vid, dragon, point) {
                self.tell(vid, mover, CHAT_TYPE_INFO, ABILITY_RENEWAL_REFUSAL, &[]);
                return false;
            }
        }
        let kind = u32::try_from(values[0]).unwrap_or(u32::MAX);
        if self.holds_affect_on(vid, kind, point) {
            self.tell(vid, mover, CHAT_TYPE_INFO, ABILITY_RENEWAL_REFUSAL, &[]);
            return false;
        }
        true
    }

    /// `case USE_AFFECT`'s land (`G/char_item.cpp:6858-6862`): value(0) on
    /// `aApplyInfo` of value(1) with value(2)'s value for value(3) seconds,
    /// appended — legacy passes `over` false.
    pub(super) fn land_timed_affect(&mut self, vid: Vid, vnum: u32) {
        let Some(proto) = self.protos.get(vnum) else {
            return;
        };
        if proto.item_type != gamedata::item_kind::ITEM_USE
            || proto.sub_type != gamedata::item_kind::USE_AFFECT
            || (50_801..=50_820).contains(&vnum)
            || proto.values[0] == 507
        {
            return;
        }
        let point = u8::try_from(proto.values[1])
            .ok()
            .and_then(world::character::point_type);
        let Some(on) = point else { return };
        let kind = u32::try_from(proto.values[0]).unwrap_or(u32::MAX);
        self.add_pc_affect(
            vid,
            super::affect::Affect::buff(kind, on, proto.values[2], 0, proto.values[3], 0),
            false,
        );
    }

    /// The 507 values at `at`, or `None` for anything else
    /// (`G/char_item.cpp:6835-6843`): `USE_AFFECT` with value(0) 507, outside the
    /// 508xx range like the timed arm's.
    fn shop_premium_values(&self, vid: Vid, at: protocol::item_pos::ItemPos) -> Option<[i32; 6]> {
        self.characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.items().item_at(at))
            .and_then(|item| self.protos.get(item.vnum))
            .filter(|proto| {
                proto.item_type == gamedata::item_kind::ITEM_USE
                    && proto.sub_type == gamedata::item_kind::USE_AFFECT
                    && !(50_801..=50_820).contains(&proto.vnum)
                    && proto.values[0]
                        == i32::try_from(crate::loading_phase::AFFECT_PREMIUM_PRIVATE_SHOP)
                            .unwrap_or(i32::MAX)
            })
            .map(|proto| proto.values)
    }

    /// The held 507 row's seconds, or 0 with no row (`FindAffect(507)`).
    fn shop_premium_held(&self, vid: Vid) -> i32 {
        self.affect_events
            .get(&vid)
            .and_then(|event| {
                event
                    .affects
                    .iter()
                    .find(|affect| affect.kind == crate::loading_phase::AFFECT_PREMIUM_PRIVATE_SHOP)
                    .map(|affect| affect.remaining)
            })
            .unwrap_or(0)
    }

    /// The 507 arm's near-max refusal (`G/char.cpp:12704-12710`): within 60 s of
    /// the max the setter tells its line and the item is kept. Anything else passes.
    pub(super) fn shop_premium_use_allowed(
        &mut self,
        vid: Vid,
        at: protocol::item_pos::ItemPos,
        mover: crate::item_move::Mover,
    ) -> bool {
        use protocol::gc_chat::CHAT_TYPE_INFO;

        if self.shop_premium_values(vid, at).is_none() {
            return true;
        }
        let none = u8::try_from(point::POINT_NONE).unwrap_or(u8::MAX);
        if self.holds_affect_on(vid, crate::loading_phase::AFFECT_PREMIUM_PRIVATE_SHOP, none)
            && SHOP_PREMIUM_MAX_SECS - self.shop_premium_held(vid) < SHOP_PREMIUM_REFUSE_WITHIN_SECS
        {
            self.tell(vid, mover, CHAT_TYPE_INFO, SHOP_PREMIUM_RECENT_LINE, &[]);
            return false;
        }
        true
    }

    /// The gold bar's two refusals (`LINGOURI_SURSA`, `G/char_item.cpp:3352-3360`):
    /// with the safebox, a trade, the own shop or the cube open the Romanian
    /// window line tells, and when the bar would take the gold to the cap or past it
    /// (`GOLD_MAX_MAX - amount <= GetGold()`) the Romanian cap line tells; both keep
    /// the bar. Anything else passes.
    pub(super) fn gold_bar_use_allowed(
        &mut self,
        vid: Vid,
        at: protocol::item_pos::ItemPos,
        mover: crate::item_move::Mover,
    ) -> bool {
        use protocol::gc_chat::CHAT_TYPE_INFO;

        let Some(vnum) = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.items().item_at(at))
            .map(|item| item.vnum)
        else {
            return true;
        };
        let Some(pays) = gold_bar_gold(vnum) else {
            return true;
        };
        if self.safebox_open(vid)
            || self.trading.contains_key(&vid)
            || self.has_my_shop(vid)
            || self.cubes.contains_key(&vid)
        {
            self.tell(vid, mover, CHAT_TYPE_INFO, GOLD_BAR_WINDOWS_LINE, &[]);
            return false;
        }
        let held = self
            .characters
            .find_by_vid(vid)
            .map_or(0, world::character::Character::gold);
        if held >= world::character::GOLD_MAX_MAX.saturating_sub(u64::from(pays)) {
            self.tell(vid, mover, CHAT_TYPE_INFO, GOLD_BAR_CAP_LINE, &[]);
            return false;
        }
        true
    }

    /// The gold bar's pay (`LINGOURI_SURSA`, `G/char_item.cpp:3362-3365`): the bar's
    /// gold adds to the held gold through `ChangeGold`, whose record rides the moved
    /// step with the `gold` delta for the store.
    pub(super) fn land_gold_bar(
        &mut self,
        vid: Vid,
        vnum: u32,
        moved: &mut crate::item_move::MovedItems,
    ) {
        let Some(pays) = gold_bar_gold(vnum) else {
            return;
        };
        let Ok(character) = self.characters.find_by_vid_mut(vid) else {
            return;
        };
        let held = character.gold();
        let left = held.saturating_add(u64::from(pays));
        character.set_gold(left);
        let change = crate::item_move::gold_delta(held, left);
        moved.gold = Some(change);
        // `ChangeGold`'s record (`G/char.cpp:3832-3849`): the gain, and the gold
        // held now.
        let mut frame = Vec::new();
        protocol::gc_actors::GcCharacterGoldChange::new(vid.raw(), i64::from(pays), left)
            .encode_into(&mut frame);
        moved.records.insert(0, frame);
    }

    /// `SetPremiumPrivateShopBonus` (`G/char.cpp:12695-12742`): the duration adds
    /// to the held row's, clamped to the week; the 507 row lands `over` on
    /// `POINT_NONE`; the held expiry becomes `duration + now`; the moved step
    /// carries the account id and expiry for the store; and the lines tell.
    pub(super) fn land_shop_premium(
        &mut self,
        vid: Vid,
        vnum: u32,
        account: &crate::game_loop_messages::QuestAccount,
        moved: &mut crate::item_move::MovedItems,
    ) {
        use protocol::gc_chat::CHAT_TYPE_INFO;

        let Some(proto) = self.protos.get(vnum) else {
            return;
        };
        if proto.item_type != gamedata::item_kind::ITEM_USE
            || proto.sub_type != gamedata::item_kind::USE_AFFECT
            || (50_801..=50_820).contains(&vnum)
            || proto.values[0]
                != i32::try_from(crate::loading_phase::AFFECT_PREMIUM_PRIVATE_SHOP)
                    .unwrap_or(i32::MAX)
        {
            return;
        }
        let duration = proto.values[3]
            .saturating_add(self.shop_premium_held(vid))
            .min(SHOP_PREMIUM_MAX_SECS);
        self.add_pc_affect(
            vid,
            super::affect::Affect::buff(
                crate::loading_phase::AFFECT_PREMIUM_PRIVATE_SHOP,
                point::POINT_NONE,
                0,
                0,
                duration,
                0,
            ),
            true,
        );
        let expire = i64::from(duration).saturating_add(Self::private_now());
        let _expiry = self.shop_premium_expiry.insert(vid, expire);
        if account.id != 0 {
            moved.shop_premium = Some((account.id, expire));
        }
        if let Some(mover) = self.own_mover(vid) {
            self.tell(vid, mover, CHAT_TYPE_INFO, SHOP_PREMIUM_INCREASED_LINE, &[]);
            if duration == SHOP_PREMIUM_MAX_SECS {
                self.tell(vid, mover, CHAT_TYPE_INFO, SHOP_PREMIUM_MAX_LINE, &[]);
            }
        }
        if let Ok(character) = self.characters.find_by_vid(vid) {
            tracing::info!(
                pid = character.player_id(),
                duration,
                "PRIVATE SHOP PREMIUM TIME"
            );
        }
    }

    /// `CHARACTER::OnMove(true)` (`G/char.cpp:6148-6179`): the last move and
    /// attack times stamp, revive-invisible, if held, goes, the Eunhyung flag arm
    /// fires, and a running dig is cancelled.
    fn on_move_attack(&mut self, vid: Vid) {
        let now = self.clock.now();
        if let Some(body) = self.bodies.get_mut(&vid) {
            body.last_move = now;
            body.last_attack = Some(now);
        }
        self.remove_revive_invisible(vid);
        self.eunhyung_on_attack(vid);
        self.cancel_mining(vid);
    }

    /// `GetAffectedEunhyung()/100.0` (`G/char_skill.cpp:1454`): the functor's `ek`.
    fn ek_of(&self, vid: Vid) -> f64 {
        f64::from(
            self.pc_skills
                .get(&vid.raw())
                .map_or(0, |state| state.affected_eunhyung),
        ) / 100.0
    }

    /// `OnMove(true)`'s Eunhyung arm (`G/char.cpp:6159-6167`): with flag 19 held, 34 goes
    /// and the affected level stamps, else the level clears.
    pub(super) fn eunhyung_on_attack(&mut self, vid: Vid) {
        // Flag 19 is bit 18 of word 0.
        if self.affect_flags_of(vid)[0] & (1 << 18) != 0 {
            let _cloaked = self.remove_pc_affect(vid, SKILL_EUNHYUNG);
            let (job, group) = match self.bodies.get(&vid) {
                Some(body) => (body.card.job, body.card.skill_group),
                None => return,
            };
            let level = self.pc_skill_level(vid.raw(), SKILL_EUNHYUNG);
            let power = self.pc_skill_tables.power(job, group, level, false);
            self.pc_skill_state(vid.raw()).affected_eunhyung = u32::try_from(power).unwrap_or(0);
        } else {
            self.pc_skill_state(vid.raw()).affected_eunhyung = 0;
        }
    }

    /// `CHARACTER::IsGoodAffect` (`G/char_affect.cpp:919-947`): the potion kinds
    /// (200 201 204 205 206 207 224) and the buff vnums (3 4 19 34 49 63 64 65 79
    /// 94 95 110 111 96).
    fn is_good_affect(vnum: u32) -> bool {
        matches!(
            vnum,
            200 | 201
                | 204
                | 205
                | 206
                | 207
                | 224
                | 3
                | 4
                | 19
                | 34
                | 49
                | 63
                | 64
                | 65
                | 79
                | 94
                | 95
                | 96
                | 110
                | 111
        )
    }

    /// The stamp's grand bit for `vnum` (false while unstamped).
    fn pc_skill_used_grand(&self, vid: u32, vnum: u32) -> bool {
        self.pc_skills
            .get(&vid)
            .and_then(|state| state.uses.get(&vnum))
            .is_some_and(|stamped| stamped.grand)
    }

    /// `CInputMain::Attack` with `bType > 0` on a non-player (`G/input_main.cpp:1928-2007`)
    /// and its `CHARACTER::Attack(bType)` (`G/char_battle.cpp:284-326`): `CanUseSkill`, the
    /// shoot-list refusal, `CheckSkillHitCount`, the skill-term gate, and the
    /// `ComputeSkill` damage arm on the 230d melee rows (`FuncSplashDamage` on the one
    /// victim, `DAMAGE_TYPE_MELEE`). A refused attack sends nothing, as
    /// `CInputMain::Attack` ignores `Attack`'s answer, and steals no gold.
    pub(super) fn skill_attack(&mut self, vid: Vid, skill_vnum: u8, target_vid: u32) -> bool {
        let (job, group) = match self.bodies.get(&vid) {
            Some(body) => (body.card.job, body.card.skill_group),
            None => return false,
        };
        let skill_vnum = u32::from(skill_vnum);
        let riding = self.is_riding(vid.raw());
        if !gamedata::pc_skill_data::can_use(job, group, riding, skill_vnum) {
            return false;
        }
        if SHOOT_LIST.contains(&skill_vnum) {
            return false;
        }
        let row = match self.pc_skill_tables.get(skill_vnum) {
            Some(row)
                if row.is_castable_melee()
                    || row.is_castable_splash_melee()
                    || row.is_castable_magic() =>
            {
                row.clone()
            }
            _ => return false,
        };
        let Some(place) = self.place_of(vid.raw()) else {
            return false;
        };
        let Some(spot) = self.spot_of(vid.raw()) else {
            return false;
        };
        if self.characters.find_by_vid(Vid::new(target_vid)).is_ok() {
            return self.skill_attack_player(vid, &row, Vid::new(target_vid));
        }
        let npc_alive = self
            .npc_on(target_vid, place)
            .is_some_and(|npc| is_struck(npc) && !npc.dead);
        if !npc_alive {
            return false;
        }
        let npc_snapshot = self
            .npc_by_vid(target_vid)
            .expect("the victim stood above")
            .clone();
        if !self.check_skill_hit_count(vid, skill_vnum, target_vid) {
            return false;
        }
        // `battle_is_attackable` (`G/battle.cpp:165`): beyond it the attack is `BATTLE_NONE`
        // and sends nothing. There is no melee reach here: `ComputeSkill`'s target-range
        // arm (`+ 50`) below is the only distance gate.
        if !self.is_attackable(vid, (place.1, spot.x, spot.y), &npc_snapshot) {
            return false;
        }
        // `Attack(bType)`'s skill-term gate (`G/char_battle.cpp:297-304`): past 1500 ms
        // after `m_dwLastSkillTime` the cast is refused. `use_skill` stamps the pulse,
        // so the `>` fires past 37 Pulses.
        let now = self.last_pulse;
        let term = self
            .pc_skills
            .get(&vid.raw())
            .and_then(|state| state.last_skill)
            .is_some_and(|last| now.saturating_sub(last) > SKILL_TERM_PULSES);
        if term {
            return false;
        }
        if row.is_castable_splash_melee()
            || row.record.flag & (SKILL_FLAG_CRUSH | SKILL_FLAG_CRUSH_LONG) != 0
        {
            self.compute_skill(vid, skill_vnum, target_vid);
        } else {
            self.compute_skill_melee(vid, &row, target_vid);
        }
        // The `ComputeSkill` `OnMove(true)` for a non-NORMAL attr
        // (`G/char_skill.cpp:2576-2577`): every 230d row is MELEE-attr.
        let now_ms = self.clock.now();
        if let Some(body) = self.bodies.get_mut(&vid) {
            body.fighting = true;
            body.last_move = now_ms;
            body.last_attack = Some(now_ms);
        }
        self.cancel_mining(vid);
        // `SetPosition(POS_FIGHTING)` and `SetRotationToXY` (`G/char_battle.cpp:219-223`).
        let (nx, ny) = self
            .npc_by_vid(target_vid)
            .map(|npc| (npc.x, npc.y))
            .expect("the victim stood above");
        if let Some(body) = self.bodies.get_mut(&vid) {
            body.rotation = rotation_to_xy(nx.saturating_sub(spot.x), ny.saturating_sub(spot.y));
        }
        true
    }

    /// `CheckSkillHitCount` (`G/char_skill.cpp:4184-4254`), before `Attack`: an unused
    /// skill refuses; `YONGKWON` 62, `HWAYEOMPOK` 77, `DAEJINGAK` 18 and `PAERYONG` 93 refuse
    /// the attack record; then each victim's count is capped (3 for `SAMYEON` 1 / `CHARYUN` 33,
    /// 10 for `HORSE_ESCAPE` 139, else 1). The `YEONSA` (7) and `HORSE_WILDATTACK_RANGE` (5)
    /// arms are unreachable: both skills are on the shoot list, refused before the count.
    fn check_skill_hit_count(&mut self, vid: Vid, skill_vnum: u32, target_vid: u32) -> bool {
        if matches!(skill_vnum, 62 | 77 | 18 | 93) {
            return false;
        }
        let max_hits = u32::from(match skill_vnum {
            1 | 33 => 3_u8,
            SKILL_HORSE_ESCAPE => 10,
            _ => 1,
        });
        let seen = self
            .pc_skills
            .get(&vid.raw())
            .and_then(|state| state.uses.get(&skill_vnum))
            .filter(|info| info.used)
            .and_then(|info| info.hits_per_victim.get(&target_vid).copied())
            .unwrap_or(0);
        if seen >= max_hits {
            return false;
        }
        let count = self
            .pc_skill_state(vid.raw())
            .uses
            .entry(skill_vnum)
            .or_default();
        if !count.used {
            return false;
        }
        count
            .hits_per_victim
            .insert(target_vid, seen.saturating_add(1));
        true
    }

    /// `ComputeSkill`'s damage arm (`G/char_skill.cpp:2443-2732`) on the 230d rows: the
    /// riding and polymorph gates, the row, the horse-type arms, the SELFONLY victim
    /// The functor's per-victim draws (`G/char_skill.cpp:1412-1446`): `PENETRATE`'s and
    /// `IGNORE_TARGET_RATING`'s `kPointPoly2` rolls. Answers whether each applies.
    fn skill_ignore_draws(
        &mut self,
        flag: u32,
        point2: &common::skill_poly::Poly,
        k: f64,
    ) -> (bool, bool) {
        let vars = BTreeMap::from([("k", k)]);
        let threshold = f64_to_i32(point2.eval(&vars));
        (
            flag & SKILL_FLAG_PENETRATE != 0 && number(&mut self.dice, 1, 100) <= threshold,
            flag & SKILL_FLAG_IGNORE_TARGET_RATING != 0
                && number(&mut self.dice, 1, 100) <= threshold,
        )
    }

    /// (no 230d row sets it), the target-range arm (`DISTANCE_SQRT >= range + 50`
    /// refuses), the level, and the functor on the one victim — no SPLASH walk
    /// (no 230d row sets SPLASH). Then `Damage(pc, iDam, MELEE)`: the MELEE pipe, the
    /// damage map with MELEE aggro, the stun at 0, the kill of a stunned victim, and
    /// the victim's `BeginFight`.
    fn compute_skill_melee(
        &mut self,
        vid: Vid,
        row: &gamedata::pc_skill_data::PcSkill,
        target_vid: u32,
    ) {
        let spot = self.spot_of(vid.raw()).expect("the caster stood above");
        let Some((nx, ny)) = self.skill_range_spot(row, target_vid, spot) else {
            return;
        };
        let level = self.pc_skill_level(vid.raw(), row.record.vnum);
        if level == 0 {
            return;
        }
        // The riding, polymorph and horse-type gates; `AFF_PABEOP` waits for the buffs.
        if self.computes_nothing(vid, row.record.vnum, row.record.skill_type) {
            return;
        }
        let Some(body) = self.bodies.get(&vid) else {
            return;
        };
        let (job, group) = (body.card.job, body.card.skill_group);
        let k = self.pc_skill_k(job, group, row.record.vnum, level);
        // No 230d row sets IGNORE_TARGET_RATING; only vnum 61 sets PENETRATE, and
        // its point2 poly (`1+k*9`) reads a plain level-1 `k`, so it can draw.
        let flag = row.record.flag;
        let (ignore_defence, ignore_rating) = self.skill_ignore_draws(flag, &row.point2, k);
        let points_snapshot = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points().cloned())
            .expect("the caster stood above");
        let victim_snapshot = self
            .npc_by_vid(target_vid)
            .expect("the victim stood above")
            .clone();
        let poly = self.poly_attack_of(vid);
        let attacker_dexterity = poly_attacker_dexterity(&points_snapshot, poly);
        let ar = attack_rating(AttackRatingInput {
            attacker_dexterity,
            attacker_level: i32::from(points_snapshot.level()),
            victim_dexterity: victim_snapshot.fight.point(point::POINT_DX),
            victim_level: i32::from(victim_snapshot.fight.level),
            ignore_target_rating: ignore_rating,
        });
        let weapon = self.wielded_weapon(vid);
        let atk = calc_melee_skill_atk(
            &mut self.dice,
            &points_snapshot,
            weapon.as_ref(),
            &victim_snapshot,
            poly,
        );
        let mut vars = skill_vars(&points_snapshot, &victim_snapshot, k, atk, ar);
        vars.insert("ek", self.ek_of(vid));
        let mut amount = -f64_to_i32(row.point.eval(&vars));
        // No hosted cast rises past NORMAL (`SetSkillLevel` maps level < 20 there), so
        // the grandmaster `kMasterBonusPoly` arm never fires.
        amount = battle_damage_floor(&mut self.dice, amount);
        // The non-main splash adjust: a no-SPLASH row hits only the main victim
        // (`m_x`/`m_y` are the victim's spot), so no adjust multiplies.
        // The help arm (`:1641-1694`): the caster's learned boost grows `iDam`
        // before the attr arm; the ward arms wait for player victims (PvP).
        amount = self.skill_help_boost(vid, row.record.vnum, amount);
        let damage = skill_melee_attr(
            amount,
            weapon.as_ref(),
            victim_snapshot.fight.point(point::POINT_DEF_GRADE),
            &victim_snapshot.fight,
            ignore_defence,
        );
        // `HitOnce` (`:1393-1400`): unused refuses (unreachable — the hit-count gate
        // above already demanded `used`), an expired stamp refuses (MUYEONG excepted —
        // never a 230d row), `-1` is infinite, else the count falls by one.
        let now = self.last_pulse;
        let once = self
            .pc_skill_state(vid.raw())
            .uses
            .entry(row.record.vnum)
            .or_default()
            .hit_once(now, row.record.vnum);
        if !once {
            return;
        }
        let (struck, events) = self.skill_damage_melee(vid, target_vid, damage, weapon.as_ref());
        self.show_strike(vid, target_vid, events);
        match struck {
            Struck::Landed { damage } => {
                self.set_last_attacked(target_vid);
                self.after_damage_typed(vid, target_vid, damage, AggroDamage::Melee);
            }
            Struck::Finished => {
                self.set_last_attacked(target_vid);
                if let Some(body) = self.bodies.get_mut(&vid) {
                    body.fighting = false;
                }
                self.dead_npc(target_vid, Some(vid));
            }
            Struck::Whiffed | Struck::Refused | Struck::AlreadyDead | Struck::StunnedByGuard => {}
        }
        // `iRet != BATTLE_NONE`: `SetSyncOwner(this)`, then the victim's `BeginFight`.
        let victim_pos = SyncPositionVictim {
            vid: Vid::new(target_vid),
            kind: SyncPositionVictimKind::Monster,
            x: nx,
            y: ny,
        };
        let now_ms = self.clock.elapsed();
        let _owner = self.set_npc_sync_owner(vid, (spot.x, spot.y), &victim_pos, now_ms);
        if self
            .npc_by_vid(target_vid)
            .is_some_and(super::mob_battle::fights_back)
            && self.can_begin_fight(target_vid)
        {
            self.begin_fight(target_vid, vid);
        }
    }

    /// `CHARACTER::ComputeSkill`'s damage arm (`G/char_skill.cpp:2443-2732`) for the 230e
    /// rows: the row, the SELFONLY victim, the target-range arm, the level, and the
    /// functor — the SPLASH walk or the one victim — with the RANGE/MAGIC attr arms.
    /// `ComputeSkill` returns void, so this answers nothing; the functor's own gates
    /// refuse quietly per victim.
    fn compute_skill(&mut self, vid: Vid, vnum: u32, target_vid: u32) {
        let row = match self.pc_skill_tables.get(vnum) {
            Some(row) => row.clone(),
            None => return,
        };
        let flag = row.record.flag;
        // The riding, polymorph and horse-type gates; `AFF_PABEOP` waits for the buffs.
        if self.computes_nothing(vid, vnum, row.record.skill_type) {
            return;
        }
        let Some(body) = self.bodies.get(&vid) else {
            return;
        };
        let (job, group) = (body.card.job, body.card.skill_group);
        let level = self.pc_skill_level(vid.raw(), vnum);
        if level == 0 {
            return;
        }
        let k = self.pc_skill_k(job, group, vnum, level);
        // SELFONLY (`:2490-2496`): the caster is the victim (no hosted caller, kept for
        // the shape — a player victim waits for PvP, so the walk centres on the caster
        // and the per-victim gates refuse the caster itself).
        let centre = if flag & SKILL_FLAG_SELFONLY != 0 {
            vid.raw()
        } else {
            target_vid
        };
        let Some(spot) = self.spot_of(vid.raw()) else {
            return;
        };
        let Some((nx, ny)) = self.skill_range_spot(&row, centre, spot) else {
            return;
        };
        let victims = if flag & SKILL_FLAG_SPLASH != 0 {
            self.splash_walk(vid.raw(), centre, nx, ny, row.record.splash_range)
        } else {
            vec![centre]
        };
        let main = self
            .pc_skills
            .get(&vid.raw())
            .and_then(|state| state.uses.get(&vnum))
            .map_or(target_vid, |info| {
                if info.main_vid == 0 {
                    target_vid
                } else {
                    info.main_vid
                }
            });
        for victim in victims {
            self.skill_functor(vid, &row, victim, k, main, (nx, ny));
        }
        // `iRet != BATTLE_NONE`: `SetSyncOwner(this)`, then the main victim's
        // `BeginFight` (`:2714-2726` — the functor already began each victim's).
        if self.npc_by_vid(centre).is_some() {
            let victim_pos = SyncPositionVictim {
                vid: Vid::new(centre),
                kind: SyncPositionVictimKind::Monster,
                x: nx,
                y: ny,
            };
            let now_ms = self.clock.elapsed();
            let _owner = self.set_npc_sync_owner(vid, (spot.x, spot.y), &victim_pos, now_ms);
        }
    }
    /// `CHARACTER::ComputeSkill`'s affect arm (`G/char_skill.cpp:2443-2457`,
    /// `:2516-2560`, `:2585-2590`, `:2593-2602`, `:2707-2757`) for the 230f buff
    /// rows (3 4 19 34 49 63 64 65 79) and the heal 109: the SELFONLY victim,
    /// the target-range arm, the level, the PABEOP-good refusal, `atk`/`maxv`/
    /// the point vars, the MAGIC-attr `OnMove(true)`, the grandmaster amount
    /// swap, the cure roll, and the three point arms. 109's empty duration
    /// routes to the caster's `PointChange(HP)` — the instant heal. A refused
    /// compute sends nothing.
    /// The point2 arm of `compute_skill_affect` (`:2765-2783`, `:2839-2856`):
    /// the old vnum goes first, then the point2 row affect-adds with override
    /// off when its duration is positive, else the point changes now. A charge
    /// self-cast carries the DASH flag instead of the row's (`:2844-2847`).
    /// The point2 arm's inputs: the point, its amount, the duration vars and the
    /// party buffer — one tuple so the arm keeps seven params.
    fn apply_point2(
        &mut self,
        vid: Vid,
        row: &gamedata::pc_skill_data::PcSkill,
        args: (usize, i32, &BTreeMap<&str, f64>, i32),
        charge: bool,
    ) {
        let (on2, amount2, dur_vars, buffer) = args;
        let _old = self.remove_pc_affect(vid, row.record.vnum);
        let dur2 = f64_to_i32(row.duration2.eval(dur_vars)).saturating_add(buffer);
        if dur2 > 0 {
            let flag = if charge {
                AFF_TANHWAN_DASH
            } else {
                row.record.affect_flag2
            };
            self.add_pc_affect(
                vid,
                super::affect::Affect::buff(row.record.vnum, on2, amount2, flag, dur2, 0),
                false,
            );
        } else {
            self.change_pc_point(vid, on2, amount2, false);
        }
    }

    fn compute_skill_affect(&mut self, vid: Vid, vnum: u32, target_vid: u32, k: f64, level: u8) {
        let row = match self.pc_skill_tables.get(vnum) {
            Some(row) => row.clone(),
            None => return,
        };
        // The riding, polymorph and horse-type gates.
        if self.computes_nothing(vid, vnum, row.record.skill_type) {
            return;
        }
        let centre = if row.record.flag & SKILL_FLAG_SELFONLY != 0 {
            vid.raw()
        } else {
            target_vid
        };
        let Some(spot) = self.spot_of(vid.raw()) else {
            return;
        };
        if self.skill_range_spot(&row, centre, spot).is_none() {
            return;
        }
        self.compute_skill_on(vid, Vid::new(centre), &row, k, level);
    }

    /// The charge's eager self-compute (`:3130` with `:2625-2628`, `:2736-2860`
    /// narrowed): the damage arm is skipped for a charge victim that is the
    /// caster, and the non-damage body runs — which for 5's empty duration
    /// skips the point change and lands the DASH through `apply_point2`'s
    /// charge flag. The target-range gate is the caster's own spot, which
    /// always passes; `compute_skill_on` keeps the shape.
    fn compute_charge_self(&mut self, vid: Vid, vnum: u32, k: f64, level: u8) {
        let row = match self.pc_skill_tables.get(vnum) {
            Some(row) => row.clone(),
            None => return,
        };
        self.compute_skill_on(vid, vid, &row, k, level);
    }

    /// `ComputeSkillParty(vnum, victim, 0)` (`:2430-2440`): the functor over the
    /// near members, or the caster alone with no party or no near member. The
    /// functor's attacker is the victim the call passes — the dispatch passes the
    /// caster (`:2408`), so the fan calls each near member with the caster as the
    /// attacker and the member as the victim. Dead today: no hosted PC row is
    /// PARTY-flagged (vnum 265 is unhosted), so no cast routes here; the fan's
    /// walk is pinned by `party.rs` tests calling it directly.
    fn compute_skill_party(&mut self, vid: Vid, vnum: u32, k: f64, level: u8) {
        let row = match self.pc_skill_tables.get(vnum) {
            Some(row) => row.clone(),
            None => return,
        };
        let pid = self
            .characters
            .find_by_vid(vid)
            .ok()
            .map(world::character::Character::player_id);
        if let Some(pid) = pid {
            if let Some(vids) = self.near_party_vids(pid) {
                for victim in vids {
                    self.compute_skill_on(vid, victim, &row, k, level);
                }
                return;
            }
        }
        self.compute_skill_on(vid, vid, &row, k, level);
    }

    /// `ComputeSkill(vnum, victim, 0)`'s per-victim body (`:2443-2890`), after the
    /// SELFONLY victim rewrite and the target-range gate: the level-zero refusal,
    /// the victim's PABEOP-good refusal, the caster-vars snapshot (with the
    /// victim's maxima and move-speed limit), and the amount/cure/point arms on
    /// the victim.
    /// `compute_skill_on`'s points snapshots: the caster's, and the victim's when
    /// one stands. `None` when the caster is gone.
    fn compute_vars_points(
        &self,
        vid: Vid,
        victim: Vid,
    ) -> Option<(world::character::Points, Option<world::character::Points>)> {
        let points_snapshot = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points().cloned())?;
        let victim_points = self
            .characters
            .find_by_vid(victim)
            .ok()
            .and_then(|character| character.points().cloned());
        Some((points_snapshot, victim_points))
    }

    /// `compute_skill_on`'s attack rating: the caster's dexterity and level
    /// against the victim's dexterity (0 with no victim), morphed while the victim
    /// is morphed without keeping its stats (`G/battle.cpp:281`).
    fn compute_attack_rating(
        points_snapshot: &world::character::Points,
        victim_points: Option<&world::character::Points>,
        victim_poly_dx: Option<i32>,
    ) -> f32 {
        let victim_dex = victim_points.map_or(0, |points| {
            victim_poly_dx.unwrap_or_else(|| points.get_point(point::POINT_DX))
        });
        attack_rating(AttackRatingInput {
            attacker_dexterity: points_snapshot.get_point(point::POINT_DX),
            attacker_level: i32::from(points_snapshot.level()),
            victim_dexterity: victim_dex,
            victim_level: victim_points.map_or(0, |points| i32::from(points.level())),
            ignore_target_rating: false,
        })
    }

    /// The `__7AND8TH_SKILLS__` help arm (`G/char_skill.cpp:1641-1694`): when the
    /// cast vnum names a boost of [`HELP_ANTI_TRIGGER`] and the caster learned
    /// it, `point` evens with `k = power * max_level / 100` at the caster's
    /// own job/group (the victim's for the anti arms) and `iDam` grows by the
    /// percent. The third arm reads the victim's 112-119 anti
    /// (`:1753-1792`), whose rows stay unhosted, so it never fires. An unlearned
    /// helper, an unhosted row, or any other vnum leaves the damage alone.
    fn skill_help_boost(&self, vid: Vid, vnum: u32, damage: i32) -> i32 {
        let Some((_, helper)) = HELP_ANTI_TRIGGER
            .iter()
            .find(|(trigger, _)| *trigger == vnum)
        else {
            return damage;
        };
        if self.pc_skill_level(vid.raw(), *helper) == 0 {
            return damage;
        }
        let Some(boost) = self.pc_skill_tables.get(*helper) else {
            return damage;
        };
        let Some(body) = self.bodies.get(&vid) else {
            return damage;
        };
        let k = f64::from(self.pc_skill_tables.power(
            body.card.job,
            body.card.skill_group,
            self.pc_skill_level(vid.raw(), *helper),
            false,
        )) * f64::from(boost.record.max_level)
            / 100.0;
        // `iDam += iDam * (IncreaseAmount / 100.0)`: the percent divides first, in
        // doubles, and the C++ compound assignment truncates the sum.
        let percent = boost.point.eval(&BTreeMap::from([("k", k)])) / 100.0;
        damage + f64_to_i32(f64::from(damage) * percent)
    }

    /// The `__7AND8TH_SKILLS__` ward arm (`G/char_skill.cpp:1697-1748`): when the
    /// cast vnum names a trigger of [`HELP_ANTI_TRIGGER`] and the player victim
    /// learned its ward (`221..=228`, `helper - 15`), `iDam` shrinks by the ward's
    /// `point` percent (`k = power * max_level / 100` at the victim's own job/group).
    fn skill_ward_reduction(&self, victim: Vid, vnum: u32, damage: i32) -> i32 {
        let Some((_, helper)) = HELP_ANTI_TRIGGER
            .iter()
            .find(|(trigger, _)| *trigger == vnum)
        else {
            return damage;
        };
        let ward_vnum = helper - 15;
        let level = self.pc_skill_level(victim.raw(), ward_vnum);
        if level == 0 {
            return damage;
        }
        let Some(ward) = self.pc_skill_tables.get(ward_vnum) else {
            return damage;
        };
        let Some(body) = self.bodies.get(&victim) else {
            return damage;
        };
        let k = f64::from(self.pc_skill_tables.power(
            body.card.job,
            body.card.skill_group,
            level,
            false,
        )) * f64::from(ward.record.max_level)
            / 100.0;
        let percent = ward.point.eval(&BTreeMap::from([("k", k)])) / 100.0;
        damage - f64_to_i32(f64::from(damage) * percent)
    }

    /// `skill_attack` against a player victim (`G/char_battle.cpp:297-304`, `G/char_skill.cpp`).
    fn skill_attack_player(
        &mut self,
        vid: Vid,
        row: &gamedata::pc_skill_data::PcSkill,
        victim: Vid,
    ) -> bool {
        if !self.check_skill_hit_count(vid, row.record.vnum, victim.raw()) {
            return false;
        }
        if !self.pvp_gate(vid, victim.raw()) {
            return false;
        }
        let now = self.last_pulse;
        let term = self
            .pc_skills
            .get(&vid.raw())
            .and_then(|state| state.last_skill)
            .is_some_and(|last| now.saturating_sub(last) > SKILL_TERM_PULSES);
        if term {
            return false;
        }
        let Some(spot) = self.spot_of(vid.raw()) else {
            return false;
        };
        let Some(victim_spot) = self.spot_of(victim.raw()) else {
            return false;
        };
        if row.is_castable_splash_melee()
            || row.record.flag & (SKILL_FLAG_CRUSH | SKILL_FLAG_CRUSH_LONG) != 0
        {
            self.compute_skill(vid, row.record.vnum, victim.raw());
        } else {
            let level = self.pc_skill_level(vid.raw(), row.record.vnum);
            if level == 0 || self.computes_nothing(vid, row.record.vnum, row.record.skill_type) {
                return false;
            }
            let Some((nx, ny)) = self.skill_range_spot(row, victim.raw(), spot) else {
                return false;
            };
            let Some(body) = self.bodies.get(&vid) else {
                return false;
            };
            let k = self.pc_skill_k(body.card.job, body.card.skill_group, row.record.vnum, level);
            self.skill_functor_player(vid, row, victim, k, victim.raw(), (nx, ny));
        }
        let now_ms = self.clock.now();
        if let Some(body) = self.bodies.get_mut(&vid) {
            body.fighting = true;
            body.last_move = now_ms;
            body.last_attack = Some(now_ms);
            body.rotation = rotation_to_xy(
                victim_spot.x.saturating_sub(spot.x),
                victim_spot.y.saturating_sub(spot.y),
            );
        }
        self.cancel_mining(vid);
        true
    }

    /// `FuncSplashDamage` on a player victim (`G/char_skill.cpp:1356-1792`): rim, `pvp_gate`,
    /// `HitOnce`, skill poly, floor, splash adjust, `skill_help_boost`, `skill_ward_reduction`
    /// (`221..=228`), attr resist/defence, `pvp_skill_strike`, and `pvp_claim`.
    fn skill_functor_player(
        &mut self,
        vid: Vid,
        row: &gamedata::pc_skill_data::PcSkill,
        victim: Vid,
        k: f64,
        main: u32,
        centre: (i32, i32),
    ) {
        if vid == victim {
            return;
        }
        let Some(victim_spot) = self.spot_of(victim.raw()) else {
            return;
        };
        if crate::sync_position::distance_approx(victim_spot.x - centre.0, victim_spot.y - centre.1)
            > i32::try_from(row.record.splash_range).unwrap_or(i32::MAX)
            && victim.raw() != main
        {
            return;
        }
        if !self.pvp_gate(vid, victim.raw()) {
            return;
        }
        let now = self.last_pulse;
        let once = self
            .pc_skill_state(vid.raw())
            .uses
            .entry(row.record.vnum)
            .or_default()
            .hit_once(now, row.record.vnum);
        if !once {
            return;
        }
        let (ignore_defence, ignore_rating) =
            self.skill_ignore_draws(row.record.flag, &row.point2, k);
        let Some(points_snapshot) = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points().cloned())
        else {
            return;
        };
        let Some(victim_points) = self
            .characters
            .find_by_vid(victim)
            .ok()
            .and_then(|character| character.points().cloned())
        else {
            return;
        };
        let poly = self.poly_attack_of(vid);
        let ar = attack_rating(AttackRatingInput {
            attacker_dexterity: poly_attacker_dexterity(&points_snapshot, poly),
            attacker_level: i32::from(points_snapshot.level()),
            victim_dexterity: victim_points.get_point(point::POINT_DX),
            victim_level: i32::from(victim_points.level()),
            ignore_target_rating: ignore_rating,
        });
        let atk = self.player_damage(vid, victim).unwrap_or(0);
        let weapon = self.wielded_weapon(vid);
        let mwep = weapon.as_ref().map_or(0, |weapon| {
            number(&mut self.dice, weapon.values[1], weapon.values[2])
                .wrapping_add(weapon.values[5])
        });
        let mut vars = buff_vars(&points_snapshot, k, atk, ar, self.ek_of(vid));
        vars.insert("maxhp", f64::from(victim_points.max_hp()));
        vars.insert("maxsp", f64::from(victim_points.max_sp()));
        vars.insert("mwep", f64::from(mwep));
        let mut amount = -f64_to_i32(row.point.eval(&vars));
        amount = battle_damage_floor(&mut self.dice, amount);
        if victim.raw() != main {
            let adjust = row.splash_adjust.eval(&BTreeMap::from([("k", k)]));
            amount = f64_to_i32(f64::from(amount) * adjust);
        }
        amount = self.skill_help_boost(vid, row.record.vnum, amount);
        amount = self.skill_ward_reduction(victim, row.record.vnum, amount);
        let damage = match row.record.skill_attr_type {
            SKILL_ATTR_RANGE => {
                let resist = victim_points.get_point(point::POINT_RESIST_BOW);
                amount.wrapping_mul(100_i32.wrapping_sub(resist)) / 100
            }
            SKILL_ATTR_MAGIC => {
                let resist = victim_points.get_point(point::POINT_RESIST_MAGIC);
                amount.wrapping_mul(100_i32.wrapping_sub(resist)) / 100
            }
            SKILL_ATTR_MELEE => {
                if ignore_defence {
                    amount
                } else {
                    amount.wrapping_sub(victim_points.get_point(point::POINT_DEF_GRADE))
                }
            }
            _ => amount,
        };
        self.pvp_skill_strike(vid, victim, damage);
        self.pvp_claim(vid, victim);
    }

    fn compute_skill_on(
        &mut self,
        vid: Vid,
        victim: Vid,
        row: &gamedata::pc_skill_data::PcSkill,
        k: f64,
        level: u8,
    ) {
        if level == 0 {
            return;
        }
        // A non-player victim waits: this build's buff set computes on players only
        // (no `FuncSplashAffect` heals a mob here). The victim's own PABEOP flag
        // refuses its compute (`:2516-2519`: flag 33 is bit 0 of word 1).
        if self.npc_by_vid(victim.raw()).is_some() {
            return;
        }
        if self.affect_flags_of(victim)[1] & 1 != 0 && Self::is_good_affect(row.record.vnum) {
            return;
        }
        let Some((points_snapshot, victim_points)) = self.compute_vars_points(vid, victim) else {
            return;
        };
        let victim_poly_dx = self.poly_victim_dx(victim);
        let ar =
            Self::compute_attack_rating(&points_snapshot, victim_points.as_ref(), victim_poly_dx);
        // `atk` is 0 on every hosted arm: no 230f row sets a `USE_*_DAMAGE` flag
        // (`:2538-2555` — melee/magic/arrow `SetPointVar` all skipped) and 109's
        // `mwep` reads 0 with no weapon vars set. `ek` is 0: a buff cast's
        // variables carry no `ek` in legacy (`:2538-2581` sets none; only the
        // functor's `:1454` does).
        let atk = 0;
        let ek = 0.0;
        let mut vars = buff_vars(&points_snapshot, k, atk, ar, ek);
        if let Some(victim_points) = &victim_points {
            vars.insert(
                "maxhp",
                f64::from(victim_points.get_point(point::POINT_MAX_HP)),
            );
            vars.insert(
                "maxsp",
                f64::from(victim_points.get_point(point::POINT_MAX_SP)),
            );
        }
        // `maxv` is the victim's move-speed limit, set only for a move-speed
        // point (`:2557-2560`).
        if super::mob_skill::point_on(&row.record.point_on) == point::POINT_MOV_SPEED {
            vars.insert("maxv", f64::from(self.move_speed_of(victim.raw())));
        }
        let charge = Self::is_charge_skill(row.record.vnum);
        // The MAGIC-attr arm (`:2577-2578`): 79 runs `OnMove(true)` — the last
        // move and attack times stamp, and revive-invisible, if held, goes.
        // Mining is unported, so its cancel is vacuous; no Eunhyung level is
        // held, so the else arm clears nothing.
        if row.record.skill_attr_type == SKILL_ATTR_MAGIC {
            self.on_move_attack(vid);
        }
        let mut amount = f64_to_i32(row.point.eval(&vars));
        let amount2 = f64_to_i32(row.point2.eval(&vars));
        // The grandmaster swap (`:2593-2602`): GRAND+ with the stamp's grand
        // bit replaces the amount with the master bonus (the commented add is
        // dead).
        if master_of(level) >= SKILL_GRAND_MASTER
            && self.pc_skill_used_grand(vid.raw(), row.record.vnum)
        {
            amount = f64_to_i32(row.master_bonus.eval(&vars));
        }
        // The cure roll (`:2609-2615`): 109 rolls `number(1, 100) <= amount2`
        // and cures its victim on success.
        if row.record.flag & SKILL_FLAG_REMOVE_BAD_AFFECT != 0
            && number(&mut self.dice, 1, 100) <= amount2
        {
            self.remove_bad_affect(victim);
        }
        let dur_vars = BTreeMap::from([("k", k)]);
        let buffer = points_snapshot.get_point(point::POINT_PARTY_BUFFER_BONUS);
        let mut added = false;
        // The point arms (`:2761-2858`): a positive duration affect-adds on the
        // victim (with the duration-SP-cost vars holding `k` only), else the
        // victim's point changes now. With a point2, the old vnum goes first,
        // the point2 row adds with override off, then the point row adds with
        // override off (and 19 below GRAND carries `CHEONGEUN_WITH_FALL`);
        // without, the point row adds with `!added`. The buff set's durations
        // are all positive; 109's empty one routes to the victim's instant heal.
        let on2 = super::mob_skill::point_on(&row.record.point_on2);
        let dur = f64_to_i32(row.duration.eval(&dur_vars)).saturating_add(buffer);
        let on = super::mob_skill::point_on(&row.record.point_on);
        if dur > 0 {
            let sp_cost = f64_to_i32(row.duration_sp_cost.eval(&dur_vars));
            if on2 == point::POINT_NONE {
                self.add_pc_affect(
                    victim,
                    super::affect::Affect::buff(
                        row.record.vnum,
                        on,
                        amount,
                        row.record.affect_flag,
                        dur,
                        sp_cost,
                    ),
                    !added,
                );
            } else {
                let flag = if row.record.vnum == SKILL_CHUNKEON
                    && !(master_of(level) >= SKILL_GRAND_MASTER
                        && self.pc_skill_used_grand(vid.raw(), row.record.vnum))
                {
                    // 19's `CHEONGEUN_WITH_FALL` below GRAND (`:2792-2794`):
                    // flag 34 is bit 1 of word 1.
                    AFF_CHEONGEUN_WITH_FALL
                } else {
                    row.record.affect_flag
                };
                self.apply_point2(victim, row, (on2, amount2, &dur_vars, buffer), charge);
                self.add_pc_affect(
                    victim,
                    super::affect::Affect::buff(row.record.vnum, on, amount, flag, dur, sp_cost),
                    false,
                );
            }
            added = true;
        } else {
            // The charge guard (`:2832-2834`): a charge self-cast skips the
            // point change (5's empty duration lands here and only dashes).
            if !charge {
                self.change_pc_point(victim, on, amount, false);
            }
            if on2 != point::POINT_NONE {
                self.apply_point2(victim, row, (on2, amount2, &dur_vars, buffer), charge);
            }
        }
        // The point3 arm (`:2861-2890`): GRAND+ only, flag 0, `!added`. Every
        // 230f row carries an empty point3, so the arm never fires here.
        let _ = added;
    }

    /// The SPLASH walk's victim list: a no-sectree centre walks nothing; else every
    /// NPC of the sectrees around it within `DISTANCE_APPROX ≤ range`, the centre
    /// first (`ForEachAround` visits the centre's own sectree first, and the functor
    /// held the centre's spot — a Divergence pins the order, legacy's walk order is
    /// pointer order).
    fn splash_walk(&self, caster: u32, centre: u32, nx: i32, ny: i32, range: u32) -> Vec<u32> {
        let mut victims = if self.npc_by_vid(centre).is_some()
            || (centre != caster && self.characters.find_by_vid(Vid::new(centre)).is_ok())
        {
            vec![centre]
        } else {
            Vec::new()
        };
        let centre_key = if self.npc_by_vid(centre).is_some() {
            super::view::EntityKey::Npc(centre)
        } else {
            super::view::EntityKey::Character(centre)
        };
        let Some(place) = self
            .npc_of
            .get(&centre)
            .map(|&(channel, map, _)| (channel, map))
            .or_else(|| self.place_of(centre))
        else {
            return victims;
        };
        let Some(index) = self.maps.get(&place) else {
            return victims;
        };
        let limit = i32::try_from(range).unwrap_or(i32::MAX);
        for key in index.around_of(centre_key) {
            match key {
                super::view::EntityKey::Npc(other)
                    if other != centre
                        && self.npc_by_vid(other).is_some_and(|npc| {
                            crate::sync_position::distance_approx(npc.x - nx, npc.y - ny) <= limit
                        }) =>
                {
                    victims.push(other);
                }
                super::view::EntityKey::Character(other)
                    if other != caster
                        && other != centre
                        && self.spot_of(other).is_some_and(|at| {
                            crate::sync_position::distance_approx(at.x - nx, at.y - ny) <= limit
                        }) =>
                {
                    victims.push(other);
                }
                _ => {}
            }
        }
        victims
    }

    /// One `FuncSplashDamage` run (`G/char_skill.cpp:1356-1991`): the rim and
    /// attackable gates, `HitOnce`, the per-victim draws, `atk`/`ar`, the poly, the
    /// floor, the non-main adjust, the attr arm, `Damage` with the typed aggro, the
    /// stun at 0, the kill of a stunned victim, the victim's `BeginFight`, and — only
    /// when `Damage` answers false on a live, unstunned victim — the
    /// `STUN`/`POISON`/`FIRE_CONT` arms and `CRUSH`.
    #[allow(clippy::too_many_lines)]
    fn skill_functor(
        &mut self,
        vid: Vid,
        row: &gamedata::pc_skill_data::PcSkill,
        victim: u32,
        k: f64,
        main: u32,
        centre: (i32, i32),
    ) {
        let flag = row.record.flag;
        let Some(place) = self.place_of(vid.raw()) else {
            return;
        };
        let Some(spot) = self.spot_of(vid.raw()) else {
            return;
        };
        if self.characters.find_by_vid(Vid::new(victim)).is_ok() {
            self.skill_functor_player(vid, row, Vid::new(victim), k, main, centre);
            return;
        }
        let Some(npc_snapshot) = self.npc_on(victim, place).cloned() else {
            return;
        };
        // The rim arm (`:1369-1378`): `DISTANCE_APPROX > iSplashRange` refuses. A
        // no-SPLASH row walks only the main victim at the centre, so the rim passes.
        if crate::sync_position::distance_approx(
            npc_snapshot.x - centre.0,
            npc_snapshot.y - centre.1,
        ) > i32::try_from(row.record.splash_range).unwrap_or(i32::MAX)
            && victim != main
        {
            return;
        }
        if !self.is_attackable(vid, (place.1, spot.x, spot.y), &npc_snapshot) {
            return;
        }
        // `HitOnce` (`:1393-1400`): unused refuses, an expired stamp refuses
        // (MUYEONG excepted — never a 230e row), `-1` is infinite, else the count
        // falls by one.
        let now = self.last_pulse;
        let once = self
            .pc_skill_state(vid.raw())
            .uses
            .entry(row.record.vnum)
            .or_default()
            .hit_once(now, row.record.vnum);
        if !once {
            return;
        }
        let (ignore_defence, ignore_rating) = self.skill_ignore_draws(flag, &row.point2, k);
        let points_snapshot = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points().cloned())
            .expect("the caster stood above");
        let victim_snapshot = self
            .npc_by_vid(victim)
            .expect("the victim stood above")
            .clone();
        let poly = self.poly_attack_of(vid);
        let attacker_dexterity = poly_attacker_dexterity(&points_snapshot, poly);
        let ar = attack_rating(AttackRatingInput {
            attacker_dexterity,
            attacker_level: i32::from(points_snapshot.level()),
            victim_dexterity: victim_snapshot.fight.point(point::POINT_DX),
            victim_level: i32::from(victim_snapshot.fight.level),
            ignore_target_rating: ignore_rating,
        });
        let weapon = self.wielded_weapon(vid);
        let atk = if flag & SKILL_FLAG_USE_ARROW_DAMAGE != 0 {
            // `USE_ARROW_DAMAGE` (`:1429-1437`): bow+arrow or 0 (hosted: vnum 47).
            // `USE_MAGIC_DAMAGE`'s `CalcMagicDamage` has no hosted PC row — not ported.
            match self.arrow_and_bow(vid) {
                Some((bow, arrow)) => {
                    let distance = f32_to_i32(distance_sqrt(
                        victim_snapshot.x - spot.x,
                        victim_snapshot.y - spot.y,
                    ));
                    calc_arrow_skill_atk(
                        &mut self.dice,
                        &points_snapshot,
                        &bow,
                        &arrow,
                        &victim_snapshot,
                        distance,
                        poly,
                    )
                }
                None => 0,
            }
        } else {
            calc_melee_skill_atk(
                &mut self.dice,
                &points_snapshot,
                weapon.as_ref(),
                &victim_snapshot,
                poly,
            )
        };
        let mut vars = skill_vars(&points_snapshot, &victim_snapshot, k, atk, ar);
        vars.insert("ek", self.ek_of(vid));
        // `SetPolyVarForAttack` (`:1324-1354`): hosted polys name `mwep` only
        // (81/91/92/93); `wep`/`mtk` unset-read-0.
        let mwep = weapon.as_ref().map_or(0, |weapon| {
            number(&mut self.dice, weapon.values[1], weapon.values[2])
                .wrapping_add(weapon.values[5])
        });
        vars.insert("mwep", f64::from(mwep));
        let mut amount = -f64_to_i32(row.point.eval(&vars));
        // No hosted cast rises past NORMAL (`SetSkillLevel` maps level < 20 there), so
        // the grandmaster `kMasterBonusPoly` arm never fires. AMSEOP/GUNGSIN (31/32)
        // are refused — not ported.
        amount = battle_damage_floor(&mut self.dice, amount);
        // The non-main splash adjust (`:1526-1531`): a main victim keeps the full
        // amount; any other takes `* kSplashAroundDamageAdjustPoly` (`k`-only var).
        if victim != main {
            let adjust = row.splash_adjust.eval(&BTreeMap::from([("k", k)]));
            amount = f64_to_i32(f64::from(amount) * adjust);
        }
        // The attr arms (`:1549-1600`): MELEE/RANGE/MAGIC with their `dt`. NORMAL
        // never reaches here (no hosted row is NORMAL-attr); the NPC
        // WIND/ELEC/FIRE arms and `COMPUTE_MAGIC_DAMAGE` have no hosted row.
        // The ward arms (`:1696-1792`) read the victim's levels, so they wait for
        // player victims (PvP); mobs hold no PC skill levels, and an unreadable
        // ward changes nothing.
        amount = self.skill_help_boost(vid, row.record.vnum, amount);
        let attr = row.record.skill_attr_type;
        let (damage, kind, aggro) = if attr == SKILL_ATTR_RANGE {
            (
                skill_range_attr(amount, &victim_snapshot.fight),
                SkillDamageKind::Range,
                AggroDamage::Range,
            )
        } else if attr == SKILL_ATTR_MAGIC {
            (
                skill_magic_attr(amount, &points_snapshot, &victim_snapshot),
                SkillDamageKind::Magic,
                AggroDamage::Magic,
            )
        } else if attr == SKILL_ATTR_MELEE {
            let damage = skill_melee_attr(
                amount,
                weapon.as_ref(),
                victim_snapshot.fight.point(point::POINT_DEF_GRADE),
                &victim_snapshot.fight,
                ignore_defence,
            );
            // A SPLASH MELEE row still lands through the MELEE pipe.
            let (struck, events) = self.skill_damage_melee(vid, victim, damage, weapon.as_ref());
            self.show_strike(vid, victim, events);
            return self.after_skill_damage(vid, row, victim, struck, k, AggroDamage::Melee);
        } else {
            // `SKILL_ATTR_TYPE_NORMAL` (1) and an empty enum (0, row 140) both keep
            // `dt = DAMAGE_TYPE_NONE` and `iDam` unchanged (`G/char_skill.cpp:1530-1605`).
            (amount, SkillDamageKind::None, AggroDamage::Normal)
        };
        let (struck, _stolen, events) = self.skill_damage_typed(vid, victim, damage, kind);
        self.show_strike(vid, victim, events);
        self.after_skill_damage(vid, row, victim, struck, k, aggro);
    }

    /// The functor's tail past `Damage`: the damage map with the typed aggro, the stun
    /// at 0, the kill of a stunned victim, the victim's `BeginFight`, and — only when
    /// `Damage` answers false on a live, unstunned victim — the
    /// `STUN`/`POISON`/`FIRE_CONT` arms (`KNOCKBACK`/`REMOVE_GOOD_AFFECT`/`SLOW`
    /// have no hosted row) and `CRUSH`.
    fn after_skill_damage(
        &mut self,
        vid: Vid,
        row: &gamedata::pc_skill_data::PcSkill,
        victim: u32,
        struck: Struck,
        k: f64,
        aggro: AggroDamage,
    ) {
        let vnum = row.record.vnum;
        let main = self
            .pc_skills
            .get(&vid.raw())
            .and_then(|state| state.uses.get(&vnum))
            .map_or(victim, |info| {
                if info.main_vid == 0 {
                    victim
                } else {
                    info.main_vid
                }
            });
        match struck {
            Struck::Landed { damage } => {
                self.set_last_attacked(victim);
                self.after_damage_typed(vid, victim, damage, aggro);
            }
            Struck::Finished => {
                self.set_last_attacked(victim);
                if let Some(body) = self.bodies.get_mut(&vid) {
                    body.fighting = false;
                }
                self.dead_npc(victim, Some(vid));
                return;
            }
            Struck::Whiffed | Struck::Refused | Struck::AlreadyDead | Struck::StunnedByGuard => {
                return;
            }
        }
        // `iRet != BATTLE_NONE`: the victim's `BeginFight` (`:1615-1616`).
        if self
            .npc_by_vid(victim)
            .is_some_and(super::mob_battle::fights_back)
            && self.can_begin_fight(victim)
        {
            self.begin_fight(victim, vid);
        }
        // `!Damage && !IsStun` (`:1791`): the post-damage arms. `Damage` answered
        // false (a Landed hit), so only the stun gate remains.
        if self.npc_by_vid(victim).is_some_and(|npc| npc.stunned) {
            return;
        }
        self.skill_affect_arms(vid, row, victim, k);
        self.skill_crush(vid, row, victim, main);
    }

    /// The functor's `STUN`/`POISON`/`FIRE_CONT` arms
    /// (`G/char_skill.cpp:1858-1897`): the `kPointPoly2` pct, the `kDurationPoly2`
    /// duration, the sung-ma halve, the party buffer bonus; `STUN` via
    /// `SkillAttackAffect`, `FIRE_CONT` via the dur2-draw then `AttackedByFire`,
    /// `POISON` via `AttackedByPoison`. `SLOW`'s only row (80) is refused —
    /// documented, not ported.
    fn skill_affect_arms(
        &mut self,
        vid: Vid,
        row: &gamedata::pc_skill_data::PcSkill,
        victim: u32,
        k: f64,
    ) {
        let flag = row.record.flag;
        if flag & (SKILL_FLAG_STUN | SKILL_FLAG_POISON | SKILL_FLAG_FIRE_CONT) == 0 {
            return;
        }
        let points_snapshot = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points().cloned())
            .expect("the caster stood above");
        let mut pct = f64_to_i32(row.point2.eval(&BTreeMap::from([("k", k)])));
        // The sung-ma halve (`__CONQUEROR_LEVEL__` is defined): the map's immune will
        // past the attacker's halves the pct.
        if i32::from(points_snapshot.will().immune)
            > points_snapshot.get_point(point::POINT_SUNGMA_IMMUNE)
        {
            pct /= 2;
        }
        let buffer = points_snapshot.get_point(point::POINT_PARTY_BUFFER_BONUS);
        if flag & SKILL_FLAG_STUN != 0 {
            // `SkillAttackAffect` (`G/battle.h:64-94`): `number(1, 1000) <= pct`,
            // past the flag and `IMMUNE_STUN`.
            let words = self.npc_affect_words(victim);
            let npc = self.npc_by_vid(victim).expect("the victim stood above");
            let immune = npc.immune_flag & IMMUNE_STUN != 0;
            if pct != 0
                && words[0] & AFF_STUN_WORD == 0
                && !immune
                && number(&mut self.dice, 1, 1000) <= pct
            {
                let duration = f64_to_i32(row.duration2.eval(&BTreeMap::from([("k", k)])))
                    .wrapping_add(buffer);
                self.add_npc_affect(
                    victim,
                    super::affect::Affect {
                        kind: crate::loading_phase::AFFECT_STUN,
                        apply_on: u8::try_from(point::POINT_NONE).unwrap_or(u8::MAX),
                        value: 0,
                        flag: crate::loading_phase::AFF_STUN,
                        remaining: duration,
                        sp_cost: 0,
                    },
                );
            }
        } else if flag & SKILL_FLAG_FIRE_CONT != 0 {
            // The dur2-draw (`:1880-1894`): `number(1, 100) <= iDur` then
            // `AttackedByFire(attacker, iPct, 5)`.
            let duration = f64_to_i32(row.duration2.eval(&BTreeMap::from([("k", k)])));
            let duration = if buffer != 0 {
                duration.wrapping_add(buffer / 2)
            } else {
                duration
            };
            if number(&mut self.dice, 1, 100) <= duration {
                self.fire_npc(vid, victim, pct);
            }
        } else if flag & SKILL_FLAG_POISON != 0 && number(&mut self.dice, 1, 100) <= pct {
            self.poison_npc(vid, victim);
        }
    }

    /// `AttackedByFire` on the non-player under `victim` (`G/char_resist.cpp:161-176`):
    /// nothing while a fire event runs, else the `AFFECT_FIRE` affect lands
    /// (`count*3+1` ticks) and the fire event with 5 ticks is due 1 Pulse on.
    pub(super) fn fire_npc(&mut self, attacker: Vid, victim: u32, amount: i32) {
        if self
            .npc_combat
            .get(&victim)
            .is_some_and(|combat| combat.fire_due.is_some())
        {
            return;
        }
        self.add_npc_affect(
            victim,
            super::affect::Affect {
                kind: AFFECT_FIRE,
                apply_on: u8::try_from(point::POINT_NONE).unwrap_or(u8::MAX),
                value: 0,
                flag: AFF_FIRE,
                remaining: 5 * 3 + 1,
                sp_cost: 0,
            },
        );
        let when = self.last_pulse.saturating_add(1);
        let combat = self.npc_combat.entry(victim).or_default();
        combat.fire_attacker = Some(attacker.raw());
        combat.fire_due = Some((when, 5, amount));
        self.regens.due.insert((
            when,
            super::regen::Due::Fire {
                vid: victim,
                count: 5,
                amount,
            },
        ));
    }

    /// The functor's CRUSH arm (`G/char_skill.cpp:1899-1961`): past a NOMOVE flag, the
    /// 200.0 slide from the caster through the victim, the `WALLS_FIX` loop stepping
    /// back 10 at a time off a blocked cell, then `Sync`, `Goto`,
    /// `CalculateMoveDuration` — and the main victim takes a 1000-pct 4 s stun
    /// while the others only take a `SyncPacket`.
    fn skill_crush(
        &mut self,
        vid: Vid,
        row: &gamedata::pc_skill_data::PcSkill,
        victim: u32,
        main: u32,
    ) {
        use super::mob_ai::delta_by_degree;
        let flag = row.record.flag;
        if flag & (SKILL_FLAG_CRUSH | SKILL_FLAG_CRUSH_LONG) == 0 {
            return;
        }
        let Some(npc) = self.npc_by_vid(victim) else {
            return;
        };
        if npc.ai_flags & AIFLAG_NOMOVE != 0 {
            return;
        }
        let Some(spot) = self.spot_of(vid.raw()) else {
            return;
        };
        let Some((_, map)) = self.place_of(vid.raw()) else {
            return;
        };
        let (vx, vy) = (npc.x, npc.y);
        let degree = rotation_to_xy(vx.saturating_sub(spot.x), vy.saturating_sub(spot.y));
        let mut length = CRUSH_SLIDE_PC;
        if flag & SKILL_FLAG_CRUSH_LONG != 0 {
            length *= 2.0;
        }
        let (mut fx, mut fy) = delta_by_degree(degree, length);
        let (mut tx, mut ty) = (
            vx.saturating_add(common::cfloat::f32_to_i32(fx)),
            vy.saturating_add(common::cfloat::f32_to_i32(fy)),
        );
        while !self.is_movable(map, tx, ty) && length > 0.0 {
            if length >= 10.0 {
                length -= 10.0;
            } else {
                length = 0.0;
            }
            (fx, fy) = delta_by_degree(degree, length);
            tx = vx.saturating_add(common::cfloat::f32_to_i32(fx));
            ty = vy.saturating_add(common::cfloat::f32_to_i32(fy));
        }
        // `Sync(tx, ty)` + `Goto(tx, ty)` + `CalculateMoveDuration`: the victim stands
        // at the slid point.
        self.npc_move(victim, tx, ty);
        if victim == main {
            // The main victim's 1000-pct 4 s stun (`:1952-1955`): the draw always
            // passes, so only the flag and `IMMUNE_STUN` gates remain.
            let words = self.npc_affect_words(victim);
            let npc = self.npc_by_vid(victim).expect("the victim stood above");
            if words[0] & AFF_STUN_WORD == 0 && npc.immune_flag & IMMUNE_STUN == 0 {
                self.add_npc_affect(
                    victim,
                    super::affect::Affect {
                        kind: row.record.vnum,
                        apply_on: u8::try_from(point::POINT_NONE).unwrap_or(u8::MAX),
                        value: 0,
                        flag: crate::loading_phase::AFF_STUN,
                        remaining: 4,
                        sp_cost: 0,
                    },
                );
            }
        } else {
            // `SyncPacket`: the one-element `GC_SYNC_POSITION` around the victim.
            let mut record = vec![
                protocol::gc_inventory::HEADER_GC_SYNC_POSITION.value(),
                0,
                0,
            ];
            record.extend_from_slice(
                &protocol::gc_position::GcSyncPositionElement::new(victim, tx, ty).encode(),
            );
            let size = u16::try_from(record.len()).unwrap_or(u16::MAX);
            record[1..3].copy_from_slice(&size.to_le_bytes());
            self.packet_around(super::view::EntityKey::Npc(victim), &record, None);
        }
    }

    /// `ComputeSkill`'s target-range arm (`G/char_skill.cpp:2505-2517`): the
    /// victim's spot, or `None` past `dwTargetRange + 50` (`0` reaches everywhere).
    fn skill_range_spot(
        &self,
        row: &gamedata::pc_skill_data::PcSkill,
        target_vid: u32,
        spot: super::view::Spot,
    ) -> Option<(i32, i32)> {
        // A SELFONLY centre is the caster, not a non-player: the walk starts at the
        // caster's own spot (no target-range measure — the caster is 0 away).
        let (nx, ny) = if let Some(npc) = self.npc_by_vid(target_vid) {
            (npc.x, npc.y)
        } else {
            let at = self.spot_of(target_vid)?;
            (at.x, at.y)
        };
        // `pkSk->dwTargetRange && DISTANCE_SQRT(...) >= range + 50`.
        let ok = row.record.target_range == 0
            || distance_sqrt(nx - spot.x, ny - spot.y)
                < f64_to_f32(f64::from(row.record.target_range)) + 50.0;
        ok.then_some((nx, ny))
    }

    /// `Damage(pc, iDam, MELEE)` on the monster under `target_vid`: the MELEE
    /// pipe, split from [`GameState::compute_skill_melee`] so the borrow of the
    /// caster's points ends before the hit is shown.
    fn skill_damage_melee(
        &mut self,
        vid: Vid,
        target_vid: u32,
        damage: i32,
        weapon: Option<&gamedata::item_proto::ItemProto>,
    ) -> (Struck, Vec<world::character::HitEvent>) {
        let empire = self
            .bodies
            .get(&vid)
            .expect("the caster stood above")
            .card
            .empire;
        let map = self.place_of(vid.raw()).expect("the caster stood above").1;
        let user_rate = self.user_damage_rate(vid);
        let &(channel, nmap, at) = self
            .npc_of
            .get(&target_vid)
            .expect("the victim stood above");
        let dragon_stones = *self.dragon_stones;
        let dragon_counts = self.dragon_counts(channel, nmap);
        let blocked = self.meley_blocks_hit(vid, target_vid);
        let armada = self.meley_cannot_dead.contains(&target_vid);
        let statue = self
            .npc_by_vid(target_vid)
            .is_some_and(|npc| npc.vnum == super::meley::STATUE_VNUM);
        let poly = self.poly_attack_of(vid);
        let character = self
            .characters
            .find_by_vid_mut(vid)
            .expect("the caster stood above");
        let points_mut = character
            .items_and_points_mut()
            .1
            .expect("the caster stood above");
        let mut striker = Striker {
            points: points_mut,
            weapon,
            empire,
            map,
            user_rate,
            poly,
            meley_blocked: blocked,
            cannot_dead: armada,
            meley_statue: statue,
            dragon_stones,
            dragon_counts,
        };
        let npcs = self
            .npcs
            .get_mut(&(channel, nmap))
            .expect("the victim stood above");
        let npc = Arc::make_mut(npcs)
            .npcs
            .get_mut(at)
            .expect("the victim stood above");
        damage_melee(&mut self.dice, &mut striker, npc, damage)
    }

    /// The typed skill pipes: RANGE or MAGIC through the one shared branch
    /// (`damage_range`/`damage_magic`), `NORMAL_RANGE` through the dodge-gated
    /// NORMAL body (`damage_normal_range`, which answers the stolen gold too).
    fn skill_damage_typed(
        &mut self,
        vid: Vid,
        target_vid: u32,
        damage: i32,
        kind: SkillDamageKind,
    ) -> (Struck, i32, Vec<world::character::HitEvent>) {
        // `battle_is_attackable` refused a victim on an `ATTR_BANPK` cell, and a standing
        // non-player has a sectree, so `Damage` never refuses it here (as in `strike`).
        let banned = false;
        let empire = self
            .bodies
            .get(&vid)
            .expect("the caster stood above")
            .card
            .empire;
        let map = self.place_of(vid.raw()).expect("the caster stood above").1;
        let user_rate = self.user_damage_rate(vid);
        let &(channel, nmap, at) = self
            .npc_of
            .get(&target_vid)
            .expect("the victim stood above");
        let weapon = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| {
                Equipment::of(character.items(), &self.protos).wear(EWearPositions::Weapon as u16)
            })
            .map(|worn| worn.proto.clone());
        let dragon_stones = *self.dragon_stones;
        let dragon_counts = self.dragon_counts(channel, nmap);
        let blocked = self.meley_blocks_hit(vid, target_vid);
        let armada = self.meley_cannot_dead.contains(&target_vid);
        let statue = self
            .npc_by_vid(target_vid)
            .is_some_and(|npc| npc.vnum == super::meley::STATUE_VNUM);
        let poly = self.poly_attack_of(vid);
        let character = self
            .characters
            .find_by_vid_mut(vid)
            .expect("the caster stood above");
        let points_mut = character
            .items_and_points_mut()
            .1
            .expect("the caster stood above");
        let mut striker = Striker {
            points: points_mut,
            weapon: weapon.as_ref(),
            empire,
            map,
            user_rate,
            poly,
            meley_blocked: blocked,
            cannot_dead: armada,
            meley_statue: statue,
            dragon_stones,
            dragon_counts,
        };
        let npcs = self
            .npcs
            .get_mut(&(channel, nmap))
            .expect("the victim stood above");
        let npc = Arc::make_mut(npcs)
            .npcs
            .get_mut(at)
            .expect("the victim stood above");
        match kind {
            SkillDamageKind::None => {
                let (struck, events) = damage_special(&mut self.dice, &mut striker, npc, damage);
                (struck, 0, events)
            }
            SkillDamageKind::Range => {
                let (struck, events) = damage_range(&mut self.dice, &mut striker, npc, damage);
                (struck, 0, events)
            }
            SkillDamageKind::Magic => {
                let (struck, events) = damage_magic(&mut self.dice, &mut striker, npc, damage);
                (struck, 0, events)
            }
            SkillDamageKind::NormalRange => {
                damage_normal_range(&mut self.dice, &mut striker, npc, damage, banned)
            }
        }
    }

    /// The proto of what the player under `vid` wears in `WEAR_WEAPON`, cloned so the
    /// skill pipe can hold it across `&mut self` draws.
    fn wielded_weapon(&self, vid: Vid) -> Option<gamedata::item_proto::ItemProto> {
        let character = self.characters.find_by_vid(vid).ok()?;
        Equipment::of(character.items(), &self.protos)
            .wear(EWearPositions::Weapon as u16)
            .map(|worn| worn.proto.clone())
    }
    /// `CInputMain::FlyTarget` + `CHARACTER::FlyTarget` (`G/input_main.cpp:2168-2172`,
    /// `G/char_battle.cpp:3342-3371`): `main` stores the single main VID, else the VID
    /// is appended to the extras; both relay a `GC_(ADD_)FLY_TARGETING` around but the
    /// shooter. An unknown VID relays with target 0 and the sent spot, storing nothing.
    /// No observer check: the input arm passes `ch` unguarded.
    pub(super) fn fly_target(&mut self, vid: Vid, main: bool, target: u32, x: i32, y: i32) {
        let (relay_vid, rx, ry) = if let Some(npc) = self.npc_by_vid(target) {
            (target, npc.x, npc.y)
        } else if let Some(spot) = self.spot_of(target) {
            (target, spot.x, spot.y)
        } else {
            let header = if main {
                protocol::gc::HEADER_GC_FLY_TARGETING
            } else {
                protocol::gc::HEADER_GC_ADD_FLY_TARGETING
            };
            let mut relay = Vec::new();
            protocol::gc_nested::GcFlyTargeting::new(header, vid.raw(), 0, x, y)
                .encode_into(&mut relay);
            let me = super::view::EntityKey::Character(vid.raw());
            self.packet_around(me, &relay, Some(me));
            return;
        };
        let state = self.pc_skill_state(vid.raw());
        if main {
            state.fly_main = relay_vid;
        } else {
            state.fly_extra.push(relay_vid);
        }
        let header = if main {
            protocol::gc::HEADER_GC_FLY_TARGETING
        } else {
            protocol::gc::HEADER_GC_ADD_FLY_TARGETING
        };
        let mut relay = Vec::new();
        protocol::gc_nested::GcFlyTargeting::new(header, vid.raw(), relay_vid, rx, ry)
            .encode_into(&mut relay);
        let me = super::view::EntityKey::Character(vid.raw());
        self.packet_around(me, &relay, Some(me));
    }

    /// `CInputMain::Attack`'s `CG_SHOOT` arm + `CHARACTER::Shoot` (`G/input_main.cpp:2000-2007`,
    /// `G/char_battle.cpp:3319-3340`): the stun gate, then `CFuncShoot` over the main VID
    /// first (cleared) and every extra (cleared after). Answers the stolen gold, as the
    /// plain bow arm lands through the `NORMAL_RANGE` pipe, with the row changes the
    /// arrow spends made (`m_bSucceed` stays false, and the input arm ignores the rest of
    /// the answer).
    pub(super) fn shoot(&mut self, vid: Vid, btype: u8) -> crate::game_loop_messages::AttackAnswer {
        use crate::game_loop_messages::AttackAnswer;
        // `!CanMove()` (`:3323-3326`): only the stun arm is ported.
        if self.affect_flags_of(vid)[0] & AFF_STUN_WORD != 0 {
            return AttackAnswer::default();
        }
        let (main, extras) = {
            let state = self.pc_skill_state(vid.raw());
            let main = std::mem::replace(&mut state.fly_main, 0);
            let extras = std::mem::take(&mut state.fly_extra);
            (main, extras)
        };
        let mut stolen = None;
        let mut spent = Vec::new();
        if main != 0 {
            // Past type 1 the functor stamps the main VID (`:3041-3042`); the commented
            // `ResetHitCount` never runs.
            if btype > 1 {
                if let Some(info) = self
                    .pc_skill_state(vid.raw())
                    .uses
                    .get_mut(&u32::from(btype))
                {
                    info.main_vid = main;
                }
            }
            let (gold, rows) = self.shoot_one(vid, btype, main);
            stolen = gold.or(stolen);
            spent.extend(rows);
        }
        for target in extras {
            if btype > 1 {
                if let Some(info) = self
                    .pc_skill_state(vid.raw())
                    .uses
                    .get_mut(&u32::from(btype))
                {
                    info.main_vid = target;
                }
            }
            let (gold, rows) = self.shoot_one(vid, btype, target);
            stolen = gold.or(stolen);
            spent.extend(rows);
        }
        AttackAnswer {
            gold: stolen,
            spent,
        }
    }

    /// One `CFuncShoot` run (`G/char_battle.cpp:3035-3317`): the victim must exist and be
    /// attackable (the NPC shooter's 5000 range never fires for a player). Answers the
    /// stolen gold for the plain bow arm, `None` for the skill arms, with the row changes the
    /// spends made.
    fn shoot_one(
        &mut self,
        vid: Vid,
        btype: u8,
        target: u32,
    ) -> (Option<i64>, Vec<db::items::RowChange>) {
        let (Some(place), Some(spot)) = (self.place_of(vid.raw()), self.spot_of(vid.raw())) else {
            return (None, Vec::new());
        };
        let Some(npc_snapshot) = self.npc_on(target, place).cloned() else {
            return (None, Vec::new());
        };
        if !self.is_attackable(vid, (place.1, spot.x, spot.y), &npc_snapshot) {
            return (None, Vec::new());
        }
        match btype {
            0 => self.shoot_bow(vid, target),
            1 => (None, Vec::new()),
            vnum if u32::from(vnum) == SKILL_YEONSA
                || u32::from(vnum) == SKILL_KWANKYEOK
                || u32::from(vnum) == SKILL_HWAJO
                || u32::from(vnum) == SKILL_GIGUNG
                || u32::from(vnum) == SKILL_HORSE_WILDATTACK_RANGE =>
            {
                // The arrow skills (`:3149-3230`): `== iUseArrow` needs 1 arrow, then the
                // `OnMove`s, `BeginFight`, `ComputeSkill` and `UseArrow(1)`. Vnums 47 and
                // 140 are hosted; the others refuse as unknown rows in `compute_skill`.
                if self.arrow_and_bow(vid).is_none() {
                    return (None, Vec::new());
                }
                self.on_move_pair(vid, target);
                if self
                    .npc_by_vid(target)
                    .is_some_and(super::mob_battle::fights_back)
                    && self.can_begin_fight(target)
                {
                    self.begin_fight(target, vid);
                }
                self.compute_skill(vid, u32::from(vnum), target);
                let spent = self.use_arrow(vid, 1);
                (None, spent)
            }
            vnum if matches!(u32::from(vnum), 76 | 80 | 81 | 106 | 20 | 35 | 91 | 33) => {
                // The MELEE/MAGIC skill arms (`:3232-3289`): `MARYUNG/TUSOK/MAHWAN/BIPABU/`
                // `NOEJEON/GEOMPUNG/SANGONG/PABEOB` — vnum 33 is `PABEOB` (`G/skill.h:94`).
                // The `OnMove`s, `BeginFight` and `ComputeSkill`, no arrow. The hosted
                // set is 20/35/81/91 (MAGIC 92/93 and SPLASH 5/18/62 cast through
                // `CG_ATTACK`; they share the pipe, so the shape stays).
                self.on_move_pair(vid, target);
                if self
                    .npc_by_vid(target)
                    .is_some_and(super::mob_battle::fights_back)
                    && self.can_begin_fight(target)
                {
                    self.begin_fight(target, vid);
                }
                self.compute_skill(vid, u32::from(vnum), target);
                (None, Vec::new())
            }
            vnum if u32::from(vnum) == SKILL_CHAIN => {
                // `CHAIN` (`:3282-3289`): the `OnMove`s, `BeginFight` and `ComputeSkill`;
                // the chain walk waits (the TODO comment).
                self.on_move_pair(vid, target);
                if self
                    .npc_by_vid(target)
                    .is_some_and(super::mob_battle::fights_back)
                    && self.can_begin_fight(target)
                {
                    self.begin_fight(target, vid);
                }
                self.compute_skill(vid, u32::from(vnum), target);
                (None, Vec::new())
            }
            vnum if u32::from(vnum) == SKILL_YONGBI => {
                // `OnMove(true)` only (`:3290-3295`): no hosted caller, kept for the shape.
                let now = self.clock.now();
                if let Some(body) = self.bodies.get_mut(&vid) {
                    body.last_move = now;
                    body.last_attack = Some(now);
                }
                self.cancel_mining(vid);
                (None, Vec::new())
            }
            _ => (None, Vec::new()),
        }
    }

    /// The plain bow arm (`G/char_battle.cpp:3073-3104`): assassin only, needs a
    /// bow + arrow, group 2 skips the 5-SP charge (others pay it when SP ≥ 5),
    /// then `CalcArrowDamage`, `UseArrow(1)`, `NormalAttackAffect`, `RESIST_BOW`,
    /// the `OnMove`s, `BeginFight`, and `Damage(NORMAL_RANGE)`. The speed-hack
    /// gate reads keys no configuration sets, so refused attacks never fire.
    /// Answers the stolen gold (`NORMAL_RANGE` steals gold) with the row changes the
    /// arrow spend made.
    fn shoot_bow(&mut self, vid: Vid, target: u32) -> (Option<i64>, Vec<db::items::RowChange>) {
        let (job, group) = match self.bodies.get(&vid) {
            Some(body) => (body.card.folded_job(), body.card.skill_group),
            None => return (None, Vec::new()),
        };
        if job != JOB_ASSASSIN {
            return (None, Vec::new());
        }
        let Some((bow, arrow)) = self.arrow_and_bow(vid) else {
            return (None, Vec::new());
        };
        if group != 0 && group != 2 {
            let Some(points) = self.pc_points_mut(vid.raw()) else {
                return (None, Vec::new());
            };
            if points.sp() < BOW_SHOT_SP {
                return (None, Vec::new());
            }
            let Ok(records) = points.point_change(point::POINT_SP, -BOW_SHOT_SP, false, false)
            else {
                return (None, Vec::new());
            };
            self.send_point_records(vid, &records);
        }
        let (Some(spot), Some(npc_snapshot)) =
            (self.spot_of(vid.raw()), self.npc_by_vid(target).cloned())
        else {
            return (None, Vec::new());
        };
        let distance = f32_to_i32(distance_sqrt(
            npc_snapshot.x - spot.x,
            npc_snapshot.y - spot.y,
        ));
        let Some(points_snapshot) = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points().cloned())
        else {
            return (None, Vec::new());
        };
        let poly = self.poly_attack_of(vid);
        let mut damage = world::character::calc_arrow_damage(
            &mut self.dice,
            &points_snapshot,
            &bow,
            &arrow,
            &npc_snapshot,
            distance,
            poly,
        );
        let spent = self.use_arrow(vid, 1);
        let landed =
            world::character::normal_attack_affect(&mut self.dice, &points_snapshot, &npc_snapshot);
        self.apply_npc_affect(vid, target, landed);
        damage = damage
            .wrapping_mul(100 - npc_snapshot.fight.point(point::POINT_RESIST_BOW))
            .wrapping_div(100);
        self.on_move_pair(vid, target);
        if self
            .npc_by_vid(target)
            .is_some_and(super::mob_battle::fights_back)
            && self.can_begin_fight(target)
        {
            self.begin_fight(target, vid);
        }
        let (struck, stolen, events) =
            self.skill_damage_typed(vid, target, damage, SkillDamageKind::NormalRange);
        self.show_strike(vid, target, events);
        match struck {
            Struck::Landed { damage } => {
                self.set_last_attacked(target);
                self.after_damage_typed(vid, target, damage, AggroDamage::NormalRange);
            }
            Struck::Finished => {
                self.set_last_attacked(target);
                if let Some(body) = self.bodies.get_mut(&vid) {
                    body.fighting = false;
                }
                self.dead_npc(target, Some(vid));
            }
            Struck::Whiffed | Struck::Refused | Struck::AlreadyDead | Struck::StunnedByGuard => {}
        }
        let victim_pos = SyncPositionVictim {
            vid: Vid::new(target),
            kind: SyncPositionVictimKind::Monster,
            x: npc_snapshot.x,
            y: npc_snapshot.y,
        };
        let now_ms = self.clock.elapsed();
        let _owner = self.set_npc_sync_owner(vid, (spot.x, spot.y), &victim_pos, now_ms);
        // The plain hit answers `None` with no steal (`fight.rs`'s `steal_gold` gate);
        // a bow shot with no steal answers the same silence.
        let gold = if stolen == 0 {
            None
        } else {
            Some(i64::from(stolen))
        };
        (gold, spent)
    }

    /// The caster's `OnMove(true)` plus the victim's `OnMove()`: stamps the caster's move
    /// and attack times, clears the revive-invisible and cancels a running dig
    /// (`G/char.cpp:6148-6179`); the victim's holds nothing for a non-player.
    fn on_move_pair(&mut self, vid: Vid, _target: u32) {
        let now = self.clock.now();
        if let Some(body) = self.bodies.get_mut(&vid) {
            body.last_move = now;
            body.last_attack = Some(now);
        }
        self.remove_revive_invisible(vid);
        self.eunhyung_on_attack(vid);
        self.cancel_mining(vid);
    }

    /// `GetArrowAndBow(vid, 1)`: the bow and arrow protos when `WEAR_WEAPON` holds an
    /// `ITEM_WEAPON`/`WEAPON_BOW` and `WEAR_ARROW` an `ITEM_WEAPON`/`WEAPON_ARROW`
    /// (`G/char_battle.cpp:2981-3001`). Answers `None` on 0, as `0 ==` refuses.
    fn arrow_and_bow(
        &self,
        vid: Vid,
    ) -> Option<(
        gamedata::item_proto::ItemProto,
        gamedata::item_proto::ItemProto,
    )> {
        let character = self.characters.find_by_vid(vid).ok()?;
        let worn = Equipment::of(character.items(), &self.protos);
        let bow = worn.wear(EWearPositions::Weapon as u16)?;
        if bow.proto.item_type != ITEM_WEAPON || bow.proto.sub_type != WEAPON_BOW {
            return None;
        }
        let arrow = worn.wear(EWearPositions::Arrow as u16)?;
        if arrow.proto.item_type != ITEM_WEAPON || arrow.proto.sub_type != WEAPON_ARROW {
            return None;
        }
        if arrow.item.count == 0 {
            return None;
        }
        Some((bow.proto.clone(), arrow.proto.clone()))
    }

    /// `UseArrow(n)` (`G/char_battle.cpp:3003-3022`): `count -= MIN(count, n)`; at 0 the
    /// first stack of the same vnum in the base inventory (`FindSpecifyItem`,
    /// `INVENTORY_MAX_NUM` = 180 — the custom band is not what the Rewrite ports) is
    /// equipped into the arrow slot; with none found the slot keeps a 0-count item worn
    /// (`SetCount(0)` — the legacy quirk, kept). Answers the row changes the spend made,
    /// for the descriptor's Transfer: a `Count` for a stack that still holds arrows, a
    /// `Destroyed` for one the shot emptied plus the restack arm's `Moved` when a
    /// replacement arrives. The store has no 0-count row, so the quirk's worn stack is
    /// not stored (the client still sees it); the restack runs in the world first, and a
    /// found replacement is what is kept.
    fn use_arrow(&mut self, vid: Vid, n: u32) -> Vec<db::items::RowChange> {
        use common::item_slots::{EWindows, INVENTORY_MAX_NUM};
        use protocol::item_pos::ItemPos;
        let arrow_pos = ItemPos::new(
            EWindows::Inventory as u8,
            INVENTORY_MAX_NUM + EWearPositions::Arrow as u16,
        );
        let Some((id, vnum, count)) = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.items().item_at(arrow_pos))
            .map(|item| (item.id, item.vnum, item.count))
        else {
            return Vec::new();
        };
        let left = u32::from(count).saturating_sub(n.min(u32::from(count)));
        if left == 0 {
            // The quirk's 0-count write: `SetCount(0)` keeps the slot worn. The Rewrite's
            // `set_count` refuses 0, so the arrow stack is removed and re-stored with a
            // 0 count through `set`'s body insert (which validates the size, not the count).
            let held = self
                .characters
                .find_by_vid(vid)
                .ok()
                .and_then(|character| character.items().item_at(arrow_pos).cloned());
            let Some(mut held) = held else {
                return Vec::new();
            };
            held.count = 0;
            let Ok(character) = self.characters.find_by_vid_mut(vid) else {
                return Vec::new();
            };
            let probe = held.clone();
            if character.items_mut().remove(arrow_pos, &probe).is_err() {
                return Vec::new();
            }
            if character.items_mut().set(arrow_pos, &held).is_err() {
                return Vec::new();
            }
            // The quirk's `UpdatePacket` too: the client sees the 0-count stack.
            let update = held.gc_item_update();
            let _sent = self.write_to_client(vid, update.encode());
        } else {
            let Ok(character) = self.characters.find_by_vid_mut(vid) else {
                return Vec::new();
            };
            if character.items_mut().set_count(id, left).is_err() {
                return Vec::new();
            }
            // `SetCount`'s `UpdatePacket` (`G/item.cpp:296-348`): the new count.
            let update = self
                .characters
                .find_by_vid(vid)
                .ok()
                .and_then(|character| character.items().item_at(arrow_pos))
                .map(world::item::Item::gc_item_update);
            if let Some(update) = update {
                let _sent = self.write_to_client(vid, update.encode());
            }
            let Ok(left) = u16::try_from(left) else {
                return Vec::new();
            };
            return vec![db::items::RowChange::Count { id, count: left }];
        }
        self.restack_arrow(vid, arrow_pos, vnum, id)
    }

    /// `UseArrow`'s restack arm (`G/char_battle.cpp:3009-3017`): the first stack of the
    /// same vnum in cells `0..180`, equipped into the arrow slot. `EquipItem` swaps the
    /// worn stack out first (`:8512-8524`); the swap needs a free inventory cell, so the
    /// 0-count stack is removed and the client is told the arrow cell holds the new
    /// stack (`GC_ITEM_SET`, byte 21) and the old cell is empty (a cleared `GC_ITEM_SET`).
    /// Answers the Transfer's changes: the emptied stack's `Destroyed`, then the
    /// replacement's `Moved` into the arrow slot; a refusal along the way, or no
    /// replacement, answers nothing — the quirk's worn stack is not stored, and a stack
    /// the move put back is one the store never saw leave.
    fn restack_arrow(
        &mut self,
        vid: Vid,
        arrow_pos: protocol::item_pos::ItemPos,
        vnum: u32,
        emptied: u32,
    ) -> Vec<db::items::RowChange> {
        use common::item_slots::{EWindows, INVENTORY_MAX_NUM};
        use protocol::item_pos::ItemPos;
        let found = (0..INVENTORY_MAX_NUM).find_map(|cell| {
            let pos = ItemPos::new(EWindows::Inventory as u8, cell);
            self.characters
                .find_by_vid(vid)
                .ok()
                .and_then(|character| character.items().item_at(pos))
                .filter(|item| item.vnum == vnum)
                .map(|item| (pos, item.clone()))
        });
        let Some((from, item)) = found else {
            return Vec::new();
        };
        let probe = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.items().item_at(arrow_pos).cloned());
        let Some(probe) = probe else {
            return Vec::new();
        };
        let Ok(character) = self.characters.find_by_vid_mut(vid) else {
            return Vec::new();
        };
        let worn = item.clone();
        if character.items_mut().remove(arrow_pos, &probe).is_err() {
            return Vec::new();
        }
        if character
            .items_mut()
            .move_item(from, arrow_pos, &worn)
            .is_err()
        {
            // The replacement did not fit: put the quirk's stack back and keep it worn.
            let _ = character.items_mut().set(arrow_pos, &probe);
            return Vec::new();
        }
        let (equipped, from_cell) = (
            self.characters
                .find_by_vid(vid)
                .ok()
                .and_then(|character| character.items().item_at(arrow_pos).cloned()),
            from,
        );
        if let Some(equipped) = equipped {
            let set = equipped.gc_item_set(arrow_pos, 0);
            let _sent = self.write_to_client(vid, set.encode());
            let mut cleared = protocol::gc_item_window::GcItemDel::default_record();
            cleared.cell = from_cell;
            let _sent = self.write_to_client(vid, cleared.encode());
            let (window_type, pos) = crate::item_load::stored_row_position(arrow_pos);
            return vec![
                db::items::RowChange::Destroyed { id: emptied },
                db::items::RowChange::Moved {
                    id: worn.id,
                    window_type,
                    pos,
                },
            ];
        }
        Vec::new()
    }
}

fn ms_to_pulses(ms: i32) -> u64 {
    u64::try_from(ms).unwrap_or(0).div_ceil(MS_PER_PULSE)
}
/// `SetSkillLevel`'s ladder (`G/char_skill.cpp:206-213`): 40+ is PERFECT (3),
/// 30+ GRAND (2), 20+ MASTER (1), else NORMAL (0).
#[must_use]
pub(crate) fn master_of(level: u8) -> u8 {
    match level {
        40.. => 3,
        30.. => 2,
        20.. => 1,
        _ => 0,
    }
}
/// The functor's variables for a no-SPLASH cast (`G/char_skill.cpp:1402-1446`,
/// `SetPolyVarForAttack`): `k`, the stat vars, `ar`, `atk`, the victim's maxima,
/// and `chain` 0 (no splash walk raises it). `def`/`odef` are the caster's; no
/// horse is ported, so `horse_level` is 0; `ek` is the caller's Eunhyung level
/// over 100 (`:1454`). The weapon vars (`wep`/`mtk`/`mwep`) wait: no 230d point poly names
/// them, and an unset name reads 0 either way (see the `Poly` docs).
/// The functor's own `ar` attacker dexterity: the morphed row's scaled dexterity
/// plus the caster's own while a non-maintain morph is on, else the plain point
/// (`CalcAttackRating`'s `GetPolymorphPoint(POINT_DX)`, `G/battle.cpp:278`).
fn poly_attacker_dexterity(points: &Points, poly: Option<PolyAttack>) -> i32 {
    poly.map_or(points.get_point(point::POINT_DX), |poly| {
        points.polymorph_point(poly.row.map(|row| row.0), poly.power)
    })
}

fn skill_vars(
    points: &Points,
    victim: &Npc,
    k: f64,
    atk: i32,
    ar: f32,
) -> BTreeMap<&'static str, f64> {
    BTreeMap::from([
        ("k", k),
        ("lv", f64::from(points.level())),
        ("iq", f64::from(points.get_point(point::POINT_IQ))),
        ("str", f64::from(points.get_point(point::POINT_ST))),
        ("dex", f64::from(points.get_point(point::POINT_DX))),
        ("con", f64::from(points.get_point(point::POINT_HT))),
        ("ar", f64::from(ar)),
        ("atk", f64::from(atk)),
        ("def", f64::from(points.get_point(point::POINT_DEF_GRADE))),
        (
            "odef",
            f64::from(
                points
                    .get_point(point::POINT_DEF_GRADE)
                    .wrapping_sub(points.get_point(point::POINT_DEF_GRADE_BONUS)),
            ),
        ),
        ("horse_level", 0.0),
        ("maxhp", f64::from(victim.max_hp)),
        // `GetMaxSP` of a monster is 0 (`ComputePoints`' else arm, `G/char.cpp:3016-3018`).
        ("maxsp", 0.0),
        ("chain", 0.0),
    ])
}
/// `ComputeSkill`'s point variables for a SELFONLY buff cast
/// (`G/char_skill.cpp:2538-2581`): `k`, the stat vars, `ar` (caster on caster),
/// `def`/`odef` (the caster's), and the victim maxima — the caster's own, since
/// the victim is the caster. `atk` is the caller's (0 on every 230f row: none
/// sets a `USE_*_DAMAGE` flag); `ek` is the caller's Eunhyung level over 100.
/// `chain` is 0 and the horse is 0 (no horse is ported); the weapon vars
/// (`wep`/`mtk`/`mwep`) wait as in [`skill_vars`] (109 names `mwep`, which
/// reads 0 unset); `maxv` is the *victim's* move-speed limit, set by the
/// caller only for a move-speed point (`:2557-2560`).
fn buff_vars(points: &Points, k: f64, atk: i32, ar: f32, ek: f64) -> BTreeMap<&'static str, f64> {
    BTreeMap::from([
        ("k", k),
        ("lv", f64::from(points.level())),
        ("iq", f64::from(points.get_point(point::POINT_IQ))),
        ("str", f64::from(points.get_point(point::POINT_ST))),
        ("dex", f64::from(points.get_point(point::POINT_DX))),
        ("con", f64::from(points.get_point(point::POINT_HT))),
        ("ar", f64::from(ar)),
        ("atk", f64::from(atk)),
        ("def", f64::from(points.get_point(point::POINT_DEF_GRADE))),
        (
            "odef",
            f64::from(
                points
                    .get_point(point::POINT_DEF_GRADE)
                    .wrapping_sub(points.get_point(point::POINT_DEF_GRADE_BONUS)),
            ),
        ),
        ("horse_level", 0.0),
        ("maxhp", f64::from(points.max_hp())),
        ("maxsp", f64::from(points.max_sp())),
        ("chain", 0.0),
        ("ek", ek),
    ])
}
/// `do_skillup`'s parse: `one_argument` + `str_to_number<DWORD>` — the first
/// argument's leading digits, wrapping mod 2^32 (32-bit `strtoul` saturates
/// at `ULONG_MAX`, then the `DWORD` cast wraps), a non-digit start reading 0.
/// An empty arg is `None`.
pub(super) fn skill_up_vnum(rest: &[u8]) -> Option<u32> {
    let (arg, _) = crate::command::one_argument(rest);
    if arg.is_empty() {
        return None;
    }
    let mut wide = 0_u64;
    for &byte in &arg {
        let Some(digit) = byte.checked_sub(b'0').filter(|digit| *digit < 10) else {
            break;
        };
        wide = wide.wrapping_mul(10).wrapping_add(u64::from(digit));
    }
    u32::try_from(wide.min(u64::from(u32::MAX))).ok()
}

#[cfg(test)]
mod tests {
    use std::path::Path;

    use common::vid::Vid;
    use gamedata::mob_proto::BATTLE_TYPE_MELEE;
    use gamedata::pc_skill_data::PcSkills;
    use protocol::gc_chat::GcChat;
    use tokio::sync::mpsc::UnboundedReceiver;
    use world::npc::FIRST_NPC_VID;

    use super::super::fixtures::{
        a_fighter, enter, enter_seeing_with, open_cells, stand_field, TestClock, PLACE,
    };
    use super::*;
    use crate::game_loop::PulseProcessor;

    /// The monster every test casts on.
    const ME: u32 = FIRST_NPC_VID;
    /// Where it stands.
    const SPOT: (i32, i32) = (3200, 3200);
    /// 100 west: inside every 230d target range arm (`+ 50`).
    const NEAR: (i32, i32) = (3100, 3200);
    /// When the tests' first Pulse runs, in milliseconds.
    const T0: u32 = 1_000;
    /// The tests' first Pulse, which every due counts from.
    const P0: u64 = 1;

    fn dumps() -> Arc<PcSkills> {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../legacy/sql/gamedata");
        let player = std::fs::read(root.join("player.sql")).unwrap();
        let common = std::fs::read(root.join("common.sql")).unwrap();
        Arc::new(PcSkills::from_dumps(&player, &common).unwrap())
    }

    /// A dog at [`SPOT`] and the player 1 at [`NEAR`], after Pulse [`P0`] at [`T0`];
    /// the inbox is the player's, drained. The caster is a group-1 warrior, so vnum 1
    /// passes `CanUseSkill`.
    fn a_cast() -> (TestClock, GameState, UnboundedReceiver<Vec<u8>>) {
        let clock = TestClock::default();
        clock.set(T0);
        let npc = a_fighter(ME, 101, BATTLE_TYPE_MELEE, (175, 2000), 0, SPOT, 10_000);
        let mut world = stand_field(&clock, vec![npc], open_cells(), true).with_pc_skills(dumps());
        let mut inbox = enter(&mut world, 1, NEAR, 12_345);
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 1;
        world.process_pulse(P0);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        (clock, world, inbox)
    }

    fn sp_of(world: &GameState, vid: u32) -> i32 {
        world
            .characters
            .find_by_vid(Vid::new(vid))
            .unwrap()
            .points()
            .unwrap()
            .sp()
    }

    /// `CG_USE_SKILL` charges the SP (`40+100*k`, level-1 `k = 5/100`) and stamps the
    /// cooldown (`12 s → 300 Pulses`); a second cast inside the window is refused
    /// (the SP the second cast would charge stays).
    #[test]
    fn a_cast_charges_the_sp_and_stamps_the_cooldown() {
        let (_clock, mut world, mut inbox) = a_cast();
        world.set_pc_skill_level(1, 1, 1);
        let before = sp_of(&world, 1);
        assert!(world.use_skill(Vid::new(1), 1, ME));
        assert_eq!(sp_of(&world, 1), before - 45);
        let stamp = world.pc_skills.get(&1).unwrap().uses.get(&1).unwrap();
        assert!(stamp.used);
        assert_eq!(stamp.next_usable, Some(P0 + 300));
        assert_eq!(stamp.hit_count, 5);
        // The SP point change went out.
        assert!(!std::iter::from_fn(|| inbox.try_recv().ok())
            .collect::<Vec<_>>()
            .is_empty());
        // A second cast inside the 12 s window refuses — but the SP was already
        // charged before the stamp (`G/char_skill.cpp:3066-3112` charges, then
        // `UseSkill` stamps).
        assert!(!world.use_skill(Vid::new(1), 1, ME));
        assert_eq!(sp_of(&world, 1), before - 90);
    }

    /// `UseSkill`'s riding gates (`G/char_skill.cpp:2947-2961`): a rider off a grade-3
    /// horse casts nothing, the grade-3 rider casts no row that is not a horse row, and
    /// the walker casts again; nothing is charged while refused.
    #[test]
    fn a_rider_casts_no_job_skill() {
        let (_clock, mut world, _inbox) = a_cast();
        world.set_pc_skill_level(1, 1, 1);
        let before = sp_of(&world, 1);
        for level in [5, 25] {
            let horse = world.pc_points_mut(1).unwrap().horse_mut();
            horse.set_level(level, 0);
            assert!(horse.start_riding(), "level {level} rides");
            assert!(!world.use_skill(Vid::new(1), 1, ME), "level {level}");
            assert_eq!(sp_of(&world, 1), before, "level {level}");
            let _stopped = world.pc_points_mut(1).unwrap().horse_mut().stop_riding();
        }
        assert!(world.use_skill(Vid::new(1), 1, ME));
        assert_eq!(sp_of(&world, 1), before - 45);
    }

    /// The compute gates (`ComputeSkill`, `G/char_skill.cpp:2445-2478`, and its siblings): a
    /// walker computes its job rows and no horse row; a rider off a grade-3 horse computes
    /// nothing but MUYEONG; the grade-3 rider computes only horse rows; a morph computes
    /// nothing, MUYEONG included.
    #[test]
    fn the_rider_and_the_morph_compute_what_they_may() {
        let (_clock, mut world, _inbox) = a_cast();
        let me = Vid::new(1);
        let job = (1, 0);
        let horse_row = (137, SKILL_TYPE_HORSE);
        let muyeong = (SKILL_MUYEONG, 0);
        let nothing =
            |world: &GameState, (vnum, kind): (u32, u8)| world.computes_nothing(me, vnum, kind);
        assert!(!nothing(&world, job) && nothing(&world, horse_row));
        let horse = world.pc_points_mut(1).unwrap().horse_mut();
        horse.set_level(5, 0);
        assert!(horse.start_riding());
        assert!(nothing(&world, job) && nothing(&world, horse_row));
        assert!(!nothing(&world, muyeong), "MUYEONG minds only the morph");
        world.pc_points_mut(1).unwrap().horse_mut().set_level(25, 0);
        assert!(nothing(&world, job) && !nothing(&world, horse_row));
        let _stopped = world.pc_points_mut(1).unwrap().horse_mut().stop_riding();
        assert!(world.pc_points_mut(1).unwrap().set_polymorph(101, false));
        assert!(nothing(&world, job) && nothing(&world, muyeong));
    }

    /// The horse-summon skill (`G/char_skill.cpp:2933-2944`): unlearnt it fails; learnt
    /// it answers whether the caster has a horse level and charges nothing.
    #[test]
    fn the_horse_summon_skill_names_the_horse() {
        let (_clock, mut world, mut inbox) = a_cast();
        assert!(!world.use_skill(Vid::new(1), SKILL_HORSE_SUMMON, 0));
        world.set_pc_skill_level(1, SKILL_HORSE_SUMMON, 1);
        let _ = std::iter::from_fn(|| inbox.try_recv().ok()).count();
        for (level, line) in [(0, HORSE_SUMMON_NONE), (25, HORSE_SUMMON_THERE)] {
            world
                .pc_points_mut(1)
                .unwrap()
                .horse_mut()
                .set_level(level, 0);
            let _ = std::iter::from_fn(|| inbox.try_recv().ok()).count();
            let before = sp_of(&world, 1);
            assert!(world.use_skill(Vid::new(1), SKILL_HORSE_SUMMON, 0));
            assert_eq!(sp_of(&world, 1), before);
            let heard: Vec<_> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
            assert!(
                heard.iter().any(|sent| sent.ends_with(line)),
                "level {level}: {heard:?}"
            );
        }
    }

    /// The combo toggle chats and stamps no cooldown: level-1 122 flips the
    /// index to 1 with `combo 1`, a second cast flips it back with `combo 0`,
    /// and no SP is charged and no stamp is held.
    #[test]
    fn the_combo_toggle_chats_and_stamps_nothing() {
        let (_clock, mut world, mut inbox) = a_cast();
        world.set_pc_skill_level(1, SKILL_COMBO, 1);
        let before = sp_of(&world, 1);
        assert!(world.use_skill(Vid::new(1), SKILL_COMBO, 0));
        assert_eq!(world.pc_skills.get(&1).unwrap().combo_index, 1);
        assert_eq!(sp_of(&world, 1), before);
        assert!(!world
            .pc_skills
            .get(&1)
            .unwrap()
            .uses
            .contains_key(&SKILL_COMBO));
        let frames: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert_eq!(texts(&frames), [b"combo 1".to_vec()]);
        assert!(world.use_skill(Vid::new(1), SKILL_COMBO, 0));
        assert_eq!(world.pc_skills.get(&1).unwrap().combo_index, 0);
        assert_eq!(sp_of(&world, 1), before);
        let frames: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert_eq!(texts(&frames), [b"combo 0".to_vec()]);
    }

    /// A level-0 combo refuses: the level gate (`G/char_skill.cpp:2963-2964`) sits
    /// before the toggle, so the cast chats nothing and answers false.
    #[test]
    fn a_level_zero_combo_refuses() {
        let (_clock, mut world, mut inbox) = a_cast();
        assert!(!world.use_skill(Vid::new(1), SKILL_COMBO, 0));
        assert!(inbox.try_recv().is_err(), "nothing is told");
    }

    /// The charge's first cast dashes: level-1 5 on the caster charges the SP,
    /// stamps the cooldown, holds the DASH (kind 5, `MOV_SPEED +150`, flag 32),
    /// and neither changes the caster's HP nor touches the dog.
    #[test]
    fn a_first_charge_cast_dashes() {
        let (_clock, mut world, mut inbox) = a_cast();
        world.set_pc_skill_level(1, SKILL_TANHWAN, 1);
        let before = sp_of(&world, 1);
        let hp_before = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .hp();
        let dog_before = world.npc_by_vid(ME).unwrap().hp;
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        assert!(world.use_skill(Vid::new(1), SKILL_TANHWAN, Vid::new(1).raw()));
        // `60+120*k`, level-1 `k = 5/100`.
        assert_eq!(sp_of(&world, 1), before - 66);
        let stamp = world
            .pc_skills
            .get(&1)
            .unwrap()
            .uses
            .get(&SKILL_TANHWAN)
            .unwrap();
        assert!(stamp.used);
        assert!(world.has_tanhwan_dash(Vid::new(1)));
        let dashed = world
            .affect_events
            .get(&Vid::new(1))
            .unwrap()
            .affects
            .iter()
            .find(|affect| affect.kind == SKILL_TANHWAN)
            .expect("the dash");
        assert_eq!(dashed.flag, AFF_TANHWAN_DASH);
        assert_eq!(
            dashed.apply_on,
            u8::try_from(point::POINT_MOV_SPEED).unwrap()
        );
        assert_eq!(dashed.value, 150);
        let hp_after = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .hp();
        assert_eq!(hp_after, hp_before);
        assert_eq!(world.npc_by_vid(ME).unwrap().hp, dog_before);
    }

    /// The charge's second cast strikes: with the DASH held, casting 5 on the
    /// dog computes eagerly (the dog loses HP), clears the DASH, charges no
    /// further SP, and stamps no skill time (the term gate still reads the
    /// first cast's stamp).
    #[test]
    fn a_second_charge_cast_strikes_and_clears_the_dash() {
        let (_clock, mut world, mut inbox) = a_cast();
        world.set_pc_skill_level(1, SKILL_TANHWAN, 1);
        assert!(world.use_skill(Vid::new(1), SKILL_TANHWAN, Vid::new(1).raw()));
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let sp_dashed = sp_of(&world, 1);
        let dog_before = world.npc_by_vid(ME).unwrap().hp;
        let last_skill = world.pc_skills.get(&1).unwrap().last_skill;
        assert!(world.use_skill(Vid::new(1), SKILL_TANHWAN, ME));
        assert!(world.npc_by_vid(ME).unwrap().hp < dog_before);
        assert!(!world.has_tanhwan_dash(Vid::new(1)));
        assert_eq!(sp_of(&world, 1), sp_dashed);
        assert_eq!(world.pc_skills.get(&1).unwrap().last_skill, last_skill);
        let main = world
            .pc_skills
            .get(&1)
            .unwrap()
            .uses
            .get(&SKILL_TANHWAN)
            .unwrap()
            .main_vid;
        assert_eq!(main, ME);
    }

    /// A second cast without the DASH recurses: the self-cast dashes (one SP
    /// charge), then the eager compute strikes and the DASH is gone at the end.
    #[test]
    fn a_dashless_second_cast_recurses_then_strikes() {
        let (_clock, mut world, mut inbox) = a_cast();
        world.set_pc_skill_level(1, SKILL_TANHWAN, 1);
        let before = sp_of(&world, 1);
        let dog_before = world.npc_by_vid(ME).unwrap().hp;
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        assert!(world.use_skill(Vid::new(1), SKILL_TANHWAN, ME));
        assert!(world.npc_by_vid(ME).unwrap().hp < dog_before);
        assert!(!world.has_tanhwan_dash(Vid::new(1)));
        assert_eq!(sp_of(&world, 1), before - 66);
    }

    /// An unlearned skill refuses: level 0 never reaches the SP charge.
    #[test]
    fn an_unlearned_skill_refuses() {
        let (_clock, mut world, mut inbox) = a_cast();
        let before = sp_of(&world, 1);
        assert!(!world.use_skill(Vid::new(1), 1, ME));
        assert_eq!(sp_of(&world, 1), before);
        assert!(inbox.try_recv().is_err());
    }

    /// A `CG_ATTACK` of a shoot-listed vnum is refused even after a cast stamps it:
    /// vnum 20 (`GEOMPUNG`) needs `CG_SHOOT`.
    #[test]
    fn a_shoot_listed_vnum_refuses_through_cg_attack() {
        let (_clock, mut world, mut inbox) = a_cast();
        // Vnum 20 sits in the warrior's group-2 list.
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 2;
        world.set_pc_skill_level(1, 20, 1);
        assert!(world.use_skill(Vid::new(1), 20, ME));
        let hp = world.npc_by_vid(ME).unwrap().hp;
        assert!(!world.skill_attack(Vid::new(1), 20, ME));
        assert_eq!(world.npc_by_vid(ME).unwrap().hp, hp);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        assert!(inbox.try_recv().is_err());
    }

    /// A vnum-1 cast lands MELEE damage on the dog: the hit points fall, the damage
    /// map holds a MELEE row, gold is not stolen (NORMAL-only), and the dog begins
    /// the fight back.
    #[test]
    fn a_skill_hit_lands_melee_damage_and_the_dog_fights_back() {
        let (_clock, mut world, _inbox) = a_cast();
        world.set_pc_skill_level(1, 1, 1);
        world.dice = world::character::Pcg32::new(7, 0);
        let before = world.npc_by_vid(ME).unwrap().hp;
        assert!(world.use_skill(Vid::new(1), 1, ME));
        assert!(world.skill_attack(Vid::new(1), 1, ME));
        let after = world.npc_by_vid(ME).unwrap().hp;
        assert!(after < before, "the dog took damage: {before} -> {after}");
        let row = world.npc_combat.get(&ME).unwrap().damage.get(&1).unwrap();
        assert_eq!(row.total, before - after);
        assert!(row.aggro > 0);
        assert!(world.minds.get(ME).is_some());
    }

    /// A PALBANG (2) cast under a learned Sword Spin Boost (236) grows the
    /// damage: the boost's `16*k` percent (`k = power(236's level) * 1 / 100`,
    /// the caster's own job/group row) lands on top of the funnelled amount.
    /// The trigger's own boost must be learned: a PALBANG without it, or any
    /// other vnum's boost, leaves the damage alone.
    #[test]
    fn a_learned_boost_grows_its_trigger_cast_and_nothing_else() {
        let (_clock, mut world, _inbox) = a_cast();
        world.set_pc_skill_level(1, 1, 1);
        world.set_pc_skill_level(1, 236, 1);
        let grown = world.skill_help_boost(Vid::new(1), 2, 1000);
        assert!(grown > 1000, "the boost grows PALBANG: {grown}");
        assert_eq!(world.skill_help_boost(Vid::new(1), 1, 1000), 1000);
        world.set_pc_skill_level(1, 236, 0);
        assert_eq!(world.skill_help_boost(Vid::new(1), 2, 1000), 1000);
    }

    /// Past 37 Pulses after the cast, the skill-term gate refuses the `CG_ATTACK`:
    /// the dog is whole.
    #[test]
    fn a_late_cg_attack_hits_the_skill_term_gate() {
        let (_clock, mut world, _inbox) = a_cast();
        world.set_pc_skill_level(1, 1, 1);
        assert!(world.use_skill(Vid::new(1), 1, ME));
        for pulse in P0 + 1..=P0 + 38 {
            world.process_pulse(pulse);
        }
        let hp = world.npc_by_vid(ME).unwrap().hp;
        assert!(!world.skill_attack(Vid::new(1), 1, ME));
        assert_eq!(world.npc_by_vid(ME).unwrap().hp, hp);
    }
    /// `CG_FLY_TARGETING` stores the main VID and relays it to everyone around but
    /// the shooter; `CG_ADD_FLY_TARGETING` appends. The shooter's own inbox stays
    /// silent. An unknown VID relays target 0 and stores nothing.
    #[test]
    fn fly_targets_store_and_relay_skipping_the_shooter() {
        let (_clock, mut world, mut inbox) = a_cast();
        let mut beta = enter(&mut world, 2, NEAR, 12_345);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        world.fly_target(Vid::new(1), true, ME, 0, 0);
        assert_eq!(world.pc_skills.get(&1).unwrap().fly_main, ME);
        let relay = beta.try_recv().expect("beta hears the relay");
        assert_eq!(relay[0], protocol::gc::HEADER_GC_FLY_TARGETING);
        assert_eq!(&relay[1..5], &1u32.to_le_bytes());
        assert_eq!(&relay[5..9], &ME.to_le_bytes());
        assert_eq!(&relay[9..13], &SPOT.0.to_le_bytes());
        assert!(inbox.try_recv().is_err(), "the shooter hears nothing");
        world.fly_target(Vid::new(1), false, ME, 0, 0);
        assert_eq!(world.pc_skills.get(&1).unwrap().fly_extra, vec![ME]);
        let add = beta.try_recv().expect("beta hears the add");
        assert_eq!(add[0], protocol::gc::HEADER_GC_ADD_FLY_TARGETING);
        world.fly_target(Vid::new(1), true, 999, 100, 200);
        assert_eq!(world.pc_skills.get(&1).unwrap().fly_main, ME);
        let unknown = beta.try_recv().expect("beta hears the unknown");
        assert_eq!(&unknown[5..9], &0u32.to_le_bytes());
        assert_eq!(&unknown[9..13], &100i32.to_le_bytes());
    }

    /// A plain bow shot (assassin, bow + arrow, group 0 so no SP charge) lands
    /// `NORMAL_RANGE` damage on the dog, consumes one arrow, and answers no gold.
    /// A warrior, and an assassin with no bow, refuse with the dog whole.
    #[test]
    fn the_plain_bow_shot_lands_and_the_refusals_hold() {
        use common::item_slots::{EWindows, INVENTORY_MAX_NUM};
        use gamedata::item_kind::WEAPON_ARROW;
        use protocol::item_pos::ItemPos;
        use world::item::Item;

        let clock = TestClock::default();
        clock.set(T0);
        let npc = a_fighter(ME, 101, BATTLE_TYPE_MELEE, (175, 2000), 0, SPOT, 10_000);
        let mut world = stand_field(&clock, vec![npc], open_cells(), true).with_pc_skills(dumps());
        let bow_vnum = world
            .protos
            .rows()
            .iter()
            .find(|proto| {
                proto.item_type == gamedata::item_kind::ITEM_WEAPON
                    && proto.sub_type == gamedata::item_kind::WEAPON_BOW
            })
            .unwrap()
            .vnum;
        let arrow_vnum = world
            .protos
            .rows()
            .iter()
            .find(|proto| {
                proto.item_type == gamedata::item_kind::ITEM_WEAPON
                    && proto.sub_type == WEAPON_ARROW
            })
            .unwrap()
            .vnum;
        let mut bow = Item::new(11, bow_vnum);
        bow.set_size(1).unwrap();
        let mut arrow = Item::new(12, arrow_vnum);
        arrow.set_size(1).unwrap();
        arrow.count = 10;
        let weapon_cell = INVENTORY_MAX_NUM + EWearPositions::Weapon as u16;
        let arrow_cell = INVENTORY_MAX_NUM + EWearPositions::Arrow as u16;
        let items = [
            (ItemPos::new(EWindows::Inventory as u8, weapon_cell), bow),
            (ItemPos::new(EWindows::Inventory as u8, arrow_cell), arrow),
        ];
        let (mut inbox, _shown) = enter_seeing_with(&mut world, PLACE, 1, NEAR, 12_345, &items);
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = JOB_ASSASSIN;
        world.process_pulse(P0);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        world.dice = world::character::Pcg32::new(7, 0);
        world.fly_target(Vid::new(1), true, ME, 0, 0);
        let before = world.npc_by_vid(ME).unwrap().hp;
        let answer = world.shoot(Vid::new(1), 0);
        let after = world.npc_by_vid(ME).unwrap().hp;
        assert!(
            after < before,
            "the dog took the arrow: {before} -> {after}"
        );
        assert_eq!(answer.gold, None);
        assert_eq!(
            answer.spent,
            vec![db::items::RowChange::Count { id: 12, count: 9 }],
            "the Transfer's spend"
        );
        let worn = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .items()
            .item_at(ItemPos::new(EWindows::Inventory as u8, arrow_cell))
            .unwrap();
        assert_eq!(worn.count, 9);
        assert_eq!(world.pc_skills.get(&1).unwrap().fly_main, 0);
        // A warrior refuses with the same bow.
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = 0;
        world.fly_target(Vid::new(1), true, ME, 0, 0);
        let hp = world.npc_by_vid(ME).unwrap().hp;
        world.shoot(Vid::new(1), 0);
        assert_eq!(world.npc_by_vid(ME).unwrap().hp, hp);
        // Race 5 (`RaceToJob` folds it to the assassin) shoots like job 1: the spend
        // proves the gate passed.
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = 5;
        world.fly_target(Vid::new(1), true, ME, 0, 0);
        let answer = world.shoot(Vid::new(1), 0);
        assert_eq!(
            answer.spent,
            vec![db::items::RowChange::Count { id: 12, count: 8 }],
            "race 5 spends the arrow"
        );
        let hp = world.npc_by_vid(ME).unwrap().hp;
        // An assassin with no bow refuses too.
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = JOB_ASSASSIN;
        let held = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .items()
            .item_at(ItemPos::new(EWindows::Inventory as u8, weapon_cell))
            .unwrap()
            .clone();
        world
            .characters
            .find_by_vid_mut(Vid::new(1))
            .unwrap()
            .items_mut()
            .remove(ItemPos::new(EWindows::Inventory as u8, weapon_cell), &held)
            .unwrap();
        world.fly_target(Vid::new(1), true, ME, 0, 0);
        world.shoot(Vid::new(1), 0);
        assert_eq!(world.npc_by_vid(ME).unwrap().hp, hp);
    }
    /// The last arrow of the stack: the shot empties it and the restack arm equips the
    /// first stack of the same vnum, answering the emptied stack's `Destroyed` and the
    /// replacement's `Moved` into the worn slot. With no spare stack the answer is empty
    /// and the slot keeps the quirk's 0-count stack.
    #[test]
    fn the_last_arrow_restacks_and_the_spend_survives() {
        use common::item_slots::{EWindows, INVENTORY_MAX_NUM};
        use gamedata::item_kind::WEAPON_ARROW;
        use protocol::item_pos::ItemPos;
        use world::item::Item;

        for spare in [true, false] {
            let clock = TestClock::default();
            clock.set(T0);
            let npc = a_fighter(ME, 101, BATTLE_TYPE_MELEE, (175, 2000), 0, SPOT, 10_000);
            let mut world =
                stand_field(&clock, vec![npc], open_cells(), true).with_pc_skills(dumps());
            let bow_vnum = world
                .protos
                .rows()
                .iter()
                .find(|proto| {
                    proto.item_type == gamedata::item_kind::ITEM_WEAPON
                        && proto.sub_type == gamedata::item_kind::WEAPON_BOW
                })
                .unwrap()
                .vnum;
            let arrow_vnum = world
                .protos
                .rows()
                .iter()
                .find(|proto| {
                    proto.item_type == gamedata::item_kind::ITEM_WEAPON
                        && proto.sub_type == WEAPON_ARROW
                })
                .unwrap()
                .vnum;
            let mut bow = Item::new(11, bow_vnum);
            bow.set_size(1).unwrap();
            let mut worn = Item::new(12, arrow_vnum);
            worn.set_size(1).unwrap();
            worn.count = 1;
            let weapon_cell = INVENTORY_MAX_NUM + EWearPositions::Weapon as u16;
            let arrow_cell = INVENTORY_MAX_NUM + EWearPositions::Arrow as u16;
            let mut loaded = vec![
                (ItemPos::new(EWindows::Inventory as u8, weapon_cell), bow),
                (ItemPos::new(EWindows::Inventory as u8, arrow_cell), worn),
            ];
            if spare {
                let mut rest = Item::new(13, arrow_vnum);
                rest.set_size(1).unwrap();
                rest.count = 7;
                loaded.push((ItemPos::new(EWindows::Inventory as u8, 0), rest));
            }
            let (mut inbox, _shown) =
                enter_seeing_with(&mut world, PLACE, 1, NEAR, 12_345, &loaded);
            world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = JOB_ASSASSIN;
            world.process_pulse(P0);
            std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
            world.dice = world::character::Pcg32::new(7, 0);
            world.fly_target(Vid::new(1), true, ME, 0, 0);
            let answer = world.shoot(Vid::new(1), 0);
            let slot = world
                .characters
                .find_by_vid(Vid::new(1))
                .unwrap()
                .items()
                .item_at(ItemPos::new(EWindows::Inventory as u8, arrow_cell))
                .unwrap()
                .clone();
            if spare {
                assert_eq!(slot.id, 13, "the spare stack is worn");
                assert_eq!(slot.count, 7);
                assert_eq!(
                    answer.spent,
                    vec![
                        db::items::RowChange::Destroyed { id: 12 },
                        db::items::RowChange::Moved {
                            id: 13,
                            window_type: EWindows::Equipment as u8,
                            pos: u32::from(EWearPositions::Arrow as u16),
                        },
                    ],
                    "the Transfer's restack"
                );
            } else {
                assert_eq!(slot.id, 12, "the quirk's stack stays worn");
                assert_eq!(slot.count, 0);
                assert!(answer.spent.is_empty(), "no row stores a 0 count");
            }
        }
    }
    /// Vnum 47 (`KWANKYEOK`) needs its arrow: with bow + arrow the `CG_SHOOT` lands
    /// RANGE damage through the shoot arm; without the arrow it refuses. Vnum 20
    /// (`GEOMPUNG`) needs none: its shoot arm lands MELEE-pipe damage unarmed.
    #[test]
    fn an_arrow_skill_needs_its_arrow_a_melee_skill_needs_none() {
        use common::item_slots::{EWindows, INVENTORY_MAX_NUM};
        use gamedata::item_kind::WEAPON_ARROW;
        use protocol::item_pos::ItemPos;
        use world::item::Item;

        let clock = TestClock::default();
        clock.set(T0);
        let npc = a_fighter(ME, 101, BATTLE_TYPE_MELEE, (175, 2000), 0, SPOT, 10_000);
        let mut world = stand_field(&clock, vec![npc], open_cells(), true).with_pc_skills(dumps());
        let bow_vnum = world
            .protos
            .rows()
            .iter()
            .find(|proto| {
                proto.item_type == gamedata::item_kind::ITEM_WEAPON
                    && proto.sub_type == gamedata::item_kind::WEAPON_BOW
            })
            .unwrap()
            .vnum;
        let arrow_vnum = world
            .protos
            .rows()
            .iter()
            .find(|proto| {
                proto.item_type == gamedata::item_kind::ITEM_WEAPON
                    && proto.sub_type == WEAPON_ARROW
            })
            .unwrap()
            .vnum;
        let mut bow = Item::new(11, bow_vnum);
        bow.set_size(1).unwrap();
        let mut arrow = Item::new(12, arrow_vnum);
        arrow.set_size(1).unwrap();
        arrow.count = 10;
        let weapon_cell = INVENTORY_MAX_NUM + EWearPositions::Weapon as u16;
        let arrow_cell = INVENTORY_MAX_NUM + EWearPositions::Arrow as u16;
        let items = [
            (ItemPos::new(EWindows::Inventory as u8, weapon_cell), bow),
            (ItemPos::new(EWindows::Inventory as u8, arrow_cell), arrow),
        ];
        let (mut inbox, _shown) = enter_seeing_with(&mut world, PLACE, 1, NEAR, 12_345, &items);
        // Assassin group 2: vnum 47 sits in its list.
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = JOB_ASSASSIN;
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 2;
        world.process_pulse(P0);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        world.set_pc_skill_level(1, 47, 1);
        world.dice = world::character::Pcg32::new(7, 0);
        assert!(world.use_skill(Vid::new(1), 47, ME));
        world.fly_target(Vid::new(1), true, ME, 0, 0);
        let before = world.npc_by_vid(ME).unwrap().hp;
        let answer = world.shoot(Vid::new(1), 47);
        assert_eq!(
            answer.spent,
            vec![db::items::RowChange::Count { id: 12, count: 9 }],
            "the skill's arrow spend"
        );
        let after = world.npc_by_vid(ME).unwrap().hp;
        assert!(
            after < before,
            "47 lands with its arrow: {before} -> {after}"
        );
        let worn = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .items()
            .item_at(ItemPos::new(EWindows::Inventory as u8, arrow_cell))
            .unwrap();
        assert_eq!(worn.count, 9);
        let row = world.npc_combat.get(&ME).unwrap().damage.get(&1).unwrap();
        assert!(row.aggro > 0);
        // Without the arrow the skill refuses (the cooldown is spent, so re-stamp).
        let held = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .items()
            .item_at(ItemPos::new(EWindows::Inventory as u8, arrow_cell))
            .unwrap()
            .clone();
        world
            .characters
            .find_by_vid_mut(Vid::new(1))
            .unwrap()
            .items_mut()
            .remove(ItemPos::new(EWindows::Inventory as u8, arrow_cell), &held)
            .unwrap();
        for pulse in P0 + 1..=P0 + 300 {
            world.process_pulse(pulse);
        }
        assert!(world.use_skill(Vid::new(1), 47, ME));
        world.fly_target(Vid::new(1), true, ME, 0, 0);
        let hp = world.npc_by_vid(ME).unwrap().hp;
        world.shoot(Vid::new(1), 47);
        assert_eq!(world.npc_by_vid(ME).unwrap().hp, hp);
    }
    /// A bow and arrows `use_item`-equipped from the bag spend on vnum 47
    /// (`KWANKYEOK`): the live 3c path equips by use, not by direct placement.
    #[test]
    fn a_use_equipped_bow_spends_its_arrow_on_47() {
        use common::item_slots::{EWindows, INVENTORY_MAX_NUM};
        use gamedata::item_kind::WEAPON_ARROW;
        use protocol::item_pos::ItemPos;
        use world::item::Item;

        let clock = TestClock::default();
        clock.set(T0);
        let npc = a_fighter(ME, 101, BATTLE_TYPE_MELEE, (175, 2000), 0, SPOT, 10_000);
        let mut world = stand_field(&clock, vec![npc], open_cells(), true).with_pc_skills(dumps());
        let bow_vnum = world
            .protos
            .rows()
            .iter()
            .find(|proto| {
                proto.item_type == gamedata::item_kind::ITEM_WEAPON
                    && proto.sub_type == gamedata::item_kind::WEAPON_BOW
            })
            .unwrap()
            .vnum;
        let arrow_vnum = world
            .protos
            .rows()
            .iter()
            .find(|proto| {
                proto.item_type == gamedata::item_kind::ITEM_WEAPON
                    && proto.sub_type == WEAPON_ARROW
            })
            .unwrap()
            .vnum;
        let mut bow = Item::new(11, bow_vnum);
        bow.set_size(1).unwrap();
        let mut arrow = Item::new(12, arrow_vnum);
        arrow.set_size(1).unwrap();
        arrow.count = 10;
        let items = [
            (ItemPos::new(EWindows::Inventory as u8, 0), bow),
            (ItemPos::new(EWindows::Inventory as u8, 1), arrow),
        ];
        let (mut inbox, _shown) = enter_seeing_with(&mut world, PLACE, 1, NEAR, 12_345, &items);
        world
            .characters
            .find_by_vid_mut(Vid::new(1))
            .unwrap()
            .items_and_points_mut()
            .1
            .unwrap()
            .set_race(1);
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = JOB_ASSASSIN;
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 2;
        world.process_pulse(P0);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        world.set_pc_skill_level(1, 47, 1);
        let mover = world.own_mover(Vid::new(1)).expect("the body stands");
        let account = crate::game_loop_messages::QuestAccount::default();
        world
            .use_item(
                Vid::new(1),
                ItemPos::new(EWindows::Inventory as u8, 0),
                mover,
                &account,
            )
            .expect("the bow wears");
        let mover = world.own_mover(Vid::new(1)).expect("the body stands");
        world
            .use_item(
                Vid::new(1),
                ItemPos::new(EWindows::Inventory as u8, 1),
                mover,
                &account,
            )
            .expect("the arrows wear");
        let arrow_cell = INVENTORY_MAX_NUM + EWearPositions::Arrow as u16;
        let worn = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .items()
            .item_at(ItemPos::new(EWindows::Inventory as u8, arrow_cell))
            .expect("the arrows sit in wear")
            .clone();
        assert_eq!(worn.count, 10);
        world.dice = world::character::Pcg32::new(7, 0);
        assert!(world.use_skill(Vid::new(1), 47, ME));
        world.fly_target(Vid::new(1), true, ME, 0, 0);
        let answer = world.shoot(Vid::new(1), 47);
        assert_eq!(
            answer.spent,
            vec![db::items::RowChange::Count { id: 12, count: 9 }],
            "the use-equipped arrows spend"
        );
    }

    /// Vnum 20 (`GEOMPUNG`) is a SPLASH MELEE row: one `CG_SHOOT` hits the centred
    /// dog and a neighbour 100 east (splash 200), and skips a third 500 east.
    #[test]
    fn a_splash_cast_hits_two_dogs_and_skips_a_far_third() {
        let clock = TestClock::default();
        clock.set(T0);
        let centre = a_fighter(ME, 101, BATTLE_TYPE_MELEE, (175, 2000), 0, SPOT, 10_000);
        let near = a_fighter(
            ME + 1,
            101,
            BATTLE_TYPE_MELEE,
            (175, 2000),
            0,
            (SPOT.0 + 100, SPOT.1),
            10_000,
        );
        let far = a_fighter(
            ME + 2,
            101,
            BATTLE_TYPE_MELEE,
            (175, 2000),
            0,
            (SPOT.0 + 500, SPOT.1),
            10_000,
        );
        let mut world = stand_field(&clock, vec![centre, near, far], open_cells(), true)
            .with_pc_skills(dumps());
        let mut inbox = enter(&mut world, 1, NEAR, 12_345);
        // Warrior group 2: vnum 20 sits in its list.
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 2;
        world.process_pulse(P0);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        world.set_pc_skill_level(1, 20, 1);
        world.dice = world::character::Pcg32::new(7, 0);
        assert!(world.use_skill(Vid::new(1), 20, ME));
        world.fly_target(Vid::new(1), true, ME, 0, 0);
        world.shoot(Vid::new(1), 20);
        assert!(
            world.npc_by_vid(ME).unwrap().hp < 10_000,
            "the centred dog took the splash"
        );
        assert!(
            world.npc_by_vid(ME + 1).unwrap().hp < 10_000,
            "the near dog took the splash"
        );
        assert_eq!(
            world.npc_by_vid(ME + 2).unwrap().hp,
            10_000,
            "the far dog stands whole"
        );
    }

    /// Vnum 62 (`YONGKWON`) is SELFONLY + SPLASH: the walk centres on the caster, so
    /// a dog 100 east of the player (300 west of the named victim) takes the hit
    /// while a dog past the 500 rim stands whole.
    #[test]
    fn a_selfonly_walk_centres_on_the_caster() {
        let clock = TestClock::default();
        clock.set(T0);
        // The named victim, 100 east of the caster's spot; the walk ignores it.
        let named = a_fighter(ME, 101, BATTLE_TYPE_MELEE, (175, 2000), 0, SPOT, 10_000);
        // 100 east of the caster (NEAR): inside the 500 rim around the caster.
        let close = a_fighter(
            ME + 1,
            101,
            BATTLE_TYPE_MELEE,
            (175, 2000),
            0,
            (NEAR.0 + 100, NEAR.1),
            10_000,
        );
        // 600 east of the caster: past the rim.
        let far = a_fighter(
            ME + 2,
            101,
            BATTLE_TYPE_MELEE,
            (175, 2000),
            0,
            (NEAR.0 + 600, NEAR.1),
            10_000,
        );
        let mut world = stand_field(&clock, vec![named, close, far], open_cells(), true)
            .with_pc_skills(dumps());
        let mut inbox = enter(&mut world, 1, NEAR, 12_345);
        // Surah group 1: vnum 62 sits in its list.
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = 2;
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 1;
        world.process_pulse(P0);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        world.set_pc_skill_level(1, 62, 1);
        world.dice = world::character::Pcg32::new(7, 0);
        assert!(world.use_skill(Vid::new(1), 62, ME));
        // Vnum 62 refuses `CG_ATTACK` (`CheckSkillHitCount`), so the walk runs through
        // `CG_SHOOT`'s `compute_skill` (the dispatch arm is the chain shape — vnum 62
        // has no shoot arm, so this drives `compute_skill` directly).
        world.compute_skill(Vid::new(1), 62, ME);
        assert!(
            world.npc_by_vid(ME + 1).unwrap().hp < 10_000,
            "the dog by the caster took the splash"
        );
        assert_eq!(
            world.npc_by_vid(ME + 2).unwrap().hp,
            10_000,
            "the far dog stands whole"
        );
    }

    /// Vnum 20 hosts CRUSH: the centred dog slides 200 east (away from the caster
    /// standing 100 west).
    #[test]
    fn crush_slides_the_victim() {
        let clock = TestClock::default();
        clock.set(T0);
        let centre = a_fighter(ME, 101, BATTLE_TYPE_MELEE, (175, 2000), 0, SPOT, 10_000);
        let mut world =
            stand_field(&clock, vec![centre], open_cells(), true).with_pc_skills(dumps());
        let mut inbox = enter(&mut world, 1, NEAR, 12_345);
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 2;
        world.process_pulse(P0);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        world.set_pc_skill_level(1, 20, 1);
        world.dice = world::character::Pcg32::new(7, 0);
        assert!(world.use_skill(Vid::new(1), 20, ME));
        world.fly_target(Vid::new(1), true, ME, 0, 0);
        world.shoot(Vid::new(1), 20);
        let slid = world.npc_by_vid(ME).unwrap();
        assert!(
            slid.x > SPOT.0,
            "the dog slid east: {} -> {}",
            SPOT.0,
            slid.x
        );
        assert_eq!(slid.y, SPOT.1);
    }

    /// Vnum 92 (`YONGBI`) runs `OnMove(true)` only: the shoot stamps the caster's
    /// move time and the dog stands whole.
    #[test]
    fn yongbi_stamps_the_move_and_hits_nothing() {
        let (_clock, mut world, _inbox) = a_cast();
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = 3;
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 1;
        world.set_pc_skill_level(1, 92, 1);
        assert!(world.use_skill(Vid::new(1), 92, ME));
        world.fly_target(Vid::new(1), true, ME, 0, 0);
        let hp = world.npc_by_vid(ME).unwrap().hp;
        world.shoot(Vid::new(1), 92);
        assert_eq!(world.npc_by_vid(ME).unwrap().hp, hp);
        assert!(world
            .bodies
            .get(&Vid::new(1))
            .unwrap()
            .last_attack
            .is_some());
    }

    /// Vnum 92 (`SEONGSU`) is a MAGIC-attr no-SPLASH row: one `CG_ATTACK` lands
    /// through the MAGIC pipe (the `RESIST_MAGIC` `#else` arm), with MAGIC aggro.
    #[test]
    fn a_magic_cast_lands_through_the_magic_pipe() {
        let (_clock, mut world, _inbox) = a_cast();
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = 3;
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 1;
        world.set_pc_skill_level(1, 92, 1);
        world.dice = world::character::Pcg32::new(7, 0);
        assert!(world.use_skill(Vid::new(1), 92, ME));
        let before = world.npc_by_vid(ME).unwrap().hp;
        assert!(world.skill_attack(Vid::new(1), 92, ME));
        let after = world.npc_by_vid(ME).unwrap().hp;
        assert!(after < before, "92 lands MAGIC: {before} -> {after}");
        let row = world.npc_combat.get(&ME).unwrap().damage.get(&1).unwrap();
        assert!(row.aggro > 0);
    }
    /// `/skillup 1` at group 1 with a skill point climbs to 1, spends the
    /// point, and sends byte 76 with slot 1 learned; a second up climbs to 2.
    #[test]
    fn a_skill_up_climbs_spends_and_sends_byte_76() {
        use protocol::gc::HEADER_GC_SKILL_LEVEL_NEW;
        let (_clock, mut world, mut inbox) = a_cast();
        world.change_pc_point(Vid::new(1), point::POINT_SKILL, 2, false);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        assert_eq!(world.skill_up(Vid::new(1), b"1"), Some((1, 1)));
        assert_eq!(world.pc_skill_level(1, 1), 1);
        let spent = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .get_point(point::POINT_SKILL);
        assert_eq!(spent, 1);
        let frames: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert!(frames
            .iter()
            .any(|frame| frame[0] == HEADER_GC_SKILL_LEVEL_NEW));
        let burst = frames
            .iter()
            .find(|frame| frame[0] == HEADER_GC_SKILL_LEVEL_NEW)
            .unwrap();
        // Slot 1: master 0, level 1 (6 bytes a slot, 1 header byte).
        assert_eq!(burst[1 + 6], 0);
        assert_eq!(burst[1 + 7], 1);
        assert_eq!(world.skill_up(Vid::new(1), b"1"), Some((1, 2)));
        assert_eq!(world.pc_skill_level(1, 1), 2);
    }

    /// A learned ward climbs by point while its family stands empty, and refuses
    /// once a sibling is learned: 221 at 1 climbs to 2, but with 222 learned
    /// the `SkillCanUp` sibling gate refuses and spends nothing.
    #[test]
    fn a_ward_climbs_alone_and_refuses_beside_a_sibling() {
        let (_clock, mut world, mut inbox) = a_cast();
        world.change_pc_point(Vid::new(1), point::POINT_SKILL, 2, false);
        world.set_pc_skill_level(1, 221, 1);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        assert_eq!(world.skill_up(Vid::new(1), b"221"), Some((221, 2)));
        world.set_pc_skill_level(1, 222, 1);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        assert_eq!(world.skill_up(Vid::new(1), b"221"), None);
        assert_eq!(world.pc_skill_level(1, 221), 2);
        let left = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .get_point(point::POINT_SKILL);
        assert_eq!(left, 1);
    }

    /// A learned boost grows its trigger's landed cast: PALBANG (2) on the dog
    /// with 236 learned deals strictly more than the same cast without it —
    /// the functor's help arm read the caster's boost. Both casts land (the
    /// dog's hit points fall), so the arm only multiplies, never refuses.
    #[test]
    fn a_boosted_cast_lands_harder_than_an_unboosted_one() {
        let plain = {
            let (_clock, mut world, _inbox) = a_cast();
            world.set_pc_skill_level(1, 2, 1);
            world.dice = world::character::Pcg32::new(7, 0);
            assert!(world.use_skill(Vid::new(1), 2, ME));
            let before = world.npc_by_vid(ME).unwrap().hp;
            assert!(world.skill_attack(Vid::new(1), 2, ME));
            before - world.npc_by_vid(ME).unwrap().hp
        };
        let (_clock, mut world, _inbox) = a_cast();
        world.set_pc_skill_level(1, 2, 1);
        // 236 at 40: power 135, so `k = 1.35` and `16*k = 21.6` — a fifth more
        // damage, past any rounding. (At level 1 the percent rounds to 0.)
        world.set_pc_skill_level(1, 236, 40);
        world.dice = world::character::Pcg32::new(7, 0);
        assert!(world.use_skill(Vid::new(1), 2, ME));
        let before = world.npc_by_vid(ME).unwrap().hp;
        assert!(world.skill_attack(Vid::new(1), 2, ME));
        let boosted = before - world.npc_by_vid(ME).unwrap().hp;
        assert!(plain > 0, "the plain cast lands");
        assert!(
            boosted > plain,
            "the boost grows the cast: {plain} -> {boosted}"
        );
    }

    /// The refusals hold: group 0, no point, a wrong-job vnum, an empty arg,
    /// and a non-digit arg all refuse silently with nothing spent and nothing
    /// sent.
    #[test]
    fn a_skill_up_refuses_silently() {
        let (_clock, mut world, mut inbox) = a_cast();
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 0;
        world.change_pc_point(Vid::new(1), point::POINT_SKILL, 1, false);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        assert_eq!(world.skill_up(Vid::new(1), b"1"), None);
        assert_eq!(world.pc_skill_level(1, 1), 0);
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 1;
        // No point left: the grant above was never spent, so take it back.
        world.change_pc_point(Vid::new(1), point::POINT_SKILL, -1, false);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        assert_eq!(world.skill_up(Vid::new(1), b"1"), None);
        // Wrong job: 31 is the assassin's.
        world.change_pc_point(Vid::new(1), point::POINT_SKILL, 1, false);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        assert_eq!(world.skill_up(Vid::new(1), b"31"), None);
        assert_eq!(world.skill_up(Vid::new(1), b""), None);
        assert_eq!(world.skill_up(Vid::new(1), b"abc"), None);
        let left = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .get_point(point::POINT_SKILL);
        assert_eq!(left, 1);
        assert!(inbox.try_recv().is_err());
    }

    /// A morphed caller raising a learnable vnum hears `[LS;521]` and nothing
    /// moves; a vnum the dispatch arms never reach (250: no job learns it and
    /// the else-switch skips it) stays silent, with the point unspent either way.
    #[test]
    fn a_morphed_skill_up_talks_only_when_the_arms_reach() {
        let (_clock, mut world, mut inbox) = a_cast();
        world.set_polymorph(Vid::new(1), 101, false);
        world.change_pc_point(Vid::new(1), point::POINT_SKILL, 1, false);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        assert_eq!(world.skill_up(Vid::new(1), b"1"), None);
        assert_eq!(world.pc_skill_level(1, 1), 0);
        let mut frames = Vec::new();
        while let Ok(frame) = inbox.try_recv() {
            frames.push(frame);
        }
        assert_eq!(frames.len(), 1, "one refusal: {frames:?}");
        let line = &frames[0];
        let size = usize::from(u16::from_le_bytes([line[1], line[2]]));
        assert_eq!((line[0], size, line.len()), (4, line.len(), line.len()));
        assert_eq!(&line[10..], b"[LS;521]");
        assert_eq!(world.skill_up(Vid::new(1), b"250"), None);
        assert!(inbox.try_recv().is_err(), "an unreached vnum stays silent");
        let left = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .get_point(point::POINT_SKILL);
        assert_eq!(left, 1, "nothing spent");
    }

    /// `/skillup 3x` ups 3 (`strtoul` stops at `x`); `/skillup 999999999999`
    /// wraps mod 2^32 and refuses as an unknown row.
    #[test]
    fn a_skill_up_parses_like_strtoul() {
        let (_clock, mut world, mut inbox) = a_cast();
        world.change_pc_point(Vid::new(1), point::POINT_SKILL, 2, false);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        assert_eq!(world.skill_up(Vid::new(1), b"3x"), Some((3, 1)));
        assert_eq!(world.skill_up(Vid::new(1), b"999999999999"), None);
        // Only the first up spent.
        let left = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .get_point(point::POINT_SKILL);
        assert_eq!(left, 1);
    }

    /// `master_of` climbs the ladder: 0-19 NORMAL, 20-29 MASTER, 30-39 GRAND,
    /// 40 PERFECT.
    #[test]
    fn the_master_ladder_has_four_rungs() {
        assert_eq!(master_of(0), SKILL_NORMAL);
        assert_eq!(master_of(19), SKILL_NORMAL);
        assert_eq!(master_of(20), SKILL_MASTER);
        assert_eq!(master_of(29), SKILL_MASTER);
        assert_eq!(master_of(30), SKILL_GRAND_MASTER);
        assert_eq!(master_of(39), SKILL_GRAND_MASTER);
        assert_eq!(master_of(40), SKILL_PERFECT_MASTER);
    }
    /// Casting 3 lands the buff: `ATT_SPEED` up 2 (`50*0.05`), the JEONGWIHON
    /// flag (bit 14) set, a second affect for the move-speed point; casting
    /// 3 again toggles off with no SP charged and the flag cleared.
    #[test]
    fn a_buff_lands_and_toggles_off_free() {
        let (_clock, mut world, mut inbox) = a_cast();
        world.set_pc_skill_level(1, 3, 1);
        let att_before = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .get_point(point::POINT_ATT_SPEED);
        let sp_before = sp_of(&world, 1);
        assert!(world.use_skill(Vid::new(1), 3, ME));
        let att_after = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .get_point(point::POINT_ATT_SPEED);
        assert_eq!(att_after, att_before + 2);
        assert_eq!(world.affect_flags_of(Vid::new(1))[0] & (1 << 14), 1 << 14);
        assert_eq!(
            world.affect_events.get(&Vid::new(1)).unwrap().affects.len(),
            2
        );
        assert!(sp_of(&world, 1) < sp_before);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let sp_charged = sp_of(&world, 1);
        assert!(world.use_skill(Vid::new(1), 3, ME));
        assert_eq!(sp_of(&world, 1), sp_charged);
        assert_eq!(world.affect_flags_of(Vid::new(1))[0] & (1 << 14), 0);
        let att_off = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .get_point(point::POINT_ATT_SPEED);
        assert_eq!(att_off, att_before);
    }

    /// Casting 4 lands the exact amount: `(100+6+10*3)*0.05 = 6` `ATT_GRADE`
    /// with the `GEOMGYEONG` flag (bit 15) and one affect row.
    #[test]
    fn a_buff_lands_its_poly_amount() {
        let (_clock, mut world, _inbox) = a_cast();
        world.set_pc_skill_level(1, 4, 1);
        let att_before = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .get_point(point::POINT_ATT_GRADE);
        assert!(world.use_skill(Vid::new(1), 4, ME));
        let att_after = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .get_point(point::POINT_ATT_GRADE);
        assert_eq!(att_after, att_before + 6);
        assert_eq!(world.affect_flags_of(Vid::new(1))[0] & (1 << 15), 1 << 15);
        assert_eq!(
            world.affect_events.get(&Vid::new(1)).unwrap().affects.len(),
            1
        );
    }

    /// The cooling asymmetry: 64's re-cast refuses before the charge (SP
    /// untouched); 62's re-cast refuses after it (SP charged again).
    #[test]
    fn terror_refuses_before_the_charge_others_after() {
        let (_clock, mut world, _inbox) = a_cast();
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = 2;
        world.set_pc_skill_level(1, 64, 1);
        assert!(world.use_skill(Vid::new(1), 64, ME));
        let sp_charged = sp_of(&world, 1);
        assert!(!world.use_skill(Vid::new(1), 64, ME));
        assert_eq!(sp_of(&world, 1), sp_charged);

        let (_clock, mut world, _inbox) = a_cast();
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = 2;
        world.set_pc_skill_level(1, 62, 1);
        assert!(world.use_skill(Vid::new(1), 62, ME));
        let sp_charged = sp_of(&world, 1);
        assert!(!world.use_skill(Vid::new(1), 62, ME));
        assert!(sp_of(&world, 1) < sp_charged);
    }

    /// 109 heals its target: a wounded player gains `200+7*10+(30*3+600)*k`
    /// with TYPE7 `k = 5/100`, i.e. 304, capped at its maximum.
    #[test]
    fn the_heal_lands_on_its_player_target() {
        let (_clock, mut world, _inbox) = a_cast();
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = 3;
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 2;
        world.set_pc_skill_level(1, 109, 1);
        let max_hp = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .max_hp();
        assert!(max_hp > 304, "fixture maximum holds the heal: {max_hp}");
        world.change_pc_point(Vid::new(1), point::POINT_HP, -500, false);
        let before = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .hp();
        // 109 is not SELFONLY: its victim is the target, so a player target takes
        // the heal (a monster victim waits — see `compute_skill_on`).
        assert!(world.use_skill(Vid::new(1), 109, 1));
        let after = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .hp();
        assert_eq!(after - before, 304);
    }
    /// 109 heals a second player, not the caster: the wounded Beta gains the
    /// 304, and Alpha's own pool stays (the victim-maxima come from Beta).
    #[test]
    fn the_heal_lands_on_a_second_player() {
        let (_clock, mut world, _inbox) = a_cast();
        let _beta = enter(&mut world, 2, NEAR, 12_345);
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = 3;
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 2;
        world.set_pc_skill_level(1, 109, 1);
        world.change_pc_point(Vid::new(2), point::POINT_HP, -500, false);
        let beta_before = world
            .characters
            .find_by_vid(Vid::new(2))
            .unwrap()
            .points()
            .unwrap()
            .hp();
        let alpha_before = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .hp();
        assert!(world.use_skill(Vid::new(1), 109, 2));
        let beta_after = world
            .characters
            .find_by_vid(Vid::new(2))
            .unwrap()
            .points()
            .unwrap()
            .hp();
        let alpha_after = world
            .characters
            .find_by_vid(Vid::new(1))
            .unwrap()
            .points()
            .unwrap()
            .hp();
        assert_eq!(beta_after - beta_before, 304);
        assert_eq!(alpha_after, alpha_before);
    }

    /// The grandmaster cost lands: 49 at level 30 (a group-2 assassin) charges
    /// the grand-add poly `30+40*0.82 = 62`, and the stamp's grand bit sets.
    #[test]
    fn the_grandmaster_cast_charges_the_grand_add() {
        let (_clock, mut world, _inbox) = a_cast();
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.job = 1;
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 2;
        world.set_pc_skill_level(1, 49, 30);
        let before = sp_of(&world, 1);
        assert!(world.use_skill(Vid::new(1), 49, ME));
        assert_eq!(before - sp_of(&world, 1), 62);
        let stamp = world.pc_skills.get(&1).unwrap().uses.get(&49).unwrap();
        assert!(stamp.grand);
    }
    /// A book and the exp for it in the player's hands: `vnum` at cell 0, `exp` toward
    /// the next level, the `a_cast` field otherwise. The mover is the player's own.
    fn a_reader(vnum: u32, exp: i64) -> (GameState, UnboundedReceiver<Vec<u8>>) {
        let clock = TestClock::default();
        clock.set(T0);
        let npc = a_fighter(ME, 101, BATTLE_TYPE_MELEE, (175, 2000), 0, SPOT, 10_000);
        let mut book = world::item::Item::new(11, vnum);
        book.set_size(1).expect("a positive footprint");
        let cell =
            protocol::item_pos::ItemPos::new(common::item_slots::EWindows::Inventory as u8, 0);
        let mut world = stand_field(&clock, vec![npc], open_cells(), true).with_pc_skills(dumps());
        let (tx, mut inbox) = tokio::sync::mpsc::unbounded_channel();
        world
            .enter_world_with_items(
                "",
                Vid::new(1),
                1,
                "P1",
                &[(cell, book)],
                crate::client_registry::ClientOutbox::new(tx),
            )
            .expect("the player enters");
        world
            .characters
            .find_by_vid_mut(Vid::new(1))
            .expect("the player is in the world")
            .set_points(Some(crate::game_state::fixtures::points_at(
                10, 12_345, exp,
            )));
        let card = crate::loading_phase::PcCard {
            name: String::from("P1"),
            job: 0,
            empire: 1,
            level: 10,
            conqueror_level: 0,
            language: 0,
            pk_mode: crate::loading_phase::PK_MODE_PROTECT,
            skill_group: 0,
            alignment: 0,
            voice: 0,
            premium: 0,
            premium_time: 0,
        };
        world.place_body(
            Vid::new(1),
            crate::game_loop_messages::EnterPlace {
                channel: crate::game_state::fixtures::PLACE.0,
                map: crate::game_state::fixtures::PLACE.1,
                x: NEAR.0,
                y: NEAR.1,
                z: 0,
            },
            card,
        );
        world.process_pulse(P0);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        (world, inbox)
    }

    /// The chat texts of `frames`, decoded: the `[LS;...]` keys survive because the
    /// fixture locale holds no table (`find` answers the key itself).
    fn texts(frames: &[Vec<u8>]) -> Vec<Vec<u8>> {
        frames
            .iter()
            .map(|frame| GcChat::decode(frame).expect("a chat frame").text)
            .collect()
    }

    /// The leadership ladder reads through `use_item`: 50301 (values 0/20, pct 0) trains
    /// 121 from 0 to 1, the book is gone, and the store half carries slot, level and stamp.
    /// Seed 14's first `number(1, 100)` is 97, past the 65 % train roll (`14 -> [97, ...]`).
    #[test]
    fn a_book_read_climbs_through_use_item_and_consumes() {
        let (mut world, _inbox) = a_reader(50301, 25_000);
        world.dice = world::character::Pcg32::new(14, 0);
        let mover = world.own_mover(Vid::new(1)).expect("the body stands");
        let cell =
            protocol::item_pos::ItemPos::new(common::item_slots::EWindows::Inventory as u8, 0);
        let used = world
            .use_item(
                Vid::new(1),
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the read runs");
        assert_eq!(used.kind, world::character::MoveKind::Used);
        assert_eq!(world.pc_skill_level(1, SKILL_LEADERSHIP), 1);
        assert!(
            world
                .characters
                .find_by_vid(Vid::new(1))
                .unwrap()
                .items()
                .item_at(cell)
                .is_none(),
            "the book is consumed"
        );
        let stamp = world.pc_skills.get(&1).unwrap().next_read[SKILL_LEADERSHIP as usize];
        assert_eq!(
            used.climbed,
            Some((121, 1, i32::from_ne_bytes(stamp.to_ne_bytes())))
        );
        assert_eq!(
            world
                .characters
                .find_by_vid(Vid::new(1))
                .unwrap()
                .points()
                .unwrap()
                .exp(),
            5_000,
            "the training spent the 20k"
        );
    }

    /// Combo's level gate refuses with 295 and keeps the book: combo 0 below 30.
    #[test]
    fn a_gated_book_refuses_and_keeps_the_book() {
        let (mut world, mut inbox) = a_reader(50304, 25_000);
        let mover = world.own_mover(Vid::new(1)).expect("the body stands");
        let cell =
            protocol::item_pos::ItemPos::new(common::item_slots::EWindows::Inventory as u8, 0);
        let used = world
            .use_item(
                Vid::new(1),
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the step answers");
        assert!(used.changes.is_empty(), "nothing was consumed");
        assert!(
            world
                .characters
                .find_by_vid(Vid::new(1))
                .unwrap()
                .items()
                .item_at(cell)
                .is_some(),
            "the book stays"
        );
        let frames: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert_eq!(
            texts(&frames),
            [b"[LS;295]".to_vec()],
            "the combo gate talks 295"
        );
    }

    /// A morphed reader opening the `ITEM_SKILLBOOK` 50401 hears `[LS;1041]`
    /// (`G/char_item.cpp:3282-3288`): the book stays in the cell and nothing climbs.
    /// The gate runs before the read's own, so the morphed read never trains.
    #[test]
    fn a_morphed_reader_hears_1041_from_a_skillbook_and_keeps_it() {
        let (mut world, mut inbox) = a_reader(50401, 25_000);
        world.set_polymorph(Vid::new(1), 101, false);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let mover = world.own_mover(Vid::new(1)).expect("the body stands");
        let cell =
            protocol::item_pos::ItemPos::new(common::item_slots::EWindows::Inventory as u8, 0);
        let _ = world.use_item(
            Vid::new(1),
            cell,
            mover,
            &crate::game_loop_messages::QuestAccount::default(),
        );
        let frames: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert_eq!(
            texts(&frames),
            [b"[LS;1041]".to_vec()],
            "the skillbook refuses: {frames:?}"
        );
    }

    /// A morphed reader opening 50301 hears `[LS;521]`, and opening 50304 hears
    /// `[LS;1041]`; the book stays in the cell and nothing climbs. The two basic
    /// arms refuse before their ladder gates, so the morphed read never trains.
    #[test]
    fn a_morphed_reader_hears_the_book_refusal_and_keeps_the_book() {
        for (vnum, notice) in [
            (50301, b"[LS;521]".as_slice()),
            (50304, b"[LS;1041]".as_slice()),
        ] {
            let (mut world, mut inbox) = a_reader(vnum, 25_000);
            world.set_polymorph(Vid::new(1), 101, false);
            std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
            let mover = world.own_mover(Vid::new(1)).expect("the body stands");
            let cell =
                protocol::item_pos::ItemPos::new(common::item_slots::EWindows::Inventory as u8, 0);
            let _ = world.use_item(
                Vid::new(1),
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            );
            let frames: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
            assert_eq!(
                texts(&frames),
                [notice.to_vec()],
                "{vnum} refuses: {frames:?}"
            );
            assert_eq!(
                world.pc_skill_level(1, SKILL_LEADERSHIP),
                0,
                "{vnum} climbs nothing"
            );
            assert!(
                world
                    .characters
                    .find_by_vid(Vid::new(1))
                    .unwrap()
                    .items()
                    .item_at(cell)
                    .is_some(),
                "{vnum} keeps the book"
            );
        }
    }

    /// The language empire gate refuses with 328: 50311 teaches 126, and the reader is
    /// empire 1 (`126 - 126 + 1 == 1`).
    #[test]
    fn a_book_of_the_reader_s_own_tongue_refuses() {
        let (mut world, mut inbox) = a_reader(50311, 25_000);
        let mover = world.own_mover(Vid::new(1)).expect("the body stands");
        let cell =
            protocol::item_pos::ItemPos::new(common::item_slots::EWindows::Inventory as u8, 0);
        let used = world
            .use_item(
                Vid::new(1),
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the step answers");
        assert!(used.changes.is_empty(), "nothing was consumed");
        let frames: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert_eq!(
            texts(&frames),
            [b"[LS;328]".to_vec()],
            "the empire gate talks 328"
        );
    }

    /// The horse book raises `POINT_HORSE_SKILL`: a level-50 reader, 50060 at 50%,
    /// seed 7 rolls 50.
    #[test]
    fn a_horse_book_raises_the_horse_point() {
        let (mut world, _inbox) = a_reader(50060, 25_000);
        world
            .characters
            .find_by_vid_mut(Vid::new(1))
            .unwrap()
            .set_points(Some(crate::game_state::fixtures::points_at(
                50, 12_345, 25_000,
            )));
        world.dice = world::character::Pcg32::new(7, 0);
        let mover = world.own_mover(Vid::new(1)).expect("the body stands");
        let cell =
            protocol::item_pos::ItemPos::new(common::item_slots::EWindows::Inventory as u8, 0);
        let used = world
            .use_item(
                Vid::new(1),
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the read runs");
        assert_eq!(used.kind, world::character::MoveKind::Used);
        assert_eq!(
            world
                .characters
                .find_by_vid(Vid::new(1))
                .unwrap()
                .points()
                .unwrap()
                .get_point(common::point_slot::POINT_HORSE_SKILL),
            1
        );
        assert!(used.climbed.is_none(), "the horse arm climbs no slot");
        assert!(
            world.pc_skills.get(&1).unwrap().next_read[SKILL_HORSE as usize] > 0,
            "success stamps the read time"
        );
    }

    /// A stamped read refuses with the wait ladder and keeps the book: the second read
    /// of 50301 lands 18-30 h out, past the ladder's last rung (985/986).
    #[test]
    fn a_stamped_read_refuses_with_the_wait_ladder() {
        let (mut world, mut inbox) = a_reader(50301, 50_000);
        world.dice = world::character::Pcg32::new(14, 0);
        let mover = world.own_mover(Vid::new(1)).expect("the body stands");
        let cell =
            protocol::item_pos::ItemPos::new(common::item_slots::EWindows::Inventory as u8, 0);
        let _ = world
            .use_item(
                Vid::new(1),
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the first read runs");
        let mut book = world::item::Item::new(12, 50301);
        book.set_size(1).expect("a positive footprint");
        world
            .characters
            .find_by_vid_mut(Vid::new(1))
            .unwrap()
            .items_mut()
            .set(cell, &book)
            .expect("a second book is held");
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let used = world
            .use_item(
                Vid::new(1),
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the step answers");
        assert!(used.changes.is_empty(), "nothing was consumed");
        let frames: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert_eq!(
            texts(&frames),
            [b"[LS;985]".to_vec(), b"[LS;986]".to_vec()],
            "the wait ladder's last rung talks"
        );
    }

    /// Build a [`Game`] session for the reader at 1 and run one GRAND read of `vnum`
    /// at count `total`: whether it climbed, the records it queued, and the climbs.
    /// The live borrows split like `run_quests` does.
    /// The GRAND helper's reader, its descriptor view, its job card and its level.
    fn grand_card(world: &GameState) -> (Vid, crate::item_move::Mover, (u8, u8), u8) {
        let reader = Vid::new(1);
        let mover = world.own_mover(reader).expect("the body stands");
        let card = world
            .bodies
            .get(&reader)
            .map_or((0, 0), |b| (b.card.job, b.card.skill_group));
        let pc_level = world
            .characters
            .find_by_vid(reader)
            .ok()
            .and_then(|character| character.points())
            .map_or(0, world::character::Points::level);
        (reader, mover, card, pc_level)
    }

    /// The session's world borrows: the characters, locale, dice, skill states,
    /// affect events, skill tables and bodies.
    type GrandParts<'w> = (
        &'w mut world::character::CharacterManager,
        &'w gamedata::locale_string::LocaleStrings,
        &'w mut world::character::Pcg32,
        &'w mut std::collections::HashMap<u32, PcSkillState>,
        &'w mut std::collections::HashMap<Vid, super::super::affect::AffectEvent>,
        &'w gamedata::pc_skill_data::PcSkills,
        &'w std::collections::HashMap<Vid, super::super::motion::Body>,
    );

    /// The session's world borrows, destructured from the world.
    fn grand_parts(world: &mut GameState) -> GrandParts<'_> {
        let GameState {
            characters,
            locale,
            dice,
            pc_skills,
            affect_events,
            pc_skill_tables,
            bodies,
            ..
        } = world;
        (
            characters,
            locale,
            dice,
            pc_skills,
            affect_events,
            pc_skill_tables,
            bodies,
        )
    }

    fn grand_read(
        world: &mut GameState,
        vnum: u32,
        total: i32,
    ) -> (bool, super::super::quests::QuestStepOutcome) {
        let (reader, mover, card, pc_level) = grand_card(world);
        let (characters, locale, dice, pc_skills, affect_events, pc_skill_tables, bodies) =
            grand_parts(world);
        let session = super::super::quests::Session {
            privs: super::super::quests::priv_shadow_default(),
            map_index: 0,
            war_map: 0,
            dungeon: 0,
            dungeon_flags: std::collections::BTreeMap::new(),
            queues: super::super::quests::SessionQueues::default(),
            takes: Vec::new(),
            level: pc_level,
            npcs: None,
            protos: &gamedata::mob_proto::MobProtos::default(),
            names: &gamedata::mob_locale_names::MobNamesByLanguage::default(),
            items: &gamedata::item_proto::ItemProtos::default(),
            item_names: &gamedata::mob_locale_names::ItemNamesByLanguage::default(),
            locale,
            mover,
            tables: pc_skill_tables,
            dice,
            reader,
            card,
            pc_level,
            caller: None,
            gold: 0,
            empire: 0,
            char_name: Vec::new(),
            position: (0, 0, 0, 0),
            leadership: 0,
            guild_id: 0,
            is_guild_master: false,
            slots: pc_skills.entry(reader.raw()).or_default(),
            affects: affect_events.get_mut(&reader),
            alignment: bodies.get(&reader).map_or(0, |body| body.card.alignment),
            shown_alignment: bodies.get(&reader).map_or(0, |body| {
                body.shown_alignment.unwrap_or(body.card.alignment)
            }),
            horse_name: Vec::new(),
            name_rules: crate::select_phase::NameRules::default(),
            alignment_changes: Vec::new(),
            gold_changes: Vec::new(),
            hides: Vec::new(),
            points: characters
                .find_by_vid_mut(reader)
                .ok()
                .and_then(|character| character.items_and_points_mut().1),
            climbs: Vec::new(),
            guild_ops: Vec::new(),
            observes: Vec::new(),
            test_server: false,
            pcs: Vec::new(),
            online: std::collections::HashMap::new(),
            guilds: super::super::guild::GuildShadow::default(),
            records: Vec::new(),
            block_mode: None,
            pid: 0,
            targets: &mut super::super::quest_target::QuestTargets::default(),
            pulse: 0,
            giver: None,
            item_rows: Vec::new(),
            laid: Vec::new(),
            gates: super::super::quests::WarpGates::armed(),
            conqueror_level: 0,
            party: super::super::quests::PartyFlags::default(),
            party_leader: None,
            party_member_pids: Vec::new(),
            party_near_count: 0,
            blocked: Vec::new(),
            switched: false,
            confirm_records: Vec::new(),
            confirm_timeouts: Vec::new(),
            rank: crate::game_state::rank_global::RankStep::default(),
            account_pids: Vec::new(),
            account_id: 0,
            login: String::new(),
            empire_changes: 0,
            okay_ranks: (Vec::new(), Vec::new()),
            empire_moves: Vec::new(),
            party_flags: std::collections::HashMap::new(),
            party_sets: Vec::new(),
            channel: 1,
            warps: Vec::new(),
            drops: Vec::new(),
            villages: 0,
            conquerors: 0,
            sash_opens: Vec::new(),
            changelooks: 0,
            minings: Vec::new(),
            horse_ops: Vec::new(),
            ds_gives: 0,
            ds_refines: 0,
            ds_attrs: 0,
            windows: super::super::quests::WindowFlags::default(),
            tail: super::super::quests::SessionTail::default(),
        };
        grand_outcome(session, vnum, total)
    }

    /// The read's answer: whether it climbed, and the store rows the climb queues.
    fn grand_outcome(
        mut session: super::super::quests::Session<'_>,
        vnum: u32,
        total: i32,
    ) -> (bool, super::super::quests::QuestStepOutcome) {
        use quest::manager::Game;
        let climbed = session.learn_grand_master_skill(vnum, total);
        let (records, climbs) = (session.records, session.climbs);
        (
            climbed,
            (
                records,
                climbs,
                Vec::new(),
                Vec::new(),
                None,
                false,
                Vec::new(),
                None,
            ),
        )
    }

    /// The GRAND read climbs past its max: vnum 1 at 30, the count already at 6 (max 5
    /// at index 0), so the roll cannot fail; the tail is 954/955/956, the climb is
    /// queued for the store, and the stamp is 8-12 h out.
    #[test]
    fn a_grand_read_past_its_max_always_climbs() {
        let (mut world, mut inbox) = a_reader(50301, 25_000);
        world.bodies.get_mut(&Vid::new(1)).unwrap().card.skill_group = 1;
        world.set_pc_skill_level(1, 1, 30);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let (climbed, (records, climbs, _, _, _, _, _, _)) = grand_read(&mut world, 1, 6);
        assert!(climbed);
        assert_eq!(world.pc_skill_level(1, 1), 31);
        assert_eq!(climbs.len(), 1, "the climb is queued for the store");
        assert_eq!((climbs[0].0, climbs[0].1), (1, 31));
        // Byte 4 only: the climb and the stamp each send the skill list (76) first.
        let chats: Vec<Vec<u8>> = records
            .into_iter()
            .filter(|frame| frame.first() == Some(&4))
            .collect();
        assert_eq!(
            texts(&chats),
            [
                b"[LS;954]".to_vec(),
                b"[LS;955]".to_vec(),
                b"[LS;956]".to_vec()
            ],
            "the climb tail talks"
        );
        let stamp = world.pc_skills.get(&1).unwrap().next_read[1];
        let now = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map_or(0, |since| {
                u32::try_from(since.as_secs()).unwrap_or(u32::MAX)
            });
        assert!(
            (28800..=43200).contains(&stamp.saturating_sub(now)),
            "the stamp is 8-12 h out"
        );
    }

    /// A type-0 GRAND read refuses with 949: 121 is typed 0.
    #[test]
    fn a_typeless_grand_read_refuses() {
        let (mut world, mut inbox) = a_reader(50301, 25_000);
        world.set_pc_skill_level(1, SKILL_LEADERSHIP, 30);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let (climbed, (records, climbs, _, _, _, _, _, _)) =
            grand_read(&mut world, SKILL_LEADERSHIP, 1);
        assert!(!climbed);
        assert!(climbs.is_empty(), "no climb, no store");
        assert_eq!(texts(&records), [b"[LS;949]".to_vec()]);
    }

    /// A 164 climb to 20 refreshes the monster-bonus passive (`10 * k` at the skill's
    /// power) while the stone and boss passives stay 0; a 165 climb then fills the
    /// stone one without touching the monster one. (At level 1 the power is 5, so the
    /// poly reads 0.5 and narrows to 0; 20 reads 50 and fills 5.)
    #[test]
    fn new_passive_ups_refresh_their_own_bonus() {
        let (_clock, mut world, _inbox) = a_cast();
        let me = Vid::new(1);
        world.set_pc_skill_level(1, SKILL_MONSTER_BONUS, 20);
        world.refresh_passive_bonus(me, SKILL_MONSTER_BONUS);
        let passive = world.pc_points_mut(1).unwrap().passive_bonuses();
        assert!(passive.monster > 0, "the monster bonus fills");
        assert_eq!(passive.stone, 0, "the stone bonus stays");
        assert_eq!(passive.boss, 0, "the boss bonus stays");
        let monster = passive.monster;
        world.set_pc_skill_level(1, SKILL_STONE_BONUS, 20);
        world.refresh_passive_bonus(me, SKILL_STONE_BONUS);
        let passive = world.pc_points_mut(1).unwrap().passive_bonuses();
        assert!(passive.stone > 0, "the stone bonus fills");
        assert_eq!(passive.monster, monster, "the monster bonus keeps");
        // An unknown vnum refreshes nothing.
        world.refresh_passive_bonus(me, 200);
    }

    /// `/cooltime` sets the flag and a flagged cast charges twice with no
    /// stamp row: legacy's stamp block is inside the disable flag's `if`.
    #[test]
    fn a_cooltime_cast_charges_twice_and_stamps_nothing() {
        let (_clock, mut world, _inbox) = a_cast();
        world.set_pc_skill_level(1, 1, 1);
        world.disable_cooltime(Vid::new(1));
        let before = sp_of(&world, 1);
        assert!(world.use_skill(Vid::new(1), 1, ME));
        assert_eq!(sp_of(&world, 1), before - 45);
        assert!(
            !world.pc_skills.get(&1).unwrap().uses.contains_key(&1),
            "no stamp row under the flag"
        );
        assert!(world.use_skill(Vid::new(1), 1, ME));
        assert_eq!(sp_of(&world, 1), before - 90);
    }
    /// A stunned drinker uses a `USE_CLEAR` cure: one of the stack goes and the stun
    /// goes with it (`G/char_item.cpp:5539-5551` through `RemoveBadAffect`).
    #[test]
    fn a_cure_strips_the_bad_affect_and_uses_one_up() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, _inbox) = a_cast();
        let me = Vid::new(1);
        world.add_pc_affect(
            me,
            super::super::affect::Affect::buff(crate::loading_phase::AFFECT_STUN, 0, 0, 0, 100, 0),
            false,
        );
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut cure = Item::new(7, 27_124);
        cure.set_size(1).expect("a positive footprint");
        cure.count = 2;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &cure)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        let cured = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the cure lands");
        assert_eq!(cured.kind, MoveKind::Cleared);
        let left = world
            .affect_events
            .get(&me)
            .map_or(0, |event| event.affects.len());
        assert_eq!(left, 0, "the strip took the stun");
        let count = world
            .characters()
            .find_by_vid(me)
            .expect("the caster is online")
            .items()
            .item(7)
            .expect("one of two is kept")
            .count;
        assert_eq!(count, 1, "one of the stack goes");
    }
    /// A drinker uses a `USE_INVISIBILITY` cloak: one of the stack goes and the 300 s
    /// invisibility lands (`G/char_item.cpp:5553-5577`).
    #[test]
    fn a_cloak_cloaks_for_300_seconds_and_uses_one_up() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, _inbox) = a_cast();
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut cloak = Item::new(7, 27_877);
        cloak.set_size(1).expect("a positive footprint");
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &cloak)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        let cloaked = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the cloak lands");
        assert_eq!(cloaked.kind, MoveKind::Cloaked);
        let held = world
            .affect_events
            .get(&me)
            .map_or_default(|event| event.affects.clone());
        assert_eq!(held.len(), 1, "the cloak lands one affect");
        assert_eq!(held[0].kind, crate::loading_phase::AFFECT_INVISIBILITY);
        assert_eq!(held[0].remaining, 300, "the cloak lasts 300 s");
        assert!(
            world
                .characters()
                .find_by_vid(me)
                .expect("the caster is online")
                .items()
                .item(7)
                .is_none(),
            "the single cloak goes"
        );
    }

    /// A second mirror use within ten minutes is refused with the wait line, the
    /// item kept; a use after the cooldown stamps again (`G/char_item.cpp:5555-5572`).
    #[test]
    fn a_mirror_refuses_within_ten_minutes_and_stamps_after() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, mut inbox) = a_cast();
        // The real locale's quests: the mirror's cooldown is a quest flag.
        let locale_dir = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
            .join("../../legacy/gamedata/locale/europe");
        let manager =
            quest::manager::Manager::load(&locale_dir).unwrap_or_else(|error| panic!("{error}"));
        world.quests = Some(super::super::quests::Quests::new(
            manager,
            std::sync::Arc::default(),
            gamedata::mob_locale_names::MobNamesByLanguage::default(),
        ));
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut mirror = Item::new(7, 70_026);
        mirror.set_size(1).expect("a positive footprint");
        mirror.count = 3;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &mirror)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        let first = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the first mirror lands");
        assert_eq!(first.kind, MoveKind::Cloaked);
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let second = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the refusal is a step, not an error");
        assert_eq!(second.kind, MoveKind::Used, "the refusal consumes nothing");
        assert!(
            second.changes.is_empty(),
            "the refused mirror keeps its stack"
        );
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert!(
            heard.iter().any(|record| record
                .windows(MIRROR_WAIT_LINE.len())
                .any(|window| window == MIRROR_WAIT_LINE)),
            "the wait line lands: {heard:?}"
        );
    }

    /// A drinker uses a `USE_ABILITY_UP` potion: one of the stack goes and the
    /// apply's affect lands with value(2)'s value for value(1) seconds
    /// (`G/char_item.cpp:5780-5859`). The owner's 27053 is attack speed 10 for 600.
    #[test]
    fn an_ability_potion_lands_its_apply_and_uses_one_up() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, _inbox) = a_cast();
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut potion = Item::new(7, 27_053);
        potion.set_size(1).expect("a positive footprint");
        potion.count = 2;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &potion)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        let abled = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the potion lands");
        assert_eq!(abled.kind, MoveKind::Abled);
        let held = world
            .affect_events
            .get(&me)
            .map_or_default(|event| event.affects.clone());
        assert_eq!(held.len(), 1, "the potion lands one affect");
        assert_eq!(held[0].kind, crate::loading_phase::AFFECT_ATT_SPEED);
        assert_eq!(held[0].value, 10, "value(2) is the bonus");
        assert_eq!(held[0].remaining, 600, "value(1) is the duration");
        let count = world
            .characters()
            .find_by_vid(me)
            .expect("the caster is online")
            .items()
            .item(7)
            .expect("one of two is kept")
            .count;
        assert_eq!(count, 1, "one of the stack goes");
    }

    /// A second speed potion while the affect is held is refused with legacy's
    /// line, the item kept; the renewal affect refuses first with `[LS;99]`
    /// (`G/char_item.cpp:5783-5819`).
    #[test]
    fn a_held_speed_affect_refuses_the_second_potion() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, mut inbox) = a_cast();
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut potion = Item::new(7, 27_053);
        potion.set_size(1).expect("a positive footprint");
        potion.count = 2;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &potion)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the first potion lands");
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let second = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the refusal is a step, not an error");
        assert_eq!(second.kind, MoveKind::Used, "the refusal consumes nothing");
        assert!(
            second.changes.is_empty(),
            "the refused potion keeps its stack"
        );
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert!(
            heard.iter().any(|record| record
                .windows(ABILITY_ATT_REFUSAL.len())
                .any(|window| window == ABILITY_ATT_REFUSAL)),
            "the green line lands: {heard:?}"
        );
    }

    /// A drinker uses a 50801-50820 potion: one of the stack goes and 516 lands
    /// on the apply's point, not the plain affect (`G/char_item.cpp:3371-3521`).
    /// The owner's 50820 is attack speed 3 for 180.
    #[test]
    fn a_508xx_potion_lands_516_and_uses_one_up() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, _inbox) = a_cast();
        let me = Vid::new(1);
        // 50820 wants level 52.
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .set_points(Some(crate::game_state::fixtures::points_at(52, 12_345, 0)));
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut potion = Item::new(7, 50_820);
        potion.set_size(1).expect("a positive footprint");
        potion.count = 2;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &potion)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        let euro = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the potion lands");
        assert_eq!(euro.kind, MoveKind::EuroFree);
        let held = world
            .affect_events
            .get(&me)
            .map_or_default(|event| event.affects.clone());
        assert_eq!(held.len(), 1, "the potion lands one affect");
        assert_eq!(
            held[0].kind,
            crate::loading_phase::AFFECT_EXP_BONUS_EURO_FREE
        );
        assert_eq!(
            held[0].apply_on,
            u8::try_from(common::point_slot::POINT_ATT_SPEED).unwrap(),
            "value(0) 7 is attack speed"
        );
        assert_eq!(held[0].value, 3, "value(2) is the bonus");
        assert_eq!(held[0].remaining, 180, "value(1) is the duration");
        let count = world
            .characters()
            .find_by_vid(me)
            .expect("the caster is online")
            .items()
            .item(7)
            .expect("one of two is kept")
            .count;
        assert_eq!(count, 1, "one of the stack goes");
    }

    /// A drinker uses a main-switch `USE_AFFECT` item: one of the stack goes
    /// and value(0) lands on `aApplyInfo` of value(1) (`G/char_item.cpp:6833-6864`).
    /// The owner's 39010 is mall affect 510 on apply 7 (attack speed) for 10,
    /// 1800 s.
    #[test]
    fn a_timed_use_lands_value0_on_the_point_and_uses_one_up() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, _inbox) = a_cast();
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut timed = Item::new(7, 39_010);
        timed.set_size(1).expect("a positive footprint");
        timed.count = 2;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &timed)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        let landed = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the use lands");
        assert_eq!(landed.kind, MoveKind::Timed);
        let held = world
            .affect_events
            .get(&me)
            .map_or_default(|event| event.affects.clone());
        assert_eq!(held.len(), 1, "the use lands one affect");
        assert_eq!(held[0].kind, crate::loading_phase::AFFECT_MALL);
        assert_eq!(
            held[0].apply_on,
            u8::try_from(common::point_slot::POINT_ATT_SPEED).unwrap(),
            "value(1) 7 is attack speed"
        );
        assert_eq!(held[0].value, 10, "value(2) is the bonus");
        assert_eq!(held[0].remaining, 1800, "value(3) is the duration");
        let count = world
            .characters()
            .find_by_vid(me)
            .expect("the caster is online")
            .items()
            .item(7)
            .expect("one of two is kept")
            .count;
        assert_eq!(count, 1, "one of the stack goes");
    }

    /// A user uses the 72355 premium item: one of the stack goes, the 507 row
    /// lands on `POINT_NONE` with value(3)'s duration (`G/char.cpp:12714`), the
    /// held expiry becomes `duration + now` (`:12716`), and the moved step
    /// carries the account id and expiry for the store.
    #[test]
    fn a_shop_premium_use_lands_507_and_holds_the_expiry() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, _inbox) = a_cast();
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut premium = Item::new(7, 72_355);
        premium.set_size(1).expect("a positive footprint");
        premium.count = 2;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &premium)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        let account = crate::game_loop_messages::QuestAccount {
            id: 9,
            ..crate::game_loop_messages::QuestAccount::default()
        };
        let before = GameState::private_now();
        let landed = world
            .use_item(me, cell, mover, &account)
            .expect("the use lands");
        assert_eq!(landed.kind, MoveKind::ShopPremium);
        let held = world
            .affect_events
            .get(&me)
            .map_or_default(|event| event.affects.clone());
        assert_eq!(held.len(), 1, "the use lands one affect");
        assert_eq!(
            held[0].kind,
            crate::loading_phase::AFFECT_PREMIUM_PRIVATE_SHOP
        );
        assert_eq!(held[0].apply_on, 0, "the row lands on POINT_NONE");
        assert_eq!(held[0].remaining, 604_800, "value(3) is the duration");
        let expiry = world.shop_premium_expiry.get(&me).copied().unwrap_or(0);
        assert!(
            (before + 604_800..=before + 604_800 + 5).contains(&expiry),
            "the expiry is duration + now: {expiry}"
        );
        assert_eq!(landed.shop_premium, Some((9, expiry)));
        let count = world
            .characters()
            .find_by_vid(me)
            .expect("the caster is online")
            .items()
            .item(7)
            .expect("one of two is kept")
            .count;
        assert_eq!(count, 1, "one of the stack goes");
    }

    /// An 80003 use pays 500 000 yang: the gold climbs, the step carries the
    /// delta, and the `ChangeGold` record leads the answer
    /// (`LINGOURI_SURSA`, `G/char_item.cpp:3362-3365`).
    #[test]
    fn a_gold_bar_use_pays_its_yang_and_uses_one_up() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, _inbox) = a_cast();
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut bar = Item::new(7, 80_003);
        bar.set_size(1).expect("a positive footprint");
        bar.count = 2;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &bar)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        let held = world
            .characters()
            .find_by_vid(me)
            .expect("the caster is online")
            .gold();
        let landed = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the use lands");
        assert_eq!(landed.kind, MoveKind::Barred);
        assert_eq!(landed.gold, Some(500_000), "the step carries the gain");
        let left = world
            .characters()
            .find_by_vid(me)
            .expect("the caster is online")
            .gold();
        assert_eq!(left, held + 500_000, "the gold climbs");
        assert_eq!(landed.records.len(), 2, "the gold record and the update");
        let paid = protocol::gc_actors::GcCharacterGoldChange::decode(&landed.records[0])
            .expect("the gold record leads");
        assert_eq!(paid.dw_vid, me.raw());
        assert_eq!(paid.amount, 500_000);
        assert_eq!(paid.value, left);
        let count = world
            .characters()
            .find_by_vid(me)
            .expect("the caster is online")
            .items()
            .item(7)
            .expect("one of two is kept")
            .count;
        assert_eq!(count, 1, "one of the stack goes");
    }

    /// A Nog pocket lands its three rows: 302 on move speed with the potion flag,
    /// on the mall attack bonus and on the mall experience bonus — value(1..=3),
    /// each for value(0) s (`G/char_item.cpp:3803-3809`). The owner's 50216 runs
    /// 1800 s for 10, 5 and 10.
    #[test]
    fn a_nog_use_lands_three_rows_and_uses_one_up() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, _inbox) = a_cast();
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut pocket = Item::new(7, 50_216);
        pocket.set_size(1).expect("a positive footprint");
        pocket.count = 2;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &pocket)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        let landed = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the use lands");
        assert_eq!(landed.kind, MoveKind::Nogged);
        let held = world
            .affect_events
            .get(&me)
            .map_or_default(|event| event.affects.clone());
        assert_eq!(held.len(), 3, "the use lands three rows");
        let kind = crate::loading_phase::AFFECT_NOG_ABILITY;
        assert!(held.iter().all(|row| row.kind == kind));
        let by_point: Vec<(u8, i32)> = held.iter().map(|row| (row.apply_on, row.value)).collect();
        let mov = u8::try_from(common::point_slot::POINT_MOV_SPEED).expect("a point byte");
        let att = u8::try_from(common::point_slot::POINT_MALL_ATTBONUS).expect("a point byte");
        let exp = u8::try_from(common::point_slot::POINT_MALL_EXPBONUS).expect("a point byte");
        assert_eq!(by_point, [(mov, 10), (att, 5), (exp, 10)]);
        assert!(
            held.iter().all(|row| row.remaining == 1800),
            "each row runs value(0) s"
        );
        assert_eq!(
            held[0].flag,
            crate::loading_phase::AFF_MOV_SPEED_POTION,
            "the move row carries the potion flag"
        );
        assert_eq!(held[1].flag, 0);
        assert_eq!(held[2].flag, 0);
        let count = world
            .characters()
            .find_by_vid(me)
            .expect("the caster is online")
            .items()
            .item(7)
            .expect("one of two is kept")
            .count;
        assert_eq!(count, 1, "one of the stack goes");
    }

    /// A second Nog pocket while 302 is held is refused with `[LS;99]`, the
    /// pocket kept (`G/char_item.cpp:3798-3802`).
    #[test]
    fn a_held_302_row_refuses_the_second_pocket() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, mut inbox) = a_cast();
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut pocket = Item::new(7, 50_216);
        pocket.set_size(1).expect("a positive footprint");
        pocket.count = 2;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &pocket)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the first use lands");
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let second = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the refusal is a step, not an error");
        assert_eq!(second.kind, MoveKind::Used, "the refusal consumes nothing");
        assert!(
            second.changes.is_empty(),
            "the refused pocket keeps its stack"
        );
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert!(
            heard
                .iter()
                .any(|record| record.windows(7).any(|window| window == b"[LS;99]")),
            "the held line lands: {heard:?}"
        );
    }

    /// A second 507 use within 60 s of the max is refused with the
    /// recently-reached line, the item kept (`G/char.cpp:12704-12710`). The
    /// first 72355 land already maxes (value(3) is the week), so the second
    /// use refuses.
    #[test]
    fn a_near_max_premium_use_refuses_with_the_recent_line() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, mut inbox) = a_cast();
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut premium = Item::new(7, 72_355);
        premium.set_size(1).expect("a positive footprint");
        premium.count = 2;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &premium)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the first use lands");
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let second = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the refusal is a step, not an error");
        assert_eq!(second.kind, MoveKind::Used, "the refusal consumes nothing");
        assert!(
            second.changes.is_empty(),
            "the refused item keeps its stack"
        );
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert!(
            heard.iter().any(|record| record
                .windows(SHOP_PREMIUM_RECENT_LINE.len())
                .any(|window| window == SHOP_PREMIUM_RECENT_LINE)),
            "the recent line lands: {heard:?}"
        );
    }

    /// A gold bar used with the safebox open is refused with the Romanian
    /// window line, the bar kept (`LINGOURI_SURSA`, `G/char_item.cpp:3352-3356`).
    #[test]
    fn an_open_safebox_refuses_the_gold_bar() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, mut inbox) = a_cast();
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let bar = Item::new(7, 80_003);
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &bar)
            .expect("cell 0 is free");
        let (safebox, _skipped) = world::character::Safebox::open(
            protocol::gc_safebox::StoreWindow::Safebox,
            1,
            7,
            Vec::new(),
        );
        world
            .storages
            .entry(me)
            .or_default()
            .set_safebox_for_test(safebox);
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let refused = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the refusal is a step, not an error");
        assert_eq!(refused.kind, MoveKind::Used, "the refusal consumes nothing");
        assert!(
            refused.changes.is_empty(),
            "the refused bar keeps its stack"
        );
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert!(
            heard.iter().any(|record| record
                .windows(GOLD_BAR_WINDOWS_LINE.len())
                .any(|window| window == GOLD_BAR_WINDOWS_LINE)),
            "the window line lands: {heard:?}"
        );
    }

    /// A gold bar that would take the gold exactly to the cap is refused with the
    /// Romanian cap line, the bar kept (`GOLD_MAX_MAX - amount <= GetGold()`,
    /// `LINGOURI_SURSA`, `G/char_item.cpp:3357-3361`).
    #[test]
    fn a_full_purse_refuses_the_gold_bar() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, mut inbox) = a_cast();
        let me = Vid::new(1);
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let bar = Item::new(7, 80_003);
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &bar)
            .expect("cell 0 is free");
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .set_gold(world::character::GOLD_MAX_MAX - 500_000);
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let refused = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the refusal is a step, not an error");
        assert_eq!(refused.kind, MoveKind::Used, "the refusal consumes nothing");
        assert!(
            refused.changes.is_empty(),
            "the refused bar keeps its stack"
        );
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert!(
            heard.iter().any(|record| record
                .windows(GOLD_BAR_CAP_LINE.len())
                .any(|window| window == GOLD_BAR_CAP_LINE)),
            "the cap line lands: {heard:?}"
        );
    }

    /// A second 508xx use while its (516, point) row is held is refused with
    /// `[LS;99]`, the item kept (`G/char_item.cpp:3388-3392`).
    #[test]
    fn a_held_516_row_refuses_the_second_508xx() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, mut inbox) = a_cast();
        let me = Vid::new(1);
        // 50820 wants level 52.
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .set_points(Some(crate::game_state::fixtures::points_at(52, 12_345, 0)));
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut potion = Item::new(7, 50_820);
        potion.set_size(1).expect("a positive footprint");
        potion.count = 2;
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &potion)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the first potion lands");
        std::iter::from_fn(|| inbox.try_recv().ok()).for_each(drop);
        let second = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the refusal is a step, not an error");
        assert_eq!(second.kind, MoveKind::Used, "the refusal consumes nothing");
        assert!(
            second.changes.is_empty(),
            "the refused potion keeps its stack"
        );
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert!(
            heard.iter().any(|record| record
                .windows(ABILITY_RENEWAL_REFUSAL.len())
                .any(|window| window == ABILITY_RENEWAL_REFUSAL)),
            "the [LS;99] lands: {heard:?}"
        );
    }

    /// A held plain 201 does not refuse a 508xx use: the 508xx branch checks
    /// only its (516, point) row (`G/char_item.cpp:3388-3392`), never the main
    /// switch's renewal or potion affects.
    #[test]
    fn a_held_plain_201_does_not_refuse_a_508xx() {
        use common::item_slots::EWindows;
        use protocol::item_pos::ItemPos;
        use world::character::MoveKind;
        use world::item::Item;

        use crate::item_move::Mover;

        let (_clock, mut world, _inbox) = a_cast();
        let me = Vid::new(1);
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .set_points(Some(crate::game_state::fixtures::points_at(52, 12_345, 0)));
        // The plain 201, as the owner's 27053 lands it.
        world.add_pc_affect(
            me,
            super::super::affect::Affect::buff(
                crate::loading_phase::AFFECT_ATT_SPEED,
                common::point_slot::POINT_ATT_SPEED,
                10,
                crate::loading_phase::AFF_ATT_SPEED_POTION,
                600,
                0,
            ),
            true,
        );
        let cell = ItemPos::new(EWindows::Inventory as u8, 0);
        let mut potion = Item::new(7, 50_820);
        potion.set_size(1).expect("a positive footprint");
        world
            .characters
            .find_by_vid_mut(me)
            .expect("the caster is online")
            .items_mut()
            .set(cell, &potion)
            .expect("cell 0 is free");
        let mover = Mover {
            recently_fought: false,
            empire: 1,
            language: 0,
            pk_mode: 4,
            affect_flags: [0; 2],
            dead: false,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        let euro = world
            .use_item(
                me,
                cell,
                mover,
                &crate::game_loop_messages::QuestAccount::default(),
            )
            .expect("the 508xx lands beside the plain 201");
        assert_eq!(euro.kind, MoveKind::EuroFree);
        let held = world
            .affect_events
            .get(&me)
            .map_or_default(|event| event.affects.clone());
        assert_eq!(held.len(), 2, "both rows stand");
    }
}
