# MTG Deluxe Table — Code Map

Feature-oriented map of the codebase. Every user-facing feature, which scripts implement it, how they interact, and known bugs.

**102 object scripts, 1 global script, 1 global XML UI. ~480k chars of Lua total.**

---

## Table of Contents

1. [Table Setup (Load & Init)](#1-table-setup)
2. [Gameplay Mechanics (Keybinds & Buttons)](#2-gameplay-mechanics)
3. [Deck Importing](#3-deck-importing)
4. [The Encoder System](#4-the-encoder-system)
5. [Encoder Modules](#5-encoder-modules)
6. [TyrantNomads Easy Modules Unified](#6-tyrantnomads-easy-modules-unified)
7. [Card Interaction Flow](#7-card-interaction-flow)
8. [State Tracking (Command Zones & Counters)](#8-state-tracking)
9. [Treachery Mode](#9-treachery-mode)
10. [Peripheral Scripts](#10-peripheral-scripts)
11. [Linter Summary](#11-linter-summary)

---

## 1. Table Setup

**What happens when the mod loads.**

### Entry point: `Global.-1.lua:21` — `onload()`

| Step | Function | Lines | What it does |
|------|----------|-------|-------------|
| 1 | `buildDataStructure()` | 64-71 | Creates `data{}` table with White/Red/Green/Blue player slots |
| 2 | `registerObjectGUIDs()` | 74-119 | 36 `safeGetGUID()` calls to grab scripting zones, buttons, playmats by GUID |
| 3 | `buildTableButtons()` | 158-176 | Creates Draw/Scry/Mill/Untap/Mulligan/Reveal buttons for each player |
| 4 | `addZoneContextMenus()` | 958-986 | Adds right-click menus to decks, cards, and hand objects |
| 5 | Lock decorations | 26-28 | Makes 8 decoration objects non-interactable |
| 6 | Lock scripts | 29-33 | Makes Encoder, Scry, Card Importer, TyrantNomads non-interactable (5-frame delay) |
| 7 | Flip hands | 36-49 | Waits for Encoder, then flips all cards in zones face-down |
| 8 | Set reveal vars | 52-61 | Layout constants for reveal fan/stack positioning |

### Per-player data structure (`data[color]`)

Each of the 4 player colors (White/Red/Green/Blue) gets:
- `libraryZone` — scripting zone over the library
- `graveyard` — scripting zone over the graveyard
- `playmat` — scripting zone over the play area
- `mulliganButton`, `untapButton`, `drawButton`, `scryButton`, `millButton`, `revealButton` — physical button objects
- `mulliganNumber` — tracks mulligan hand size (starts at 7)
- `deck` — nil until a deck is placed

### Zone context menus (`Global.-1.lua:958-1114`)

Rebuilt dynamically via `onObjectEnterZone()` / `onObjectLeaveZone()`:

| Zone | Card type | Menu items |
|------|-----------|------------|
| Library | Deck | Cascade for X, Reveal until Type, Get Basic [Land Type] |
| Playmat | Card | Make Token Copy, Morph (if description has "morph"), Cascade (if "cascade") |
| Hand | Card | Sort Hand by CMC, Random Discard, Morph (if applicable) |

### Global context menu items (`Global.-1.lua:988-1003`)

Always available to all players:
- "have a response" — broadcasts "{player} has a response!"
- "could you not" — broadcasts "{player} asks: 'Could you not?'"
- "hand counts" — shows card count in each player's hand

**Known bugs:**
- **TRIAGE #1**: All 36 `safeGetGUID()` calls — if any GUID is missing, `nil` is stored silently. Downstream code at lines 383, 386, 426, 461 dereferences these without nil guards.
- **TRIAGE #8**: `data[ply]["libraryZone"].getRotation()` etc. crash if GUID lookup failed.

---

## 2. Gameplay Mechanics

### Keybinds (`Global.-1.lua:304-346`)

| Key | Action | Function called |
|-----|--------|-----------------|
| 0 | End Turn / Enable Turns | Toggles `Turns.enable`, advances `Turns.turn_color` |
| 1 | Untap | `playerUntap()` |
| 2 | Draw | `playerDraw()` |
| 3 | Scry | `playerScry()` |
| 4 | Mill | `playerMill()` |
| 5 | Fanned-Out Reveal | `revealFan()` |
| 6 | Stacked Reveal | `revealStack()` |
| 7 | Move to Graveyard | `move2grav()` |
| 8 | Move to Exile | `move2exile()` |
| 9 | Move to bottom of Library | `move2botLib()` |

### Typed-number support (`Global.-1.lua:178-226`)

The Draw, Scry, Mill, and Reveal buttons accept typed numbers (1-99). `onObjectNumberTyped()` dispatches the typed count to the appropriate action via `Wait.time()` repeats.

### Draw (`Global.-1.lua:717-737`)
- Left-click: draw 1 card. Right-click: draw 3 (configurable via `nAlt`).
- `draw1()` calls `getCardFromZone()` → `card.deal(1, playerColor, 1)`.
- `getCardFromZone()` (lines 812-844) finds the highest-Y card/deck in a zone, handles single cards and decks.

### Scry (`Global.-1.lua:768-804`)
- Left/right-click: scry 1 or 3. Deals card to hand 2 (scry zone).
- After dealing, calls `Encoder.call("APIencodeObject")` and `APIobjEnableProp("πScry")` to add scry buttons.
- Scry module adds Top/Bottom/Graveyard buttons (see [Encoder Modules > Scry](#scry-module)).

### Mill (`Global.-1.lua:740-765`)
- Moves top card face-up to graveyard position.
- `checkMoveSuccess()` (line 882) teleports the card if smooth-move failed (hand zone interference).

### Reveal (`Global.-1.lua:489-585`)
- Two modes controlled by button rotation (z=0 → fan, z=180 → stack). Right-click swaps mode.
- **Fan** (`revealFan`): Lays cards in a grid (12 per row), broadcasts card names.
- **Stack** (`revealStack`): Piles cards at one position, broadcasts names.
- Uses `button.memo` (timestamp) and `button.getGMNotes()` (count) to track reveal session.
- `checkPosMove()` (line 559) raycasts to avoid overlapping cards.
- Reveal counter uses `button.memo` (timestamp) and `button.getGMNotes()` (count). These revert on Undo along with the game state, which is correct behavior — the counter resets because the reveals were undone.

### Untap (`Global.-1.lua:666-714`)
- Iterates all cards on the playmat, rotates them to playmat's Y rotation.
- Respects Encoder state: cards with `mtg_frozen=true` or `mtg_exert=true` don't untap.
- Hardcoded "doesn't untap" cards: Mana Vault, Basalt Monolith, Grim Monolith.
- Also checks card description for "doesn't untap during your untap step".

### Mulligan (`Global.-1.lua:588-663`)
- Double-click safety if cards are on the playmat (prevents accidental mid-game mulligan).
- Left-click: draw 7 (friendly mulligan). Right-click: draw N-1 (London mulligan).
- Smart mulligan mode: if `smartMulligan` is true, reshuffles up to 3 times seeking 3-4 lands.

### Move to Graveyard/Exile/Bottom (`Global.-1.lua:348-486`)
- Works on selected objects. Groups cards, moves them to target zone.
- `move2botLib()` also shuffles the moved cards before placing under library.

### Cascade (`Global.-1.lua:1569-1727`)
- Reveals cards from library until finding one with CMC ≤ target.
- Creates accept/decline buttons (checkmark/X) on the found card.
- `acceptCascade()`: Cast the card, put rest on bottom in random order.
- `declineCascade()`: Put all (including found card) on bottom.
- Supports repeat via UI input ("repeat X times").

### Reveal Until Type (`Global.-1.lua:1912-2154`)
- UI panel (SearchTypePanel in XML) lets player pick card types: Land, Creature, Artifact, Enchantment, Planeswalker, Instant, Sorcery, or custom.
- Reveals cards until matching type found, then shows accept/decline buttons.
- Reuses cascade's accept/decline infrastructure.

### Ramp (Get Basic Land) (`Global.-1.lua:1116-1243`)
- Context menu on library deck. Scans for basic lands (Plains/Island/Mountain/Swamp/Forest).
- Each land type gets its own menu item. Pulls the first match, shuffles library.
- 5 nearly-identical functions (`deckRampW` through `deckRampG`) — obvious refactor target.

### Sort Hand by CMC (`Global.-1.lua:1323-1387`)
- Parses CMC from card names/descriptions via `getCMC()` (line 1888).
- Sorts cards by CMC, hides them during movement to prevent peeking, then unhides.
- If no CMC data found, broadcasts a help message pointing to the Deck Lister and Data Fetcher.

### Random Discard (`Global.-1.lua:1389-1416`)
- Picks a random card from hand, flashes white highlights for 2 seconds, then red for 1 second, then moves to graveyard.

### Chat Commands (`Global.-1.lua:2157-2190`)
- `"my turn"` / `"no my turn"` — sets your turn.
- `"your turn [color]"` — passes turn to named player.
- `"promote me"` — hardcoded Steam ID `76561197968157267` auto-promotes and switches to Black.

### Make Token Copy (`Global.-1.lua:1263-1287`)
- Context menu on playmat cards. Clones card data, copies all Encoder state, enables `MTG_Token` property.

### Card Morph (`Global.-1.lua:1313-1320`)
- Context menu on cards with "morph" in description. Calls `Morph.call('toggleMorph', card)`.

### Fix Deck Images (`Global.-1.lua:2508-2544`)
- Creates a "Fix Images" button on decks. Re-fetches each card's image from Scryfall by name.

---

## 3. Deck Importing

Three independent import systems, each with different capabilities.

### 3a. Scryfall Card Spawner (built into Global script)

**Files:** `Global.-1.lua:2193-2804`, `Global.-1.xml:280-395`

**Trigger:** Click "MTG Importer" object. Left-click → search panel. Right-click → deck list panel.

**Search panel** (SearchPanel in XML):
- Fields: Name, CMC, Power, Toughness, Color (WUBRG toggle buttons), Type (Token/Emblem/Other).
- Builds Scryfall query string with URL-encoded operators.
- Hits `https://api.scryfall.com/cards/search?format=json&unique=cards&order=name&q=...`.

**Deck list panel** (ListPanel in XML):
- Paste a deck list in "NUMBER CARDNAME" format.
- Each line fetched via `https://api.scryfall.com/cards/named?fuzzy=...`.

**Card spawning** (`spawn()` at line 2394):
- Creates TTS Card JSON with CustomDeck (1x1 grid), face/back URLs from Scryfall.
- Stores oracle text in Description, CMC in Name, oracle_id in Memo.
- DFC handling: uses both `card_faces[1]` and `card_faces[2]` image URIs.

**Custom JSON decoder** (`JSONdecode()` at line 2617):
- Hand-written Scryfall JSON parser (not `JSON.decode()`).
- Handles `all_parts` (related tokens), `card_faces` (DFC), and normal cards.
- `getNextCardDatFromList()` (line 2728) iterates cards in a list response.

### 3b. Card Importer (by Amuzet/pi)

**File:** `Card_Importer_314159265358.d936a8.lua` (~85k chars, 2357 lines)
**GUID:** `d936a8`

**Trigger:** Chat commands parsed in `onChat()` (line 1858). Not UI-driven — uses TTS chat.

**Chat command syntax:**
- Card name → searches Scryfall
- URL → imports deck from supported site
- `random` → spawns random card (with optional color/type/CMC filters)
- `oracle [name]` → shows oracle text
- `rulings [name]` → shows rulings
- `legal [name]` → shows format legality
- `print [name]` → shows all printings
- `token [name]` → searches related tokens
- `quality [1-5]` → sets image quality tier

**Supported deck sites (10+):**
| Site | Method |
|------|--------|
| Moxfield | JSON API (`api.moxfield.com/v2/decks/all/`) |
| Archidekt | JSON API (`archidekt.com/api/decks/`) |
| Scryfall | Export API (`/decks/.../export/json`) |
| MTGGoldfish | Download redirect |
| TappedOut | CSV export |
| Deckstats | Text export with `?export_txt=1` |
| Frogtown.me | HTML scraping → JSON extraction |
| CubeTutor | HTML scraping for card names |
| CubeCobra | CSV download |
| Pastebin | Raw paste → text format |
| Deckbox | HTML body extraction |

**Text format support:** UID (`scryfall-uuid`), DCK (`[SET:NUM]`), DEC (`[SET]`), plain (`N CardName`).

**Token engine** (`parseForToken()`, lines 394-639):
- Parses oracle text for "create ... token" patterns.
- Extracts color, P/T, type, keywords, name from oracle text.
- Builds precise Scryfall search filters (`t:`, `pow=`, `tou=`, `c=`, `keyword:`).

**Encoder integration** (lines 1917-1999):
- Registers as Encoder property. Creates per-card buttons: Respawn, Oracle, Rulings, Emblems & Tokens, Printings, Set Sleeve, Reverse Card.

**Request queue** (lines 1707-1741): FIFO queue, max 13 concurrent, sequential execution.

**Error handling:** All major functions wrapped in `pcall()`. Network retry logic (3 attempts for "service unavailable").

**Known bugs:**
- **TRIAGE #3**: `wr.text:match(...)` at line 1431-1437 — no `wr.is_error` check, nil crash on network failure.
- **TRIAGE #4**: Same pattern at lines 1456-1462 (copy-pasted Legal function).
- **TRIAGE #14**: `JSONdecode(wr.text)` at line 1491 without pcall — nil/malformed JSON crashes.
- **TRIAGE #15**: `JSONdecode()` on regex match that could return nil.
- **TRIAGE #16**: `wr.text` used without `wr.is_error` check in Text function.

### 3c. MTG Deck Loader (by Omes)

**File:** `MTG_Deck_Loader.91e680.lua` (~82k chars), `MTG_Deck_Loader.91e680.xml`
**GUID:** `91e680`

**Trigger:** Physical button object. "Load Deck (URL)" or "Load Deck (Notebook)".

**URL sources (7):** TappedOut, Archidekt, MTGGoldfish, Moxfield, DeckStats, Scryfall, Frogtown.me.

**Text formats:** MTG Arena `.txt`, `.dec` format, MTGO simple format.

**Card data:** Fetches from Scryfall API with language fallback system. Token auto-detection from oracle text.

**Spawn positions (5 fixed):**
| Position | Content |
|----------|---------|
| `{0.0, 1, 0.13}` | Main deck |
| `{1.47, 1, 0.13}` | Double-faced cards |
| `{-1.47, 1, 0.13}` | Sideboard |
| `{0.73, 1, -0.83}` | Commander |
| `{-0.73, 1, -0.83}` | Tokens |

**Advanced settings** (XML panel): Card back URL, language, token buttons toggle, force redownload, PNG graphics.

**Known bugs:**
- **TRIAGE #5**: `Content-Disposition` header nil at line 1512 → `string.find(nil,...)` crash. No `webReturn.error` check.

### 3d. Deck/Draft/Cube Importer (by rikrassen)

**File:** `MTG_DeckDraftCube_Importer.c5addf.lua` (~25k chars)
**GUID:** `c5addf`

**Trigger:** Click invisible button on importer object → modal UI.

**Three modes via tabbed UI:**
| Tab | Input | What it does |
|-----|-------|-------------|
| Deck | URL or text | Imports deck (same sites as Card Importer + text formats) |
| Draft | Set code (e.g. "CMR") | Generates 3 booster packs per seated player |
| Cube | Cube URL + config | Imports from CubeTutor/CubeCobra/TappedOut, configures packs |

**Backend:** Cloud API at `https://importer-m7vpzqazfa-uc.a.run.app` (GCP Cloud Run). Endpoints: `/build`, `/draft`, `/draftCube`. Response format: NDJSON.

**Settings:** 14 language dropdown, card back URL, "use states for double-sided cards" toggle.

**Known bugs:**
- **TRIAGE #6**: `hand = player.getHandTransform(1)` then `hand.position` BEFORE nil check at line 836. Crashes if player not seated.
- **TRIAGE #7**: Same pattern in draft function at lines 859-862.

### Importer comparison

| Feature | Global Spawner | Card Importer | Deck Loader | DeckDraftCube |
|---------|---------------|---------------|-------------|---------------|
| Single card search | Yes (UI) | Yes (chat) | No | No |
| Deck import | Basic (text) | 10+ sites | 7 sites | 7+ sites |
| Draft/Cube | No | No | No | Yes |
| Token search | Auto (all_parts) | Oracle parsing | Oracle parsing | Backend |
| Encoder integration | No | Yes (buttons) | No | No |
| Error handling | Basic | pcall + retry | Lock + timeout | Modal validation |

---

## 4. The Encoder System

**File:** `Encoder.02e062.lua` (~45k chars, 1519 lines)
**GUID:** `02e062` | **Version:** 4.6.1

The Encoder is the central card-state management hub. It tracks per-card properties, generates UI buttons on cards, and coordinates all modules.

### Architecture

```
    Modules register ──→ Encoder ←── Global references via getVar('Encoder')
    (Keywords, Phasing,    │
     Counter, Morph, etc.) │
                           ├── Properties{} (what can be attached to a card)
                           ├── Values{} (typed data slots)
                           ├── Menus{} (UI menu definitions)
                           ├── Styles{} (button appearance templates)
                           ├── Zones{} (hand zones for visibility)
                           ├── EncodedObjects{} (per-card state by GUID)
                           └── Players{} (per-player state by color)
```

### Core data structures

**EncodedObjects[guid]:**
```lua
{
  this = Object,       -- TTS object reference
  oName = string,      -- Original card name (restored on cleanup)
  oDesc = string,      -- Original description
  values = {},         -- valueID → current value
  encoded = {},        -- propID → boolean (enabled?)
  menus = {},          -- menuID → {open, pos}
  editing = nil,       -- propID being edited, or nil
  flip = 1 or -1,     -- Which side buttons appear on
  disable = false      -- Encoding suspended
}
```

**Properties[propID]:**
```lua
{
  propID, name, values = {valueID...},
  funcOwner = Object,  -- Module that owns this property
  activateFunc = string, -- Callback for button creation
  visible, visible_in_hand = 0/1/2, tags
}
```

**Values[valueID]:**
```lua
{
  valueID, validType = 'string'|'number'|'boolean'|'color'|'pattern(...)',
  default, desc, validate = function(val, cur)
}
```

### Button generation (`buildButtons()`, line 629)

Called whenever a card's state changes. Process:
1. Auto-detect hand state via `handCheck()` raycast.
2. Clear all existing buttons and inputs.
3. If NOT editing: iterate all Menus and enabled Properties, call each module's `activateFunc` / `createButtons()` respecting `visible_in_hand` rules.
4. If editing: only render the editing property's buttons + a close (X) button.

**Hand visibility rules:**
- `visible_in_hand=0`: Only on table.
- `visible_in_hand=1`: Only in hand.
- `visible_in_hand=2`: Always visible.

### Zone system (`buildZones()`, line 408)

Auto-creates zones for all player hands. Each hand zone registers enter/leave callbacks:
- Enter → `hideCardDetails()` → rebuilds buttons with hand=true.
- Leave → `showCardDetails()` → rebuilds buttons with hand=false.

### Persistence (`onSave()` / `onLoad()`)

Serializes all state to JSON. Object references → GUIDs, function references stripped. On load, uses `Wait.condition()` to safely re-attach references once modules spawn.

### Update system (lines 337-404)

Checks GitHub/Pastebin for newer Encoder or module versions. Can hot-reload the Encoder script. Supports main and beta branches via context menu.

### API surface (50+ functions, lines 829-1478)

See CLAUDE.md for the full API table. Key categories:

| Category | Functions |
|----------|-----------|
| Registration | `APIregisterProperty`, `APIregisterValue`, `APIregisterMenu`, `APIregisterStyle`, `APIregisterZone` |
| Object state | `APIencodeObject`, `APIobjGetProps`, `APIobjSetProps`, `APIobjGetAllData`, `APIobjSetAllData` |
| Property data | `APIobjGetPropData`, `APIobjSetPropData`, `APIobjEnableProp`, `APIobjDisableProp`, `APIobjResetProp` |
| Value data | `APIobjGetValueData`, `APIobjSetValueData`, `APIobjDefaultValue` |
| Toggle/Edit | `APItoggleProperty`, `APIsetEditing`, `APIgetEditing`, `APIclearEditing` |
| UI | `APIrebuildButtons`, `APIformatButton`, `APIFlip`, `APIgetFlip` |
| Player parallel | `APIencodePlayer`, `APIplyGetPropData`, `APIplySetPropData`, etc. |
| Encoding control | `APIdisableEncoding`, `APIenableEncoding` |
| Utility | `APIversionComp`, `APIobjGetOName`, `APIobjCloneData`, `APIobjRemove` |

### Event handlers

| Event | Line | Action |
|-------|------|--------|
| `onObjectEnterZone` | 464 | Calls zone's `func_enter` callback |
| `onObjectLeaveZone` | 470 | Calls zone's `func_leave` callback |
| `onObjectLeaveContainer` | 475 | Updates object reference, rebuilds buttons |
| `onObjectDestroyed` | 488 | If Encoder destroyed: restores all original names, clears all buttons |
| `onObjectDropped` | 509 | Re-checks hand state, rebuilds buttons; re-registers dropped modules |

**Known bugs:**
- **TRIAGE #17**: `updateCheck()` and `getMenuModule()` callbacks don't check `wr.error` — `string.match(nil,...)` crashes on network failure.

---

## 5. Encoder Modules

10 modules register with the Encoder to add card functionality.

### Keywords (`Keywords.ae12d3.lua`)

**Mechanic:** Keyword ability icons and counters (Deathtouch, Flying, Haste, etc.)

**Registers:** 26 values (24 keyword counters + `activeIcons` + `iconMenuOn` + `iconLayout`). Property: `"Keywords"`

**Buttons:** Dynamic icon menu (>>> / <<<) with toggleable keyword buttons. Icons render as decals on the card. Two layout modes: on art or above card.

**Interaction:** Click keyword buttons to add/remove. Left-click increments counter keywords, right-click decrements.

**Known bugs:**
- **TRIAGE #11**: `enc.call("APIobjGetPropData")` return not nil-checked at lines 189-190.
- **TRIAGE #26**: No `clearButtons()` before `createButtons()` — buttons can accumulate.

### Phasing (`Phasing.c2df33.lua`)

**Mechanic:** Phase out (card becomes unselectable with "PHASED OUT" label).

**Registers:** 1 value (`mtg_phased` boolean). Property: `"Phase Out"`, tags: `"tool,face_prop"`.

**Buttons:** Single "PHASED OUT" button when enabled.

**Known bugs:**
- **TRIAGE #10**: `tooltip="This is Phased Out."` is placed inside the `rotation` table instead of the outer `createButton` table — tooltip never displays.

### Color Module (`Color_Module.b8b8df.lua`)

**Mechanic:** WUBRG color identity display.

**Registers:** 1 value (`mtg_colors` with pattern validation `^[wubrg]*$`). Property: `"MTG Colors"`, tags: `"basic,face_prop"`.

**Buttons:** 5 color toggle buttons (W/U/B/R/G). Edit mode allows selecting multiple.

**Known bugs:**
- **TRIAGE #13**: `temp` variable used as button label at lines 129, 146 but never defined — renders as nil.

### Counter (`Counter.def0af.lua`)

**Mechanic:** Large numerical counter (0-999) for arbitrary tracking.

**Registers:** 1 value (`picounter` number). Property: `"Counter"`, tags: `"basic"`.

**Buttons:** Large center display with shadow outline (9 shadow copies for depth effect), close button, clickable increment/decrement.

**Interaction:** Left-click +1, right-click -1. Accepts typed numbers.

### Morph (`Morph.25f968.lua`)

**Mechanic:** Face-down 2/2 creature (Morph).

**Registers:** 3 values (`mtg_morphed` boolean, `cardName` string, `cardDesc` string). Property: `"Morph"`, tags: `"tool,face_prop"`, `visible_in_hand=1`.

**Buttons:** "< Morph >" button with decal. Flips card face-down, sets name to "Morph", description to "2/2 colorless, typeless creature".

**Interaction:** Click to toggle morph. Automatically disables Manifest if both enabled.

### Manifest (`Manifest.255a99.lua`)

**Mechanic:** Face-down 2/2 creature (Manifest).

**Registers:** 3 values (`mtg_manifested`, `cardName`, `cardDesc`). Property: `"Manifest"`, tags: `"tool,face_prop"`, `visible_in_hand=1`.

**Buttons:** "< Manifest >" button with decal. Same flip behavior as Morph.

**Interaction:** Click to toggle. Disables Morph if both enabled.

### Notepad (`Notepad.7a0067.lua`)

**Mechanic:** Write notes on cards.

**Registers:** 1 value (`note` table: `{text='', editON=true}`). Property: `"Notepad"`, tags: `"tool"`, `visible_in_hand=1`.

**Buttons:** Edit toggle (pencil/envelope icon), text input field (edit mode), or text display (view mode). Background panel. Auto line-wrapping using a character width lookup table (lines 182-301).

### Scry Module (`Scry.de4346.lua`)

**Mechanic:** Top/Bottom/Graveyard buttons for scried cards.

**Registers:** No custom values. Property: `"Scry Module"`, tags: `"tool,table_tool"`, `visible=false`, `visible_in_hand=2`.

**Buttons:** Three buttons on scried cards:
- ▲ Move to top of library
- ▼ Move to bottom of library
- ☠ Move to graveyard

**Trigger:** Enabled by Global's `scry1()` function via `APIobjEnableProp("πScry")`. Auto-disables when card leaves scry zone or is dropped.

**Known bugs:**
- **TRIAGE #12**: `tableGUIDs[playerColor]["libraryZone"]` / `["graveyard"]` accessed without nil guards at lines 182, 206, 229.

### Menu (`Menu.c369d7.lua`)

**Mechanic:** Property list UI for card management.

**Registers as menu** (not property): `menuID = "πMenu"`.

**Buttons:** Toggle button (<<< / >>>). When open, lists all registered properties ordered by `propOrder` table (first 2 letters match). Includes "Flip Menu" and "Disable Encoding" buttons.

**Known bugs:**
- **TRIAGE #18**: `enc.call("APIobjGetProps")` could return nil — `onProps[h]` at line 163 would crash.

### Is_it_a_token (`Is_it_a_token.716ee6.lua`)

**Mechanic:** Marks cards as tokens.

**Registers:** 1 value (`mtg_token` boolean). Property: `"Is Token"`, tags: `"tool"`.

**Buttons:** Single "Token" button. Supports multi-select toggle (applies to all selected objects).

---

## 6. TyrantNomads Easy Modules Unified

**File:** `TyrantNomads_Easy_Modules_Unified.b93b40.lua` (~113k chars, largest script)
**GUID:** `b93b40` | **Version:** 3.1415

An auto-encoding framework that extends the Encoder with automatic card parsing, counter/P/T tracking, ownership, and DFC handling.

### Registration flow

```
Card Dropped → onObjectDropped()
  → TryTimedEncoding(object)
    → APIencodeObject()
    → APIobjEnableProp("_MTG_Simplified_UNIFIED")
    → InitializeCardData()
      → ParseCardData() — extracts stats, types, abilities from name/description
      → TryAssignOwnership() — detects owner via zone
      → APIobjSetPropData() — stores parsed data
      → APIrebuildButtons() — generates UI
```

### Per-card data stored in Encoder (`tyrantUnified` value)

Key fields:
- `cardFaces[1..2]` — basePower, baseToughness, isPlaneswalker, pwAbilities (array of `{abilityDelta, abilityText}`)
- `power`, `toughness`, `plusOneCounters`, `namedCounters`
- `doubleFaceType` — `"none"`, `"split"`, `"flip"`, `"modal"`, `"werecard"`, `"weredrazi"`, `"discovery"`, `"ascendant"`, `"oldImport"`
- `doubleFaceStates` — true if TTS States are used for DFC
- `ownerColor`, `controllerColor`
- `displayCounters`, `displayPowTou`, `displayPlusOne`, `displayOwnership`, `displayDFC`

### Buttons created on cards (lines 503-1768)

**Left sidebar toggles** (vertical stack):
| Button | Label | Toggles |
|--------|-------|---------|
| Counter/Loyalty | ① | `displayCounters` + `displayPlaneswalkerAbilities` |
| Power/Toughness | 1/ | `displayPowTou` |
| +1/+1 Counter | +1 | `displayPlusOne` |
| Exact Copy | ⬚ | Spawns duplicate |
| Re-import | (conditional) | Deletes and re-fetches from Scryfall |
| Emblems & Tokens | (conditional) | Spawns related tokens |

**Center displays** (when enabled):
- Counter: inc/dec buttons (+1, +10, right-click for -1/-10). For planeswalkers: ability slot buttons.
- P/T: `(base + modifier) / (base + modifier)` with per-stat inc/dec.
- +1/+1: Counter with +1/+10 buttons.
- Ownership gem: Shows owner/controller colors. Click to claim.
- DFC toggle: Shows face name, click to flip.

### Chat commands

| Command | Effect |
|---------|--------|
| `auto encode on/off` | Auto-encode dropped cards |
| `auto powtou on/off` | Auto-show P/T on creatures |
| `auto plusone on/off` | Auto-show +1/+1 counters |
| `auto counter on/off` | Auto-show counters |
| `auto dfc on/off` | Auto-show DFC toggle |
| `auto owner on/off` | Auto-show ownership |
| `auto player on/off` | Per-player auto-encode |
| `force encoder update` | Force-download latest Encoder |
| `force importer update` | Force-download latest Importer |
| `module help` | List commands |
| `module settings` | Show current settings |

### DFC type detection (lines 2518-2553)

Classifies double-faced cards by analyzing both faces' type lines:
- Both Instant/Sorcery → `split`
- Daybound/Nightbound → `werecard`
- Back is Eldrazi → `weredrazi`
- Back is legendary land → `discovery`
- Front creature, back planeswalker → `ascendant`
- One side is non-legendary land → `modal`
- Old "//" divider format → `oldImport`

### Deck tracking (lines 2698-2839)

When 7+ cards enter the same scripting zone, auto-assigns that deck to the zone's player color. Propagates ownership to all cards.

**Known bugs:**
- **TRIAGE #27**: Per-object `enc.call()` in selection loop (line 1820-1821) — O(n) cross-object calls, but selections are typically small.
- Linter: 23 warnings (shadowed variables, undefined references like `sm`, `Style`, `posB`).

---

## 7. Card Interaction Flow

End-to-end flow from import to gameplay:

```
1. IMPORT
   Card Importer / Deck Loader / DeckDraftCube → Scryfall API
   → spawnObjectJSON() creates TTS Card with:
     - Name: "CardName\nType Line [CMC]CMC"
     - Description: Oracle text + P/T
     - Memo: oracle_id
     - CustomDeck: face/back image URLs

2. ENCODING (automatic via TyrantNomads)
   Card dropped on table → onObjectDropped()
   → TyrantNomads.TryTimedEncoding()
     → Encoder.APIencodeObject() — creates EncodedObjects entry
     → Encoder.APIobjEnableProp("_MTG_Simplified_UNIFIED")
     → TyrantNomads.InitializeCardData()
       → ParseCardData() extracts P/T, abilities, DFC type from Name/Description
       → Stores parsed data via APIobjSetPropData()
     → Encoder.buildButtons() renders:
       - TyrantNomads buttons (P/T, counters, DFC, ownership)
       - Menu module button (<<< for property list)
       - Any other enabled module buttons

3. GAMEPLAY
   User clicks button → module's callback function
   → Reads current state via APIobjGetPropData()
   → Modifies values
   → Writes via APIobjSetPropData()
   → Calls APIrebuildButtons() to re-render

4. ZONE TRANSITIONS
   Card enters hand zone → Encoder hides table-only buttons
   Card leaves hand zone → Encoder shows table buttons
   Card enters playmat → Global adds context menus (Token Copy, Cascade, Morph)
   Card enters library → Global adds context menus (Cascade, Reveal, Ramp)

5. PERSISTENCE
   Game saved → Encoder.onSave() serializes all state to JSON
   Game loaded → Encoder.onLoad() restores state, rebuilds buttons
   Undo/Rewind → STATE LOST for button.memo, GMNotes, object value/value1 fields
```

---

## 8. State Tracking

### Command Zones (8 scripts, 4 standard + 4 partner)

**Standard files:** `Blues_Command_Zone.8a7324.lua` (canonical), copies: Greens `.5667d8`, Reds `.d3458b`, Whites `.5a046b`

**Partner files:** `Blues_Command_Zone_Partner.33a8d8.lua` (canonical), copies: Greens `.26f103`, Reds `.63026f`, Whites `.187eab`

**Standard trackers (8 values):**
| Index | Counter | Increment |
|-------|---------|-----------|
| 1 | Life | ±1 |
| 2 | Commander Tax | ±2 |
| 3-5 | Commander Damage (3 opponents) | ±1 |
| 6 | Experience | ±1 |
| 7 | Energy | ±1 |
| 8 | Poison | ±1 |

**Partner trackers (12 values):** Same as standard + 4 additional commander damage slots.

**State persistence:** `onSave()` → `JSON.encode({value1, value2, ...})`. `onLoad()` → `JSON.decode(saved_data)` → loads into `value1`.

**Fixed bugs:**
- **TRIAGE #2 (FIXED):** Previously loaded into `value` instead of `value1`, causing nil after undo/rewind. Fixed in all 8 CZ scripts.

### Hand Cards Counters (4 scripts)

**Canonical:** `Blues_Hand_Cards_counter.6d88d4.lua`, copies: Greens `.c87c8f`, Reds `.cbd824`, Whites `.ed7f56`

**Feature:** Real-time card count display for a player's hand. Dynamically repositions to followed player's hand zone.

**Context menu:** 10 color options to select which player to follow.

**Creates scripting trigger zones** dynamically. Uses `Global.setVar("timerrID")` to coordinate cleanup across instances.

**Known bugs:**
- **TRIAGE #19**: `Wait.time(..., 10, 0)` — 10-second delay before scripting zone cleanup.
- **TRIAGE #24**: `updateSave()` defined but never called, references undefined `value`.
- **TRIAGE #25**: `scriptingZone = ""` (string) later compared to objects.

### Avatar Life Counters (10 scripts)

**Pattern:** `Jace_Beleren.aa5a55.lua`, `Ajani_Goldmane.d2803f.lua`, `Chandra_Nalaar.b99233.lua`, `Gideon_Jura.f2d023.lua`, `Karn.145b9d.lua`, `Liliana_Vess.839a8c.lua`, `Nissa_Revane.5c6bc5.lua`, `Sarkhan_Vol.35b0c3.lua`, `Teferi.a06a02.lua`, `Tezzeret.46529b.lua`

**Feature:** Simple counter (0-99). Left-click +1, right-click -1.

**State:** Single integer in JSON array via `script_state`.

**Known bugs:**
- **TRIAGE #21**: `JSON.decode(saved_data)` not validated — corrupt data makes counter show "nil".
- **TRIAGE #23**: `color=f_size` (number) immediately overwritten by `color=bg_color`. Dead assignment.
- Linter: `duplicate_keys` error on `color` in all 10 files. `undefined_variable` for `value` in all 10 files.

### Loyalty Counters (4 scripts)

**Files:** `Loyalty.2e5be8.lua` + `.1`, `.2`, `.3` variants (identical).

**Feature:** Same as avatar counters but positioned differently (for planeswalker cards).

### P/T Counters (5 scripts)

**Files:** `11.7c9dfd.lua` + `.1`, `.2`, `.3` variants (similar). Also `-X-X.c7a313.lua` + variants.

**`11.7c9dfd.lua`:** Advanced P/T counter with 8 buttons (P+1, P-1, T+1, T-1, both+1, both-1, +10, reset), light/dark mode toggle, dynamic font sizing.

**`-X-X.c7a313.lua`:** Simpler paired counter (2 values, left/right buttons).

**Linter:** 18+ warnings in `11.7c9dfd.lua` — `f_color`, `labelP`, `labelT` all undefined.

### Turn Counters (4 scripts)

**Canonical:** `Turn.13aa7f.lua`, copies: `.94a28c`, `.a657a3`, `.cef7f1`

**Feature:** Turn number display + per-player timer (minutes:seconds). Responds to `onPlayerTurn()` event.

**Chat commands:** `timers on`, `timers off`, `reset life`.

**Known bugs:**
- **TRIAGE #22**: All functions defined twice. Second copy overwrites first. Only difference: button position values.

### Timer scripts (4 scripts)

**Files:** `Timer.29f427.lua`, `.57b8f3.lua`, `.809133.lua`, `.9df6a3.lua`

Largely duplicate of Turn scripts with minimal differences. Appear to be per-player timer displays.

---

## 9. Treachery Mode

**Randomizer:** `MTG_Treachery_Randomizer.7cd01b.lua` (GUID `7cd01b`)

**Feature:** Implements the MTG Treachery variant where players receive secret identity cards.

**UI:** 5 buttons — Start, +/- Players (4-8), U/R/M rarity toggles (Uncommon/Rare/Mythic).

**Process:** Selects random identity cards from contained objects based on player count and enabled rarities, spawns them, then destroys itself.

**No save/load** — settings reset on reload.

### Identity Cards (14 scripts)

Each identity card is a standalone script. Two patterns observed:

**Type 1 — Token spawners** (e.g., `The_Gathering_Identity_Leader_Mythic.d8427d.lua`):
- Creates 5 color buttons + close button.
- Double-click detection for token spawning.
- Embeds JSON card definitions for token objects.

**Type 2 — Counter identities** (e.g., `Her_Seedborn_Highness_Identity_Leader_Uncommon.2ceb28.lua`):
- Simple counter (0-99) with close button.
- Double-click X to clear all buttons.

**All identity scripts set `noencode = 1`** to prevent Encoder serialization.

### Identity card list

| File | Identity | Rarity |
|------|----------|--------|
| `The_Gathering...d8427d` | Leader | Mythic |
| `The_Void_Tyrant...e4a187` | Leader | Rare |
| `The_King_over_the_Scrapyard...9c31d6` | Leader | Rare |
| `The_Old_Ruler...8f7df8` | Leader | Uncommon |
| `The_Queen_of_Light...4a9a17` | Leader | Uncommon |
| `The_Chaos_Bringer...1254e2` | Leader | Uncommon |
| `The_Blood_Empress...37817e` | Leader | Uncommon |
| `Her_Seedborn_Highness...2ceb28` | Leader | Uncommon |
| `The_War_Shaman...47ceb9` | Assassin | Rare |
| `The_Bio-Engineer...5b3301` | Assassin | Mythic |
| `The_Beastmaster...a8422e` | Assassin | Uncommon |
| `The_Wearer_of_Masks...e8fe44` | Traitor | Mythic |
| `The_Grenadier...c224ba` | Traitor | Uncommon |
| `The_Gatekeeper...ed4631` | Traitor | Uncommon |
| `The_Summoner...be1838` | Guardian | Rare |
| `The_Marshal...99809a` | Guardian | Uncommon |

---

## 10. Peripheral Scripts

### Auto Player Promoter (`Auto_Player_Promoter.cd83de.lua`)

Ensures all players maintain elevated permissions. Tracks manually-demoted players to avoid re-promoting them. Hooks: `onPlayerConnect()`, `onPlayerDisconnect()`. Well-structured with config options and documentation.

**TRIAGE #20**: `JSON.decode(saveData)` result not validated — corrupt save makes `_demotedPlayerSteamIds` nil.

### Hand Counter (`Hand_Counter.02b95a.lua`)

Simple per-player hand card count (updated every 1 second). Non-interactive display.

**Linter:** 6 undefined variables (`on`, `player`, `cstr`, `nButs`, `inds`, `lab`) — appears broken or requires global state set externally.

### Planes/Phenomena (`Planes_Phenomena.23c2f7.lua`)

Shuffle container. Auto-shuffles on load and when cards enter. Same as MTGA Avatars bag.

### MTGA Avatars (`MTGA_Avatars_Life_Counters.aa0cd5.lua`)

Bag that auto-shuffles contents. 8 lines of code.

### Custom Dice (13 scripts)

Various dice: d20, d6, coins. Pattern: `onObjectRandomize()` → wait for rest → broadcast result with player color.

### Custom Model (7 scripts)

Coin flips and labeled dice. Same pattern as Custom Dice.

---

## 11. Linter Summary

**349 total warnings/errors** from `selene`.

### Top issues by type

| Count | Issue | Impact |
|-------|-------|--------|
| 24 | `undefined_variable: sm` | TyrantNomads — likely a renamed/removed variable |
| 24 | `duplicate_keys: color` | All avatar scripts — `color=f_size` then `color=bg_color` |
| 16 | `undefined_variable: value` | Avatar scripts — dead `updateDisplay()` references `value` |
| 16 | `undefined_variable: reloading` | Card Importer — conditional flag not always set |
| 16 | `undefined_variable: nClick` | Identity scripts — double-click detection variable |
| 13 | `undefined_variable: Style` | Card Importer — Encoder style reference |
| 12 | `if_same_then_else` | Dice scripts — identical branches for different roll values |
| 10 | `undefined_variable: posB` | Card Importer — button positioning |
| 8 | `undefined_variable: timerID` | Hand counter — coordination variable |
| 8 | `undefined_variable: owner` | Card Importer — card ownership |

### Top files by warning count

| Warnings | File | Notes |
|----------|------|-------|
| 48 | `Card_Importer.d936a8.lua` | Many globals assumed from Encoder context |
| 39 | `Keywords.ae12d3.lua` | Complex module with many dynamic references |
| 39 | `Global.-1.lua` | Shadowed variables, undefined refs |
| 23 | `TyrantNomads.b93b40.lua` | Renamed/removed variables |
| 23 | `MTG_Treachery_Randomizer.7cd01b.lua` | Undefined UI state variables |
| 18 | `11.7c9dfd.lua` | Undefined `f_color`, `labelP`, `labelT` throughout |
| 17 | `MTG_Deck_Loader.91e680.lua` | Network error handling gaps |
| 16 | `Menu.c369d7.lua` | Shadowed variables |
| 13 | `Encoder.02e062.lua` | Shadowed variables in save/load |

### Notable linter-revealed dead code

- `Hand_Counter.02b95a.lua`: References 5 undefined variables — update function appears broken.
- `11.7c9dfd.lua`: `f_color` used 6 times but never defined — button font colors are nil.
- Avatar scripts: `updateDisplay()` references `value` (undefined) — suggests functions are dead code, second definition overwrites first.
- `Turn.13aa7f.lua`: All functions defined twice — second copy overwrites first (TRIAGE #22).
- `Custom_Dice` coin scripts: `if_same_then_else` — all "nothing" branches are identical.

---

## Script Dependency Graph

```
Global.-1.lua ──────→ Encoder (02e062) ←──── Card_Importer (d936a8)
    │                      ↑                        ↑
    │                      │                  TyrantNomads (b93b40)
    │                      │                        ↑
    │                      ├── Keywords (ae12d3)     │
    │                      ├── Phasing (c2df33)      │
    │                      ├── Color_Module (b8b8df)  │
    │                      ├── Counter (def0af)       │
    │                      ├── Morph (25f968) ←───────┤ (toggleMorph called from Global)
    │                      ├── Manifest (255a99)      │
    │                      ├── Notepad (7a0067)       │
    │                      ├── Scry (de4346)          │
    │                      ├── Menu (c369d7)          │
    │                      └── Is_it_a_token (716ee6) │
    │                                                 │
    ├── Deck_Loader (91e680)     [standalone]         │
    ├── DeckDraftCube (c5addf)   [standalone]         │
    └── data{} ──→ per-player GUIDs (36 lookups)      │
                                                      │
    Standalone (no cross-object calls):               │
    ├── Command Zones (8 scripts)                     │
    ├── Hand Cards Counters (4 scripts)               │
    ├── Turn/Timer (8 scripts)                        │
    ├── Avatar Counters (10 scripts)                  │
    ├── Loyalty Counters (4 scripts)                  │
    ├── P/T Counters (5+ scripts)                     │
    ├── Custom Dice (13 scripts)                      │
    ├── Identity Cards (14 scripts)                   │
    ├── Treachery Randomizer (1 script)               │
    ├── Auto Player Promoter (1 script)               │
    └── Bags: Planes_Phenomena, MTGA_Avatars          │
```

### Cross-object call patterns

| Caller | Target | Method | Frequency |
|--------|--------|--------|-----------|
| Global | Encoder | `Encoder.call("API...")` | 15+ calls |
| Global | Morph | `Morph.call('toggleMorph')` | 1 call |
| TyrantNomads | Encoder | `enc.call("API...")` | 20+ calls |
| TyrantNomads | Card_Importer | `importer.call(...)` | 3 calls (reimport, tokens) |
| Card_Importer | Encoder | `enc.call("API...")` | 10+ calls |
| All Modules | Encoder | `enc.call("API...")` | 5-15 calls each |
| Hand Counter | Global | `Global.setVar("timerrID")` | 1 call |
| Scry | Global | reads `data[]` table | 3 accesses |
