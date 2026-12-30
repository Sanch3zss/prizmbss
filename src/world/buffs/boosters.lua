-- Sanch3zss

local function getActiveFieldBoosts()
	local boosts = {}
	for _, zoneName in pairs(fieldByIcon) do
		local tile = Game.BuffTile and secureCall(Game.BuffTile, zoneName .. " Boost")
		if tile then
			local dur = tonumber(tile.TimerDur) or 900
			local start = tonumber(tile.TimerStart) or 0
			local left = dur - (os.time() - start)
			if left > 0 then
				local pct = math.clamp(left / math.max(1, dur), 0, 1)
				local amt = tonumber(tile.Combo) or 1
				boosts[zoneName] = { amount = amt, percent = pct }
			end
		end
	end
	for fieldName, field in pairs(Buffs.Fields) do
		if not boosts[fieldName] then
			local text = string.gsub(field.Text.Text, "x", "")
			boosts[fieldName] = { amount = tonumber(text) or 1, percent = field.Percent.Size.Y.Scale }
		end
	end
	return boosts
end

local function fieldTieWeight(name)
	if name == Settings.autofarm.field1 then
		return 10
	elseif name == Settings.autofarm.field2 then
		return 6
	elseif name == Settings.autofarm.field3 then
		return 5
	elseif name == "Pepper Patch" or name == "Coconut Field" or name == "Pine Tree Forest" then
		return 3
	elseif name == "Rose Field" then
		return 2
	elseif name == "Strawberry Field" then
		return 1
	end
	return 0
end

local function compareBoostEntries(left, right)
	local a = left.amount + (if left.wind then 0 else 10)
	local b = right.amount + (if right.wind then 0 else 10)
	if a ~= b then
		return a > b
	end
	local wa = fieldTieWeight(left.field)
	local wb = fieldTieWeight(right.field)
	if wa ~= wb then
		return wa > wb
	end
	return (left.percent or 0) > (right.percent or 0)
end

function rankFieldBoosts()
	local list = {}
	for fieldName, info in pairs(getActiveFieldBoosts()) do
		if (not Settings.boosters.fieldsblacklist or not Settings.boosters.fieldsblacklist[fieldName])
			and (fieldName ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab)) then
			table.insert(list, { field = fieldName, percent = info.percent, amount = info.amount })
		end
	end
	table.sort(list, compareBoostEntries)
	local item = list[1]
	local wanted = Settings.boosters.wanted or 1
	if item then
		return item, math.max(0, wanted - item.amount)
	end
	return nil, wanted
end

local function canGlitterField(field)
	local g = Cache.Materials.glitter
	if not g or g.field ~= field then
		return true
	end
	return os.time() - g.time > 905
end

local function canUseDice()
	local usedice = Cache.Materials.usedice
	return not usedice or os.time() - usedice > 2
end

local function useBoosterItem(itemName, targetField)
	if itemName == "Glitter" or itemName == "Loaded Dice" then
		setField(targetField)
		goToField()
	end
	Console.log("Using item:", itemName)
	if Inventory:Use(itemName) then
		if itemName == "Field Dice" then
			Cache.Materials.usedice = os.time()
			saveConfig(true)
		elseif itemName == "Loaded Dice" then
			Cache.Materials.usedice = os.time()
			Cache.Materials.loaded = os.time()
			saveConfig(true)
			task.wait(1)
		elseif itemName == "Glitter" then
			Cache.Materials.glitter = { field = targetField, time = os.time() }
			saveConfig(true)
			task.wait(1)
		end
		return true
	end
	return false
end

