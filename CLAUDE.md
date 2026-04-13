# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is
A fork of "MTG Deluxe Table [Scripted]" (Steam Workshop ID `2688047075`) by Malixx — a scripted Magic: The Gathering table for Tabletop Simulator. The original mod has ~70k subscribers but has been abandoned since December 2021.

## Why we forked
The mod has systemic bugs, primarily around **Undo/Rewind breaking game state** — numerical values (life totals, counters, etc.) reset on undo because scripts store state in TTS object fields that don't survive undo operations. The author is unresponsive.

## Tech stack
- **Language:** Lua 5.1 (via MoonSharp, TTS's Lua runtime)
- **Platform:** Tabletop Simulator (Steam, App ID 286160)
- **API docs:** https://api.tabletopsimulator.com/
- **Editor integration:** VSCode extension `rolandostar.tabletopsimulator-lua` communicates with TTS via TCP (ports 39998/39999)

## Project structure
- `MTGDeluxe.json` — the full TTS save file (non-Lua data: transforms, models, textures, etc.)
- `src/global/Global.-1.lua` — the main global script (entry point, ~92k chars)
- `src/global/Global.-1.xml` — global XML UI (~14k chars)
- `src/objects/` — 102 per-object Lua scripts, named `{Name}.{GUID}.lua`
- `src/manifest.json` — maps each extracted file back to its JSON path for re-embedding
- `tools/extract_scripts.py` — extracts Lua/XML from JSON save into `src/`
- `tools/embed_scripts.py` — re-embeds `src/` files back into a JSON save for publishing

## Build commands
```bash
bash build.sh ship         # Full pipeline: lint + check-dupes + build + deploy
bash build.sh lint         # Static analysis (selene)
bash build.sh check-dupes  # Verify duplicate files are consistent
bash build.sh build        # Embed scripts into build/output.json
bash build.sh deploy       # Copy to TTS Mods folder
bash build.sh extract      # Extract scripts from save (overwrites src/)
bash build.sh clean        # Remove build artifacts
```

## Editing workflow
**Always edit files under `src/`, never edit `MTGDeluxe.json` directly.** The pipeline is:
1. Edit `.lua`/`.xml` files in `src/`
2. `bash build.sh ship` embeds them into `build/output.json` and deploys to TTS
3. Reload the mod in TTS to test

To go the other direction (pull changes from a TTS save back into `src/`):
`bash build.sh extract` — this **overwrites** all files in `src/`, so commit first.

### Duplicate file groups
These scripts are identical copies attached to different TTS objects (one per player color). When fixing a bug in one, **copy the fixed file to all others** in the group, then run `bash build.sh check-dupes` to verify consistency.

| Group | Canonical file | Copies |
|-------|---------------|--------|
| Standard Command Zone | `Blues_Command_Zone.8a7324.lua` | Greens `.5667d8`, Reds `.d3458b`, Whites `.5a046b` |
| Partner Command Zone | `Blues_Command_Zone_Partner.33a8d8.lua` | Greens `.26f103`, Reds `.63026f`, Whites `.187eab` |
| Hand Cards Counter | `Blues_Hand_Cards_counter.6d88d4.lua` | Greens `.c87c8f`, Reds `.cbd824`, Whites `.ed7f56` |
| Turn | `Turn.13aa7f.lua` | `.94a28c`, `.a657a3`, `.cef7f1` |

### Linter setup
The project uses [selene](https://github.com/Kampfkarren/selene) for static analysis. Binary lives at `tools/selene.exe`. Config is in `selene.toml` with TTS API globals whitelisted in `tts.yml`. Hand_Cards_counter files are excluded from linting (they use MoonSharp's `||` lambda syntax that selene doesn't support).

## Git conventions
- **Branches:** `fix/NNN-short-desc` for TRIAGE.md bug fixes, `infra/short-desc` for infrastructure, `feat/short-desc` for features
- **Tags:** `v0.MAJOR.MINOR` — MAJOR for breaking changes, MINOR for fixes
- `main`/`master` stays deployable

## Key scripts
| GUID | File | What it does |
|------|------|-------------|
| -1 | `global/Global.-1.lua` | Main entry point: builds UI, registers zones, keybinds |
| b93b40 | `TyrantNomads_Easy_Modules_Unified` | Modular game framework (largest script, 113k chars) |
| d936a8 | `Card_Importer_314159265358` | Scryfall-based card importer (85k chars) |
| 91e680 | `MTG_Deck_Loader` | Omes's deck loader/importer (82k chars) |
| 02e062 | `Encoder` | Encoding utility (45k chars) |
| c5addf | `MTG_DeckDraftCube_Importer` | rikrassen's deck/draft/cube importer (25k chars) |
| 26f103, 33a8d8, 63026f, 187eab | `*_Command_Zone_Partner` | Command zones (Partner variant, ~11k each) |
| 5667d8, 8a7324, d3458b, 5a046b | `*_Command_Zone` | Command zones (standard, ~7k each) |
| cbd824, ed7f56, c87c8f, 6d88d4 | `*_Hand_Cards_counter` | Hand card counters (~10k each) |

## Script dependencies

```
Global.-1.lua  ──→  Encoder (02e062)  ←── Card_Importer, Counter, Color_Module,
       │                 ↑                  Keywords, Menu, Manifest, Morph,
       │                 │                  Notepad, Phasing, Is_it_a_token,
       │                 │                  TyrantNomads, Scry, smart_mulligan
       │                 │
       └──→  data[] ──→  per-player GUIDs (36 hardcoded lookups)
```

- **Global.lua** is the hub: 19 object scripts call `Global.call()` or `Global.getVar()`
- **Encoder (`02e062`)** is the second hub: accessed via `Global.getVar('Encoder')`, exposes 34 `API*` functions
- **Standalone scripts** (no cross-object calls): Command Zones, Hand Cards counters, Turn, Avatars
- **Importers** call Encoder API + make `WebRequest` calls to external services

### Encoder API surface (called via `enc.call("API...", {})`)
| Function | Purpose |
|----------|---------|
| `APIregisterProperty` / `APIregisterValue` / `APIregisterMenu` | Register new properties/values/menus |
| `APIobjGetProps` / `APIobjGetPropData` / `APIobjGetAllData` | Read object property state |
| `APIobjSetProps` / `APIobjSetPropData` / `APIobjSetAllData` / `APIobjSetValueData` | Write object property state |
| `APIobjIsPropEnabled` / `APItoggleProperty` / `APIobjEnableProp` / `APIobjDisableProp` | Toggle properties |
| `APIrebuildButtons` / `APIobjUpdateThis` | Refresh UI after state changes |
| `APIencodeObject` / `APIobjectExists` / `APIobjExists` | Object encoding/existence checks |
| `APIgetFlip` / `APIFlip` | Card flip state |
| `APIlistZones` | List scripting zones |
| `APIgetStyleTable` / `APIgetProp` / `APIgetPropsList` | Style/property metadata |
| `APIsetEditing` / `APIgetEditing` / `APIclearEditing` / `APIobjResetProp` | Edit mode |
| `APIobjGetMenuData` / `APIobjToggleMenu` | Menu data |
| `APIremoveProperty` / `APIversionComp` / `APIpropertyExists` | Misc |

## Bug tracking
See `TRIAGE.md` for the full verified bug list (27 bugs, prioritized into Phases A–D) with line numbers and fix instructions. See `tests/manual-test-protocol.md` for the TTS test checklist — run the smoke test (undo life counter) before every release.

## TTS Lua specifics
- Global script has access to all objects; object scripts use `self` to reference their attached object.
- `onLoad(save_state)` is the entry point — `save_state` is a string (often JSON) preserved across saves.
- `Wait.time(func, seconds)` creates delayed/repeating callbacks.
- GUIDs are 6-char hex strings identifying objects. They can change if objects are copy-pasted.
- `onload` (lowercase) is a deprecated but **functional** TTS alias — 44 scripts in this mod use it. Don't "fix" it to `onLoad` unless changing behavior.

### State persistence (critical)
TTS has two storage mechanisms with different undo behavior:
- **`script_state` / `LuaScriptState`** — persists across saves AND survives undo. Use `onSave()` to return a JSON string, receive it back in `onLoad(save_state)`. This is the correct place for durable state.
- **Object fields (`value`, `value1`, `memo`, `GMNotes`)** — persist across saves but **revert on undo**. The root cause of the undo bug is scripts storing state in these fields instead of `script_state`.

The `.state.txt` files in `src/objects/` contain the `LuaScriptState` data for each object. The embed script writes these back into the JSON save's `LuaScriptState` fields.
