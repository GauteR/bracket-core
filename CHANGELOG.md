# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- Windows, panels and the dropdown are built with the Blazon library, which is now a required dependency (`## Dependencies: blazon`). `UI.CreateWindow` is a `Blazon.Window`; `UI.CreatePanel(parent, name, classes)` is a Blazon box in the bracket-core panel look and `UI.ApplyPanelStyle` is removed. The title bar is Blazon's slate colour instead of the former dark grey. Slot buttons, tabs and the stat list use Blazon too (`Blazon.Icon`, `Blazon.Scroll`): the stat list scrolls with the mouse wheel and a thin bar instead of Blizzard's scroll template, `UI.CreateStatList` takes positive insets, and `UI.Theme.QualityColor` is replaced by `UI.Theme.QualityClass` (a `border-item-*` class). Dropdown rows highlight through Blazon `hover:` classes. Needs Blazon 0.5.0 or newer.
- License is MIT (was documented as all rights reserved; the `LICENSE` file was already MIT).

- Addon list icon and minimap button use the PvP Brackets logo (`Interface\AddOns\bracket-core\Media\logo.tga`, shipped in bracket-core and shared by the modules).
- The Options page no longer shows the progress summary (it is still in `/bracket summary` and other hosts). `Window.Create` takes `opts.summary = false` to leave it out.
- The Options page is read only: it shows the current bracket, race and class and the progress summary, but nothing can be set there (no `<` / `>` and no reset button); choices are made in the planner window. `Window.Create(parent, y, {readOnly = true})`.
- Bracket, class and race of the planning context are concrete values: filled in once from the logged-in character (bracket for the level, class, race), saved in `BracketCoreDB` and kept until changed, so they do not follow alts or level-ups. `Context.Reset` (the Options button) picks the current character's values again; the dropdowns list concrete values only; `Context.Cycle` no longer passes through nil for class and race; a character with an unknown class or race token leaves that value unset. Unlocked faction cycling gives a race of the other faction the new faction's first race.
- The faction of the planning context is locked to the logged-in character (`Config.LOCK_FACTION`, on by default): `Context.Cycle("faction")` is refused, a faction in `Context.Set` is ignored, a race of the other faction is rejected, the race list is limited to the own faction and the Options page has no faction row. New `Context.Options(field)`.
- The planner no longer follows the logged-in character: the bracket always has a concrete default (the bracket for the player's level when first used, else the lowest) and stays until changed; class, faction and race default to Auto. `Context.Defaults`; `Reset` returns to the defaults. Without a bracket argument, `/bracket summary` uses the planning bracket.

### Added
- All ten brackets (10-14 ... 55-59) are built in (`Data/Segments.lua`), so `bracket-core` is the only addon.
- Character view (equipment slots, planned stats, planner tab) as `BracketCore.View` (`UI/CharacterView.lua`, flag `CHARACTER_VIEW_ENABLED`). It is the planner host with priority 10, opened by `/bracket window` and the minimap button.
- The class dropdown lists all classes and greys out (disables) the ones the chosen race cannot play; the current class is never disabled. Dropdown entries take a `disabled` flag.
- The class list follows the race: `Traits.RACE_CLASSES` (classic set plus Dwarf Shaman, Undead Paladin and Skyborne, which differs per faction), `Traits.ClassesFor` and `Traits.ClassAllowed`. `Context.Choose(field, value)` sets one field; choosing a race that cannot play the chosen class gives that race's first class (also when cycling). `Context.Set` stays permissive and the current class always stays listed, so a combination missing from the table is never forced or hidden. Not verified against the client.
- Skyborne as a race for both factions (one `Traits.RACES` entry per faction, same token; `Traits.RaceInFaction(token, faction)`). The token is unverified in game.
- Planned stats in character-screen sections: `UI.Stats.Describe(totals, ranges)` lays out Primary Attributes, Weapons (main hand and ranged damage, attack power), Modifiers (crit, haste, spell damage, spell healing), Defense (defense, dodge, armor) and Resistances (with school icons). `Stats.Sum` now covers all of these (`Stats.SOURCES`; the first matching client key per item wins); `UI.GetWeaponDamage(itemId)` reads a weapon's damage range from its tooltip (`Stats.ParseDamageRange`); `StatList:Row` takes an icon. Values are gear bonuses only: ratings are shown as ratings (no percentages, no base stats).
- `UI.CreateDropdown` (flat dropdown) and `UI.ContextBar` (faction crest plus bracket, race and class dropdowns on the shared `Context`); `UI.CreateCharacterFrame` shows the bar under the title and returns it as `contextBar`.
- Shared UI library `BracketCore.UI` (`UI/Lib/`) for the bracket modules: `CreateWindow`, `CreateCharacterFrame` (slot columns around a player model, icon tabs, scrolling stat list), `CreateSlotButton` / `CreateSlotColumn` (quality-coloured border, dimmed when not equipped), `CreateModelView`, `CreateTabs`, `CreateStatList`, plus pure helpers `Slots`, `Stats.Sum` and `Theme.QualityColor`. Documented in `docs/API.md`.
- Planner controls are a reusable component (`Window.Create`) and the planner can have several hosts (`Window.RegisterHost`, `Window.Open`), so a main window can later share them with the Options page.
- `BracketCoreDB` (SavedVariables, `Config.PERSIST_ENABLED`): the planning context and the minimap button position are remembered between sessions.
- Planner page in Options → AddOns (bracket, class, faction, race) and a minimap button that opens it; `/bracket window`. Flags `UI_ENABLED` and `MINIMAP_BUTTON_ENABLED`. `Context.Cycle` and `Traits.lua`.
- Planning context (`Context.lua`): plan for any segment, class, faction or race regardless of the logged-in character; progress is flagged as a preview. `CONTEXT_CHANGED` event, `/bracket summary [level|id]`.
- Planner back-end: filtered gear, todo and shopping lists, progress and summary derived from game state (`Planner.lua`).
- Content model with validation of segment lists (`Model.lua`).
- `GameAPI` adapter, the only code that calls the WoW client, with a replaceable provider for tests.
- Callback events `SEGMENT_REGISTERED`, `SEGMENT_CHANGED` and `STATE_CHANGED` (`Events.lua`).
- `BracketCore:RegisterModule` and `BracketCore:Print` shared by all modules.
- `/bracket summary`, feature flags `PLANNER_ENABLED` and `EVENTS_ENABLED`, and `docs/API.md`.
- Integration test that loads the real core with every `bracket-NN` module.

### Changed
- `Config.ENABLED = false` now also blocks segment registration.
- Module `Core.lua` is reduced to one `RegisterModule` call; modules need this core version.

## [0.2.0-alpha] - 2026-12-23

### Added

- build all brackets and the character view into bracket-core (#4)
- remove progress summary from the Options page
- use PvP Brackets logo as addon icon

### Changed

- sync agent skills and rules
- rewrite README in plain language and align with code
- add PR skill
- synced skills and rules
- add HANDOFF.md for the PvP Brackets suite
- Update LICENSE

## [0.1.1-alpha] - 2026-12-05

### Added

- shared UI library, context bar and planned stats (#3)

### Changed

- read the expected core version from Config
- Update Config.lua
- update CHANGELOG for v0.1.0

## [0.1.0] - 2026-12-05

### Added

- planner context, shared planner UI and persistence (#2)
- planner back-end, game API adapter, events and shared module registration (#1)

### Changed

- license under all rights reserved
- rename display name to PvP Brackets
- scaffold bracket-core with segment registry, talents stub and templates
