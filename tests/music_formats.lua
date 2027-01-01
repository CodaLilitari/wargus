-- Run against an extracted Wargus tree containing the scripts under test.
-- stratagus -d <data> -u <temporary-directory> -c <absolute-path-to-this-file>
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  local access = CanAccessFile
  local originalBNE, originalExtension = wargus.bne, wargus.music_extension
  local files = {}
  CanAccessFile = function(path) return files[path] == true end
  wargus.bne = true
  wargus.music_extension = ".wav"
  for _, side in ipairs({"Human", "Orc"}) do
    local battle = "music/" .. side .. " Battle "
    for i = 1, 5 do files[battle .. i .. ".mid"] = true end
    local list = wargus.BattlePlaylist(side)
    assert(#list == 5)
    for i = 1, 5 do assert(list[i] == battle .. i .. ".mid") end
    files[battle .. "1.ogg"] = true
    files[battle .. "2.wav"] = true
    files[battle .. "6.ogg"] = true
    list = wargus.BattlePlaylist(side)
    assert(#list == 6)
    assert(list[1] == battle .. "1.ogg" and list[2] == battle .. "2.wav")
    assert(list[6] == battle .. "6.ogg")
    wargus.bne = false
    assert(#wargus.BattlePlaylist(side) == 5)
    wargus.bne = true
  end
  files["music/Orc Briefing.mid"] = true
  files["music/Orc Briefing.ogg"] = true
  assert(wargus.MusicFile("Orc Briefing") == "music/Orc Briefing.ogg")
  wargus.music_extension = ".mid"
  assert(wargus.MusicFile("Orc Briefing") == "music/Orc Briefing.mid")
  CanAccessFile = access
  wargus.bne, wargus.music_extension = originalBNE, originalExtension
  print("MUSIC_FORMATS_OK")
  Exit(0)
end