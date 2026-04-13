# MTG Deluxe Table — Bug Triage Report

Every bug verified by reading actual source code. False positives removed.

**27 verified bugs**: 7 critical, 7 high, 7 medium, 6 low.

## Critical Bugs

| # | File | Lines | Bug |
|---|------|-------|-----|
| 1 | `Global.-1.lua` | 56-99 | 36 hardcoded `getObjectFromGUID()` calls in `registerObjectGUIDs()` with zero nil checks. Any missing object silently stores nil, causing downstream crashes. |
| 2 | `Greens_Command_Zone.5667d8.lua` (and all 8 CZ scripts) | 5, 15 | Saves `{value1,...}` but loads into `value` — runtime code reads `value1` which is nil after reload. **Root cause of undo/rewind state loss.** |
| 3 | `Card_Importer.d936a8.lua` | 1431-1437 | No `wr.is_error` check. If network fails, `wr.text` is nil → crash at line 1432 `wr.text:match(...)`. On success, `cardName` from `match()` concatenated without nil check at 1437. |
| 4 | `Card_Importer.d936a8.lua` | 1456-1462 | Same pattern as #3 (copy-pasted Legal function). |
| 5 | `MTG_Deck_Loader.91e680.lua` | 1512-1515 | `Content-Disposition` header nil → `string.find(nil,...)` crash. No `webReturn.error` check either. |
| 6 | `MTG_DeckDraftCube_Importer.c5addf.lua` | 835-837 | `hand = player.getHandTransform(1)` then `hand.position` at 836 BEFORE nil check at 837. Crashes if player has no seat. |
| 7 | `MTG_DeckDraftCube_Importer.c5addf.lua` | 859-862 | Same hand dereference-before-nil-check in draft function. |

## High Severity Bugs

| # | File | Lines | Bug |
|---|------|-------|-----|
| 8 | `Global.-1.lua` | 383, 386, 426-427, 461-462 | `data[ply]["libraryZone"].getRotation()` etc with no nil guard. If any GUID in bug #1 failed, these crash. |
| 9 | `Global.-1.lua` | 260, 484-485, 521-522 | `button.memo`/`getGMNotes()` used for reveal state. These object properties revert on undo, breaking reveal counter logic. |
| 10 | `Phasing.c2df33.lua` | 46 | `tooltip="This is Phased Out."` placed inside `rotation` table instead of outer `createButton` table. Tooltip never displays. |
| 11 | `Keywords.ae12d3.lua` | 189-190 | `enc.call("APIobjGetPropData",...)` return not nil-checked. If it returns nil, `data['activeIcons']` crashes. |
| 12 | `Scry.de4346.lua` | 182, 206, 229 | `tableGUIDs[playerColor]["libraryZone"]` / `["graveyard"]` accessed without nil guards. |
| 13 | `Color_Module.b8b8df.lua` | 129, 146 | `temp` variable used as button label but never defined anywhere in file (renders as nil). |
| 14 | `Card_Importer.d936a8.lua` | 1491 | `JSONdecode(wr.text)` without pcall — nil `wr.text` or malformed JSON crashes. |

## Medium Severity Bugs

| # | File | Lines | Bug |
|---|------|-------|-----|
| 15 | `Card_Importer.d936a8.lua` | 1439 | `JSONdecode()` called on regex match that could return nil — `JSONdecode(nil)` crashes. |
| 16 | `Card_Importer.d936a8.lua` | 1482 | `wr.text` used directly without `wr.is_error` check in Text function. Network failure broadcasts error text to all players. |
| 17 | `Encoder.02e062.lua` | 358, 430 | `updateCheck()` and `getMenuModule()` callbacks don't check `wr.error`. `string.match(nil,...)` crashes on network failure. |
| 18 | `Menu.c369d7.lua` | 151, 163 | `onProps = enc.call("APIobjGetProps",...)` could return nil. `onProps[h]` at line 163 would crash. |
| 19 | `Reds_Hand_Cards_counter.cbd824.lua` | 116 | `Wait.time(..., 10, 0)` — 10-second delay before scripting zone cleanup. Not a lag spike but delays functionality. |
| 20 | `Auto_Player_Promoter.cd83de.lua` | 158 | `JSON.decode(saveData)` result not validated. Corrupt save data makes `_demotedPlayerSteamIds` nil. |
| 21 | `Jace_Beleren.aa5a55.lua` (+ all avatar scripts) | 11-14 | `JSON.decode(saved_data)` not validated. Corrupt data → `loaded_data[1]` nil → counter shows "nil". |

## Low Severity Bugs

