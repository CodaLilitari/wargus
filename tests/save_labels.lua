-- Regression for #391. Use Zlib, an extracted game and a new user directory.
-- The test creates real saves, overwrites two of them and checks the loaded cycles.
-- stratagus -d <data> -u <temporary-directory> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  InitGameSettings()
  wc2.preferences.ShowTips = false
  wc2.preferences.PauseOnLeave = false
  GameSettings.Presets[0].Type = PlayerPerson
  GameSettings.Presets[1].Type = PlayerComputer
  GameSettings.Presets[1].AIScript = "ai-passive"
  GameSettings.GameType = SettingsGameTypeMapDefault
  Objectives = DefaultObjectives

  assert(#ListFilesInDirectory("~save/") == 0, "use a fresh temporary profile")

  -- Capture the real menu callbacks and drive them without user input.
  local click, labels, browser, field, doubleClick, save, load, yes
  local make = WarGameMenu
  WarGameMenu = function(...)
    local menu = make(...)
    local list, input, button = menu.addImageListBox, menu.addTextInputField, menu.addHalfButton
    function menu:addImageListBox(...)
      browser = list(self, ...)
      local mouse = browser.setMouseCallback
      local set, action = browser.setList, browser.setActionCallback
      function browser:setList(t)
        labels = t
        set(self, t)
      end
      function browser:setActionCallback(cb)
        click = cb
        action(self, cb)
      end
      function browser:setMouseCallback(cb)
        doubleClick = function() cb("mouseClick", 1, 2) end
        mouse(self, cb)
      end
      return browser
    end
    function menu:addTextInputField(...)
      field = input(self, ...)
      return field
    end
    function menu:addHalfButton(text, key, x, y, cb)
      if key == "y" then yes = cb end
      if key == "s" then save = cb end
      if key == "l" then load = cb end
      return button(self, text, key, x, y, cb)
    end
    function menu:run() end
    function menu:stop() end
    return menu
  end

  -- Text entered, expected label and expected save cycle.
  local cases = {
    {"Zigzagz", "Zigzagz", 60},
    {"Warsav", "Warsav", 30},
    {"file.gz", "file.gz", 30},
    {"Two.sav.gz", "Two", 30},
    {"Nested.sav.sav.gz", "Nested.sav", 60},
    {"Dun Morogh", "Dun Morogh", 30},
    {"Plain.sav", "Plain", 30}
  }
  local function selectSave(i)
    local raw = cases[i][2] .. ".sav.gz"
    for k, file in ipairs(browser.itemslist) do
      if file == raw then
        assert(labels[k] == cases[i][2], "wrong label for " .. raw)
        browser:setSelected(k - 1)
        return
      end
    end
    error("missing file " .. raw .. " in " .. table.concat(browser.itemslist, ","))
  end

  local start = GameStarting
  local expected, loaded = nil, 0
  GameStarting = function()
    start()
    if expected then
      assert(GameCycle == expected, "loaded wrong version " .. GameCycle .. " vs " .. expected)
      AddTrigger(function() return GameCycle >= expected + 3 end, function()
        loaded = loaded + 1
        StopGame(GameNoResult)
        return false
      end)
      return
    end

    AddTrigger(function() return GameCycle == 30 or GameCycle == 60 end, function()
      if GameCycle == 30 then
        for _, entry in ipairs(cases) do
          RunSaveMenu()
          assert(field:getText() == "game")
          field:setText(entry[1])
          save()
          assert(not yes, "use an empty temporary user directory")
        end
        return true
      end
      RunSaveMenu()
      selectSave(1)
      click()
      assert(field:getText() == cases[1][2])
      doubleClick()
      RunSaveMenu()
      selectSave(5)
      click()
      assert(field:getText() == cases[5][2])
      save()
      assert(yes, "expected overwrite confirmation")
      yes()
      StopGame(GameNoResult)
      return false
    end)
  end

  InitGameVariables()
  StartMap("maps/test/(2)pytest-sync-stress.smp", true)
  for i, entry in ipairs(cases) do
    local menu = WarGameMenu(panel(3))
    menu.ingame = false
    AddLoadGameItems(menu)
    selectSave(i)
    LoadGameFile = nil
    if i % 2 == 0 then load() else doubleClick() end
    assert(LoadGameFile == "~save/" .. entry[2] .. ".sav.gz")
    expected = entry[3]
    LoadGame(LoadGameFile)
    assert(loaded == i)
    print("SAVE_RELOADED", entry[2], expected)
  end
  -- A plain and a compressed save can have the same stem. Make sure
  -- ambiguous labels stay distinct and selecting one loads its own file.
  local entries = {"A.sav", "A.sav.gz", "A.sav.sav.gz", "B.sav", "C.sav.g", "D.savz"}
  local files, dirs = ListFilesInDirectory, ListDirsInDirectory
  ListFilesInDirectory = function() return entries end
  ListDirsInDirectory = function() return {} end
  local menu = WarGameMenu(panel(3))
  AddLoadGameItems(menu)
  ListFilesInDirectory, ListDirsInDirectory = files, dirs
  assert(#labels == 4 and labels[4] == "B")
  local seen = {}
  for i, label in ipairs(labels) do
    assert(not seen[label], "duplicate label " .. label)
    seen[label] = true
    browser:setSelected(i - 1)
    load()
    assert(LoadGameFile == "~save/" .. entries[i])
  end
  print("SAVE_ROUNDTRIP_OK")
  Exit(0)
end
