-- Run against an extracted Wargus tree containing the scripts under test.
-- stratagus -d <data> -u <temporary-directory> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  local map = "maps/test/(2)pytest-sync-stress.smp"
  InitGameSettings()
  wc2.preferences.PauseOnLeave = false
  wc2.preferences.ShowTips = false
  GameSettings.Presets[0].Type = PlayerPerson
  GameSettings.Presets[1].Type = PlayerComputer
  local start = GameStarting
  GameStarting = function()
    start()
    AddTrigger(function() return GameCycle == 30 end, function()
      StopGame(GameDraw)
      return false
    end)
  end
  Load(map)
  RunMap(map, nil, nil, nil, false)
  assert(GameResult == GameDraw)

  -- Build the real results screen, then dismiss it without user input.
  local makeMenu = WarMenu
  WarMenu = function(...)
    local menu = makeMenu(...)
    local run = menu.run
    menu.run = function(self)
      self:addLogicCallback(LuaActionListener(function() self:stop() end))
      return run(self)
    end
    return menu
  end

  local get = GetPlayerData
  local function checkRows(expected)
    local rows = {}
    GetPlayerData = function(i, field, ...)
      -- This column is requested once per player included in the table.
      if field == "TotalRazings" then table.insert(rows, i) end
      return get(i, field, ...)
    end
    RunResultsMenu()
    GetPlayerData = get
    assert(table.concat(rows, ",") == expected, "unexpected results rows: " .. table.concat(rows, ","))
  end

  -- Town halls count as buildings only. An early surrender on Frosty
  -- Fjords can occur before any player has trained a worker.
  for i = 0, 7 do
    SetPlayerData(i, "TotalUnits", 0)
    SetPlayerData(i, "TotalBuildings", i < 2 and 1 or 0)
  end
  checkRows("0,1")
  SetPlayerData(0, "TotalUnits", 1)
  SetPlayerData(0, "TotalBuildings", 0)
  checkRows("0,1")
  SetPlayerData(0, "TotalUnits", 0)
  SetPlayerData(1, "TotalBuildings", 0)
  checkRows("")
  print("SKIRMISH_RESULTS_OK")
  Exit(0)
end
