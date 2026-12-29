function donateToWindShrine(itemName, amount)
	local key
	local shrineitem = itemName
	local shrineamount = amount
	if not getCachedTime("Wind Shrine") then
		local stats = Game:Cache({ "SystemTimes", "WindShrine" })
		if stats and workspace:GetServerTimeNow() - stats < 3600 then
			setCachedTime("Wind Shrine", os.time() + 3600 - (workspace:GetServerTimeNow() - stats))
			return
		end
	end
	if getCachedTime("Wind Shrine") and os.time() <= getCachedTime("Wind Shrine") then
		return
	end
	local jump = false
	if not shrineitem and Settings.combat.donatevials then
		shrineamount = Inventory:Get("Cloud Vial")
		if shrineamount and shrineamount >= 3 then
			shrineitem = "Cloud Vial"
			jump = true
		end
	end
	if not jump and (not shrineitem and Settings.toys.windshrine) then
		shrineamount = Inventory:Get(Settings.toys.shrineitem)
		if shrineamount then
			shrineitem = Settings.toys.shrineitem
			shrineamount = Settings.toys.shrineamount
		end
	end
	if shrineitem then
		if Inventory.names then
			key = nil
			for key2, name in pairs(Inventory.names) do
				if name == shrineitem then
					key = key2
				else
					key = nil
					continue
				end
				break
			end
		else
			local eggTypes = secureCall(Game.EggTypes)
			Inventory.names = {}
			key = nil
			for key2, eggType in pairs(eggTypes) do
				Inventory.names[key2] = eggType.DisplayName
				if eggType.DisplayName == shrineitem then
					key = key2
				end
			end
		end
		if not key then
			Console.warn("Failed to find egg type for", shrineitem)
			setCachedTime("Wind Shrine", os.time() + 60)
			return
		end
	else
		return
	end
	local platformPosition = workspace.NPCs["Wind Shrine"].Platform.Position
	logActivity(3, "Donating to Wind Shrine")
	Console.log("Donating x" .. shrineamount, shrineitem)
	goTo(platformPosition + Vector3.new(0, 10, 0), "Wind Shrine")
	setCachedTime("Wind Shrine", os.time() + 3600)
	Game:Event("WindShrineDonation", key, shrineamount)
	task.wait(0.5)
	Game:Event("WindShrineTrigger")
	task.wait(0.5)
	farmFor({
		ignoreflower = true,
		ignorefield = true,
		ignoreprio = true,
		origin = platformPosition,
		range = 50,
		loot2 = true,
		loot = true,
	}, 20)
end
