# Pure GDScript Godot client (no runtime Python emulation or `.py` layout execution)

Status: accepted (owner, 2026-11-29)

ADR-0009 ported the Reference client's C++ engine, modules, and `root/*.py` UI to GDScript while
keeping two Python-emulation layers at run time:

1. A hand-written Python 2 tokenizer, parser, and AST evaluator (`godot_client/ui/pyscript/`) that
   read and executed the original `uiscript/*.py` and `locale/common/ui/*.py` layout scripts on the
   fly.
2. A dynamic module-lookup reflection layer (`PyModules.find` / `getattr` / `setattr` /
   `call_function`) so partially ported scripts could refer to unported modules without failing
   GDScript compilation.

With every C++ module and every UI window now ported to GDScript, both layers are dead weight and
work against the point of the port: converting the C++ and Python client cleanly into Godot and
GDScript. Keeping a Python parser and dynamic module dispatcher inside Godot slows loading, hides
wiring mistakes (such as inner-class lookups and case mismatches) behind `Variant` reflection until
run time, and keeps `.py` execution in the shipped client.

## Decision

- **Zero Python runtime, parser, evaluator, or `.py` execution in the Godot client.**
  - `godot_client/ui/pyscript/` (`py_tokenizer.gd`, `py_parser.gd`, `py_eval.gd`, `pyscript.gd`,
    `py_modules.gd`) is deleted.
  - The Godot client never reads or evaluates `.py` files at run time.
- **All 143 valid UI layouts are converted ahead of time to pure GDScript.**
  - Every valid `client/root/uiscript/*.py` and `client/locale/common/ui/*.py` layout is converted
    offline into a compiled GDScript layout builder under `godot_client/ui/layouts/` and registered
    in `godot_client/ui/layouts/ui_layouts.gd` (`class_name UILayouts`).
  - Each layout builder is a pure GDScript function parameterized on `(SCREEN_WIDTH, SCREEN_HEIGHT,
    PLAYER_NAME_MAX_LEN, DRAGON_SOUL_EQUIPMENT_SLOT_START, LOCALE_PATH)` that reads live
    `uiScriptLocale`, `localeInfo`, `app`, `item`, and `player` values directly and returns the
    exact `Dictionary` window tree.
  - The three layouts already broken in the Reference client
    (`client/locale/common/ui/inventorywindow.py`, `client/root/uiscript/acce_absorbwindow.py`,
    `client/root/uiscript/acce_combinewindow.py`) remain absent from `UILayouts` (`unused` in
    `docs/parity/client/uiscript.md`).
  - `ui.UILayoutLoader` replaces `ui.PythonScriptLoader` and loads layouts directly from
    `UILayouts`.
- **Direct native GDScript `class_name` calls replace `PyModules` everywhere.**
  - Ported UI scripts call `app`, `net`, `player`, `item`, `skill`, `chr`, `chrmgr`, `wndMgr`,
    `grp`, `uiCommon`, `uiToolTip`, `uiRestart`, `interfaceModule`, `game`, `localeInfo`,
    `uiScriptLocale`, `constInfo`, etc. directly by their GDScript `class_name`.
  - Godot's GDScript compiler (`tests/check_scripts.gd`) verifies module names, constants, inner
    classes, and signatures statically.
  - Test doubles use explicit typed GDScript hooks (e.g., `MainStream.game_window_factory`) rather
    than mutating a global reflection table.
- **Pure GDScript utility layer (`UiUtil`).**
  - The tiny set of formatting/floor-math/comparison helpers needed to match legacy game data and
    behaviour (`div`, `mod`, `percent`, `format`, `slice`, `eq`, `vfs`, `decode_cp1250`, etc.) lives
    in `godot_client/ui/ui_util.gd` (`class_name UiUtil`), replacing `ui/py.gd` and `ui/ui/_py.gd`.

## Consequences

- Supersedes the clause of ADR-0009 stating "The window layouts are not ported by hand. The Godot
  client reads the original `uiscript/*.py` files."
- All other clauses of ADR-0009 remain in full force: `client/` stays the frozen behavioural
  reference; Client Parity (`docs/parity/client/`) and ADR-0008 defect rules remain unchanged;
  every ported layout is verified bit-exact against `tests/golden/uiscript_windows.json`
  (`tests/test_ui_layouts.gd`) and pixel/rect-exact across all 5,560 elements
  (`tests/test_uiscript_windows.gd`); headless Godot tests remain the proof of Parity.
- `tests/test_module_calls.gd` additionally asserts that zero files under `godot_client/` reference
  `PyModules`, `PyScript`, or `res://ui/pyscript/`.
