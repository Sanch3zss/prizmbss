local function matchesBeeRarity(beeName, rarities)
	for key in pairs(rarities) do
		if key == "Any Common" then
			if beeName == "BasicBee" then
				return true
			end
			continue
		end
		if key == "Any Rare" then
			if beeName == "BomberBee" or beeName == "BraveBee" or beeName == "BumbleBee" or beeName == "CoolBee"
				or beeName == "HastyBee" or beeName == "LookerBee" or beeName == "RadBee" or beeName == "RascalBee" or beeName == "StubbornBee" then
				return true
			end
		else
			if key ~= "Any Epic" then
				if key == "Any Legendary" then
					if beeName ~= "BabyBee" and beeName ~= "CarpenterBee" and beeName ~= "DemonBee" and beeName ~= "DiamondBee"
						and beeName ~= "LionBee" and beeName ~= "MusicBee" and beeName ~= "NinjaBee" and beeName ~= "ShyBee" then
						continue
					end
					return true
				end
				if key ~= "Any Mythic" or beeName ~= "BuoyantBee" and beeName ~= "FuzzyBee" and beeName ~= "PreciseBee" and beeName ~= "SpicyBee"
					and beeName ~= "TadpoleBee" and beeName ~= "VectorBee" then
					continue
				end
				return true
			end
			if beeName == "BubbleBee" or beeName == "BuckoBee" or beeName == "CommanderBee" or beeName == "DemoBee"
				or beeName == "ExhaustedBee" or beeName == "FireBee" or beeName == "FrostyBee" or beeName == "HoneyBee" or beeName == "RageBee" or beeName == "RileyBee" or beeName == "ShockedBee" then
				return true
			end
		end
	end
end

function rollRoyalJelly()
	local done
	while not done and RunService.Heartbeat:Wait() do
		local ok, result = pcall(function()
			local count = 0
			if Settings.hive.rjbeetypes then
				for key in pairs(Settings.hive.rjbeetypes) do
					count += 1
				end
			end
			if Settings.hive.rjrarity then
				for key in pairs(Settings.hive.rjrarity) do
					count += 1
				end
			end
			if count == 0 then
				Controls["Auto Royal Jelly"].Set(false)
				Gui.Notify("Auto Royal Jelly", "No bees or rarities selected")
			else
				local number = tonumber(string.match(Settings.hive.bee, "(%d+),"))
				local number2 = tonumber(string.match(Settings.hive.bee, ",(%d+)"))
				local found = State.hive.Cells:FindFirstChild("C" .. Settings.hive.bee)
				if not found or not number or not number2 then
					Controls["Auto Royal Jelly"].Set(false)
					Gui.Notify("Auto Royal Jelly", "No bee selected")
					Settings.hive.bee = false
					done = true
					return
				end

				local function isWantedBee()
					if Settings.hive.stoprjgifted and found:FindFirstChild("GiftedCell") then
						return true
					end
					for beeType in pairs(Settings.hive.rjbeetypes or {}) do
						if found.CellType.Value == beeType .. "Bee" then
							return true
						end
					end
					return Settings.hive.rjrarity and matchesBeeRarity(found.CellType.Value, Settings.hive.rjrarity)
				end

				if not isWantedBee() then
					Inventory.time["Royal Jelly"] = nil
					if Inventory:Has({ ["Royal Jelly"] = 1 }) then
						while Inventory:Has({ ["Royal Jelly"] = 1 }) do
							if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
								goTo(LocalPlayer.SpawnPos.Value.Position, "Hive")
								task.wait(0.5)
							end
							local eggsLeft, placed, honeycomb, discoveredBees, eggUses = Game:Event("ConstructHiveCellFromEgg", number, number2, "RoyalJelly", 1, false)
							if not placed then
								Console.warn("Failed to hatch bee")
								done = true
								return
							end
							Game:CacheSet({ "Eggs", "RoyalJelly" }, eggsLeft)
							Game:CacheSet("Honeycomb", honeycomb)
							Game:CacheSet("DiscoveredBees", discoveredBees)
							Game:CacheSet({ "Totals", "EggUses" }, eggUses)
							task.wait(0.3)
							if isWantedBee() then
								done = true
								return
							end
						end
						return
					end
				end
			end
			done = true
		end)
		if not ok and result ~= "return" then
			task.wait()
			Console.warn(result)
			task.wait(1)
		end
	end
end
