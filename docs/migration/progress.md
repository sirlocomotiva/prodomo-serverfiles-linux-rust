# Migration progress

Read this first after a compaction or in a new session. The goal is
`docs/migration/migration-goal.md`; this folder was `.scratch/migration/` until ledger 745. This
file is rewritten after every section and goes into the section's commit.

## Where it stands

- The last section is **ledger 754**. Packages A–D are closed; Package E (the owner's play test)
  waits on the owner. **Package G** (the Godot client, ADR-0009, ADR-0010, ADR-0011) is **closed**:
  Client Parity stands at 2,282 `ported`, 0 `partial`, 154 `unused`, 0 `missing`, of 2,436
  (`net-recv.md` 135/33, `net-send.md` 141/6, `ui-modules.md` 379/50, `modules.md` 1,436/60,
  `engine.md` 48/2, `uiscript.md` 143/3). The section proved the last mile live (new 1P/2P suites
  `test_live_net_combat_social_guild.gd`, `test_live_net_phases_and_intro.gd`,
  `test_live_net_prodomo_systems.gd` incl. the 21-run S6 two-client saga, v21 green both roles),
  wire-audited every network row, fixed the CG 245 alias + shop `SET_ITEM`s + sash slot +
  shop-search width skews, filed two deferred Rewrite bugs found live (post-warp HP transient,
  client equip-window desync — NOT legacy Defects, no STATUS rows), and ran the full Godot, live
  E2E, and Rust gates plus the macOS `.app` bundle. Next: fix the two deferred bugs (Rust
  warp-HP scenario + snapshot fix; client equip notify), then **G7** (the owner's play test).
- Godot client conventions: `godot_client/PORTING.md` (updated for ADR-0011 pure GDScript). Gates:
  `tools/godot_gates.sh` (all 41 suites + script compile check + 0 unexpected `SCRIPT ERROR`
  gate) and `tools/live_e2e_gate.sh` (live Rust `prodomo` + scratch Postgres 18 + 7 headless Godot
  suites / 8 live clients: `test_net_intro`, `test_intro`, `test_live_e2e`,
  `test_live_g45_gameplay`, `test_live_g6_world3d`, `test_live_g5_systems`, and 2-player
  `test_live_g5_2p_social_commerce`) on the host (Godot 4.7.2 at `/Applications/Godot.app`).
- Parity: 1,812 `ported`, 520 `unused`, 0 open, of 2,332 server rows (615 scenarios). Client
  Parity: 2,282 `ported`, 0 `partial`, 154 `unused`, 0 `missing`, of 2,436. **Package G closed.**
- `AGENTS.md` ("WORKSPACE") has the map of everything outside the crates; "TEST HYGIENE" has the
  rules a test and a session follow so nothing is left behind; "SCENARIO TIMING" has the rules
  that keep a scenario passing in a full run.
- Gates: `tools/gates.sh <output-dir>`, then read `<output-dir>/summary.txt`. It fails on a
  failed gate and on anything the tests left (`temp-files`, `servers`, `scratch-dbs`, `cores`),
  and prints the `allows` count, which may not rise.
- Mutation sweeps: `tools/mutate.py`, on a copy of the tree under `.tmp/`.
- Probes: `tools/probes/` (its README says how to build one).
- History, never a rule: `docs/STATUS_HISTORY.md`, `docs/PROTOCOL_NOTES_HISTORY.md`.
- A finished issue, a research note or a one-off script is not kept in the tree. `.tmp/` is
  ignored and is emptied when a section lands; nothing tracked may cite a file in it.

## Owner decisions in force

- 2026-10-14: an in-memory test may prove a row when a binary scenario is impractical; Defects
  and backdoors are fixed, not carried over; Channel 1 and the Shared Channel run.
- 2026-10-15: mutation sweeps wait for a stronger machine. Answered 2026-11-15: this 16-core
  machine is the one, so package C7's sweeps by risk may start. The 450 deferred per-section
  sweeps are **not** owed any more.
- 2026-11-15: the play test is last and out of scope until the owner opens it; the test-server
  mode ships off (ADR-0007); the save cycle is 10 seconds; the `unused` rows stand; ADR-0006 is
  accepted; `change_empire.lua` is fixed, the one edit to a quest source (ADR-0004); the drop
  limit is 1000 ms; the game logs to keep are in `docs/STATUS.md`.
- 2026-11-15 (ADR-0008): a legacy bug, inconsistency, vulnerability or backdoor is fixed while
  porting, without a question, and recorded; never ported "provisionally". Odd but deliberate
  behaviour stays as a Quirk. A difference the Rewrite's own design causes is not an
  improvement. A quest source is edited only where a mistake stops a script (ADR-0004).

## The machine

- On the macOS machine (since ledger 746), the Rust gates run in Podman
  (`rust:1.100.0-bookworm`, volumes `prodomo-cargo-registry`, `prodomo-target`,
  `prodomo-rustup`, network `prodomo-net`, output in `/var/tmp/gates` copied to `.tmp/`), and
  `prodomo-pg18` answers on `prodomo-net`; the Godot gates run on the host.
- 16 cores, 30 GB. Rust 1.100.0 comes from rustup through `rust-toolchain.toml`: use
  `~/.cargo/bin/cargo` (put `~/.cargo/bin` first in `PATH`). `/usr/bin/cargo` is the
  distribution's 1.85.1 and must not build this tree; `tools/gates.sh` refuses it.
- PostgreSQL 18 is the Podman container `prodomo-pg18` on `127.0.0.1:55432`. There is no `psql`
  on the host: use `podman exec prodomo-pg18 psql -U prodomo -d prodomo`.
- `i686-linux-gnu-g++-12` 12.4.0 is installed (ledger 680); package C8 probes the records.
- `docker-compose.yml` builds and starts with Podman or Docker (ledgers 680 & 745). The images
  `rust:1.100.0-bookworm`, `debian:bookworm-slim` and `localhost/prodomo:local` are on the
  machine. With Podman, never `podman compose restart`: it ended the server without the SIGTERM.
- rustup has the one toolchain, `1.100.0`; the 1.85.1 image and toolchain are removed (685).
- Clean since ledger 683 (and ledger 745): no scratch database, no test server, no `prodomo-*`
  entry in `/tmp`, no Git worktree but the main one, and no `.tmp/` or `.scratch/` leftovers.

## Left running or uncommitted

Nothing is left running (`prodomo-pg18` stays up for the next session; the w2c/iso live servers and the gates container are stopped and removed). Ledger 754 is committed and pushed.
