-- Run against an extracted Wargus tree containing the scripts under test.
-- stratagus -d <data> -u <temporary-directory> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  InitGameSettings()
  wc2.preferences.ShowTips = false
  wc2.preferences.PauseOnLeave = false

  local makeMenu = WarMenu
  local selectMap, start
  local slots = {{}, {}}
  WarMenu = function(...)
    local menu = makeMenu(...)
    local addButton, addDropDown = menu.addFullButton, menu.addDropDown
    function menu:addFullButton(label, key, x, y, callback)
      if key == "s" then start = callback end
      if key == "e" then selectMap = callback end
      return addButton(self, label, key, x, y, callback)
    end
    function menu:addDropDown(list, x, y, ...)
      local widget = addDropDown(self, list, x, y, ...)
      local team = x < Video.Width / 2 and 1 or 2
      local row = 1 + (y - ((Video.Height - 480) / 2 + 250)) / 25
      local key = #list == 4 and "character" or "race"
      slots[team][row] = slots[team][row] or {}
      assert(not slots[team][row][key])
      slots[team][row][key] = widget
      return widget
    end
    function menu:run() end
    function menu:stop() end
    return menu
  end

  Load("scripts/lists/maps/For the Motherland")
  RunSelectScenarioMenu = function() mapname = "maps/ftm/(8)darius.smp" end
  selectMap()

  local names = {"Aya Kalang", "Shane Wolfe", "Sandria Fields"}
  local races = {"human", "orc"}
  local checks = 0
  local errors = 0
  RunMap = function(path)
    assert(path == "maps/ftm/(8)darius.smp")
    for team = 1, 2 do
      for row = 1, 4 do
        local slot = slots[team][row]
        local player = GameDefinition.Player[team][row]
        if player.Name ~= names[slot.character:getSelected()] or
           player.Race ~= races[slot.race:getSelected()] then
          print("Wrong selection", team, row, player.Name, player.Race)
          errors = errors + 1
        end
        checks = checks + 1
      end
    end
  end

  -- Cycle every slot through all twelve combinations, including Map Default.
  -- Adjacent slots deliberately use different choices.
  for step = 0, 11 do
    for team = 1, 2 do
      for row = 1, 4 do
        local slot = slots[team][row]
        local player = GameDefinition.Player[team][row]
        player.Name, player.Race = nil, nil
        slot.character:setSelected((step + team + row) % 4)
        slot.race:setSelected((step + team + row) % 3)
      end
    end
    start()
  end
  print("FTM_CHOICES", checks, errors)
  assert(checks == 96 and errors == 0)
  print("FTM_CHOICES_OK")
  Exit(0)
end
