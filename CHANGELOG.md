# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- The planner no longer follows the logged-in character: the bracket always has a concrete default (the bracket for the player's level when first used, else the lowest) and stays until changed; class, faction and race default to Auto. `Context.Defaults`; `Reset` returns to the defaults. Without a bracket argument, `/bracket summary` uses the planning bracket.

### Added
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

## [0.1.0] - 2026-12-05

### Added

- planner context, shared planner UI and persistence (#2)
- planner back-end, game API adapter, events and shared module registration (#1)

### Changed

- license under all rights reserved
- rename display name to PvP Brackets
- scaffold bracket-core with segment registry, talents stub and templates
