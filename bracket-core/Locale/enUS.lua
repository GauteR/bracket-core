-- English (enUS) UI strings.
BracketCore = BracketCore or {}
local L = {}
BracketCore.L = L

L.ADDON_NAME = "PvP Brackets"
L.CHAT_PREFIX = "|cff33ff99PvP Brackets|r: "

L.STATUS_HEADER = "Core %s"
L.STATUS_NO_SEGMENTS = "No bracket modules loaded. Install a bracket-NN module (for example bracket-14)."
L.STATUS_SEGMENT = "Levels %d-%d: %s"
L.STATUS_CURRENT = "Your level %d is covered by %d-%d."
L.STATUS_NOT_COVERED = "Your level %d is not covered by a loaded module. You can still plan another segment: /bracket summary <level>."

L.ERR_INVALID_SEGMENT = "invalid segment definition"
L.ERR_INVALID_LEVELS = "invalid level range"
L.ERR_OUT_OF_RANGE = "level range outside supported levels"
L.ERR_DUPLICATE_ID = "duplicate segment id %s"
L.ERR_OVERLAP = "overlaps segment %s"
L.ERR_NOT_IMPLEMENTED = "not implemented"
L.ERR_DISABLED = "PvP Brackets core is disabled"
L.ERR_INVALID_MODULE = "invalid module (needs Segment)"
L.ERR_MODULE_DISABLED = "module is disabled"
L.REGISTER_FAILED = "Could not register levels %s-%s: %s"
L.ERR_PLANNER_DISABLED = "planner is disabled"
L.ERR_UNKNOWN_SEGMENT = "unknown segment '%s'"
L.ERR_CONTEXT_TRAIT = "%s must be a non-empty client token"
L.SUMMARY_PREVIEW = " (preview: progress is read from your current character)"
L.ERR_CONTEXT_FIELD = "nothing to choose for %s"
L.ERR_NO_SEGMENT = "no matching bracket"
L.ERR_LIST_TYPE = "%s must be a table"
L.ERR_ITEM_ID = "%s needs a non-empty string id"
L.ERR_ITEM_DUPLICATE = "%s duplicate id %s"
L.ERR_ITEM_KIND = "%s kind must be item, quest or custom"
L.ERR_ITEM_REF = "%s needs a positive integer ref"
L.ERR_ITEM_SLOT = "%s slot must be a positive integer"
L.ERR_ITEM_QTY = "%s qty must be an integer >= 1"
L.ERR_ITEM_FILTER = "%s %s must be a list of strings"

L.SUMMARY_HEADER = "Levels %d-%d progress: %d/%d (%d%%)"
L.SUMMARY_LIST = "%s: %d/%d"
L.SUMMARY_NONE = "No plan available."
L.SLASH_HELP = "Usage: /bracket [status|summary [level|id]|window]"
L.WINDOW_TITLE = "PvP Brackets"
L.WINDOW_BRACKET = "Bracket"
L.WINDOW_CLASS = "Class"
L.WINDOW_FACTION = "Faction"
L.WINDOW_RACE = "Race"
L.WINDOW_AUTO = "Auto (my character)"
L.WINDOW_BRACKET_FMT = "Levels %d-%d"
L.WINDOW_RESET = "Reset to defaults"
L.MINIMAP_TOOLTIP = "Click to open the planner. Drag to move."
L.UI_DISABLED = "The planner is not available (Config.UI_ENABLED is off or the Settings panel is missing)."
L.UI_OPEN_MANUALLY = "The Settings panel is open. Choose AddOns > PvP Brackets Core."
L.OPTIONS_OPEN_FAILED = "Could not open the PvP Brackets settings page."
L.OPTIONS_SECTION_PLAN = "Plan for"
L.OPTIONS_SECTION_SUMMARY = "Summary"
L.OPTIONS_ROW_PROGRESS = "Progress"
L.OPTIONS_ROW_GEAR = "Gear"
L.OPTIONS_ROW_TODO = "To-do"
L.OPTIONS_ROW_SHOPPING = "Shopping"
L.OPTIONS_PROGRESS_FMT = "%d/%d (%d%%)"
L.OPTIONS_LIST_FMT = "%d/%d"
L.OPTIONS_NO_PLAN = "No bracket module is loaded, so there is nothing to plan."
L.OPTIONS_PREVIEW_NOTE = "Preview: progress is read from the character you are logged in with, not from the one you are planning for."
L.OPTIONS_TIP_BRACKET_TITLE = "Bracket"
L.OPTIONS_TIP_BRACKET_BODY = "The level range to plan, also one above your own level. Gear suggestions include lower brackets. Starts at the bracket for your level and stays where you set it."
L.OPTIONS_TIP_CLASS_TITLE = "Class"
L.OPTIONS_TIP_CLASS_BODY = "Plan for another class. Auto uses the class of the character you are logged in with."
L.OPTIONS_TIP_FACTION_TITLE = "Faction"
L.OPTIONS_TIP_FACTION_BODY = "Plan for the other faction. Choosing a faction clears a race of the other faction."
L.OPTIONS_TIP_RACE_TITLE = "Race"
L.OPTIONS_TIP_RACE_BODY = "Plan for another race. Limited to the chosen faction."
L.OPTIONS_VERSION_FMT = "Version: %s"
L.OPTIONS_HELP = "Plan a bracket for any character. Choose a bracket, class, faction and race. For class, faction and race, Auto uses the character you are logged in with."

--- Format a localized string; returns the key itself when missing.
function BracketCore:T(key, ...)
  local text = L[key] or key
  if select("#", ...) > 0 then
    return string.format(text, ...)
  end
  return text
end
