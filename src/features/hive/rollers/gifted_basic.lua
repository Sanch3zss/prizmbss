function rollGiftedBasic()
	local done
	while not done and RunService.Heartbeat:Wait() do
		local ok, result = pcall(function()
			local number = tonumber(string.match(Settings.hive.bee, "(%d+),"))
			local number2 = tonumber(string.match(Settings.hive.bee, ",(%d+)"))
			local found = State.hive.Cells:FindFirstChild("C" .. Settings.hive.bee)
			if found and number and number2 then
				Game:Event("PlayerSettingsEvent", "RollToLegendary", false)
				Game:Event("PlayerSettingsEvent", "RollToMythic", false)
				Game:Event("PlayerSettingsEvent", "RollToMutation", false)
				Game:Event("PlayerSettingsEvent", "RollToGifted", false)
				if found.CellType.Value ~= "BasicBee" or not found:FindFirstChild("GiftedCell") then
					Inventory.time["Royal Jelly"] = nil
					Inventory.time["Basic Egg"] = nil
					local outcome
					while Inventory:Has({ ["Basic Egg"] = 1, ["Royal Jelly"] = 1 }) do
						if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
							goTo(LocalPlayer.SpawnPos.Value.Position, "Hive")
							task.wait(0.5)
						end
						local allowed = found.CellType.Value == "BasicBee" and "RoyalJelly" or "Basic"
						local eggsLeft, placed, honeycomb, discoveredBees, eggUses = Game:Event("ConstructHiveCellFromEgg", number, number2, allowed, 1, false)
						if placed then
							Game:CacheSet({ "Eggs", allowed }, eggsLeft)
							Game:CacheSet("Honeycomb", honeycomb)
							Game:CacheSet("DiscoveredBees", discoveredBees)
							Game:CacheSet({ "Totals", "EggUses" }, eggUses)
							task.wait(0.3)
							if found.CellType.Value ~= "BasicBee" or not found:FindFirstChild("GiftedCell") then
								continue
							end
							outcome = "gifted"
						else
							outcome = "failed"
						end
						break
					end
					if outcome == "failed" then
						Console.warn(found.CellType.Value == "BasicBee" and "Failed to use royal jelly" or "Failed to use basic egg")
					elseif outcome ~= "gifted" then
						if Inventory:Has({ ["Royal Jelly"] = 10 }) and LocalPlayer.CoreStats.Honey.Value > 10000000 then
							State.task = "Buying basic eggs"
							Console.log("Buying basic eggs")
							goTo(ShopPositions.BasicEggShop, "Basic Egg Shop")
							for i = 1, 10 do
								if LocalPlayer.CoreStats.Honey.Value < 10000000 then
									break
								end
								task.wait(0.25)
								Game:Event("ItemPackageEvent", "Purchase", { Type = "Basic", Category = "Eggs", Amount = 1 })
								Game:CacheUpdate()
							end
							return
						end
					end
				end
			else
				Controls["Auto Gifted Basic Bee"].Set(false)
				Gui.Notify("Auto Gifted Basic Bee", "No bee selected")
				Settings.hive.bee = false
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