function useFieldBoosters(checkReached, force)
	if checkReached then
		for zoneName, info in pairs(getActiveFieldBoosts()) do
			if info.amount >= (Settings.boosters.wanted or 1)
				and (not Settings.boosters.fieldsblacklist or not Settings.boosters.fieldsblacklist[zoneName])
				and (zoneName ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab)) then
				return true
			end
		end
		return false
	end

	if force then
		local allowed = Settings.boosters.allowed
		if not allowed then
			return
		end
		local useLoaded = allowed["Loaded Dice"]
		local useDice = allowed["Field Dice"]
		local useGlitter = allowed.Glitter
		local fieldRanks, boosterRanks = rankFieldBoosts()

		if boosterRanks > 0 and allowed["Blue Field Booster"] and State.bluehq and not useFieldBoosters(true) then
			ToyUser:Do("Blue Field Booster")
			fieldRanks, boosterRanks = rankFieldBoosts()
		end
		if boosterRanks > 0 and allowed["Field Booster"] and State.bees >= 25 and not useFieldBoosters(true) then
			ToyUser:Do("Field Booster")
			fieldRanks, boosterRanks = rankFieldBoosts()
		end
		if boosterRanks > 0 and allowed["Red Field Booster"] and State.redhq and not useFieldBoosters(true) then
			ToyUser:Do("Red Field Booster")
			fieldRanks, boosterRanks = rankFieldBoosts()
		end

		if not (useLoaded or useDice or useGlitter) then
			return
		end

		local wanted = Settings.boosters.wanted or 1
		local loaded = Cache.Materials.loaded
		local targetField = (fieldRanks and fieldRanks.field) or Settings.autofarm.field1
		local curAmount = fieldRanks and fieldRanks.amount or 0
		local leftSec = fieldRanks and (fieldRanks.percent * 900) or 0

		if curAmount == 0 then
			if Settings.boosters.required then
				return
			end
			if useDice and canUseDice() and Inventory:Has({ ["Field Dice"] = 1 }, true) then
				useBoosterItem("Field Dice", targetField)
			elseif useLoaded and canUseDice() and (not loaded or os.time() - loaded > 120) and Inventory:Has({ ["Loaded Dice"] = 1 }, true) then
				useBoosterItem("Loaded Dice", targetField)
			elseif useGlitter and canGlitterField(targetField) and Inventory:Has({ Glitter = 1 }, true) then
				useBoosterItem("Glitter", targetField)
			end
			return
		end

		local glitterReady = useGlitter and canGlitterField(targetField) and Inventory:Has({ Glitter = 1 }, true)

		if glitterReady and leftSec <= 90 then
			useBoosterItem("Glitter", targetField)
			return
		end

		if useDice and canUseDice() and leftSec <= 120 and (not glitterReady) and Inventory:Has({ ["Field Dice"] = 1 }, true) then
			useBoosterItem("Field Dice", targetField)
			return
		end

		if useLoaded and curAmount < wanted and canUseDice() and (not loaded or os.time() - loaded > 120) and Inventory:Has({ ["Loaded Dice"] = 1 }, true) then
			useBoosterItem("Loaded Dice", targetField)
			return
		end

		if useDice and not useGlitter and not useLoaded and curAmount < wanted and canUseDice() and Inventory:Has({ ["Field Dice"] = 1 }, true) then
			useBoosterItem("Field Dice", targetField)
			return
		end
		return
	end

	local list = {}
	if Settings.toys.farmwinds then
		for key, wind in pairs(Buffs.Winds) do
			if not Settings.toys.windsblacklist or not Settings.toys.windsblacklist[key] then
				table.insert(list, { field = key, amount = wind, wind = true })
			end
		end
	end
	if Settings.boosters.enabled2 then
		for zoneName, info in pairs(getActiveFieldBoosts()) do
			if info.amount >= (Settings.boosters.min or 1)
				and (not Settings.boosters.fieldsblacklist or not Settings.boosters.fieldsblacklist[zoneName])
				and (zoneName ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab)) then
				table.insert(list, { field = zoneName, amount = info.amount, percent = info.percent })
			end
		end
	end
	table.sort(list, compareBoostEntries)
	local item = list[1]
	if item then
		setField(item.field)
	end
end

Prizm.useFieldBoosters = useFieldBoosters
