function questNeeds(name)
	return Settings.autoquest.enabled and State.questneeds[name]
end

Connections:Add("particles", workspace.Particles.ChildAdded:Connect(function(child)
	if child.Name == "WarningDisk" then
		if (Settings.autofarm.farmmeteorshowers or questNeeds("Meteors")) and RunService.Heartbeat:Wait() and child.BrickColor.Name == "Royal purple" then
			Objects.meteors[child] = true
		end
		if if child.Size.X < 10 then Settings.autofarm.farmshowers else child.Size.X < 10 then
			Objects.showers[child] = os.time()
		elseif child.Size.X > 38 then
			Objects.crabcoconuts[child] = os.time()
			if State.coconuts then
				State.coconuts = State.coconuts + 1
			end
		elseif (if child.Size.X > 20 then child.Size.X < 40 else child.Size.X > 20)
			and (Settings.autofarm.farmcoconuts or Settings.autofarm.farmcombococonuts or Settings.convert.coconut or questNeeds("Coconuts")) then
			if child:FindFirstChild("GuiAttach") then
				Objects.combococonuts[child] = true
			else
				Objects.coconuts[child] = os.time()
				local connection = nil
				connection = child.ChildAdded:Connect(function(child2)
					if child2.Name == "GuiAttach" then
						Objects.coconuts[child] = nil
						Objects.combococonuts[child] = true
						connection:Disconnect()
					end
				end)
				task.wait(0.25)
				if connection then
					connection:Disconnect()
				end
			end
		elseif child.Size.X == 10 and Settings.combat.killvicious then
			Objects.avoid[child] = 8
		end
	else
		local childName = child.Name
		if if childName == "AreaRing" then Settings.autofarm.farmmarks else childName == "AreaRing" then
			Objects.marks[child] = true
		elseif if childName == "Bubble" then Settings.autofarm.farmbubbles or Settings.autofarm.autopopstar or Settings.face.bubbles or Settings.face.gbubbles or questNeeds("Bubbles") else childName == "Bubble" then
			Objects.bubbles[child] = true
		elseif (if childName == "Crosshair" then not State.precise else childName == "Crosshair")
			and (Settings.autofarm.farmprecise or Settings.autofarm.farmprecisemark or Settings.convert.standInPrecise) then
			Objects.precise[child] = { Part = child, Spawned = os.clock() }
		elseif if childName == "DustBunnyInstance" then Settings.autofarm.farmfuzzbombs else childName == "DustBunnyInstance" then
			Objects.fuzzbombs[child] = true
		elseif if childName == "Guiding Star" then Settings.autofarm.autoguidingstar else childName == "Guiding Star" then
			Objects.guiding[child] = true
		elseif if childName == "Grenade" then Settings.combat.killcommando or Settings.combat.commandohelp else childName == "Grenade" then
			Objects.grenades[child] = true
		elseif if childName == "Triangle" then Settings.autofarm.farmtriangulate else childName == "Triangle" then
			Objects.triangulate[child] = true
		elseif if childName == "Spinner" then Settings.stickbug.enabled else childName == "Spinner" then
			if child:FindFirstChild("Part") then
				Objects.avoid[child.Part] = 20
			else
				local connection = nil
				connection = child.ChildAdded:Connect(function(child2)
					if child2.Name == "Part" then
						Objects.avoid[child.Part] = 20
						connection:Disconnect()
					end
				end)
				task.wait(0.25)
				if connection then
					connection:Disconnect()
				end
			end
		elseif if childName == "StickBugTotem" then Settings.stickbug.enabled else childName == "StickBugTotem" then
			Objects.totems[child] = true
		elseif if childName == "PollenHealthBar" then Settings.stickbug.enabled else childName == "PollenHealthBar" then
			Objects.stickbugtext[child] = true
		elseif (if childName == "Gust" then childName == "Gust" else childName == "TornadoInstance") and Settings.combat.killwindy then
			Objects.avoid[child] = 22
		elseif childName == "PetalPart" and (Settings.autofarm.farmpetals or Settings.autoquest.blooms) then
			Objects.petals[child] = child.Size
		end
	end
end))
Connections:Add("particles2", workspace.Particles.ChildRemoved:Connect(function(child)
	local childName = child.Name
	if childName == "WarningDisk" then
		if child.BrickColor.Name == "Royal purple" then
			Objects.meteors[child] = nil
		end
		if child.Size.X < 10 then
			Objects.showers[child] = nil
		elseif child.Size.X > 38 then
			Objects.crabcoconuts[child] = nil
		elseif if child.Size.X > 20 then child.Size.X < 40 else child.Size.X > 20 then
			Objects.combococonuts[child] = nil
			Objects.coconuts[child] = nil
		elseif child.Size.X == 10 then
			task.wait(2)
			if Objects then
				Objects.avoid[child] = nil
			end
		end
	elseif childName == "AreaRing" then
		Objects.marks[child] = nil
	elseif childName == "Bubble" then
		Objects.bubbles[child] = nil
	elseif if childName == "Crosshair" then not State.precise else childName == "Crosshair" then
		Objects.precise[child] = nil
	elseif childName == "DustBunnyInstance" then
		Objects.fuzzbombs[child] = nil
	elseif childName == "Guiding Star" then
		Objects.guiding[child] = nil
	elseif childName == "Grenade" then
		Objects.grenades[child] = nil
	elseif childName == "Triangle" then
		Objects.triangulate[child] = nil
	elseif childName == "Spinner" then
		Objects.avoid[child.Part] = nil
	elseif childName == "StickBugTotem" then
		Objects.totems[child] = nil
	elseif childName == "PollenHealthBar" then
		Objects.stickbugtext[child] = nil
	elseif childName == "Gust" or childName == "TornadoInstance" then
		Objects.avoid[child] = nil
	elseif childName == "PetalPart" then
		Objects.petals[child] = nil
	end
end))
