-- Run with a Battle.net Edition extraction, the matching engine and an empty profile.
-- stratagus -d <data> -u <profile> -g -c <absolute path to this file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

local cases = {
  {"maps/Skirmish BNE.pud.smp.gz", "unit-keep", "unit-castle",
    {"unit-stables", "unit-human-blacksmith", "unit-elven-lumber-mill"}},
  {"maps/Murky River BNE.pud.smp.gz", "unit-stronghold", "unit-fortress",
    {"unit-ogre-mound", "unit-orc-blacksmith", "unit-troll-lumber-mill"}}
}
local cpu = 1
local function count(name) return GetPlayerData(cpu, "UnitTypesCount", name) end

CustomStartup = function()
  wc2.preferences.ShowTips = false
  wc2.preferences.PauseOnLeave = false
  wc2.preferences.MusicEnabled = false
  SetMusicEnabled(false)
  StopMusic()
  SetEffectsEnabled(false)
  local original = GameStarting
  local finished = 0
  for _, case in ipairs(cases) do
    local map, base, target, needs = unpack(case)
    for missing = 1, 3 do
      local asked, added = false, false
      InitGameSettings()
      GameSettings.Presets[0].Type = PlayerPerson
      GameSettings.Presets[cpu].Type = PlayerComputer
      GameSettings.Difficulty = 2
      Preference.AiChecksDependencies = false
      -- Replace the build order, leaving the actual engine upgrade queue in use.
      AiLoop = function()
        if AiPlayer() == cpu and not asked then
          assert(not CheckDependency(cpu, target))
          AiUpgradeTo(target)
          asked = true
        end
      end
      GameStarting = function()
        original()
        assert(GameSettings.AiChecksDependencies and not Preference.AiChecksDependencies)
        FastForwardCycle = 1300
        for _, resource in ipairs({"gold", "wood", "oil"}) do
          SetPlayerData(cpu, "Resources", resource, 50000)
        end
        SetSpeedUpgrade(cpu, 10000)
        CreateUnit(base, cpu, {29, 54})
        for i, name in ipairs(needs) do
          if i ~= missing then CreateUnit(name, cpu, {18 + i * 6, 47}) end
        end
        AddTrigger(function()
          if GameCycle >= 540 and not added then
            assert(asked and not CheckDependency(cpu, target))
            assert(count(base) == 1 and count(target) == 0, "upgraded without " .. needs[missing])
            CreateUnit(needs[missing], cpu, {41, 47})
            assert(CheckDependency(cpu, target))
            added = true
          end
          return GameCycle >= 1200
        end, function()
          assert(added and count(target) == 1, "pending upgrade lost")
          finished = finished + 1
          StopGame(GameNoResult)
          return false
        end)
      end
      Load(map)
      RunMap(map, nil, nil, nil, false)
      assert(not GameSettings.AiChecksDependencies and not Preference.AiChecksDependencies)
    end
  end
  assert(finished == 6)
  print("AI_UPGRADE_REQUIREMENTS_OK")
  Exit(0)
end
