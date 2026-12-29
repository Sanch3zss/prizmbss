function doAntChallenge()
	local toy = workspace.Toys["Ant Challenge"]
	if not toy.Busy.Value then
		if Inventory:Has({ ["Ant Pass"] = 1 }) then
			logActivity(3, "Ant Challenge")
			Console.log("Doing Ant Challenge")
			if Settings.combat.demonmask and Settings.combat.dmwhitelist and Settings.combat.dmwhitelist["Ant Challenge"]
				and not LocalPlayer.Character:FindFirstChild("Demon Mask") then
				equipMask("Demon Mask")
			end
			State.task = "Ant Challenge"
			goTo(toy.Platform.Position, "Ant Challenge")
			local delay
			if Settings.vars.tweenspeed > 20 then
				delay = 6
			elseif Settings.vars.tweenspeed > 10 then
				delay = 4
			else
				delay = 2
			end
			task.wait(delay)
			if not toy.Busy.Value then
				secureCall(Game.Toys, LocalPlayer, toy)
				local startTime = os.clock()
				while not Buffs.AntChallenge and os.clock() - startTime < 4 do
					RunService.Heartbeat:Wait()
				end
				if Buffs.AntChallenge then
					local startTime = os.clock()
					local field = fieldAt(getRoot().Position)
					while (not field or field.Name ~= "Ant Field") and os.clock() - startTime < 2 do
						field = fieldAt(getRoot().Position)
						RunService.Heartbeat:Wait()
					end
					if field and field.Name == "Ant Field" then
						setField("Ant Field")
						Inventory.time["Ant Pass"] = os.clock()
						if Settings.autofarm.autosprinkler and Sprinklers.field ~= "Ant Field" then
							if Sprinklers:Place({ fieldCenter }) then
								Sprinklers.field = "Ant Field"
							end
						end
						local side = nil
						local startTime = os.clock()
						Threads:Add("Lawnmower", function()
							local wallLeft = toy.Walls.WallLeft
							local wallRight = toy.Walls.WallRight
							while toy.Busy.Value do
								if wallLeft.Door1.BrickColor.Name == "Really red" or wallRight.Door1.BrickColor.Name == "Really red" then
									side = "front"
								elseif wallLeft.Door2.BrickColor.Name == "Really red" or wallRight.Door2.BrickColor.Name == "Really red" then
									side = "middle"
								end
								RunService.Heartbeat:Wait()
							end
						end)
						Connections:Add("LawnmowerRemove", toy.Obstacles.ChildRemoved:Connect(function()
							side = nil
						end))
						while toy.Busy.Value and os.clock() - startTime < 300 and RunService.Heartbeat:Wait() do
							local antChallenge = Settings.combat.stingers and Settings.combat.wlstingers
								and Settings.combat.wlstingers["Ant Challenge"]
							local starsaw = Settings.combat.starsaw and Settings.combat.wlstarsaw and Settings.combat.wlstarsaw["Ant Challenge"]
							if antChallenge or starsaw then
								useMaterials({ Skip = true, Stingers = antChallenge, Starsaw = starsaw })
							end
							local avoid = {}
							for object in pairs(Objects.mobs) do
								if string.find(object.Name, "Ant") then
									local humanoidRootPart = object:FindFirstChild("HumanoidRootPart")
									if humanoidRootPart then
										avoid[humanoidRootPart.Position] = 15
									end
								elseif string.find(object.Name, "Giant Ant") then
									local humanoidRootPart = object:FindFirstChild("HumanoidRootPart")
									if humanoidRootPart then
										avoid[humanoidRootPart.Position] = 25
									end
								end
							end
							for part in pairs(Objects.antfire) do
								avoid[part.Position] = 8
							end
							for i = 20, 160, 20 do
								avoid[Vector3.new(i, 39, 612)] = 20
							end
							if side == "front" then
								for i = 20, 160, 20 do
									avoid[Vector3.new(i, 39, 574)] = 20
								end
							elseif side == "middle" then
								for i = 20, 160, 20 do
									avoid[Vector3.new(i, 39, 593)] = 20
								end
							end
							local options = { loot = true, avoid = avoid }
							if not collectTarget(options) and (not nextMoveTime or os.clock() > nextMoveTime) then
								local point = randomFieldPoint(options, true)
								if point then
									local distance = distanceTo(point, true)
									if distance > 5 then
										local ratio = distance / getHumanoid().WalkSpeed
										nextMoveTime = os.clock() + (ratio > 1 and 1 or ratio)
										getHumanoid():MoveTo(point)
									else
										nextMoveTime = os.clock() + 0.2
									end
									continue
								end
								nextMoveTime = os.clock() + 0.2
							end
						end
						Threads:Cancel("Lawnmower")
						Connections:Cancel("LawnmowerRemove")
						Inventory.time["Ant Pass"] = os.clock()
						return
					end
				end
				Console.warn("Failed to activate Ant Challenge")
				Inventory.time["Ant Pass"] = os.clock()
				return
			end
		elseif Settings.ant.antpass and State.bees >= 20 then
			while true do
				local antPassDispenser = ToyUser.time["Ant Pass Dispenser"]
				local matches = not antPassDispenser
				if antPassDispenser then
					local antPassDispenser = ToyUser.time["Ant Pass Dispenser"]
					matches = os.clock() - antPassDispenser > 300
				end
				if (matches or not getCachedTime("Ant Pass Dispenser") or os.time() > getCachedTime("Ant Pass Dispenser"))
					and Inventory:Has({ Ticket = 10, ["Ant Pass"] = "lessthan10" }, true) and ToyUser:Do("Ant Pass Dispenser") and RunService.Heartbeat:Wait() then
					Inventory.time["Ant Pass"] = nil
					Inventory.time.Ticket = nil
					continue
				end
				break
			end
		end
	end
end
