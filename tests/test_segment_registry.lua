-- Pure Lua tests for the PvP Brackets segment registry and status output.
-- Run: lua tests/test_segment_registry.lua

local root = arg[0]:match("^(.*)[/\\]") or "."
local base = root .. "/../bracket-core/"
local failures = 0

local function assert_eq(actual, expected, message)
  if actual ~= expected then
    failures = failures + 1
    print(string.format("FAIL: %s\n  expected: %s\n  actual:   %s", message, tostring(expected), tostring(actual)))
  else
    print("PASS: " .. message)
  end
end

SlashCmdList = {}
for _, file in ipairs({
  "Config.lua", "Locale/enUS.lua", "Shared.lua", "Events.lua", "GameAPI.lua",
  "Model.lua", "Segment.lua", "Planner.lua", "Talents.lua", "Core.lua",
}) do
  dofile(base .. file)
end

local Core = BracketCore

assert_eq(#Core:GetSegments(), 0, "registry starts empty")
assert_eq(SLASH_BRACKET_CORE1, "/bracket", "slash command registered")
assert_eq(type(SlashCmdList["BRACKET_CORE"]), "function", "slash handler registered")

-- Valid registrations, out of order: list stays sorted by minLevel.
assert_eq((Core:RegisterSegment({ id = "19", addon = "bracket-19", minLevel = 15, maxLevel = 19 })), true, "register 15-19")
assert_eq((Core:RegisterSegment({ id = "14", addon = "bracket-14", minLevel = 10, maxLevel = 14 })), true, "register 10-14")
local list = Core:GetSegments()
assert_eq(#list, 2, "two segments registered")
assert_eq(list[1].id, "14", "sorted: 10-14 first")
assert_eq(list[2].id, "19", "sorted: 15-19 second")

-- Rejections.
local ok, err = Core:RegisterSegment({ id = "14", minLevel = 20, maxLevel = 24 })
assert_eq(ok, false, "duplicate id rejected")
assert_eq(err, "duplicate segment id 14", "duplicate id message")
ok, err = Core:RegisterSegment({ id = "x", minLevel = 12, maxLevel = 16 })
assert_eq(ok, false, "overlap rejected")
assert_eq(err, "overlaps segment 14", "overlap message names first overlapping segment")
assert_eq((Core:RegisterSegment({ id = "low", minLevel = 5, maxLevel = 9 })), false, "below MIN_LEVEL rejected")
assert_eq((Core:RegisterSegment({ id = "high", minLevel = 60, maxLevel = 64 })), false, "above MAX_LEVEL rejected")
assert_eq((Core:RegisterSegment({ id = "bad", minLevel = 24, maxLevel = 20 })), false, "min > max rejected")
assert_eq((Core:RegisterSegment({ id = "frac", minLevel = 20.5, maxLevel = 24 })), false, "non-integer level rejected")
assert_eq((Core:RegisterSegment({ minLevel = 20, maxLevel = 24 })), false, "missing id rejected")
assert_eq((Core:RegisterSegment("nope")), false, "non-table rejected")
assert_eq(#Core:GetSegments(), 2, "rejections do not change the registry")

-- Lookup by level, including boundaries.
assert_eq(Core:GetSegmentForLevel(10).id, "14", "level 10 -> 10-14")
assert_eq(Core:GetSegmentForLevel(14).id, "14", "level 14 -> 10-14")
assert_eq(Core:GetSegmentForLevel(15).id, "19", "level 15 -> 15-19")
assert_eq(Core:GetSegmentForLevel(20), nil, "level 20 not covered")

-- Status lines.
local lines = Core:GetStatusLines(17)
assert_eq(lines[1], "Core " .. BracketCore.Config.VERSION, "status header has version")
assert_eq(lines[2], "Levels 10-14: bracket-14", "status lists first segment")
assert_eq(lines[4], "Your level 17 is covered by 15-19.", "status names current segment")
assert_eq(Core:GetStatusLines(30)[4], "Your level 30 is not covered by a registered bracket. You can still plan another segment: /bracket summary <level>.", "status for uncovered level")

Core:ResetSegments()
assert_eq(#Core:GetSegments(), 0, "ResetSegments empties registry")
assert_eq(Core:GetStatusLines(12)[2], Core.L.STATUS_NO_SEGMENTS, "status with no segments")

if failures > 0 then
  print(string.format("%d test(s) failed", failures))
  os.exit(1)
end
print("All tests passed")
