-- Made by Sanch3zss

function startMainLoop()
	if not State.looticons then
		Inventory.LoadLootIcons()
	end
	while RunService.Heartbeat:Wait() do
		if not State.stop and not State.fasttween then
			if getHumanoid().Health == 0 then
				LocalPlayer.CharacterAdded:Wait()
				task.wait(1)
				State.stopface = nil
			else
				State.stopface = nil
				State.stopfasttween = nil
			end
			State.task = nil
			local packed = table.pack(pcall(function()
				if Settings.rbc.enabled then
					doRoboChallenge()
				end
				closeGameWindows()
				mainStep()
			end))
			if not packed[1] then
				local item = packed[2]
				if item ~= "return" and not string.find(item, "invalid key to 'next'", 1, true) then
					task.wait()
					Console.warn(item)
					task.wait(1)
				end
			end
		end
	end
end
