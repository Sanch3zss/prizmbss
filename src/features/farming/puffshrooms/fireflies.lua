function nearestFirefly(ignored)
	local best = nil
	for firefly in pairs(Objects.fireflies) do
		local entry = ignored and ignored[firefly]
		if not entry or os.clock() - entry > 2 then
			local bodyVelocity = firefly:FindFirstChild("BodyVelocity")
			if bodyVelocity and bodyVelocity.Velocity == Vector3.new(0, 0, 0) then
				local distance = distanceTo(firefly.Position)
				if not best or distance < best.d then
					best = { d = distance, v = firefly }
				end
			end
		end
	end
	if best then
		return best.v
	end
	return best
end

function farmFireflies()
	if Settings.toys.enabled and Settings.memorymatch.night and State.bees >= 30
		and LocalPlayer.CoreStats.Honey.Value > 5000000 then
		local matchTime = getCachedTime("Night Memory Match")
		if (not matchTime or matchTime < os.time()) and (Settings.vars.movement == "Tween" or getHumanoid().WalkSpeed < 50) then
			return
		end
	end
	local firefly = nearestFirefly()
	if not firefly then
		return
	end
	local field = fieldAt(firefly.Position)
	if field and unlockedFields[field.Name] then
		local startTime = os.clock()
		local ignored = {}
		logActivity(3, "Catching fireflies")
		Console.log("Fireflies: Found in", field.Name)
		setField(field.Name)
		while Settings.autofarm.farmfireflies and (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5)
			and os.clock() - startTime < 120 and RunService.Heartbeat:Wait() do
			local ok, result = pcall(function()
				if (Settings.convert.convertHoney or Settings.convert.convertHiveBalloon) and shouldConvert(true) then
					if shouldConvert() then
						convertHoney()
						return
					end
					return
				end
				if firefly then
					local field2 = fieldAt(firefly.Position)
					if field2 and unlockedFields[field2.Name] then
						if field.Name ~= field2.Name then
							Console.log("Fireflies: Found in", field2.Name)
						end
						field = field2
						setField(field2.Name)
						goToField()
						if Settings.combat.avoidmobs then
							fightNearbyBugs()
						end
						walkTo(firefly.Position, true, 5)
						startTime = os.clock()
						ignored[firefly] = startTime
						firefly = nearestFirefly(ignored)
						return
					end
				end
				goToField()
				if Settings.combat.avoidmobs then
					fightNearbyBugs()
				end
				farmStep({ loot = true })
				firefly = nearestFirefly(ignored)
			end)
			if not ok and result ~= "return" and not string.find(result, "invalid key to 'next'", 1, true) then
				task.wait()
				Console.warn(result)
				task.wait(1)
			end
		end
	end
end
