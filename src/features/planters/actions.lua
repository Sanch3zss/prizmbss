function findPlanter(name)
	for _, planter in ipairs(Objects.planters) do
		if planter.name == name then
			return planter
		end
	end
end

function harvestPlanter(planter)
	logActivity(3, "Harvesting " .. planter.name)
	Console.log("Harvesting", planter.name, "in", planter.field)
	setField(planter.field)
	goToField()
	pcall(walkTo, planter.position, true, 8)
	local types, actorID = secureCall(require(ReplicatedStorage.PlanterTypes).GetTypes)
	for _, entry in pairs(debug.getupvalue(Game.LocalPlanters, 1)) do
		if entry.IsMine and types[entry.Type].DisplayName == planter.name then
			actorID = entry.ActorID
		else
			continue
		end
		break
	end
	if not actorID then
		Console.warn("Failed to find planter ID for", planter.name)
		error("return", 0)
	end
	for i = 1, 2 do
		if findPlanter(planter.name) then
			Interface:pressActivateButton()
			Game:Event("PlanterModelCollect", actorID)
			local startTime = os.clock()
			while findPlanter(planter.name) and os.clock() - startTime < 2 do
				RunService.Heartbeat:Wait()
			end
		end
	end
	if findPlanter(planter.name) then
		Console.warn("Failed to harvest", planter.name)
		error("return", 0)
	end
	local stats = Webhook.stats
	stats["Total Planters"] = stats["Total Planters"] + 1
	farmFor({ loot = true }, planter.name == "The Planter Of Plenty" and 50 or 40, 4)
end

function plantPlanter(planterName, fieldName, nectarName)
	if Inventory.time[planterName] and os.clock() - Inventory.time[planterName] <= 30 then
		return
	end
	logActivity(3, "Planting " .. planterName)
	Console.log("Planting", planterName, "in", fieldName, nectarName and "(" .. nectarName .. ")" or "")
	setField(fieldName)
	goToField()
	pcall(walkTo, fieldCenter, true, 6)
	stopMovement()
	waitForLanding()
	if fieldAt(getRoot().Position) ~= fieldPart then
		goToField()
		stopMovement()
		waitForLanding()
	end
	for attempt = 1, 2 do
		if attempt == 2 then
			local offset = Vector3.new(6, 0, 0)
			local altPos = fieldCenter + offset
			if fieldAt(altPos) == fieldPart then
				pcall(walkTo, altPos, true, 4)
				stopMovement()
				waitForLanding()
			end
		end
		if Inventory:Use(planterName) then
			local startTime = os.clock()
			while not findPlanter(planterName) and os.clock() - startTime < 2 do
				RunService.Heartbeat:Wait()
			end
			if findPlanter(planterName) then
				return true
			end
		end
	end
	return false
end

