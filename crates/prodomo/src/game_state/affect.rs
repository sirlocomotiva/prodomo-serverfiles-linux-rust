//! The affect event of each character (`m_pkAffectEvent`, `G/char_affect.cpp:143-162`), and the
//! timed affects it counts down (`CHARACTER::AddAffect`, `CAffect`, `G/char_affect.cpp`).
//! The same event serves a non-player that holds timed affects: the countdown only, no
//! recovery and no stamina, and the neighbourhood learns through `UpdatePacket` alone.
//!
//! One event serves one character. Every 25 Pulses it runs the potion recovery, then the
//! stamina refill, then the countdown of each timed affect, and it runs again while any of
//! them is left. It stops when no affect is left, no recovery is left, and stamina is full
//! (`CHARACTER::StartAffectEvent` is started again by a later affect or potion).
//!
//! Legacy's stamina refill runs on the legacy clock, three seconds after the body stopped. The
//! Rewrite counts the same three seconds in Pulses, 75 of them, which the Divergence in
//! `docs/STATUS.md` records.
//!
//! Each change the event makes to the affect flags is sent to the character and to every
//! character that sees it, as `GC_CHARACTER_UPDATE` (`G/char.cpp:1315`).

use common::point_slot as point;
use common::vid::Vid;
use protocol::gc_inventory::HEADER_GC_SYNC_POSITION;
use protocol::gc_nested::{GcAffectAdd, GcAffectElement};
use protocol::gc_position::GcSyncPositionElement;
use protocol::gc_vid::{GcHeaderAndDwordAndByte, HEADER_GC_AFFECT_REMOVE};
use world::character::{is_recovering, update_recovery, Equipment};

use super::view::EntityKey;
use super::GameState;
use crate::item_move::Mover;
use crate::loading_phase::{
    point_changes, AFFECT_BLEND_POTION_FIRST, AFFECT_BLEND_POTION_LAST, AFFECT_BLOCK_CHAT,
    AFFECT_GUILD_BONUS_FIRST, AFFECT_GUILD_BONUS_LAST, AFFECT_INVISIBILITY,
    AFFECT_MULTI_FARM_PREMIUM, AFFECT_PICKUP_ENABLE, AFFECT_PLAYER_TOP_1, AFFECT_PLAYER_TOP_3,
    AFFECT_PREMIUM_END, AFFECT_PREMIUM_START, AFFECT_REVIVE_INVISIBLE, AFFECT_SUNGMA_END,
    AFFECT_SUNGMA_FIRST, AFFECT_WAR_FLAG, AFFECT_WORLD_BOSS_REWARD, AFF_GEOMGYEONG, AFF_GWIGUM,
    AFF_INVISIBILITY, AFF_REVIVE_INVISIBLE, AFF_STUN, INFINITE_AFFECT_DURATION,
    REVIVE_INVISIBLE_SECONDS,
};
use crate::save::PASSES_PER_SEC;

/// The Pulses a stopped body waits before the stamina refills: `3000` ms of legacy's clock at
/// 25 Pulses a second.
const STAMINA_REST_PULSES: u64 = 75;
/// `SKILL_GEOMKYUNG` (`G/skill.h:56`): 4, auto-incremented after `SKILL_JEONGWI` = 3. The
/// skill rows the aura strip takes off with the flag when no weapon is worn.
const SKILL_GEOMKYUNG: u32 = 4;
/// `SKILL_GWIGEOM` (`G/skill.h:91`): 63, auto-incremented after `SKILL_YONGKWON` = 62. The
/// skill rows the aura strip takes off with the flag when no weapon is worn.
const SKILL_GWIGEOM: u32 = 63;
/// The guild-skill band `ProcessAffect` strips outside a war (`G/skill.h:162`, `:172`):
/// 151-162.
const GUILD_SKILL_BAND: std::ops::RangeInclusive<u32> = 151..=162;

/// One timed affect of a character, as legacy's `CAffect` keeps it.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) struct Affect {
    /// The affect type, `wType`, such as [`AFFECT_REVIVE_INVISIBLE`].
    pub(super) kind: u32,
    /// `bApplyOn`: the point an affect applies to, 0 for none.
    pub(super) apply_on: u8,
    /// `lApplyValue`: what the affect added to its point, taken back when it ends.
    pub(super) value: i32,
    /// `dwFlag`, numbered from 1: the affect flag it sets, or 0 for none.
    pub(super) flag: u32,
    /// `lDuration`: in ticks, each tick taking one away until the affect ends at 0 or
    /// below; for a realtime affect ([`is_realtime_affect`]), the `time(0)` it ends at.
    pub(super) remaining: i32,
    /// `lSPCost`: the spell points each tick spends; under them the affect ends
    /// (`ProcessAffect`, `G/char_affect.cpp:410-416`).
    pub(super) sp_cost: i32,
}

impl Affect {
    /// `ReviveInvisible(5)`: `AddAffect(215, POINT_NONE, 0, flag 28, 5, 0, true)`.
    pub(super) const fn revive_invisible() -> Self {
        Self {
            kind: AFFECT_REVIVE_INVISIBLE,
            apply_on: 0,
            value: 0,
            flag: AFF_REVIVE_INVISIBLE,
            remaining: REVIVE_INVISIBLE_SECONDS,
            sp_cost: 0,
        }
    }

    /// A skill buff's affect: `AddAffect(vnum, on, amount, flag, dur, sp_cost)`
    /// (`G/char_skill.cpp:2361-2370`).
    pub(super) fn buff(
        kind: u32,
        on: usize,
        value: i32,
        flag: u32,
        dur: i32,
        sp_cost: i32,
    ) -> Self {
        Self {
            kind,
            apply_on: u8::try_from(on).unwrap_or(u8::MAX),
            value,
            flag,
            remaining: dur,
            sp_cost,
        }
    }
}

/// The affect event of one character, and what it counts down.
#[derive(Debug, Clone, PartialEq, Eq)]
pub(super) struct AffectEvent {
    /// The Pulse the event fires on next.
    pub(super) due: u64,
    /// The order the event was started in. Two events due on one Pulse run in this order.
    pub(super) sequence: u64,
    /// The timed affects, in the order they were added.
    pub(super) affects: Vec<Affect>,
}

/// The affect flag words the affects set. Flag `n` is bit `n - 1` of word `(n - 1) / 32`, so
/// the revive-invisible flag 28 is `0x0800_0000` in word 0. A flag of 0 sets nothing.
#[must_use]
pub(super) fn flags_of(affects: &[Affect]) -> [u32; 2] {
    let mut words = [0_u32; 2];
    for affect in affects {
        let Some(bit) = affect.flag.checked_sub(1) else {
            continue;
        };
        if let Some(word) = usize::try_from(bit / 32)
            .ok()
            .and_then(|index| words.get_mut(index))
        {
            *word |= 1_u32 << (bit % 32);
        }
    }
    words
}

/// `AFFECT_PICKUP_DEACTIVE` (`G/affect.h:181`): the pick-up row while it is switched off.
pub(super) const AFFECT_PICKUP_DEACTIVE: u32 = AFFECT_PICKUP_ENABLE + 1;

/// `IsRealTimeAffect` (`G/char_affect.cpp:29-40`): the two pick-up rows, whose `lDuration`
/// is the wall-clock second they end at. `AddAffect` adds `time(0)` to the duration it is
/// given (`:732`), the add packet sends the seconds left (`:120`), and each tick ends the
/// affect once none are left instead of counting down (`:422`). The store keeps the end
/// second, so the time a character is away counts.
pub(super) const fn is_realtime_affect(kind: u32) -> bool {
    kind == AFFECT_PICKUP_ENABLE || kind == AFFECT_PICKUP_DEACTIVE
}

/// `time(0)` as the 32-bit `long` legacy adds to a realtime duration.
pub(super) fn wall_now() -> i32 {
    i32::from_ne_bytes(GameState::global_time().to_ne_bytes())
}

/// The seconds `affect` has left: its ticks, or a realtime affect's end less `now`.
const fn left_of(affect: &Affect, now: i32) -> i32 {
    if is_realtime_affect(affect.kind) {
        affect.remaining.wrapping_sub(now)
    } else {
        affect.remaining
    }
}

/// One tick of the countdown (`ProcessAffect`): every affect loses a tick, or reads what is
/// left of it at `now` when it is realtime, and those at 0 or below are taken out. The
/// taken-out affects come back in the order they were added.
fn count_down(affects: &mut Vec<Affect>, now: i32) -> Vec<Affect> {
    let mut expired = Vec::new();
    affects.retain_mut(|affect| {
        if !is_realtime_affect(affect.kind) {
            affect.remaining -= 1;
        }
        if left_of(affect, now) > 0 {
            return true;
        }
        expired.push(*affect);
        false
    });
    expired
}

/// Takes the affects of `kind` out of `affects`, in the order they were added.
pub(super) fn take_affects_of_kind(affects: &mut Vec<Affect>, kind: u32) -> Vec<Affect> {
    let mut taken = Vec::new();
    affects.retain(|affect| {
        if affect.kind != kind {
            return true;
        }
        taken.push(*affect);
        false
    });
    taken
}

/// The `GC_AFFECT_REMOVE` of one affect: its type, then `bApplyOn` (`G/packet.h`).
pub(super) fn affect_remove_frame(affect: &Affect) -> Vec<u8> {
    let mut frame = Vec::new();
    GcHeaderAndDwordAndByte::new(HEADER_GC_AFFECT_REMOVE, affect.kind, affect.apply_on)
        .encode_into(&mut frame);
    frame
}

/// The `GC_AFFECT_ADD` of one affect (`SendAffectAddPacket`, `G/char_affect.cpp:111-128`): the
/// duration is the ticks it has left (a realtime affect's seconds left), and the per-tick
/// spell-point cost it carries.
pub(super) fn affect_add_frame(affect: &Affect) -> Vec<u8> {
    let mut frame = Vec::new();
    GcAffectAdd {
        header: GcAffectAdd::header(),
        element: GcAffectElement {
            affect_type: affect.kind,
            apply_on: affect.apply_on,
            apply_value: affect.value,
            flag: affect.flag,
            duration: left_of(affect, wall_now()),
            sp_cost: affect.sp_cost,
        },
    }
    .encode_into(&mut frame);
    frame
}

/// Whether `ClearAffect(true)` keeps an affect of `kind`
/// (`G/char_affect.cpp:245-310`, called without an owner): the no-clear band 500-600
/// with the silence and the renewal blend span, the no-save premium span with the war
/// flag and the entry invisibility, the conqueror span, the first four guild bonuses,
/// the multi-farm row, the two world-boss rows, the three top-player rows, and the two
/// realtime pickup rows. `ClearAffect` passes no owner, so the GM arm answers as it
/// does for everyone: invisibility goes.
fn clear_affect_keeps(kind: u32) -> bool {
    if (500..=600).contains(&kind)
        || kind == AFFECT_BLOCK_CHAT
        || (AFFECT_BLEND_POTION_FIRST..=AFFECT_BLEND_POTION_LAST).contains(&kind)
    {
        return true;
    }
    if (AFFECT_PREMIUM_START..=AFFECT_PREMIUM_END).contains(&kind)
        || kind == AFFECT_WAR_FLAG
        || kind == AFFECT_REVIVE_INVISIBLE
    {
        return true;
    }
    if (AFFECT_SUNGMA_FIRST..AFFECT_SUNGMA_END).contains(&kind)
        || (AFFECT_GUILD_BONUS_FIRST..=AFFECT_GUILD_BONUS_LAST).contains(&kind)
        || kind == AFFECT_MULTI_FARM_PREMIUM
        || kind == AFFECT_WORLD_BOSS_REWARD
        || kind == AFFECT_WORLD_BOSS_REWARD + 1
        || (AFFECT_PLAYER_TOP_1..=AFFECT_PLAYER_TOP_3).contains(&kind)
        || kind == AFFECT_PICKUP_ENABLE
        || kind == AFFECT_PICKUP_ENABLE + 1
    {
        return true;
    }
    false
}

