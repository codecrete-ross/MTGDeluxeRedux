# MTG Deluxe Table — Bug Triage Report

Audit of all 103 Lua scripts. Every bug below has been verified against the actual source code.

**30 verified bugs**: 10 critical, 8 high, 7 medium, 5 low.

## Critical Bugs

| # | File | Lines | Bug | Verified |
|---|------|-------|-----|----------|
| 1 | `Turn.13aa7f.lua` | 10, 75 | `onload()` lowercase — TTS only calls `onLoad()`. Script init never runs. | CONFIRMED |
| 2 | `Turn.13aa7f.lua` | 4-67 vs 69+ | All functions defined twice. Lines 4-67 are dead code, overwritten by lines 69-132. | CONFIRMED |
| 3 | `Global.-1.lua` | 383, 386, 426-427, 461-462 | Nil access on `data[ply]["libraryZone"]` — calls `.getRotation()`, `.getPosition()`, `.getTransformRight()` without nil guards. | CONFIRMED (line 21 was misattributed — it uses a different code path) |
| 4 | `Global.-1.lua` | 56-99 | 36 hardcoded `getObjectFromGUID()` calls in `registerObjectGUIDs()` with zero nil checks. | CONFIRMED |
| 5 | `Card_Importer.d936a8.lua` | 1436-1437 | `cardName` from `match()` concatenated without nil check → `attempt to concatenate nil`. | CONFIRMED |
| 6 | `Card_Importer.d936a8.lua` | 1461-1462 | Same nil concatenation in legal function (copy-paste). | CONFIRMED |
| 7 | `MTG_Deck_Loader.91e680.lua` | 1512-1515 | `Content-Disposition` header nil → `string.find(nil,...)` and `filename:gsub()` crash. | CONFIRMED |
| 8 | `MTG_DeckDraftCube_Importer.c5addf.lua` | 835-837 | `hand` dereferenced at line 836 before nil check at line 837. Crashes if player has no hand zone. | CONFIRMED |
| 9 | `MTG_DeckDraftCube_Importer.c5addf.lua` | 859-862 | Same hand dereference-before-nil-check in draft function. | CONFIRMED |
| 10 | `Phasing.c2df33.lua` | 46 | `tooltip` key placed inside `rotation` table literal instead of outer `createButton` table. Tooltip never displays. | CONFIRMED |

## High Severity Bugs

| # | File | Lines | Bug | Verified |
|---|------|-------|-----|----------|
| 11 | `Keywords.ae12d3.lua` | 193-206 | Missing `end` for inner `if` at line 201 — syntax error (3 blocks opened, only 2 closed). | CONFIRMED |
| 12 | `Global.-1.lua` | 260, 484-485, 521-522 | `button.memo`/`getGMNotes()` reset on undo → reveal counter state lost. | CONFIRMED |
| 13 | `Greens_Command_Zone.5667d8.lua` | 5, 15 | Saves to `value1` but loads into `value` → nil on reload. **Root cause of undo bug.** Affects all 8 Command Zone scripts. | CONFIRMED |
| 14 | `Keywords.ae12d3.lua` | 189-190 | Nil access on `data['activeIcons']` when `APIobjGetPropData` returns nil. | CONFIRMED |
| 15 | `Scry.de4346.lua` | 182, 206, 229 | Nil access on `tableGUIDs[playerColor]["libraryZone"]` / `["graveyard"]` — no validation. | CONFIRMED |
| 16 | `Color_Module.b8b8df.lua` | 129, 145-146 | `temp` variable used as button label but never defined anywhere in file (Lua treats as nil). `Style.new()` also callable before `registerModule()` populates it. | CONFIRMED |
| 17 | `Card_Importer.d936a8.lua` | 1491 | `JSONdecode(wr.text)` without pcall — malformed or nil response crashes. | CONFIRMED |
| 18 | `Card_Importer.d936a8.lua` | 1439 | `JSONdecode()` called on regex match result that could be nil. | CONFIRMED |

## Medium Severity Bugs

