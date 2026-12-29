function killCommando()
	local combat = Settings.combat
	if ToyUser.time.commando and os.clock() - ToyUser.time.commando < 600 then
		return
	end
	local canSpawn = combat.killcommando and not isMobReady(Spawners["Commando Chick"])
	local othersCommando = nil
	if not canSpawn and combat.commandohelp then
		for commando in pairs(Objects.commando) do
			if Bosses.WaitForRoot(commando, 1) then
				othersCommando = commando
				break
			end
		end
	end
	if not canSpawn and not othersCommando then
		return
	end
	Bosses.EquipDemonMask("Commando Chick")

	if othersCommando then
		goTo(Vector3.new(470, 49, 165))
		while othersCommando.Parent and getHumanoid().Health ~= 0 do
			RunService.Heartbeat:Wait()
		end
		canSpawn = combat.killcommando and not isMobReady(Spawners["Commando Chick"])
		if getHumanoid().Health == 0 then
			ToyUser.time.commando = os.clock()
			return
		end
		local startTime = os.clock()
		while not canSpawn do
			if os.clock() - startTime >= 4 or not RunService.Heartbeat:Wait() then
				return
			end
			for commando in pairs(Objects.commando) do
				if Bosses.WaitForRoot(commando, 4) then
					canSpawn = true
					break
				end
			end
		end
		killCommando()
		return
	end

	logActivity(3, "Killing Commando Chick")
	Console.log("Killing Commando Chick")
	fieldCenter = Vector3.new(530, 48, 160)
	fieldSize = Vector3.new(75, 0, 75)
	fieldName = nil
	local useTween = combat.commandomethod == "Tween"
	local platformPosition = Vector3.new(530, 68, 160)
	local platform
	local fightPosition = fieldCenter
	local hidePosition = Vector3.new(465, 60, 160)
	if useTween then
		fightPosition = platformPosition + Vector3.new(0, 5, 0)
		hidePosition = Vector3.new(455, 73, 160)
		platform = Bosses.PlacePlatform(platformPosition, fieldSize + Vector3.new(125, 1, 10))
		if distanceTo(platformPosition) > 50 then
			goTo(Vector3.new(345, 87, 191))
			task.wait(8)
		end
	end
	goTo(fightPosition)
	local commando, root = Bosses.WaitForAttacking(Objects.commando, 2, true)
	if not commando then
		ToyUser.time.commando = os.clock()
		return
	end

	local function waitOutShell()
		local emote = commando:FindFirstChild("Emote")
		if not emote or emote.Value ~= "Hide" then
			return
		end
		goTo(hidePosition)
		local startTime = os.clock()
		while commando.Parent and os.clock() - startTime < 4 do
			RunService.Heartbeat:Wait()
		end
		goTo(fightPosition)
		local newCommando, newRoot = Bosses.WaitForAttacking(Objects.commando, 4, true)
		commando = newCommando or {}
		root = newRoot or root
	end

	while commando.Parent and getHumanoid().Health ~= 0 and RunService.Heartbeat:Wait() do
		if combat.commandoshell then
			waitOutShell()
		end
		if useTween and math.abs(getRoot().Position.Y - platformPosition.Y) > 10 then
			goTo(fightPosition)
		end
		local avoid = {}
		if not useTween then
			avoid[root.Position] = 20
		end
		for grenade in pairs(Objects.grenades) do
			avoid[grenade] = 15
		end
		local stingers, starsaw = Bosses.GetWeapons("Commando Chick")
		if stingers or starsaw then
			useMaterials({ Skip = true, Stingers = stingers, Starsaw = starsaw })
		end
		if useTween then
			farmStep({
				origin = root.Position,
				loot = true,
				range = 30,
				avoid = avoid,
				ignorefield = true,
				checkheight = true,
			})
		else
			farmStep({ loot = true, avoid = avoid, ignorefield = true })
		end
	end

	local killed = getHumanoid().Health ~= 0
	if useTween then
		platform:Destroy()
		killed = false
		for i = 1, 4 do
			killed = killed or pcall(goTo, fieldCenter)
		end
	end
	if killed then
		Bosses.Loot(4, fieldCenter, 30)
	else
		ToyUser.time.commando = os.clock()
	end
end