impl GameState {
    /// Starts the affect event of `vid` if it has none, due one tick from now.
    pub(super) fn start_affect_event(&mut self, vid: Vid) {
        if self.affect_events.contains_key(&vid) {
            return;
        }
        let due = self.last_pulse.saturating_add(u64::from(PASSES_PER_SEC));
        self.affect_sequence = self.affect_sequence.saturating_add(1);
        let event = AffectEvent {
            due,
            sequence: self.affect_sequence,
            affects: Vec::new(),
        };
        let _started = self.affect_events.insert(vid, event);
    }

    /// Adds `affect` to the event of `vid`, which starts if it has none.
    pub(super) fn add_affect(&mut self, vid: Vid, affect: Affect) {
        self.start_affect_event(vid);
        if let Some(event) = self.affect_events.get_mut(&vid) {
            event.affects.push(affect);
        }
    }

    /// `CHARACTER::ComputeAffect`'s point arm (`G/char_affect.cpp:799-802`) for the player
    /// under `vid`: `affect` joins (`add`) or leaves the list `RefreshAffect` reads first,
    /// as legacy's list changes before its `ComputeAffect` runs, then its value goes onto
    /// or comes off its point. Then the top-player strip (`:811-826`): below 120 a held
    /// top row goes, each uncomputed through `RemoveAffect` with its remove packet sent,
    /// and its `player_top` row falls with it. Each strip answers the player IDs whose
    /// rows fell, for the store, in kind order. Only the `/level` and `/advance`
    /// lines carry the answer out (`LevelHeld::fell_top`); every other caller runs
    /// below the top by construction or at a level the strip reads as standing.
    pub(super) fn compute_affect(&mut self, vid: Vid, affect: &Affect, add: bool) -> Vec<u32> {
        if let Some(points) = self.pc_points_mut(vid.raw()) {
            if add {
                points.affect_point_added(affect.apply_on, affect.value);
            } else {
                points.affect_point_removed(affect.apply_on, affect.value);
            }
        }
        let amount = if add { affect.value } else { -affect.value };
        self.change_pc_point(vid, usize::from(affect.apply_on), amount, false);
        self.strip_top_affects(vid)
    }

