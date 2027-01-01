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
  Load("scripts/lists/maps/For the Motherland")
  WarMenu = makeMenu

  local checked = false
  local gameStarting = GameStarting
  GameStarting = function()
    gameStarting()
    assert(GetThisPlayer() == 2)
    for army = 0, 1 do
      local race = army == 0 and "human" or "orc"
      local picker = ftm_choice[army]
      assert(ftm_team[picker] == army)
      assert(GetPlayerData(army, "RaceName") == race)
      assert(GetPlayerData(picker, "RaceName") == race)
      for i = 1, 15 do
        local unit = UnitDatabase[army][i]
        assert(unit.Unit == UnitDatabase[race][i].Unit)
        assert(GetNumUnitsAt(army, unit.Origin, {unit.X - 3, unit.Y - 3},
                             {unit.X + 3, unit.Y + 3}) > 0, unit.Unit)
      end
    end

    -- Give the orc picker a skeleton. The other picker runs the Alliance AI.
    local function count(player, unit)
      return GetPlayerData(player, "UnitTypesCount", unit)
    end
    local infantry = count(0, "unit-footman")
    local skeletons = count(1, "unit-skeleton")
    assert(CreateUnit("unit-skeleton", 2, {37, 247}) >= 0)
    FastForwardCycle = 2020
    AddTrigger(function() return GameCycle >= 2000 end, function()
      assert(count(0, "unit-footman") > infantry)
      assert(count(1, "unit-skeleton") > skeletons)
      checked = true
      StopGame(GameNoResult)
      return false
    end)
  end

  RunMap("maps/ftm/(2)mushroom-panic.smp", nil, wc2.preferences.FogOfWar, 0)
  assert(checked)
  print("MUSHROOM_PANIC_OK")
  Exit(0)
end
