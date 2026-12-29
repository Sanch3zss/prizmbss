function claimHive(hiveNumber)
	local found = workspace.Honeycombs:FindFirstChild("Hive" .. hiveNumber)
	if found and not found.Owner.Value then
		for i = 1, 4 do
			if pcall(goTo, found.patharrow.Base.Position, "Hive") then
				break
			end
			if i == 4 then
				return
			end
		end
		if Interface:pressActivateButton() == "Claim Hive" then
			Interface:pressActivateButton(true)
			local startTime = os.clock()
			while not LocalPlayer:FindFirstChild("Honeycomb") and os.clock() - startTime < 2 do
				RunService.Heartbeat:Wait()
			end
		end
	end
end

function setupHive()
	if _G.disablehive then
		State.bees = 35
		return
	end
	while not LocalPlayer:FindFirstChild("Honeycomb") and Settings and RunService.Heartbeat:Wait() do
		if _G.hive then
			claimHive(_G.hive)
			if not LocalPlayer:FindFirstChild("Honeycomb") then
				for i = 1, 6 do
					if not LocalPlayer:FindFirstChild("Honeycomb") then
						claimHive(i)
						continue
					end
					break
				end
			end
		else
			for i = 6, 1, -1 do
				if not LocalPlayer:FindFirstChild("Honeycomb") then
					claimHive(i)
					continue
				end
				break
			end
		end
	end
	while LocalPlayer.SpawnPos.Value.Position.Y < 0 do
		RunService.Heartbeat:Wait()
	end
	if not Settings then
		return
	end
	State.hive = LocalPlayer.Honeycomb.Value
	local gates = workspace.Gates
	local beeGate35 = gates:FindFirstChild("35 Bee Gate")
	local beeGate30 = gates:FindFirstChild("30 Bee Gate")
	local beeGate25 = gates:FindFirstChild("25 Bee Gate")
	local beeGate20 = gates:FindFirstChild("20 Bee Gate")
	local beeGate15 = gates:FindFirstChild("15 Bee Gate")
	local beeGate10 = gates:FindFirstChild("10 Bee Gate")
	local beeGate5 = gates:FindFirstChild("5 Bee Gate")
	local dapperShop = gates:FindFirstChild("Dapper Shop")
	local blueHQGate = gates:FindFirstChild("Blue HQ Gate")
	local redHQGate = gates:FindFirstChild("Red HQ Gate")
	if dapperShop and not dapperShop.Door.CanCollide then
		State.dapper = true
	end
	if blueHQGate and not blueHQGate.Door.CanCollide then
		State.bluehq = true
	end
	if redHQGate and not redHQGate.Door.CanCollide then
		State.redhq = true
	end
	if beeGate35 and not beeGate35.Door.CanCollide then
		State.bees = 35
		return
	end
	if beeGate30 and not beeGate30.Door.CanCollide then
		State.bees = 30
		return
	end
	if beeGate25 and not beeGate25.Door.CanCollide then
		State.bees = 25
		return
	end
	if beeGate20 and not beeGate20.Door.CanCollide then
		State.bees = 20
		return
	end
	if beeGate15 and not beeGate15.Door.CanCollide then
		State.bees = 15
		return
	end
	if beeGate10 and not beeGate10.Door.CanCollide then
		State.bees = 10
		return
	end
	if beeGate5 and not beeGate5.Door.CanCollide then
		State.bees = 5
		return
	end
	State.bees = 0
end
