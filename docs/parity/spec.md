# Parity inventory

Status: ready-for-agent

Everything the legacy server does that a client can observe, one row per item, each with a
porting status. Build step 2 (`docs/STATUS.md`). The Rewrite reaches Parity when every row is
`ported` or `unused` and the owner's play test agrees. What is left, and in which order, is in
`docs/STATUS.md`, "Next steps".

## Tables

| file | rows | kept by | what one row is |
|---|---|---|---|
| `client-packets.md` | 111 | generated | A client header handled in one phase, plus the two framing rules (`cg.any.*`) |
| `sub-headers.md` | 113 | generated | One sub-command a game-phase handler dispatches on |
| `server-records.md` | 134 | generated | A record the client decodes (from the client's registration table) |
| `commands.md` | 267 | generated | A chat command in the live `cmd_info` table |
| `quest-api.md` | 699 | generated | A Lua function the quest runtime registers |
| `timed-events.md` | 99 | generated | A timed event function |
| `quests.md` | 62 | generated | A quest script (51) or a quest library (11) |
| `item-use.md` | 292 | generated | One `case` arm of `UseItemEx`, or one of its limit checks |
| `points.md` | 320 | generated | One arm of `PointChange` (190) or `ApplyPoint` (130) |
| `skill-arms.md` | 73 | generated | One arm of a per-skill switch in `G/char_skill.cpp` |
| `systems.md` | 116 | by hand | A system: the behaviour behind the entry points above |
| `gamedata.md` | 45 | by hand | A Game data file or table and its reader |
| **total** | **2,331** | | |

The generated rows come from the **live** legacy source only: `tools/active.py` runs the C
preprocessor over each file with the legacy build's defines (FreeBSD, clang, i386, `NDEBUG`,
`prodomodefines.h`, and every non-guard define in the headers), so an arm behind an undefined
switch or `#if 0` is not listed. Its controls: `#if 0` and `__WIN32__` blocks are dropped, and
`__SASH_SYSTEM__`, `__FreeBSD__`, and `ENABLE_QUEST_DIE_EVENT` blocks are kept.

## Regenerating

```bash
python3 docs/parity/tools/gen.py
```

The generator keeps the `status`, `scenario`, and `note` cells of every ID it finds again, and
names every ID that disappeared from the source. Only those three columns may be edited in a
generated table. Run it with `PYTHONDONTWRITEBYTECODE=1`, or delete `tools/__pycache__` after.

## Statuses

| status | meaning |
|---|---|
| `missing` | Nothing in the Rewrite. The note ends with `Left:`, as a `partial` note does. |
| `codec` | The wire codec exists and is golden-byte tested; nothing sends or handles it. |
| `partial` | Some of the behaviour exists; no scenario proves the rest. The note ends with `Left:` and the items still missing, each checkable against the legacy source (direction review, ledger 679). A note that only logs what past sections added says nothing about what is left and is rewritten. |
| `ported` | A scenario in `crates/prodomo/tests/parity.rs` passes. The `scenario` cell names its test function. |
| `unused` | Legacy never reaches it. The note gives the evidence, with its controls. The owner accepted the `unused` rows in bulk on 2026-11-15, without a row-by-row confirmation; a row the play test reaches is reopened. |

A `ported` row must name a scenario, and only a `ported` row may. The test
`inventory_rows_keep_the_rules` enforces that, that IDs are unique across all tables, and that
each named scenario exists; it runs in every `cargo test`.

## Acceptance

A row is `ported` when its scenario starts the real `prodomo` binary (`parity::Server`), plays
the client's bytes over TCP (`parity::Client`), and checks the answers against golden bytes taken
from the legacy source's field order. A scenario proves the row it is named in; a system row is
ported when its scenario covers the system's behaviour, not only one of its entry points. The
scenarios need a store and run only when `DATABASE_URL` is set, like every database test.

