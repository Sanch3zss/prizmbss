function Bosses.CanFight(timeName, spawner)
	local lastTry = ToyUser.time[timeName]
	return (not lastTry or os.clock() - lastTry > 600) and not isMobReady(spawner)
end

function Bosses.KillKingBeetle()
	Bosses.EquipDemonMask("King Beetle")
	State.task = "Killing King Beetle"
	Console.log("Killing King Beetle")
	goTo(Vector3.new(182, 9, 150), "King Beetle")
	local beetle = Bosses.WaitForAttacking(Objects.kingbeetle, 2)
	if not beetle then
		ToyUser.time.kingbeetle = os.clock()
		return false
	end
	local path = {
		{ Vector3.new(132, 5, 160), Vector3.new(122, 5, 180) },
		{ Vector3.new(132, 5, 220), Vector3.new(182, 5, 240) },
		{ Vector3.new(232, 5, 220), Vector3.new(242, 5, 180) },
		{ Vector3.new(232, 5, 160), Vector3.new(182, 5, 150) },
	}
	local side = 0
	local startTime = os.clock()
	State.stopfasttween = true
	logActivity(3, "Killing King Beetle")
	while beetle.Parent and getHumanoid().Health ~= 0 and os.clock() - startTime < 300 and RunService.Heartbeat:Wait() do
		Bosses.TryStep(function()
			side = side % #path + 1
			for _, position in ipairs(path[side]) do
				walkTo(position, true, 8)
			end
			task.wait(1)
		end)
	end
	if getHumanoid().Health == 0 or os.clock() - startTime >= 300 then
		ToyUser.time.kingbeetle = os.clock()
		State.stopfasttween = nil
		return false
	end
	Bosses.Loot(5, Vector3.new(178, 5, 188), 50)
	State.stopfasttween = nil
	return true
end

function Bosses.KillTunnelBear()
	local walking = Settings.vars.movement == "Walk"
	Bosses.EquipDemonMask("Tunnel Bear")
	if walking then
		Bosses.PlacePlatform(Vector3.new(284.25, 75, -61), Vector3.new(10, 1, 30), Vector3.new(135, 0, 0))
	end
	logActivity(3, "Killing Tunnel Bear")
	Console.log("Killing Tunnel Bear")
	local entrance = Vector3.new(403, 7, -37)
	goTo(entrance, "Tunnel Bear")
	local startTime = os.clock()
	local bear, root = Bosses.WaitForAttacking(Objects.tunnelbear, 2, true)
	if not bear then
		if walking then
			Bosses.Respawn()
		end
		ToyUser.time.tunnelbear = os.clock()
		return false
	end
	local path = {
		{ Vector3.new(50, 0, 0) },
		{ Vector3.new(100, 0, 0) },
		{ Vector3.new(150, 0, 0) },
		{ Vector3.new(150, 0, -22), Vector3.new(100, 0, -22) },
		{ Vector3.new(50, 0, -22) },
		{ Vector3.new(0, 0, -22) },
		{ Vector3.new(0, 0, 0), Vector3.new(50, 0, 0) },
	}
	local step = 8
	State.stopfasttween = true
	while bear.Parent and getHumanoid().Health ~= 0 and os.clock() - startTime < 150 and RunService.Heartbeat:Wait() do
		Bosses.TryStep(function()
			if step >= 8 then
				walkTo(entrance, true, 8)
				step = 0
				return
			end
			for _, offset in ipairs(path[step] or {}) do
				walkTo(entrance + offset, true, 8)
			end
			if step == 7 then
				step = 1
			end
		end)
		while bear.Parent and distanceTo(root.Position, true) > 25 and getHumanoid().Health ~= 0 and os.clock() - startTime < 150 do
			RunService.Heartbeat:Wait()
		end
		step += 1
	end
	if walking and os.clock() - startTime >= 150 then
		Bosses.Respawn()
	end
	if getHumanoid().Health == 0 or os.clock() - startTime >= 150 then
		ToyUser.time.tunnelbear = os.clock()
		State.stopfasttween = nil
		return false
	end
	Bosses.Loot(10, Vector3.new(550, 5, -50), 200)
	State.stopfasttween = nil
	if walking then
		Bosses.Respawn()
	end
	return true
end


function Bosses.KillSnowbear()
	local snowbear, root = nil, nil
	for object in pairs(Objects.snowbear) do
		local target = object:FindFirstChild("Target")
		if target and target.Value and target.Value.Name == LocalPlayer.Name then
			root = Bosses.WaitForRoot(object, 1)
			if root then
				snowbear = object
				break
			end
		end
	end
	if not snowbear then
		if ToyUser:Do("Snowbear", true) then
			Bosses.EquipDemonMask("Snowbear")
			if ToyUser:Do("Snowbear") and Bosses.WaitForAttacking(Objects.snowbear, 4) then
				return false
			end
		end
		return true
	end
	Bosses.EquipDemonMask("Snowbear")
	logActivity(3, "Killing Snowbear")
	Console.log("Killing Snowbear")
	Bosses.CountKill("Total Boss Kills")
	setField("Spider Field")
	local startTime = os.clock()
	while snowbear.Parent and os.clock() - startTime < 60 and RunService.Heartbeat:Wait() do
		goToField()
		local stingers, starsaw = Bosses.GetWeapons("Snowbear")
		if stingers or starsaw then
			useMaterials({ Skip = true, Stingers = stingers, Starsaw = starsaw })
		end
		farmStep({
			loot = true,
			avoid = { [root.Position] = root.Size.X + 20 },
		})
	end
	local lootTime = os.clock()
	while os.clock() - lootTime < 8 and RunService.Heartbeat:Wait() do
		goToField()
		farmStep({ ignoreprio = true, loot = true })
	end
	return true
end


function killBosses()
	local combat = Settings.combat
	local bees = State.bees
	if Settings.stickbug.enabled and Settings.vars.movement == "Tween" then
		doStickBug()
	end
	if combat.killkingbeetle and (not combat.babylove or Buffs.BabyLove)
		and Bosses.CanFight("kingbeetle", Spawners["King Beetle Cave"]) and not Bosses.KillKingBeetle() then
		return killBosses()
	end
	if combat.killtunnelbear and bees >= 15 and (not combat.babylove or Buffs.BabyLove)
		and Bosses.CanFight("tunnelbear", Spawners.TunnelBear) and not Bosses.KillTunnelBear() then
		return killBosses()
	end
	if combat.killcrab and bees == 35 and Bosses.CanFight("crab", Spawners.CoconutCrab) and not Bosses.KillCrab() then
		return killBosses()
	end
	if (combat.killcommando or combat.commandohelp) and Settings.vars.movement == "Tween" then
		killCommando()
	end
	if Settings.beesmas.snowbear and bees >= 5 and not Bosses.KillSnowbear() then
		return killBosses()
	end
	if Settings.ant.enabled and bees >= 20 then
		doAntChallenge()
	end
	if combat.killmondochick and bees >= 25 then
		killMondo()
	end
	if combat.killvicious and not Bosses.KillVicious() then
		return killBosses()
	end
	if combat.killwindy and not Bosses.KillWindy() then
		return killBosses()
	end
end
