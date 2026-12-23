-- Built-in brackets: one segment per five levels, 10-14 up to 55-59. Content tables are filled in later.
BracketCore = BracketCore or {}

local Core = BracketCore

--- Build the segment definition for a level range. id is the max level, as a string.
function Core.BuildSegment(minLevel, maxLevel)
  return {
    id = tostring(maxLevel),
    addon = "bracket-core",
    title = Core:T("SEGMENT_TITLE", minLevel, maxLevel),
    minLevel = minLevel,
    maxLevel = maxLevel,
    -- Planned content (empty until filled in).
    gear = {},
    todo = {},
    shopping = {},
  }
end

--- Register every bracket from Config.MIN_LEVEL in steps of five. Returns the number registered.
function Core:RegisterBuiltInSegments()
  local registered = 0
  for minLevel = self.Config.MIN_LEVEL, self.Config.MAX_LEVEL, 5 do
    local ok, err = self:RegisterSegment(self.BuildSegment(minLevel, minLevel + 4))
    if ok then
      registered = registered + 1
    else
      self:Print(self:T("REGISTER_FAILED", tostring(minLevel), tostring(minLevel + 4), tostring(err)))
    end
  end
  return registered
end

if Core.Config.ENABLED then
  Core:RegisterBuiltInSegments()
end
