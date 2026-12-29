function Inventory.TrackBees()
	local conversionLink = Game.Events:FindFirstChild("BeeConversionLink")
	if State.workingbees or not conversionLink then
		return
	end
	State.workingbees = {}
	Connections:Add("workingbees", conversionLink.OnClientEvent:Connect(function(beeId, target)
		if not target then
			State.workingbees[beeId] = nil
			return
		end
		local bee = Game.LocalBees.GetByFEID(beeId)
		if bee and bee.OwnerID == LocalPlayer.UserId then
			State.workingbees[beeId] = os.clock()
			State.beelinkedat = os.clock()
		end
	end))
end

function Inventory.LoadBeeStats()
	Game:CacheUpdate("Modifiers")
	local stats = Game:Cache()
	local beeStats = {}
	for _, bee in ipairs(Game.LocalBees.GetOwnerBeeArrays()[LocalPlayer.UserId]) do
		beeStats[bee.FlyingEntity.ID] = {
			time = secureCall(Game.BeeStats.GetConversionSpeed, bee.File, stats),
			pollen = secureCall(Game.BeeStats.GetConversionRate, bee.File, stats, nil, true),
		}
	end
	State.beestats = beeStats
end

function Inventory.WaitForBees(convertStart, travelTime, broughtPollen)
	local coreStats = LocalPlayer.CoreStats
	local emptyAt = os.clock()
	local honeyAt = emptyAt
	local lastHoney = coreStats.Honey.Value
	local beeStats = State.beestats or {}
	local workingBees = State.workingbees or {}
	local tracked = next(workingBees) or (State.beelinkedat or 0) >= convertStart
	local bees = tracked and workingBees or beeStats
	local carried = 0
	for beeId in pairs(bees) do
		carried += beeStats[beeId] and beeStats[beeId].pollen or 0
	end
	local carriedShare = math.min(1, broughtPollen / math.max(carried, 1)) / State.capacity
	while distanceTo(LocalPlayer.SpawnPos.Value.Position, true) <= 9 do
		if coreStats.Pollen.Value > State.capacity * 0.01 then
			return true
		end
		if coreStats.Honey.Value > lastHoney then
			honeyAt = os.clock()
		end
		lastHoney = coreStats.Honey.Value
		local waited = os.clock() - emptyAt
		local balloon = hasHiveBalloon()
		local pollenPerSecond = 0
		for beeId, linkedAt in pairs(bees) do
			local bee = beeStats[beeId]
			local onBalloon = tracked and balloon and linkedAt > emptyAt
			if not Game.LocalBees.GetByFEID(beeId) then
				bees[beeId] = nil
			elseif bee and not onBalloon and waited < bee.time then
				pollenPerSecond += bee.pollen / (tracked and not balloon and bee.time - waited or bee.time)
			elseif bee and tracked and not balloon then
				pollenPerSecond += bee.pollen
			end
		end
		local tripTime = os.clock() - convertStart + travelTime
		local worthWaiting = pollenPerSecond * carriedShare * tripTime > 1
		if not next(beeStats) then
			worthWaiting = waited < 3
		end
		if not worthWaiting or os.clock() - honeyAt > 6 then
			return
		end
		RunService.Heartbeat:Wait()
	end
end

