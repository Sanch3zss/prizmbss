function trackFlames(enable)
	if enable then
		if not Connections:Get("flames") then
			Connections:Add("flames", workspace.PlayerFlames.ChildAdded:Connect(function(child)
				Objects.flames[child] = os.clock()
			end))
			Connections:Add("flames2", workspace.PlayerFlames.ChildRemoved:Connect(function(child)
				Objects.flames[child] = nil
			end))
			return
		end
	elseif not Settings.face.fires and not Settings.autofarm.farmfires and not Settings.autofarm.autoscorchingstar then
		Connections:Cancel("flames")
		Connections:Cancel("flames2")
		return
	end
end

function trackFlowers(enable)
	if enable then
		if not Connections:Get("flowers") then
			local flowers = workspace:FindFirstChild("Flowers")
			if flowers then
				Connections:Add("flowers", flowers.DescendantAdded:Connect(function(descendant)
					local antfire
					if descendant.Name == "LeafBurst" or descendant.Name == "Sparkles" then
						antfire = Objects.leaves
					else
						if descendant.Name ~= "FireParticles" then
							return
						end
						antfire = Objects.antfire
					end
					antfire[descendant.Parent] = true
				end))
				Connections:Add("flowers2", flowers.DescendantRemoving:Connect(function(descendant)
					if descendant.Name == "LeafBurst" then
						Objects.leaves[descendant.Parent] = nil
						return
					end
					if descendant.Name ~= "Sparkles" then
						if descendant.Name ~= "FireParticles" then
							return
						end
						Objects.antfire[descendant.Parent] = nil
						return
					end
					Objects.leaves[descendant.Parent] = nil
				end))
				return
			end
		end
	elseif not Settings.autofarm.farmleaves and not Settings.autoquest.ants then
		Connections:Cancel("flowers")
		Connections:Cancel("flowers2")
		return
	end
end

function trackBlooms(enable)
	if enable then
		if not Connections:Get("blooms") then
			Connections:Add("blooms", workspace.Happenings.PoppablePlants.ChildAdded:Connect(function(child)
				Objects.blooms[child] = true
			end))
			Connections:Add("blooms2", workspace.Happenings.PoppablePlants.ChildRemoved:Connect(function(child)
				Objects.blooms[child] = nil
			end))
			return
		end
	elseif not Settings.autofarm.farmblooms and not Settings.face.blooms then
		Connections:Cancel("blooms")
		Connections:Cancel("blooms2")
		return
	end
end

function trackNpcBees(enable)
	if enable then
		if not Connections:Get("npcbees") then
			Connections:Add("npcbees", workspace.NPCBees.ChildAdded:Connect(function(child)
				local fireflies
				if child.Name == "Windy" and Settings.combat.killwindy then
					fireflies = Objects.windy
				else
					if child.Name ~= "Firefly" or not Settings.autofarm.farmfireflies then
						return
					end
					fireflies = Objects.fireflies
				end
				fireflies[child] = true
			end))
			Connections:Add("npcbees2", workspace.NPCBees.ChildRemoved:Connect(function(child)
				if child.Name ~= "Windy" or not Settings.combat.killwindy then
					if child.Name ~= "Firefly" or not Settings.autofarm.farmfireflies then
						return
					end
					Objects.fireflies[child] = nil
					return
				end
				Objects.windy[child] = nil
			end))
			for _, nPCBee in ipairs(workspace.NPCBees:GetChildren()) do
				local fireflies
				if nPCBee.Name == "Windy" and Settings.combat.killwindy then
					fireflies = Objects.windy
				else
					if nPCBee.Name ~= "Firefly" or not Settings.autofarm.farmfireflies then
						continue
					end
					fireflies = Objects.fireflies
				end
				fireflies[nPCBee] = true
			end
			return
		end
	elseif not Settings.combat.killwindy and not Settings.autofarm.farmfireflies then
		Connections:Cancel("npcbees")
		Connections:Cancel("npcbees2")
		return
	end
end

function trackRoboMobs(enable)
	if enable then
		if Connections:Get("rbcmobs") then
			return
		end
		local options = {
			["Gold Cogmower"] = "goldcogs",
			Cogturret = "cogturrets",
			["Party Mechsquito"] = "partymech",
			["Party Cogmower"] = "partycog",
			["Party Cogturret"] = "partycogturret",
			["Party Mega Mechsquito"] = "partymegamech",
			["Mega Mechsquito"] = "megamech",
			Mechsquito = "mech",
			Cogmower = "cogs",
		}
		Connections:Add("rbcmobs", workspace.ChildAdded:Connect(function(child)
			local entry = options[child.Name]
			if entry then
				Objects[entry][child] = true
			end
		end))
		Connections:Add("rbcmobs2", workspace.ChildRemoved:Connect(function(child)
			local entry = options[child.Name]
			if entry then
				Objects[entry][child] = nil
			end
		end))
		for _, child in ipairs(workspace:GetChildren()) do
			local entry = options[child.Name]
			if entry then
				Objects[entry][child] = true
			end
		end
		return
	end
	if not Settings.rbc.enabled and not Settings.beesmas.roboparty then
		Connections:Cancel("rbcmobs")
		Connections:Cancel("rbcmobs2")
	end
end

function findMeteor(anyField)
	local options = nil
	for meteor in pairs(Objects.meteors) do
		local field = fieldAt(meteor.Position)
		local allowed
		if field then
			allowed = unlockedFields[field.Name]
			if allowed then
				allowed = if anyField then not options or meteor.Size.X < options.s else field == fieldPart and (not options or meteor.Size.X < options.s)
			end
		else
			allowed = field
		end
		if allowed then
			options = { s = meteor.Size.X, v = meteor, field = field }
		end
	end
	if options then
		return options.v, options.field
	end
end
