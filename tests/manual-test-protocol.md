# Manual Test Protocol

Run these tests in TTS after deploying with `bash build.sh ship`.

## Smoke Test (run before every release)

1. Load the mod in TTS with 2+ players seated
2. Click a Command Zone life counter 5 times (should show 45)
3. Press Ctrl+Z (Undo)
4. **PASS:** Life counter still shows 45 (not 40 or nil)

If this fails, the undo/rewind bug has regressed.

---

## Phase A — Undo/Rewind (Bugs 1-2, 8-9)

| ID | Test | Steps | Expected |
|----|------|-------|----------|
| A1 | Life survives undo | Set Green life to 35 (5 left-clicks). Ctrl+Z. | Shows 35 |
| A2 | All CZ counters survive undo | Change tax, commander damage, energy, poison for one player. Ctrl+Z. | All values retained |
| A3 | Partner CZ survives undo | Same as A2 on a Partner command zone (12 values). | All 12 values retained |
| A4 | Save/reload round-trip | Change values, save game, reload. | All values restored |
| A5 | Missing GUID resilience | Check TTS console for "[ERROR] [INIT] Missing object" messages on load. | No crash, errors logged |
| A6 | Rewind multiple steps | Make 3 changes. Ctrl+Z three times. | Values match each step |

## Phase B — Import Stability (Bugs 3-7, 14-15)

| ID | Test | Steps | Expected |
|----|------|-------|----------|
| B1 | Import valid card | Card Importer: search "Lightning Bolt" | Card appears, no errors |
| B2 | Import nonexistent card | Card Importer: search "Xyzzyplugh" | Error message, no crash |
| B3 | Legalities check | Right-click imported card, check legalities | Formats listed, no crash |
| B4 | Deck import (DeckDraftCube) | Load a commander deck URL | Deck on library, CZ placed, commander in CZ slot |
| B4b | Deck import (non-commander) | Load a non-commander deck URL | Deck on library, no CZ changes |
| B4c | Partner commander | Load a partner commander deck URL | Partner CZ placed, both commanders in slots |
| B5 | Draft without seat | Start draft while one player color is empty | Error message, no crash |

## Phase C — UI/Interaction (Bugs 10-13)

| ID | Test | Steps | Expected |
|----|------|-------|----------|
| C1 | Phasing tooltip | Phase out a permanent, hover over it | "This is Phased Out." tooltip visible |
| C2 | Keyword toggles | Toggle keywords on a card via Encoder menu | No crash |
| C3 | Scry from all positions | Each seated player tries Scry | Library zone found, no crash |
| C4 | Color Module labels | Open Color Module | Button labels show text, not "nil" |

## Phase D — Low Severity (Bugs 22-27)

| ID | Test | Steps | Expected |
|----|------|-------|----------|
| D1 | Turn buttons | Click Turn button for each player | Turn advances, no duplicate behavior |
| D2 | Hand card count | Move cards in/out of hand | Counter updates correctly |

---

## After Testing

- Note any failures with the test ID (e.g., "A2 FAIL: tax reset to 0")
- Check TTS console (~ key) for Lua errors
- If LOG_LEVEL was set to 3+ in Global.lua, check for [WARN] or [ERROR] messages
