local function pickPartyTarget(fieldName)
	local options = {
		["Party Cogmower"] = "partycog",
		["Party Cogturret"] = "partycogturret",
		["Party Mechsquito"] = "partymech",
		["Party Mega Mechsquito"] = "partymegamech",
	}
	local best = nil
	for _, entryName in ipairs({ "Party Cogmower", "Party Cogturret", "Party Mechsquito", "Party Mega Mechsquito" }) do
		if not Settings.beesmas.partymobsbl2 or not Settings.beesmas.partymobsbl2[entryName] then
			for object in pairs(Objects[options[entryName]]) do
				local body = object:FindFirstChild("Body")
				if body then
					local field = fieldAt(body.Position)
					if field and (not fieldName and unlockedFields[field.Name] or field.Name == fieldName) then
						local distance = distanceTo(body.Position)
						if not best or distance < best.d then
							best = { name = entryName, d = distance, v = body, field = field.Name }
						end
					end
				end
			end
			if best then
				return best
			end
		end
	end
end

function doRoboParty()
	local partyTarget = pickPartyTarget()
	if partyTarget then
		if Settings.combat.demonmask and (Settings.combat.dmwhitelist and Settings.combat.dmwhitelist["Robo Party"]
			and not LocalPlayer.Character:FindFirstChild("Demon Mask")) then
			equipMask("Demon Mask")
		end
		local startTime = os.clock()
		local field = partyTarget.field
		local name = partyTarget.name
		Console.log("Robo Party: Killing", partyTarget.name, "in", field)
		logActivity(3, "Killing " .. partyTarget.name)
		setField(field)
		while os.clock() - startTime < 4 and RunService.Heartbeat:Wait() do
			if partyTarget then
				startTime = os.clock()
			end
			partyTarget = pickPartyTarget(field)
			if partyTarget and partyTarget.name ~= name then
				Console.log("Robo Party: Killing", partyTarget.name, "in", field)
				name = partyTarget.name
			end
			if field == "Mountain Top Field" and Objects.mondo then
				killMondo(true, true)
			else
				local avoid = {}
				goToField()
				if Settings.autofarm.autosprinkler and Sprinklers.field ~= field then
					Sprinklers:Handle()
				end
				for _, entryName in ipairs({ "partymech", "partycog", "partycogturret", "partymegamech" }) do
					for object in pairs(Objects[entryName]) do
						local body = object:FindFirstChild("Body")
						if body then
							avoid[body.Position] = 20
						end
					end
				end
				local roboParty = Settings.combat.stingers and Settings.combat.wlstingers and Settings.combat.wlstingers["Robo Party"]
				local roboParty2 = Settings.combat.starsaw and Settings.combat.wlstarsaw and Settings.combat.wlstarsaw["Robo Party"]
				if roboParty or roboParty2 then
					useMaterials({ Skip = true, Stingers = roboParty, Starsaw = roboParty2 })
				end
				farmStep({
					loot = true,
					avoid = avoid,
					origin = partyTarget and partyTarget.v.Position or nil,
					range = partyTarget and 34 or nil,
				})
			end
		end
		error("return", 0)
	end
	if Settings.beesmas.partyspawn and ToyUser:Do("Robo Party Cake", true) then
		if Settings.combat.demonmask and Settings.combat.dmwhitelist and Settings.combat.dmwhitelist["Robo Party"]
			and not LocalPlayer.Character:FindFirstChild("Demon Mask") then
			equipMask("Demon Mask")
		end
		if ToyUser:Do("Robo Party Cake") then
			local startTime = os.clock()
			while not pickPartyTarget() and os.clock() - startTime < 8 do
				RunService.Heartbeat:Wait()
			end
			doRoboParty()
			return
		end
	end
end
