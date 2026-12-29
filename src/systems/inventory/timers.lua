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
		if getCachedTime(spawner.Name) then
			setCachedTime(spawner.Name, nil)
		end
		return
	end
	if spawner.timer then
		if not spawner.timer.Visible then
			if getCachedTime(spawner.Name) then
				setCachedTime(spawner.Name, nil)
			end
			return
		end
		if not strict then
			return true
		end
		local liveText = string.match(spawner.timer.Text or "", ":%s*(.+)$")
		if liveText and liveText ~= "" then
			return liveText
		end
	end
	if getCachedTime(spawner.Name) then
		local now = os.time()
		if getCachedTime(spawner.Name) >= now then
			if not strict then
				return true
			end
			local elapsed = getCachedTime(spawner.Name) - os.time()
			if elapsed < 0 then
				elapsed = 0
			end
			if elapsed / 60 >= 60 then
				return string.format("%02i:%02i:%02i", math.floor(elapsed / 60 / 60), math.floor(elapsed / 60 % 60), math.floor(elapsed % 60))
			end
			if elapsed > 60 then
				return string.format("%02i:%02i", math.floor(elapsed / 60), math.floor(elapsed % 60))
			end
			return math.floor(elapsed) .. "s"
		end
		setCachedTime(spawner.Name, nil)
	else
		local spawnDelay
		if spawner.MonsterType == "Coconut Crab" then
			spawnDelay = 0
		elseif spawner.MonsterType == "Spider" or spawner.MonsterType == "Mantis" or spawner.MonsterType == "Scorpion" then
			spawnDelay = 150
		elseif spawner.MonsterType == "Werewolf" or spawner.MonsterType == "Commando Chick" then
			spawnDelay = 240
		elseif spawner.MonsterType == "King Beetle" then
			spawnDelay = 960
		elseif spawner.MonsterType == "Tunnel Bear" then
			spawnDelay = 960
		else
			spawnDelay = 20
			if spawner.MonsterType == "Stump Snail" then
				spawnDelay = 960
			end
		end
		local stats = Game:Cache({ "MonsterTimes", spawner.Name })
		local clientMonsterTools = secureCall(Game.ClientMonsterTools, spawner.Name)
		if not stats or not clientMonsterTools or workspace:GetServerTimeNow() - stats > clientMonsterTools + spawnDelay then
			return
		end
		setCachedTime(spawner.Name, os.time() + clientMonsterTools + spawnDelay - (workspace:GetServerTimeNow() - stats))
	end
	return isMobReady(spawner, strict)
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
