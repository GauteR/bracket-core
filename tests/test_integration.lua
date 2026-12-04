-- Integration test: real core + the real Data/Segment.lua of every bracket-NN module.
-- Skipped when the sibling module repos are not found. Set BRACKET_ADDONS_DIR to override the search.
-- Run: lua tests/test_integration.lua
local root = arg[0]:match("^(.*)[/\\]") or "."
local t = dofile(root .. "/_load.lua").new(arg[0])
local assert_eq = t.assert_eq

local function exists(path)
  local f = io.open(path, "r")
  if f then f:close() return true end
  return false
end

-- Candidate parents of the bracket-NN repos: env override, then addons/ for a main checkout
-- and for a .worktree checkout of core.
local parents = {}
if os.getenv("BRACKET_ADDONS_DIR") then
  parents[#parents + 1] = os.getenv("BRACKET_ADDONS_DIR")
end
parents[#parents + 1] = root .. "/../.."
parents[#parents + 1] = root .. "/../../../.."

--- Module addon folder: prefer the planner-backend worktree of a module, then its main checkout.
local function findModule(max)
  local slug = "bracket-" .. max
  for _, parent in ipairs(parents) do
    for _, dir in ipairs({
      string.format("%s/%s/.worktree/planner-backend/%s", parent, slug, slug),
      string.format("%s/%s/%s", parent, slug, slug),
    }) do
      if exists(dir .. "/Data/Segment.lua") then
        return dir, slug
      end
    end
  end
  return nil
end

local MAXES = { 14, 19, 24, 29, 34, 39, 44, 49, 54, 59 }
if not findModule(14) then
  print("SKIP: bracket-NN module repos not found next to bracket-core")
  os.exit(0)
end

local Core = t.load_core()
local loaded = 0
for _, max in ipairs(MAXES) do
  local dir = findModule(max)
  if dir then
    for _, file in ipairs({ "Config.lua", "Locale/enUS.lua", "Data/Segment.lua", "Core.lua" }) do
      dofile(dir .. "/" .. file)
    end
    loaded = loaded + 1
  end
end

local segments = Core:GetSegments()
assert_eq(#segments, loaded, "every loaded module registered with the real core")
assert_eq(#segments, #MAXES, "all ten modules found and registered")
assert_eq(segments[1].minLevel, Core.Config.MIN_LEVEL, "first segment starts at MIN_LEVEL")
assert_eq(segments[#segments].maxLevel, Core.Config.MAX_LEVEL, "last segment ends at MAX_LEVEL")
for i = 2, #segments do
  assert_eq(segments[i].minLevel, segments[i - 1].maxLevel + 1, "segment " .. segments[i].id .. " is contiguous")
end
assert_eq(Core:GetSegmentForLevel(33).id, "34", "level 33 maps to 30-34")
assert_eq(Core:GetSegmentForLevel(33).title, "PvP Brackets 30-34", "segment title from module Locale")

Core.GameAPI:SetProvider({ GetLevel = function() return 33 end })
local summary = Core.Planner.GetSummary()
assert_eq(summary.segmentId, "34", "planner resolves the active segment")
assert_eq(summary.total, 0, "scaffold segments have no content yet")

t.finish()
