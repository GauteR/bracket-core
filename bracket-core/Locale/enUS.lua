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

--- Format a localized string; returns the key itself when missing.
function BracketCore:T(key, ...)
  local text = L[key] or key
  if select("#", ...) > 0 then
    return string.format(text, ...)
  end
  return text
end
