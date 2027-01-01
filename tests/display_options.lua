-- Run with the SDL3 build and an isolated profile.
-- stratagus -d <data> -u <temporary-directory> -g -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

-- Use the actual game widgets and replace only the modal loop.
local function controls(inGame)
   local menu = inGame and WarGameMenu(panel(1)) or WarMenu()
   local buttons, checks, lists = {}, {}, {}
   local button, check, drop = menu.addHalfButton, menu.addImageCheckBox, menu.addDropDown
   local full = menu.addFullButton
   function menu:addFullButton(label, key, x, y, callback)
      buttons[key] = callback
      return full(self, label, key, x, y, callback)
   end
   function menu:addHalfButton(label, key, x, y, callback)
      buttons[key] = callback
      return button(self, label, key, x, y, callback)
   end
   function menu:addImageCheckBox(label, ...)
      local widget = check(self, label, ...)
      checks[label] = widget
      return widget
   end
   function menu:addDropDown(list, x, y, callback)
      local widget = drop(self, list, x, y, callback)
      lists[list[1]] = widget
      return widget
   end
   function menu:stop() buttons.closed = true end
   if inGame then AddBattlefieldPicture(menu) else AddDisplayOptions(menu, 0, 0, {{Video.Width, Video.Height}}) end
   return buttons, checks, lists
end

CustomStartup = function()
   InitGameSettings()
   local saves = 0
   SavePreferences = function() saves = saves + 1 end
   local prefs = wc2.preferences
   local start = GetVideoPresentation()
   assert(start.filter == "nearest" and not start.integer)
   assert(not SetVideoPresentation("bad", true, false, true))
   assert(not SetVideoPresentation("nearest", true, true, true, "bad", true))
   assert(not SetPreferredRenderer("missing-driver"))
   assert(start.windowScale == 1)
   assert(not SetPreferredWindowScale(-1) and not SetPreferredWindowScale(5))
   assert(not SetPreferredWindowScale(1.5) and not SetPreferredWindowScale("invalid"))
   assert(GetVideoPresentation().windowScale == 1)
   assert(GetVideoPresentation().preferredRenderer == start.preferredRenderer)
   assert(#GetVideoRenderDrivers() > 0)
   local buttons, checks, lists = controls()
   lists[_("1x (game size)")]:setSelected(2)
   lists[_("Classic pixels")]:setSelected(2)
   checks[_("Integer scaling")]:setMarked(true)
   checks[_("Vertical sync")]:setMarked(false)
   checks[_("Movie aspect correction")]:setMarked(true)
   lists[_("Original colors")]:setSelected(2)
   checks[_("Scanlines at 2x or higher")]:setMarked(true)
   buttons.p()
   local preview = GetVideoPresentation()
   assert(preview.filter == "linear" and preview.integer)
   assert(preview.movieAspect and not preview.vsync)
   assert(preview.tone == "lift" and preview.scanlines)
   assert(not buttons.closed and saves == 0)
   assert(prefs.VideoFilter == "nearest" and not prefs.VideoIntegerScale)
   buttons.escape()
   assert(buttons.closed and saves == 0)
   local restored = GetVideoPresentation()
   assert(restored.filter == start.filter and restored.integer == start.integer)
   assert(restored.vsync == start.vsync and restored.movieAspect == start.movieAspect)
   assert(restored.windowScale == 1 and prefs.VideoWindowScale == 1)
   assert(restored.tone == start.tone and restored.scanlines == start.scanlines)

   buttons, checks, lists = controls()
   lists[_("Classic pixels")]:setSelected(1)
   lists[_("Automatic")]:setSelected(1)
   lists[_("1x (game size)")]:setSelected(1)
   checks[_("Integer scaling")]:setMarked(true)
   lists[_("Original colors")]:setSelected(1)
   checks[_("Scanlines at 2x or higher")]:setMarked(true)
   buttons.o()
   assert(buttons.closed and saves == 1)
   local committed = GetVideoPresentation()
   assert(committed.filter == "pixelart" and committed.integer)
   assert(committed.renderer == start.renderer)
   assert(committed.windowScale == 2 and prefs.VideoWindowScale == 2)
   assert(committed.outputWidth == start.outputWidth and committed.outputHeight == start.outputHeight)
   assert(committed.tone == "rich" and committed.scanlines)
   assert(prefs.VideoTone == "rich" and prefs.VideoScanlines)
   assert(prefs.VideoRenderer == GetVideoRenderDrivers()[1])
   assert(prefs.VideoFilter == committed.filter and prefs.VideoIntegerScale)
   -- The small in-match panel must not recreate the renderer or move
   -- the viewport, and cancel must return to the current settings.
   local w, h = Video.Width, Video.Height
   local match, boxes, picks = controls(true)
   picks[_("Classic pixels")]:setSelected(0)
   picks[_("Original colors")]:setSelected(3)
   boxes[_("Scanlines at 2x or higher")]:setMarked(false)
   match.p()
   assert(GetVideoPresentation().tone == "contrast" and not GetVideoPresentation().scanlines)
   assert(saves == 1 and prefs.VideoTone == "rich")
   match.escape()
   assert(match.closed and saves == 1 and GetVideoPresentation().tone == "rich")
   assert(Video.Width == w and Video.Height == h and GetVideoPresentation().renderer == start.renderer)
   match, boxes, picks = controls(true)
   picks[_("Original colors")]:setSelected(2)
   match.o()
   assert(match.closed and saves == 2 and prefs.VideoTone == "lift")
   assert(GetVideoPresentation().preferredRenderer == committed.preferredRenderer)
   print("DISPLAY_OPTIONS_PASSED")
   Exit(0)
end
