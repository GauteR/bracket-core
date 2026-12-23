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

  function t.load_core()
    BracketCore = nil
    SlashCmdList = {}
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
