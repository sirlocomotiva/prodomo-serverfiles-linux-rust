# The Godot client is a port of the Reference client

Status: accepted (owner, 2026-11-28)

The owner moved the Godot client into this repository (`godot_client/`) and decided that it is a
faithful port of the Reference client, not a new client. Until now it was a loose
reimplementation: hand-built windows in an invented look, about a third of the server's records
handled, and systems such as exchange, safebox, party and guild absent. A real defect (every
swing sent as a skill cast, so no hit did damage) passed its only live test, because that test
sent hand-built records instead of playing through the client.

The Rewrite reached Parity on the server by working from a frozen reference, a Parity inventory
generated from it, and scenarios as proof. The Godot client is ported the same way.

## Decision

- **The Reference client source is the client's behavioural reference.** Its C++ text and Python
  UI are frozen under `client/` (see `client/README.md`) and are never modified, as `server/` is
  never modified.
- **Client Parity:** in front of the same server, the Godot client looks and behaves as the
  Reference client does: the same windows, layouts, images, text, input and records. Every
  difference is a recorded Divergence.
- **The structure follows the original's three layers, under the same names:** the engine
  (EterLib, GameLib, EffectLib and the rest), the modules the C++ exports to Python (`net`,
  `player`, `item`, `chr`, `wndMgr`, ...), and the Python UI (`root/*.py`).
  - The modules and the UI are ported by hand to GDScript, file for file and function for
    function.
  - The window layouts are not ported by hand. The Godot client reads the original
    `uiscript/*.py` files.
- **ADR-0008 applies to the client:** a mistake in the Reference client is fixed as it is ported
  and recorded (a Defect, and a Divergence when a player can tell). Odd but deliberate behaviour
  is a Quirk and stays.
- **The Godot client ships on macOS** (Apple Silicon).

## Considered options

- **Keep improving the existing client as problems are found.** Rejected: nothing would say how
  much is left, and each gap surfaced only in play.
- **Embed a Python runtime and run `root/*.py` unchanged.** Rejected by the owner in favour of a
  hand port to GDScript.
- **A new design with the original's behaviour.** Rejected: the owner wants the original look.

## Consequences

- Supersedes the 2026-11-15 amendment of ADR-0001 where it says the Reference client "is not in
  this repository and will not be" and that a Godot client is "no part of this contract". ADR-0001's
  wire contract is unchanged: the Rewrite still serves the unmodified Reference client, and the
  Reference client remains the server's play-test client.
- A Client Parity inventory (`docs/parity/client/`) is generated from `client/` and closed row by
  row, like the server's.
- A client row is proven by a headless Godot test that drives the Godot client as a player does
  (clicks, drags, keys), against the real `prodomo` binary where it needs a server. A test that
  writes records by hand proves a codec, not a row.
- The existing hand-built windows are deleted as the ported windows replace them.
- Gates gain the Godot checks (`tools/gates.sh`), and the ledger records client sections as it
  does server sections.

## Amendments

- **2026-11-29 (ADR-0011):** Supersedes the clause that the Godot client reads the original
  `uiscript/*.py` files at run time. All 143 valid layouts are compiled ahead of time to pure
  GDScript under `godot_client/ui/layouts/` (`UILayouts`, loaded by `ui.UILayoutLoader`), and no
  Python runtime or evaluator ships in the client.
