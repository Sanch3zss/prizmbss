function Quests.FindToolShop(toolName)
	local shopName = nil
	for _, shop in ipairs(workspace.Shops:GetChildren()) do
		if shop.Items:FindFirstChild(toolName) then
			shopName = shop.Name
		end
	end
	return shopName
end

function Quests.CanEnterShop(shopName)
	return shopName == "BasicShop" or shopName == "GummyBearShop" or shopName == "ProShop" and State.bees >= 10
		or shopName == "Mountaintop" and State.bees >= 25 or shopName == "Petal Shop" and State.bees >= 35
		or shopName == "BlueHQ" and State.bluehq or shopName == "RedHQ" and State.redhq
end

function Quests.GoToShop(shopName)
	for i = 1, 4 do
		local arrived = pcall(function()
			if shopName == "GummyBearShop" then
				SpecialMoves["Glue Dispenser"](ShopPositions.GummyBearShop)
			else
				goTo(ShopPositions[shopName], shopName)
			end
		end)
		if arrived then
			task.wait(0.25)
			return
		end
	end
	task.wait(1)
	error("return", 0)
end

function Quests.EquipTool(toolName)
	local autoquest = Settings.autoquest
	if LocalPlayer.Character:FindFirstChild(toolName) or autoquest.oldtool or not table.find(Game:Cache().Collectors, toolName) then
		return
	end
	local shopName = Quests.FindToolShop(toolName)
	if shopName == "GummyBearShop" or shopName == "Petal Shop" or not Quests.CanEnterShop(shopName) then
		return
	end
	Quests:Status("Auto Quest: Equipping", toolName)
	Quests.GoToShop(shopName)
	Game:Event("ItemPackageEvent", "Equip", { Type = toolName, Category = "Collector" })
	Game:CacheUpdate()
	if not autoquest.oldtool then
		autoquest.oldtool = Game:Cache("EquippedCollector")
		saveConfig()
	end
end

function Quests.ReturnOldTool()
	local autoquest = Settings.autoquest
	local toolName = autoquest.oldtool
	if not toolName or LocalPlayer.Character:FindFirstChild(toolName) or not table.find(Game:Cache().Collectors, toolName) then
		return
	end
	local shopName = Quests.FindToolShop(toolName)
	if not Quests.CanEnterShop(shopName) then
		return
	end
	Quests:Status("Auto Quest: Equipping", toolName, "(Last Tool)")
	Quests.GoToShop(shopName)
	Game:Event("ItemPackageEvent", "Equip", { Type = toolName, Category = "Collectors" })
	Game:CacheUpdate()
	autoquest.oldtool = false
	saveConfig()
	if shopName == "GummyBearShop" then
		task.wait(0.5)
		getHumanoid().Health = 0
		LocalPlayer.CharacterAdded:Wait()
		task.wait(1)
	end
end

function Quests.DoAction(entry, farmOptions)
	local kind = entry.Type
	if kind == "Ant" then
		doAntChallenge()
	elseif kind == "Mob" or kind == "Rage" then
		local farmField = fieldPart
		if Quests.FightBugs(entry) then
			error("return", 0)
		elseif farmField then
			setField(farmField.Name)
		end
	elseif kind == "Feed" or kind == "RJ" then
		if not Quests.feedtime or os.clock() - Quests.feedtime > 3 then
			Quests.feedtime = os.clock()
			if kind == "Feed" then
				Quests.FeedBee(entry)
			else
				Quests.RollJelly(entry)
			end
		end
	elseif kind == "Donate" then
		Quests.DonateItem(entry)
	elseif kind == "Toy" then
		Quests.UseToy(entry)
	elseif kind == "Match" then
		Quests.PlayMatches()
	elseif kind == "Puffshrooms" then
		farmPuffshrooms(findInText(unlockedFields, entry.Description, true) or true)
	elseif kind == "Craft" then
		if State.bees >= 15 and (not getCachedTime("Blender") or os.time() > getCachedTime("Blender"))
			and not workspace.Gates["Badge Build Gate"].Door.CanCollide then
			useBlender("Gumdrops", entry.Progress[3] - entry.Progress[2], true, "Auto Quest:")
		end
	elseif kind == "Share" then
		if Inventory:Has({ ["Jelly Beans"] = 1 }) then
			Quests.ShareJellyBeans(entry, farmOptions)
		end
	elseif kind == "Meteors" then
		if State.bees >= 15 and (Settings.vars.cannon or Settings.vars.movement == "Tween") then
			ToyUser:Do("Mythic Meteor Shower")
		end
	elseif kind == "Coconuts" then
		if Settings.autoquest.usecoconuts and fieldPart and fieldAt(getRoot().Position) == fieldPart
			and (not Quests.coconuttime or os.clock() - Quests.coconuttime > 12) and Inventory:Use("Coconut", true) then
			Quests.coconuttime = os.clock()
		end
	elseif kind == "Stickers" then
		if Settings.vars.movement == "Tween" then
			for _, sticker in ipairs(workspace.HiddenStickers:GetChildren()) do
				if not Quests.triedstickers[sticker] then
					Quests.triedstickers[sticker] = true
					Objects.stickers[sticker] = true
				end
			end
			collectHiddenSticker()
		end
	elseif kind == "Tool" then
		Quests.EquipTool(entry.Tool)
	end
end

function Quests.DoActions(actionTasks, farmOptions)
	table.sort(actionTasks, function(left, right)
		return left.Type == "Ant" and right.Type == "Rage"
	end)
	local toolNeeded = false
	for _, entry in ipairs(actionTasks) do
		toolNeeded = toolNeeded or entry.Type == "Tool"
		Quests.DoAction(entry, farmOptions)
	end
	if not toolNeeded then
		Quests.ReturnOldTool()
	end
end
