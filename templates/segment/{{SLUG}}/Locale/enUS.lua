-- English (enUS) UI strings. Shared strings (chat prefix, registration errors) live in bracket-core.
{{GLOBAL}} = {{GLOBAL}} or {}
local L = {}
{{GLOBAL}}.L = L

L.ADDON_NAME = "{{TITLE}}"
L.SEGMENT_TITLE = "{{TITLE}}"

--- Format a localized string; returns the key itself when missing.
function {{GLOBAL}}:T(key, ...)
  local text = L[key] or key
  if select("#", ...) > 0 then
    return string.format(text, ...)
  end
  return text
end
