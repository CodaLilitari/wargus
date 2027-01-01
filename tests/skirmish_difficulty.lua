-- The skirmish menu and the campaign use the same five AI levels.
-- stratagus -d <extracted-data> -u <fresh-profile> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  InitGameSettings()
  wc2.preferences.ShowTips = false
  wc2.preferences.PauseOnLeave = false
  local make, start = WarMenu, GameStarting
  local button, dropdown, level
  local played, failures = 0, 0
  WarMenu = function(...)
    local menu = make(...)
    local add, list = menu.addFullButton, menu.addDropDown
    function menu:addFullButton(label, key, x, y, cb, ...)
      if key == "s" then button = cb end
      return add(self, label, key, x, y, cb, ...)
    end
    function menu:addDropDown(items, ...)
      local widget = list(self, items, ...)
      if items[1] == _("Easy") and items[5] == _("Hell") then
        dropdown = widget
      end
      return widget
    end
    function menu:run() end
    function menu:stop() end
    return menu
  end

  GameStarting = function()
    start()
    FastForwardCycle = 45
    AddTrigger(function() return GameCycle == 45 end, function()
      played = played + 1
      if GameSettings.Difficulty ~= level then
        print("MISMATCH", level, GameSettings.Difficulty)
        failures = failures + 1
      end
      StopGame(GameNoResult)
      return false
    end)
  end

  for i = 1, 5 do
    level, button, dropdown = i, nil, nil
    mapname = "maps/skirmish/multiplayer/(4)central-park.smp.gz"
    sk_game_type, sk_ptype, sk_teams = 1, {0, 1, 4, 4}, {1, 2, 0, 0}
    sk_difficulty = i - 1
    RunSinglePlayerGameMenu()
    assert(button and dropdown and dropdown:getSelected() == i - 1)
    button()
  end
  assert(played == 5 and failures == 0, "wrong skirmish AI level")
  print("SKIRMISH_DIFFICULTY_OK")
  Exit(0)
end
