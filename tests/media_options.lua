-- Run with the pack-aware engine and a temporary profile, with or without -H.
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
   InitGameSettings()
   local info = GetMediaPackInfo()
   local prefs = wc2.preferences
   local saves = 0
   SavePreferences = function() saves = saves + 1 end
   local draft = {textures = false, sounds = false, movies = false}
   local function controls()
      local menu = WarMenu()
      local buttons, checks = {}, {}
      local button, check = menu.addHalfButton, menu.addImageCheckBox
      function menu:addHalfButton(label, key, x, y, callback)
         buttons[key] = callback
         return button(self, label, key, x, y, callback)
      end
      function menu:addImageCheckBox(label, ...)
         local widget = check(self, label, ...)
         table.insert(checks, widget)
         return widget
      end
      function menu:stop() buttons.closed = true end
      AddMediaOptions(menu, 0, 0, draft)
      return buttons, checks
   end
   for _, name in ipairs({"textures", "sounds", "movies"}) do
      assert(info[name].count >= 0 and info[name].verified <= info[name].count)
      assert(not info[name].active)
   end
   local buttons, checks = controls()
   assert(#checks == 3)
   for i, name in ipairs({"textures", "sounds", "movies"}) do
      assert(checks[i]:isEnabled() == (info[name].count > 0))
      if checks[i]:isEnabled() then checks[i]:setMarked(true) end
   end
   buttons.escape()
   assert(buttons.closed and not draft.textures and not draft.sounds and not draft.movies)
   buttons, checks = controls()
   if checks[2]:isEnabled() then checks[2]:setMarked(true) end
   buttons.d()
   assert(buttons.closed and not draft.textures and not draft.movies)
   assert(draft.sounds == (info.sounds.count > 0))
   assert(not prefs.HDSounds and saves == 0 and not GetMediaPackInfo().sounds.active)
   -- Done commits only the dialog draft. The enclosing Video Options
   -- panel either discards it or saves it for the next game start.
   local function parent(accept)
      local menu, keys = WarMenu(), {}
      local add = menu.addHalfButton
      function menu:addHalfButton(label, key, x, y, action)
         keys[key] = action
         return add(self, label, key, x, y, action)
      end
      function menu:stop() keys.closed = true end
      AddDisplayOptions(menu, 0, 0, {{Video.Width, Video.Height}})
      local create = WarMenu
      WarMenu = function()
         local dialog = create()
         local child, options = {}, {}
         local half, box = dialog.addHalfButton, dialog.addImageCheckBox
         function dialog:addHalfButton(label, key, x, y, action)
            child[key] = action
            return half(self, label, key, x, y, action)
         end
         function dialog:addImageCheckBox(label, ...)
            local item = box(self, label, ...)
            table.insert(options, item)
            return item
         end
         function dialog:stop() child.closed = true end
         function dialog:run()
            assert(#options == 3)
            for _, item in ipairs(options) do
               if item:isEnabled() then item:setMarked(true) end
            end
            child.d()
            assert(child.closed and not prefs.HDSounds and saves == 0)
         end
         return dialog
      end
      keys.m()
      WarMenu = create
      keys[accept and "o" or "escape"]()
      assert(keys.closed)
   end
   parent(false)
   assert(saves == 0 and not prefs.HDTextures and not prefs.HDSounds and not prefs.HDMovies)
   parent(true)
   assert(saves == 1)
   assert(prefs.HDTextures == (info.textures.count > 0))
   assert(prefs.HDSounds == (info.sounds.count > 0))
   assert(prefs.HDMovies == (info.movies.count > 0))
   local live = GetMediaPackInfo()
   assert(not live.textures.active and not live.sounds.active and not live.movies.active)
   print("MEDIA_OPTIONS_PASSED", info.textures.count, info.sounds.count, info.movies.count)
   Exit(0)
end
