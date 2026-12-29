function useInstantConverter()
	if questNeeds("Hive") then
		return
	end

	local function inField()
		return fieldPart and fieldAt(getRoot().Position) == fieldPart
	end

	local function useNearbyToy(toyName)
		if not ToyUser:Do(toyName, true) then
			return false
		end
		if Settings.convert.convertField and not inField() and distanceTo(workspace.Toys[toyName].Platform.Position) >= 20 then
			return false
		end
		return ToyUser:Do(toyName)
	end

	local challenge = gameFrames.RBChallenge
	local inChallenge = challenge.Visible and challenge.Position.X.Scale <= 0.9
	if Settings.convert.instantType["Honey Wreath"] and not inChallenge then
		local used = useNearbyToy("Honey Wreath")
		if used == "error" then
			Settings.convert.instantType["Honey Wreath"] = nil
			Controls["Instant Convert Type"].Set(Settings.convert.instantType)
		elseif used then
			return true
		end
	end
	if Settings.convert.instantType["Micro Converter"] and inField() and Inventory:Use("Micro-Converter", true) then
		Cache.Materials.microconverter = os.time()
		return true
	end
	if Settings.convert.instantType["Ticket Converters"] and Inventory:Has({ Ticket = 1 }) then
		if useNearbyToy("Instant Converter") or State.bees >= 10 and useNearbyToy("Instant Converter B")
			or State.bees >= 25 and useNearbyToy("Instant Converter C") then
			return true
		end
	end
end

function Inventory.TrackCapacity()
	local capacity = LocalPlayer.CoreStats.Capacity.Value
	if not State.capacity or capacity >= State.capacity or os.clock() - State.capacityseen > 3 then
		State.capacity = capacity
		State.capacityseen = os.clock()
	end
	local character = LocalPlayer.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not State.farmfield or not rootPart then
		return
	end
	if fieldAt(rootPart.Position) ~= State.farmfield then
		State.leftfarmfield = os.clock()
	elseif not State.leftfarmfield or os.clock() - State.leftfarmfield > 2 then
		State.farmcapacity = State.capacity
	end
end

Threads:Add("capacity", function()
	while RunService.Heartbeat:Wait() do
		Inventory.TrackCapacity()
	end
end)

function getPollenPercent(farmCapacity)
	Inventory.TrackCapacity()
	local capacity = math.max(State.capacity, farmCapacity or 0)
	local ratio = LocalPlayer.CoreStats.Pollen.Value / capacity * 100
	if Settings.convert.waitBeforeConverting then
		if not State.lastfullbag and Settings.convert.convertHoneyAt <= ratio then
			State.lastfullbag = os.clock()
			return ratio
		end
		if ratio < Settings.convert.convertHoneyAt then
			State.lastfullbag = nil
			return ratio
		end
	end
	return ratio
end

function hasHiveBalloon()
	local spawnX = LocalPlayer.SpawnPos.Value.Position.X
	for _, hiveBalloon in ipairs(workspace.Balloons.HiveBalloons:GetChildren()) do
		local balloonRoot = hiveBalloon:FindFirstChild("BalloonRoot")
		if balloonRoot and math.abs(balloonRoot.Position.X - spawnX) < 3 then
			return true
		end
	end
end
