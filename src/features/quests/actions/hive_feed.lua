function Quests.PlaceInHive(column, row, itemType, amount)
	if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
		goTo(LocalPlayer.SpawnPos.Value.Position, "Hive")
		task.wait(0.5)
	end
	local eggsLeft, placed, honeycomb, discoveredBees, eggUses = Game:Event("ConstructHiveCellFromEgg", tonumber(string.sub(column, 2)), tonumber(string.sub(row, 2)), itemType, amount, false)
	if placed then
		Game:CacheSet({ "Eggs", itemType }, eggsLeft)
		Game:CacheSet("Honeycomb", honeycomb)
		Game:CacheSet("DiscoveredBees", discoveredBees)
		Game:CacheSet({ "Totals", "EggUses" }, eggUses)
		task.wait(0.25)
		error("return", 0)
	end
end

function Quests.FeedBee(entry)
	local itemName = findInText(Quests.feeditems, entry.Description)
	local current, needed = Quests.GetTaskNumbers(entry)
	if not itemName or not current or not needed then
		return
	end
	itemName = questItemNames[itemName] or itemName
	local amount = needed - current
	if not Inventory:Has({ [itemName] = amount }) then
		return
	end
	local target = nil
	for column, cells in pairs(Game:Cache("Honeycomb")) do
		for row, bee in pairs(cells) do
			if not target or bee.Bond < target.bond then
				target = { column = column, row = row, bond = bee.Bond }
			end
		end
	end
	if target then
		Quests:Status("Auto Quest: Feeding x" .. amount, itemName, "to bee at", target.column, target.row)
		local itemType = string.gsub(itemName, " ", "")
		Quests.PlaceInHive(target.column, target.row, itemType, amount)
		Console.warn("Failed to feed bee")
		task.wait(1)
	end
end

function Quests.RollJelly(entry)
	local current, needed = Quests.GetTaskNumbers(entry)
	if not current or not needed then
		return
	end
	local blacklist = Settings.autoquest.rjbl or {}

	local function findBee()
		for column, cells in pairs(Game:Cache("Honeycomb")) do
			for row, bee in pairs(cells) do
				if starterBees[bee.Type] and not blacklist[bee.Type] and not table.find(bee.Traits, "Gifted") then
					return column, row
				end
			end
		end
	end

	local column, row = findBee()
	if column and Inventory:Has({ ["Royal Jelly"] = 1 }) then
		Quests:Status("Auto Quest: Using Royal Jelly on bee at", column, row)
		for _, setting in ipairs({ "RollToLegendary", "RollToMythic", "RollToMutation", "RollToGifted" }) do
			Game:Event("PlayerSettingsEvent", setting, false)
		end
		Quests.PlaceInHive(column, row, "RoyalJelly", 1)
		Console.warn("Failed to use royal jelly")
		task.wait(1)
	end
end
