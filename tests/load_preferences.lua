-- Regression for #181. Use an extracted Wargus tree and an empty user directory:
-- stratagus -d <data> -u <temporary-directory> -c <absolute-path-to-this-file>
-- This creates a throwaway save. Use the scripts under test in the data tree.
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  local map = "maps/test/(2)pytest-sync-stress.smp"
  local campaign = "scripts/human/campaign1.lua"
  local start = GameStarting
  local loaded = 0
  local saving = true

  InitGameSettings()
  wc2.preferences.ShowTips = false
  wc2.preferences.PauseOnLeave = false
  GameSettings.Presets[0].Type = PlayerPerson
  GameSettings.Presets[1].Type = PlayerComputer
  GameSettings.Presets[1].AIScript = "ai-passive"
  GameSettings.GameType = SettingsGameTypeMapDefault
  GameSettings.Difficulty = 2
  Objectives = DefaultObjectives

  GameStarting = function()
    local p = wc2.preferences
    if not saving then
      -- Check before the tips dialog would open, including nested profile data.
      assert(GameCycle == 60 and GameSettings.Difficulty == 2)
      assert(not p.ShowTips, "the save turned tips back on")
      assert(p.EffectsVolume == 93 + loaded, "volume rolled back")
      assert(p.CampaignProgress[2] == 8, "campaign progress rolled back")
      assert(p.CampaignBestScores[2][1] == 1125, "best score rolled back")
    end
    start()
    AddTrigger(function() return GameCycle == (saving and 60 or 90) end,
      function()
        if saving then
          p.ShowTips = true
          p.EffectsVolume = 17
          p.CampaignProgress = {campaign, 2}
          p.CampaignBestScores = {campaign, {50}}
          assert(SaveGame("profile.sav") == 0)
        else
          -- A preference changed during play must survive leaving the game.
          p.EffectsVolume = p.EffectsVolume + 1
          loaded = loaded + 1
        end
        StopGame(GameNoResult)
        return false
      end)
  end

  InitGameVariables()
  StartMap(map, true)
  saving = false
  wc2.preferences.ShowTips = false
  wc2.preferences.EffectsVolume = 93
  wc2.preferences.CampaignProgress = {campaign, 8}
  wc2.preferences.CampaignBestScores = {campaign, {1125}}
  for i = 1, 2 do
    LoadGame("~save/profile.sav.gz")
    assert(loaded == i and wc2.preferences.EffectsVolume == 93 + i)
  end
  print("WARGUS_PROFILE_LOAD_OK")
  Exit(0)
end
