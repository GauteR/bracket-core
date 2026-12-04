-- Feature flags and shared settings for PvP Brackets Core (WoW Forever).
BracketCore = BracketCore or {}

BracketCore.Config = {
  -- Set to false to disable the slash command, segment registration and planner.
  ENABLED = true,
  -- Planner back-end: filtered gear/todo/shopping lists and progress derived from game state.
  PLANNER_ENABLED = true,
  -- Client event frame (level up, equipment, bags, quests) that fires core callbacks.
  EVENTS_ENABLED = true,
  -- Legacy talent point system: read / add talents (stub, not implemented yet).
  TALENTS_ENABLED = false,
  ADDON_NAME = "bracket-core",
  -- Shown in status output when TOC ## Version: @project-version@ is not packaged yet.
  VERSION = "0.1.0",
  SLASH_COMMAND = "/bracket",
  -- Level range that segment modules may cover (inclusive).
  MIN_LEVEL = 10,
  MAX_LEVEL = 59,
}
