# MTG Deluxe Table [Scripted] — Community Fork

A community fork of [MTG Deluxe Table [Scripted]](https://steamcommunity.com/sharedfiles/filedetails/?id=2688047075) by Malixx for Tabletop Simulator.

The original mod is a popular (~70k subscribers) scripted Magic: The Gathering table featuring deck importers, life counters, command zones, and scripted game mechanics. It hasn't been updated since December 2021 and has several known bugs.

## Why this fork exists

- **Undo/Rewind breaks game state** — life totals, counters, and other values reset when using TTS undo
- **Periodic lag spikes** from a background polling script
- **Deck import errors** with certain deck lists
- **Various scripting bugs** that the original author hasn't addressed

## Setup

### Prerequisites
- [Tabletop Simulator](https://store.steampowered.com/app/286160/Tabletop_Simulator/)
- Python 3.x (for the extract/embed tools)
- VSCode with the [Tabletop Simulator Lua](https://marketplace.visualstudio.com/items?itemName=rolandostar.tabletopsimulator-lua) extension (optional, for live editing)

### Development workflow

```bash
# Extract Lua scripts from the TTS save into editable files
python tools/extract_scripts.py

# After making changes, re-embed into a save file
python tools/embed_scripts.py MTGDeluxe.json build/output.json
```

## Credits

- **Malixx** — original mod creator
- **Omes** — MTG Deck Loader
- **rikrassen** — MTG Deck/Draft/Cube Importer
- **Azumet** — Card Importer
- **TyrantNomad** — Easy Modules Unified
- **Oops I Baked a Pie** — scripted buttons and shortcuts
- **Larikk** — Custom Card Back Changer
