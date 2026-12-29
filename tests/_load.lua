-- Test helper: loads the core addon files in TOC order. Not a test (name does not match test_*.lua).
local M = {}

function M.new(scriptPath)
  local root = scriptPath:match("^(.*)[/\\]") or "."
  local base = root .. "/../bracket-core/"
  local t = { failures = 0 }

  function t.assert_eq(actual, expected, message)
    if actual ~= expected then
      t.failures = t.failures + 1
      print(string.format("FAIL: %s\n  expected: %s\n  actual:   %s", message, tostring(expected), tostring(actual)))
    else
      print("PASS: " .. message)
    end
  end

  --- Locate the blazon addon folder: BLAZON_PATH, else a sibling checkout (main checkout or a worktree).
  function t.blazon_dir()
    local candidates = { os.getenv("BLAZON_PATH") }
    for _, rel in ipairs({ "/../../blazon/blazon/", "/../../../../blazon/blazon/" }) do
      candidates[#candidates + 1] = root .. rel
    end
    for _, dir in ipairs(candidates) do
      dir = dir:gsub("[/\\]*$", "/")
      local toc = io.open(dir .. "blazon.toc", "r")
      if toc then
        toc:close()
        return dir
      end
    end
    error("blazon not found: set BLAZON_PATH to the blazon addon folder or check out addons/blazon next to bracket-core")
  end

  --- Load blazon in its own TOC order (hard dependency of the UI).
  function t.load_blazon()
    local dir = t.blazon_dir()
    local toc = assert(io.open(dir .. "blazon.toc", "r"))
    local files = {}
    for line in toc:lines() do
      line = line:gsub("\r$", "")
      if line:match("%.lua$") and not line:match("^#") then
        files[#files + 1] = line
      end
    end
    toc:close()
    Blazon, BZ = nil, nil
    for _, file in ipairs(files) do
      dofile(dir .. (file:gsub("\\", "/")))
    end
    return Blazon
  end

  --- Install CreateFrame for UI tests. Frames made with BackdropTemplate (everything Blazon makes) come
  --- from Blazon's own frame fakes, wrapped so that API the fakes lack is a no-op; every other frame
  --- comes from `stub()`, the test's permissive stub. Keeps UIParent and UISpecialFrames the test set.
  function t.install_frames(stub)
    local parent, special = UIParent, UISpecialFrames
    local fakes = dofile(t.blazon_dir() .. "../tests/fakes.lua")
    fakes.install()
    local fakeCreate = CreateFrame
    UIParent, UISpecialFrames = parent, special
    -- Only method names (capitalised) are no-ops; plain fields stay nil.
    local lenient = { __index = function(_, key)
      if type(key) == "string" and key:match("^%u") then return function() end end
    end }
    CreateFrame = function(kind, name, frameParent, template)
      if template == "BackdropTemplate" then
        local frame = setmetatable(fakeCreate(kind, name, frameParent, template), lenient)
        for _, make in ipairs({ "CreateFontString", "CreateTexture" }) do
          local original = frame[make]
          frame[make] = function(self, ...) return setmetatable(original(self, ...), lenient) end
        end
        return frame
      end
      return stub()
    end
  end

  function t.load_core()
    BracketCore = nil
    SlashCmdList = {}
    t.load_blazon()
    for _, file in ipairs({
      "Config.lua", "Locale/enUS.lua", "Shared.lua", "Storage.lua", "Events.lua", "GameAPI.lua",
      "Model.lua", "Segment.lua", "Traits.lua", "Context.lua", "Planner.lua", "Talents.lua", "Core.lua",
      "UI/Lib/Theme.lua", "UI/Lib/Slots.lua", "UI/Lib/Stats.lua", "UI/Lib/Frame.lua", "UI/Lib/SlotButton.lua", "UI/Lib/ModelView.lua", "UI/Lib/Tabs.lua", "UI/Lib/StatList.lua", "UI/Lib/DropDown.lua", "UI/Lib/ContextBar.lua", "UI/Lib/CharacterFrame.lua",
      "UI/Window.lua", "UI/Options.lua", "UI/MinimapButton.lua",
    }) do
      dofile(base .. file)
    end
    return BracketCore
  end

  --- Register the built-in brackets (Data/Segments.lua); load_core leaves the registry empty for unit tests.
  function t.load_segments()
    dofile(base .. "Data/Segments.lua")
    return BracketCore
  end

  function t.finish()
    if t.failures > 0 then
      print(string.format("%d test(s) failed", t.failures))
      os.exit(1)
    end
    print("All tests passed")
  end

  return t
end

return M
