-- Segment registry: bracket-NN modules register their level range here. Pure Lua, no client API.
BracketCore = BracketCore or {}

local Core = BracketCore
local segments = {}

local function isInteger(value)
  return type(value) == "number" and value == math.floor(value)
end

local function sortSegments()
  table.sort(segments, function(a, b)
    return a.minLevel < b.minLevel
  end)
end

--- Register a level segment.
--- def: { id = string, addon = string, title = string, minLevel = int, maxLevel = int, ... }
--- Returns true, or false plus an error message.
function Core:RegisterSegment(def)
  if type(def) ~= "table" or type(def.id) ~= "string" or def.id == "" then
    return false, self:T("ERR_INVALID_SEGMENT")
  end
  if not isInteger(def.minLevel) or not isInteger(def.maxLevel) or def.minLevel > def.maxLevel then
    return false, self:T("ERR_INVALID_LEVELS")
  end
  local config = self.Config or {}
  if def.minLevel < (config.MIN_LEVEL or 1) or def.maxLevel > (config.MAX_LEVEL or 60) then
    return false, self:T("ERR_OUT_OF_RANGE")
  end
  if config.ENABLED == false then
    return false, self:T("ERR_DISABLED")
  end
  if self.Model then
    local ok, err = self.Model.Validate(def)
    if not ok then
      return false, err
    end
  end
  for _, existing in ipairs(segments) do
    if existing.id == def.id then
      return false, self:T("ERR_DUPLICATE_ID", def.id)
    end
    if def.minLevel <= existing.maxLevel and def.maxLevel >= existing.minLevel then
      return false, self:T("ERR_OVERLAP", existing.id)
    end
  end
  segments[#segments + 1] = def
  sortSegments()
  if self.Fire then
    self:Fire("SEGMENT_REGISTERED", def)
  end
  return true
end

--- Registered segments ordered by minLevel (a copy of the list; entries are shared).
function Core:GetSegments()
  local copy = {}
  for i, segment in ipairs(segments) do
    copy[i] = segment
  end
  return copy
end

--- The segment covering a level, or nil.
function Core:GetSegmentForLevel(level)
  for _, segment in ipairs(segments) do
    if level >= segment.minLevel and level <= segment.maxLevel then
      return segment
    end
  end
  return nil
end

--- Remove all registered segments (used by tests).
function Core:ResetSegments()
  segments = {}
end
