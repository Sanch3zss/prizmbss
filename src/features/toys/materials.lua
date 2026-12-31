local overriddenBy = {
	Enzymes = { "Super Smoothie" },
	Glue = { "Purple Potion", "Super Smoothie" },
	Oil = { "Super Smoothie" },
	["Blue Extract"] = { "Purple Potion", "Super Smoothie" },
	["Red Extract"] = { "Purple Potion", "Super Smoothie" },
	["Tropical Drink"] = { "Super Smoothie" },
	["Purple Potion"] = { "Super Smoothie" },
}
local starAuras = {
	PopStar = "Pop Star Aura",
	ScorchingStar = "Scorching Star Aura",
	GummyStar = "Gummy Star Aura",
}
local starSawTexture = ReplicatedStorage.Gui.TileDisplay.PassiveTile:FindFirstChild("Star Saw Icon")
local starSawIcon = starSawTexture and string.match(starSawTexture.Texture, "%d+") or "5101566678"
local activeStars = {}
local withoutBuff = { Gumdrops = true, Snowflake = true, ["Jelly Beans"] = true }

local function hasBuff(buffName)
	return Game.BuffTile ~= nil and secureCall(Game.BuffTile, buffName) ~= nil
end

local function hasMaterialBuff(materialName)
	if hasBuff(materialName) then
		return true
	end
	for _, buffName in ipairs(overriddenBy[materialName] or {}) do
		if hasBuff(buffName) then
			return true
		end
	end
	return false
end

Connections:Add("starmaterials", ReplicatedStorage.Events.LocalFX.OnClientEvent:Connect(function(effect, info)
	local character = LocalPlayer.Character
	if type(info) ~= "table" or not character then
		return
	end
	local starAura = starAuras[effect]
	if starAura and info.Char == character then
		if info.Action == "Make" or info.Action == "Grow" and not activeStars[starAura] then
			activeStars[starAura] = {
				character = character,
				expires = os.clock() + ReplicatedStorage.Config[effect .. "Dur"].Value,
			}
		elseif info.Action == "Destroy" then
			activeStars[starAura] = nil
		end
	elseif effect == "StarSaw" and info.Root and info.Root:IsDescendantOf(character) then
		State.starsaw = os.clock() - math.max(workspace.ServerTick.Value - info.Start, 0)
	end
end))

local function hasStar(starAura)
	if Buffs[starAura] then
		return true
	end
	local star = activeStars[starAura]
	if star and star.character == LocalPlayer.Character and os.clock() < star.expires then
		return true
	end
	return hasBuff(starAura)
end

local function getStarSawTile()
	for _, grid in ipairs(LocalPlayer.PlayerGui.ScreenGui:GetChildren()) do
		if grid.Name == "TileGrid" then
			for _, child in ipairs(grid:GetChildren()) do
				local object = child:FindFirstChild("BG")
				local icon = object and object:FindFirstChild("Icon")
				if icon and string.match(icon.Image, "%d+") == starSawIcon then
					return object
				end
			end
		end
	end
end

local function getStarSawCount()
	local tile = getStarSawTile()
	return tile and tonumber(tile.Text.Text) or 0
end

local function isStarActive(entry)
	return entry[4] and hasStar("Pop Star Aura")
		or entry[5] and hasStar("Scorching Star Aura")
		or entry[6] and hasStar("Gummy Star Aura")
end

local function isSawStarActive(entry)
	if entry[4] or entry[5] or entry[6] then
		return isStarActive(entry)
	end
	return hasStar("Pop Star Aura") or hasStar("Scorching Star Aura") or hasStar("Gummy Star Aura")
end

local function isStarSawWanted(entry)
	return Settings.toys.materials and entry and entry[1] and entry[7] and isSawStarActive(entry)
end

local function isStarSawDue()
	return not State.starsaw or os.clock() - State.starsaw >= 30
end

local function activateStarSaw(entry)
	for _ = 1, 4 do
		if not isStarSawWanted(entry) then
			return
		end
		local count = getStarSawCount()
		if not Inventory:Use("Stinger", true) then
			return
		end
		Console.log("Using material:", "Stinger")
		Cache.Materials.Stinger = os.time()
		saveConfig(true)
		task.wait(1.2)
		if not isStarSawDue() then
			return
		end
		if getStarSawCount() < count then
			break
		end
	end
	State.starsaw = os.clock()
end

local function getStarSawProblem(entry)
	if not Settings.toys.materials then
		return "Auto Use Materials is off"
	elseif not entry[1] then
		return "Stinger is off in Configure Materials"
	elseif not getStarSawTile() then
		return "no Star Saw passive on the amulet"
	elseif not Inventory:Has({ Stinger = 1 }) then
		return "no stingers"
	end
end

local function useStarSaw()
	local entry = Settings.toys.materials2 and Settings.toys.materials2.Stinger
	if not entry or not entry[7] or not isSawStarActive(entry) then
		State.starsawproblem = nil
		return
	end
	if not isStarSawDue() then
		return
	end
	local problem = getStarSawProblem(entry)
	if not problem then
		activateStarSaw(entry)
	elseif problem ~= State.starsawproblem then
		Console.warn("Star Saw skipped:", problem)
	end
	State.starsawproblem = problem
end

local function useStarMaterials()
	useStarSaw()
	if not Settings.toys.materials then
		return
	end
	for materialName, entry in pairs(Settings.toys.materials2 or {}) do
		if entry[1] and isStarActive(entry) and not hasMaterialBuff(materialName) then
			local lastUse = Cache.Materials[materialName]
			local cooldown = 5
			if withoutBuff[materialName] then
				cooldown = (entry[2] or 15) * (materialName == "Jelly Beans" and 60 or 1)
			end
			if (not lastUse or os.time() - lastUse > cooldown) and Inventory:Use(materialName, true) then
				Console.log("Using material:", materialName)
				Cache.Materials[materialName] = os.time()
				saveConfig(true)
			end
		end
	end
end

local function ensureStarThread()
	if Threads:Get("starmaterials") then
		return
	end
	Threads:Add("starmaterials", function()
		while task.wait(0.25) do
			local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			local inChallenge = gameFrames.RBChallenge.Visible and gameFrames.RBChallenge.Position.X.Scale < 0.9
			if Threads:Get("Autofarm") and not State.stop and not inChallenge and root and fieldAt(root.Position) then
				local ok, err = pcall(useStarMaterials)
				if not ok then
					Console.warn("Star materials:", err)
					task.wait(5)
				end
			end
		end
	end)
end

ensureStarThread()

function useMaterials(options)
	if not options.RBC and not options.Skip then
		ensureStarThread()
	end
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
			local starSawWanted = materialName == "Stinger" and isStarSawWanted(entry) and getStarSawTile()
			if starSawWanted and isStarSawDue() then
				continue
			end
			local matches = materialName == "Stinger" and options.Starsaw and not starSawWanted and getStarSawTile()
			if matches then
				local material = Cache.Materials[materialName]
				matches = not material
				if material then
					local material = Cache.Materials[materialName]
					matches = os.time() - material > 10
				end
			end
			if matches then
				if not Inventory:Use(materialName, true) then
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
