-- Planning context: which segment and character traits the planner works for.
-- Saved in BracketCoreDB (see Storage.lua). Bracket, class and race start as the defaults ("Auto":
-- the player's own bracket, class and race, picked once) and then stay as chosen and saved, so a level 60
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

local function isKnown(list, token)
  for _, value in ipairs(list) do
    if value == token then
      return true
    end
  end
  return false
end

--- Default values ("Auto"): the bracket for the player's level (else the lowest registered one) and
--- the logged-in character's class and race. Class and race are left out when the client reports
--- something unknown (for example a race that is not in Traits).
function Context.Defaults()
  local segment = Core.Planner.GetActiveSegment() or Core:GetSegments()[1]
  local class = Core.GameAPI:GetClass()
  local race = Core.GameAPI:GetRace()
  return {
    segmentId = segment and segment.id or nil,
    class = isKnown(Core.Traits.CLASSES, class) and class or nil,
    race = Core.Traits.FactionOfRace(race) ~= nil and race or nil,
  }
end

-- A context always has a bracket, class and race. Missing values are filled in from the defaults
-- once (and saved), then stay until changed; they do not follow the character (levelling, alts).
local function ensureDefaults()
  local changed = false
  local defaults
  if state.segmentId == nil or not findSegment(state.segmentId) then
    defaults = Context.Defaults()
    state.segmentId = defaults.segmentId
    changed = changed or state.segmentId ~= nil
  end
  if state.class == nil or state.race == nil then
    defaults = defaults or Context.Defaults()
    if state.class == nil and defaults.class ~= nil then
      state.class, changed = defaults.class, true
    end
    if state.race == nil and defaults.race ~= nil then
      state.race, changed = defaults.race, true
    end
  end
  if changed then
    Core.Storage.Set("context", copy(state))
  end
end

--- Current context (a copy). segmentId is always set once a bracket is registered; class and race
--- are set whenever the client reports a known one.
function Context.Get()
  ensureDefaults()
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
  local ownFaction = Core.GameAPI:GetFaction()
  if Core.Config.LOCK_FACTION and values.race ~= nil and ownFaction ~= nil then
    if Core.Traits.FactionOfRace(values.race) ~= nil and not Core.Traits.RaceInFaction(values.race, ownFaction) then
      return false, Core:T("ERR_RACE_FACTION", tostring(values.race))
    end
  end
  state = copy(values)
  if Core.Config.LOCK_FACTION then
    state.faction = nil -- always the logged-in character's faction
  end
  ensureDefaults()
  Core.Storage.Set("context", copy(state))
  Core:Fire("CONTEXT_CHANGED", copy(state))
  return true
end

--- Back to the default values (see Defaults).
function Context.Reset()
  state = {}
  ensureDefaults()
  Core.Storage.Set("context", copy(state))
  Core:Fire("CONTEXT_CHANGED", copy(state))
end

--- Restore the saved context (call once at login, after all modules registered). A saved choice that
--- no longer fits (module removed, level range changed) is ignored. Returns true when restored.
function Context.Restore()
  local saved = Core.Storage.Get("context")
  if type(saved) ~= "table" or next(saved) == nil then
    ensureDefaults()
    return false
  end
  local ok = Context.Set(saved)
  if not ok then
    ensureDefaults()
  end
  return ok
end

--- The segment being planned (see Defaults for the first value), or nil when no module is loaded.
function Context.GetSegment()
  ensureDefaults()
  return state.segmentId ~= nil and findSegment(state.segmentId) or nil
end

--- Traits used for filtering: the context values; a missing value (unknown client token) falls back to the logged-in character's.
function Context.GetTraits()
  local api = Core.GameAPI
  return state.class or api:GetClass(), state.faction or api:GetFaction(), state.race or api:GetRace()
end

--- True when the plan is for something other than the logged-in character's own situation,
--- so progress read from game state is only a preview. segmentId (optional) is an explicit segment
--- passed to the planner, which takes precedence over the context's choice.
function Context.IsPreview(segmentId)
  local api = Core.GameAPI
  ensureDefaults()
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

-- Values a field can cycle through. Only the faction (when not locked) can also be nil, meaning the logged-in character's.
local function optionsFor(field, values)
  local list = {}
  if field == "segmentId" then
    for _, segment in ipairs(Core:GetSegments()) do
      list[#list + 1] = segment.id
    end
  elseif field == "class" then
    -- The classes the chosen race can play; a class that is already chosen stays listed even if our
    -- table does not know the combination, so the current choice is never missing from the list.
    local faction = values.faction or Core.GameAPI:GetFaction()
    for _, token in ipairs(Core.Traits.CLASSES) do
      if token == values.class or Core.Traits.ClassAllowed(values.race, token, faction) then
        list[#list + 1] = token
      end
    end
  elseif field == "faction" then
    for _, token in ipairs(Core.Traits.FACTIONS) do
      list[#list + 1] = token
    end
  elseif field == "race" then
    local faction = values.faction
    if faction == nil and Core.Config.LOCK_FACTION then
      faction = Core.GameAPI:GetFaction()
    end
    local seen = {}
    for _, race in ipairs(Core.Traits.RACES) do
      if (faction == nil or race.faction == faction) and not seen[race.token] then
        seen[race.token] = true
        list[#list + 1] = race.token
      end
    end
  end
  return list
end

--- Values a dropdown can offer for a field, in display order (class and race without Auto).
--- segmentId: registered ids; class: tokens; race: tokens of the faction in use.
function Context.Options(field)
  return optionsFor(field, copy(state))
end

-- A new race that cannot play the chosen class gets its first class instead.
local function fixClass(values)
  local faction = values.faction or Core.GameAPI:GetFaction()
  if values.race ~= nil and values.class ~= nil and not Core.Traits.ClassAllowed(values.race, values.class, faction) then
    values.class = Core.Traits.ClassesFor(values.race, faction)[1]
  end
end

--- Set one field to a concrete value (a dropdown choice). Choosing a race that cannot play the chosen
--- class replaces the class with that race's first class. Returns the result of Set.
function Context.Choose(field, value)
  local values = copy(state)
  values[field] = value
  if field == "race" then
    fixClass(values)
  end
  return Context.Set(values)
end

--- Move one field to the next (step = 1) or previous (step = -1) value. Bracket, class and race wrap between
--- their values; an unlocked faction also wraps through nil. A new faction replaces a race of the other
--- faction with its first race. Returns the result of Set.
function Context.Cycle(field, step)
  if field == "faction" and Core.Config.LOCK_FACTION then
    return false, Core:T("ERR_FACTION_LOCKED")
  end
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
  if field ~= "faction" then
    index = (index - 1 + (step or 1)) % #list + 1
    values[field] = list[index]
  else
    index = (index + (step or 1)) % (#list + 1)
    values[field] = index > 0 and list[index] or nil
  end

  if field == "faction" and values.race ~= nil and values.faction ~= nil
      and not Core.Traits.RaceInFaction(values.race, values.faction) then
    values.race = optionsFor("race", values)[1]
  end
  if field == "race" or field == "faction" then
    fixClass(values)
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
