-- Run against an extracted Wargus tree containing the scripts under test.
-- stratagus -d <data> -u <temporary-directory> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  InitGameSettings()
  wc2.preferences.ShowTips = false
  wc2.preferences.PauseOnLeave = false

  -- Initialize the mode with its own setup code, skipping only the modal loop.
  local makeMenu = WarMenu
  WarMenu = function(...)
    local menu = makeMenu(...)
    function menu:run() end
    return menu
  end
  local before = GameStarting
  local completed = 0
  GameStarting = function()
    before()
    FastForwardCycle = 2520
    AddTrigger(function() return GameCycle >= 2500 end, function()
      if completed == 0 then
        assert(BlueTeam1_2014 and BlueTeam1_Order)
      else
        assert(not BlueTeam1_2014)
      end
      completed = completed + 1
      StopGame(GameNoResult)
      return false
    end)
  end

  -- Coastal Crusade uses the older controller with 2014 data.
  -- Winter Bloodbath uses the same controller without those tables.
  for _, scenario in ipairs({"coastal-crusade", "winter-bloodbath"}) do
    Load("scripts/lists/maps/For the Motherland")
    local path = "maps/ftm/(4)" .. scenario .. ".smp"
    GetMapInfo(path)
    RunMap(path, nil, wc2.preferences.FogOfWar, 0)
    assert(not BlueTeam1_2014 and not BlueTeam1_Order)
  end
  assert(completed == 2)
  print("FTM_LEGACY_AI_OK")
  Exit(0)
end
