function RunSaveGame(name, menu)
  if (SaveGame(name) == -1) then
    local confirm = WarGameMenu(panel(3))
    confirm:resize(300,120)
    confirm:addLabel(_("Cannot save game to file:"), 300 / 2, 11)
    confirm:addLabel(name, 300 / 2, 31)
    confirm:addHalfButton("~!OK", "o", 1 * (300 / 3), 120 - 16 - 27, function() confirm:stop() end)
    confirm:run(false)
  else
    UI.StatusLine:Set(_("Saved game to: ") .. name)
    menu:stop()
  end
end

function RunConfirmErase(name, menu)
  local confirm = WarGameMenu(panel(3))

  confirm:resize(300,120)

  confirm:addLabel(name, 300 / 2, 11)
  confirm:addLabel(_("File exists, are you sure ?"), 300 / 2, 31)

  local yesBtn = confirm:addHalfButton(_("~!Yes"), "y", 1 * (300 / 3) - 90, 120 - 16 - 27,
    function()
        confirm:stop()
        RunSaveGame(name, menu)
  end)

  yesBtn:requestFocus()

  confirm:addHalfButton(_("~!No"), "n", 3 * (300 / 3) - 116, 120 - 16 - 27,
    function() confirm:stop() end)

  confirm:run(false)
end

function RunSaveMenu(isreturn)
  local menu = WarGameMenu(panel(3))
  menu:resize(384, 256)

  menu:addLabel(_("Save Game"), 384 / 2, 11)

  local t = menu:addTextInputField("game", (384 - 300 - 18) / 2, 11 + 36, 318)
  t:requestFocus()

  local browser = menu:addSaveBrowser((384 - 300 - 18) / 2, 11 + 36 + 22, 318, 126, true)
  local selectedName, selectedFile
  local function cb(s)
    selectedFile = browser:getSelectedItem()
    selectedName = string.match(selectedFile, "^(.*)%.sav%.gz$")
    if selectedName == "" then selectedName = selectedFile end
    t:setText(selectedName)
  end
  browser:setActionCallback(cb)

  local function saveFuncIntern(name, confirm)
     if not name or name == "" or string.sub(name, -1) == "/" then
        return
     end
     -- The engine adds .gz itself. Only strip it from a complete suffix.
     name = string.gsub(name, "%.sav%.gz$", ".sav")
     if not string.match(name, "%.sav$") then
        name = name .. ".sav"
     end
     -- replace invalid chars with underscore
     local t = {"\\", "/", ":", "*", "?", "\"", "<", ">", "|"}
     table.foreachi(t, function(k,v) name = string.gsub(name, v, "_") end)

     -- Prefix only the folder selected in the browser, after sanitizing the input.
     local exists = browser:exists(name .. ".gz")
     name = string.sub(browser.path, string.len(browser.origpath) + 1) .. name
     if confirm and exists then
        RunConfirmErase(name, menu)
     else
        RunSaveGame(name, menu)
     end
  end

  browser:setDoubleClickAction(function()
        -- no confirm
        saveFuncIntern(browser:getSelectedItem(), false)
  end)

  local function saveFunc()
    -- Reuse the original filename even if its stem itself ends in .sav.
    local text = t:getText()
    saveFuncIntern(text == selectedName and selectedFile or text, true)
  end

  t:setActionCallback(saveFunc)

  menu:addHalfButton(_("~!Save"), "s", (384 - 300 - 18) / 2, 256 - 16 - 27, saveFunc)

  menu:addHalfButton(_("Cancel (~<Esc~>)"), "escape", 384 - ((384 - 300 - 18) / 2) - 106, 256 - 16 - 27,
    function() menu:stop() end)
  if (isreturn == nil) then
	menu:run(false)
  else 
	return menu:run()
  end
end

