# MTG Deluxe Table — Fork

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

## Workflow
```bash
# Extract scripts from save (overwrites src/)
python tools/extract_scripts.py

# Edit scripts in src/ ...

# Re-embed scripts into a new save file
python tools/embed_scripts.py MTGDeluxe.json build/output.json

# Copy output to TTS Mods folder to test
cp build/output.json "$USERPROFILE/Documents/My Games/Tabletop Simulator/Mods/Workshop/2688047075.json"
```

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

## Known bugs to fix
1. **Undo/Rewind state loss** — scripts use TTS object `value`/`value1` fields that don't persist through undo. Command Zone saves to `value1` but loads from `value` → displays nil.
2. **10-second lag spikes** — a background polling script runs on a 10-second interval.
3. **Deck import nil errors** — `nil` concatenation when importing certain decks.
4. **Ghost cache conflicts** — TTS loads stale cached scripts breaking labels/buttons.

## TTS Lua specifics
- Global script has access to all objects; object scripts use `self` to reference their attached object.
- `onLoad(save_state)` is the entry point — `save_state` is a string (often JSON) preserved across saves.
- `script_state` (the `LuaScriptState` JSON field) persists between saves — use this for durable state.
- `Wait.time(func, seconds)` creates delayed/repeating callbacks.
- GUIDs are 6-char hex strings identifying objects. They can change if objects are copy-pasted.