| # | File | Lines | Bug |
|---|------|-------|-----|
| 22 | `Turn.13aa7f.lua` (and all 4 Turn scripts) | 4-67 vs 69+ | All functions defined twice. Second copy overwrites first (dead code). Only difference: button position values. |
| 23 | Multiple avatar/dice files | 49 | `color=f_size` (number) then immediately overwritten by `color=bg_color`. Dead assignment from copy-paste. |
| 24 | `Reds_Hand_Cards_counter.cbd824.lua` | 1-7 | `updateSave()` defined but never called. References undefined `value`. Dead code leftover. |
| 25 | `Reds_Hand_Cards_counter.cbd824.lua` | 6 | `scriptingZone = ""` (string) later compared to objects. Benign type mismatch (always false before init). |
| 26 | `Keywords.ae12d3.lua` | 305+ | No `clearButtons()` before `createButtons()`. If called multiple times on same object, buttons accumulate. |
| 27 | `TyrantNomads_Easy_Modules_Unified.b93b40.lua` | 1820-1821 | Per-object `enc.call()` in selection loop. O(n) cross-object calls, but selections are typically small. |

---

## Removed After Verification (False Positives)

| Originally | File | Why removed |
|------------|------|-------------|
| Bug #1 (critical) | `Turn.13aa7f.lua` | `onload` (lowercase) is a deprecated but **functional** alias in TTS. 44 scripts in the mod use it, including the Global script. The Turn script's init runs fine. |
| Bug #11 (high) | `Keywords.ae12d3.lua:193-206` | Valid Lua. Agent miscounted `end` blocks due to misleading indentation. 4 blocks opened (A/B/C/D), all properly closed: C→199, D→205, B→206, A continues at elseif→209. |
| Original #8 | `MTG_DeckDraftCube_Importer:837-866` | Wrong line numbers. No `resp.text`/`string.find` at those lines. |
| Original #14 | `Global.-1.lua:484` | `button` param from TTS callback is always valid. |
| Original #24 | `MTG_Deck_Loader.91e680.lua` | Line numbers wrong. Actual `JSONdecode` calls in this file use `pcall`. |
| Original #27 | `Reds_Hand_Cards_counter:37` | Nil check at line 28 exits via `return true` before lines 37-38. |
| Original #30 | `Keywords.ae12d3.lua:265` | Callers guarantee valid `obj`. |
| Original #31 | `Custom_Dice.7fc114.lua:26` | `self.getValue()` is a reliable TTS built-in. |
| Original #35 | `Scry.de4346.lua:68` | `string.find` on short strings is standard and efficient. |
| Original #39 | `Encoder.02e062.lua` | Duplicate of bug #17. |
| Original #20 | `Menu.c369d7.lua:104` | Correct defensive fallback pattern, not a race condition. |

---

## Priority Fix Order

### Phase A — Game-breaking (undo/rewind + crashes)
1. **#2**: Command Zone `value1`/`value` mismatch — **root cause of undo bug**. Fix all 8 CZ scripts: change `value = loaded_data[1]` to `value1 = loaded_data[1]`.
2. **#1**: Add nil guards to `registerObjectGUIDs()` (wrap each `getObjectFromGUID` call).
3. **#8**: Add nil guards to all `data[ply]["libraryZone"]` accesses.

### Phase B — Import stability (network + nil crashes)
4. **#3-4**: Card Importer: add `wr.is_error` checks and nil guard on `cardName`.
5. **#5**: Deck Loader: check `webReturn.error` and `contentDisposition` for nil.
6. **#6-7**: Deck/Draft/Cube Importer: move nil check before hand dereference.
7. **#14-15**: Wrap `JSONdecode()` calls in pcall.

### Phase C — UI/Interaction reliability
8. **#10**: Phasing: move `tooltip` outside `rotation` table.
9. **#9**: Investigate undo-resistant alternative to `memo`/`GMNotes` for reveal state.
10. **#11-13**: Add nil guards for Encoder API returns.

### Phase D — Quality cleanup
11. **#16-21**: Error handling, JSON validation, minor robustness.
12. **#22-27**: Dead code removal, code smell fixes.

## Affected File Counts for Phase A

The `value1`/`value` mismatch (Bug #2) is in these exact files:
- `Greens_Command_Zone.5667d8.lua`
- `Greens_Command_Zone_Partner.26f103.lua`
- `Blues_Command_Zone.8a7324.lua`
- `Blues_Command_Zone_Partner.33a8d8.lua`
- `Reds_Command_Zone.d3458b.lua`
- `Reds_Command_Zone_Partner.63026f.lua`
- `Whites_Command_Zone.5a046b.lua`
- `Whites_Command_Zone_Partner.187eab.lua`