Where a binary scenario is impractical, a world or unit test proves a row instead (owner,
2026-10-14). An ore vein, for one, ends 7 to 15 minutes after it stands, and no config shortens
that. Its `scenario` cell is `path::name`, the test's file relative to `crates/` and its
function, and `inventory_rows_keep_the_rules` checks that the file holds `#[test] fn name()`.
The row's note says why no binary scenario proves it.

A scenario proves a row in the mode the Rewrite ships: a new scenario runs with
`test_server = false` and grants the GM level it needs (ADR-0007). The scenarios written before
ledger 679 still start in the test-server mode through the harness default
(`crates/parity/src/server.rs`, `SCENARIO_GAME_DEFAULTS`); `docs/STATUS.md` package C4 moves them.

## Client Parity

`client/` holds the Godot client's inventory (ADR-0009): everything the Reference client does,
from its frozen source under the repository's `client/`. Its statuses are the ones above;
`codec` is not used.

| file | rows | kept by | what one row is |
|---|---|---|---|
| `client/modules.md` | 1,496 | generated | A function a C++ Python module exports, or one module's constants |
| `client/net-recv.md` | 168 | generated | A server record one network phase dispatches |
| `client/net-send.md` | 147 | generated | A `CPythonNetworkStream` function that sends a record (an overload is `.2`) |
| `client/ui-modules.md` | 429 | generated | A `root/*.py` module, or its last definition of a top-level class |
| `client/uiscript.md` | 146 | generated | A window layout script |
| `client/engine.md` | 50 | by hand | A system in a C++ library |

```bash
PYTHONDONTWRITEBYTECODE=1 python3 docs/parity/tools/gen_client.py
```

Only C++ the Reference client's release build compiles is listed: `tools/gen_client.py` runs
`tools/active.py` with the MSVC x86 defines of `UserInterface.vcxproj`'s Release configuration,
`LOCALE_INC.H`, and every non-guard define in the client's headers. It checks its controls
before it writes anything: `chr.SetSash` (behind the defined `ENABLE_SASH_SYSTEM`) is listed,
and `privateShop.GetItemRefineElement` and `item.IsSealScroll` (behind switches nothing defines)
are not, though their names are in the source.

A client row is `ported` when a headless Godot test passes that drives the Godot client the
way a player does, through its windows and input, against the real `prodomo` binary where it
needs a server. A test that writes records by hand proves no client row. The `scenario` cell
is `godot_client/tests/<script>.gd::<function>`; `client_inventory_rows_keep_the_rules` checks
the rules above and that the script defines the function.

## Findings for the owner

- **The adminpage is unreachable in legacy.** `HEADER_CG_TEXT` (64) is registered
  (`G/packet_info.cpp:98`), but no phase analyzer handles it; `IsAdminPage` and
  `IsEmptyAdminPage` (`G/input.cpp:24-37`) have no callers; the password is only set and logged
  in `G/config.cpp`. Row `sys.adminpage`. If the owner agrees, it is `unused`, and the decision
  that it stays off until configured is moot.
- **`monkey_dungeon.lua` is never loaded** (row `data.lua.unread` covers only that file since
  ledger 402, which found `BlueDragon.lua` is dofiled by `settings.lua:174` and so is the
  `BlueDragonSetting` the binder reads). `MapProperty.txt`, `charset.txt`, and
  `pet_skill_names.txt` have no reader either. Rows `data.map.property`,
  `data.locale.charset`, `data.locale.names`.
- **`questlib_extra.lua` and `questing.lua` are never loaded, and only `qc` reads
  `quest_functions`** (ledger 227). Rows `questlib.questlib_extra`, `questlib.questing`,
  `questlib.quest_functions`. `questlib_extra.lua` holds the only setter of
  `item_drop_limit_time`, so ledger 217's one-second drop limit waits for the owner's value.
- **`HEADER_CG_STATE_CHECKER` (0xce) is served in the handshake phase**, before auth: it is the
  Channel status list on the login screen. Row `sys.net.channel_status`.
- **`ENVANTER_BLACK` (0xe2)** is a client header without the `HEADER_CG_` prefix
  (inventory expansion). The first extraction missed it; the generator now matches every name in
  `crates/protocol/src/cg_inventory.rs`.
