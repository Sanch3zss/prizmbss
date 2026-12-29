function Progression.HatchEgg(stats, list, beeName)
	local nextBee, beeNames, firstKey = pairs(list)
	local done = true
	if nextBee(beeNames, firstKey) ~= nil then
		done = nil
	end
	if done then
		Console.log("Hatching", beeName, "Bee at cell 1, 1")
		if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
			goTo(LocalPlayer.SpawnPos.Value.Position, "Hive")
			task.wait(0.5)
		end
		local beeName2 = if beeName == "Basic" then beeName else beeName .. "Bee"
		local eggsLeft, placed, honeycomb, discoveredBees, eggUses = Game:Event("ConstructHiveCellFromEgg", 1, 1, beeName2, 1, false)
		if not placed then
			Console.warn("Failed to hatch", beeName, "Bee Egg")
			error("return", 0)
			return
		end
		Game:CacheSet({ "Eggs", beeName2 }, eggsLeft)
		Game:CacheSet("Honeycomb", honeycomb)
		Game:CacheSet("DiscoveredBees", discoveredBees)
		Game:CacheSet({ "Totals", "EggUses" }, eggUses)
		stats.time = nil
		task.wait(0.25)
		error("return", 0)
	end
	local list2 = nil
	for i = 1, 10 do
		for i2 = 1, 5 do
			local entry = list["x" .. i2]
			if entry and (entry["y" .. i] or State.hive.Cells["C" .. i2 .. "," .. i].CellLocked.Value) then
				continue
			end
			local done = false
			for i3 = -1, 1, 2 do
				local entry2 = entry and entry["y" .. i + i3] or i2 < 5 and list["x" .. i2 + 1] and list["x" .. i2 + 1]["y" .. i]
				if entry2 or i2 > 1 and list["x" .. i2 - 1] and list["x" .. i2 - 1]["y" .. i] then
					done = true
				else
					continue
				end
				break
			end
			if not done then
				continue
			end
			list2 = { i2, i }
			break
		end
		if list2 then
			Console.log("Hatching", beeName, "Bee at cell", list2[1] .. ",", list2[2])
			if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
				goTo(LocalPlayer.SpawnPos.Value.Position, "Hive")
				task.wait(0.5)
			end
			local beeName2 = if beeName == "Basic" then beeName else beeName .. "Bee"
			local eggsLeft, placed, honeycomb, discoveredBees, eggUses = Game:Event("ConstructHiveCellFromEgg", list2[1], list2[2], beeName2, 1, false)
			if placed then
				Game:CacheSet({ "Eggs", beeName2 }, eggsLeft)
				Game:CacheSet("Honeycomb", honeycomb)
				Game:CacheSet("DiscoveredBees", discoveredBees)
				Game:CacheSet({ "Totals", "EggUses" }, eggUses)
				secureCall(Game.GateManager)
				local bees = State.bees
				setupHive()
				updateFields(true)
				if bees < 15 and State.bees >= 15 then
					Controls.bestbluefield.Set("Pine Tree Forest")
					Controls.bestredfield.Set("Rose Field")
				elseif bees < 5 and State.bees >= 5 then
					Controls.bestbluefield.Set("Bamboo Field")
					Controls.bestredfield.Set("Strawberry Field")
					Controls.bestwhitefield.Set("Spider Field")
				end
				stats.time = nil
				task.wait(0.25)
			else
				Console.warn("Failed to hatch", beeName, "Bee Egg")
			end
			error("return", 0)
		end
	end
end