| # | File | Lines | Bug | Verified |
|---|------|-------|-----|----------|
| 19 | `Reds_Hand_Cards_counter.cbd824.lua` | 116 | `Wait.time(..., 10, 0)` — 10-second delayed init, not a recurring poll. Scripting zone cleanup delayed until 10s after load. | CONFIRMED (corrected: one-time delay, not recurring lag) |
| 20 | `Card_Importer.d936a8.lua` | 1482 | `wr.text` used without `wr.error` check — failed network request blindly set as card description. | CONFIRMED |
| 21 | `Encoder.02e062.lua` | 358, 430 | `updateCheck` and `getMenuModule` callbacks don't check `wr.error`. `string.match(nil,...)` crashes on network failure. | CONFIRMED |
| 22 | `Menu.c369d7.lua` | 151 | `onProps = enc.call("APIobjGetProps",...)` could return nil; `onProps[h]` at line 163 would crash. | CONFIRMED (corrected: risk is `onProps` itself being nil, not indexing into it) |
| 23 | `Reds_Hand_Cards_counter.cbd824.lua` | 1-7 | Dead code: `updateSave()` defined but never called. References undefined `value` var. | CONFIRMED |
| 24 | `Auto_Player_Promoter.cd83de.lua` | 158 | `JSON.decode(saveData)` result not validated — corrupt save would nil out `_demotedPlayerSteamIds`. | CONFIRMED |
| 25 | `Jace_Beleren.aa5a55.lua` | 5-14 | `JSON.decode(saved_data)` result not validated — corrupt save makes `loaded_data[1]` nil. | CONFIRMED |

## Low Severity Bugs

| # | File | Lines | Bug | Verified |
|---|------|-------|-----|----------|
| 26 | Multiple avatar/dice files | 49 | `color=f_size` (number instead of color table) — dead assignment, overwritten by correct `color=bg_color` on next line. | CONFIRMED (harmless, copy-paste artifact) |
| 27 | `Reds_Hand_Cards_counter.cbd824.lua` | 6 | `scriptingZone` initialized as `""` (string), later compared to objects with `==`. Benign type mismatch. | CONFIRMED (code smell) |
| 28 | `Keywords.ae12d3.lua` | 305+ | No `clearButtons()` before `createButtons()`. If called multiple times on same object, buttons accumulate. | CONFIRMED (defensive fix recommended) |
| 29 | `TyrantNomads_Easy_Modules_Unified.b93b40.lua` | 1820-1821 | Per-object `enc.call("APIobjectExists",...)` in selection loop — O(n) cross-object calls. | CONFIRMED (minor perf, small selections typical) |
| 30 | `Menu.c369d7.lua` | 104-106 | Defensive `Style==nil` check calls `registerModule()` — correct fallback pattern, not a race condition as originally reported. | CONFIRMED (corrected from "race condition" to "defensive fallback") |

---

## Removed (False Positives)

These were in the original audit but are **not real bugs** after code verification:

| Original # | File | Why removed |
|-------------|------|-------------|
| 8 | `MTG_DeckDraftCube_Importer.c5addf.lua:837-866` | Wrong line numbers — no `resp.text`/`string.find` at those lines |
| 14 | `Global.-1.lua:484-485` | `button` param in TTS callback is always valid — nil impossible |
| 24 | `MTG_Deck_Loader.91e680.lua` | Line numbers wrong — actual `JSONdecode` calls in this file use `pcall` correctly |
| 27 | `Reds_Hand_Cards_counter.cbd824.lua:37-38` | Nil check at line 28 exits via `return true` before lines 37-38 |
| 30 | `Keywords.ae12d3.lua:265` | Callers guarantee valid `obj`; checking `obj` nil is caller's responsibility |
| 31 | `Custom_Dice.7fc114.lua:26` | `self.getValue()` is reliable TTS built-in on dice objects |
| 35 | `Scry.de4346.lua:68` | `string.find` on short strings is standard and efficient |
| 39 | `Encoder.02e062.lua:259+` | Duplicate of bug #21 |

---

## Priority Fix Order

### Phase A — Game-breaking (bugs that crash or break core gameplay)
1. **#13**: Command Zone `value1`/`value` mismatch — **root cause of undo bug**. Affects all 8 Command Zone scripts.
2. **#1-2**: Turn script `onload` case and duplicate functions — turn tracking completely broken.
3. **#3-4**: Global script nil access and unguarded GUID lookups — cascading crashes.
4. **#11**: Keywords syntax error — missing `end` prevents script from loading.

### Phase B — Import stability (bugs that crash deck loading)
5. **#5-6**: Card Importer nil concatenation on API responses.
6. **#7**: Deck Loader `Content-Disposition` nil crash.
7. **#8-9**: Deck/Draft/Cube Importer hand dereference before nil check.
8. **#17-18**: Card Importer `JSONdecode()` without pcall.

### Phase C — UI/Interaction reliability
9. **#10**: Phasing `tooltip` inside `rotation` table.
10. **#12**: Global reveal state undo fragility (memo/GMNotes).
11. **#14-16**: Various nil access in Keywords, Scry, Color Module.

### Phase D — Quality and robustness
12. **#19-25**: Medium-severity bugs (delayed init, error handling, JSON validation).
13. **#26-30**: Low-severity cleanup (dead code, code smells, defensive guards).
