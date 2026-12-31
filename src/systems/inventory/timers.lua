function getCachedTime(text)
	return Cache[string.gsub(string.gsub(text, " ", ""), "'", "")]
end

function setCachedTime(name, value)
	Cache[string.gsub(string.gsub(name, " ", ""), "'", "")] = value
	saveConfig(true)
end

function isMobReady(spawner, strict)
	if not spawner then
		return
	end
	if spawner.Name == "CoconutCrab" and Objects and next(Objects.cococrab) ~= nil then
		return
	end
	local cached = getCachedTime(spawner.Name)
	if cached and os.time() < cached then
		if not strict then
			return true
		end
		local rem = cached - os.time()
		return if rem > 60 then string.format("%02i:%02i", math.floor(rem / 60), math.floor(rem % 60)) else math.floor(rem) .. "s"
	end
	local monsterTime = Game:Cache({ "MonsterTimes", spawner.Name })
	local cooldown = secureCall(Game.ClientMonsterTools, spawner.Name)
	if not monsterTime or not cooldown then
		if spawner.timer and spawner.timer.Visible then
			return if strict then spawner.timer.Text else true
		end
		return
	end
	local spawnDelay = Cache.SpawnDelays and Cache.SpawnDelays[spawner.MonsterType] or 0
	local remaining = cooldown + spawnDelay - (workspace:GetServerTimeNow() - monsterTime)
	if remaining <= 0 then
		return
	end
	if not strict then
		return true
	end
	if remaining / 60 >= 60 then
		return string.format("%02i:%02i:%02i", math.floor(remaining / 60 / 60), math.floor(remaining / 60 % 60), math.floor(remaining % 60))
	end
	if remaining > 60 then
		return string.format("%02i:%02i", math.floor(remaining / 60), math.floor(remaining % 60))
	end
	return math.floor(remaining) .. "s"
end

function Inventory.GetSpawnOverdue(spawner)
	local monsterTime = Game:Cache({ "MonsterTimes", spawner.Name })
	local cooldown = secureCall(Game.ClientMonsterTools, spawner.Name)
	if monsterTime and cooldown then
		return workspace:GetServerTimeNow() - monsterTime - cooldown
	end
end

function Inventory.MissSpawn(spawner, overdue)
	State.missedspawns[spawner.Name] = true
	setCachedTime(spawner.Name, os.time() + (overdue and overdue < 300 and 60 or 300))
end

function Inventory.LearnSpawnDelay(spawner, overdue)
	if State.missedspawns[spawner.Name] and overdue and overdue > 0 and overdue <= 300 then
		Cache.SpawnDelays = Cache.SpawnDelays or {}
		Cache.SpawnDelays[spawner.MonsterType] = math.ceil(overdue)
		saveConfig(true)
	end
	State.missedspawns[spawner.Name] = nil
end

function Inventory.NeedsFullGrowth(planter)
	local done
	if Settings.planters.rewards.enabled then
		local entry = PlanterData.swirled[planter.name]
		done = nil
		if entry then
			done = nil
			if entry.field == planter.field then
				local swirled = PlanterData.timers.swirled
				if swirled then
					local entry2 = swirled[planter.name]
					if entry2 then
						done = nil
						if entry.cooldown < os.time() - entry2 then
							done = true
						else
							local entry = PlanterData.caustic[planter.name]
							if entry and entry.field == planter.field then
								local caustic = PlanterData.timers.caustic
								if caustic then
									local entry2 = caustic[planter.name]
									if entry2 then
										if entry.cooldown < os.time() - entry2 then
											done = true
										end
									else
										done = true
									end
								else
									done = true
								end
							end
						end
					else
						done = true
					end
				else
					done = true
				end
			else
				local entry = PlanterData.caustic[planter.name]
				if entry and entry.field == planter.field then
					local caustic = PlanterData.timers.caustic
					if caustic then
						local entry2 = caustic[planter.name]
						if entry2 then
							if entry.cooldown < os.time() - entry2 then
								done = true
							end
						else
							done = true
						end
					else
						done = true
					end
				end
			end
		else
			local entry = PlanterData.caustic[planter.name]
			if entry and entry.field == planter.field then
				local caustic = PlanterData.timers.caustic
				if caustic then
					local entry2 = caustic[planter.name]
					if entry2 then
						if entry.cooldown < os.time() - entry2 then
							done = true
						end
					else
						done = true
					end
				else
					done = true
				end
			end
		end
	end
	if Settings.autoquest.enabled and Settings.autoquest.planters and PlanterData.data then
		for _, entry in ipairs(PlanterData.data) do
			if entry.Type == "Planter Items" and canPlanterDrop(planter.name, planter.field, entry.Item)
				or entry.Type == "Planter Tokens" and (not entry.Field or entry.Field == planter.field) then
				done = true
			end
		end
	end
	return done
end

function planterText(planter, short)
	if not planter then
		return
	end
	local percent = string.format("%.2f%%", math.floor(planter.percent.Value * 10000) / 100)
	local elapsed
	if Inventory.NeedsFullGrowth(planter) then
		if short then
			return planter.name .. ": " .. percent .. " (" .. planter.field .. ")"
		end
		return percent
	end
	if Settings.planters.method == "Nectar" and Settings.planters.nectar.harvestaftertime and PlanterData[planter.name] then
		local timetoharvest = Settings.planters.nectar.timetoharvest - planter.percent.Value * PlanterData[planter.name]
		elapsed = timetoharvest < 0 and 0 or timetoharvest * 3600
	else
		elapsed = nil
		if Settings.planters.method == "Cycles" then
			elapsed = nil
			if Settings.planters.cycles.lastcycle then
				local cycle = Settings.planters.cycles["cycle" .. Settings.planters.cycles.lastcycle]
				elapsed = nil
				if cycle.harvestaftertime then
					elapsed = nil
					if Settings.planters.cycles.started then
						local started = Settings.planters.cycles.started
						elapsed = cycle.timetoharvest * 3600 - (os.time() - started)
						if elapsed < 0 then
							elapsed = 0
						end
					end
				end
			end
		end
		if not elapsed then
			if short then
				return planter.name .. ": " .. percent .. " (" .. planter.field .. ")"
			end
			return percent
		end
	end
	local text
	if elapsed / 60 >= 60 then
		text = string.format("%02i:%02i:%02i", math.floor(elapsed / 60 / 60), math.floor(elapsed / 60 % 60), math.floor(elapsed % 60))
	elseif elapsed > 60 then
		text = string.format("%02i:%02i", math.floor(elapsed / 60), math.floor(elapsed % 60))
	else
		text = math.floor(elapsed) .. "s"
	end
	if short then
		return planter.name .. ": " .. text .. " left" .. " (" .. planter.field .. ")"
	end
	return text .. " left"
end
