-- Planner: filtered content and progress for a segment, derived from game state. Nothing is stored.
BracketCore = BracketCore or {}

local Core = BracketCore
local Planner = {}
Core.Planner = Planner

local function enabled()
  return Core.Config.ENABLED and Core.Config.PLANNER_ENABLED
end

local function resolve(segmentId)
  if segmentId ~= nil then
    for _, segment in ipairs(Core:GetSegments()) do
      if segment.id == segmentId then
        return segment
      end
    end
    return nil
  end
  return Planner.GetActiveSegment()
end

--- Segment for the player's current level, or nil.
function Planner.GetActiveSegment()
  local level = Core.GameAPI:GetLevel()
  if type(level) ~= "number" then
    return nil
  end
  return Core:GetSegmentForLevel(level)
end

local function filtered(segmentId, list)
  if not enabled() then
    return nil, Core:T("ERR_PLANNER_DISABLED")
  end
  local segment = resolve(segmentId)
  if not segment then
    return nil, Core:T("ERR_NO_SEGMENT")
  end
  local api = Core.GameAPI
  local class, faction, race = api:GetClass(), api:GetFaction(), api:GetRace()
  local result = {}
  for _, item in ipairs(segment[list] or {}) do
    if Core.Model.Matches(item, class, faction, race) then
      result[#result + 1] = item
    end
  end
  return result
end

function Planner.GetGear(segmentId) return filtered(segmentId, "gear") end
function Planner.GetTodo(segmentId) return filtered(segmentId, "todo") end
function Planner.GetShopping(segmentId) return filtered(segmentId, "shopping") end

-- Progress of one item. derivable = false means game state cannot tell (custom entries).
local function progressOf(listName, item)
  local api = Core.GameAPI
  local need = (listName == "shopping") and (item.qty or 1) or 1
  if item.kind == "custom" then
    return { item = item, done = false, have = 0, need = need, derivable = false }
  end
  if item.kind == "quest" then
    local done = api:IsQuestCompleted(item.ref)
    return { item = item, done = done, have = done and 1 or 0, need = 1, derivable = true }
  end
  local have
  if listName == "gear" and item.slot then
    have = (api:GetEquippedItemId(item.slot) == item.ref) and 1 or 0
  else
    have = api:GetItemCount(item.ref)
  end
  return { item = item, done = have >= need, have = have, need = need, derivable = true }
end

--- { gear = {entries}, todo = {entries}, shopping = {entries} }, or nil plus an error.
function Planner.GetProgress(segmentId)
  local out = {}
  for _, listName in ipairs(Core.Model.LISTS) do
    local items, err = filtered(segmentId, listName)
    if not items then
      return nil, err
    end
    out[listName] = {}
    for _, item in ipairs(items) do
      out[listName][#out[listName] + 1] = progressOf(listName, item)
    end
  end
  return out
end

--- Totals per list and overall. Non-derivable entries are listed but not counted.
function Planner.GetSummary(segmentId)
  local progress, err = Planner.GetProgress(segmentId)
  if not progress then
    return nil, err
  end
  local segment = resolve(segmentId)
  local summary = { segmentId = segment.id, done = 0, total = 0 }
  for _, listName in ipairs(Core.Model.LISTS) do
    local done, total = 0, 0
    for _, entry in ipairs(progress[listName]) do
      if entry.derivable then
        total = total + 1
        if entry.done then
          done = done + 1
        end
      end
    end
    summary[listName] = { done = done, total = total }
    summary.done = summary.done + done
    summary.total = summary.total + total
  end
  summary.percent = summary.total > 0 and math.floor(summary.done * 100 / summary.total) or 0
  return summary
end
