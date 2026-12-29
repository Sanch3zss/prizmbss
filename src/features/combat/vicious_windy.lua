function hasWindyBee(field, position, quiet)
	if position then
		for cloud in pairs(Objects.clouds) do
			local plane = cloud:FindFirstChild("Plane")
			if plane and (position - plane.Position).magnitude < 10 then
				return true
			end
		end
	end
	if not quiet then
		for object in pairs(Objects.windymob) do
			local level = object.Level.Value
			if Settings.combat.windymin <= level and level <= Settings.combat.windymax
				and (not field or fieldAt(object.HumanoidRootPart.Position) == field) then
				return true
			end
		end
	end
end


function Bosses.GetMondoAvoid()
	local avoid = { [Objects.mondo.HumanoidRootPart.Position] = 40 }
	for danger, radius in pairs(Objects.avoid) do
		avoid[danger] = radius
	end
	return avoid
end

function Bosses.FightVicious(bee, root, field, name)
	local thorn = workspace.Particles.WTs:FindFirstChild("WaitingThorn")
	logActivity(3, "Killing " .. name)
	setField(field.Name)
	Console.log(name .. ": Found in", field.Name)
	goToField()
	task.wait(0.2)
	if thorn and thorn.Parent then
		Objects.avoid[thorn] = 8
	end
	local origin
	while bee.Parent and RunService.Heartbeat:Wait() do
		origin = root.Position + Vector3.new(0, -15, 0)
		goToField()
		if thorn and thorn.Parent then
			walkTo(thorn.Position + Vector3.new(0, 0, 5), true, 6)
		end
		local nearMondo = field.Name == "Mountain Top Field" and Objects.mondo
		farmStep({
			avoid = if nearMondo then Bosses.GetMondoAvoid() else Objects.avoid,
			origin = origin,
			skipoverlap = true,
			range = if nearMondo then 58 else 30,
		})
	end
	Bosses.CountKill("Total Vicious Kills")
	if thorn then
		Objects.avoid[thorn] = nil
	end
	if origin then
		collectMobLoot(origin, State.deaths[bee] or os.clock(), 50)
	end
end

function Bosses.KillVicious()
	for _, kind in ipairs({ "vicious", "giftedvicious" }) do
		if kind == "vicious" and Settings.combat.giftedvicious then
			continue
		end
		for bee in pairs(Objects[kind]) do
			local level = tonumber(string.match(bee.Name, "%d+"))
			local root = bee:FindFirstChild("HumanoidRootPart")
			if root and level and level >= Settings.combat.viciousmin and level <= Settings.combat.viciousmax then
				local field = fieldAt(root.Position)
				if not field or not unlockedFields[field.Name] then
					Objects[kind][bee] = nil
					return false
				end
				local name = (kind == "giftedvicious" and "Gifted " or "") .. "Vicious Bee (lvl " .. level .. ")"
				Bosses.FightVicious(bee, root, field, name)
			end
		end
	end
	return true
end

function Bosses.ReachWindy(windy)
	local startTime = os.clock()
	while hasWindyBee(nil, windy.Position, true) and RunService.Heartbeat:Wait() do
		if os.clock() - startTime > 6 then
			Objects.windy[windy] = nil
			return false
		end
		local position = Vector3.new(windy.Position.X, getRoot().Position.Y, windy.Position.Z)
		local walkTime = os.clock()
		local moveTime = os.clock()
		getHumanoid():MoveTo(position)
		while RunService.Heartbeat:Wait() do
			local now = os.clock()
			if now - walkTime > 3 or distanceTo(position, true) < 10 or distanceTo(position) > 200 then
				getHumanoid():MoveTo(getRoot().Position)
				break
			end
			if now - moveTime > 0.1 then
				getHumanoid():MoveTo(position)
				moveTime = now
			end
			position = Vector3.new(windy.Position.X, getRoot().Position.Y, windy.Position.Z)
		end
		if distanceTo(position) > 200 then
			return false
		end
		jump()
	end
	return true
end

function Bosses.FightWindy(windy, field)
	local lootOnly = false

	local function followWindy()
		while windy.Parent and RunService.Heartbeat:Wait() do
			local newField = fieldAt(windy.Position)
			local count = 0
			while not newField and count < 25 do
				if not hasWindyBee() then
					field = nil
					return
				end
				lootOnly = true
				tokenIds.sprout["3030569073"] = true
				count += 1
				task.wait(1)
				newField = fieldAt(windy.Position)
			end
			if not newField then
				Objects.windy[windy] = nil
				field = nil
				return
			end
			if not unlockedFields[newField.Name]
				or newField.Name == "Coconut Field" and not isMobReady(Spawners.CoconutCrab) then
				field = nil
				return
			end
			if newField.Name ~= field.Name then
				if not hasWindyBee(newField) then
					field = nil
					return
				end
				Console.log("Windy Bee: Found in", newField.Name)
				Bosses.CountKill("Total Windy Kills")
			end
			task.wait(5)
			field = newField
			lootOnly = false
			setField(field.Name)
		end
	end

	Threads:Cancel("windyfield")
	Threads:Add("windyfield", followWindy)
	while Settings.combat.killwindy and windy.Parent and field and RunService.Heartbeat:Wait() do
		goToField()
		local origin = windy.Position + Vector3.new(0, -15, 0)
		if field and field.Name == "Mountain Top Field" and Objects.mondo then
			farmStep({ avoid = Bosses.GetMondoAvoid(), origin = origin, skipoverlap = true, range = 58 })
		elseif lootOnly then
			farmStep({ loot = true })
		else
			farmStep({ loot = true, avoid = Objects.avoid, origin = origin, range = 50 })
		end
	end
	Threads:Cancel("windyfield")
end

function Bosses.KillWindy()
	for windy in pairs(Objects.windy) do
		local field = fieldAt(windy.Position)
		local count = 0
		while not field and count < 25 do
			task.wait(1)
			count += 1
			field = fieldAt(windy.Position)
		end
		if not field then
			Objects.windy[windy] = nil
			continue
		end
		if unlockedFields[field.Name] and (field.Name ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab))
			and hasWindyBee(field, windy.Position) then
			logActivity(3, "Killing Windy Bee")
			Console.log("Windy Bee: Found in", field.Name)
			setField(field.Name)
			goToField()
			Bosses.CountKill("Total Windy Kills")
			if not Bosses.ReachWindy(windy) then
				return false
			end
			if hasWindyBee(field) then
				Bosses.FightWindy(windy, field)
			end
		end
	end
	return true
end
