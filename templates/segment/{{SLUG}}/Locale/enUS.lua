-- English (enUS) UI strings.
{{GLOBAL}} = {{GLOBAL}} or {}
local L = {}
{{GLOBAL}}.L = L

L.ADDON_NAME = "{{TITLE}}"
L.CHAT_PREFIX = "|cff33ff99PvP Brackets|r: "
L.SEGMENT_TITLE = "{{TITLE}}"
L.SEGMENT_REGISTERED = "Registered segment %d-%d."
L.CORE_MISSING = "bracket-core is not loaded; segment %d-%d was not registered."
L.REGISTER_FAILED = "Could not register segment %d-%d: %s"

--- Format a localized string; returns the key itself when missing.
function {{GLOBAL}}:T(key, ...)
  local text = L[key] or key
  if select("#", ...) > 0 then
    return string.format(text, ...)
  end
  return text
end
