-- Regression for modern skirmish player types and teams (#385).
-- This writes one save. Use a fresh, empty temporary profile.
-- stratagus -d <data> -u <temporary-directory> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  InitGameSettings()
  assert(#ListFilesInDirectory("~save/") == 0, "use a fresh temporary profile")
  wc2.preferences.ShowTips = false
  wc2.preferences.PauseOnLeave = false
  local startButton, selectButton
  local make = WarMenu
  WarMenu = function(...)
    local menu = make(...)
    local add = menu.addFullButton
    function menu:addFullButton(label, key, x, y, cb)
      if key == "s" then startButton = cb end
      if key == "e" then selectButton = cb end
      return add(self, label, key, x, y, cb)
    end
    function menu:run() end
    function menu:stop() end
    return menu
  end

  local map = "maps/skirmish/multiplayer/(4)central-park.smp.gz"
  local mode, team, switched
  local checked, failures = 0, 0
  local function check(ok, message)
    if not ok then
      print("MISMATCH", mode, team, tostring(switched), message)
      failures = failures + 1
    end
  end
  local start = GameStarting
  GameStarting = function()
    start()
    FastForwardCycle = 90
    local worker
    AddTrigger(function() return GameCycle == 45 end, function()
      local me, enemy, ally, none = Players[0], Players[1], Players[2], Players[3]
      check(me.Type == PlayerPerson and enemy.Type == PlayerComputer, "wrong participants")
      check(me:IsEnemy(enemy) and enemy:IsEnemy(me), "lost opponent")
      check(ally.Type == PlayerRescuePassive and not ally.AiEnabled, "rescue player ran AI")
      check(ally:GetUnitCount() > 0, "missing rescuable unit")
      check(me:IsAllied(ally) and ally:IsAllied(me), "lost alliance")
      if team > 0 then
        check(me:HasSharedVisionWith(ally) and ally:HasSharedVisionWith(me), "lost shared vision")
      end
      check(none.Type == PlayerNobody and none:GetUnitCount() == 0 and not none.AiEnabled, "None spawned a player")
      for i = 4, 7 do
        check(Players[i].Type == PlayerNobody, "hidden player " .. i .. " became active")
      end
      -- Place an allied soldier next to the passive worker and give the
      -- engine time to perform the rescue. Check the same unit afterwards.
      worker = GetUnits(2)[1]
      local x, y = GetUnitVariable(worker, "PosX"), GetUnitVariable(worker, "PosY")
      CreateUnit("unit-footman", 0, {x + 1, y})
      return false
    end)
    AddTrigger(function() return GameCycle == 90 end, function()
      check(GetUnitVariable(worker, "Player") == 0, "worker could not be rescued")
      checked = checked + 1
      StopGame(GameNoResult)
      return false
    end)
  end

  -- The UI numbers teams from one. Index zero is the unassigned dash.
  local function play(gameType, teamIndex, changeMap)
    mode, team, switched = gameType, teamIndex, changeMap
    mapname = switched and "maps/skirmish/multiplayer/(8)farscape2006.smp.gz" or map
    sk_game_type = mode
    sk_ptype = {0, 1, 2, 4, 1, 1, 1, 1}
    sk_teams = {team, team == 1 and 2 or 1, team, 0, 0, 0, 0, 0}
    RunSinglePlayerGameMenu()
    if switched then
      local select = RunSelectScenarioMenu
      RunSelectScenarioMenu = function() mapname = map end
      selectButton()
      RunSelectScenarioMenu = select
    end
    startButton()
  end
  play(0, 1, false) -- Use map settings
  play(1, 1, false) -- Melee
  play(1, 2, false)
  play(1, 0, false)
  play(2, 1, false) -- Free for all, with an explicit team
  play(1, 2, true)
  assert(checked == 6)

  -- A change made during play must survive loading that saved game.
  local loading, finished = false, false
  GameStarting = function()
    start()
    FastForwardCycle = 150
    AddTrigger(function() return GameCycle == 40 end, function()
      check(Players[0]:IsAllied(Players[2]), "expected a starting alliance")
      SetDiplomacy(0, "neutral", 2)
      SetDiplomacy(2, "neutral", 0)
      SetSharedVision(0, false, 2)
      SetSharedVision(2, false, 0)
      return true
    end)
    AddTrigger(function() return GameCycle == (loading and 150 or 90) end, function()
      check(GameSettings.AiChecksDependencies, "skirmish AI lost its upgrade requirements")
      local a, b = Players[0], Players[2]
      check(not a:IsAllied(b) and not b:IsAllied(a), "alliance restored")
      check(not a:HasSharedVisionWith(b) and not b:HasSharedVisionWith(a), "vision restored")
      if loading then
        finished = true
      else
        assert(SaveGame("teams.sav") == 0)
      end
      StopGame(GameNoResult)
      return false
    end)
  end
  sk_game_type, sk_ptype, sk_teams = 1, {0, 1, 1, 4}, {2, 1, 2, 0}
  RunSinglePlayerGameMenu()
  startButton()
  loading = true
  -- Loading the match must restore its saved rules, even if the current
  -- session has the opposite setting.
  GameSettings.AiChecksDependencies = false
  LoadGame("~save/teams.sav.gz")
  assert(finished and failures == 0, "skirmish setup did not match the menu")
  print("QA_SKIRMISH_OK")
  Exit(0)
end
