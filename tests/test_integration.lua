-- Integration test: real core with the built-in brackets (Data/Segments.lua) and the planner.
-- Run: lua tests/test_integration.lua
local root = arg[0]:match("^(.*)[/\\]") or "."
local t = dofile(root .. "/_load.lua").new(arg[0])
local assert_eq = t.assert_eq

local Core = t.load_core()
assert_eq(#Core:GetSegments(), 0, "registry is empty before the built-in data loads")
t.load_segments()

local segments = Core:GetSegments()
assert_eq(#segments, 10, "ten built-in brackets")
assert_eq(segments[1].minLevel, Core.Config.MIN_LEVEL, "first segment starts at MIN_LEVEL")
assert_eq(segments[#segments].maxLevel, Core.Config.MAX_LEVEL, "last segment ends at MAX_LEVEL")
for i, segment in ipairs(segments) do
  assert_eq(segment.id, tostring(segment.maxLevel), "segment id is the max level (" .. segment.id .. ")")
  assert_eq(segment.maxLevel - segment.minLevel, 4, "segment " .. segment.id .. " spans five levels")
  assert_eq(segment.addon, "bracket-core", "segment " .. segment.id .. " belongs to core")
  assert_eq(segment.title, string.format("PvP Brackets %d-%d", segment.minLevel, segment.maxLevel), "segment " .. segment.id .. " title")
  if i > 1 then
    assert_eq(segment.minLevel, segments[i - 1].maxLevel + 1, "segment " .. segment.id .. " is contiguous")
  end
end
assert_eq(Core:GetSegmentForLevel(33).id, "34", "level 33 maps to 30-34")
assert_eq(Core:GetSegmentForLevel(9), nil, "level 9 is not covered")

Core.GameAPI:SetProvider({ GetLevel = function() return 33 end })
local summary = Core.Planner.GetSummary()
assert_eq(summary.segmentId, "34", "planner resolves the active segment")
assert_eq(summary.total, 0, "built-in brackets have no content yet")

-- Disabled core registers nothing.
Core = t.load_core()
Core.Config.ENABLED = false
t.load_segments()
assert_eq(#Core:GetSegments(), 0, "disabled core registers no brackets")

t.finish()
