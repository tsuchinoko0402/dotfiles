local application = require("hs.application")
local spaces = require("hs.spaces")

local double_press = require("ctrlDoublePress")

-- double tap で toggle で Ghostty を表示/非表示する
local open_ghostty = function()
  local appName = "Ghostty"
  local app = application.get(appName)

  if app == nil then
    application.launchOrFocus(appName)
  elseif app:isFrontmost() then
    app:hide()
  else
    local active_space = spaces.focusedSpace()
    local ghostty_win = app:focusedWindow()
    spaces.moveWindowToSpace(ghostty_win, active_space)
    app:setFrontmost()

  end
end

double_press.timeFrame = 0.5
double_press.action = open_ghostty
