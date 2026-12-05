-- Small wrapper around the SavedVariables table BracketCoreDB (account-wide).
-- Holds user choices only: the planning context and the minimap button angle.
BracketCore = BracketCore or {}

local Core = BracketCore
local Storage = {}
Core.Storage = Storage

--- The saved table, created on demand; nil when persistence is switched off.
function Storage.DB()
  if not Core.Config.PERSIST_ENABLED then
    return nil
  end
  if type(BracketCoreDB) ~= "table" then
    BracketCoreDB = {}
  end
  return BracketCoreDB
end

function Storage.Get(key)
  local db = Storage.DB()
  return db and db[key] or nil
end

function Storage.Set(key, value)
  local db = Storage.DB()
  if db then
    db[key] = value
  end
end
