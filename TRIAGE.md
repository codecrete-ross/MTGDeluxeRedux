# MTG Deluxe Table — Bug Triage Report

Audit of all 103 Lua scripts. **39 bugs found**: 12 critical, 12 high, 10 medium, 4 low.

## Critical Bugs

| # | File | Lines | Bug |
|---|------|-------|-----|
| 1 | `Turn.13aa7f.lua` | 10, 75 | `onload()` lowercase — TTS only calls `onLoad()`. Script init never runs. |
| 2 | `Turn.13aa7f.lua` | 4-67 vs 69+ | All functions defined twice. First definitions are dead code. |
| 3 | `Global.-1.lua` | 21, 383, 386, 426+ | Nil access on `data[ply]["libraryZone"].getObjects()` — no nil guards. |
| 4 | `Global.-1.lua` | 56-99 | Hardcoded GUIDs in `registerObjectGUIDs()` with no nil checks. |
| 5 | `Card_Importer.d936a8.lua` | 1436-1437 | `cardName` from regex match concatenated without nil check → crash. |
| 6 | `Card_Importer.d936a8.lua` | 1461-1462 | Same nil concatenation in legal function. |
| 7 | `MTG_Deck_Loader.91e680.lua` | 1512-1515 | `Content-Disposition` header nil → `filename:gsub()` crashes. |
| 8 | `MTG_DeckDraftCube_Importer.c5addf.lua` | 837-866 | `resp.text` nil when `resp.error` is set → `string.find()` crash. |
| 9 | `MTG_DeckDraftCube_Importer.c5addf.lua` | 835-837 | `hand` used before nil check (order reversed). |
| 10 | `MTG_DeckDraftCube_Importer.c5addf.lua` | 859-860 | Same hand nil check ordering bug in draft function. |
| 11 | `Phasing.c2df33.lua` | 46 | Malformed button parameter — missing closing brace in `rotation`. |
| 12 | `Keywords.ae12d3.lua` | 193-206 | Unmatched braces in if/else block — syntax error. |

## High Severity Bugs

| # | File | Lines | Bug |
|---|------|-------|-----|
| 13 | `Global.-1.lua` | 260, 484-485, 521-522 | `button.memo`/`getGMNotes()` reset on undo → reveal state lost. |
| 14 | `Global.-1.lua` | 484-485, 521-522 | Missing nil check on `button` before accessing memo/GMNotes. |
| 15 | `Reds_Hand_Cards_counter.cbd824.lua` | 116 | `Wait.time(..., 10, 0)` — 10-second blocking wait causing lag spikes. |
| 16 | `Greens_Command_Zone.5667d8.lua` | 5, 15 | Saves to `value1` but loads into `value` → nil on reload. **Root cause of undo bug.** |
| 17 | `Keywords.ae12d3.lua` | 189-190 | Nil access on `data['activeIcons']` when `APIobjGetPropData` returns nil. |
| 18 | `Scry.de4346.lua` | 182, 206, 229 | Nil access on `tableGUIDs[playerColor]["libraryZone"]` — no validation. |
| 19 | `Color_Module.b8b8df.lua` | 129, 145-146 | `Style.new()` called before init; undefined `temp` variable. |
| 20 | `Menu.c369d7.lua` | 104-106 | Race condition: `Style` re-initialized but may not complete before use. |
| 21 | `Menu.c369d7.lua` | 159-160 | Nil access on `onProps[h]` without guard. |
| 22 | `Card_Importer.d936a8.lua` | 1491 | `JSONdecode(wr.text)` without pcall — malformed JSON crashes. |
| 23 | `Card_Importer.d936a8.lua` | 1439 | `JSONdecode()` on regex match result that could be nil. |
| 24 | `MTG_Deck_Loader.91e680.lua` | 1558, 1439, 1752, 1399 | Multiple `JSONdecode()` calls on untrusted API data without pcall. |

## Medium Severity Bugs

| # | File | Lines | Bug |
|---|------|-------|-----|
| 25 | `Reds_Hand_Cards_counter.cbd824.lua` | 1-7 | Dead code: `updateSave()` never called. |
| 26 | `Reds_Hand_Cards_counter.cbd824.lua` | 7, 75, 199, 207 | `scriptingZone` starts as `""` string, compared to object later. |
| 27 | `Reds_Hand_Cards_counter.cbd824.lua` | 37-38, 75-80 | Missing nil check on `getHandTransform()` result. |
| 28 | Multiple avatar/dice files | 49, 114 | `color=f_size` (number) instead of color table — dead assignment. |
| 29 | `Jace_Beleren.aa5a55.lua` | 5-14 | Unvalidated type on state restore — nil possible on malformed save. |
| 30 | `Keywords.ae12d3.lua` | 265 | Nil check after `obj.getDecals()` but not on `obj` itself. |
| 31 | `Custom_Dice.7fc114.lua` | 26 | Unprotected `self.getValue()` — crashes if object deleted. |
| 32 | `Auto_Player_Promoter.cd83de.lua` | 158 | No validation of `JSON.decode()` result — undo fragility. |
| 33 | `Card_Importer.d936a8.lua` | 1482 | No check if `wr.error` or `wr.text` valid before use. |
| 34 | `Encoder.02e062.lua` | 259, 261, 269 | Network errors silently fail in WebRequest callbacks. |

## Low Severity Bugs

| # | File | Lines | Bug |
|---|------|-------|-----|
| 35 | `Scry.de4346.lua` | 68 | Inefficient `string.find()` for zone check — magic string. |
| 36 | `Keywords.ae12d3.lua` | 305-514 | No `clearButtons()` before dynamic creation → ghost buttons. |
| 37 | `Keywords.ae12d3.lua` | 422-428 | Duplicate button accumulation on repeated calls. |
| 38 | `TyrantNomads_Easy_Modules_Unified.b93b40.lua` | 1820-1821 | Per-object API call in loop — no batching. |
| 39 | `Encoder.02e062.lua` | 259+ | Network errors fail silently without user notification. |

---

## Priority Fix Order

### Phase A — Game-breaking (bugs that crash or break core gameplay)
1. **#16**: Command Zone `value1`/`value` mismatch — **root cause of undo bug**. Affects all 8 Command Zone scripts.
2. **#1-2**: Turn script `onload` case and duplicate functions — turn tracking completely broken.
3. **#3-4**: Global script nil access and dead GUIDs — cascading crashes.
4. **#15**: 10-second lag spike from Hand Cards counter.

### Phase B — Import stability (bugs that crash deck loading)
5. **#5-6**: Card Importer nil concatenation on API responses.
6. **#7**: Deck Loader header nil crash.
7. **#8-10**: Deck/Draft/Cube Importer nil access patterns.
8. **#22-24**: Missing pcall on JSONdecode calls.

### Phase C — UI/Interaction reliability
9. **#11**: Phasing button syntax error.
10. **#12**: Keywords brace mismatch.
11. **#13-14**: Global reveal state undo fragility.
12. **#17-21**: Various nil access in gameplay scripts.

### Phase D — Quality and performance
13. Remaining medium/low issues.
