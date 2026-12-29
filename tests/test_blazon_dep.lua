-- bracket-core hard-depends on blazon: the loader finds it, and a missing blazon fails loudly.
-- Run: lua tests/test_blazon_dep.lua
local root = arg[0]:match("^(.*)[/\\]") or "."
local t = dofile(root .. "/_load.lua").new(arg[0])

-- Permissive globals so blazon's files can load without a client.
UIParent = setmetatable({}, { __index = function() return function() end end })
CreateFrame = function() return UIParent end
unpack = unpack or table.unpack

local Blazon = t.load_blazon()
t.assert_eq(type(Blazon), "table", "blazon loads from the sibling checkout")
t.assert_eq(type(Blazon.Box), "function", "blazon exposes Box")
t.assert_eq(type(getmetatable(Blazon.Window).__call), "function", "blazon exposes Window (callable table)")

local real = t.blazon_dir
local oldEnv = os.getenv
os.getenv = function(k) if k == "BLAZON_PATH" then return "/nonexistent/" end return oldEnv(k) end
-- BLAZON_PATH that does not exist falls through to the sibling checkout, so it still resolves.
t.assert_eq(real(), t.blazon_dir(), "a bad BLAZON_PATH falls back to the sibling checkout")
os.getenv = oldEnv

-- Nothing resolvable: fail with a clear message.
local ok, err = pcall(function()
  local missing = dofile(root .. "/_load.lua").new("/nowhere/tests/test_x.lua")
  os.getenv = function() return nil end
  local ok2, err2 = pcall(missing.blazon_dir)
  os.getenv = oldEnv
  error(err2, 0)
end)
t.assert_eq(ok, false, "missing blazon raises an error")
t.assert_eq(tostring(err):find("blazon not found", 1, true) ~= nil, true, "the error says blazon was not found")

t.finish()