function pickPlanterField(list, planterName)
	local allowedplanters = Settings.autoquest.allowedplanters
	local key, fieldName, bestGrowth, jump
	if list then
		local done, growthField
		if planterName then
			if Inventory.planters[planterName] then
				local growthField = 0
				key = nil
				fieldName = nil
				for _, field in ipairs(list) do
					if unlockedFields[field] then
						local growthField2 = PlanterData.planters[planterName].GrowthFields[field] or 0
						if growthField < growthField2 then
							local taken = nil
							local jump = false
							for _, planter in ipairs(Objects.planters) do
								if planter.field == field then
									jump = true
								else
									taken = nil
									continue
								end
								break
							end
							if not jump and not taken then
								growthField = growthField2
								key = planterName
								fieldName = field
							end
						end
					end
				end
			elseif Inventory.planters[planterName] then
				local growthField = 0
				key = nil
				fieldName = nil
				for fieldName2 in pairs(unlockedFields) do
					local growthField2 = PlanterData.planters[planterName].GrowthFields[fieldName2] or 0
					if growthField < growthField2 then
						bestGrowth = nil
						jump = false
						for _, planter in ipairs(Objects.planters) do
							if planter.field == fieldName2 then
								jump = true
							else
								bestGrowth = nil
								continue
							end
							break
						end
						if not jump and not bestGrowth then
							growthField = growthField2
							key = planterName
							fieldName = fieldName2
						end
					end
				end
			else
				local nextField, fields, fieldIndex = ipairs(list)
				local growthField2 = 0
				key = nil
				fieldName = nil
				for _, field in nextField, fields, fieldIndex do
					if unlockedFields[field] then
						done = nil
						for _, planter in ipairs(Objects.planters) do
							if planter.field == field then
								done = true
							else
								done = nil
								continue
							end
							break
						end
						if not done then
							for key2, planter in pairs(PlanterData.planters) do
								if allowedplanters[key2] and not findPlanter(key2) and Inventory.planters[key2] then
									growthField = planter.GrowthFields[field] or 0
									if growthField2 < growthField then
										growthField2 = growthField
										key = key2
										fieldName = field
									end
								end
							end
						end
					end
				end
			end
		else
			local growthField2 = 0
			key = nil
			fieldName = nil
			for _, field in ipairs(list) do
				if unlockedFields[field] then
					done = nil
					for _, planter in ipairs(Objects.planters) do
						if planter.field == field then
							done = true
						else
							done = nil
							continue
						end
						break
					end
					if not done then
						for key2, planter in pairs(PlanterData.planters) do
							if allowedplanters[key2] and not findPlanter(key2) and Inventory.planters[key2] then
								growthField = planter.GrowthFields[field] or 0
								if growthField2 < growthField then
									growthField2 = growthField
									key = key2
									fieldName = field
								end
							end
						end
					end
				end
			end
		end
	elseif planterName and Inventory.planters[planterName] then
		local growthField = 0
		key = nil
		fieldName = nil
		for fieldName2 in pairs(unlockedFields) do
			local growthField2 = PlanterData.planters[planterName].GrowthFields[fieldName2] or 0
			if growthField < growthField2 then
				bestGrowth = nil
				jump = false
				for _, planter in ipairs(Objects.planters) do
					if planter.field == fieldName2 then
						jump = true
					else
						bestGrowth = nil
						continue
					end
					break
				end
				if not jump and not bestGrowth then
					growthField = growthField2
					key = planterName
					fieldName = fieldName2
				end
			end
		end
	else
		local growthField = 0
		key = nil
		fieldName = nil
		for fieldName2 in pairs(unlockedFields) do
			local taken = nil
			local jump = false
			for _, planter in ipairs(Objects.planters) do
				if planter.field == fieldName2 then
					jump = true
				else
					taken = nil
					continue
				end
				break
			end
			if not jump and not taken then
				for key2, planter in pairs(PlanterData.planters) do
					if allowedplanters[key2] and not findPlanter(key2) and Inventory.planters[key2] then
						local growthField2 = planter.GrowthFields[fieldName2] or 0
						if growthField < growthField2 then
							growthField = growthField2
							key = key2
							fieldName = fieldName2
						end
					end
				end
			end
		end
	end
	return key, fieldName
end

local questGivers = {
	["Mother Bear"] = "motherbear",
	["Panda Bear"] = "pandabear",
	["Science Bear"] = "sciencebear",
	["Dapper Bear"] = "dapperbear",
	Onett = "onett",
	["Spirit Bear"] = "spiritbear",
	["Brown Bear"] = "brownbear",
	["Bucko Bee"] = "buckobee",
	["Riley Bee"] = "rileybee",
	["Honey Bee"] = "honeybee",
	["Polar Bear"] = "polarbear",
	["Stick Bug"] = "stickbug",
	["Sticker-Seeker"] = "stickerseeker",
}

function isQuestEnabled(quest)
	local autoquest = Settings.autoquest
	local giver = quest.NPC
	if quest.Hidden or not giver or quest.Theme == "Xmas" and not autoquest.xmas then
		return false
	end
	if giver == "Black Bear" then
		return if quest.Repeatable then autoquest.blackbear2 else autoquest.blackbear
	end
	if questGivers[giver] then
		return autoquest[questGivers[giver]]
	end
	return string.find(giver, "Gummy Bear") and autoquest.gummybear or string.find(giver, "Bee Bear") and autoquest.beebear
end
