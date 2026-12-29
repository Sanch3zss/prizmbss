screenGui.Destroying:Connect(function()
	flushConfig()
	stopMovement()
	Connections:CancelAll()
	Threads:CancelAll()
	for key in pairs(GameEvents.list) do
		restorefunction(key)
	end
	for _, template in pairs(Templates) do
		template:Destroy()
	end
	if State.platform then
		State.platform:Destroy()
	end
	Spawners = nil
	Inventory = nil
	Game = nil
	Buffs = nil
	Objects = nil
	Settings = nil
	State = nil
	ToyUser = nil
	navPoints = nil
	navLinks = nil
	cannonLinks = nil
	jumpLinks = nil
	SpecialMoves = nil
	Gui = nil
	Console = nil
	mainWindow = nil
	_G.prizm = nil
	_G.atlas = nil
end)
Connections:Add("robloxmenu", getService("GuiService").MenuOpened:Connect(function()
	screenGui.Enabled = false
end))
Connections:Add("robloxmenu2", getService("GuiService").MenuClosed:Connect(function()
	screenGui.Enabled = true
end))
Connections:Add("antiafk", LocalPlayer.Idled:Connect(function()
	VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
	task.wait(1)
	VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end))
Threads:Add("antistuck", function()
	local position = nil
	while task.wait(60) do
		local noCommandohelp = Settings.autofarm.enabled and (not State.stop and (distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9
			and (not fieldAt(getRoot().Position) and (not Settings.combat.killcrab or distanceTo(Vector3.new(-258, 106, 483)) > 30)))) and (not Settings.combat.killcommando or distanceTo(Vector3.new(530, 68, 160)) > 50)
		if noCommandohelp then
			local allowed = not Settings.toys.windshrine and not Settings.combat.donatevials
			noCommandohelp = if allowed then not Settings.autoquest.windshrine or distanceTo(workspace.NPCs["Wind Shrine"].Platform.Position) > 15 else distanceTo(workspace.NPCs["Wind Shrine"].Platform.Position) > 15
		end
		if noCommandohelp then
			noCommandohelp = not Settings.toys.enabled or not gameFrames.MinigameLayer.Visible
		end
		if noCommandohelp then
			noCommandohelp = not Settings.combat.commandohelp or distanceTo(Vector3.new(470, 49, 165)) > 15
		end
		if not noCommandohelp then
			position = nil
			continue
		end
		if position and distanceTo(position) < 8 then
			Console.warn("Character is stuck, resetting")
			getHumanoid().Health = 0
			position = nil
			if Threads:Get("Autofarm") then
				Threads:Cancel("Autofarm")
				stopMovement()
				position = nil
				if not State.stop then
					position = nil
					if Settings.autofarm.enabled then
						position = nil
						if not Threads:Get("Autofarm") then
							Threads:Add("Autofarm", startMainLoop)
							position = nil
						end
					end
				end
			end
		else
			position = getRoot().Position
		end
	end
end)
