-- Exercise the Preferences checkbox and its fallback on older engines.
-- stratagus -d <extracted-data> -u <fresh-temporary-directory> -c <this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  local build = WarGameMenu
  local box, buttons
  WarGameMenu = function(...)
    local menu = build(...)
    box, buttons = nil, {}
    local check, half = menu.addImageCheckBox, menu.addHalfButton
    function menu:addImageCheckBox(caption, x, y, ...)
      local widget = check(self, caption, x, y, ...)
      if caption == _("Fast edges with Ctrl") then
        assert(not box, "duplicate edge scroll switch")
        box = widget
        assert(x + widget:getWidth() <= 400 and y + widget:getHeight() < 312)
      end
      return widget
    end
    function menu:addHalfButton(text, key, x, y, cb)
      buttons[key] = cb
      return half(self, text, key, x, y, cb)
    end
    function menu:run() end
    function menu:stop() end
    return menu
  end

  RunPreferencesMenu()
  if not SetFastEdgeScroll then
    assert(not box)
    buttons.o()
    print("EDGE_LEGACY_OK")
  else
    assert(box and box:isMarked() and GetFastEdgeScroll())
    local drag = GetMouseScrollSpeedControl()
    box:setMarked(false)
    buttons.escape()
    assert(GetFastEdgeScroll() and wc2.preferences.EnableFastEdgeScrolling)
    RunPreferencesMenu()
    assert(box:isMarked())
    box:setMarked(false)
    buttons.o()
    assert(not GetFastEdgeScroll())
    assert(wc2.preferences.EnableFastEdgeScrolling == false)
    assert(GetMouseScrollSpeedControl() == drag)
    RunPreferencesMenu()
    assert(not box:isMarked())
    buttons.escape()
    print("EDGE_SETTING_OK")
  end
  Exit(0)
end
