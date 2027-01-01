-- Run with stratagus -d <extracted-data> -u <fresh-profile> -c <this-file>.
-- Exercise the real land attack script without waiting for whole armies to train.
Load("scripts/stratagus.lua")
SetTitleScreens({})

CustomStartup = function()
  InitGameSettings()
  stratagus.gameData.AIState = {index = {}, loop_index = {}}
  local plan, waves
  AiLoop = function(steps, indices)
    if indices == stratagus.gameData.AIState.index then
      plan = steps
    else
      waves = steps
    end
    return true
  end
  AiLandAttack()
  assert(#plan == 186 and plan[186]() and #waves == 21, "changed saved AI step indices")

  local function check(race, upgraded)
    AiPlayer = function() return 1 end
    AiGetRace = function() return race end
    local hall, barracks = AiCityCenter(), AiBarracks()
    local standing = {[upgraded] = 1}
    GetPlayerData = function(player, field, kind)
      assert(player == 1 and field == "UnitTypesCount")
      return standing[kind] or 0
    end

    -- AiNeed adds a separate request. AiSet changes only the first one.
    local targets, extra = {}, {}
    AiNeed = function(kind)
      if targets[kind] then extra[kind] = (extra[kind] or 0) + 1
      else targets[kind] = 1 end
      return false
    end
    AiSet = function(kind, count)
      targets[kind] = count
      return false
    end
    local function expect(halls, production)
      assert((targets[hall] or 0) + (extra[hall] or 0) == halls, race .. " hall target")
      assert((targets[barracks] or 0) + (extra[barracks] or 0) == production, race .. " barracks target")
    end
    local function run(...)
      for _, index in ipairs({...}) do assert(not plan[index]()) end
    end

    run(2, 7)
    expect(1, 1)
    run(22)
    expect(1, 2)
    run(57, 58)
    expect(2, 2)
    standing[hall] = 1
    run(88, 100, 156, 157)
    expect(2, 3)
    for wave = 1, 12 do
      assert(not waves[2]())
      expect(2, 3)
    end
    standing[hall] = 0
    run(156, 157)
    expect(2, 2)
  end

  for _, race in ipairs({"human", "orc"}) do
    check(race, AiBetterCityCenter(race))
    check(race, AiBestCityCenter(race))
  end
  print("LAND_BUILD_ORDERS_OK")
  Exit(0)
end
