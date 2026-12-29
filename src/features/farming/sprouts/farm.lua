function farmSprouts()
	local sprout, rarity, object = findSprout()
	local noPlantnight = not sprout
	if not sprout then
		noPlantnight = Settings.sprouts.plant
		if noPlantnight then
			noPlantnight = Settings.sprouts.amount
			if noPlantnight then
				noPlantnight = Settings.sprouts.left > 0
				if noPlantnight then
					noPlantnight = Settings.autofarm.field1 ~= "Mountain Top Field" or not Objects.mondo
					if noPlantnight then
						if Settings.autofarm.field1 == "Coconut Field" then
							noPlantnight = isMobReady(Spawners.CoconutCrab)
							if noPlantnight then
								if Settings.sprouts.plantday then
									noPlantnight = if Settings.sprouts.plantnight then Lighting.ClockTime >= 19 or (Lighting.ClockTime <= 5
										or Settings.sprouts.plantday and (Lighting.ClockTime < 19 and Lighting.ClockTime > 5)) else Settings.sprouts.plantday and (Lighting.ClockTime < 19 and Lighting.ClockTime > 5)
								else
									local plantnight = Settings.sprouts.plantnight
									noPlantnight = not plantnight or (if Settings.sprouts.plantnight then Lighting.ClockTime >= 19 or (Lighting.ClockTime <= 5
										or Settings.sprouts.plantday and (Lighting.ClockTime < 19 and Lighting.ClockTime > 5)) else Settings.sprouts.plantday and (Lighting.ClockTime < 19 and Lighting.ClockTime > 5))
								end
							end
						elseif Settings.sprouts.plantday then
							noPlantnight = if Settings.sprouts.plantnight then Lighting.ClockTime >= 19 or (Lighting.ClockTime <= 5
								or Settings.sprouts.plantday and (Lighting.ClockTime < 19 and Lighting.ClockTime > 5)) else Settings.sprouts.plantday and (Lighting.ClockTime < 19 and Lighting.ClockTime > 5)
						else
							local plantnight = Settings.sprouts.plantnight
							noPlantnight = not plantnight or (if Settings.sprouts.plantnight then Lighting.ClockTime >= 19 or (Lighting.ClockTime <= 5
								or Settings.sprouts.plantday and (Lighting.ClockTime < 19 and Lighting.ClockTime > 5)) else Settings.sprouts.plantday and (Lighting.ClockTime < 19 and Lighting.ClockTime > 5))
						end
					end
				end
			end
		end
	end
	if noPlantnight then
		local count = 0
		for sprout in pairs(Objects.sprouts) do
			count += 1
		end
		local field = fieldAt(getRoot().Position)
		local allowed = field and field.Name == Settings.autofarm.field1
		if Inventory:Has({ ["Magic Bean"] = 1 }, allowed, allowed) then
			logActivity(1, "Planting sprout")
			Console.log("Planting sprout in", Settings.autofarm.field1)
			setField(Settings.autofarm.field1)
			goToField()
			if Inventory:Use("Magic Bean") then
				local sprouts = Settings.sprouts
				sprouts.left = sprouts.left - 1
				Gui.SetText(Controls["Sprouts Left"], "Amount Left: " .. Settings.sprouts.left)
				Inventory.time["Magic Bean"] = os.clock() - 24
				saveConfig()

				local function countSprouts()
					local count = 0
					for sprout in pairs(Objects.sprouts) do
						count += 1
					end
					return count
				end

				local startTime = os.clock()
				while countSprouts() <= count and os.clock() - startTime < 2 do
					RunService.Heartbeat:Wait()
				end
				if count < countSprouts() then
					farmSprouts()
				end
			end
		end
		return
	end
	if not sprout then
		return
	end
	local stats = Webhook.stats
	stats["Total Sprouts"] = stats["Total Sprouts"] + 1
	Console.log("Sprout: Found in", object.Name, "(" .. rarity .. ")")
	setField(object.Name)
	local startTime = os.clock()
	while sprout.Parent and os.clock() - startTime < 300 and RunService.Heartbeat:Wait() do
		if not Settings.convert.convertHoney and not Settings.convert.convertHiveBalloon
			or Inventory.CanUnloadOnCrosshair() or not shouldConvert(true) then
			local allowed, bestRarity = findSprout()
			if allowed then
				allowed = allowed ~= sprout and (bestRarity == "Rare" and rarity == "Basic"
					or bestRarity == "Moon" and (rarity == "Basic" or rarity == "Rare") or bestRarity == "Epic" and (rarity == "Basic" or rarity == "Rare" or rarity == "Moon"))
			end
			if allowed then
				error("return", 0)
			end
			logActivity(1, "Farming " .. rarity .. " sprout")
			goToField()
			local options
			if object.Name == "Mountain Top Field" and Objects.mondo then
				local options2 = { [Objects.mondo.HumanoidRootPart.Position] = 40 }
				for optionName, objectInfo in pairs(Objects.avoid) do
					options2[optionName] = objectInfo
				end
				options = { avoid = options2, skipoverlap = true }
			else
				if Settings.combat.avoidmobs then
					fightNearbyBugs()
				end
				if Settings.autofarm.autosprinkler and Sprinklers.field ~= object.Name then
					Sprinklers:Handle()
				end
				options = {}
			end
			farmStep(options)
		elseif shouldConvert() then
			convertHoney()
		end
	end
	if os.clock() - startTime >= 300 then
		Objects.sprouts[sprout] = nil
		error("return", 0)
	end
	if Settings.sprouts.plant and Settings.autofarm.field1 == object.Name and Settings.sprouts.amount
		and Settings.sprouts.left > 0 and (object.Name ~= "Mountain Top Field" or not Objects.mondo) then
		if object.Name ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab) then
			if (Settings.sprouts.plantday or Settings.sprouts.plantnight)
				and (not Settings.sprouts.plantnight or Lighting.ClockTime < 19 and Lighting.ClockTime > 5) and (not Settings.sprouts.plantday or Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5) then
				collectSproutLoot()
			else
				local startTime = os.clock()
				local poppedAt = startTime
				while os.clock() - startTime < 20 and RunService.Heartbeat:Wait() do
					goToField()
					if Settings.sprouts.collect then
						if not Inventory.CollectSproutToken(poppedAt) then
							farmStep({ loot = true })
						end
					end
					local allowed = Settings.sprouts.plant
						and (Settings.sprouts.left > 0 and (object.Name ~= "Mountain Top Field" or not Objects.mondo)) and (object.Name ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab))
					if allowed then
						local allowed2 = not Settings.sprouts.plantday and not Settings.sprouts.plantnight
						allowed = allowed2 or Settings.sprouts.plantnight and (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5)
							or Settings.sprouts.plantday and Lighting.ClockTime < 19 and Lighting.ClockTime > 5
					end
					if allowed then
						local done = nil
						for sprout in pairs(Objects.sprouts) do
							if fieldAt(sprout.Position) == object then
								done = true
							end
						end
						if not done and Inventory:Use("Magic Bean") then
							local sprouts = Settings.sprouts
							sprouts.left = sprouts.left - 1
							Gui.SetText(Controls["Sprouts Left"], "Amount Left: " .. Settings.sprouts.left)
							Inventory.time["Magic Bean"] = os.clock() - 24
							saveConfig()
							local stats = Webhook.stats
							stats["Total Sprouts"] = stats["Total Sprouts"] + 1
							Console.log("Planting sprout in", object.Name)
							startTime = os.clock()
						end
					end
				end
			end
		else
			collectSproutLoot()
		end
	else
		collectSproutLoot()
	end
end