function convertHoney()
	local converting = false
	local convertStart = os.clock()
	local broughtPollen = LocalPlayer.CoreStats.Pollen.Value
	local travelTime
	Inventory.TrackBees()
	Threads:Add("beestats", Inventory.LoadBeeStats)
	local label = "Converting honey"
	local convertingBalloon = false
	if Settings.convert.convertHiveBalloon and hasHiveBalloon() then
		if Settings.convert.alwaysConvertBalloon then
			label = "Converting hive balloon"
			convertingBalloon = true
		else
			local allowed = Buffs.Balloon and Buffs.Balloon.Percent.Size.Y.Scale * 60 or 0
			if allowed <= Settings.convert.convertHiveBalloonAt
				or Settings.convert.convert6xBubbleBloat and Buffs.BubbleBloat and Buffs.BubbleBloat.Size.Y.Scale > 0.8 then
				label = "Converting hive balloon"
				convertingBalloon = true
			end
		end
	end
	Console.log(label)
	while not State.stop and (Settings.convert.convertHoney or Settings.convert.convertHiveBalloon)
		and (shouldConvert(nil, true) or convertingBalloon and Settings.convert.convertHiveBalloon and hasHiveBalloon())
		and RunService.Heartbeat:Wait() do
		local done = false
		local ok, result = pcall(function()
			closeGameWindows()
			if Settings.toys.enabled and (Settings.boosters.enabled2 and Settings.boosters.allowed) then
				useFieldBoosters(nil, true)
			end
			if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
				State.task = "Going to hive"
				goTo(LocalPlayer.SpawnPos.Value.Position + Vector3.new(0, 0, Settings.vars.movement == "Tween" and 8 or 0), "Hive")
				if Settings.vars.movement == "Tween" and distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
					getHumanoid():MoveTo(LocalPlayer.SpawnPos.Value.Position + Vector3.new(0, 0, 8))
					task.wait(0.5)
				end
				while true do
					local noDistanceTo = not distanceTo
					if not noDistanceTo then
						break
					end
					if distanceTo(noDistanceTo, true) > 9 then
						getHumanoid():MoveTo(LocalPlayer.SpawnPos.Value.Position + Vector3.new(0, 0, 8))
						task.wait(0.5)
					end
				end
			end
			if Settings.convert.convertHiveBalloon and (Settings.convert.useEnzymesBalloon and hasHiveBalloon()) then
				useMaterials({ Skip = true, Enzymes = true })
			end
			if Settings.beesmas.coolbreeze and not Buffs.CoolBreeze then
				if Cache.Materials.snowflake then
					local snowflake = Cache.Materials.snowflake
					if os.time() - snowflake > 3 and Inventory:Use("Snowflake", true) then
						Cache.Materials.snowflake = os.time()
					end
				elseif Inventory:Use("Snowflake", true) then
					Cache.Materials.snowflake = os.time()
				end
			end
			travelTime = travelTime or os.clock() - convertStart
			logActivity(2, label)
			local buttonText = Interface:pressActivateButton()
			if buttonText == "To Make Honey, Collect Pollen From Flower Fields" then
				done = true
				return
			end
			if buttonText ~= "Stop Making Honey" then
				secureCall(Game.Hives, LocalPlayer, State.hive.Platform.Value)
				local startTime = os.clock()
				while Interface:pressActivateButton() ~= "Stop Making Honey" and os.clock() - startTime < 2 do
					RunService.Heartbeat:Wait()
				end
				if Interface:pressActivateButton() ~= "Stop Making Honey" then
					Console.warn("Failed to press convert button")
					Console.warn("Debug:", Interface:pressActivateButton())
				else
					converting = true
				end
				return
			end
			converting = true
			if Settings.convert.festivegift then
				for token in pairs(Objects.tokens) do
					local allowed = token.Name == true and token.Icon == "rbxassetid://2652424740"
						or token.Name ~= true and token.FrontDecal.Texture == "rbxassetid://2652424740"
					if allowed and (LocalPlayer.SpawnPos.Value.Position - token.Position).magnitude < 25 then
						farmFor({
							ignoreflower = true,
							ignorefield = true,
							ignoreprio = true,
							origin = LocalPlayer.SpawnPos.Value.Position,
							range = 25,
							loot2 = true,
							loot = true,
						}, 12)
						return
					end
				end
			end
		end)
		if ok or result == "return" or string.find(result, "invalid key to 'next'", 1, true) then
			if not done then
				local waitStart = os.clock()
				local hadPollen = LocalPlayer.CoreStats.Pollen.Value > 0
				while os.clock() - waitStart < 1 and (not hadPollen or LocalPlayer.CoreStats.Pollen.Value > 0) do
					RunService.Heartbeat:Wait()
				end
				logActivity(2)
				continue
			end
		else
			task.wait()
			Console.warn(result)
			task.wait(1)
			task.wait(1)
			logActivity(2)
			continue
		end
		break
	end
	if not converting then
		task.wait(1)
	elseif Inventory.WaitForBees(convertStart, travelTime, broughtPollen) then
		return convertHoney()
	end
	State.conversions = State.conversions + 1
end
