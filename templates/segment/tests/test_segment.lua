-- Pure Lua tests for the {{TITLE}} module.
-- Run: lua tests/test_segment.lua

local root = arg[0]:match("^(.*)[/\\]") or "."
local base = root .. "/../{{SLUG}}/"
local failures = 0

local function assert_eq(actual, expected, message)
  if actual ~= expected then
    failures = failures + 1
    print(string.format("FAIL: %s\n  expected: %s\n  actual:   %s", message, tostring(expected), tostring(actual)))
  else
    print("PASS: " .. message)
  end
end

dofile(base .. "Config.lua")
dofile(base .. "Locale/enUS.lua")
dofile(base .. "Data/Segment.lua")

local Addon = {{GLOBAL}}
assert_eq(Addon.Config.ENABLED, true, "module enabled by default")
assert_eq(Addon.Config.MIN_LEVEL, {{MIN}}, "Config.MIN_LEVEL")
assert_eq(Addon.Config.MAX_LEVEL, {{MAX}}, "Config.MAX_LEVEL")
assert_eq(Addon.Segment.minLevel, Addon.Config.MIN_LEVEL, "segment min matches Config")
assert_eq(Addon.Segment.maxLevel, Addon.Config.MAX_LEVEL, "segment max matches Config")
assert_eq(Addon.Segment.addon, "{{SLUG}}", "segment addon name")
assert_eq(type(Addon.Segment.gear), "table", "gear table present")
assert_eq(Addon:T("SEGMENT_REGISTERED", 1, 2), "Registered segment 1-2.", "T() formats")

-- Registration against a fake core.
local registered
BracketCore = {
  RegisterSegment = function(_, def)
    registered = def
    return true
  end,
}
dofile(base .. "Core.lua")
assert_eq(registered, Addon.Segment, "Core.lua registers segment with bracket-core")

-- Disabled module does not register.
registered = nil
Addon.Config.ENABLED = false
assert_eq(Addon:Register(), false, "disabled module does not register")
assert_eq(registered, nil, "nothing registered while disabled")

if failures > 0 then
  print(string.format("%d test(s) failed", failures))
  os.exit(1)
end
print("All tests passed")
