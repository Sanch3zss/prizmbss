function Quests.DonateItem(entry)
	if not getCachedTime("Wind Shrine") then
		local lastDonation = Game:Cache({ "SystemTimes", "WindShrine" })
		if lastDonation and workspace:GetServerTimeNow() - lastDonation < 3600 then
			setCachedTime("Wind Shrine", os.time() + 3600 - (workspace:GetServerTimeNow() - lastDonation))
		end
	end
	if getCachedTime("Wind Shrine") and os.time() <= getCachedTime("Wind Shrine") then
		return
	end
	local itemName = findInText(Quests.shrineitems, entry.Description)
	local current, needed = Quests.GetTaskNumbers(entry)
	if itemName and current and needed then
		itemName = questItemNames[itemName] or itemName
		if Inventory:Has({ [itemName] = needed - current }) then
			donateToWindShrine(itemName, needed - current)
		end
	end
end

function Quests.UseToy(entry)
	local redAllowed = State.bees >= 15 and State.redhq
	for _, toy in ipairs({
		{ "Blue Field Booster", State.bluehq },
		{ "Red Field Booster", redAllowed },
		{ "Field Booster", State.bees >= 25 },
		{ "Blue Portal", State.bluehq },
		{ "Red Portal", redAllowed },
	}) do
		local toyName, allowed = toy[1], toy[2]
		if allowed and string.find(entry.Description, toyName) then
			local toysText, toyColor = secureCall(Game.ToysText, LocalPlayer, workspace.Toys[toyName])
			if toysText and toyColor ~= "Red" then
				ToyUser:Do(toyName)
				if string.find(toyName, "Portal") then
					error("return", 0)
				end
			end
			return
		end
	end
end

function Quests.PlayMatches()
	local honey = LocalPlayer.CoreStats.Honey.Value
	local bees = State.bees
	if bees >= 30 and honey > 5000000 and (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5)
		and (Settings.vars.movement == "Tween" or getHumanoid().WalkSpeed < 50) then
		ToyUser:Do("Night Memory Match")
	end
	if bees >= 10 and honey > 25000 then
		ToyUser:Do("Memory Match")
	end
	if bees >= 15 and honey > 500000 then
		ToyUser:Do("Mega Memory Match")
	end
	if bees == 35 and honey > 25000000 then
		ToyUser:Do("Extreme Memory Match")
	end
end

function Quests.FaceFieldCenter(field)
	local center = field.Position
	local halfSize = field.Size / 2
	walkTo(Vector3.new(center.X + halfSize.X, center.Y, center.Z + halfSize.Z), true, 8)
	if Settings.face.method == "BodyGyro" then
		State.stopface = true
		State.questgyro = true
		local root = getRoot()
		local bodyGyro = State.gyro
		if not bodyGyro then
			bodyGyro = create("BodyGyro", { D = 0, P = 5000, Parent = root })
			State.gyro = bodyGyro
		end
		bodyGyro.MaxTorque = Vector3.new(0, math.huge, 0)
		bodyGyro.CFrame = CFrame.new(root.Position, center)
		task.wait(0.5)
		bodyGyro:Destroy()
		State.gyro = nil
		State.stopface = nil
		State.questgyro = nil
		return
	end
	if UserInputService.MouseIcon ~= "rbxasset://textures/MouseLockedCursor.png" then
		Interface.prepareInput()
		Interface.pressKey(Enum.KeyCode.LeftShift)
	end
	local camera = workspace.CurrentCamera
	camera.CFrame = CFrame.lookAt(camera.CFrame.Position, Vector3.new(center.X, camera.CFrame.Position.Y - 30, center.Z))
	task.wait(0.2)
	if UserInputService.MouseIcon == "rbxasset://textures/MouseLockedCursor.png" then
		Interface.prepareInput()
		Interface.pressKey(Enum.KeyCode.LeftShift)
	end
end

function Quests.ShareInField(entry, field, amount, farmOptions)
	local function farm()
		if Settings.combat.avoidmobs then
			fightNearbyBugs()
		end
		if Settings.face.shiftlock then
			Interface:handleShiftLock(true)
		end
		logActivity(3, "Sharing Jelly Beans")
		farmStep(farmOptions)
	end

	local function getBeansLeft()
		local stats = Game:Cache()
		for _, activeQuest in ipairs(stats.Quests.Active) do
			local quest = secureCall(Game.Quests.Get, nil, activeQuest.Name)
			if quest and not quest.Hidden and quest.Name == entry.Title then
				local progress = secureCall(Game.Quests.Progress, nil, quest.Name, stats)
				for index, taskProgress in pairs(type(progress) == "table" and progress or {}) do
					if quest.Tasks[index].Type == "Share Jelly Beans" and taskProgress[2] and taskProgress[3] then
						return taskProgress[3] - taskProgress[2]
					end
				end
			end
		end
	end

	local startTime = os.clock()
	local checkProgress = false
	while amount > 0 and os.clock() - startTime < 300 and RunService.Heartbeat:Wait() do
		setField(field.Name)
		goToField()
		local lastUse = Cache.Materials["Jelly Beans"]
		if lastUse and os.time() - lastUse <= 30 then
			if checkProgress and os.time() - lastUse > 15 then
				checkProgress = false
				local left = getBeansLeft()
				if left then
					Console.log("Amount shared:", amount - left)
					if left == amount then
						farm()
						break
					end
					amount = left
				end
			end
			farm()
		else
			Quests.FaceFieldCenter(field)
			Console.log("Jelly beans left to share:", amount)
			Inventory:Use("Jelly Beans", 1)
			Cache.Materials["Jelly Beans"] = os.time()
			saveConfig(true)
			task.wait(6)
			if not Inventory:Has({ ["Jelly Beans"] = 1 }) then
				break
			end
			checkProgress = true
			farm()
		end
	end
	error("return", 0)
