-- Content data model for segment gear / todo / shopping lists. Pure Lua validation.
--
-- Item: { id = string (unique per list), kind = "item"|"quest"|"custom",
--         ref = itemID or questID (required for item/quest), slot = inventory slot id (gear),
--         qty = integer >= 1 (shopping, default 1), note = string,
--         classes = {"WARRIOR"}, factions = {"Alliance"}, races = {"Human"} (all optional filters) }
BracketCore = BracketCore or {}

local Core = BracketCore
local Model = {}
Core.Model = Model

Model.LISTS = { "gear", "todo", "shopping" }
Model.KINDS = { item = true, quest = true, custom = true }

local function isInteger(value)
  return type(value) == "number" and value == math.floor(value)
end

local function isStringArray(value)
  if type(value) ~= "table" then
    return false
  end
  for _, entry in ipairs(value) do
    if type(entry) ~= "string" then
      return false
    end
  end
  return true
end

local function validateItem(list, index, item, seen)
  local where = list .. "[" .. index .. "]"
  if type(item) ~= "table" or type(item.id) ~= "string" or item.id == "" then
    return false, Core:T("ERR_ITEM_ID", where)
  end
  if seen[item.id] then
    return false, Core:T("ERR_ITEM_DUPLICATE", where, item.id)
  end
  seen[item.id] = true
  if not Model.KINDS[item.kind] then
    return false, Core:T("ERR_ITEM_KIND", where)
  end
  if item.kind ~= "custom" and (not isInteger(item.ref) or item.ref <= 0) then
    return false, Core:T("ERR_ITEM_REF", where)
  end
  if item.slot ~= nil and (not isInteger(item.slot) or item.slot <= 0) then
    return false, Core:T("ERR_ITEM_SLOT", where)
  end
  if item.qty ~= nil and (not isInteger(item.qty) or item.qty < 1) then
    return false, Core:T("ERR_ITEM_QTY", where)
  end
  for _, filter in ipairs({ "classes", "factions", "races" }) do
    if item[filter] ~= nil and not isStringArray(item[filter]) then
      return false, Core:T("ERR_ITEM_FILTER", where, filter)
    end
  end
  return true
end

--- Validate the content lists of a segment definition. Missing lists are allowed.
--- Returns true, or false plus an error message.
function Model.Validate(def)
  for _, list in ipairs(Model.LISTS) do
    local items = def[list]
    if items ~= nil then
      if type(items) ~= "table" then
        return false, Core:T("ERR_LIST_TYPE", list)
      end
      local seen = {}
      for index, item in ipairs(items) do
        local ok, err = validateItem(list, index, item, seen)
        if not ok then
          return false, err
        end
      end
    end
  end
  return true
end

--- True when the item applies to the given player traits. Unknown traits (nil) never exclude.
function Model.Matches(item, class, faction, race)
  local function allowed(list, value)
    if not list or #list == 0 or value == nil then
      return true
    end
    for _, entry in ipairs(list) do
      if entry == value then
        return true
      end
    end
    return false
  end
  return allowed(item.classes, class) and allowed(item.factions, faction) and allowed(item.races, race)
end
