-- Pure Lua tests for the legacy talents placeholder module.
-- Run: lua tests/test_talents_stub.lua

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

dofile(base .. "Config.lua")
dofile(base .. "Locale/enUS.lua")
dofile(base .. "Talents.lua")

local Talents = BracketCore.Talents

assert_eq(BracketCore.Config.TALENTS_ENABLED, false, "talents flag is off by default")
assert_eq(Talents:IsEnabled(), false, "IsEnabled follows the flag (off)")
BracketCore.Config.TALENTS_ENABLED = true
assert_eq(Talents:IsEnabled(), true, "IsEnabled follows the flag (on)")

local talents, readErr = Talents:Read()
assert_eq(talents, nil, "Read returns nil until implemented")
assert_eq(readErr, "not implemented", "Read explains why")
local added, addErr = Talents:Add()
assert_eq(added, false, "Add returns false until implemented")
assert_eq(addErr, "not implemented", "Add explains why")

if failures > 0 then
  print(string.format("%d test(s) failed", failures))
  os.exit(1)
end
print("All tests passed")
