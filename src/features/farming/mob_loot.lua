function Inventory.CollectSproutToken(poppedAt)
	local priority = Settings.sprouts.priority
	local best = nil
	for token, spawnedAt in pairs(Objects.tokens) do
		local isEvent = token.Name == true
		local icon = isEvent and token.Icon or token.FrontDecal.Texture
		local itemName = State.looticons[string.match(icon, "%d+")]
		if isEvent and token.Rainbow or not isEvent and token:FindFirstChild("Spots") then
			itemName = "Stickers & Beequips"
		end
		if itemName and not Inventory.GetIgnoredName(token) and spawnedAt < poppedAt + 10 then
			local rank = table.find(priority, itemName) or table.find(priority, "Other Items")
			local distance = distanceTo(token.Position, true)
			if (not best or rank < best.rank or rank == best.rank and distance < best.d)
				and fieldAt(token.Position) == fieldPart then
				best = { rank = rank, d = distance, v = token, name = itemName }
			end
		end
	end
	if best then
		State.task = "Collecting " .. best.name
		collectLinkToken(best.v)
		return best.name
	end
end

function collectMobLoot(origin, killedAt, range, patience, limit)
	range = range or 30
	patience = patience or 2.5
	if distanceTo(origin, true) > math.max(range, 150) then
		return
	end
	State.task = "Collecting loot"

	local function isLoot(time, position)
		return time > killedAt - patience * 1.5 and time < killedAt + patience + 1
			and math.abs(position.Y - origin.Y) < 20 and (position - origin).magnitude < range
	end

	local function nearestLoot()
		local best = nil
		for token, spawnedAt in pairs(Objects.tokens) do
			local icon = token.Name == true and token.Icon or token.FrontDecal.Texture
			if State.looticons[string.match(icon, "%d+")] and isLoot(spawnedAt, token.Position)
				and not Inventory.GetIgnoredName(token) then
				local distance = distanceTo(token.Position, true)
				if not best or distance < best.d then
					best = { d = distance, v = token }
				end
			end
		end
		return best and best.v
	end

	local startTime = os.clock()
	while os.clock() - startTime < (limit or 20) and RunService.Heartbeat:Wait() do
		if getHumanoid().Health == 0 then
			error("return", 0)
		end
		local token = nearestLoot()
		if token then
			collectLinkToken(token)
		else
			local lastLoot = State.lastloot
			local leaveAt = killedAt + patience
			if lastLoot and isLoot(lastLoot.time, lastLoot.position) then
				leaveAt = math.max(lastLoot.time + patience * 0.3, killedAt + 1)
			end
			if os.clock() > leaveAt and not next(Objects.passedtokens) then
				break
			end
			if distanceTo(origin, true) > range then
				getHumanoid():MoveTo(origin)
			end
		end
	end
end

function fightNearbyBugs()
	local list = {}
	local previousTask = State.task
	for object in pairs(Objects.mobs) do
		local target = object:FindFirstChild("Target")
		local name = object.Name
		if target and target.Value and target.Value.Name == LocalPlayer.Name and (string.find(name, "Ladybug") or string.find(name, "Rhino") or string.find(name, "Spider")
			or string.find(name, "Mantis") or string.find(name, "Scorpion") or string.find(name, "Werewolf")) then
			local startTime = os.clock()
			local humanoidRootPart = object:FindFirstChild("HumanoidRootPart")
			while not humanoidRootPart and object.Parent and os.clock() - startTime < 1 do
				humanoidRootPart = object:FindFirstChild("HumanoidRootPart")
				RunService.Heartbeat:Wait()
			end
			if humanoidRootPart and object.Parent then
				local field = fieldAt(humanoidRootPart.Position)
				local startTime, side = os.clock()
				if field and field == fieldAt(getRoot().Position) then
					State.task = "Fighting " .. string.gsub(name, " %(.*", "")
					walkTo(fieldCenter, true, 8)
					while true do
						list[object] = humanoidRootPart.Position
						if not object.Parent or os.clock() - startTime >= 30 or not RunService.Heartbeat:Wait() then
							break
						end
						if fieldAt(getRoot().Position) ~= field then
							break
						end
						if field.Name == "Pine Tree Forest" then
							if not side or side == "left" then
								walkTo(fieldCenter - Vector3.new(0, 0, 15), true, 8)
								side = "right"
							else
								walkTo(fieldCenter + Vector3.new(0, 0, 15), true, 8)
								side = "left"
							end
						end
						local jumpAt = os.clock() + 0.5
						while object.Parent and os.clock() < jumpAt do
							RunService.Heartbeat:Wait()
						end
						if object.Parent then
							jump()
						end
						while object.Parent and os.clock() < jumpAt + 1 do
							RunService.Heartbeat:Wait()
						end
					end
				end
			end
		end
	end
	for object, origin in pairs(list) do
		if not object.Parent then
			local stats = Webhook.stats
			stats["Total Bug Kills"] = stats["Total Bug Kills"] + 1
			collectMobLoot(origin, State.deaths[object] or os.clock())
		end
	end
	State.task = previousTask
end
