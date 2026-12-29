# PvP Brackets Core

PvP Brackets helps you plan a PvP twink in **World of Warcraft: Forever**, one level bracket at a time. This one addon covers every bracket from level 10 to 59.

The planner works, but the bracket content is not written yet: every bracket's gear, to-do and shopping lists are still empty. So for now you can pick a bracket and see the framework, not real gear advice.

## What it does

- Has ten brackets built in, five levels each: 10-14, 15-19, 20-24, 25-29, 30-34, 35-39, 40-44, 45-49, 50-54 and 55-59. It knows which one covers your level.
- Lets you plan for any bracket, class and race, not only your current character. Your faction is always your own character's faction.
- Opens a character-screen window: your planned gear in the equipment slots around your character model, a **Planned stats** tab and a **Planner** tab with the gear, to-do and shopping lists.
- Suggests gear from lower brackets too, nearest bracket first.
- Tracks your progress from the game itself: equipped gear, items in your bags and completed quests.
- Remembers your choices and the minimap button position between sessions.
- Adds a minimap button and a read-only page under Options → AddOns → PvP Brackets Core.

## Install

1. Install the [Blazon](https://www.curseforge.com/wow/addons/blazon) library (required): the UI is built with it.
2. Copy the `bracket-core` folder into your Forever AddOns folder:

   `World of Warcraft\_forever_\Interface\AddOns\`

3. Restart the game or type `/reload`, and make sure the addon is enabled in the AddOns list.
4. Type `/bracket` to check that it is loaded.

That is all you need. If you installed the older separate bracket modules (`bracket-19` and so on), you can remove them: everything is in this addon now.

## Using it

| Command | What it does |
| --- | --- |
| `/bracket` or `/bracket status` | Shows the version, the brackets and which one covers your level. |
| `/bracket window` or `/bracket ui` | Opens or closes the planner window. If the window is turned off, the Options page opens instead. |
| `/bracket summary` | Prints your progress for the bracket you are planning for: done/total overall and per list (gear, to-do, shopping). |
| `/bracket summary <level\|id>` | The same for another bracket, picked by level or bracket id, for example `/bracket summary 37`. The id is the bracket's top level (`14` ... `59`). |

Anything else prints the usage line.

The **minimap button** opens the planner, the same as `/bracket window`. Drag it to move it around the minimap.

In the **planner window**, the bar at the top has drop-downs for the bracket, race and class you plan for. "Auto" means the value follows your logged-in character. Your faction crest is shown but cannot be changed.

The **Options page** (Esc → Options → AddOns → PvP Brackets Core) is read only. It shows the bracket, class and race you are planning for. You change them in the planner window.

When you plan for a different class or race than your own, the progress is a *preview*: it is still read from the character you are logged in with.

## Settings

Settings live in [`bracket-core/Config.lua`](bracket-core/Config.lua). Edit the file and `/reload` to change them.

| Setting | Default | What it does |
| --- | --- | --- |
| `ENABLED` | `true` | Turns the whole addon off: no slash command, no brackets, no planner. |
| `PLANNER_ENABLED` | `true` | Builds the gear, to-do and shopping lists and their progress. |
| `EVENTS_ENABLED` | `true` | Listens for level-ups and equipment, bag and quest changes so progress stays current. |
| `UI_ENABLED` | `true` | The planner window, the Options page and the minimap button. Chat commands keep working when off. |
| `MINIMAP_BUTTON_ENABLED` | `true` | Shows the minimap button. |
| `CHARACTER_VIEW_ENABLED` | `true` | The character-screen planner window. When off, `/bracket window` opens the Options page. |
| `GEAR_FROM_LOWER_BRACKETS` | `true` | Gear suggestions also include gear from lower brackets. |
| `LOCK_FACTION` | `true` | Always plan for your own character's faction; races are limited to it. |
| `PERSIST_ENABLED` | `true` | Saves your choices and the minimap button position. |
| `TALENTS_ENABLED` | `false` | Placeholder for the old talent point system; not implemented yet. See [`docs/TALENTS.md`](docs/TALENTS.md). |
| `SLASH_COMMAND` | `"/bracket"` | The chat command. |
| `MIN_LEVEL` / `MAX_LEVEL` | `10` / `59` | The level range the built-in brackets cover. |
| `ADDON_NAME` | `"bracket-core"` | Folder name used to read the TOC title and version. |
| `VERSION` | `"0.2.0-alpha"` | Shown until the packager fills in the TOC version. |

Your choices and the minimap button position are saved account-wide in the SavedVariables table `BracketCoreDB`. The version shown in game comes from the TOC (`@project-version@`, filled in by the packager) and falls back to `Config.VERSION`.

## Development

**Tests** are plain Lua, no game client needed. They load the [Blazon](https://github.com/GauteR/blazon) library from `BLAZON_PATH` (the addon folder) or from a sibling `addons/blazon` checkout. Run them all:

```bash
for f in tests/test_*.lua; do lua "$f"; done
```

| Test | Covers |
| --- | --- |
| `test_segment_registry.lua` | The bracket registry, level lookups and status output |
| `test_context.lua` | The planning context (bracket, class, faction, race) |
| `test_planner.lua` | Gear, to-do and shopping lists and progress |
| `test_model_events_shared.lua` | Content validation, callbacks and module registration |
| `test_ui.lua` | Planner controls, planner hosts, minimap button maths, saved choices |
| `test_ui_lib.lua` | The UI library (slots, stats, theme) |
| `test_blazon_dep.lua` | Blazon is found by the test loader (`BLAZON_PATH` or a sibling checkout) and its absence fails loudly |
| `test_view.lua` | The character-screen planner window |
| `test_talents_stub.lua` | The talents placeholder |
| `test_integration.lua` | The real addon with the built-in brackets and the planner |
| `test_release_meta.lua`, `test_changelog_meta.lua` | Release and changelog scripts |

**Local install**: `scripts/publish-local.sh` or `scripts/publish-local.ps1` copies the addon into your Forever AddOns folder. Point it there with `--destination` / `-Destination`, the `BRACKET_CORE_FOREVER_ADDONS` environment variable, or `scripts/forever-addons.path` (copy it from `forever-addons.path.example`). Then `/reload` in game.

**Release**: see [`docs/RELEASE.md`](docs/RELEASE.md).

| Doc | Contents |
| --- | --- |
| [`docs/API.md`](docs/API.md) | The core API: brackets, content model, planner, context, UI library, events |
| [`docs/SEGMENTS.md`](docs/SEGMENTS.md) | The built-in brackets and how their data is laid out |
| [`docs/TALENTS.md`](docs/TALENTS.md) | The talents placeholder |
| [`docs/HANDOFF.md`](docs/HANDOFF.md) | Handoff notes: layout, release model, open steps |
| [`docs/RELEASE.md`](docs/RELEASE.md) | Releasing and local install |
| [`docs/CURSEFORGE.md`](docs/CURSEFORGE.md) | CurseForge project description |

## License

[MIT](LICENSE) © 2026 GauteR
