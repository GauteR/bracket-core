# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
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
