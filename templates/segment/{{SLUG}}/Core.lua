-- Registers this level segment with bracket-core.
{{GLOBAL}} = {{GLOBAL}} or {}

--- Register the segment with the core; returns true on success.
--- The core checks Config.ENABLED, validates the data and reports errors in chat.
function {{GLOBAL}}:Register()
  if not BracketCore or type(BracketCore.RegisterModule) ~= "function" then
    return false
  end
  return (BracketCore:RegisterModule(self))
end

{{GLOBAL}}:Register()
