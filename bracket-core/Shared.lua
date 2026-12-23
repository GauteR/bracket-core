-- Shared helpers for core: chat output and module registration.
BracketCore = BracketCore or {}

local Core = BracketCore

--- Print a line to the default chat frame with the PvP Brackets prefix.
function Core:Print(message)
  if DEFAULT_CHAT_FRAME then
    DEFAULT_CHAT_FRAME:AddMessage(self:T("CHAT_PREFIX") .. tostring(message))
  end
end

--- Register an external module (the built-in brackets use RegisterSegment directly). addon must have Config.ENABLED and Segment.
--- Returns true, or false plus an error message (also printed unless the module is disabled).
function Core:RegisterModule(addon)
  if type(addon) ~= "table" or type(addon.Segment) ~= "table" then
    return false, self:T("ERR_INVALID_MODULE")
  end
  if addon.Config and addon.Config.ENABLED == false then
    return false, self:T("ERR_MODULE_DISABLED")
  end
  local segment = addon.Segment
  local ok, err = self:RegisterSegment(segment)
  if not ok then
    self:Print(self:T("REGISTER_FAILED", tostring(segment.minLevel), tostring(segment.maxLevel), tostring(err)))
    return false, err
  end
  return true
end