    /// The top-player strip (`ComputeAffect`, `G/char_affect.cpp:811-826`): below 120
    /// each held top row goes, uncomputed through `RemoveAffect` with its remove
    /// packet sent, and its `player_top` row falls with it. Answers the player IDs
    /// whose rows fell, one per kind in kind order, for the store. At 120 nothing
    /// goes. The strip calls `RemoveAffect`, whose own `ComputeAffect` strips again,
    /// but the second pass finds no row and stops; the recursion nests once.
    pub(super) fn strip_top_affects(&mut self, vid: Vid) -> Vec<u32> {
        let below_top = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points())
            .is_some_and(|points| points.level() != super::level::TOP_LEVEL);
        if !below_top {
            return Vec::new();
        }
        let kinds = [
            AFFECT_PLAYER_TOP_1,
            crate::loading_phase::AFFECT_PLAYER_TOP_2,
            AFFECT_PLAYER_TOP_3,
        ];
        let mut stripped = Vec::new();
        if let Some(event) = self.affect_events.get_mut(&vid) {
            for kind in kinds {
                stripped.extend(take_affects_of_kind(&mut event.affects, kind));
            }
        }
        if stripped.is_empty() {
            return Vec::new();
        }
        let flags_before = self.affect_flags_of(vid);
        for affect in &stripped {
            // `RemoveAffect`'s point arm, not the full remove: the row already left
            // the list, and the full path would strip again for nothing.
            let _nested: Vec<u32> = self.compute_affect(vid, affect, false);
            let frame = affect_remove_frame(affect);
            let _retired = self.write_to_client(vid, frame);
        }
        let flags_after = self.affect_flags_of(vid);
        if flags_after != flags_before {
            self.send_affect_update(vid, flags_after);
        }
        let Some(player) = self
            .characters
            .find_by_vid(vid)
            .ok()
            .map(world::character::Character::player_id)
        else {
            return Vec::new();
        };
        vec![player; stripped.len()]
    }

    /// `CHARACTER::AddAffect` on the player under `vid` (`G/char_affect.cpp:668-760`): a
    /// zero duration runs one tick; a moving body stops for the stun. With `over` and an
    /// affect of the same kind, the old row is uncomputed, its remove packet sent, and
    /// the new row is rewritten in place at its old place (`bOverride`); without it the
    /// new row appends beside the old one (two rows may share the kind — `RemoveAffect`
    /// takes all of them). Else the row appends. Then the row computes, the flags
    /// update when the flag is set or either speed moved (a set flag always updates),
    /// the event starts, and the add packet goes to the player. No STUN/SLOW/POISON/263
    /// kind is realtime, and the DB packet is the retired peer's.
    pub(super) fn add_pc_affect(&mut self, vid: Vid, affect: Affect, over: bool) {
        self.add_pc_affect_keyed(vid, affect, over, false);
    }

    /// [`GameState::add_pc_affect`] with `AddAffect`'s `IsCube`: when `by_apply` holds, the
    /// row `over` replaces is the one of the same kind **and** point (`FindAffect(dwType,
    /// bApplyOn)`, `G/char_affect.cpp:686-689`).
    pub(super) fn add_pc_affect_keyed(
        &mut self,
        vid: Vid,
        mut affect: Affect,
        over: bool,
        by_apply: bool,
    ) {
        if affect.remaining == 0 {
            affect.remaining = 1;
        }
        if is_realtime_affect(affect.kind) {
            affect.remaining = wall_now().wrapping_add(affect.remaining);
        }
        if affect.flag == AFF_STUN {
            self.stop_for_stun(vid);
        }
        let mov_before = self.move_speed_of(vid.raw());
        let att_before = self.attack_speed_of(vid.raw());
        let retired = over.then_some(()).and_then(|()| {
            self.affect_events.get_mut(&vid).and_then(|event| {
                event
                    .affects
                    .iter_mut()
                    .find(|slot| {
                        slot.kind == affect.kind && (!by_apply || slot.apply_on == affect.apply_on)
                    })
                    .map(|slot| {
                        let retired = *slot;
                        *slot = affect;
                        retired
                    })
            })
        });
        let placed = retired.is_some();
        if let Some(retired) = retired {
            let _stripped = self.compute_affect(vid, &retired, false);
            let frame = affect_remove_frame(&retired);
            let _retired = self.write_to_client(vid, frame);
        }
        self.start_affect_event(vid);
        if !placed {
            if let Some(event) = self.affect_events.get_mut(&vid) {
                event.affects.push(affect);
            }
        }
        self.compute_affect(vid, &affect, true);
        let flags_after = self.affect_flags_of(vid);
        if affect.flag != 0
            || mov_before != self.move_speed_of(vid.raw())
            || att_before != self.attack_speed_of(vid.raw())
        {
            self.send_affect_update(vid, flags_after);
        }
        let frame = affect_add_frame(&affect);
        let _added = self.write_to_client(vid, frame);
    }

    /// The remaining duration of the first `AFFECT_BLOCK_CHAT` row of the player
    /// under `vid` (`FindAffect`, `G/char_affect.cpp:129-142`), or `None` when it
    /// holds none. The chat judge and the whisper gate read it.
    pub(super) fn block_chat_seconds_of(&self, vid: Vid) -> Option<i32> {
        self.affect_events.get(&vid).and_then(|event| {
            event
                .affects
                .iter()
                .find(|affect| affect.kind == crate::loading_phase::AFFECT_BLOCK_CHAT)
                .map(|affect| affect.remaining)
        })
    }

    /// `AddAffect`'s stun arm on the player under `vid`: a body whose destination is not
    /// its spot stops where it stands, its fight pose ends (`battle_end`), and the sync
    /// record goes around (`G/char_affect.cpp:698-707`, `G/char.cpp:3828-3846`). The
    /// duration is kept, as the arm never touches it.
    fn stop_for_stun(&mut self, vid: Vid) {
        let Some(spot) = self.spot_of(vid.raw()) else {
            return;
        };
        let stops = self
            .bodies
            .get(&vid)
            .is_some_and(|body| body.motion.dest.0 != spot.x || body.motion.dest.1 != spot.y);
        if !stops {
            return;
        }
        let point = (spot.x, spot.y);
        if let Some(body) = self.bodies.get_mut(&vid) {
            body.motion.dest = point;
            body.motion.start = point;
            body.fighting = false;
        }
        let mut record = vec![HEADER_GC_SYNC_POSITION.value(), 0, 0];
        record.extend_from_slice(&GcSyncPositionElement::new(vid.raw(), spot.x, spot.y).encode());
        let size = u16::try_from(record.len()).unwrap_or(u16::MAX);
        record[1..3].copy_from_slice(&size.to_le_bytes());
        self.packet_around(EntityKey::Character(vid.raw()), &record, None);
    }

    /// `GetPoint(POINT_ATT_SPEED)` of the player under `vid`, or 0 when it is gone.
    pub(super) fn attack_speed_of(&self, vid: u32) -> i32 {
        self.characters
            .find_by_vid(Vid::new(vid))
            .ok()
            .and_then(|character| character.points())
            .map_or(0, |points| points.get_point(point::POINT_ATT_SPEED))
    }

    /// The affect flag words `vid` has now: the bits set straight on its flags (the body's
    /// base words) with the ones its affects set, as `m_afAffectFlag` holds both.
    pub(super) fn affect_flags_of(&self, vid: Vid) -> [u32; 2] {
        let base = self
            .bodies
            .get(&vid)
            .map_or([0; 2], |body| body.base_affect_flags);
        let Some(event) = self.affect_events.get(&vid) else {
            return base;
        };
        let timed = flags_of(&event.affects);
        [base[0] | timed[0], base[1] | timed[1]]
    }

    /// The `GC_CHARACTER_UPDATE` of `vid` with `flags` in its affect words, or `None` when the
    /// character is not online. Its look, language and PK mode come from the world and its body.
    pub(super) fn update_frame(&self, vid: Vid, flags: [u32; 2]) -> Option<Vec<u8>> {
        let character = self.characters.find_by_vid(vid).ok()?;
        let body = self.bodies.get(&vid)?;
        let points = character.points()?;
        let look = world::character::look_of(character.items(), points, &self.protos);
        let mover = Mover {
            recently_fought: false,
            empire: body.card.empire,
            language: body.card.language,
            pk_mode: body.card.pk_mode,
            affect_flags: flags,
            dead: self.is_dead(vid.raw()),
            killer_mode: body.add_state.killer,
            alignment: i16::try_from(body.shown_alignment.unwrap_or(body.card.alignment) / 10)
                .unwrap_or(i16::MAX),
            view_guild: self.view_guild(character.player_id()),
            premium: (points.premium(), points.premium_time()),
        };
        let mut frame = Vec::new();
        crate::item_move::character_update(vid.raw(), &look, mover).encode_into(&mut frame);
        Some(frame)
    }

    /// Sends `vid`'s affect-flag update to the character and to every character that sees it.
    pub(super) fn send_affect_update(&mut self, vid: Vid, flags: [u32; 2]) {
        let Some(frame) = self.update_frame(vid, flags) else {
            return;
        };
        let me = EntityKey::Character(vid.raw());
        self.packet_around(me, &frame, None);
    }

    /// `CHARACTER::ChangeLanguage`'s world half (`G/char.cpp:11628-11647`): the body's
    /// language becomes `language` and its `UpdatePacket` goes to its view. Answers
    /// whether the character is online (`IsPC` and the descriptor hold it).
    pub(super) fn switch_language(&mut self, vid: Vid, language: u8) -> bool {
        let Some(body) = self.bodies.get_mut(&vid) else {
            return false;
        };
        body.card.language = language;
        let flags = self.affect_flags_of(vid);
        self.send_affect_update(vid, flags);
        true
    }

    /// `ch->ReviveInvisible(5)` at entry (`G/char.cpp:7490-7493`): the affect joins the event,
    /// and the new affect flags go to the viewers of the character, which the character's own
    /// update is also sent to. Returns that update, for the character's enter-game burst, or
    /// `None` when the character stands in no sectree: `PacketAround` sends such an entity
    /// nothing, not even its own copy (`G/entity.cpp:95`), so its burst carries none either.
    pub(super) fn enter_revive_invisible(&mut self, vid: Vid) -> Option<Vec<u8>> {
        self.add_affect(vid, Affect::revive_invisible());
        let flags = self.affect_flags_of(vid);
        let frame = self.update_frame(vid, flags)?;
        let me = EntityKey::Character(vid.raw());
        if !self.in_sectree(me) {
            return None;
        }
        self.packet_around(me, &frame, Some(me));
        Some(frame)
    }

    /// `OnMove(true)` (`G/char.cpp:6156`): an accepted attack or combo takes the revive-invisible
    /// affect off. The update goes to the viewers and the character first, then the removal to
    /// the character. The event keeps running and ends on its next run when nothing is left.
    pub(super) fn remove_revive_invisible(&mut self, vid: Vid) {
        let flags_before = self.affect_flags_of(vid);
        let removed = match self.affect_events.get_mut(&vid) {
            Some(event) => take_affects_of_kind(&mut event.affects, AFFECT_REVIVE_INVISIBLE),
            None => Vec::new(),
        };
        if removed.is_empty() {
            return;
        }
        let flags_after = self.affect_flags_of(vid);
        if flags_after != flags_before {
            self.send_affect_update(vid, flags_after);
        }
        for affect in &removed {
            let _delivered = self.write_to_client(vid, affect_remove_frame(affect));
        }
    }

    /// `LoadAffect`'s arena cleanup (`G/char_affect.cpp:638-641`), before placement.
    /// Loaded point contributions have not been computed yet; retract them and return
    /// the remove frames for the loading burst, after all add frames and before mounts.
    pub(super) fn remove_loaded_arena_good_affects(&mut self, vid: Vid, map: i32) -> Vec<Vec<u8>> {
        if !self.is_arena_map(map) {
            return Vec::new();
        }
        let mut removed = Vec::new();
        if let Some(event) = self.affect_events.get_mut(&vid) {
            for kind in crate::loading_phase::GOOD_AFFECT_KINDS {
                removed.extend(take_affects_of_kind(&mut event.affects, kind));
            }
        }
        if let Some(points) = self.pc_points_mut(vid.raw()) {
            for affect in &removed {
                points.affect_point_removed(affect.apply_on, affect.value);
            }
        }
        removed.iter().map(affect_remove_frame).collect()
    }

    /// `CHARACTER::RemoveGoodAffect` (`G/char_affect.cpp:892-916`): every good-affect
    /// row goes, each uncomputed through `RemoveAffect` with its remove packet sent,
    /// the flags updated once at the end.
    pub(super) fn remove_good_affects(&mut self, vid: Vid) {
        use crate::loading_phase::GOOD_AFFECT_KINDS;
        let flags_before = self.affect_flags_of(vid);
        let mut removed = Vec::new();
        if let Some(event) = self.affect_events.get_mut(&vid) {
            for kind in GOOD_AFFECT_KINDS {
                removed.extend(take_affects_of_kind(&mut event.affects, kind));
            }
        }
        if removed.is_empty() {
            return;
        }
        for affect in &removed {
            let _stripped = self.compute_affect(vid, affect, false);
            let frame = affect_remove_frame(affect);
            let _retired = self.write_to_client(vid, frame);
        }
        let flags_after = self.affect_flags_of(vid);
        if flags_after != flags_before {
            self.send_affect_update(vid, flags_after);
        }
    }
    /// `ACMD(do_invisibility)` (`G/cmd_gm.cpp:2253-2264`): with the
    /// invisibility flag the 203 rows go (each uncomputed through
    /// `RemoveAffect`, its remove packet sent, the flags updated last), else
    /// `AddAffect(203, POINT_NONE, 0, AFF_INVISIBILITY=2, INFINITE, 0, true)` lands.
    pub(super) fn toggle_invisible(&mut self, vid: Vid) {
        let flags_before = self.affect_flags_of(vid);
        if flags_before[0] & (1 << (AFF_INVISIBILITY - 1)) == 0 {
            self.add_pc_affect(
                vid,
                Affect {
                    kind: AFFECT_INVISIBILITY,
                    apply_on: 0,
                    value: 0,
                    flag: AFF_INVISIBILITY,
                    remaining: INFINITE_AFFECT_DURATION,
                    sp_cost: 0,
                },
                true,
            );
            return;
        }
        let removed = match self.affect_events.get_mut(&vid) {
            Some(event) => take_affects_of_kind(&mut event.affects, AFFECT_INVISIBILITY),
            None => Vec::new(),
        };
        for affect in &removed {
            let _stripped = self.compute_affect(vid, affect, false);
            let frame = affect_remove_frame(affect);
            let _retired = self.write_to_client(vid, frame);
        }
        let flags_after = self.affect_flags_of(vid);
        if flags_after != flags_before {
            self.send_affect_update(vid, flags_after);
        }
    }
    /// `ACMD(do_affect_remove)` (`G/cmd_gm.cpp:3865-3918`): with fewer than two
    /// words the caller's (or the named character's, falling back to the
    /// caller) affect list goes out, after the two syntax lines; else every
    /// affect of the type and point leaves (`FindAffect` treats point 0 as any
    /// point, `G/char_affect.cpp:129-142`), each uncomputed, its remove packet
    /// sent, the flags updated once at the end, and the success or the miss
    /// line answers.
    pub(super) fn affect_remove(&mut self, vid: Vid, rest: &[u8]) {
        use protocol::gc_chat::CHAT_TYPE_INFO;
        let Some(mover) = self.own_mover(vid) else {
            return;
        };
        let (first, back) = crate::command::one_argument(rest);
        let (second, _) = crate::command::one_argument(back);
        if first.is_empty() || second.is_empty() {
            self.tell(
                vid,
                mover,
                CHAT_TYPE_INFO,
                b"Syntax: /affect_remove <player name>",
                &[],
            );
            self.tell(
                vid,
                mover,
                CHAT_TYPE_INFO,
                b"Syntax: /affect_remove <type> <point>",
                &[],
            );
            let shown = if first.is_empty() {
                vid
            } else {
                std::str::from_utf8(&first)
                    .ok()
                    .and_then(|name| self.whisper_target(name))
                    .unwrap_or(vid)
            };
            let name = self
                .characters
                .find_by_vid(shown)
                .map_or_else(|_| String::new(), |found| found.name().to_string());
            let head = format!("-- Affect List of {name} -------------------------------");
            self.tell(vid, mover, CHAT_TYPE_INFO, head.as_bytes(), &[]);
            self.tell(
                vid,
                mover,
                CHAT_TYPE_INFO,
                b"Type Point Modif Duration Flag",
                &[],
            );
            let rows: Vec<Affect> = self
                .affect_events
                .get(&shown)
                .map_or_else(Vec::new, |event| event.affects.clone());
            for row in &rows {
                let line = format!(
                    "{:>4} {:>5} {:>5} {:>8} {}",
                    row.kind, row.apply_on, row.value, row.remaining, row.flag
                );
                self.tell(vid, mover, CHAT_TYPE_INFO, line.as_bytes(), &[]);
            }
            return;
        }
        let kind = super::skill_admin::str_to_dword(&first);
        let point = super::skill_admin::str_to_byte(&second);
        let flags_before = self.affect_flags_of(vid);
        let removed = match self.affect_events.get_mut(&vid) {
            Some(event) => {
                let mut taken = Vec::new();
                event.affects.retain(|affect| {
                    if affect.kind != kind || (point != 0 && point != affect.apply_on) {
                        return true;
                    }
                    taken.push(*affect);
                    false
                });
                taken
            }
            None => Vec::new(),
        };
        if removed.is_empty() {
            self.tell(
                vid,
                mover,
                CHAT_TYPE_INFO,
                b"Not affected by that type and point",
                &[],
            );
            return;
        }
        for affect in &removed {
            let _stripped = self.compute_affect(vid, affect, false);
            let frame = affect_remove_frame(affect);
            let _retired = self.write_to_client(vid, frame);
        }
        let flags_after = self.affect_flags_of(vid);
        if flags_after != flags_before {
            self.send_affect_update(vid, flags_after);
        }
        self.tell(
            vid,
            mover,
            CHAT_TYPE_INFO,
            b"Affect successfully removed",
            &[],
        );
    }

    /// `ACMD(do_clear_affect)`: `ClearAffect(true)` on the caller
    /// (`G/cmd_gm.cpp:5019-5022`, `G/char_affect.cpp:242-340`). The kept rows stay;
    /// each other row answers its remove packet, then uncomputes its point. Then one
    /// update goes out when the flags or either raw speed moved, the hit and spell
    /// points clamp to their maxima, and the event ends with its last row.
    /// `ComputeAffect`'s MUYEONG arm waits for that system; its top-player arm runs
    /// through the uncompute below, and the DB packet is the retired peer's.
    pub(super) fn run_clear_affect(&mut self, vid: Vid) {
        let flags_before = self.affect_flags_of(vid);
        let mov_before = self.raw_point_of(vid, point::POINT_MOV_SPEED);
        let att_before = self.raw_point_of(vid, point::POINT_ATT_SPEED);
        let taken = match self.affect_events.get_mut(&vid) {
            Some(event) => {
                let mut taken = Vec::new();
                event.affects.retain(|affect| {
                    if clear_affect_keeps(affect.kind) {
                        return true;
                    }
                    taken.push(*affect);
                    false
                });
                taken
            }
            None => Vec::new(),
        };
        for affect in &taken {
            let frame = affect_remove_frame(affect);
            let _retired = self.write_to_client(vid, frame);
            let _stripped = self.compute_affect(vid, affect, false);
        }
        let flags_after = self.affect_flags_of(vid);
        if flags_after != flags_before
            || self.raw_point_of(vid, point::POINT_MOV_SPEED) != mov_before
            || self.raw_point_of(vid, point::POINT_ATT_SPEED) != att_before
        {
            self.send_affect_update(vid, flags_after);
        }
        if let Some(points) = self.pc_points_mut(vid.raw()) {
            let clamped = points.check_maximum_points();
            let frames = point_changes(&clamped, vid.raw());
            for frame in frames {
                let _delivered = self.write_to_client(vid, frame);
            }
        }
        if self
            .affect_events
            .get(&vid)
            .is_some_and(|event| event.affects.is_empty())
        {
            let _ended = self.affect_events.remove(&vid);
        }
    }

    /// The raw instant point of the player under `vid` (`GetPoint`,
    /// `G/char.cpp:3705-3727`): unclamped, 0 with no character or points.
    fn raw_point_of(&self, vid: Vid, kind: usize) -> i32 {
        self.characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points())
            .map_or(0, |points| points.get_point(kind))
    }

    /// Whether the player under `vid` wears a weapon (`GetWear(WEAR_WEAPON)`,
    /// `G/char.h`): the aura strip's gate.
    fn wears_weapon(&self, vid: Vid) -> bool {
        let Ok(character) = self.characters.find_by_vid(vid) else {
            return false;
        };
        Equipment::of(character.items(), &self.protos)
            .wear(common::enums::EWearPositions::Weapon as u16)
            .is_some()
    }

    /// Whether `vid`'s guild holds any begun war (`GetGuild()->UnderAnyWar()`): the
    /// guildless hold none (`G/char_affect.cpp:404` reads the null guild as false).
    fn guild_holds_any_war(&self, vid: Vid) -> bool {
        self.characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| self.guild_of(character.player_id()))
            .is_some_and(|id| self.guild_under_any_war(id))
    }

    /// The guild-skill strip (`ProcessAffect`, `G/char_affect.cpp:402-407`): band rows go
    /// when the guild is in no war; the guildless lose them too. Each stripped row
    /// uncomputes and answers its remove packet. Answers whether any row went.
    fn strip_peacetime_guild_affects(&mut self, vid: Vid) -> bool {
        if self.guild_holds_any_war(vid) {
            return false;
        }
        let stripped = match self.affect_events.get_mut(&vid) {
            Some(event) => {
                let mut stripped = Vec::new();
                event.affects.retain(|affect| {
                    if GUILD_SKILL_BAND.contains(&affect.kind) {
                        stripped.push(*affect);
                        return false;
                    }
                    true
                });
                stripped
            }
            None => Vec::new(),
        };
        for affect in &stripped {
            let _stripped = self.compute_affect(vid, affect, false);
            let _delivered = self.write_to_client(vid, affect_remove_frame(affect));
        }
        !stripped.is_empty()
    }

    /// The premium sync (`ProcessAffect`'s premium arm, `G/char_affect.cpp:343-363`):
    /// a held premium row with `expiry - now < 0` goes, uncomputed with its remove
    /// packet; else its `remaining` rewrites to `remain + 1`. Only the five held
    /// kinds (0, 1, 4, 6, 7): the others have no stored expiry, so a whole-array
    /// port would rewrite durations it must not touch. Index 9's off-by-one (the
    /// `0..=` loop reads past the array) is a Defect, not reproduced.
    fn sync_premium_affects(&mut self, vid: Vid) {
        let now = i64::from(wall_now());
        let held = [
            (0, self.exp_premium_expiry.get(&vid).copied().unwrap_or(0)),
            (1, self.item_premium_expiry.get(&vid).copied().unwrap_or(0)),
            (
                2,
                self.safebox_premium_expiry.get(&vid).copied().unwrap_or(0),
            ),
            (4, self.fish_mind_expiry.get(&vid).copied().unwrap_or(0)),
            (6, self.gold_premium_expiry.get(&vid).copied().unwrap_or(0)),
            (7, self.shop_premium_expiry.get(&vid).copied().unwrap_or(0)),
        ];
        for (index, expiry) in held {
            self.sync_premium_affect(vid, index, expiry.saturating_sub(now));
        }
    }

    /// One row of [`GameState::sync_premium_affects`]: the row of the premium affect at
    /// `index`, with `remain < 0`, goes, else its `remaining` rewrites to `remain + 1`.
    /// A missing row does nothing, as legacy's `FindAffect` miss does.
    fn sync_premium_affect(&mut self, vid: Vid, index: u32, remain: i64) {
        use crate::loading_phase::AFFECT_PREMIUM_START;
        let kind = AFFECT_PREMIUM_START + index;
        let Some(event) = self.affect_events.get_mut(&vid) else {
            return;
        };
        if !event.affects.iter().any(|affect| affect.kind == kind) {
            return;
        }
        if remain < 0 {
            let stripped = take_affects_of_kind(
                &mut self
                    .affect_events
                    .get_mut(&vid)
                    .expect("the event holds the row")
                    .affects,
                kind,
            );
            for affect in &stripped {
                let _stripped = self.compute_affect(vid, affect, false);
                let _delivered = self.write_to_client(vid, affect_remove_frame(affect));
            }
            return;
        }
        let remain = i32::try_from(remain.saturating_add(1)).unwrap_or(i32::MAX);
        if let Some(event) = self.affect_events.get_mut(&vid) {
            for affect in &mut event.affects {
                if affect.kind == kind {
                    affect.remaining = remain;
                }
            }
        }
    }

    /// Runs the affect events due by `pulse`, in the order they were started.
    pub(super) fn run_affect_events(&mut self, pulse: u64) {
        let mut due: Vec<(u64, u64, Vid)> = self
            .affect_events
            .iter()
            .filter(|(_, event)| event.due <= pulse)
            .map(|(vid, event)| (event.due, event.sequence, *vid))
            .collect();
        due.sort_unstable_by_key(|&(_, sequence, _)| sequence);
        for (_, _, vid) in due {
            self.run_affect_event(vid, pulse);
        }
    }

    /// One run of the event of `vid`: the recovery, the stamina refill, the countdown, then
    /// the removals and the flag update, and the next run when something is left.
    fn run_affect_event(&mut self, vid: Vid, pulse: u64) {
        let flags_before = self.affect_flags_of(vid);
        let mov_before = self.raw_point_of(vid, point::POINT_MOV_SPEED);
        let att_before = self.raw_point_of(vid, point::POINT_ATT_SPEED);
        // The aura strip (`UpdateAffect`, `G/char_affect.cpp:168-174`, behind
        // `__FIX_BUG_AURA_TAIS_FARA_ARMA__`, which this tree defines): a weapon aura
        // whose flag is set goes with its skill rows when no weapon is worn.
        for (flag, skill) in [
            (AFF_GWIGUM, SKILL_GWIGEOM),
            (AFF_GEOMGYEONG, SKILL_GEOMKYUNG),
        ] {
            if flags_before[0] & (1 << (flag - 1)) != 0 && !self.wears_weapon(vid) {
                self.remove_pc_affect(vid, skill);
            }
        }
        let idle = self
            .bodies
            .get(&vid)
            .map(|body| pulse.saturating_sub(body.stop_pulse));
        let Some(points) = self
            .characters
            .find_by_vid_mut(vid)
            .ok()
            .and_then(|character| character.items_and_points_mut().1)
        else {
            let _gone = self.affect_events.remove(&vid);
            return;
        };
        let records = update_recovery(points);
        let recovering = is_recovering(points);
        // The stamina refill sits after the potions and runs through the switch, as
        // legacy's `PointChange(POINT_STAMINA, ...)` (`:216-222`) fans the mode line
        // when the pool climbs off 0; the `again` gate below reads the pool after it.
        let stamina_max = points.max_stamina();
        let refill =
            points.stamina() < stamina_max && idle.is_some_and(|idle| idle >= STAMINA_REST_PULSES);
        let sp = points.sp();
        // `CHorseNameManager::Validate` (`G/horsename_manager.cpp:58-75`) runs before the
        // countdown, like `ProcessAffect` runs it on its hair arm's heels.
        self.validate_horse_name(vid);
        // The premium sync runs before the strip, as `ProcessAffect` syncs the
        // premium rows before anything else (`G/char_affect.cpp:343-363`).
        self.sync_premium_affects(vid);
        // The guild-skill strip runs before the drain, as legacy checks each affect's
        // guild band before its SP cost.
        let _stripped = self.strip_peacetime_guild_affects(vid);
        let Some(event) = self.affect_events.get_mut(&vid) else {
            return;
        };
        // The `lSPCost` drain (`ProcessAffect`, `G/char_affect.cpp:410-416`): each
        // tick spends the cost (the SP gate reads the SP the run started with —
        // the spend never fails); an affect the SP cannot cover ends before the
        // countdown.
        let mut drained = 0;
        let mut starved: Vec<Affect> = Vec::new();
        event.affects.retain(|affect| {
            if affect.sp_cost <= 0 {
                return true;
            }
            if sp - drained < affect.sp_cost {
                starved.push(*affect);
                return false;
            }
            drained += affect.sp_cost;
            true
        });
        let expired = count_down(&mut event.affects, wall_now());
        for frame in point_changes(&records, vid.raw()) {
            let _delivered = self.write_to_client(vid, frame);
        }
        // The automatic potions' top-up (`AutoRecoveryItemProcess`,
        // `G/char_item.cpp:9892-10020`), HP then SP, after the recovery drain
        // (`UpdateAffect`, `G/char_affect.cpp:213-214`).
        self.run_auto_recovery(vid);
        if refill {
            self.change_pc_point(vid, point::POINT_STAMINA, stamina_max, false);
        }
        // After the process, as legacy ends the event only when the list the process
        // may have stripped is empty (`UpdateAffect`, `:226-231`); the pool reads
        // after the refill, as legacy reads it after `PointChange`.
        let stamina_full = self
            .characters
            .find_by_vid(vid)
            .ok()
            .and_then(|character| character.points())
            .is_some_and(|points| points.stamina() == points.max_stamina());
        let again = recovering
            || !self
                .affect_events
                .get(&vid)
                .is_some_and(|event| event.affects.is_empty())
            || !stamina_full;
        // The starved affects end like expired ones (their point back, then the
        // remove packet); the drain spends after them, so a starved SP row cannot
        // cover itself.
        for affect in starved.iter().chain(expired.iter()) {
            let _stripped = self.compute_affect(vid, affect, false);
            let _delivered = self.write_to_client(vid, affect_remove_frame(affect));
        }
        if drained > 0 {
            self.change_pc_point(vid, point::POINT_SP, -drained, false);
        }
        let flags_after = self.affect_flags_of(vid);
        if flags_after != flags_before
            || self.raw_point_of(vid, point::POINT_MOV_SPEED) != mov_before
            || self.raw_point_of(vid, point::POINT_ATT_SPEED) != att_before
        {
            self.send_affect_update(vid, flags_after);
        }
        if again {
            if let Some(event) = self.affect_events.get_mut(&vid) {
                event.due = pulse.saturating_add(u64::from(PASSES_PER_SEC));
            }
        } else {
            let _ended = self.affect_events.remove(&vid);
        }
    }
    /// Starts the affect event of the non-player `vid` if it has none, due one tick from now.
    fn start_npc_affect_event(&mut self, vid: u32) {
        if self.npc_affects.contains_key(&vid) {
            return;
        }
        let due = self.last_pulse.saturating_add(u64::from(PASSES_PER_SEC));
        self.affect_sequence = self.affect_sequence.saturating_add(1);
        let event = AffectEvent {
            due,
            sequence: self.affect_sequence,
            affects: Vec::new(),
        };
        let _started = self.npc_affects.insert(vid, event);
    }

    /// The affect flag words the non-player `vid` shows now: its base words with the ones
    /// its timed affects set, or the base alone with no event. `m_afAffectFlag` holds both
    /// the spawn bit and the timed bits (`G/char.h:1078`); the Rewrite keeps the spawn
    /// words on the `Npc` and ORs the timed ones in at every read.
    pub(super) fn npc_affect_words(&self, vid: u32) -> [u32; 2] {
        let base = self.npc_by_vid(vid).map_or([0; 2], |npc| npc.affect_flags);
        let Some(event) = self.npc_affects.get(&vid) else {
            return base;
        };
        let timed = flags_of(&event.affects);
        [base[0] | timed[0], base[1] | timed[1]]
    }

    /// `CHARACTER::AddAffect` with override on the non-player under `vid`
    /// (`G/char_affect.cpp:668-770`): a zero duration runs one tick; a moving mind stops
    /// for the stun; an affect of the same kind is uncomputed, then the row is rewritten
    /// in place at its old place; else the row is appended. Then the row computes, a
    /// `MOV_SPEED` change rescales the in-flight leg (`SetPoint`), and the update goes
    /// to the neighbourhood when the flag is set or either speed moved (a set flag
    /// always updates). No add or remove packet: both are `GetDesc()` arms, and a
    /// non-player has no desc.
    pub(super) fn add_npc_affect(&mut self, vid: u32, mut affect: Affect) {
        if affect.remaining == 0 {
            affect.remaining = 1;
        }
        if affect.flag == AFF_STUN {
            self.stop_npc_for_stun(vid);
        }
        let mov_before = self.npc_point(vid, point::POINT_MOV_SPEED);
        let att_before = self.npc_point(vid, point::POINT_ATT_SPEED);
        let retired = self.npc_affects.get_mut(&vid).and_then(|event| {
            event
                .affects
                .iter_mut()
                .find(|slot| slot.kind == affect.kind)
                .map(|slot| {
                    let retired = *slot;
                    *slot = affect;
                    retired
                })
        });
        let placed = retired.is_some();
        if let Some(retired) = retired {
            self.change_npc_point(vid, usize::from(retired.apply_on), -retired.value);
        }
        self.start_npc_affect_event(vid);
        if !placed {
            if let Some(event) = self.npc_affects.get_mut(&vid) {
                event.affects.push(affect);
            }
        }
        self.change_npc_point(vid, usize::from(affect.apply_on), affect.value);
        let mov_after = self.npc_point(vid, point::POINT_MOV_SPEED);
        if mov_after != mov_before {
            self.rescale_npc_leg(vid, mov_after);
        }
        let words_after = self.npc_affect_words(vid);
        if affect.flag != 0
            || mov_before != mov_after
            || att_before != self.npc_point(vid, point::POINT_ATT_SPEED)
        {
            self.send_npc_update(vid, words_after);
        }
    }

    /// `SetPoint(POINT_MOV_SPEED)`'s mid-walk arm (`G/char.cpp:3812-3815`): while the mind's
    /// leg is still in flight, `CalculateMoveDuration` re-anchors it — the start snaps to
    /// the spot, the duration is recomputed from the spot to the destination at the new
    /// limited speed, and the start time is now (`:3585-3603`). A leg already arrived
    /// (`now >= start + duration`) keeps its times: the next `StateMove` arrives it.
    fn rescale_npc_leg(&mut self, vid: u32, move_speed: i32) {
        let Some(spot) = self.npc_spot(vid) else {
            return;
        };
        let motion_speed = self
            .npc_by_vid(vid)
            .and_then(world::npc::Npc::move_s)
            .unwrap_or(super::motion::MOTION_SPEED_FALLBACK);
        let now = self.clock.now();
        let Some(mind) = self.minds.get_mut(vid) else {
            return;
        };
        let elapsed = now.wrapping_sub(mind.motion.start_ms);
        if elapsed >= mind.motion.duration_ms {
            return;
        }
        mind.motion.start = spot;
        mind.motion.duration_ms = super::motion::move_duration(
            spot,
            mind.motion.dest,
            motion_speed,
            super::mob_battle::npc_limit_speed(move_speed),
        );
        mind.motion.start_ms = now;
    }

    /// `AddAffect`'s stun arm on the non-player under `vid`: a mind whose destination is
    /// not its spot stops where it stands, its fight pose ends (`battle_end`), and the
    /// sync record goes around (`G/char_affect.cpp:690-701`). The Rewrite keeps no
    /// `m_dwMoveDuration` to leave untouched: `Motion` carries its own.
    fn stop_npc_for_stun(&mut self, vid: u32) {
        let Some(spot) = self.npc_spot(vid) else {
            return;
        };
        let stops = self
            .minds
            .get(vid)
            .is_some_and(|mind| mind.motion.dest.0 != spot.0 || mind.motion.dest.1 != spot.1);
        if !stops {
            return;
        }
        let point = (spot.0, spot.1);
        if let Some(mind) = self.minds.get_mut(vid) {
            mind.motion.dest = point;
            mind.motion.start = point;
            mind.fighting = false;
        }
        let mut record = vec![HEADER_GC_SYNC_POSITION.value(), 0, 0];
        record.extend_from_slice(&GcSyncPositionElement::new(vid, spot.0, spot.1).encode());
        let size = u16::try_from(record.len()).unwrap_or(u16::MAX);
        record[1..3].copy_from_slice(&size.to_le_bytes());
        self.packet_around(EntityKey::Npc(vid), &record, None);
    }

    /// `GetPoint` of the non-player under `vid`, or 0 when it is gone.
    fn npc_point(&self, vid: u32, slot: usize) -> i32 {
        self.npc_by_vid(vid).map_or(0, |npc| npc.fight.point(slot))
    }

    /// `PointChange` of the non-player under `vid`: the slot moves, with no packet — the
    /// caller sends the one update for the whole change. Slot 0 (`POINT_NONE`) changes
    /// nothing but still lands in the row, as `ComputeAffect` still writes the field.
    pub(super) fn change_npc_point(&mut self, vid: u32, slot: usize, value: i32) {
        if slot == point::POINT_NONE {
            return;
        }
        if let Some(npc) = self.npc_mut(vid) {
            npc.fight.add(slot, value);
        }
    }

    /// `UpdatePacket` of the non-player under `vid` with `words` in its affect words
    /// (`G/char.cpp:1277-1340`): its limited live speeds, and 0 for every worn part,
    /// guild, mount, premium and alignment — a monster wears and owns nothing. Sent to
    /// the neighbourhood only, as the victim has no desc.
    pub(super) fn send_npc_update(&mut self, vid: u32, words: [u32; 2]) {
        let Some(npc) = self.npc_by_vid(vid) else {
            return;
        };
        let look = world::character::CharacterLook {
            parts: [0; world::character::PARTS],
            moving_speed: u8::try_from(super::mob_battle::npc_limit_speed(
                npc.fight.point(point::POINT_MOV_SPEED),
            ))
            .unwrap_or(u8::MAX),
            attack_speed: u8::try_from(super::mob_battle::npc_limit_speed(
                npc.fight.point(point::POINT_ATT_SPEED),
            ))
            .unwrap_or(u8::MAX),
            level: u32::from(npc.fight.level),
            conqueror_level: 0,
            refine_element_type: 0,
            mount_vnum: 0,
        };
        let mover = Mover {
            recently_fought: false,
            empire: npc.empire,
            language: 0,
            pk_mode: 0,
            affect_flags: words,
            dead: npc.dead,
            killer_mode: false,
            alignment: 0,
            view_guild: (0, 0),
            premium: (0, 0),
        };
        let mut frame = Vec::new();
        crate::item_move::character_update(vid, &look, mover).encode_into(&mut frame);
        self.packet_around(EntityKey::Npc(vid), &frame, None);
    }

    /// Runs the affect events of the non-players due by `pulse`, in the order they were
    /// started. Shares the sequence with the players' events: a monster's and a player's
    /// event due on one Pulse run in start order.
    pub(super) fn run_npc_affect_events(&mut self, pulse: u64) {
        let mut due: Vec<(u64, u64, u32)> = self
            .npc_affects
            .iter()
            .filter(|(_, event)| event.due <= pulse)
            .map(|(vid, event)| (event.due, event.sequence, *vid))
            .collect();
        due.sort_unstable_by_key(|&(_, sequence, _)| sequence);
        for (_, _, vid) in due {
            self.run_npc_affect_event(vid, pulse);
        }
    }

    /// One run of the affect event of the non-player `vid`: the countdown, then the
    /// removals and the flag update, and the next run while any affect is left. No
    /// recovery, no stamina, no `CheckMaximumPoints`: nothing here touches a maximum,
    /// and a monster holds neither recovery points nor stamina.
    fn run_npc_affect_event(&mut self, vid: u32, pulse: u64) {
        let words_before = self.npc_affect_words(vid);
        let mov_before = self.npc_point(vid, point::POINT_MOV_SPEED);
        let att_before = self.npc_point(vid, point::POINT_ATT_SPEED);
        let Some(event) = self.npc_affects.get_mut(&vid) else {
            return;
        };
        let expired = count_down(&mut event.affects, wall_now());
        let again = !event.affects.is_empty();
        // `ComputeAffect(pkAff, false)` on each expired affect (`ProcessAffect`): the point
        // is taken back, with no remove packet for a non-player, and the flags update
        // once, after all of them.
        for affect in &expired {
            self.change_npc_point(vid, usize::from(affect.apply_on), -affect.value);
        }
        let mov_after = self.npc_point(vid, point::POINT_MOV_SPEED);
        if mov_after != mov_before {
            self.rescale_npc_leg(vid, mov_after);
        }
        let words_after = self.npc_affect_words(vid);
        if words_after != words_before
            || mov_before != mov_after
            || att_before != self.npc_point(vid, point::POINT_ATT_SPEED)
        {
            self.send_npc_update(vid, words_after);
        }
        if again {
            if let Some(event) = self.npc_affects.get_mut(&vid) {
                event.due = pulse.saturating_add(u64::from(PASSES_PER_SEC));
            }
        } else {
            let _ended = self.npc_affects.remove(&vid);
        }
    }

    /// `ClearAffect(true)` on the non-player under `vid` (`G/char_battle.cpp:1370`): kinds
    /// 209/210/211 go — none is in the no-clear tables — each computed off. `update`
    /// sends the one `UpdatePacket` for the clear; death clears without one, before
    /// `GC_DEAD`.
    pub(super) fn clear_npc_affects(&mut self, vid: u32, update: bool) {
        let words_before = self.npc_affect_words(vid);
        let taken = match self.npc_affects.get_mut(&vid) {
            Some(event) => std::mem::take(&mut event.affects),
            None => Vec::new(),
        };
        if taken.is_empty() {
            return;
        }
        for affect in &taken {
            self.change_npc_point(vid, usize::from(affect.apply_on), -affect.value);
        }
        let _ended = self.npc_affects.remove(&vid);
        if update {
            self.rescale_npc_leg(vid, self.npc_point(vid, point::POINT_MOV_SPEED));
            let words_after = self.npc_affect_words(vid);
            if words_after != words_before {
                self.send_npc_update(vid, words_after);
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::{count_down, flags_of, left_of, Affect, AFFECT_PICKUP_DEACTIVE};
    use crate::game_loop::PulseProcessor;
    use crate::game_state::fixtures::{a_world, enter_on, TestClock, PLACE};
    use crate::game_state::GameState;
    use crate::loading_phase::AFFECT_REVIVE_INVISIBLE;
    use common::vid::Vid;

    #[test]
    fn loaded_arena_affects_strip_good_rows_in_kind_order_before_body_placement() {
        let mut world = a_world(&TestClock::default());
        let vid = Vid::new(1);
        let (tx, mut inbox) = tokio::sync::mpsc::unbounded_channel();
        world
            .enter_world(
                "",
                vid,
                1,
                "P1",
                crate::client_registry::ClientOutbox::new(tx),
            )
            .unwrap();
        while inbox.try_recv().is_ok() {}
        world
            .characters
            .find_by_vid_mut(vid)
            .unwrap()
            .set_points(Some(crate::game_state::fixtures::points(100)));
        assert!(world.place_of(vid.raw()).is_none());
        world.load_arenas(&[quest::host::Arena {
            map_index: PLACE.1,
            start_a: (32, 32),
            start_b: (33, 33),
        }]);
        let speed = Affect::buff(200, common::point_slot::POINT_MOV_SPEED, 10, 0, 60, 0);
        let attack = Affect::buff(201, common::point_slot::POINT_ATT_SPEED, 20, 0, 60, 0);
        let keep = Affect::revive_invisible();
        for affect in [attack, keep, speed, speed] {
            world.add_affect(vid, affect);
            world
                .pc_points_mut(vid.raw())
                .unwrap()
                .affect_point_added(affect.apply_on, affect.value);
        }
        assert!(world.remove_loaded_arena_good_affects(vid, 42).is_empty());
        assert_eq!(world.affect_events[&vid].affects.len(), 4);
        assert_eq!(
            world.remove_loaded_arena_good_affects(vid, PLACE.1),
            [speed, speed, attack]
                .iter()
                .map(super::affect_remove_frame)
                .collect::<Vec<_>>()
        );
        assert_eq!(world.affect_events[&vid].affects.len(), 1);
        assert_eq!(world.affect_events[&vid].affects[0].kind, keep.kind);
        assert!(
            inbox.try_recv().is_err(),
            "the loading burst owns the frames"
        );
    }

    #[test]
    fn the_revive_invisible_flag_is_bit_twenty_seven_of_word_zero() {
        let affects = [Affect::revive_invisible()];
        assert_eq!(flags_of(&affects), [0x0800_0000, 0]);
    }

    #[test]
    fn a_flag_past_thirty_two_sets_the_second_word() {
        let affect = Affect {
            flag: 33,
            ..Affect::revive_invisible()
        };
        assert_eq!(flags_of(&[affect]), [0, 1]);
    }

    #[test]
    fn a_flag_of_zero_sets_nothing_and_no_affect_sets_nothing() {
        let affect = Affect {
            flag: 0,
            ..Affect::revive_invisible()
        };
        assert_eq!(flags_of(&[affect]), [0, 0]);
        assert_eq!(flags_of(&[]), [0, 0]);
    }

    /// A realtime row is not counted down: it holds its end second, and the tick at that
    /// second or after ends it, while a ticked row beside it loses its tick.
    #[test]
    fn a_realtime_affect_ends_at_its_second_and_is_not_counted_down() {
        let pickup = Affect::buff(AFFECT_PICKUP_DEACTIVE, 0, 0, 0, 1_000, 0);
        let mut affects = vec![pickup, Affect::revive_invisible()];
        assert!(count_down(&mut affects, 999).is_empty());
        assert_eq!(affects[0].remaining, 1_000);
        assert_eq!(left_of(&affects[0], 999), 1);
        let expired = count_down(&mut affects, 1_000);
        assert_eq!(expired.len(), 1);
        assert_eq!(expired[0].kind, AFFECT_PICKUP_DEACTIVE);
        assert_eq!(affects.len(), 1);
    }

    #[test]
    fn the_countdown_ends_the_revive_invisible_affect_on_the_fifth_tick() {
        let mut affects = vec![Affect::revive_invisible()];
        for _ in 0..4 {
            assert!(count_down(&mut affects, 0).is_empty());
            assert_eq!(affects.len(), 1);
        }
        let expired = count_down(&mut affects, 0);
        assert_eq!(expired.len(), 1);
        assert_eq!(expired[0].kind, AFFECT_REVIVE_INVISIBLE);
        assert_eq!(expired[0].remaining, 0);
        assert!(affects.is_empty());
    }

    #[test]
    fn a_treeless_entrant_gets_no_update_in_its_burst_and_its_affect_still_starts() {
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        // Map 77 is hosted by no index, so the body is placed treeless (V4).
        let _inbox = enter_on(&mut world, (PLACE.0, 77), 1, (5, 5), 12_345);
        assert_eq!(world.enter_revive_invisible(Vid::new(1)), None);
        assert_eq!(world.affect_flags_of(Vid::new(1)), [0x0800_0000, 0]);
    }

    /// The stamina `vid` has now, and the maximum it refills to.
    fn stamina_of(world: &GameState, vid: Vid) -> (i32, i32) {
        let points = world
            .characters()
            .find_by_vid(vid)
            .expect("the entrant is in the world")
            .points()
            .expect("the entrant has points");
        (points.stamina(), points.max_stamina())
    }

    #[test]
    fn the_stamina_refill_comes_on_the_seventy_fifth_idle_pulse_and_not_before() {
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let vid = Vid::new(1);
        // The body stops on Pulse 0 and its event starts there, due on 25, 50 and 75.
        let _inbox = enter_on(&mut world, PLACE, 1, (5, 5), 10);
        world.start_affect_event(vid);
        world.run_affect_events(25);
        world.run_affect_events(50);
        let (stamina, max) = stamina_of(&world, vid);
        assert!(stamina < max, "the entrant starts below its maximum");
        assert_eq!(
            stamina, 10,
            "50 idle Pulses is short of the 75 the refill waits"
        );
        world.run_affect_events(75);
        assert_eq!(
            stamina_of(&world, vid),
            (max, max),
            "75 idle Pulses refills it"
        );
    }

    #[test]
    fn a_body_stopped_a_pulse_late_is_refilled_on_the_hundredth_pulse_not_the_seventy_fifth() {
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let vid = Vid::new(1);
        // The event starts on Pulse 0, due on 25, 50, 75 and 100. The body stops on Pulse 1, so
        // its idle counts at those runs are 24, 49, 74 and 99.
        world.start_affect_event(vid);
        world.process_pulse(1);
        let _inbox = enter_on(&mut world, PLACE, 1, (5, 5), 10);
        world.run_affect_events(25);
        world.run_affect_events(50);
        world.run_affect_events(75);
        let (stamina, max) = stamina_of(&world, vid);
        assert_eq!(
            stamina, 10,
            "74 idle Pulses is short of the 75 the refill waits"
        );
        assert!(stamina < max, "the entrant is still below its maximum");
        world.run_affect_events(100);
        assert_eq!(
            stamina_of(&world, vid),
            (max, max),
            "99 idle Pulses refills it"
        );
    }

    #[test]
    fn two_revives_that_end_on_one_pulse_send_their_updates_in_the_order_they_started() {
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let mut watcher = enter_on(&mut world, PLACE, 3, (5, 5), 10_000);
        let _started_first = enter_on(&mut world, PLACE, 2, (6, 5), 10_000);
        let _started_second = enter_on(&mut world, PLACE, 1, (7, 5), 10_000);
        // Both start on Pulse 0, due on 25 and so on, and end together on the fifth tick, 125.
        // The VID order is the reverse of the order they started in.
        let _burst = world.enter_revive_invisible(Vid::new(2));
        let _burst = world.enter_revive_invisible(Vid::new(1));
        while watcher.try_recv().is_ok() {}
        for pulse in [25, 50, 75, 100, 125] {
            world.run_affect_events(pulse);
        }
        let updated: Vec<u32> = std::iter::from_fn(|| watcher.try_recv().ok())
            .filter(|frame| frame.first() == Some(&19))
            .map(|frame| u32::from_le_bytes(frame[1..5].try_into().expect("four bytes")))
            .collect();
        assert_eq!(updated, [2, 1], "the revive that started first ends first");
    }

    #[test]
    fn each_started_event_takes_the_next_sequence_number() {
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        world.start_affect_event(Vid::new(1));
        world.start_affect_event(Vid::new(2));
        let first = world.affect_events[&Vid::new(1)].sequence;
        let second = world.affect_events[&Vid::new(2)].sequence;
        assert!(
            second > first,
            "a later event runs after an earlier one due on the same Pulse"
        );
    }

    #[test]
    fn two_affects_that_end_together_leave_in_the_order_they_were_added() {
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let mut inbox = enter_on(&mut world, PLACE, 1, (5, 5), 10_000);
        let vid = Vid::new(1);
        // Two affects of different kinds, both on their last tick, so one run ends both.
        world.add_affect(
            vid,
            Affect {
                kind: 7,
                apply_on: 1,
                value: 0,
                flag: 0,
                remaining: 1,
                sp_cost: 0,
            },
        );
        world.add_affect(
            vid,
            Affect {
                kind: 9,
                apply_on: 2,
                value: 0,
                flag: 0,
                remaining: 1,
                sp_cost: 0,
            },
        );
        while inbox.try_recv().is_ok() {}
        world.run_affect_events(25);
        let removed: Vec<(u32, u8)> = std::iter::from_fn(|| inbox.try_recv().ok())
            .filter(|frame| frame.first() == Some(&127))
            .map(|frame| {
                let kind = u32::from_le_bytes(frame[1..5].try_into().expect("four bytes"));
                (kind, frame[5])
            })
            .collect();
        assert_eq!(
            removed,
            [(7, 1), (9, 2)],
            "the affects leave in the order they were added"
        );
    }

    /// A 20-second slow ends on its 20th tick: the move speed is back, with the remove
    /// and the flag update.
    #[test]
    fn a_slow_that_ends_gives_the_move_speed_back_with_a_remove_and_an_update() {
        use crate::loading_phase::{AFFECT_SLOW, AFF_SLOW, SLOW_MOV_SPEED, SLOW_TICKS};
        use common::point_slot as point;
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let mut inbox = enter_on(&mut world, PLACE, 1, (5, 5), 10_000);
        let vid = Vid::new(1);
        let before = world.move_speed_of(1);
        world.add_pc_affect(
            vid,
            Affect {
                kind: AFFECT_SLOW,
                apply_on: u8::try_from(point::POINT_MOV_SPEED).unwrap(),
                value: SLOW_MOV_SPEED,
                flag: AFF_SLOW,
                remaining: SLOW_TICKS,
                sp_cost: 0,
            },
            true,
        );
        assert_eq!(world.move_speed_of(1), (before - 30).max(0));
        while inbox.try_recv().is_ok() {}
        for tick in 1..=20 {
            world.run_affect_events(u64::try_from(tick).unwrap() * 25);
        }
        assert_eq!(world.move_speed_of(1), before);
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert!(heard.iter().any(|frame| frame.first() == Some(&0x7f)));
        assert!(heard.iter().any(|frame| frame.first() == Some(&19)));
    }

    /// An added stun stops a moving body at its spot: the start and destination are
    /// the spot, the fight pose ends, and the sync record goes around.
    #[test]
    fn a_stun_stops_a_moving_body_at_its_spot_with_a_sync_record() {
        use crate::game_state::fixtures::enter;
        use crate::loading_phase::{AFFECT_STUN, AFF_STUN, STUN_TICKS};
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let mut watcher = enter_on(&mut world, PLACE, 2, (6, 5), 10_000);
        let _entrant = enter(&mut world, 1, (5, 5), 10_000);
        assert!(world.goto(1, 50, 50));
        let vid = Vid::new(1);
        let spot = world.spot_of(1).unwrap();
        world.add_pc_affect(
            vid,
            Affect {
                kind: AFFECT_STUN,
                apply_on: 0,
                value: 0,
                flag: AFF_STUN,
                remaining: STUN_TICKS,
                sp_cost: 0,
            },
            true,
        );
        let body = world.bodies.get(&vid).unwrap();
        assert_eq!(body.motion.dest, (spot.x, spot.y));
        assert_eq!(body.motion.start, (spot.x, spot.y));
        assert!(!body.fighting);
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| watcher.try_recv().ok()).collect();
        assert!(heard.iter().any(|frame| frame.first() == Some(&0x05)));
    }

    /// A stun added over a running stun rewrites it in place: one row with the new
    /// duration, one remove and one add.
    #[test]
    fn a_stun_over_a_running_stun_rewrites_it_in_place() {
        use crate::loading_phase::{AFFECT_STUN, AFF_STUN, STUN_TICKS};
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let mut inbox = enter_on(&mut world, PLACE, 1, (5, 5), 10_000);
        let vid = Vid::new(1);
        let stun = Affect {
            kind: AFFECT_STUN,
            apply_on: 0,
            value: 0,
            flag: AFF_STUN,
            remaining: 1,
            sp_cost: 0,
        };
        world.add_pc_affect(vid, stun, true);
        world.run_affect_events(25);
        // The one-tick stun ran its tick; re-add it running, then overwrite it.
        world.add_pc_affect(vid, stun, true);
        while inbox.try_recv().is_ok() {}
        world.add_pc_affect(
            vid,
            Affect {
                remaining: STUN_TICKS,
                ..stun
            },
            true,
        );
        let event = world.affect_events.get(&vid).unwrap();
        let stuns: Vec<Affect> = event
            .affects
            .iter()
            .filter(|affect| affect.kind == AFFECT_STUN)
            .copied()
            .collect();
        assert_eq!(stuns.len(), 1);
        assert_eq!(stuns[0].remaining, STUN_TICKS);
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        let removes = heard
            .iter()
            .filter(|frame| frame.first() == Some(&0x7f))
            .count();
        let adds = heard
            .iter()
            .filter(|frame| frame.first() == Some(&0x7e))
            .count();
        assert_eq!((removes, adds), (1, 1));
    }

    /// A stood NPC for the non-player affect tests: race 101 at (3200, 3200).
    fn stood_npc(world: &mut GameState, vid: u32) {
        use crate::game_state::fixtures::{open_cells, region};
        use gamedata::mob_group::MobGroups;
        use gamedata::mob_locale_names::MobLocaleNames;
        use gamedata::mob_proto::{MobProtos, CHAR_TYPE_MONSTER};
        use std::sync::Arc;
        use world::npc::{MapNpcs, Npc, NpcVids, Respawner, FIRST_NPC_VID};
        let respawner = Respawner::new(
            Arc::new(MobProtos::from_rows(Vec::new())),
            Arc::new(MobGroups::default()),
            Arc::new(MobLocaleNames::parse(b"VNUM\tNAME\n").unwrap()),
            NpcVids::starting_at(FIRST_NPC_VID + 100),
        );
        world.install_respawner(respawner, open_cells());
        world.stand_npcs(
            PLACE.0,
            &region(),
            MapNpcs {
                npcs: vec![Npc {
                    vid,
                    vnum: 101,
                    race: 101,
                    char_type: CHAR_TYPE_MONSTER,
                    x: 3200,
                    y: 3200,
                    hp: 100,
                    max_hp: 100,
                    ..Npc::default()
                }],
                positions: Vec::new(),
                regens: Vec::new(),
            },
        );
    }

    /// A non-player slow ticks down and gives the speed back on its last tick with one
    /// neighbourhood update; the event ends with the last affect.
    #[test]
    fn a_npc_slow_ticks_down_and_ends_its_event() {
        use crate::loading_phase::{AFFECT_SLOW, AFF_SLOW, SLOW_MOV_SPEED};
        use common::point_slot as point;
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        stood_npc(&mut world, 1000);
        let mut inbox = enter_on(&mut world, PLACE, 1, (3100, 3200), 10_000);
        world.add_npc_affect(
            1000,
            Affect {
                kind: AFFECT_SLOW,
                apply_on: u8::try_from(point::POINT_MOV_SPEED).unwrap(),
                value: SLOW_MOV_SPEED,
                flag: AFF_SLOW,
                remaining: 2,
                sp_cost: 0,
            },
        );
        assert_eq!(
            world
                .npc_by_vid(1000)
                .unwrap()
                .fight
                .point(point::POINT_MOV_SPEED),
            -30
        );
        while inbox.try_recv().is_ok() {}
        let due = world.npc_affects[&1000].due;
        world.run_npc_affect_events(due);
        assert_eq!(world.npc_affects[&1000].affects[0].remaining, 1);
        assert_eq!(
            world
                .npc_by_vid(1000)
                .unwrap()
                .fight
                .point(point::POINT_MOV_SPEED),
            -30
        );
        while inbox.try_recv().is_ok() {}
        let due = world.npc_affects[&1000].due;
        world.run_npc_affect_events(due);
        assert_eq!(
            world
                .npc_by_vid(1000)
                .unwrap()
                .fight
                .point(point::POINT_MOV_SPEED),
            0
        );
        assert!(!world.npc_affects.contains_key(&1000));
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert_eq!(
            heard
                .iter()
                .filter(|frame| frame.first() == Some(&19))
                .count(),
            1,
            "one update: {heard:02x?}"
        );
        assert!(
            heard.iter().all(|frame| frame.first() != Some(&0x7e)),
            "no add for a non-player: {heard:02x?}"
        );
    }

    /// A non-player stun over a running stun rewrites it in place: one row, no add or
    /// remove, the words unchanged.
    #[test]
    fn a_npc_stun_over_a_running_stun_rewrites_it_in_place() {
        use crate::loading_phase::{AFFECT_STUN, AFF_STUN};
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        stood_npc(&mut world, 1000);
        let mut inbox = enter_on(&mut world, PLACE, 1, (3100, 3200), 10_000);
        let stun = Affect {
            kind: AFFECT_STUN,
            apply_on: 0,
            value: 0,
            flag: AFF_STUN,
            remaining: 4,
            sp_cost: 0,
        };
        world.add_npc_affect(1000, stun);
        let words = world.npc_affect_words(1000);
        while inbox.try_recv().is_ok() {}
        world.add_npc_affect(
            1000,
            Affect {
                remaining: 2,
                ..stun
            },
        );
        let event = world.npc_affects.get(&1000).unwrap();
        assert_eq!(event.affects.len(), 1);
        assert_eq!(event.affects[0].remaining, 2);
        assert_eq!(world.npc_affect_words(1000), words);
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert!(
            heard
                .iter()
                .all(|frame| !matches!(frame.first(), Some(0x7e | 0x7f))),
            "no add or remove: {heard:02x?}"
        );
    }

    /// `/invisible` on adds 203 with `AFF_INVISIBILITY` (flag 2, wire bit 1 = 0x2) and
    /// the infinite duration, then off takes it back: the add and the remove each ride
    /// with the update.
    #[test]
    fn the_invisible_line_adds_and_removes_the_203_with_the_flag_following() {
        use crate::loading_phase::{
            AFFECT_INVISIBILITY, AFF_INVISIBILITY, INFINITE_AFFECT_DURATION,
        };
        use protocol::gc_inventory::{HEADER_GC_AFFECT_ADD, HEADER_GC_CHARACTER_UPDATE};
        use protocol::gc_nested::GcAffectAdd;
        use protocol::gc_vid::HEADER_GC_AFFECT_REMOVE;
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let mut inbox = enter_on(&mut world, PLACE, 1, (3100, 3200), 10_000);
        while inbox.try_recv().is_ok() {}
        let vid = Vid::new(1);
        world.toggle_invisible(vid);
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        let add = heard
            .iter()
            .find(|record| record.first() == Some(&HEADER_GC_AFFECT_ADD.value()))
            .expect("the add rides");
        let element = GcAffectAdd::decode(add).unwrap().element;
        assert_eq!(element.affect_type, AFFECT_INVISIBILITY);
        assert_eq!(element.flag, AFF_INVISIBILITY);
        assert_eq!(element.duration, INFINITE_AFFECT_DURATION);
        assert!(
            heard
                .iter()
                .any(|record| record.first() == Some(&HEADER_GC_CHARACTER_UPDATE.value())),
            "the update rides: {heard:02x?}"
        );
        assert_eq!(world.affect_flags_of(vid), [0x2, 0]);
        world.toggle_invisible(vid);
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert!(
            heard
                .iter()
                .any(|record| record.first() == Some(&HEADER_GC_AFFECT_REMOVE)),
            "the remove rides: {heard:02x?}"
        );
        assert!(
            heard
                .iter()
                .any(|record| record.first() == Some(&HEADER_GC_CHARACTER_UPDATE.value())),
            "the update rides back: {heard:02x?}"
        );
        assert_eq!(world.affect_flags_of(vid), [0, 0]);
    }

    /// `/affect_remove` with one word lists the named character's affects after
    /// the two syntax lines; with two words the type-and-point rows go and the
    /// success line answers.
    #[test]
    fn the_affect_remove_line_lists_then_removes() {
        use crate::game_state::fixtures::enter;
        use protocol::gc_chat::{GcChat, CHAT_TYPE_INFO};
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let mut inbox = enter(&mut world, 1, (3100, 3200), 10_000);
        let mut _other = enter(&mut world, 2, (3100, 3200), 10_000);
        world.toggle_invisible(Vid::new(1));
        while inbox.try_recv().is_ok() {}
        let texts = |frames: Vec<Vec<u8>>| {
            frames
                .into_iter()
                .filter(|frame| frame.first() == Some(&4))
                .map(|frame| {
                    let chat = GcChat::decode(&frame).unwrap();
                    assert_eq!(chat.chat_type, CHAT_TYPE_INFO);
                    String::from_utf8(chat.text).unwrap()
                })
                .collect::<Vec<_>>()
        };
        world.affect_remove(Vid::new(1), b"P2");
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert_eq!(
            texts(heard),
            [
                "Syntax: /affect_remove <player name>",
                "Syntax: /affect_remove <type> <point>",
                "-- Affect List of P2 -------------------------------",
                "Type Point Modif Duration Flag",
            ]
        );
        world.affect_remove(Vid::new(1), b"203 0");
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        let chats = texts(heard);
        assert_eq!(chats, ["Affect successfully removed"]);
        assert_eq!(world.affect_flags_of(Vid::new(1)), [0, 0]);
        world.affect_remove(Vid::new(1), b"203 0");
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        assert_eq!(texts(heard), ["Not affected by that type and point"]);
    }

    /// Seeds one affect of `kind` on `vid`: `value` on `point` with `flag`, 100 ticks left.
    fn seed_affect(world: &mut GameState, vid: Vid, kind: u32, point: u8, value: i32, flag: u32) {
        world.add_affect(
            vid,
            Affect {
                kind,
                apply_on: point,
                value,
                flag,
                remaining: 100,
                sp_cost: 0,
            },
        );
    }

    /// `/do_clear_affect` keeps the silence, the premium span with the war flag and
    /// the entry invisibility, and every other listed row but the top row, which the
    /// first uncompute strips below 120; each other row answers its remove packet,
    /// then uncomputes — invisibility among them, since the call passes no owner.
    /// One update goes out for the flag move, and the hit points clamp to the
    /// lowered maximum.
    #[test]
    fn the_clear_affect_line_keeps_the_listed_rows_and_takes_the_rest() {
        use crate::loading_phase::{
            AFFECT_BLEND_POTION_LAST, AFFECT_BLOCK_CHAT, AFFECT_GUILD_BONUS_LAST,
            AFFECT_INVISIBILITY, AFFECT_MULTI_FARM_PREMIUM, AFFECT_PICKUP_ENABLE,
            AFFECT_PLAYER_TOP_3, AFFECT_POISON, AFFECT_PREMIUM_END, AFFECT_STUN,
            AFFECT_SUNGMA_FIRST, AFFECT_WAR_FLAG, AFFECT_WORLD_BOSS_REWARD, AFF_INVISIBILITY,
        };
        use common::point_slot as point;
        use protocol::gc_inventory::HEADER_GC_CHARACTER_UPDATE;
        use protocol::gc_vid::HEADER_GC_AFFECT_REMOVE;
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let mut inbox = enter_on(&mut world, PLACE, 1, (3100, 3200), 10_000);
        while inbox.try_recv().is_ok() {}
        let vid = Vid::new(1);
        let kept = [
            AFFECT_BLOCK_CHAT,            // the silence
            600,                          // the no-clear band's far end
            AFFECT_BLEND_POTION_LAST,     // the renewal blend span's far end
            AFFECT_PREMIUM_END,           // the no-save premium span's far end
            AFFECT_WAR_FLAG,              // the war flag
            AFFECT_REVIVE_INVISIBLE,      // the entry invisibility
            AFFECT_SUNGMA_FIRST,          // the conqueror span's start
            AFFECT_GUILD_BONUS_LAST,      // the kept guild bonuses' far end
            AFFECT_MULTI_FARM_PREMIUM,    // the multi-farm row
            AFFECT_WORLD_BOSS_REWARD + 1, // the daily world-boss row
            AFFECT_PLAYER_TOP_3,          // the top-player span's far end
            AFFECT_PICKUP_ENABLE + 1,     // the deactive pickup row
        ];
        for kind in &kept {
            seed_affect(&mut world, vid, *kind, 0, 0, 0);
        }
        seed_affect(&mut world, vid, AFFECT_INVISIBILITY, 0, 0, AFF_INVISIBILITY);
        seed_affect(
            &mut world,
            vid,
            AFFECT_STUN,
            u8::try_from(point::POINT_MOV_SPEED).unwrap(),
            10,
            5,
        );
        seed_affect(
            &mut world,
            vid,
            AFFECT_POISON,
            u8::try_from(point::POINT_MAX_HP).unwrap(),
            50,
            0,
        );
        world.change_pc_point(vid, point::POINT_MAX_HP, 50, false);
        world.change_pc_point(vid, point::POINT_HP, 10_000, false);
        while inbox.try_recv().is_ok() {}
        world.run_clear_affect(vid);
        let heard: Vec<Vec<u8>> = std::iter::from_fn(|| inbox.try_recv().ok()).collect();
        let removes: Vec<u32> = heard
            .iter()
            .filter(|frame| frame.first() == Some(&HEADER_GC_AFFECT_REMOVE))
            .map(|frame| u32::from_le_bytes(frame[1..5].try_into().unwrap()))
            .collect();
        // The clear uncomputes each taken row, and each uncompute strips the held
        // top row below 120 (`ComputeAffect`, `G/char_affect.cpp:811-826`), so the
        // top row's remove rides with the first taken row's.
        assert_eq!(
            removes,
            [
                AFFECT_INVISIBILITY,
                AFFECT_PLAYER_TOP_3,
                AFFECT_STUN,
                AFFECT_POISON
            ]
        );
        assert!(
            heard
                .iter()
                .any(|frame| frame.first() == Some(&HEADER_GC_CHARACTER_UPDATE.value())),
            "the update rides: {heard:02x?}"
        );
        let left: Vec<u32> = world.affect_events[&vid]
            .affects
            .iter()
            .map(|affect| affect.kind)
            .collect();
        let kept: Vec<u32> = kept
            .into_iter()
            .filter(|kind| *kind != AFFECT_PLAYER_TOP_3)
            .collect();
        assert_eq!(left, kept);
        let points = world.characters.find_by_vid(vid).unwrap().points().unwrap();
        assert_eq!(points.hp(), points.max_hp());
    }

    /// The keep predicate's span ends: each listed span's far end stays, the
    /// conqueror span ends before its immune, and the fifth guild bonus goes.
    #[test]
    fn the_clear_keep_predicate_holds_its_span_ends() {
        use crate::loading_phase::{
            AFFECT_BLEND_POTION_FIRST, AFFECT_GUILD_BONUS_FIRST, AFFECT_GUILD_BONUS_LAST,
            AFFECT_PICKUP_ENABLE, AFFECT_PLAYER_TOP_1, AFFECT_PREMIUM_START, AFFECT_SUNGMA_END,
            AFFECT_WORLD_BOSS_REWARD,
        };
        assert!(super::clear_affect_keeps(AFFECT_BLEND_POTION_FIRST));
        assert!(super::clear_affect_keeps(AFFECT_GUILD_BONUS_FIRST));
        assert!(super::clear_affect_keeps(AFFECT_PLAYER_TOP_1));
        assert!(super::clear_affect_keeps(AFFECT_PREMIUM_START));
        assert!(!super::clear_affect_keeps(AFFECT_SUNGMA_END));
        assert!(super::clear_affect_keeps(AFFECT_WORLD_BOSS_REWARD));
        assert!(super::clear_affect_keeps(AFFECT_PICKUP_ENABLE));
        assert!(!super::clear_affect_keeps(AFFECT_GUILD_BONUS_LAST + 1));
    }

    #[test]
    fn the_tick_strips_a_weaponless_aura_and_keeps_an_armed_one() {
        use common::enums::EWearPositions;
        use common::item_slots::{EWindows, INVENTORY_MAX_NUM};
        use gamedata::item_kind::{ITEM_WEAPON, WEAPON_SWORD};
        use protocol::item_pos::ItemPos;
        use world::item::Item;
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let unarmed = Vid::new(1);
        let mut bare = enter_on(&mut world, PLACE, 1, (5, 5), 10);
        let sword = world
            .protos
            .rows()
            .iter()
            .find(|proto| proto.item_type == ITEM_WEAPON && proto.sub_type == WEAPON_SWORD)
            .expect("the protos hold a sword")
            .vnum;
        let mut blade = Item::new(11, sword);
        blade.set_size(1).unwrap();
        let cell = INVENTORY_MAX_NUM + EWearPositions::Weapon as u16;
        let (mut armed_inbox, _) = crate::game_state::fixtures::enter_seeing_with(
            &mut world,
            PLACE,
            2,
            (6, 6),
            10,
            &[(ItemPos::new(EWindows::Inventory as u8, cell), blade)],
        );
        let armed = Vid::new(2);
        assert!(world.wears_weapon(armed), "the control wears its sword");
        assert!(!world.wears_weapon(unarmed), "the bare entrant wears none");
        for vid in [unarmed, armed] {
            world.add_pc_affect(
                vid,
                Affect::buff(
                    super::SKILL_GWIGEOM,
                    common::point_slot::POINT_NONE,
                    0,
                    crate::loading_phase::AFF_GWIGUM,
                    60,
                    0,
                ),
                false,
            );
        }
        while bare.try_recv().is_ok() {}
        while armed_inbox.try_recv().is_ok() {}
        world.run_affect_events(25);
        assert!(
            world
                .affect_events
                .get(&unarmed)
                .is_none_or(|event| event.affects.is_empty()),
            "the weaponless aura goes"
        );
        assert_eq!(
            world.affect_events[&armed].affects.len(),
            1,
            "the armed aura stays"
        );
        let mut saw_remove = false;
        while let Ok(frame) = bare.try_recv() {
            if frame.first() == Some(&protocol::gc_vid::HEADER_GC_AFFECT_REMOVE) {
                saw_remove = true;
            }
        }
        assert!(saw_remove, "the strip answers the aura's remove packet");
    }

    #[test]
    fn the_tick_strips_guild_band_rows_outside_a_war_and_keeps_the_edges() {
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let vid = Vid::new(1);
        let mut inbox = enter_on(&mut world, PLACE, 1, (5, 5), 10);
        for kind in [150, 152, 157, 162, 163] {
            world.add_pc_affect(
                vid,
                Affect::buff(kind, common::point_slot::POINT_NONE, 0, 0, 60, 0),
                false,
            );
        }
        while inbox.try_recv().is_ok() {}
        // The guildless hold no war, so 152, 157 and 162 go; 150 and 163 stay.
        world.run_affect_events(25);
        let mut kinds: Vec<u32> = world.affect_events[&vid]
            .affects
            .iter()
            .map(|affect| affect.kind)
            .collect();
        kinds.sort_unstable();
        assert_eq!(kinds, [150, 163]);
        let mut removes = 0;
        while let Ok(frame) = inbox.try_recv() {
            if frame.first() == Some(&protocol::gc_vid::HEADER_GC_AFFECT_REMOVE) {
                removes += 1;
            }
        }
        assert_eq!(removes, 3, "each stripped band row answers its remove");
    }

    /// The tick syncs a live premium row to `expiry - now + 1` and removes a lapsed
    /// one with its remove packet (`ProcessAffect`'s premium arm,
    /// `G/char_affect.cpp:343-363`): the 507 rows stand for the five held kinds.
    #[test]
    fn the_tick_syncs_a_live_premium_and_removes_a_lapsed_one() {
        use crate::loading_phase::AFFECT_PREMIUM_PRIVATE_SHOP;
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let live = Vid::new(1);
        let mut live_inbox = enter_on(&mut world, PLACE, 1, (5, 5), 10);
        let dead = Vid::new(2);
        let mut dead_inbox = enter_on(&mut world, PLACE, 2, (6, 6), 10);
        let now = i64::from(super::wall_now());
        let _live_expiry = world.shop_premium_expiry.insert(live, now + 100);
        let _dead_expiry = world.shop_premium_expiry.insert(dead, now - 10);
        for vid in [live, dead] {
            world.add_pc_affect(
                vid,
                Affect::buff(
                    AFFECT_PREMIUM_PRIVATE_SHOP,
                    common::point_slot::POINT_NONE,
                    0,
                    0,
                    60,
                    0,
                ),
                false,
            );
        }
        while live_inbox.try_recv().is_ok() {}
        while dead_inbox.try_recv().is_ok() {}
        world.run_affect_events(25);
        let synced = world.affect_events[&live]
            .affects
            .iter()
            .find(|affect| affect.kind == AFFECT_PREMIUM_PRIVATE_SHOP)
            .map_or(0, |affect| affect.remaining);
        assert!(
            (99..=102).contains(&synced),
            "a live row rewrites to remain + 1: {synced}"
        );
        assert!(
            world.affect_events.get(&dead).is_none_or(|event| event
                .affects
                .iter()
                .all(|affect| affect.kind != AFFECT_PREMIUM_PRIVATE_SHOP)),
            "a lapsed row goes"
        );
        let mut saw_remove = false;
        while let Ok(frame) = dead_inbox.try_recv() {
            if frame.first() == Some(&protocol::gc_vid::HEADER_GC_AFFECT_REMOVE) {
                saw_remove = true;
            }
        }
        assert!(saw_remove, "the lapsed row answers its remove");
    }

    #[test]
    fn an_expiry_that_moves_only_speed_still_updates_the_view() {
        let clock = TestClock::default();
        let mut world = a_world(&clock);
        let vid = Vid::new(1);
        let mut inbox = enter_on(&mut world, PLACE, 1, (5, 5), 10);
        world.add_pc_affect(
            vid,
            Affect::buff(200, common::point_slot::POINT_MOV_SPEED, 10, 0, 1, 0),
            false,
        );
        while inbox.try_recv().is_ok() {}
        world.run_affect_events(25);
        assert!(
            world
                .affect_events
                .get(&vid)
                .is_none_or(|event| event.affects.is_empty()),
            "the one-tick row expires"
        );
        let mut saw_update = false;
        while let Ok(frame) = inbox.try_recv() {
            if frame.first() == Some(&protocol::gc_inventory::HEADER_GC_CHARACTER_UPDATE.value()) {
                saw_update = true;
            }
        }
        assert!(saw_update, "the speed-only expiry updates the view");
    }
}
