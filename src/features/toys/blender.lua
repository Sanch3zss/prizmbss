function useBlender(recipe, count, useTickets, prefix, nested)
	local stats = Game:Cache()
	local blenderState = stats.BlenderState
	local now
	if blenderState then
		local blender = secureCall(Game.Blender, blenderState.Recipe)
		local matches = stats.PlaytimeAtLoad
		local offlineProgressTime = stats.OfflineProgressTime or 0
		local jump = false
		local console
		while true do
			local matches2 = matches + offlineProgressTime
			local loadTime = stats.LoadTime
			local elapsed = matches2 + workspace:GetServerTimeNow() - loadTime
			local count = blenderState.Count
			local whole = math.floor(math.clamp((elapsed - blenderState.StartTime) / (blenderState.Count * blender.Time), 0, 1) * count)
			local count2 = blenderState.Count
			if count2 <= whole then
				console = Console
				matches = whole >= count2
				if matches then
					jump = true
				else
					offlineProgressTime = 0
					continue
				end
				break
			end
			break
		end
		if jump then
			console.log("Claiming x" .. blenderState.Count, blenderState.Recipe, "from Blender")
			goTo(workspace.Toys.Blender.Platform.Position, "Blender")
			Game:Event("BlenderCommand", "StopOrder")
			Game:CacheSet("BlenderState", nil)
			task.wait(1)
			error("return", 0)
			if not nested then
				local blender = secureCall(Game.Blender, recipe)
				local list = {}
				local list2 = {}
				for _, ingredient in ipairs(blender.Ingredients) do
					table.insert(list, {
						Category = ingredient.Category,
						Type = ingredient.Type,
						Amount = ingredient.Amount * count,
					})
				end
				for _, entry in ipairs(list) do
					if not secureCall(Game.ItemPackages.PlayerHas, entry, stats) then
						table.insert(list2, entry)
					end
				end
				local nextIngredient, ingredients, firstIndex = ipairs(list2)
				local packed = table.pack(nextIngredient(ingredients, firstIndex))
				if packed[1] ~= nil then
					local item = packed[2]
					if Settings.toys.progblender then
						State.task = "Crafting x" .. count .. " " .. recipe
						Console.log(prefix, "Crafting x" .. count, recipe)
						Console.log(prefix, "Missing x" .. item.Amount, item.Type)
					end
					if ShopPositions.blender[item.Type] then
						useBlender(item.Type, item.Amount, useTickets, prefix)
					end
					setCachedTime("Blender", os.time() + 15)
					return
				end
				State.task = "Crafting x" .. count .. " " .. recipe
				Console.log(prefix, "Crafting x" .. count, recipe)
				goTo(workspace.Toys.Blender.Platform.Position, "Blender")
				local order = Game:Event("BlenderCommand", "PlaceOrder", { Recipe = recipe, Count = count })
				if order then
					local time = blender.Time * count
					setCachedTime("Blender", os.time() + time)
					Game:CacheSet("BlenderState", order)
					if useTickets and Inventory:Has({ Ticket = count / blender.AutoCompletePerTicket }) then
						Game:Event("BlenderCommand", "SpeedUpOrder")
						return
					end
				end
			end
			return
		end
		local count2 = blenderState.Count * blender.Time
		local playtimeAtLoad = stats.PlaytimeAtLoad + (stats.OfflineProgressTime or 0)
		local loadTime = stats.LoadTime
		local elapsed = count2 - (playtimeAtLoad + workspace:GetServerTimeNow() - loadTime - blenderState.StartTime)
		now = os.time() + elapsed
	else
		if not nested then
			local blender = secureCall(Game.Blender, recipe)
			local list = {}
			local list2 = {}
			for _, ingredient in ipairs(blender.Ingredients) do
				table.insert(list, { Category = ingredient.Category, Type = ingredient.Type, Amount = ingredient.Amount * count })
			end
			for _, entry in ipairs(list) do
				if not secureCall(Game.ItemPackages.PlayerHas, entry, stats) then
					table.insert(list2, entry)
				end
			end
			local nextIngredient, ingredients, firstIndex = ipairs(list2)
			local packed = table.pack(nextIngredient(ingredients, firstIndex))
			if packed[1] ~= nil then
				local item = packed[2]
				if Settings.toys.progblender then
					State.task = "Crafting x" .. count .. " " .. recipe
					Console.log(prefix, "Crafting x" .. count, recipe)
					Console.log(prefix, "Missing x" .. item.Amount, item.Type)
				end
				if ShopPositions.blender[item.Type] then
					useBlender(item.Type, item.Amount, useTickets, prefix)
				end
				setCachedTime("Blender", os.time() + 15)
				return
			end
			State.task = "Crafting x" .. count .. " " .. recipe
			Console.log(prefix, "Crafting x" .. count, recipe)
			goTo(workspace.Toys.Blender.Platform.Position, "Blender")
			local order = Game:Event("BlenderCommand", "PlaceOrder", { Recipe = recipe, Count = count })
			if order then
				local time = blender.Time * count
				setCachedTime("Blender", os.time() + time)
				Game:CacheSet("BlenderState", order)
				if useTickets and Inventory:Has({ Ticket = count / blender.AutoCompletePerTicket }) then
					Game:Event("BlenderCommand", "SpeedUpOrder")
					return
				end
			end
		end
		return
	end
	setCachedTime("Blender", now)
end

function useNectarCondenser(placeName)
	if Settings.toys.nectars then
		local count = 0
		for key in pairs(Settings.toys.nectars) do
			count += 1
		end
		if count ~= 0 then
			if Inventory.time.condenser and Inventory.time.condenser ~= 0 and Inventory.time.condenser + 60 >= os.clock() then
				return
			end
			Inventory.time.condenser = os.clock()
			for key, frame in pairs(Buffs.Nectar) do
				if frame.Size.Y.Scale > 0.5 and Settings.toys.nectars[key] and Inventory:Has({ [key .. " Vial"] = "lessthan10" }) then
					State.task = "Condensing " .. key .. " Nectar"
					Console.log("Condensing", key, "Nectar")
					goTo(workspace.Toys[placeName].Platform.Position, placeName)
					if Interface:pressActivateButton() then
						local activateButton = gameFrames.ActivateButton
						local startTime = os.clock()
						while activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) and os.clock() - startTime < 8 do
							RunService.Heartbeat:Wait()
						end
						if activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) then
							Inventory.time[key .. " Viallessthan10"] = os.clock()
							return
						end
						Game:Event("NectarCondenser", key)
						task.wait(0.5)
						continue
					end
					Console.warn("Failed to activate", placeName)
					Inventory.time[key .. " Viallessthan10"] = os.clock()
				end
			end
			return
		end
	end
	Controls["Auto Condenser"].Set(false)
	Gui.Notify("Auto Nectar Condenser", "You must select at least one nectar")
end
