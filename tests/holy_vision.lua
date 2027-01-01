-- Run with stratagus -d <extracted data> -u <temporary profile> -c <this file>
-- Wargus #176. A summoned sight effect may overlap terrain or another unit.
Load("scripts/stratagus.lua")
SetTitleScreens({})

local function revealer()
  for _, id in ipairs(GetUnits("any")) do
    if GetUnitVariable(id, "Ident") == "unit-revealer" then
      return id
    end
  end
end

CustomStartup = function()
  InitGameSettings()
  wc2.preferences.ShowTips = false
  wc2.preferences.PauseOnLeave = false
  GameSettings.GameType = SettingsGameTypeMapDefault
  GameSettings.Presets[0].Type = PlayerPerson
  for i = 1, 3 do
    GameSettings.Presets[i].Type = PlayerComputer
    GameSettings.Presets[i].AIScript = "ai-passive"
  end
  Objectives = DefaultObjectives

  local checked, finished = false, false
  local start = GameStarting
  GameStarting = function()
    start()
    local x, y = 31, 31
    SetTile(16, x, y, 0) -- water in the far corner
    DefineAllow("upgrade-holy-vision", "RAAAAAAAAAAAAAAA")
    DefineUnitType("unit-paladin", {AutoCastActive = {"spell-holy-vision"}})
    -- Replace the random tile chooser, keeping the spell and summon intact.
    DefineSpell("spell-holy-vision", "autocast", {
      "position-autocast", function() return x, y end
    })
    local paladin = CreateUnit("unit-paladin", 0, {2, 28})
    SetUnitVariable(paladin, "Mana", 255)
    local buildings = GetPlayerData(0, "TotalBuildings")
    local units = GetPlayerData(0, "TotalUnits")

    AddTrigger(function() return GameCycle == 20 end, function()
      local effect = assert(revealer(), "Holy Vision did not cast")
      assert(GetUnitVariable(effect, "PosX") == x and GetUnitVariable(effect, "PosY") == y,
             "Holy Vision moved off the requested tile")
      assert(GetPlayerData(0, "TotalBuildings") == buildings)
      assert(GetPlayerData(0, "TotalUnits") == units)
      checked = true
      return false
    end)
    AddTrigger(function() return GameCycle == 70 end, function()
      assert(checked and not revealer(), "Holy Vision did not expire")
      finished = true
      StopGame(GameNoResult)
      return false
    end)
    FastForwardCycle = 80
  end
  StartMap("maps/test/(2)pytest-sync-stress.smp", true)
  assert(finished, "game ended too early")
  print("HOLY_VISION_OK")
  Exit(0)
end
