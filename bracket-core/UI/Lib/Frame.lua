-- Flat, modern window: a Blazon.Window (title bar, close button, movable, Escape closes) in the
-- bracket-core panel look.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

UI.TITLE_HEIGHT = Blazon.Window.TITLE_HEIGHT

--- Create a window. opts: name (global frame name, required for Escape), title, width, height.
--- Returns a hidden frame with :SetWindowTitle(text). Content starts UI.TITLE_HEIGHT below the top.
function UI.CreateWindow(opts)
  return Blazon.Window({
    name = opts.name,
    title = opts.title,
    width = opts.width,
    height = opts.height,
    classes = UI.Theme.PANEL,
  })
end
