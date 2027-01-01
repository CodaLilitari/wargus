-- Run against an extracted Wargus tree containing the scripts under test.
-- stratagus -d <data> -u <temporary-directory> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

-- Keep the actual widgets and their callbacks, skipping the modal event loop.
local function soundMenu()
  local menu = WarGameMenu(panel(1))
  local buttons, sliders, radios = {}, {}, {}
  local addButton, addSlider = menu.addHalfButton, menu.addImageSlider
  local addRadio, addCheck = menu.addImageRadioButton, menu.addImageCheckBox
  function menu:addHalfButton(caption, key, x, y, callback)
    buttons[key] = callback
    return addButton(self, caption, key, x, y, callback)
  end
  function menu:addImageSlider(lo, hi, w, h, x, y, marker, bg, callback)
    local slider = addSlider(self, lo, hi, w, h, x, y, marker, bg, callback)
    table.insert(sliders, function(value)
      slider:setValue(value)
      callback()
    end)
    return slider
  end
  function menu:addImageRadioButton(caption, group, x, y, a, b, c, d, callback)
    radios[group] = radios[group] or {}
    table.insert(radios[group], callback)
    return addRadio(self, caption, group, x, y, a, b, c, d, callback)
  end
  function menu:addImageCheckBox(caption, ...)
    local widget = addCheck(self, caption, ...)
    if caption ~= _("Stereo Sound") then return widget end
    return {
      setMarked = function(_, v) widget:setMarked(v) end,
      isMarked = function() return widget:isMarked() end,
      setActionCallback = function(_, callback)
        buttons.stereo = function()
          widget:setMarked(not widget:isMarked())
          callback()
        end
      end
    }
  end
  function menu:stop() buttons.closed = true end
  AddSoundOptions(menu, 0, 0, 32, 256)
  return buttons, sliders, radios
end

CustomStartup = function()
  InitGameSettings()
  local saves = 0
  SavePreferences = function() saves = saves + 1 end
  MusicStopped = function() end
  for _, enabled in ipairs({true, false}) do
    SetEffectsEnabled(enabled)
    SetMusicEnabled(enabled)
    SetEffectsVolume(120)
    SetMusicVolume(110)
    Preference.StereoSound = enabled
    local buttons, sliders, radios = soundMenu()
    sliders[1](77)
    sliders[2](88)
    radios.effectscheckbox[enabled and 2 or 1]()
    radios.musiccheckbox[enabled and 2 or 1]()
    buttons.stereo()
    assert(GetEffectsVolume() == 77 and GetMusicVolume() == 88)
    assert(IsEffectsEnabled() ~= enabled and IsMusicEnabled() ~= enabled)
    assert(Preference.StereoSound ~= enabled)
    buttons.escape()
    assert(buttons.closed and saves == 0)
    assert(GetEffectsVolume() == 120 and GetMusicVolume() == 110)
    assert(IsEffectsEnabled() == enabled and IsMusicEnabled() == enabled)
    assert(Preference.StereoSound == enabled)
  end

  local buttons, sliders, radios = soundMenu()
  radios.effectscheckbox[1]()
  radios.musiccheckbox[1]()
  sliders[1](92)
  sliders[2](104)
  buttons.stereo()
  buttons.o()
  assert(buttons.closed and saves == 1)
  assert(wc2.preferences.EffectsEnabled and wc2.preferences.MusicEnabled)
  assert(wc2.preferences.EffectsVolume == 92 and wc2.preferences.MusicVolume == 104)
  assert(wc2.preferences.StereoSound)
  print("SOUND_OPTIONS_PASSED")
  Exit(0)
end
