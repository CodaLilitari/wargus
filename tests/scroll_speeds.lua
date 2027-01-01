-- Exercise RunSpeedsMenu with the real slider widgets in a temporary profile.
-- stratagus -d <extracted-data> -u <temporary-directory> -c <this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  local build = WarGameMenu
  local left, right, buttons, sliders
  WarGameMenu = function(...)
    local menu = build(...)
    left, right, buttons, sliders = {}, {}, {}, {}
    local addLeft, addRight, half, slider = menu.addImageLeftSliderButton,
      menu.addImageRightSliderButton, menu.addHalfButton, menu.addImageSlider
    function menu:addImageLeftSliderButton(text, key, x, y, cb)
      table.insert(left, cb)
      return addLeft(self, text, key, x, y, cb)
    end
    function menu:addImageRightSliderButton(text, key, x, y, cb)
      table.insert(right, cb)
      return addRight(self, text, key, x, y, cb)
    end
    function menu:addHalfButton(text, key, x, y, cb)
      buttons[key] = cb
      return half(self, text, key, x, y, cb)
    end
    function menu:addImageSlider(...)
      local s = slider(self, ...)
      table.insert(sliders, s)
      return s
    end
    function menu:run() end
    function menu:stop() end
    return menu
  end
  local function check(game, mouse, keys)
    print("QA_SPEEDS", GetGameSpeed(), GetMouseScrollSpeed(), GetKeyScrollSpeed())
    assert(GetGameSpeed() == game, "wrong game speed")
    assert(GetMouseScrollSpeed() == mouse, "wrong mouse speed")
    assert(GetKeyScrollSpeed() == keys, "wrong keyboard speed")
  end
  SetGameSpeed(30)
  SetMouseScrollSpeed(2)
  SetKeyScrollSpeed(6)
  RunSpeedsMenu()
  assert(#left == 3 and #right == 3 and #sliders == 3)
  right[3]()
  check(30, 2, 7)
  left[3]()
  check(30, 2, 6)
  left[2]()
  check(30, 1, 6)
  left[2]()
  check(30, 1, 6)
  right[2]()
  check(30, 2, 6)
  left[1]()
  assert(GetGameSpeed() < 30 and sliders[1]:getValue() == 25)
  right[1]()
  check(30, 2, 6)
  for i = 1, 12 do right[3]() end
  check(30, 2, 10)
  right[2]()
  buttons.o()
  assert(wc2.preferences.MouseScrollSpeed == 3 and wc2.preferences.KeyScrollSpeed == 10)
  RunSpeedsMenu()
  assert(sliders[2]:getValue() == 3 and sliders[3]:getValue() == 10)
  buttons.escape()
  check(30, 3, 10)
  print("SCROLL_SPEEDS_OK")
  Exit(0)
end
