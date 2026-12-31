local function hasBuffTile(buffName)
	if not Game.BuffTile then
		return false
	end
	local tile = secureCall(Game.BuffTile, buffName)
	if not tile then
		return false
	end
	local dur = tonumber(tile.TimerDur) or 0
	local start = tonumber(tile.TimerStart) or 0
	return dur > 0 and (os.time() - start) < dur
end

local function hasMaterialBuff(materialName)
	if Buffs.Materials[string.gsub(materialName, " ", "")] then
		return true
	end
	return hasBuffTile(materialName)
end

local function hasStarAura(starName)
	if Buffs[starName] then
		return true
	end
	return hasBuffTile(starName)
end

local function hasStarSawReady()
	for _, grid in ipairs({ State.passivesgrid, State.boostsgrid }) do
		if grid then
			for _, child in ipairs(grid:GetChildren()) do
				local object = child:FindFirstChild("BG")
				local icon = object and object:FindFirstChild("Icon")
				if icon and string.match(icon.Image, "%d+") == "5101566678" then
					return true
				end
			end
		end
	end
	return false
end

function useMaterials(options)
	local callback
	for _, materialName in ipairs({
		[1] = "Gumdrops",
		[2] = "Stinger",
		[3] = "Enzymes",
		[4] = "Glue",
		[5] = "Oil",
		[6] = "Snowflake",
		[7] = "Blue Extract",
		[8] = "Red Extract",
		[9] = "Jelly Beans",
		[10] = "Tropical Drink",
		[11] = "Purple Potion",
		[12] = "Super Smoothie",
	}) do
		if options.RBC then
			if not options.RBC then
				continue
			end
			local material = Settings.rbc.materials[materialName]
			local matches = materialName == "Stinger"
				and (material and (material[1] and (not material[3] or not material[3][options.Round])))
			if matches then
				local material2 = Cache.Materials[materialName]
				matches = not material2
				if material2 then
					local material2 = Cache.Materials[materialName]
					matches = os.time() - material2 > (material[5] and 10 or 29)
				end
			end
			local matches2
			if matches then
				local item = material[4]
				if not item then
					continue
				end
				matches2 = nil
				for key in pairs(options.Mobs) do
					if item[key] then
						matches2 = nil
						continue
					end
					matches2 = true
					break
				end
			else
				matches2 = options.Field
				if matches2 then
					matches2 = materialName == "Gumdrops"
					if matches2 then
						matches2 = Buffs.UnlimitedGumdrops
						if matches2 then
							local material = Cache.Materials[materialName]
							matches2 = not material
							if material then
								local material = Cache.Materials[materialName]
								matches2 = os.time() - material > 2.5
							end
						end
					end
					if not matches2 then
						matches2 = options.Field and (materialName ~= "Stinger"
							and (material and (material[1] and (not material[3] or not material[3][options.Round]))))
						if matches2 then
							local material2 = Cache.Materials[materialName]
							matches2 = not material2
							if material2 then
								local material2 = Cache.Materials[materialName]
								matches2 = os.time() - material2 > material[2] * ((materialName == "Gumdrops" or materialName == "Stinger" or materialName == "Snowflake") and 1
									or 60)
							end
						end
					end
				end
			end
			if not matches2 or not Inventory:Use(materialName, true) then
				continue
			end
			callback = Console.log
		else
			local entry = Settings.toys.materials2 and Settings.toys.materials2[materialName]
			local matches = materialName == "Stinger" and (options.Starsaw or Settings.toys.materials and entry and entry[1] and entry[7]
				and (hasStarAura("Pop Star Aura") or hasStarAura("Scorching Star Aura") or hasStarAura("Gummy Star Aura")))
			if matches then
				local material = Cache.Materials[materialName]
				matches = not material
				if material then
					local material = Cache.Materials[materialName]
					matches = os.time() - material > 10
				end
			end
			if matches then
				if not hasStarSawReady() or not Inventory:Use(materialName, true) then
					continue
				end
				callback = Console.log
				callback("Using material:", materialName)
			else
				local matches = materialName == "Gumdrops" and (options.Gumdrops or Buffs.UnlimitedGumdrops)
				if matches then
					local material = Cache.Materials[materialName]
					matches = not material
					if material then
						local material = Cache.Materials[materialName]
						matches = os.time() - material > 2.5
					end
				end
				if not matches then
					matches = materialName == "Stinger"
					if matches then
						matches = options.Stingers
						if matches then
							local material = Cache.Materials[materialName]
							matches = not material
							if material then
								local material = Cache.Materials[materialName]
								matches = os.time() - material > 29
							end
						end
					end
				end
				if not matches then
					matches = materialName == "Enzymes"
					if matches then
						matches = options.Enzymes
						if matches then
							local material = Cache.Materials[materialName]
							matches = not material
							if material then
								local material = Cache.Materials[materialName]
								matches = os.time() - material > 600
							end
						end
					end
				end
				if not matches then
					matches = materialName == "Oil"
					if matches then
						matches = options.Oil
						if matches then
							local material = Cache.Materials[materialName]
							matches = not material
							if material then
								local material = Cache.Materials[materialName]
								matches = os.time() - material > 600
							end
						end
					end
				end
				if not matches then
					matches = not options.Skip and Settings.toys.materials
					if matches then
						matches = entry
						if matches then
							matches = entry[1]
							if matches then
								matches = entry[3]
								if matches then
									local material = Cache.Materials[materialName]
									matches = not material
									if material then
										local material = Cache.Materials[materialName]
										matches = os.time() - material > (entry[2] or 15) * ((materialName == "Gumdrops" or materialName == "Stinger" or materialName == "Snowflake")
											and 1 or 60)
									end
								end
								if not matches then
									local starActive = (entry[4] and hasStarAura("Pop Star Aura"))
										or (entry[5] and hasStarAura("Scorching Star Aura"))
										or (entry[6] and hasStarAura("Gummy Star Aura"))
									if starActive and not hasMaterialBuff(materialName) then
										local material = Cache.Materials[materialName]
										matches = not material or os.time() - material > 5
									end
								end
							end
						end
					end
				end
				if not matches or not Inventory:Use(materialName, true) then
					continue
				end
				Console.log("Using material:", materialName)
			end
			Cache.Materials[materialName] = os.time()
			saveConfig(true)
			continue
		end
		callback("Using material:", materialName)
		Cache.Materials[materialName] = os.time()
		saveConfig(true)
	end
end
