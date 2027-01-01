-- Run against an extracted Wargus tree containing the scripts under test.
-- stratagus -d <data> -u <temporary-directory> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  InitGameSettings()
  wc2.preferences.ShowTips = false
  wc2.preferences.PauseOnLeave = false

  local previous = RunSinglePlayerGameMenu
  local makeMenu = WarMenu
  local cancel
  local visits = 0
  WarMenu = function(...)
    local menu = makeMenu(...)
    local addButton = menu.addFullButton
    function menu:addFullButton(label, key, x, y, callback)
      if key == "c" then cancel = callback end
      return addButton(self, label, key, x, y, callback)
    end
    function menu:run() end
    function menu:stop() end
    return menu
  end

  local function checkReset()
    assert(RunSinglePlayerGameMenu == previous)
    assert(timers == nil and ftm_choice == nil and ftm_team == nil)
    assert(aiftm_unit == nil and aiftm_quantity == nil)
  end
  RunSinglePlayerTypeMenu = function()
    -- The next menu can immediately open another game.
    checkReset()
    visits = visits + 1
  end

  for i = 1, 2 do
    cancel = nil
    Load("scripts/lists/maps/For the Motherland")
    assert(cancel and RunSinglePlayerGameMenu ~= previous)
    if i == 2 then
      AiRedRibbon_Setup_2014()
      aiftm_unit[15][27] = "unit-footman"
      assert(ftm_choice[0] == 3)
    end
    cancel()
    checkReset()
  end
  assert(visits == 2)
  CleanCustomGame_Lua()
  checkReset()
  print("FTM_CLEANUP_OK")
  Exit(0)
end
