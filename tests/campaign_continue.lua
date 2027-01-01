-- The current profile can have a different difficulty from the loaded mission.
-- Use an empty profile. This writes a test save and advances temporary progress.
-- stratagus -d <extracted-data> -u <fresh-profile> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  InitGameSettings()
  assert(#ListFilesInDirectory("~save/") == 0)
  wc2.preferences.ShowTips = false
  wc2.preferences.PauseOnLeave = false
  local campaign, submenu = nil, RunCampaignSubmenu
  RunCampaignSubmenu = function(path) campaign = path end
  Load("scripts/lists/campaigns/Tides of Darkness (Alliance)")
  RunCampaignSubmenu = submenu
  assert(campaign and CampaignMapTitleList)
  wc2.preferences.CampaignProgress = {campaign, 1}
  wc2.preferences.CampaignBestScores = {campaign, {0}}
  local start = GameStarting
  local phase, result, mismatches = 0, nil, 0
  Briefing = function() end
  RunResultsMenu = function() end
  GameStarting = function()
    phase = phase + 1
    assert(currentCampaign == campaign)
    if phase == 2 then
      assert(GameCycle == 40 and GameSettings.Difficulty == 3)
      -- Simulate a different profile even on engines that restore all preferences.
      wc2.preferences.LastDifficulty = 1
    elseif phase == 3 then
      assert(GameCycle == 0 and currentState == (result == GameVictory and 2 or 1))
      assert(wc2.preferences.LastDifficulty == 1, "profile preference overwritten")
      if GameSettings.Difficulty ~= 3 then
        print("MISMATCH", result, GameSettings.Difficulty)
        mismatches = mismatches + 1
      end
    end
    start()
    local stop = GameCycle + 40
    FastForwardCycle = stop + 10
    AddTrigger(function() return GameCycle == stop end, function()
      if phase == 1 then assert(SaveGame("difficulty.sav") == 0) end
      StopGame(phase == 2 and result or GameNoResult)
      return false
    end)
  end

  local create, first = CreateMapStep, nil
  CreateMapStep = function(path)
    local step = create(path)
    first = first or step
    return step
  end
  Load(campaign)
  CreateMapStep = create
  Load("scripts/human/ui.lua")
  currentCampaign, currentState = campaign, 1
  for i, step in ipairs(campaign_steps) do
    if step == first then position = i end
  end
  assert(first and position)
  wc2.preferences.LastDifficulty = 3
  GameSettings.Difficulty = 3
  first()
  for _, outcome in ipairs({GameRestart, GameDefeat, GameDraw, GameVictory}) do
    phase, result = 1, outcome
    wc2.preferences.LastDifficulty = 1
    SavePreferences()
    LoadGame("~save/difficulty.sav.gz")
    assert(phase == 3)
  end
  assert(mismatches == 0, "loaded campaign changed difficulty")
  print("CAMPAIGN_CONTINUE_OK")
  Exit(0)
end
