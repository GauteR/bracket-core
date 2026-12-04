-- Pure Lua tests for content validation, callbacks and RegisterModule.
-- Run: lua tests/test_model_events_shared.lua
local root = arg[0]:match("^(.*)[/\\]") or "."
local t = dofile(root .. "/_load.lua").new(arg[0])
local assert_eq = t.assert_eq
local Core = t.load_core()

-- Model validation.
local function register(extra)
  local def = { id = "x", minLevel = 10, maxLevel = 14 }
  for k, v in pairs(extra) do def[k] = v end
  Core:ResetSegments()
  return Core:RegisterSegment(def)
end
assert_eq((register({})), true, "segment without content lists is valid")
assert_eq(select(2, register({ gear = "no" })), "gear must be a table", "list must be a table")
assert_eq(select(2, register({ todo = { { kind = "quest", ref = 1 } } })), "todo[1] needs a non-empty string id", "item needs id")
assert_eq(select(2, register({ todo = { { id = "a", kind = "quest", ref = 1 }, { id = "a", kind = "custom" } } })),
  "todo[2] duplicate id a", "duplicate item id")
assert_eq(select(2, register({ gear = { { id = "a", kind = "bogus" } } })), "gear[1] kind must be item, quest or custom", "bad kind")
assert_eq(select(2, register({ gear = { { id = "a", kind = "item" } } })), "gear[1] needs a positive integer ref", "ref required")
assert_eq(select(2, register({ shopping = { { id = "a", kind = "item", ref = 5, qty = 0 } } })),
  "shopping[1] qty must be an integer >= 1", "qty >= 1")
assert_eq(select(2, register({ gear = { { id = "a", kind = "item", ref = 5, classes = { 1 } } } })),
  "gear[1] classes must be a list of strings", "filter must be strings")

-- Callbacks.
Core:ResetSegments()
local registered, changed, state = {}, {}, 0
Core:RegisterCallback("SEGMENT_REGISTERED", function(s) registered[#registered + 1] = s.id end)
Core:RegisterCallback("SEGMENT_REGISTERED", function() error("bad subscriber") end)
local fn = Core:RegisterCallback("STATE_CHANGED", function() state = state + 1 end)
Core:RegisterCallback("SEGMENT_CHANGED", function(s, level) changed[#changed + 1] = (s and s.id or "none") .. "@" .. level end)
Core:RegisterSegment({ id = "14", minLevel = 10, maxLevel = 14 })
Core:RegisterSegment({ id = "19", minLevel = 15, maxLevel = 19 })
assert_eq(#registered, 2, "SEGMENT_REGISTERED fires and survives a failing subscriber")

Core:HandleClientEvent("PLAYER_LEVEL_UP", 14)
Core:HandleClientEvent("PLAYER_LEVEL_UP", 14)
Core:HandleClientEvent("PLAYER_LEVEL_UP", 15)
assert_eq(table.concat(changed, ","), "14@14,19@15", "SEGMENT_CHANGED fires only when the segment changes")
assert_eq(state, 3, "STATE_CHANGED fires for every client event")
assert_eq(Core:UnregisterCallback("STATE_CHANGED", fn), true, "unregister callback")
Core:HandleClientEvent("BAG_UPDATE_DELAYED")
assert_eq(state, 3, "unregistered callback is not called")
assert_eq(Core.EventFrame, nil, "no event frame without CreateFrame")

-- RegisterModule.
Core:ResetSegments()
local module = { Config = { ENABLED = true }, Segment = { id = "14", minLevel = 10, maxLevel = 14 } }
assert_eq((Core:RegisterModule(module)), true, "module registers")
assert_eq(#Core:GetSegments(), 1, "module segment is in the registry")
local ok, err = Core:RegisterModule(module)
assert_eq(ok, false, "second registration fails")
assert_eq(err, "duplicate segment id 14", "duplicate error is returned")
Core:ResetSegments()
assert_eq((Core:RegisterModule({ Config = { ENABLED = false }, Segment = module.Segment })), false, "disabled module does not register")
assert_eq(#Core:GetSegments(), 0, "disabled module leaves registry empty")
assert_eq(select(2, Core:RegisterModule({})), "invalid module (needs Segment)", "module without Segment rejected")

-- Core disabled blocks registration.
Core.Config.ENABLED = false
assert_eq(select(2, Core:RegisterSegment({ id = "z", minLevel = 10, maxLevel = 14 })), "PvP Brackets core is disabled",
  "ENABLED=false gates RegisterSegment")

t.finish()
