# Reference client snapshot

The source of the Reference client (the Prodomo 5.3/5.4 Windows client), frozen as the behavioural
reference for the Godot client (`godot_client/`, ADR-0009). It is never modified, built or run:
it is to the Godot client what `server/` is to the Rewrite. Nothing outside this file is edited
here; a mistake found in it is recorded as a Defect in the Godot client, not fixed in place.

## Layout

| path | files | lines | what it is |
|---|---|---|---|
| `source/` | 655 | 226,084 | The C++ text (`.cpp`, `.h`, `.c`, `.hpp`, `.inl`) of `source_binary_d3d8/Client`, one folder per library: `UserInterface`, `EterLib`, `GameLib`, `EterPythonLib`, `EterBase`, `EffectLib`, `EterGrnLib`, `SpeedTreeLib`, `EterPack`, `EterImageLib`, `SphereLib`, `MilesLib`, `CWebBrowser`, `ScriptLib`, `EterLocale`, `PRTerrainLib`. |
| `source/*/*.vcxproj` | 16 | 5,554 | One MSVC 2013 project per library. `UserInterface.vcxproj` holds the release build's defines, which `docs/parity/tools/gen_client.py` uses to list only the code that build compiles. |
| `root/*.py` | 116 | 78,774 | The Python 2 UI logic of the `root` pack (`game.py`, `ui.py`, `uiinventory.py`, ...). |
| `root/uiscript/*.py` | 128 | 26,359 | The window layout scripts the UI loads through `ui.PythonScriptLoader`. |
| `root/*.txt` | 4 | | Text tables of the `root` pack (`atlasinfo.txt`, `grpblk.txt`, ...). |
| `locale/common/ui/*.py` | 18 | | The `locale/common/ui` layout scripts, which override `uiscript` files of the same name. |

## Provenance

- `source/` comes from the owner's `Prodomo 5.3/@@client_source/source_binary_d3d8/Client`
  (2026-11-28). The `.vcxproj` files were added the same day, after the C++ text. Left out:
  build output, `bin/`, the IDE folders (`.vs`, `.idea`, `*.sln`, `*.suo`, `*.sdf`), and the
  sibling `Extern/` (third-party Python 2, Crypto++, Granny, Miles headers and binaries) and
  `Tools/` folders.
- `root/` comes from the unpacked `root` pack in `Prodomo 5.3/@@client/pack_DISABLED_FOR_MODERN_TEST/root`
  (2026-11-28). Only `.py` and `.txt` files are kept. The 116 PNG, 6 TGA and 8 MSM files beside
  them are assets, which reach the Godot client through `godot_client/convert_assets.sh`.
- `locale/common/ui/` is the `locale/common/ui` pack folder as `metin2_convert_all` extracted it
  into `godot_client/assets/data` (manifest of 2026-11-23); the converter copies `.py` files
  through unchanged.
- The packs themselves (`*.pd2`, `*.data`) and the converted assets are not in Git. Point
  `METIN2_PACK_DIR` at the pack folder to convert them.
- Bytes are kept exactly: CRLF line endings and legacy code pages are untouched
  (`client/.gitattributes` turns off Git's text conversion here).
- `root/intrologin.py` names the live server's public address and `root/serverinfo.py` a LAN
  address. They ship to every player and are not credentials; they stay as found. No password,
  key or token was found (scan of 2026-11-28).

## Hashes

Each line is `sha256` over the sorted `shasum -a 256` listing of the folder's files, run from this
directory:

```bash
find <folder> -type f ! -name .DS_Store -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256
```

| folder | files | sha256 |
|---|---|---|
| `source` | 671 | `12f45b4e9e8348f2c0751bb1d15e563e7e2ea74331859a30754f1059cb707bb6` |
| `source` without `*.vcxproj` | 655 | `d83754ea40d40d5b57707ad1dc970adfc1bcd83999e0297ed95ad966c50a5e49` |
| `root` | 248 | `6561447a2925609fb1a9660cb6935838f9d429a62870190cf792202fadda95bc` |
| `locale` | 18 | `cf2c8bbc956e647448affe1a72b9c7399340e1b89d8bcea5dccefd17287d76a1` |

The hashes cover the snapshot as frozen, before this README and `.gitattributes` were added.
