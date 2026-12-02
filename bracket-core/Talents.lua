-- Legacy talent point system: placeholder module. Reading and adding talents is not implemented yet.
-- See docs/TALENTS.md for the planned scope and open questions.
BracketCore = BracketCore or {}

local Talents = {}
BracketCore.Talents = Talents

--- True when the TALENTS_ENABLED feature flag is on.
function Talents:IsEnabled()
  return BracketCore.Config ~= nil and BracketCore.Config.TALENTS_ENABLED == true
end

--- Read the character's legacy talent points. Returns nil plus a reason until implemented.
function Talents:Read()
  return nil, BracketCore:T("ERR_NOT_IMPLEMENTED")
end

--- Add talents to a plan. Returns false plus a reason until implemented.
function Talents:Add()
  return false, BracketCore:T("ERR_NOT_IMPLEMENTED")
end
