-- Feature flags and shared settings for PvP Brackets Core (WoW Forever).
BracketCore = BracketCore or {}

BracketCore.Config = {
  -- Set to false to disable the slash command, segment registration and planner.
  ENABLED = true,
  -- Planner back-end: filtered gear/todo/shopping lists and progress derived from game state.
  PLANNER_ENABLED = true,
  -- Client event frame (level up, equipment, bags, quests) that fires core callbacks.
  EVENTS_ENABLED = true,
  -- Planning window and minimap button (chat commands keep working when false).
  UI_ENABLED = true,
  MINIMAP_BUTTON_ENABLED = true,
  -- Character-screen view (equipment slots, planned stats, planner tab) used as the planner window.
  CHARACTER_VIEW_ENABLED = true,
  -- Gear suggestions for a bracket also include gear from lower brackets (nearest first).
  GEAR_FROM_LOWER_BRACKETS = true,
  -- The planning context always uses the logged-in character's faction (no choice); races are limited to it.
  LOCK_FACTION = true,
  -- Remember the planning context and the minimap button position (SavedVariables BracketCoreDB).
  PERSIST_ENABLED = true,
  -- Legacy talent point system: read / add talents (stub, not implemented yet).
  TALENTS_ENABLED = false,
  ADDON_NAME = "bracket-core",
  -- Shown in status output when TOC ## Version: @project-version@ is not packaged yet.
  VERSION = "0.2.0-alpha",
  SLASH_COMMAND = "/bracket",
  -- Level range that segments may cover (inclusive).
  MIN_LEVEL = 10,
  MAX_LEVEL = 59,
}