end

function Quests.ShareJellyBeans(entry, farmOptions)
	local current, needed = Quests.GetTaskNumbers(entry)
	if not current or not needed then
		return
	end
	Quests.players = Quests.players or {}
	for _, player in ipairs(game.Players:GetPlayers()) do
		local seen = Quests.players[player.Name]
		local character = workspace:FindFirstChild(player.Name)
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if player ~= LocalPlayer and root and (not seen or os.clock() - seen.time > 3) then
			Quests.players[player.Name] = { time = os.clock(), pos = root.Position }
		end
	end
	for playerName, seen in pairs(Quests.players) do
		local character = workspace:FindFirstChild(playerName)
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position - seen.pos).magnitude > 5 then
			local field = fieldAt(root.Position)
			if field and unlockedFields[field.Name] then
				Quests:Status("Auto Quest: Sharing jelly beans with", playerName, "in", field.Name)
				Quests.ShareInField(entry, field, needed - current, farmOptions)
			end
		end
	end
end

function Quests.FightBugs(entry)
	local function wanted(text)
		return entry.Type == "Rage" or string.find(entry.Description, text)
	end

	local function report(bug)
		Quests:Status((entry.Type == "Mob" and "Auto Quest: Defeating " or "Auto Quest: Collecting rage tokens from ") .. bug, "(" .. entry.Title .. ")")
	end

	if entry.Type == "Rage" and State.bees >= 15 and not isMobReady(Spawners.StumpSnail) then
		report("Stump Snail")
		killStumpSnail(true)
	end
	if State.bees >= 15 and wanted("Werewolf") and not isMobReady(Spawners.WerewolfCave) then
		report("Werewolf")
		if killBugs("WerewolfCave") then
			return true
		end
	end
	if State.bees >= 15 and wanted("Mantis") and not isMobReady(Spawners.ForestMantis1) then
		report("Mantis")
		if killBugs("ForestMantis1", "ForestMantis2") then
			return true
		end
	end
	if State.bees >= 15 and wanted("Scorpion") and not isMobReady(Spawners.RoseBush) then
		report("Scorpion")
		if killBugs("RoseBush", "RoseBush2") then
			return true
		end
	end
	if wanted("Ladybug") and (not isMobReady(Spawners.MushroomBush) or not isMobReady(Spawners["Ladybug Bush"])) then
		report("Ladybug")
		local mushroom = killBugs("MushroomBush")
		local clover = killBugs("Ladybug Bush", "Rhino Bush")
		if mushroom or clover then
			return true
		end
	end
	if wanted("Rhino Beetle") and (not isMobReady(Spawners["Rhino Bush"]) or not isMobReady(Spawners["Rhino Cave 1"])
		or State.bees >= 5 and not isMobReady(Spawners["Rhino Cave 2"]) or State.bees >= 10 and not isMobReady(Spawners.PineappleBeetle)) then
		report("Rhino Beetle")
		local clover = killBugs("Rhino Bush", "Ladybug Bush")
		local blueFlower = killBugs("Rhino Cave 1")
		local bamboo = State.bees >= 5 and killBugs("Rhino Cave 2", "Rhino Cave 3")
		local pineapple = State.bees >= 10 and killBugs("PineappleBeetle", "PineappleMantis1")
		if clover or blueFlower or bamboo or pineapple then
			return true
		end
	end
	if State.bees >= 10 and wanted("Mantis") and not isMobReady(Spawners.PineappleMantis1) then
		report("Mantis")
		if killBugs("PineappleMantis1", "PineappleBeetle") then
			return true
		end
	end
	if State.bees >= 5 and wanted("Spider") and not isMobReady(Spawners["Spider Cave"]) then
		report("Spider")
		if killBugs("Spider Cave") then
			return true
		end
	end
	if State.bees >= 5 and wanted("Ladybug") and not isMobReady(Spawners["Ladybug Bush 2"]) then
		report("Ladybug")
		if killBugs("Ladybug Bush 2", "Ladybug Bush 3") then
			return true
		end
	end
	return false
end
