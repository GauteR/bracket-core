-- Planning context: which segment and character traits the planner works for.
-- Saved in BracketCoreDB (see Storage.lua). An empty context follows the logged-in character, so a level 60
-- can plan for another class and a level 3 can plan for levels 35-39.
BracketCore = BracketCore or {}

local Core = BracketCore
local Context = {}
Core.Context = Context

local state = {}

local function copy(values)
  local out = {}
  for _, key in ipairs({ "segmentId", "class", "faction", "race" }) do
    out[key] = values[key]
  end
  return out
end

local function findSegment(id)
  for _, segment in ipairs(Core:GetSegments()) do
    if segment.id == id then
      return segment
    end
  end
  return nil
end

--- Default values: the bracket is a concrete choice (the one for the player's level when the
--- context is first used, else the lowest registered bracket). class, faction and race default to
--- nil = "Auto": the planner then uses the logged-in character's own value.
function Context.Defaults()
  local segment = Core.Planner.GetActiveSegment() or Core:GetSegments()[1]
  return { segmentId = segment and segment.id or nil }
end

-- A context always has a bracket. It is filled in once (and saved), then stays until changed;
-- it does not follow the character when it levels.
local function ensureBracket()
  if state.segmentId == nil or not findSegment(state.segmentId) then
    state.segmentId = Context.Defaults().segmentId
    if state.segmentId ~= nil then
      Core.Storage.Set("context", copy(state))
    end
  end
end

--- Current context (a copy). segmentId is always set once a bracket is registered.
function Context.Get()
  ensureBracket()
  return copy(state)
end

--- Replace the context. Fields: segmentId (registered id), class, faction, race (client tokens).
--- Returns true, or false plus an error; state is unchanged on error.
function Context.Set(values)
  values = values or {}
  if values.segmentId ~= nil and not findSegment(values.segmentId) then
    return false, Core:T("ERR_UNKNOWN_SEGMENT", tostring(values.segmentId))
  end
  for _, key in ipairs({ "class", "faction", "race" }) do
    if values[key] ~= nil and (type(values[key]) ~= "string" or values[key] == "") then
      return false, Core:T("ERR_CONTEXT_TRAIT", key)
    end
  end
  state = copy(values)
  ensureBracket()
  Core.Storage.Set("context", copy(state))
  Core:Fire("CONTEXT_CHANGED", copy(state))
  return true
end

--- Back to the default values (see Defaults).
function Context.Reset()
  state = {}
  ensureBracket()
  Core.Storage.Set("context", copy(state))
  Core:Fire("CONTEXT_CHANGED", copy(state))
end

--- Restore the saved context (call once at login, after all modules registered). A saved choice that
--- no longer fits (module removed, level range changed) is ignored. Returns true when restored.
function Context.Restore()
  local saved = Core.Storage.Get("context")
  if type(saved) ~= "table" or next(saved) == nil then
    ensureBracket()
    return false
  end
  local ok = Context.Set(saved)
  if not ok then
    ensureBracket()
  end
  return ok
end

--- The segment being planned (see Defaults for the first value), or nil when no module is loaded.
function Context.GetSegment()
  ensureBracket()
  return state.segmentId ~= nil and findSegment(state.segmentId) or nil
end

--- Traits used for filtering: context values; Auto (nil) uses the logged-in character's own value.
function Context.GetTraits()
  local api = Core.GameAPI
  return state.class or api:GetClass(), state.faction or api:GetFaction(), state.race or api:GetRace()
end

--- True when the plan is for something other than the logged-in character's own situation,
--- so progress read from game state is only a preview. segmentId (optional) is an explicit segment
--- passed to the planner, which takes precedence over the context's choice.
function Context.IsPreview(segmentId)
  local api = Core.GameAPI
  ensureBracket()
  local chosen = segmentId or state.segmentId
  if chosen ~= nil then
    local active = Core.Planner.GetActiveSegment()
    if not active or active.id ~= chosen then
      return true
    end
  end
  return (state.class ~= nil and state.class ~= api:GetClass())
    or (state.faction ~= nil and state.faction ~= api:GetFaction())
    or (state.race ~= nil and state.race ~= api:GetRace())
end

-- Values a field can cycle through. class, faction and race can also be nil ("Auto"); a bracket cannot.
local function optionsFor(field, values)
  local list = {}
  if field == "segmentId" then
    for _, segment in ipairs(Core:GetSegments()) do
      list[#list + 1] = segment.id
    end
  elseif field == "class" then
    for _, token in ipairs(Core.Traits.CLASSES) do
      list[#list + 1] = token
    end
  elseif field == "faction" then
    for _, token in ipairs(Core.Traits.FACTIONS) do
      list[#list + 1] = token
    end
  elseif field == "race" then
    for _, race in ipairs(Core.Traits.RACES) do
      if values.faction == nil or race.faction == values.faction then
        list[#list + 1] = race.token
      end
    end
  end
  return list
end

--- Move one field to the next (step = 1) or previous (step = -1) value. class, faction and race wrap
--- through Auto (nil); the bracket wraps between brackets only. A new faction drops a race of the
--- other faction. Returns the result of Set.
function Context.Cycle(field, step)
  local values = copy(state)
  local list = optionsFor(field, values)
  if #list == 0 then
    return false, Core:T("ERR_CONTEXT_FIELD", tostring(field))
  end
  local index = 0
  for i, value in ipairs(list) do
    if value == values[field] then
      index = i
    end
  end
  if field == "segmentId" then
    index = (index - 1 + (step or 1)) % #list + 1
    values[field] = list[index]
  else
    index = (index + (step or 1)) % (#list + 1)
    values[field] = index > 0 and list[index] or nil
  end

  if field == "faction" and values.race ~= nil and values.faction ~= nil
      and Core.Traits.FactionOfRace(values.race) ~= values.faction then
    values.race = nil
  end
  return Context.Set(values)
end

if CreateFrame then
  local eventFrame = CreateFrame("Frame")
  eventFrame:RegisterEvent("PLAYER_LOGIN")
  eventFrame:SetScript("OnEvent", function()
    Context.Restore()
  end)
end
