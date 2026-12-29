function rollMutations()
	local done
	while not done and RunService.Heartbeat:Wait() do
		local ok, result = pcall(function()
			local eggsLeft, honeycomb, discoveredBees, eggUses
			if Settings.hive.mutas3 then
				local count = 0
				for _, entry in pairs(Settings.hive.mutas3) do
					if entry[1] and entry[2] then
						count += 1
					end
				end
				if count == 0 then
					Controls["Auto Mutations"].Set(false)
					Gui.Notify("Auto Mutations", "No mutations selected")
					done = true
					return
				end
				if Settings.hive.feedtype == "Royal Jelly" then
					Game:Event("PlayerSettingsEvent", "RollToMutation", true)
				end
				if Settings.hive.feedtype == "Royal Jelly" then
					if not Settings.hive.beetypes then
						Controls["Auto Mutations"].Set(false)
						Gui.Notify("Auto Mutations", "No bees selected")
						done = true
						return
					end
					local count = 0
					for key in pairs(Settings.hive.beetypes) do
						count += 1
					end
					if count == 0 then
						Controls["Auto Mutations"].Set(false)
						Gui.Notify("Auto Mutations", "No bees selected")
						done = true
						return
					end
				end
				local number = tonumber(string.match(Settings.hive.bee, "(%d+),"))
				local number2 = tonumber(string.match(Settings.hive.bee, ",(%d+)"))
				local stats = Game:Cache("Honeycomb")
				if not number or not number2 then
					Controls["Auto Mutations"].Set(false)
					Gui.Notify("Auto Mutations", "No bee selected")
					Settings.hive.bee = false
					done = true
					return
				end
				if not stats["x" .. number] or not stats["x" .. number]["y" .. number2] then
					Controls["Auto Mutations"].Set(false)
					Console.warn("Hive data is nil")
					done = true
					return
				end
				Inventory.time.Neonberry = nil
				Inventory.time.Bitterberry = nil
				Inventory.time["Royal Jelly"] = nil
				local entry = stats["x" .. number]["y" .. number2]
				local inventory = Inventory
				local hasItems = Inventory.Has
				local list = {}
				list[Settings.hive.feedtype] = Settings.hive.feedtype == "Bitterberry" and Settings.hive.amount or 10
				if not hasItems(inventory, list) then
					Controls["Auto Mutations"].Set(false)
					Gui.Notify("Auto Mutations", "Not enough " .. Settings.hive.feedtype)
					done = true
					return
				end
				if entry.Mutas and (Settings.hive.feedtype == "Bitterberry" or Settings.hive.beetypes[entry.Type]) then
					local jump = false
					for key, muta in pairs(entry.Mutas) do
						local entry = Settings.hive.mutas3[key]
						if entry and entry[1] then
							local description = secureCall(Game.BeeMutations.Description, key, muta)
							local matches = string.find(description, "%", 1, true) ~= nil
							if matches and string.find(description, "%-%d") then
								if muta < 1 then
									muta = 1 - muta
								end
							elseif matches and muta > 1 then
								muta -= 1
							end
							if entry[2] > muta then
								continue
							end
							jump = true
						else
							continue
						end
						break
					end
					if jump then
						done = true
						return
					end
				end
				if entry.Radiation then
					local jump = false
					local jump2 = false
					while true do
						local inventory = Inventory
						local hasItems = Inventory.Has
						local list = {}
						list[Settings.hive.feedtype] = Settings.hive.feedtype == "Bitterberry" and Settings.hive.amount or 1
						if not hasItems(inventory, list) then
							Gui.Notify("Auto Mutations", "Not enough " .. Settings.hive.feedtype)
							break
						end
						if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
							goTo(LocalPlayer.SpawnPos.Value.Position, "Hive")
							task.wait(0.5)
						end
						if entry.Mutas and (Settings.hive.feedtype == "Bitterberry" or Settings.hive.beetypes[entry.Type]) then
							jump = false
							for key, muta in pairs(entry.Mutas) do
								local entry = Settings.hive.mutas3[key]
								if entry and entry[1] then
									local description = secureCall(Game.BeeMutations.Description, key, muta)
									local matches = string.find(description, "%", 1, true) ~= nil
									if matches and string.find(description, "%-%d") then
										if muta < 1 then
											muta = 1 - muta
										end
									elseif matches and muta > 1 then
										muta -= 1
									end
									if entry[2] > muta then
										continue
									end
									jump = true
								else
									continue
								end
								break
							end
							if jump then
								break
							end
						end
						if not entry.Radiation then
							if Settings.hive.neonberry and Inventory:Has({ Neonberry = 1 }) then
								jump2 = true
							end
							break
						end
						local text = string.gsub(Settings.hive.feedtype, " ", "")
						local eggsLeft, placed, honeycomb, discoveredBees, eggUses = Game:Event("ConstructHiveCellFromEgg", number, number2, text, Settings.hive.feedtype == "Bitterberry" and Settings.hive.amount or 1, false)
						if not placed then
							Console.warn("Failed to feed bee")
							break
						end
						Game:CacheSet({ "Eggs", text }, eggsLeft)
						Game:CacheSet("Honeycomb", honeycomb)
						Game:CacheSet("DiscoveredBees", discoveredBees)
						Game:CacheSet({ "Totals", "EggUses" }, eggUses)
						entry = honeycomb["x" .. number]["y" .. number2]
						task.wait(0.3)
					end
					if not jump2 then
						done = true
						return
					end
				elseif Settings.hive.neonberry then
					if not Inventory:Has({ Neonberry = 1 }) then
						Controls["Auto Mutations"].Set(false)
						Gui.Notify("Auto Mutations", "Bee is not radioactive and no neonberries")
						done = true
						return
					end
					if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
						goTo(LocalPlayer.SpawnPos.Value.Position, "Hive")
						task.wait(0.5)
					end
				else
					Controls["Auto Mutations"].Set(false)
					Gui.Notify("Auto Mutations", "Bee is not radioactive")
					done = true
					return
				end
				local placed
				eggsLeft, placed, honeycomb, discoveredBees, eggUses = Game:Event("ConstructHiveCellFromEgg", number, number2, "Neonberry", 1, false)
				if not placed then
					Console.warn("Failed to feed bee")
					done = true
					return
				end
			else
				Controls["Auto Mutations"].Set(false)
				Gui.Notify("Auto Mutations", "No mutations selected")
				done = true
				return
			end
			Game:CacheSet({ "Eggs", "Neonberry" }, eggsLeft)
			Game:CacheSet("Honeycomb", honeycomb)
			Game:CacheSet("DiscoveredBees", discoveredBees)
			Game:CacheSet({ "Totals", "EggUses" }, eggUses)
			task.wait(0.3)
		end)
		if not ok and result ~= "return" then
			task.wait()
			Console.warn(result)
			task.wait(1)
		end
	end
end
