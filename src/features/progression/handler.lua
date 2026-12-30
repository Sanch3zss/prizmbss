function Progression:Handle()
	local jump = false
	if self.time then
		local time = self.time
		if os.clock() - time < 3 then
			jump = true
		end
	end
	if not jump then
		self.time = os.clock()
		local stats = Game:Cache()
		local honeycomb = stats.Honeycomb
		local list = {}
		local route = Settings.toys.route or self.default
		local data = nil
		for _, entry in ipairs(route) do
			if entry.Type == "Bees" and type(entry.Data) == "number" then
				data = entry.Data
			else
				data = nil
				continue
			end
			break
		end
		local count = 0
		for key in pairs(honeycomb) do
			for key in pairs(honeycomb[key]) do
				count += 1
			end
		end
		if not data or count < data then
			local done = nil
			for i = 1, 5 do
				if not done then
					for i2 = 1, 10 do
						local cell = State.hive.Cells["C" .. i .. "," .. i2]
						if cell.CellLocked.Value or cell:FindFirstChild("Faceplate") then
							continue
						end
						done = true
						break
					end
				end
			end
			if State.bees >= 25 and (not stats.Totals.Purchases.HiveSlots or stats.Totals.Purchases.HiveSlots < 25) then
				local options = { Category = "HiveSlot", Amount = 1 }
				local amount = secureCall(Game.ItemPackages.GetCost, options, stats).Amount
				if Controls["Hive Slot"] then
					Gui.SetText(Controls["Hive Slot"], "Next hive slot: " .. shortNumber(amount))
				end
				if not done and amount <= LocalPlayer.CoreStats.Honey.Value and (not self.slotRetry or os.clock() >= self.slotRetry) then
					State.task = "Buying hive slot"
					Console.log("Purchasing hive slot")
					local reached = pcall(goTo, ShopPositions.Mountaintop, "Mountaintop")
					if reached then
						task.wait(0.25)
						if Game:Event("ItemPackageEvent", "Purchase", options) then
							self.slotRetry = nil
							self.time = nil
							Game:CacheUpdate()
							self:Handle()
							return
						end
					end
					self.slotRetry = os.clock() + 30
				end
			elseif State.bees >= 25 and Controls["Hive Slot"] then
				Gui.SetText(Controls["Hive Slot"], "Next hive slot: 0?")
			end
			if done then
				for _, entry in ipairs(Settings.toys.route or self.default) do
					if entry.Type == "Event Bee" then
						local list
						if type(entry.Data) == "table" then
							list = entry.Data or { entry.Data }
						else
							list = { entry.Data }
						end
						for _, entry in ipairs(list) do
							if Progression.event[entry] and stats.Eggs[entry .. "Bee"] == 1 then
								self:HatchEgg(honeycomb, entry)
							end
						end
					end
				end
				if Inventory:Has({ ["Basic Egg"] = 1 }) then
					self:HatchEgg(honeycomb, "Basic")
				else
					local options = { Category = "Eggs", Type = "Basic", Amount = 1 }
					if Game:CanBuy(stats, nil, options) then
						State.task = "Buying basic eggs"
						Console.log("Buying basic eggs")
						goTo(ShopPositions.BasicEggShop, "Basic Egg Shop")
						task.wait(0.25)
						if Game:Event("ItemPackageEvent", "Purchase", options) then
							self.time = nil
							Inventory.time["Basic Egg"] = nil
							Game:CacheUpdate()
							self:Handle()
							return
						end
					end
				end
			end
			for key in pairs(honeycomb) do
				for key2 in pairs(honeycomb[key]) do
					local entry = honeycomb[key][key2]
					if entry.Type ~= "Basic" then
						continue
					end
					local done = false
					for _, trait in ipairs(entry.Traits) do
						if trait == "Gifted" then
							done = true
						else
							continue
						end
						break
					end
					if done or not Inventory:Has({ ["Royal Jelly"] = 1 }) then
						continue
					end
					Console.log("Applying royal jelly to cell", key .. ",", key2)
					Game:Event("PlayerSettingsEvent", "RollToLegendary", false)
					Game:Event("PlayerSettingsEvent", "RollToMythic", false)
					Game:Event("PlayerSettingsEvent", "RollToMutation", false)
					Game:Event("PlayerSettingsEvent", "RollToGifted", false)
					if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
						goTo(LocalPlayer.SpawnPos.Value.Position, "Hive")
						task.wait(0.5)
					end
					local eggsLeft, placed, honeycomb2, discoveredBees, eggUses = Game:Event("ConstructHiveCellFromEgg", tonumber(string.sub(key, 2)), tonumber(string.sub(key2, 2)), "RoyalJelly", 1, false)
					if not placed then
						Console.warn("Failed to use royal jelly")
						task.wait(1)
						return
					end
					Game:CacheSet({ "Eggs", "RoyalJelly" }, eggsLeft)
					Game:CacheSet("Honeycomb", honeycomb2)
					Game:CacheSet("DiscoveredBees", discoveredBees)
					Game:CacheSet({ "Totals", "EggUses" }, eggUses)
					self.time = nil
					task.wait(0.25)
					error("return", 0)
				end
			end
		end
		local allowed = State.bees >= 15 and (stats.Badges and (stats.Badges.Goo and stats.Badges.Goo >= 2))
		local allowed2 = State.bees >= 15 and not workspace.Gates["Badge Build Gate"].Door.CanCollide
		local allowed3 = State.bees >= 15 and not workspace.Gates["Master Room Gate"].Door.CanCollide
		local allowed4 = State.bees >= 10 and not workspace.Gates["Dapper Shop"].Door.CanCollide
		for _, entry in ipairs(Settings.toys.route or self.default) do
			if entry.Type == "Present" and State.beesmas and stats.Eggs.Present > 0 then
				local list
				if type(entry.Data) == "table" then
					list = entry.Data or { entry.Data }
				else
					list = { entry.Data }
				end
				for _, placeName in ipairs(list) do
					local allowed = stats.Eggs.Present > 0
					if allowed then
						local matches = placeName == "Brown Bear" or placeName == "Black Bear" or placeName == "Mother Bear"
							or placeName == "Spirit Bear" and State.bees == 35 or placeName == "Onett" and State.bees >= 30
						if not matches then
							matches = if placeName == "Polar Bear" then State.bees >= 15 else placeName == "Honey Bee" and State.bees >= 15
						end
						allowed = matches or placeName == "Dapper Bear" and State.bees >= 10 and allowed4
							or placeName == "Riley Bee" and State.bees >= 15 and State.redhq or placeName == "Bucko Bee" and State.bluehq or placeName == "Science Bear" and State.bees >= 10 or placeName == "Panda Bear" and State.bees >= 5
					end
					if allowed then
						local done
						if placeName == "Robo Bear" or placeName == "Bucko Bee" or placeName == "Riley Bee" then
							done = true
							for _, entry in ipairs(stats.Quests.Completed) do
								if string.gsub(placeName, " ", "") .. "Xmas25" == entry then
									done = nil
								else
									continue
								end
								break
							end
						else
							done = nil
						end
						if done then
							continue
						end
						for _, flag in ipairs(stats.Flags) do
							if placeName .. "Xmas2025" == flag then
								done = true
							else
								continue
							end
							break
						end
						if done then
							continue
						end
						local dialog = gameFrames.Dialog
						local onettWithStickers = if placeName == "Onett" then workspace.NPCs:FindFirstChild("Onett With Stickers") or workspace.NPCs.Onett else workspace.NPCs[placeName]
						State.task = "Delivering Present"
						Console.log("Auto Progression: Delivering Present to", placeName)
						goTo(onettWithStickers.Platform.Position, placeName)
						Interface:pressActivateButton(nil, true)
						secureCall(Game.NPCs, LocalPlayer, onettWithStickers)
						local startTime = os.clock()
						while not dialog.Visible and os.clock() - startTime < 2 do
							RunService.Heartbeat:Wait()
						end
						if dialog.Visible then
							chooseDialogOption(dialog, true, true)
							task.wait(7)
							continue
						end
						Console.warn("Failed to open", placeName, "dialog")
						return
					end
				end
				continue
			end
			if entry.Type == "Field" then
				local entry2 = nil
				for i = #entry.Data, 1, -1 do
					entry2 = entry.Data[i]
					if not unlockedFields[entry2] then
						entry2 = nil
						continue
					end
					break
				end
				if entry2 and not State.progfield and Settings.autofarm.field1 ~= entry2 then
					State.progfield = true
					Settings.autofarm.field1 = entry2
					Controls.Field.SetValue(entry2)
					saveConfig()
				end
			elseif entry.Type == "Codes" and (game.PlaceId == 1537690962 and (not entry.Bees or State.bees >= entry.Bees)) then
				local list
				if type(entry.Data) == "table" then
					list = entry.Data or { entry.Data }
				else
					list = { entry.Data }
				end
				for _, text in ipairs(list) do
					if text ~= "777" then
						local done = nil
						if stats.Codes then
							done = nil
							for _, code in ipairs(stats.Codes) do
								if string.lower(code) == string.lower(text) then
									done = true
								else
									done = nil
									continue
								end
								break
							end
						end
						if entry.Group and not State.group then
							State.group = LocalPlayer:IsInGroup(3982592)
						end
						if not done and (not entry.Group or State.group) then
							Console.log("Redeeming code:", text)
							Game:Event("PromoCodeEvent", text)
							Game:CacheUpdate("Codes")
							task.wait(0.5)
						end
					end
				end
			elseif entry.Type == "Event Bee" then
				local list
				if type(entry.Data) == "table" then
					list = entry.Data
					if not list then
						list = { entry.Data }
					end
				else
					list = { entry.Data }
				end
				for _, entry in ipairs(list) do
					if stats.Totals.Purchases.Eggs[entry .. "Bee"] or stats.Totals.EggsReceived[entry .. "Bee"]
						or not Progression.event[entry] then
						continue
					end
					if entry == "Gummy" and (stats.Eggs.Gumdrops or 0) >= 2500
						or entry == "Vicious" and (stats.Eggs.Stinger or 0) >= 250 then
						local text = entry .. " Bee Claimer"
						local toy = workspace.Toys[text]
						local toysText, toyColor = secureCall(Game.ToysText, LocalPlayer, toy)
						if toysText and toyColor ~= "Red" then
							Console.log("Claiming", entry, "Bee")
							goTo(toy.Platform.Position, text)
							if Interface:pressActivateButton() then
								secureCall(Game.Toys, LocalPlayer, toy)
								local startTime = os.clock()
								local activateButton = gameFrames.ActivateButton
								while activateButton.BackgroundColor3 == Color3.fromRGB(50, 131, 255) and os.clock() - startTime < 2 do
									RunService.Heartbeat:Wait()
								end
							else
								Console.warn("Failed to activate", text)
							end
						end
						continue
					end
					if entry == "Gummy" or entry == "Vicious" then
						continue
					end
					local options = { Category = "Eggs", Type = entry .. "Bee", Amount = 1 }
					if not Game:CanBuy(stats, nil, options) then
						break
					end
					State.task = "Buying " .. entry .. " Bee Egg"
					Console.log("Buying", entry, "Bee Egg")
					goTo(ShopPositions.EventShop, "Event Egg Shop")
					task.wait(0.25)
					if Game:Event("ItemPackageEvent", "Purchase", options) then
						stats = Game:CacheUpdate()
					end
				end
			elseif entry.Type == "Purchase" and (not entry.Bees or State.bees >= entry.Bees) then
				local list2
				if type(entry.Data) == "table" then
					list2 = entry.Data or { entry.Data }
				else
					list2 = { entry.Data }
				end
				for i = #list2, 1, -1 do
					local entry2 = list2[i]
					local category = nil
					local item = nil
					for key, item2 in pairs(self.items) do
						for _, entry in ipairs(item2) do
							if entry == entry2 then
								if key == "tools" then
									category = "Collector"
								elseif key == "sprinklers" then
									category = "Sprinkler"
								elseif key == "gliders" then
									category = "Parachute"
								elseif key == "planters" then
									category = "Eggs"
								else
									category = "Accessory"
								end
								item = item2
								break
							end
						end
					end
					if not item then
						Console.warn("Unknown progression item:", entry2)
						Controls["Auto Progression"].Set(false)
						error("return", 0)
					end
					local find = table.find(item, entry2)
					local shopName = nil
					local find2, done
					if category == "Eggs" then
						find2 = nil
						for index, eggName in ipairs(item) do
							if stats.Totals.Purchases.Eggs[eggName] or stats.Totals.EggsReceived[eggName] then
								find2 = index
							end
						end
						done = nil
					else
						local allowed = category == "Accessory" and "Accessories" or category .. "s"
						find2 = nil
						done = nil
						for _, entry in ipairs(stats[allowed]) do
							local find = table.find(item, entry)
							if find and (not find2 or find2 < find) then
								find2 = find
							end
							if entry == "Petal Belt" then
								done = true
							end
						end
					end
					local allowed5
					if entry2 == "HydroponicPlanter" then
						shopName = "BlueHQ"
						allowed5 = (not find2 or find > find2) and (entry2 ~= "Petal Wand" or done)
					elseif entry2 == "PetalPlanter" then
						shopName = "Petal Shop"
						allowed5 = (not find2 or find > find2) and (entry2 ~= "Petal Wand" or done)
					else
						for _, shop in ipairs(workspace.Shops:GetChildren()) do
							for _, item in ipairs(shop.Items:GetChildren()) do
								if item.Name == entry2 then
									shopName = shop.Name
								else
									continue
								end
								break
							end
						end
						allowed5 = shopName and ((not find2 or find > find2) and (entry2 ~= "Petal Wand" or done))
					end
					local allowed6 = allowed5 and (shopName == "BasicShop" or shopName == "ProShop" and State.bees >= 10
						or shopName == "DiamondMaskShop" and State.bees >= 15 or shopName == "Mountaintop" and State.bees >= 25 or shopName == "Petal Shop" and State.bees >= 35 or shopName == "BlueHQ" and State.bluehq or shopName == "RedHQ" and State.redhq or shopName == "GummyBearShop" and allowed or shopName == "LavaShop" and Settings.vars.movement == "Tween" or shopName == "CoconutShop" and isMobReady(Spawners.CoconutCrab) or shopName == "DapperPlanterShop" and allowed4 or shopName == "BadgeBearersGuild" and allowed2 or shopName == "MasterRoomShop" and allowed3)
					if allowed6 then
						local options = { Type = entry2, Category = category }
						if category == "Eggs" then
							options.Amount = 1
						end
						local cost = secureCall(Game.ItemPackages.GetCost, options, stats)
						local honey = LocalPlayer.CoreStats.Honey.Value
						local item = cost[1]
						local allowed = not item
						local list2
						if item then
							list2 = allowed or cost
						else
							list2 = { cost }
						end
						local done = true
						for _, cost in ipairs(list2) do
							if cost.Category ~= "Honey" or honey >= cost.Amount then
								if cost.Category == "Honey" or secureCall(Game.ItemPackages.PlayerHas, cost, stats) then
									continue
								end
								done = false
								if category == "Sprinkler" then
									continue
								end
								done = false
								if not entry.Craft then
									continue
								end
								table.insert(list, { Cost = cost, Item = entry2, Tickets = entry.BlenderTickets })
							end
							done = false
						end
						local allowed2 = if category ~= "Sprinkler"
							or secureCall(Game.StatReqs, stats, { Type = "Earn Badges", Amount = 10, Tier = find }) then done and (category == "Eggs" or category == "Parachute"
							or secureCall(Game.ItemPackages.CanPurchase, options, stats)) else false
						if allowed2 then
							State.task = "Buying " .. entry2
							Console.log("Purchasing", entry2)
							local ok = nil
							for i = 1, 4 do
								if not ok then
									ok = pcall(function()
										if shopName == "GummyBearShop" then
											SpecialMoves["Glue Dispenser"](ShopPositions.GummyBearShop)
											return
										end
										goTo(ShopPositions[shopName == "MasterRoomShop" and "Ace" or shopName], shopName)
									end)
								end
							end
							if not ok then
								task.wait(1)
								error("return", 0)
							end
							if not State.disconnect and Settings.webhook.enabled and Settings.webhook.url ~= "" then
								Webhook.Send("Prizm Progression", "Purchasing " .. entry2 .. "\nTimestamp: <t:" .. os.time() .. ":R>")
							end
							task.wait(0.25)
							Game:Event("ItemPackageEvent", "Purchase", options)
							stats = Game:CacheUpdate()
							if shopName == "DapperPlanterShop" then
								Inventory.planters = nil
							end
							if category == "Collector" and Settings.autoquest.oldtool then
								Settings.autoquest.oldtool = entry2
								saveConfig()
							end
							if shopName == "GummyBearShop" then
								task.wait(0.5)
								getHumanoid().Health = 0
								LocalPlayer.CharacterAdded:Wait()
								task.wait(1)
							end
						elseif Controls["Next Item"] then
							Gui.SetText(Controls["Next Item"], "Next item: " .. entry2)
						end
					end
				end
			end
		end
		if allowed2 then
			if getCachedTime("Blender") and os.time() <= getCachedTime("Blender") then
				useBlender(nil, nil, nil, nil, true)
				return
			end
			for i = #list, 1, -1 do
				if getCachedTime("Blender") and os.time() < getCachedTime("Blender") then
					break
				end
				local entry = list[i]
				local typeValue = entry.Cost.Type
				if ShopPositions.blender[typeValue] then
					useBlender(typeValue, entry.Cost.Amount - (stats.Eggs[typeValue] or 0), entry.Tickets, entry.Item .. ":")
				elseif Settings.toys.progblender then
					Console.log("Auto Progression (" .. entry.Item .. "):", "Missing x" .. entry.Cost.Amount - (stats.Eggs[typeValue] or 0), typeValue)
				end
			end
		end
	end
end
