-- Run against an extracted Wargus tree with the scripts under test.
-- stratagus -d <data> -u <temporary-directory> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

local function openSoundOptions()
  local menu = WarGameMenu(panel(1))
  local buttons = {}
  local addBox, addButton = menu.addImageCheckBox, menu.addHalfButton
  function menu:addImageCheckBox(caption, ...)
    local box = addBox(self, caption, ...)
    if caption == _("Quieter offscreen effects") then buttons.quiet = box end
    return box
  end
  function menu:addHalfButton(caption, key, x, y, callback)
    buttons[key] = callback
    return addButton(self, caption, key, x, y, callback)
  end
  function menu:stop() buttons.closed = true end
  AddSoundOptions(menu, 0, 0, 32, 256)
  return buttons
end

CustomStartup = function()
  InitGameSettings()
  local saves = 0
  SavePreferences = function() saves = saves + 1 end

  if Preference.QuietOffscreenSounds == nil then
    local buttons = openSoundOptions()
    assert(not buttons.quiet)
    buttons.o()
    assert(buttons.closed and saves == 1)
    print("OFFSCREEN_OPTION_UNAVAILABLE")
  else
    for i, value in ipairs({true, false}) do
      Preference.QuietOffscreenSounds = not value
      wc2.preferences.QuietOffscreenSounds = not value
      local buttons = openSoundOptions()
      assert(buttons.quiet and buttons.quiet:isMarked() ~= value)
      buttons.quiet:setMarked(value)
      buttons.escape()
      assert(buttons.closed and saves == i - 1)
      assert(Preference.QuietOffscreenSounds ~= value)
      assert(wc2.preferences.QuietOffscreenSounds ~= value)

      buttons = openSoundOptions()
      assert(buttons.quiet:isMarked() ~= value)
      buttons.quiet:setMarked(value)
      buttons.o()
      assert(buttons.closed and saves == i)
      assert(Preference.QuietOffscreenSounds == value)
      assert(wc2.preferences.QuietOffscreenSounds == value)
    end
    print("OFFSCREEN_OPTION_PASSED")
  end
  Exit(0)
end
