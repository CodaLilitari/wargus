-- Campaign difficulty in the F10 menu (#185).
-- stratagus -d <extracted-data> -u <fresh-profile> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  local make = WarGameMenu
  local prefix = _("~<AI Difficulty:~>") .. " "
  local levels = {_("Easy"), _("Normal"), _("Hard"), _("Nightmare"), _("Hell")}
  local shown, expected
  WarGameMenu = function(...)
    local menu = make(...)
    local add, button = menu.addLabel, menu.addFullButton
    local bottom, top
    function menu:addFullButton(caption, key, ...)
      local widget = button(self, caption, key, ...)
      if key == "e" then bottom = widget:getY() + widget:getHeight() end
      if key == "escape" then top = widget:getY() end
      return widget
    end
    function menu:addLabel(text, ...)
      local widget = add(self, text, ...)
      if text:sub(1, #prefix) == prefix then
        assert(not shown and text == prefix .. expected, "wrong or duplicate difficulty")
        shown = widget
      end
      return widget
    end
    function menu:run()
      if expected then
        assert(shown, "missing campaign difficulty")
        assert(shown:getX() >= 0 and shown:getX() + shown:getWidth() <= self:getWidth())
        assert(shown:getY() >= bottom and shown:getY() + shown:getHeight() <= top)
      else
        assert(not shown, "unexpected difficulty")
      end
    end
    return menu
  end

  local function check(level, campaign)
    currentCampaign = campaign
    GameSettings.Difficulty = level
    wc2.preferences.LastDifficulty = level == 1 and 5 or 1
    expected, shown = campaign and levels[level], nil
    RunGameMenu()
  end

  local campaign = "scripts/human/campaign1.lua"
  local start = GameStarting
  InitGameSettings()
  wc2.preferences.ShowTips = false
  wc2.preferences.PauseOnLeave = false
  Briefing = function() end
  Load(campaign)
  Load("scripts/human/ui.lua")
  currentCampaign, currentState = campaign, 1
  GameStarting = function()
    start()
    for level = 1, 5 do check(level, campaign) end
    check(-1, campaign)
    check(0, campaign)
    check(6, campaign)
    check(2, nil)
    print("CAMPAIGN_DIFFICULTY_OK")
    Exit(0)
  end
  InitGameVariables()
  StartMap("campaigns/human/level01h.smp", true)
end
