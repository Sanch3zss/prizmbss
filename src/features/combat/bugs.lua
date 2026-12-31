local function isAttackingMe(mob)
	local target = mob:FindFirstChild("Target")
	return mob.Parent and target and target.Value and target.Value.Name == LocalPlayer.Name
end

function killBugs(spawnerName, otherName)
	local spawner = Spawners[spawnerName]
	local spawner2 = Spawners[otherName]
	if spawner and not isMobReady(spawner) then
		local cactusField = if spawner.Name == "WerewolfCave" then workspace.FlowerZones["Cactus Field"] or fieldAt(spawner.Position) else fieldAt(spawner.Position)
		if cactusField and unlockedFields[cactusField.Name] then
			local list = {}
			local count = 0
			local matches = string.find(spawner.Name, "ForestMantis") ~= nil
			local startTime, side, done = os.clock()
			local list2 = {}
			local count2 = 0
			for _, object in ipairs({ spawner, spawner2 }) do
				table.insert(list2, object.MonsterType)
				count2 += 1
				Threads:Cancel(object.Name)
				Threads:Add(object.Name, function()
					while Objects and RunService.Heartbeat:Wait() do
						if object.timer.Visible then
							count += 1
							return
						end
						for object2 in pairs(Objects.mobs) do
							if string.find(object2.Name, object.MonsterType) then
								local humanoidRootPart = object2:FindFirstChild("HumanoidRootPart")
								if humanoidRootPart then
									local inField = fieldAt(humanoidRootPart.Position) == cactusField
									if inField then
										done = true
									end
									if inField or list[object2] then
										list[object2] = humanoidRootPart.Position
									end
								end
							end
						end
					end
				end)
			end
			logActivity(3, "Killing " .. table.concat(list2, ", "))
			setField(cactusField.Name)
			Console.log("Killing", table.concat(list2, ", "))
			while fieldAt(getRoot().Position) ~= fieldPart and os.clock() - startTime < 30 and RunService.Heartbeat:Wait() do
				local ok, result = pcall(goToField)
				if not ok and result ~= "return" then
					task.wait()
					Console.warn(result)
				end
			end
			local startTime2 = os.clock()
			local overdue = Inventory.GetSpawnOverdue(spawner)
			while not done and os.clock() - startTime2 < 2 do
				RunService.Heartbeat:Wait()
			end
			if not done then
				local reached = fieldAt(getRoot().Position) == cactusField
				for _, object in pairs({ spawner, spawner2 }) do
					Threads:Cancel(object.Name)
					if reached and not isMobReady(object) then
						Inventory.MissSpawn(object, Inventory.GetSpawnOverdue(object))
					end
				end
				if not reached then
					setCachedTime(spawner.Name, os.time() + 300)
				end
				return
			end
			while count ~= count2 and os.clock() - startTime2 < 30 and RunService.Heartbeat:Wait() do
				if fieldAt(getRoot().Position) ~= cactusField then
					goToField()
				end
				if matches then
					if not side or side == "left" then
						walkTo(cactusField.Position - Vector3.new(0, 0, 15), true, 8)
						side = "right"
					else
						walkTo(cactusField.Position + Vector3.new(0, 0, 15), true, 8)
						side = "left"
					end
				end
				local jumpAt = os.clock() + 0.5
				while count ~= count2 and os.clock() < jumpAt do
					RunService.Heartbeat:Wait()
				end
				if count ~= count2 then
					jump()
				end
				while count ~= count2 and os.clock() < jumpAt + 1 do
					RunService.Heartbeat:Wait()
				end
			end
			for _, object in pairs({ spawner, spawner2 }) do
				Threads:Cancel(object.Name)
			end
			if spawner.timer.Visible then
				Inventory.LearnSpawnDelay(spawner, overdue)
			else
				local fighting = false
				for object in pairs(list) do
					fighting = fighting or isAttackingMe(object)
				end
				if not fighting then
					Inventory.MissSpawn(spawner, overdue)
				end
			end
			for object, origin in pairs(list) do
				local stats = Webhook.stats
				stats["Total Bug Kills"] = stats["Total Bug Kills"] + 1
				collectMobLoot(origin, State.deaths[object] or os.clock())
			end
			return true
		end
		Console.log("No field found for", cactusField.Name, "or field not unlocked")
		Spawners[spawner.Name] = nil
		if spawner2 then
			Spawners[spawner2.Name] = nil
			return
		end
	end
end

function killAllBugs()
	if (not Settings.puffshrooms.enabled or not findPuffshroom()) and (not Settings.sprouts.enabled or not findSprout()) then
		local combat = Settings.combat
		local bees = State.bees
		if combat.killWerewolf and bees >= 15 then
			killBugs("WerewolfCave")
		end
		if combat.killMantis and bees >= 15 then
			killBugs("ForestMantis1", "ForestMantis2")
		end
		if combat.killScorpion and bees >= 15 then
			killBugs("RoseBush", "RoseBush2")
		end
		if combat.killLadybug then
			killBugs("MushroomBush")
			killBugs("Ladybug Bush", "Rhino Bush")
		end
		if combat.killRhinoBeetle then
			killBugs("Rhino Bush", "Ladybug Bush")
			killBugs("Rhino Cave 1")
			if bees >= 5 then
				killBugs("Rhino Cave 2", "Rhino Cave 3")
			end
			if bees >= 10 then
				killBugs("PineappleBeetle", "PineappleMantis1")
			end
		end
		if combat.killMantis and bees >= 10 then
			killBugs("PineappleMantis1", "PineappleBeetle")
		end
		if combat.killSpider and bees >= 5 then
			killBugs("Spider Cave")
		end
		if combat.killLadybug and bees >= 5 then
			killBugs("Ladybug Bush 2", "Ladybug Bush 3")
			return
		end
	end
end
