-- Registers this level segment with bracket-core.
{{GLOBAL}} = {{GLOBAL}} or {}

local function Print(message)
  if DEFAULT_CHAT_FRAME then
    local prefix = ({{GLOBAL}}.L and {{GLOBAL}}.L.CHAT_PREFIX) or "PvP Brackets: "
    DEFAULT_CHAT_FRAME:AddMessage(prefix .. message)
  end
end

--- Register the segment with the core; returns true on success.
function {{GLOBAL}}:Register()
  local segment = self.Segment
  if not self.Config.ENABLED then
    return false
  end
  if not BracketCore or type(BracketCore.RegisterSegment) ~= "function" then
    Print(self:T("CORE_MISSING", segment.minLevel, segment.maxLevel))
    return false
  end
  local ok, err = BracketCore:RegisterSegment(segment)
  if not ok then
    Print(self:T("REGISTER_FAILED", segment.minLevel, segment.maxLevel, tostring(err)))
    return false
  end
  return true
end

{{GLOBAL}}:Register()
