-- The only place core calls the WoW client API. Every call is pcall-guarded and returns nil
-- when the API is missing or fails; tests replace the provider with a fake.
BracketCore = BracketCore or {}

local Core = BracketCore
local GameAPI = {}
Core.GameAPI = GameAPI

local function defaultProvider()
  local p = {}
  function p.GetLevel()
    return UnitLevel("player")
  end
  function p.GetFaction()
    return (UnitFactionGroup("player"))
  end
  function p.GetClass()
    return select(2, UnitClass("player"))
  end
  function p.GetRace()
    return select(2, UnitRace("player"))
  end
  function p.GetEquippedItemId(slot)
    return GetInventoryItemID("player", slot)
  end
  function p.GetItemCount(itemId)
    if C_Item and type(C_Item.GetItemCount) == "function" then
      return C_Item.GetItemCount(itemId, true)
    end
    return GetItemCount(itemId, true)
  end
  function p.IsQuestCompleted(questId)
    if C_QuestLog and type(C_QuestLog.IsQuestFlaggedCompleted) == "function" then
      return C_QuestLog.IsQuestFlaggedCompleted(questId)
    end
    return IsQuestFlaggedCompleted(questId)
  end
  return p
end

local provider = defaultProvider()

--- Replace the provider (tests). Pass nil to restore the client-backed default.
function GameAPI:SetProvider(newProvider)
  provider = newProvider or defaultProvider()
end

local function call(name, ...)
  local fn = provider[name]
  if type(fn) ~= "function" then
    return nil
  end
  local ok, result = pcall(fn, ...)
  if ok then
    return result
  end
  return nil
end

function GameAPI:GetLevel() return call("GetLevel") end
function GameAPI:GetFaction() return call("GetFaction") end
function GameAPI:GetClass() return call("GetClass") end
function GameAPI:GetRace() return call("GetRace") end
function GameAPI:GetEquippedItemId(slot) return call("GetEquippedItemId", slot) end
function GameAPI:GetItemCount(itemId) return call("GetItemCount", itemId) or 0 end
function GameAPI:IsQuestCompleted(questId) return call("IsQuestCompleted", questId) == true end
