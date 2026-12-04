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
L.STATUS_NOT_COVERED = "Your level %d is not covered by a loaded module."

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
L.ERR_NO_SEGMENT = "no segment for this level"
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
L.SUMMARY_NONE = "No plan for your level."
L.SLASH_HELP = "Usage: /bracket [status|summary]"

--- Format a localized string; returns the key itself when missing.
function BracketCore:T(key, ...)
  local text = L[key] or key
  if select("#", ...) > 0 then
    return string.format(text, ...)
  end
  return text
end
