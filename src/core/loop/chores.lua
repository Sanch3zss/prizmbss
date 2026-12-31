function doChores()
	if Settings.beesmas.roboparty then
		doRoboParty()
	end
	if Settings.autofarm.farmmeteorshowers or questNeeds("Meteors") then
		local meteor, object = findMeteor(true)
		local startTime = os.clock()
		while meteor and os.clock() - startTime < 180 and RunService.Heartbeat:Wait() do
			Console.log("Meteor Shower: Found in", object.Name)
			local startTime = os.clock()
			logActivity(1, "Farming meteor shower")
			setField(object.Name)
			goToField()
			while os.clock() - startTime < 10 and RunService.Heartbeat:Wait() do
				if Settings.combat.avoidmobs then
					fightNearbyBugs()
				end
				if meteor then
					startTime = os.clock()
					if distanceTo(meteor.Position, true) > 5 then
						waitUntilGone(meteor, "meteors", 5, true)
					end
				end
				for i = 1, 2 do
					farmStep({ loot = true })
				end
				meteor = findMeteor()
			end
			meteor, object = findMeteor(true)
		end
	end
	if Settings.toys.enabled and Settings.boosters.enabled2 and Settings.boosters.allowed then
		useFieldBoosters(nil, true)
	end
	if Settings.puffshrooms.enabled then
		farmPuffshrooms()
	end
	local autofarm = Settings.autofarm
	local toys = Settings.toys
	if (not autofarm.autopopstar or not Buffs["Pop Star Aura"] and not Buffs["Tidal Surge"])
		and (not autofarm.autoscorchingstar or not Buffs["Scorching Star Aura"]) and (not autofarm.autogummystar or not Buffs["Gummy Star Aura"]) and not isStarNear() then
		if autofarm.farmfireflies then
			if Lighting.ClockTime >= 19 then
				farmFireflies()
			elseif Lighting.ClockTime <= 5 then
				farmFireflies()
			end
		end
		if Settings.sprouts.enabled then
			farmSprouts()
		end
		local interrupt = toys.interrupt or State.conversions >= toys.conversions
		local intwhitelist = toys.intwhitelist
		if interrupt then
			killAllBugs()
			if toys.enabled and toys.prog then
				Progression:Handle()
			end
			if Settings.planters.enabled and (interrupt or intwhitelist.Planters) then
				handlePlanters()
			end
			if toys.enabled then
				useToys()
			end
			State.conversions = 0
		elseif intwhitelist then
			if intwhitelist.Combat then
				killAllBugs()
			end
			if toys.enabled and toys.prog then
				Progression:Handle()
			end
			if Settings.planters.enabled and (interrupt or intwhitelist.Planters) then
				handlePlanters()
			end
			if toys.enabled and intwhitelist.Toys then
				useToys()
			end
		elseif toys.enabled then
			if toys.prog then
				Progression:Handle()
			end
			if toys.wealthclock then
				ToyUser:Do("Wealth Clock")
			end
		end
	end
end
