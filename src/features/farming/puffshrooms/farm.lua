function farmPuffshrooms(fieldName)
	local puffshroom, rarity, level = findPuffshroom(fieldName)
	if puffshroom and isSproutFirst(rarity) then
		farmSprouts()
		error("return", 0)
	end
	if not puffshroom then
		return
	end
	local position = puffshroom["Puffball Stem"].Position
	local field = fieldAt(position)
	if field and unlockedFields[field.Name] then
		if field.Name == "Coconut Field" and not isMobReady(Spawners.CoconutCrab) then
			Console.log("Puffshroom: Cannot farm in Coconut Field: Coconut Crab is alive")
			Objects.puffshrooms[puffshroom] = nil
			error("return", 0)
		end
		if (Settings.convert.convertHoney or Settings.convert.convertHiveBalloon) and shouldConvert(true) then
			if shouldConvert() then
				convertHoney()
			end
		else
			local taskName = rarity .. " Puffshroom (lvl " .. level .. ")"
			State.task = taskName
			Console.log(rarity, "Puffshroom (lvl:", level .. "): Found in", field.Name)
			setField(field.Name)
			local matches = if Settings.convert.autoHoneyMask then Settings.vars.movement == "Tween" or Settings.convert.defaultMask ~= "Demon Mask" else Settings.combat.demonmask and (Settings.vars.movement == "Tween" or Settings.convert.defaultMask ~= "Demon Mask")
			if matches and not LocalPlayer.Character:FindFirstChild(Settings.convert.defaultMask) then
				equipMask(Settings.convert.defaultMask)
			end
			if fieldAt(getRoot().Position) ~= field then
				goTo(position, field.Name)
			end
			walkTo(position, true, 10)
			if Settings.autofarm.autosprinkler and Sprinklers.field ~= field.Name then
				if Sprinklers:Place({ position }) then
					Sprinklers.field = field.Name
				end
			end
			local options = { loot = true, origin = position, range = 25 }
			local startTime = os.clock()
			while puffshroom.Parent and os.clock() - startTime < 300 and RunService.Heartbeat:Wait() do
				if (Settings.convert.convertHoney or Settings.convert.convertHiveBalloon) and shouldConvert(true) then
					if shouldConvert() then
						convertHoney()
					end
					continue
				end
				if findPuffshroom(fieldName, puffshroom, rarity) then
					farmPuffshrooms(fieldName)
					return
				end
				if isSproutFirst(rarity) then
					Console.log("Leaving the puffshroom for a sprout")
					farmSprouts()
					error("return", 0)
				end
				local matches = if Settings.convert.autoHoneyMask then Settings.vars.movement == "Tween" or Settings.convert.defaultMask ~= "Demon Mask" else Settings.combat.demonmask
					and (Settings.vars.movement == "Tween" or Settings.convert.defaultMask ~= "Demon Mask")
				if matches and not LocalPlayer.Character:FindFirstChild(Settings.convert.defaultMask) then
					equipMask(Settings.convert.defaultMask)
				end
				if fieldAt(getRoot().Position) ~= field then
					goTo(position, field.Name)
				end
				if Settings.combat.avoidmobs then
					fightNearbyBugs()
				end
				if Settings.face.shiftlock then
					Interface:handleShiftLock(true)
				end
				logActivity(3, taskName)
				farmStep(options)
			end
			if os.clock() - startTime >= 300 then
				Objects.puffshrooms[puffshroom] = nil
			else
				local isSmall = rarity == "Common" or rarity == "Rare"
				if fieldAt(getRoot().Position) ~= field then
					goTo(position, field.Name)
				end
				collectMobLoot(position, State.deaths[puffshroom] or os.clock(), isSmall and 35 or 50, isSmall and 4 or 8, 60)
				farmFor(options, isSmall and 8 or 14, 0)
			end
		end
	else
		Objects.puffshrooms[puffshroom] = nil
	end
	error("return", 0)
end
