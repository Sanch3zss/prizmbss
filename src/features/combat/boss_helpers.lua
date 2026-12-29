Bosses = {}

function Bosses.EquipDemonMask(bossName)
	local combat = Settings.combat
	if combat.demonmask and combat.dmwhitelist and combat.dmwhitelist[bossName]
		and not LocalPlayer.Character:FindFirstChild("Demon Mask") then
		equipMask("Demon Mask")
	end
end

function Bosses.GetWeapons(bossName)
	local combat = Settings.combat
	local stingers = combat.stingers and combat.wlstingers and combat.wlstingers[bossName]
	local starsaw = combat.starsaw and combat.wlstarsaw and combat.wlstarsaw[bossName]
	return stingers, starsaw
end

function Bosses.PlacePlatform(position, size, orientation)
	local platform = State.platform
	if platform and platform.Parent then
		platform.Orientation = orientation or Vector3.new(0, 0, 0)
		platform.Size = size
		platform.Position = position
		return platform
	end
	State.platform = create("Part", {
		Anchored = true,
		CanCollide = true,
		Transparency = 1,
		Orientation = orientation or Vector3.new(0, 0, 0),
		Size = size,
		Position = position,
		Parent = workspace,
	})
	return State.platform
end

function Bosses.WaitForRoot(boss, timeout)
	local startTime = os.clock()
	local root = boss:FindFirstChild("HumanoidRootPart")
	while not root and boss.Parent and os.clock() - startTime < timeout do
		root = boss:FindFirstChild("HumanoidRootPart")
		RunService.Heartbeat:Wait()
	end
	return boss.Parent and root
end

function Bosses.FindAttacking(bosses, needsRoot)
	for boss in pairs(bosses) do
		local target = boss:FindFirstChild("Target")
		local root = boss:FindFirstChild("HumanoidRootPart")
		if (root or not needsRoot) and target and target.Value and target.Value.Name == LocalPlayer.Name then
			return boss, root
		end
	end
end

function Bosses.WaitForAttacking(bosses, timeout, needsRoot)
	local startTime = os.clock()
	while os.clock() - startTime < timeout and RunService.Heartbeat:Wait() do
		local boss, root = Bosses.FindAttacking(bosses, needsRoot)
		if boss then
			return boss, root
		end
	end
end

function Bosses.CountKill(name)
	local stats = Webhook.stats
	stats[name] = stats[name] + 1
end

function Bosses.Loot(duration, origin, range)
	Bosses.CountKill("Total Boss Kills")
	collectMobLoot(origin, os.clock(), range, duration)
end

function Bosses.Respawn()
	getHumanoid().Health = 0
	LocalPlayer.CharacterAdded:Wait()
	task.wait(1)
end

function Bosses.TryStep(step)
	local ok, result = pcall(step)
	if not ok and result ~= "return" then
		task.wait()
		Console.warn(result)
	end
end
