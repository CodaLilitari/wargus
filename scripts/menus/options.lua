--       _________ __                 __
--      /   _____//  |_____________ _/  |______     ____  __ __  ______
--      \_____  \\   __\_  __ \__  \\   __\__  \   / ___\|  |  \/  ___/
--      /        \|  |  |  | \// __ \|  |  / __ \_/ /_/  >  |  /\___ \
--     /_______  /|__|  |__|  (____  /__| (____  /\___  /|____//____  >
--             \/                  \/          \//_____/            \/
--  ______________________                           ______________________
--                        T H E   W A R   B E G I N S
--         Stratagus - A free fantasy real time strategy game engine
--
--      options.lua - Define the menu for options.
--
--      (c) Copyright 2006-2016 by Jimmy Salmon, Pali Rohár, Kyran Jackson and cybermind
--
--      This program is free software; you can redistribute it and/or modify
--      it under the terms of the GNU General Public License as published by
--      the Free Software Foundation; either version 2 of the License, or
--      (at your option) any later version.
--
--      This program is distributed in the hope that it will be useful,
--      but WITHOUT ANY WARRANTY; without even the implied warranty of
--      MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
--      GNU General Public License for more details.
--
--      You should have received a copy of the GNU General Public License
--      along with this program; if not, write to the Free Software
--      Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
--

function AddSoundOptions(menu, offx, offy, centerx, bottom)
   -- Sliders and switches preview their changes immediately.
   local effectsEnabled, effectsVolume = IsEffectsEnabled(), GetEffectsVolume()
   local musicEnabled, musicVolume = IsMusicEnabled(), GetMusicVolume()
   local musicPlaying = IsMusicPlaying()
   local stereo = Preference.StereoSound
   local b

   b = menu:addLabel(_("Sound Options"), 128, 11, Fonts["game"])

   b = Label(_("Effects Volume"))
   b:setFont(CFont:Get("game"))
   b:adjustSize();
   menu:add(b, offx + 16, offy + 36 * 1)

   local soundslider = {}
   local soundsliderleftbutton = {}
   local soundsliderrightbutton = {}
   -- slider button to decrease slider value
   soundsliderleftbutton = menu:addImageLeftSliderButton("", nil, 21, offy + 36 * 1.5,
							 function() soundslider:setValue(soundslider:getValue() - 25.5); SetEffectsVolume(soundslider:getValue()) end)

   -- slider button to increase slider value
   soundsliderrightbutton = menu:addImageRightSliderButton("", nil, 213, offy + 36 * 1.5,
							   function() soundslider:setValue(soundslider:getValue() + 25.5); SetEffectsVolume(soundslider:getValue()) end)

   -- slider itself
   soundslider = menu:addImageSlider(0, 255, 172, 18, offx + 41, offy + 36 * 1.5, g_marker, g_slider,
				     function() SetEffectsVolume(soundslider:getValue()) end)

   -- set the value so the game saves it
   soundslider:setValue(GetEffectsVolume())

   b = Label("min")
   b:setFont(CFont:Get("small"))
   b:adjustSize();
   menu:addCentered(b, offx + 32, offy + 36 * 2 + 2)

   b = Label("max")
   b:setFont(CFont:Get("small"))
   b:adjustSize();
   menu:addCentered(b, offx + 224, offy + 36 * 2 + 2)

   menu:addLabel(_("Sound:"), 12, 176, Fonts["game"], false)
   menu:addLabel(_("On"), 60, 202, Fonts["game"], false)
   menu:addLabel(_("Off"), 60, 224, Fonts["game"], false)

   local effectscheckbox = {}
   effectscheckbox = menu:addImageRadioButton("", "effectscheckbox", 37, 200, offi, offi2, oni, oni2, function()
						 SetEffectsEnabled(true)
						 soundslider:setEnabled(true)
						 soundsliderrightbutton:setEnabled(true)
						 soundsliderleftbutton:setEnabled(true)
   end)
   effectscheckbox:setMarked(IsEffectsEnabled())

   effectscheckbox = menu:addImageRadioButton("", "effectscheckbox", 37, 222, offi, offi2, oni, oni2, function()
						 SetEffectsEnabled(false)
						 soundslider:setEnabled(false)
						 soundsliderrightbutton:setEnabled(false)
						 soundsliderleftbutton:setEnabled(false)
   end)
   if (IsEffectsEnabled() == true) then
      effectscheckbox:setMarked(false)
      soundslider:setEnabled(true)
      soundsliderrightbutton:setEnabled(true)
      soundsliderleftbutton:setEnabled(true)
   else
      effectscheckbox:setMarked(true)
      soundslider:setEnabled(false)
      soundsliderrightbutton:setEnabled(false)
      soundsliderleftbutton:setEnabled(false)
   end

   -- Leave room for a second checkbox only when the engine supports it.
   local hasQuietOption = Preference.QuietOffscreenSounds ~= nil
   local shift = hasQuietOption and 17 or 0
   b = Label(_("Music Volume"))
   b:setFont(CFont:Get("game"))
   b:adjustSize();
   menu:add(b, offx + 16, offy + 36 * 2.75 - shift)

   local musicslider = {}
   local musicsliderleftbutton = {}
   local musicsliderrightbutton = {}
   -- slider button to decrease slider value
   musicsliderleftbutton = menu:addImageLeftSliderButton("", nil, 21, offy + 36 * 3.25 - shift, function() musicslider:setValue(musicslider:getValue() - 25.5); SetMusicVolume(musicslider:getValue()) end)

   -- slider button to decrease slider value
   musicsliderrightbutton = menu:addImageRightSliderButton("", nil, 213, offy + 36 * 3.25 - shift, function() musicslider:setValue(musicslider:getValue() + 25.5); SetMusicVolume(musicslider:getValue()) end)

   -- slider itself
   musicslider = menu:addImageSlider(0, 255, 172, 18, offx + 41, offy + 36 * 3.25 - shift, g_marker, g_slider, function() SetMusicVolume(musicslider:getValue()) end)

   -- set the value so the game saves it
   musicslider:setValue(GetMusicVolume())

   b = Label("min")
   b:setFont(CFont:Get("small"))
   b:adjustSize();
   menu:addCentered(b, offx + 32, 137 - shift)

   b = Label("max")
   b:setFont(CFont:Get("small"))
   b:adjustSize();
   menu:addCentered(b, offx + 224, 137 - shift)

   local stereoSound = menu:addImageCheckBox(_("Stereo Sound"), offx + 16, offy + 36 * 4.25 - shift, offi, offi2, oni, oni2, function() end)
   stereoSound:setMarked(Preference.StereoSound)
   stereoSound:setActionCallback(
      function()
	 Preference.StereoSound = stereoSound:isMarked()
   end)

   local quiet
   if hasQuietOption then
      quiet = menu:addImageCheckBox(_("Quieter offscreen effects"), offx + 16, offy + 155,
                                    offi, offi2, oni, oni2)
      quiet:setMarked(Preference.QuietOffscreenSounds)
   end

   menu:addLabel(_("Music:"), 112, 176, Fonts["game"], false)
   menu:addLabel(_("On"), 160, 202, Fonts["game"], false)
   menu:addLabel(_("Off"), 160, 224, Fonts["game"], false)

   local musiccheckbox = {}
   musiccheckbox = menu:addImageRadioButton("", "musiccheckbox", 138, 200, offi, offi2, oni, oni2, function()
					       SetMusicEnabled(true)
					       musicslider:setEnabled(true)
					       musicsliderrightbutton:setEnabled(true)
					       musicsliderleftbutton:setEnabled(true)
					       MusicStopped()
   end)
   musiccheckbox:setMarked(IsMusicEnabled())

   musiccheckbox = menu:addImageRadioButton("", "musiccheckbox", 138, 222, offi, offi2, oni, oni2, function()
					       SetMusicEnabled(false)
					       musicslider:setEnabled(false)
					       musicsliderrightbutton:setEnabled(false)
					       musicsliderleftbutton:setEnabled(false)
   end)
   if (IsMusicEnabled() == true) then
      musiccheckbox:setMarked(false)
      musicslider:setEnabled(true)
      musicsliderrightbutton:setEnabled(true)
      musicsliderleftbutton:setEnabled(true)
   else
      musiccheckbox:setMarked(true)
      musicslider:setEnabled(false)
      musicsliderrightbutton:setEnabled(false)
      musicsliderleftbutton:setEnabled(false)
   end

   b = menu:addHalfButton("~!OK", "o", 16 + 12 + 106, 288 - 40,
			  function()
			     wc2.preferences.EffectsVolume = GetEffectsVolume()
			     wc2.preferences.EffectsEnabled = IsEffectsEnabled()
			     wc2.preferences.MusicVolume = GetMusicVolume()
			     wc2.preferences.MusicEnabled = IsMusicEnabled()
			     wc2.preferences.StereoSound = Preference.StereoSound
			     if quiet then
			        Preference.QuietOffscreenSounds = quiet:isMarked()
			        wc2.preferences.QuietOffscreenSounds = quiet:isMarked()
			     end
			     SavePreferences()
			     menu:stop()
   end)

   b = menu:addHalfButton(_("Cancel (~<Esc~>)"), "escape", 16, 288 - 40, function()
      SetEffectsEnabled(effectsEnabled)
      SetEffectsVolume(effectsVolume)
      SetMusicVolume(musicVolume)
      Preference.StereoSound = stereo
      if IsMusicEnabled() ~= musicEnabled then
         SetMusicEnabled(musicEnabled)
         if musicEnabled and musicPlaying then MusicStopped() end
      end
      menu:stop()
   end)
end

function RunGameSoundOptionsMenu()
   local menu = WarGameMenu(panel(1))
   menu:resize(256, 288)

   AddSoundOptions(menu, 0, 0, 256/2 - 192/2, 256)

   if GameCycle > 0 then
      menu:run(false)
   else
      menu:run()
   end
end

function RunPreferencesMenu()
   local menu = WarGameMenu(panel(5), 400, 352)
   menu:resize(400, 352)
   menu:addLabel(_("Preferences"), 400 / 2, 11, Fonts["large"], true)
   
   local row = 2;
   local showHotkeys = menu:addImageCheckBox(_("Show Hotkeys"), 10, 10 + 18 * row,  offi, offi2, oni, oni2,
					     function()
   end)
   showHotkeys:setMarked(UI.ButtonPanel.ShowCommandKey)
   showHotkeys:setActionCallback(
      function()
	 UI.ButtonPanel.ShowCommandKey = showHotkeys:isMarked()
   end)
   row = row + 1;
   
   local grabMouse = menu:addImageCheckBox(_("Grab Mouse"), 10, 10 + 18 * row, offi, offi2, oni, oni2, function()end)
   grabMouse:setMarked(GetGrabMouse())
   grabMouse:setActionCallback(
      function()
	 SetGrabMouse(grabMouse:isMarked())
   end)
   row = row + 1;

   local showDamage = menu:addImageCheckBox(_("~!*Show damage"), 10, 10 + 18 * row, offi, offi2, oni, oni2, function() end)
   showDamage:setActionCallback(
      function()
	 if showDamage:isMarked() == true then
	    SetDamageMissile("missile-hit")
	 else
	    SetDamageMissile(nil)
	 end
   end)
   showDamage:setMarked(wc2.preferences.ShowDamage)
   row = row + 1;

   local showButtonPopups = menu:addImageCheckBox(_("~!*Show button popups"), 10, 10 + 18 * row, offi, offi2, oni, oni2,
						  function()
   end)
   showButtonPopups:setMarked(wc2.preferences.ShowButtonPopups)
   row = row + 1;

   local mineNotifications = menu:addImageCheckBox(_("Mine notifications"), 10, 10 + 18 * row,  offi, offi2, oni, oni2, function() end)
   mineNotifications:setActionCallback(
      function()
	 Preference.MineNotifications = mineNotifications:isMarked()
   end)
   mineNotifications:setMarked(Preference.MineNotifications)
   row = row + 1;

   local showOrders = menu:addImageCheckBox(_("Show orders"), 10, 10 + 18 * row,  offi, offi2, oni, oni2, function() end)
   showOrders:setActionCallback(
      function()
	 if showOrders:isMarked() == true then
	    Preference.ShowOrders = 1
	 else
	    Preference.ShowOrders = 0
	 end
   end)
   if Preference.ShowOrders > 0 then
      showOrders:setMarked(true)
   else
      showOrders:setMarked(false)
   end
   row = row + 1;

   local useFancyBuildings = menu:addImageCheckBox(_("Mirrored buildings"), 10, 10 + 18 * row,  offi, offi2, oni, oni2, function() end)
   useFancyBuildings:setActionCallback(
      function()
	 SetFancyBuildings(useFancyBuildings:isMarked())
   end)
   useFancyBuildings:setMarked(wc2.preferences.UseFancyBuildings)
   row = row + 1;

   local showMessages = menu:addImageCheckBox(_("Show messages"), 10, 10 + 18 * row,  offi, offi2, oni, oni2, function() end)
   showMessages:setActionCallback(
      function()
	 Preference.ShowMessages = showMessages:isMarked()
   end)
   showMessages:setMarked(wc2.preferences.ShowMessages)
   row = row + 1;

   local pauseOnLeave = menu:addImageCheckBox(_("Pause on leave"), 10, 10 + 18 * row, offi, offi2, oni, oni2, function() end)
   pauseOnLeave:setActionCallback(
      function()
	 Preference.PauseOnLeave = pauseOnLeave:isMarked()
   end)
   pauseOnLeave:setMarked(wc2.preferences.PauseOnLeave)
   row = row + 1;

   local enhancedEffects = menu:addImageCheckBox(_("~!*Enhanced effects"), 10, 10 + 18 * row, offi, offi2, oni, oni2, function() end)
   enhancedEffects:setMarked(wc2.preferences.EnhancedEffects)
   row = row + 1;

   local deselectInMine = menu:addImageCheckBox(_("Deselect in mines"), 10, 10 + 18 * row, offi, offi2, oni, oni2, function() end)
   deselectInMine:setActionCallback(
      function()
	 Preference.DeselectInMine = deselectInMine:isMarked()
   end)
   deselectInMine:setMarked(wc2.preferences.DeselectInMine)
   row = row + 1;

   local fogOfWar
   if (not IsNetworkGame()) then
      fogOfWar = menu:addImageCheckBox(_("Fog of War"), 10, 10 + 18 * row, offi, offi2, oni, oni2, function() end)
      fogOfWar:setActionCallback(
	 function()
	    SetFogOfWar(fogOfWar:isMarked())
      end)
      fogOfWar:setMarked(wc2.preferences.FogOfWar)
      row = row + 1;
   end

   local simplifiedAutoTargeting
   if (not IsNetworkGame()) then
      simplifiedAutoTargeting = menu:addImageCheckBox(_("Simplified auto targ."),  10, 10 + 18 * row, offi, offi2, oni, oni2, function() end)
      simplifiedAutoTargeting:setMarked(Preference.SimplifiedAutoTargeting)
      simplifiedAutoTargeting:setActionCallback(
	      function()
	         Preference.SimplifiedAutoTargeting = simplifiedAutoTargeting:isMarked()
            -- EnableSimplifiedAutoTargeting(simplifiedAutoTargeting:isMarked())
      end)
      row = row + 1;
   end

   local useFancyShadows = menu:addImageCheckBox(_("~!*Animated shadows"), 10, 10 + 18 * row,  offi, offi2, oni, oni2, function() end)
   useFancyShadows:setActionCallback(
      function()
	 Preference.UseFancyShadows = useFancyShadows:isMarked()
         wc2.preferences.UseFancyShadows = useFancyShadows:isMarked()
         SavePreferences()
   end)
   useFancyShadows:setMarked(wc2.preferences.UseFancyShadows)
   row = row + 1;

   local selectionStyleList = {"rectangle", "alpha-rectangle", "circle", "alpha-circle", "corners", "ellipse"}
   local selectionStyleList1 = {_("rectangle"), _("alpha-rectangle"), _("circle"), _("alpha-circle"), _("corners"), _("ellipse")}
   menu:addLabel(_("Selection style:"), 225, 28 + 19 * 0, Fonts["game"], false)
   local selectionStyle = menu:addDropDown(selectionStyleList1, 225, 28 + 19 * 1, function(dd) end)
   selectionStyle:setSelected(tableindex(selectionStyleList, wc2.preferences.SelectionStyle) - 1)
   selectionStyle:setActionCallback(function()
      local selection = selectionStyleList[selectionStyle:getSelected() + 1]
      if selection == "ellipse" then
	      SetSelectionStyle(selection, 0.4)
      else
         SetSelectionStyle(selection)
      end
   end)
   selectionStyle:setSize(120, 16)

   local viewportModeList = {_("single"), _("horizontal 1 + 1"), _("horizontal 1 + 2"), _("vertical 1 + 1"), _("quad")}
   menu:addLabel(_("Viewport mode:"), 225, 28 + 19 * 2, Fonts["game"], false)
   local viewportMode = menu:addDropDown(viewportModeList, 225, 28 + 19 * 3, function(dd) end)
   viewportMode:setSelected(wc2.preferences.ViewportMode)
   viewportMode:setActionCallback(
      function()
	 SetNewViewportMode(viewportMode:getSelected())
   end)
   viewportMode:setSize(120, 16)

   if GetShaderNames then
      local shaderNames = GetShaderNames()
      if #shaderNames > 0 then
         menu:addLabel(_("Shader:"), 225, 28 + 19 * 4, Fonts["game"], false)
         local shaderName = menu:addDropDown(shaderNames, 225, 28 + 19 * 5, function(dd) end)
         local function getCurrentShaderIndex()
            local currentShader = GetShader()
            for idx,name in pairs(shaderNames) do
               if name == currentShader then
                  return idx
               end
            end
         end
         shaderName:setSelected(getCurrentShaderIndex() - 1)
         shaderName:setActionCallback(function()
               local newShader = shaderNames[shaderName:getSelected() + 1];
               if SetShader(newShader) then
                  Preference.VideoShader = newShader
                  wc2.preferences.VideoShader = newShader
                  SavePreferences()
               end
         end)
         shaderName:setSize(120, 16)
      end
   end

   local fogOfWarTypes    = {"tiled", "enhanced", "fast"}
   local fogOfWarTypeList = {_("tiled"), _("enhanced"), _("fast")}
   menu:addLabel(_("Fog of War type:"),  225, 28 + 19 * 6 + 5, Fonts["game"], false)
   local fogOfWarType = menu:addDropDown(fogOfWarTypeList, 225, 28 + 19 * 7 + 5, function(dd) end)
   fogOfWarType:setSelected(GetFogOfWarType())
   fogOfWarType:setActionCallback(
      function()
         SetFogOfWarType(fogOfWarTypes[fogOfWarType:getSelected() + 1])
   end)
   fogOfWarType:setSize(120, 16)
   
   local fowBilinear = menu:addImageCheckBox(_("Bilinear fog"), 225, 28 + 19 * 8 + 10, offi, offi2, oni, oni2, function()end)
   fowBilinear:setMarked(GetIsFogOfWarBilinear())
   fowBilinear:setActionCallback(
      function()
         SetFogOfWarBilinear(fowBilinear:isMarked())
   end)
   
   local hwCursor = menu:addImageCheckBox(_("Hardware cursor"), 225, 28 + 19 * 9 + 10, offi, offi2, oni, oni2, function()end)
   hwCursor:setMarked(wc2.preferences.HardwareCursor)
   hwCursor:setActionCallback(
      function()
         wc2.preferences.HardwareCursor = hwCursor:isMarked()
         Preference.HardwareCursor = hwCursor:isMarked()
         SavePreferences()
   end)

   local fastEdgeScroll
   if SetFastEdgeScroll and GetFastEdgeScroll then
      fastEdgeScroll = menu:addImageCheckBox(_("Fast edges with Ctrl"), 225, 28 + 19 * 10 + 10,
                                             offi, offi2, oni, oni2, function() end)
      fastEdgeScroll:setMarked(GetFastEdgeScroll())
   end

   menu:addLabel(_("~!* - requires restart"), 10, 10 + 18 * 16, Fonts["game"], false)

   menu:addHalfButton("~!OK", "o", 230, 352 - 40,
		      function()
			 wc2.preferences.GrabMouse = GetGrabMouse()
			 wc2.preferences.ShowCommandKey = UI.ButtonPanel.ShowCommandKey
			 wc2.preferences.MineNotifications = Preference.MineNotifications
			 wc2.preferences.ShowDamage = showDamage:isMarked()
			 wc2.preferences.ShowButtonPopups = showButtonPopups:isMarked()
			 wc2.preferences.UseFancyBuildings = useFancyBuildings:isMarked()
			 wc2.preferences.ShowMessages = Preference.ShowMessages
			 wc2.preferences.PauseOnLeave = Preference.PauseOnLeave
			 wc2.preferences.EnhancedEffects = enhancedEffects:isMarked()
			 wc2.preferences.DeselectInMine = Preference.DeselectInMine
			 wc2.preferences.SimplifiedAutoTargeting = Preference.SimplifiedAutoTargeting
          wc2.preferences.FogOfWarType = fogOfWarTypes[fogOfWarType:getSelected() + 1]
          wc2.preferences.FogOfWarBilinear = fowBilinear:isMarked()
          if fastEdgeScroll then
             wc2.preferences.EnableFastEdgeScrolling = fastEdgeScroll:isMarked()
             SetFastEdgeScroll(wc2.preferences.EnableFastEdgeScrolling)
          end
          
			 if (not IsNetworkGame()) then
			    wc2.preferences.FogOfWar = fogOfWar:isMarked()
			 end
			 if Preference.ShowOrders > 0 then
			    wc2.preferences.ShowOrders = true
			 else
			    wc2.preferences.ShowOrders = false
			 end
			 wc2.preferences.SelectionStyle = selectionStyleList[selectionStyle:getSelected() + 1]
			 wc2.preferences.ViewportMode = viewportMode:getSelected()
			 SavePreferences()
			 menu:stop(1)
   end)

   menu:addHalfButton(_("Cancel (~<Esc~>)"), "escape", 64, 352 - 40,
		      function()
			 menu:stop()
   end)
   if GameCycle > 0 then
      menu:run(false)
   else
      menu:run()
   end
end

function RunDebugMenu()
   local menu = WarGameMenu(panel(5))
   menu:resize(352, 352)
   menu:addLabel(_("Debug"), 352 / 2, 11, Fonts["large"], true)
   
   local showGrid = menu:addImageCheckBox(_("Show map grid"), 10, 10 + 19 * 2,  offi, offi2, oni, oni2, function() end)
   showGrid:setMarked(GetIsMapGridEnabled())
   showGrid:setActionCallback(
      function()
         SetEnableMapGrid(showGrid:isMarked())
   end)

   local highlightPassability = menu:addImageCheckBox(_("Show passability"), 200, 10 + 19 * 2,  offi, offi2, oni, oni2, function() end)
   highlightPassability:setMarked(GetIsPassabilityHighlighted())
   highlightPassability:setActionCallback(
      function()
         SetHighlightPassability(highlightPassability:isMarked())
   end)

   -- Declared here because could be upadated by the fog of war type change
   local fieldOfViewType

   local fogOfWarTypes    = {"tiled", "enhanced", "fast"}
   local fogOfWarTypeList = {_("tiled"), _("enhanced"), _("fast")}
   menu:addLabel(_("Fog of War type:"), 10, 28 + 19 * 3, Fonts["game"], false)
   local fogOfWarType = menu:addDropDown(fogOfWarTypeList, 10, 28 + 19 * 4, function(dd) end)
   fogOfWarType:setSelected(GetFogOfWarType())
   fogOfWarType:setActionCallback(
      function()
         SetFogOfWarType(fogOfWarTypes[fogOfWarType:getSelected() + 1])
         fieldOfViewType:setSelected(GetFieldOfViewType())
   end)
   fogOfWarType:setSize(130, 16)
   
   local fowBilinear = menu:addImageCheckBox(_("Bilinear interp."), 200, 28 + 19 * 4, offi, offi2, oni, oni2, function()end)
   fowBilinear:setMarked(GetIsFogOfWarBilinear())
   fowBilinear:setActionCallback(
      function()
         SetFogOfWarBilinear(fowBilinear:isMarked())
   end)
   


   -- if IsNetworkGame() and we are host - send according cmd to clients
   local fieldOfViewTypes    = {"shadow-casting", "simple-radial"}
   local fieldOfViewTypeList = {_("shadow-casting"), _("radial")} 
   menu:addLabel(_("Field of View type:"), 10, 28 + 19 * 6, Fonts["game"], false)
   fieldOfViewType = menu:addDropDown(fieldOfViewTypeList, 10, 28 + 19 * 7, function(dd) end) -- declared earlier
   fieldOfViewType:setSelected(GetFieldOfViewType())
   fieldOfViewType:setActionCallback(
      function()
         SetFieldOfViewType(fieldOfViewTypes[fieldOfViewType:getSelected() + 1])
         fogOfWarType:setSelected(GetFogOfWarType())
   end)
   fieldOfViewType:setSize(130, 16)
   
   menu:addLabel(_("Enable opacity for:"), 200, 28 + 19 * 6, Fonts["game"], false)
   local opaqueFores = menu:addImageCheckBox(_("Forest"), 200, 28 + 19 * 7,  offi, offi2, oni, oni2, function() end)
   opaqueFores:setMarked(GetIsOpaqueFor("forest"))
   opaqueFores:setActionCallback(
      function()
         if opaqueFores:isMarked() then
            SetOpaqueFor("forest")
         else 
            RemoveOpaqueFor("forest")
         end
   end)
   local opaqueFores = menu:addImageCheckBox(_("Rocks"), 200, 28 + 19 * 8,  offi, offi2, oni, oni2, function() end)
   opaqueFores:setMarked(GetIsOpaqueFor("rock"))
   opaqueFores:setActionCallback(
      function()
         if opaqueFores:isMarked() then
            SetOpaqueFor("rock")
         else 
            RemoveOpaqueFor("rock")
         end
   end)
   local opaqueFores = menu:addImageCheckBox(_("Walls"), 200, 28 + 19 * 9,  offi, offi2, oni, oni2, function() end)
   opaqueFores:setMarked(GetIsOpaqueFor("wall"))
   opaqueFores:setActionCallback(
      function()
         if opaqueFores:isMarked() then
            SetOpaqueFor("wall")
         else 
            RemoveOpaqueFor("wall")
         end
   end)
  
   local enableWalls = menu:addImageCheckBox(_("Enable walls"), 10, 28 + 19 * 10,  offi, offi2, oni, oni2, function() end)
   enableWalls:setMarked(GetIsWallsEnabledForSP())
   enableWalls:setActionCallback(
      function()
         SetEnableWallsForSP(enableWalls:isMarked())
   end)
  
   local simplifiedAutoTargeting = menu:addImageCheckBox(_("Simplified auto targ."),  10, 28 + 19 * 11, offi, offi2, oni, oni2, function() end)
   simplifiedAutoTargeting:setMarked(Preference.SimplifiedAutoTargeting)
   simplifiedAutoTargeting:setActionCallback(
      function()
         EnableSimplifiedAutoTargeting(simplifiedAutoTargeting:isMarked())
   end)


   menu:addHalfButton("~!OK", "o", 206, 352 - 40,
		      function()
               wc2.preferences.MapGrid = GetIsMapGridEnabled()
               -- Don't save other preferencies because it is just a debug menu
               SavePreferences()
               menu:stop(1)
   end)

   menu:addHalfButton(_("Cancel (~<Esc~>)"), "escape", 40, 352 - 40,
         function()
            menu:stop()
   end)
   if GameCycle > 0 then
      menu:run(false)
   else
      menu:run()
   end
end

function RunSpeedsMenu()
   local menu = WarGameMenu(panel(1))

   menu:addLabel(_("Speed Settings"), 128, 8, Fonts["game"])
   menu:addLabel(_("Game Speed"), 12, 44, Fonts["game"], false)

   local gamespeed = {}
   -- slider button to decrease slider value
   gamespeed = menu:addImageLeftSliderButton("", nil, 21, 60, function() gamespeed:setValue(gamespeed:getValue() - 5); SetGameSpeed(gamespeed:getValue()) end)

   -- slider button to decrease slider value
   gamespeed = menu:addImageRightSliderButton("", nil, 213, 60, function() gamespeed:setValue(gamespeed:getValue() + 5); SetGameSpeed(gamespeed:getValue()) end)

   -- slider itself
   gamespeed = menu:addImageSlider(15, 75, 172, 18, 41, 60, g_marker, g_slider, function() SetGameSpeed(gamespeed:getValue()) end)

   -- set the value so the game saves it
   gamespeed:setValue(GetGameSpeed())

   menu:addLabel(_("slow "), 22, 80, Fonts["small"], false)
   local l = Label(_("fast"))
   l:setFont(Fonts["small"])
   l:adjustSize()
   menu:add(l, 234 - l:getWidth(), 80)

   local function addScrollSpeed(label, y, getSpeed, setSpeed)
      menu:addLabel(label, 12, y, Fonts["game"], false)

      local slider
      local function apply()
         setSpeed(slider:getValue())
      end
      -- The engine stores scroll speeds as integers. Each click moves one step.
      local function step(delta)
         slider:setValue(slider:getValue() + delta)
         apply()
      end
      menu:addImageLeftSliderButton("", nil, 21, y + 16, function() step(-1) end)
      menu:addImageRightSliderButton("", nil, 213, y + 16, function() step(1) end)
      slider = menu:addImageSlider(1, 10, 172, 18, 41, y + 16, g_marker, g_slider, apply)
      slider:setValue(getSpeed())

      menu:addLabel(_("slow "), 22, y + 36, Fonts["small"], false)
      local fast = Label(_("fast"))
      fast:setFont(Fonts["small"])
      fast:adjustSize()
      menu:add(fast, 234 - fast:getWidth(), y + 36)
   end

   addScrollSpeed(_("Mouse Scroll Speed"), 112, GetMouseScrollSpeed, SetMouseScrollSpeed)
   addScrollSpeed(_("Key Scroll Speed"), 180, GetKeyScrollSpeed, SetKeyScrollSpeed)

   menu:addHalfButton("~!OK", "o", 16 + 12 + 106, 288 - 40,
		      function()
			 wc2.preferences.GameSpeed = GetGameSpeed()
			 wc2.preferences.MouseScrollSpeed = GetMouseScrollSpeed()
			 wc2.preferences.KeyScrollSpeed = GetKeyScrollSpeed()
			 SavePreferences()
			 menu:stop(1)
   end)

   menu:addHalfButton(_("Cancel (~<Esc~>)"), "escape", 16, 288 - 40,
		      function()
			 menu:stop()
   end)

   if GameCycle > 0 then
      menu:run(false)
   else
      menu:run()
   end
end

function SetVideoSize(width, height, keep_ratio, deferSave)
   if (Video:ResizeScreen(width, height) == false) then
      return
   end
   if keep_ratio then
     bckground:ResizeKeepRatio(Video.Width, Video.Height)
   else
     bckground:Resize(Video.Width, Video.Height)
   end
   backgroundWidget = ImageWidget(bckground)
   Load("scripts/ui.lua")
   wc2.preferences.VideoWidth = Video.Width
   wc2.preferences.VideoHeight = Video.Height
   wc2.preferences.KeepRatio = keep_ratio == true
   if not deferSave then SavePreferences() end
   return true
end

-- Each faction gets its own copy. Resizing a shared panel would change other menus.
local displayPanels = {}
local driverLabels = {
   direct3d11 = "Direct3D 11", direct3d12 = "Direct3D 12", vulkan = "Vulkan",
   opengl = "OpenGL", opengles2 = "OpenGL ES", metal = "Metal",
   software = _("Software"), gpu = "SDL GPU", auto = _("Automatic")
}

local function driverLabel(name)
   return driverLabels[name] or name
end

-- Keep these changes in the parent dialog until the player confirms it.
-- Replacing a live sheet or sample would leave cached objects out of sync.
local mediaPanels = {}
function AddMediaOptions(menu, x, y, draft)
   local pack = GetMediaPackInfo()
   local art = panel(5)
   if not mediaPanels[art] then
      local frame = CGraphic:ForceNew(art)
      frame:Load()
      frame:Resize(512, 344)
      mediaPanels[art] = frame
   end
   menu:add(ImageWidget(mediaPanels[art]), x, y)
   menu:addLabel(_("Local Media"), x + 256, y + 18)
   local function note(text, left, top)
      return menu:addLabel(text, x + left, y + top, Fonts["small"], false)
   end
   note(_("Choose your media for the next launch. Originals stay in place."), 32, 52)
   local function row(key, title, hint, top)
      local item = pack[key]
      local ready = item.count > 0
      local toggle = menu:addImageCheckBox(title, x + 32, y + top, offi, offi2, oni, oni2,
                                            function() end, draft[key])
      toggle:setEnabled(ready or draft[key])
      local state = item.active and _("On now") or _("Off now")
      note(ready and string.format(_("%d files   %s"), item.count, state) or _("Not installed"), 326, top + 6)
      note(hint, 54, top + 25)
      return toggle
   end
   local textures = row("textures", _("2x sprites and tiles"), _("Use a larger window to see the extra detail."), 80)
   local sounds = row("sounds", _("48 kHz effects and voices"), _("Preserve timing and pitch. Music stays unchanged."), 133)
   local movies = row("movies", _("2x cinematics"), _("Keep the original soundtrack and frame rate."), 186)
   if pack.skipped > 0 then
      note(string.format(_("Using originals for %d missing or changed files."), pack.skipped), 32, 249)
   elseif pack.textures.count + pack.sounds.count + pack.movies.count == 0 then
      note(_("Build packs/hd-v1 with stratagus-pack or select a folder with -H."), 32, 249)
   else
      note(_("Confirm Video Options with OK, then restart the game."), 32, 249)
   end
   menu:addHalfButton(_("Cancel (~<Esc~>)"), "escape", x + 80, y + 286, function() menu:stop() end)
   menu:addHalfButton(_("~!Done"), "d", x + 326, y + 286, function()
      draft.textures = textures:isMarked()
      draft.sounds = sounds:isMarked()
      draft.movies = movies:isMarked()
      menu:stop()
   end)
end

-- During a match offer only options that leave the current game window,
-- renderer and map viewport intact. Keep F9 assigned to diplomacy.
function AddBattlefieldPicture(menu)
   local initial = GetVideoPresentation()
   local filters = {"nearest", "pixelart", "linear"}
   local tones = {"original", "rich", "lift", "contrast"}
   menu:addLabel(_("Picture"), 128, 11)
   local status = menu:addLabel("", 128, 36, Fonts["small"])
   local function refresh(problem)
      local state = GetVideoPresentation()
      local scale = state.integerActive and _("Integer") or _("Fit")
      status:setCaption(problem or string.format("%s   %s   %d x %d", driverLabel(state.renderer),
                                                  scale, state.outputWidth, state.outputHeight))
      status:adjustSize()
      status:setPosition((256 - status:getWidth()) / 2, 36)
   end
   local function choices(top, labels, values, current)
      local box = menu:addDropDown(labels, 16, top, function() end)
      box:setSize(224, 18)
      for i, value in ipairs(values) do
         if value == current then box:setSelected(i - 1) end
      end
      return function() return values[box:getSelected() + 1] or values[1] end
   end
   local function toggle(title, y, initialValue)
      return menu:addImageCheckBox(title, 16, y, offi, offi2, oni, oni2, function() end, initialValue)
   end
   local filter = choices(56, {_("Classic pixels"), _("Crisp pixel art"), _("Smooth")}, filters, initial.filter)
   local tone = choices(84, {_("Original colors"), _("Rich colors"), _("Brighter shadows"), _("High contrast")},
                        tones, initial.tone)
   local integer = toggle(_("Integer scaling"), 113, initial.integer)
   local vsync = toggle(_("Vertical sync"), 139, initial.vsync)
   local lines = toggle(_("Scanlines at 2x or higher"), 165, initial.scanlines)
   local function preview()
      local ok = SetVideoPresentation(filter(), integer:isMarked(), vsync:isMarked(), initial.movieAspect,
                                      tone(), lines:isMarked())
      if ok then refresh() else refresh(_("Picture change failed")) end
      return ok
   end
   refresh()
   menu:addFullButton(_("~!Preview"), "p", 16, 202, preview)
   menu:addHalfButton(_("Cancel (~<Esc~>)"), "escape", 16, 245, function()
      SetVideoPresentation(initial.filter, initial.integer, initial.vsync, initial.movieAspect,
                           initial.tone, initial.scanlines)
      menu:stop()
   end)
   menu:addHalfButton("~!OK", "o", 134, 245, function()
      if not preview() then return end
      local prefs = wc2.preferences
      prefs.VideoFilter, prefs.VideoTone = filter(), tone()
      prefs.VideoIntegerScale, prefs.VideoVSync = integer:isMarked(), vsync:isMarked()
      prefs.VideoScanlines = lines:isMarked()
      SavePreferences()
      menu:stop()
   end)
end

function RunBattlefieldPicture()
   local menu = WarGameMenu(panel(1))
   -- Leave the rest of the battlefield visible while comparing settings.
   menu:setDrawMenusUnder(false)
   menu:setPosition(12, (Video.Height - 288) / 2)
   AddBattlefieldPicture(menu)
   menu:run(false)
end

-- Resolution and screen mode are committed on OK. Preview is reversible and
-- never replaces the renderer while there are live textures or a GL context.
function AddDisplayOptions(menu, x, y, dimensions)
   local prefs = wc2.preferences
   local original = GetVideoPresentation()
   local originalShader = GetShader and GetShader()
   local shaders = GetShaderNames and GetShaderNames() or {}
   local drivers = GetVideoRenderDrivers()
   table.insert(drivers, 1, "auto")
   local filters = {"nearest", "pixelart", "linear"}
   local tones = {"original", "rich", "lift", "contrast"}
   local driverNames = {}
   for i, name in ipairs(drivers) do driverNames[i] = driverLabel(name) end

   local art = panel(5)
   if not displayPanels[art] then
      local frame = CGraphic:ForceNew(art)
      frame:Load()
      frame:Resize(560, 416)
      displayPanels[art] = frame
   end
   menu:add(ImageWidget(displayPanels[art]), x, y)
   menu:addLabel(_("Video Options"), x + 280, y + 18)
   local function label(title, left, top, font)
      return menu:addLabel(title, x + left, y + top, font or Fonts["game"], false)
   end
   local function choice(left, top, choices, values, current)
      local widget = menu:addDropDown(choices, x + left, y + top, function() end)
      widget:setSize(232, 18)
      widget:setSelected(0)
      for i, value in ipairs(values) do
         if current == value then widget:setSelected(i - 1) end
      end
      return function() return values[widget:getSelected() + 1] or values[1] end
   end
   local function toggle(title, left, top, initial)
      return menu:addImageCheckBox(title, x + left, y + top, offi, offi2, oni, oni2,
                                   function() end, initial)
   end

   local status = label("", 32, 49, Fonts["small"])
   local function report(problem)
      local s = GetVideoPresentation()
      local scale = s.integerActive and _("Integer scale") or _("Fit")
      local sync = s.vsyncActive and _("VSync on") or _("VSync off")
      status:setCaption(problem or string.format("%s     %d x %d     %s     %s",
                        driverLabel(s.renderer), s.outputWidth, s.outputHeight, scale, sync))
      status:adjustSize()
   end
   report()
   label(_("Game resolution"), 32, 78)
   -- Pin the active size so custom command-line resolutions are selectable
   -- and visible on opening, even before the list knows its scroll height.
   local modes = {{Video.Width, Video.Height}}
   local labels = {Video.Width .. " x " .. Video.Height .. _(" (current)")}
   for _, mode in ipairs(dimensions) do
      if mode[1] ~= Video.Width or mode[2] ~= Video.Height then
         table.insert(modes, mode)
         table.insert(labels, mode[1] .. " x " .. mode[2])
      end
   end
   -- Leave room for the vertical scrollbar without forcing a horizontal one.
   local listHeight = SetPreferredWindowScale and 96 or 144
   local sizes = menu:addImageListBox(x + 32, y + 98, 210, listHeight, labels)
   sizes:setSize(232, listHeight)
   sizes:setSelected(0)
   sizes:setActionCallback(function() end)
   local windowScale
   if SetPreferredWindowScale then
      label(_("Window on next launch"), 32, 204)
      windowScale = choice(32, 222, {_("1x (game size)"), _("2x"), _("3x"), _("4x"), _("Largest whole size")},
                           {1, 2, 3, 4, 0}, original.windowScale)
   end
   label(_("Renderer on next launch"), 296, 72)
   local driver = choice(296, 90, driverNames, drivers, original.preferredRenderer)
   label(_("Scaling filter"), 296, 116)
   local filter = choice(296, 134, {_("Classic pixels"), _("Crisp pixel art"), _("Smooth")},
                         filters, original.filter)
   label(_("Color profile"), 296, 160)
   local tone = choice(296, 178, {_("Original colors"), _("Rich colors"), _("Brighter shadows"), _("High contrast")},
                       tones, original.tone)
   local shader
   if #shaders > 1 then
      label(_("OpenGL shader"), 296, 204)
      shader = choice(296, 222, shaders, shaders, originalShader)
   else
      label(_("Shaders require OpenGL"), 296, 218, Fonts["small"])
   end
   local fullscreen = toggle(_("Full Screen"), 32, 252, Video.FullScreen)
   local keepRatio = toggle(_("Keep menu aspect ratio"), 32, 277, prefs.KeepRatio)
   local aspect = toggle(_("Movie aspect correction"), 32, 302, original.movieAspect)
   local integer = toggle(_("Integer scaling"), 296, 252, original.integer)
   local vsync = toggle(_("Vertical sync"), 296, 277, original.vsync)
   local lines = toggle(_("Scanlines at 2x or higher"), 296, 302, original.scanlines)
   label(_("Preview tests the picture only. Integer scaling falls back to fit in small windows."),
         32, 334, Fonts["small"])

   local function restore()
      SetVideoPresentation(original.filter, original.integer, original.vsync, original.movieAspect,
                           original.tone, original.scanlines)
      if shader and GetShader() ~= originalShader then SetShader(originalShader) end
   end
   local function preview()
      if not SetVideoPresentation(filter(), integer:isMarked(), vsync:isMarked(), aspect:isMarked(),
                                  tone(), lines:isMarked())
         or (shader and GetShader() ~= shader() and not SetShader(shader())) then
         restore()
         report(_("Display change failed. Try another filter or shader."))
         return false
      end
      report()
      return true
   end
   local media
   if GetMediaPackInfo then
      media = {textures = prefs.HDTextures, sounds = prefs.HDSounds, movies = prefs.HDMovies}
      menu:addHalfButton(_("~!Media"), "m", x + 160, y + 360, function()
         local dialog = WarMenu()
         AddMediaOptions(dialog, (Video.Width - 512) / 2, (Video.Height - 344) / 2, media)
         dialog:run()
      end)
   end
   menu:addHalfButton(_("Cancel (~<Esc~>)"), "escape", x + (media and 30 or 62), y + 360, function()
      restore()
      menu:stop()
   end)
   menu:addHalfButton(_("~!Preview"), "p", x + (media and 292 or 227), y + 360, preview)
   menu:addHalfButton("~!OK", "o", x + (media and 424 or 392), y + 360, function()
      if not preview() then return end
      local mode = modes[sizes:getSelected() + 1] or modes[1]
      local resize = mode ~= modes[1] or keepRatio:isMarked() ~= prefs.KeepRatio
      if resize and not SetVideoSize(mode[1], mode[2], keepRatio:isMarked(), true) then
         restore()
         report(_("Could not apply the selected resolution."))
         return
      end
      if fullscreen:isMarked() ~= Video.FullScreen then ToggleFullScreen() end
      if shader then
         prefs.VideoShader = shader()
         Preference.VideoShader = shader()
      end
      if media then
         prefs.HDTextures = media.textures
         prefs.HDSounds = media.sounds
         prefs.HDMovies = media.movies
      end
      if windowScale then
         prefs.VideoWindowScale = windowScale()
         SetPreferredWindowScale(prefs.VideoWindowScale)
      end
      SetPreferredRenderer(driver())
      prefs.VideoRenderer = driver()
      prefs.VideoFilter = filter()
      prefs.VideoTone = tone()
      prefs.VideoScanlines = lines:isMarked()
      prefs.VideoIntegerScale = integer:isMarked()
      prefs.VideoMovieAspect = aspect:isMarked()
      prefs.VideoVSync = vsync:isMarked()
      prefs.VideoFullScreen = Video.FullScreen
      SavePreferences()
      menu:stop()
   end)
end

function BuildVideoOptionsMenu()
   local menu = WarMenu()
   local offx = (Video.Width - 352) / 2
   local offy = (Video.Height - 352) / 2
   local checkTexture
   local b

   local videoDimensions = {
      {640, 480},
      {800, 480},
      {720, 480},
      {720, 576},
      {800, 600},
      {1024, 600},
      {1024, 768},
      {1152, 864},
      {1280, 720},
      {1280, 768},
      {1280, 800},
      {1280, 960},
      {1280, 1024},
      {1360, 768},
      {1366, 768},
      {1440, 900},
      {1400, 1050},
      {1600, 900},
      {1600, 1200},
      {1600, 1280},
      {1680, 1050},
      {1920, 1080},
      {1920, 1200},
      {1920, 1440},
      {2560, 1600}
   }
   if GetVideoPresentation and GetVideoRenderDrivers and SetPreferredRenderer then
      for _, mode in ipairs({{854, 480}, {960, 540}, {960, 720}, {2560, 1080}, {2560, 1440},
                             {3440, 1440}, {3840, 2160}}) do
         table.insert(videoDimensions, mode)
      end
      table.sort(videoDimensions, function(a, b)
         return a[1] < b[1] or (a[1] == b[1] and a[2] < b[2])
      end)
      AddDisplayOptions(menu, (Video.Width - 560) / 2, (Video.Height - 416) / 2, videoDimensions)
      return menu:run()
   end
   local videoModes = {}
   for _, resolution in ipairs(videoDimensions) do
      table.insert(videoModes, resolution)
      if 3 * resolution[1] ~= 4 * resolution[2] then
         table.insert(videoModes, {resolution[1], resolution[2], true})
      end
   end

   local vlist = {}
   for i=1,table.getn(videoModes) do
      vlist[i] = tostring(videoModes[i][1]) .. " x " .. tostring(videoModes[i][2]) .. ((videoModes[i][3] and (" (Keep ratio)")) or "")
   end

   menu:addLabel(wargus.Name .. " V" .. wargus.Version .. ", " .. wargus.Copyright, ((Video.Width - 640) / 2 + 320), (Video.Height - 90) + 18*4, Fonts["small"]) -- Copyright information.

   menu:addLabel(_("Video Options"), offx + 176, offy + 1 + 26*-2)
   menu:addLabel(_("Video Resolution"), offx + 16, offy + 34 , Fonts["game"], false)

   videoList = menu:addImageListBox(offx + 16, offy + 50, 200, 7 * 26, vlist)

   local function cb(s)
      local i = videoList:getSelected() + 1
      SetVideoSize(videoModes[i][1], videoModes[i][2], videoModes[i][3])
      menu:stop(1)
   end
   videoList:setActionCallback(cb)

   b = menu:addImageCheckBox(_("Full Screen"), offx + 17, offy + 55 + 26*7 + 14, offi, offi2, oni, oni2,
			     function()
				ToggleFullScreen()
				wc2.preferences.VideoFullScreen = Video.FullScreen
				SavePreferences()
				menu:stop(1)
   end)
   b:setMarked(Video.FullScreen)

   menu:addHalfButton("~!OK", "o", offx + 123, offy + 55 + 26*11 + 14, function() menu:stop() end)

   return menu:run()
end

function RunConfirmRestart(menu)
   local confirm = WarGameMenu(panel(4))
   confirm:resize(288, 128)

   local mes = MultiLineLabel(_("You need to restart game to apply changes, restart now?"))
   mes:setFont(Fonts["game"])
   mes:setAlignment(MultiLineLabel.CENTER)
   mes:setVerticalAlignment(MultiLineLabel.TOP)
   mes:setLineWidth(250)
   mes:setWidth(288)
   mes:setHeight(48)
   mes:setBackgroundColor(dark)
   confirm:add(mes, 0, 25)

   confirm:addHalfButton(_("~!Yes"), "y", 1 * (300 / 3) - 90, 120 - 16 - 27,
			 function()
			    confirm:stop()
			    menu:stop()
			    RestartStratagus()
   end)

   confirm:addHalfButton(_("~!No"), "n", 3 * (300 / 3) - 130, 120 - 16 - 27,
			 function() confirm:stop() end)

   return confirm:run()
end

function RunLanguageMenu()
   local menu = WarGameMenu(panel(5))
   menu:resize(352, 352)
   local b
   local languageList

   local langlist = {}
   if (LanguageTable ~= nil) then
      for i=1,table.getn(LanguageTable)/3 do
	 langlist[i]=tostring(LanguageTable[(i-1)*3+1])
      end
   end

   menu:addLabel(_("Language Options"), 176, 10)

   menu:addLabel(_("Available languages:"), 16, 34, Fonts["game"], false)
   languageList = menu:addImageListBox(16, 50, 300, math.max(250, 8*(table.getn(LanguageTable)/3+1)), langlist)

   menu:addHalfButton("~!OK", "o", 40, 320, function()
			 if (languageList:getSelected() >= 0) then
			    wc2.preferences.StratagusTranslation = LanguageTable[languageList:getSelected()*3 + 2]
			    wc2.preferences.GameTranslation = LanguageTable[languageList:getSelected()*3 + 3]
			    SetTranslationsFiles(wc2.preferences.StratagusTranslation, wc2.preferences.GameTranslation)
			    SavePreferences()
			    RunConfirmRestart(menu)
			 end
			 menu:stop()
   end)

   menu:addHalfButton(_("Cancel (~<Esc~>)"), "escape", 206, 320, function()
			 menu:stop()
   end)

   if GameCycle > 0 then
      menu:run(false)
   else
      menu:run()
   end
end


function RunVideoOptionsMenu()
   local continue = 1
   while (continue == 1) do
      continue = BuildVideoOptionsMenu()
   end
end

function RunGameOptionsMenu()
   local menu = WarGameMenu(panel(1))

   menu:addLabel(_("Game Options"), 128, 11)
   menu:addFullButton(_("Speeds (~<F6~>)"), "f6", 16, 40 + 36*0,
		      function() RunSpeedsMenu() end)
   menu:addFullButton(_("Sound (~<F7~>)"), "f7", 16, 40 + 36*1,
		      function() RunGameSoundOptionsMenu() end)
   menu:addFullButton(_("Preferences (~<F8~>)"), "f8", 16, 40 + 36*2,
		      function() RunPreferencesMenu() end)
   if (GameCycle > 0) then
      menu:addFullButton(_("Diplomacy (~<F9~>)"), "f9", 16, 40 + 36*3,
         function() RunDiplomacyMenu() end)
      if GetVideoPresentation and SetVideoPresentation then
         menu:addHalfButton(_("~!Picture"), "p", 16, 40 + 36*4, RunBattlefieldPicture)
         if IsDebugEnabled then
            menu:addHalfButton(_("~<D~>ebug"), "d", 134, 40 + 36*4, function() RunDebugMenu() end)
         end
      elseif IsDebugEnabled then
         menu:addFullButton(_("~<D~>ebug"), "d", 16, 40 + 36*4,
            function() RunDebugMenu() end)
      end
   else
      menu:addFullButton(_("Video (~<F9~>)"), "f9", 16, 40 + 36*3,
			 function() RunVideoOptionsMenu() end)
      menu:addFullButton(_("Language"), "f13", 16, 40 + 36*4,
			 function() RunLanguageMenu() end)
   end
   menu:addFullButton(_("Previous (~<Esc~>)"), "escape", 128 - (224 / 2), 288 - 40,
		      function() menu:stop() end)
   if (GameCycle > 0) then
      menu:run(false)
   else
      menu:run()
   end
end

function RunOptionsSubMenu()
   wargus.playlist = { wargus.MusicFile("Orc Briefing") }
   SetDefaultRaceView()
 
   if not (IsMusicPlaying()) then
     PlayMusic(wargus.MusicFile("Orc Briefing"))
   end
 
   local menu = WarMenu()
   local offx = (Video.Width - 640) / 2
   local offy = (Video.Height - 480) / 2
   
   menu:addLabel(wargus.Name .. _(" V") .. wargus.Version .. ", " .. wargus.Copyright, offx + 320, (Video.Height - 90) + 18*4, Fonts["small"])
   
   menu:addLabel(_("~<Game Options~>"), offx + 640/2, offy + 104 + 10)
   menu:addFullButton(_("Speeds (~<F6~>)"), "f6", offx + 208, offy + 104 + 36*1,
     function() RunSpeedsMenu() end)
   menu:addFullButton(_("Sound (~<F7~>)"), "f7", offx + 208, offy + 104 + 36*2,
                      function() RunGameSoundOptionsMenu(); end)
   menu:addFullButton(_("Preferences (~<F8~>)"), "f8", offx + 208, offy + 104 + 36*3,
     function() RunPreferencesMenu(); end)
   menu:addFullButton(_("Video (~<F9~>)"), "f9", offx + 208, offy + 104 + 36*4,
     function() RunVideoOptionsMenu(); menu:stop(1); RunOptionsSubMenu() end)
   menu:addFullButton(_("Language"), "f13", offx + 208, offy + 104 + 36*5,
     function() RunLanguageMenu();  end)
    
   menu:addFullButton(_("Previous (~<Esc~>)"), "escape", offx + 208, offy + 104 + 36*7,
     function() menu:stop() end)
 
   return menu:run()
 end
