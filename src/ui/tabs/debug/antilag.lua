antiLagFolder.AddSwitch("Hide Tokens", function(enabled)
	if enabled then
		local packed = table.pack(pcall(function()
			local collectiblesAnimator = require(ReplicatedStorage.CollectiblesAnimator)
			if not isfunctionhooked(collectiblesAnimator.Spawn) then
				local originalSpawn = nil
				originalSpawn = hookfunction(collectiblesAnimator.Spawn, function(...)
					if ... and Objects then
						GameEvents.TokenSpawn(...)
						return
					end
					return originalSpawn(...)
				end)
				hookfunction(collectiblesAnimator.AnimateCollect, function(collected)
					if collected and Objects then
						GameEvents.TokenCollect(collected)
					end
				end)
				hookfunction(collectiblesAnimator.Destroy, function() end)
				hookfunction(collectiblesAnimator.Update, function() end)
				GameEvents.list[collectiblesAnimator.AnimateCollect] = true
				GameEvents.list[collectiblesAnimator.Destroy] = true
				GameEvents.list[collectiblesAnimator.Update] = true
				GameEvents.list[collectiblesAnimator.Spawn] = true
				local collectibles = workspace:FindFirstChild("Collectibles")
				if collectibles then
					collectibles:Destroy()
					Objects.tokenlink = {}
					Objects.tokens = {}
				end
			end
		end))
		if not packed[1] then
			Gui.Notify("Hide Tokens", "Failed to hook function:\n" .. tostring(packed[2]))
		end
	end
end, "antilag", "tokens", { Hook = true })
antiLagFolder.AddSwitch("Hide Particles", function(enabled)
	if enabled then
		local packed = table.pack(pcall(function()
			local localAmulets = require(ReplicatedStorage.LocalAmulets)
			if not isfunctionhooked(localAmulets.CreatePlayerAmulets) then
				local createPlayerAmulets = localAmulets.CreatePlayerAmulets
				hookfunction(createPlayerAmulets, function() end)
				GameEvents.list[createPlayerAmulets] = true
			end
			local localFX = require(ReplicatedStorage.LocalFX)
			if not isfunctionhooked(localFX.ClientRun) then
				local clientRun = localFX.ClientRun
				local original = nil
				original = hookfunction(clientRun, function(...)
					if ... then
						local effect = ...
						local info = select(2, ...)
						if info and Objects and not GameEvents:LocalFX(effect, info) then
							return
						end
					end
					return original(...)
				end)
				GameEvents.list[clientRun] = true
				State.precise = true
			end
		end))
		if not packed[1] then
			Gui.Notify("Hide Particles", "Failed to hook function:\n" .. tostring(packed[2]))
		end
	end
end, "antilag", "particles", { Hook = true })
antiLagFolder.AddSwitch("Hide Precise Targets", function(enabled)
	if enabled then
		local packed = table.pack(pcall(function()
			local localFX = require(ReplicatedStorage.LocalFX)
			if not isfunctionhooked(localFX.ClientRun) then
				local clientRun = localFX.ClientRun
				local original = nil
				original = hookfunction(clientRun, function(...)
					if ... then
						local effect = ...
						local info = select(2, ...)
						if info and Objects and not GameEvents:LocalFX(effect, info) then
							return
						end
					end
					return original(...)
				end)
				GameEvents.list[clientRun] = true
				State.precise = true
			end
		end))
		if not packed[1] then
			Gui.Notify("Hide Precise Targets", "Failed to hook function:\n" .. tostring(packed[2]))
		end
	end
end, "antilag", "precise", { Hook = true })
antiLagFolder.AddSwitch("Hide Duped Tokens", function(enabled)
	if enabled then
		local packed = table.pack(pcall(function()
			local dupedTokensAnimator = require(ReplicatedStorage.DupedTokensAnimator)
			if not isfunctionhooked(dupedTokensAnimator.Spawn) then
				local originalSpawn = nil
				originalSpawn = hookfunction(dupedTokensAnimator.Spawn, function(token)
					if token and Objects then
						GameEvents:DupedTokenSpawn(token)
						return
					end
					return originalSpawn(token)
				end)
				GameEvents.list[dupedTokensAnimator.Spawn] = true
				local originalDestroy = nil
				originalDestroy = hookfunction(dupedTokensAnimator.Destroy, function(token, extra)
					if token and Objects then
						GameEvents.DupedTokenDestroy(token)
						return
					end
					return originalDestroy(token, extra)
				end)
				GameEvents.list[dupedTokensAnimator.Destroy] = true
				local originalCharge = nil
				originalCharge = hookfunction(dupedTokensAnimator.Charge, function(token)
					if token and Objects then
						GameEvents.DupedTokenCharge(token)
						return
					end
					return originalCharge(token)
				end)
				GameEvents.list[dupedTokensAnimator.Charge] = true
				local originalUncharge = nil
				originalUncharge = hookfunction(dupedTokensAnimator.Uncharge, function(token)
					if token and Objects then
						GameEvents.DupedTokenUncharge(token)
						return
					end
					return originalUncharge(token)
				end)
				GameEvents.list[dupedTokensAnimator.Uncharge] = true
				local dupedTokens = workspace.Camera:FindFirstChild("DupedTokens")
				if dupedTokens then
					dupedTokens:Destroy()
					Objects.dupedbear = {}
					Objects.dupedsmiley = {}
					Objects.dupedtokens = {}
				end
			end
		end))
		if not packed[1] then
			Gui.Notify("Hide Duped Tokens", "Failed to hook function:\n" .. tostring(packed[2]))
		end
	end
end, "antilag", "dupedtokens", { Hook = true })
antiLagFolder.AddSwitch("Hide Marks", function(enabled)
	if enabled then
		local packed = table.pack(pcall(function()
			local stationsListener = require(ReplicatedStorage.ClientScripts.Listeners.StationsListener)
			if not isfunctionhooked(stationsListener.Actions.Spawn) then
				local actions = stationsListener.Actions
				local originalSpawn = nil
				originalSpawn = hookfunction(actions.Spawn, function(token)
					if Objects then
						GameEvents.StationSpawn(token)
						return
					end
					return originalSpawn(token)
				end)
				local originalDestroy = nil
				originalDestroy = hookfunction(actions.AnimDestroy, function(token)
					if Objects then
						Objects.precisemark[token.Id] = nil
						Objects.marks[token.Id] = nil
						return
					end
					return originalDestroy(token)
				end)
				GameEvents.list[actions.AnimDestroy] = true
				GameEvents.list[actions.Spawn] = true
				local stations = workspace:FindFirstChild("Stations")
				if stations then
					stations:Destroy()
					Objects.precisemark = {}
					Objects.marks = {}
				end
			end
		end))
		if not packed[1] then
			Gui.Notify("Hide Marks", "Failed to hook function:\n" .. tostring(packed[2]))
		end
	end
end, "antilag", "stations", { Hook = true })
antiLagFolder.AddSwitch("Hide Bees", function(enabled)
	if enabled and not Connections:Get("bees") then
		for _, item6 in ipairs(workspace.Bees:GetChildren()) do
			item6:Destroy()
		end
		Connections:Add("bees", workspace.Bees.ChildAdded:Connect(function(child)
			RunService.Heartbeat:Wait()
			child:Destroy()
		end))
	end
end, "antilag", "bees")
antiLagFolder.AddSwitch("Hide Flowers", function(enabled)
	if enabled then
		local flowers = workspace:FindFirstChild("Flowers")
		if flowers then
			flowers:Destroy()
		end
	end
end, "antilag", "flowers")
antiLagFolder.AddSwitch("Destroy Balloons", function(enabled)
	if enabled then
		local function hideBalloonVisuals(balloon)
			for _, obj in ipairs(balloon:GetDescendants()) do
				if obj:IsA("BasePart") then
					obj.Transparency = 1
					obj.CastShadow = false
				elseif obj:IsA("Decal") or obj:IsA("Texture") then
					obj.Transparency = 1
				elseif obj:IsA("Beam") or obj:IsA("ParticleEmitter") or obj:IsA("BillboardGui") or obj:IsA("RopeConstraint") then
					pcall(function()
						obj.Enabled = false
					end)
				end
			end
		end
		local fieldBalloons = workspace.Balloons:FindFirstChild("FieldBalloons")
		if fieldBalloons then
			for _, balloon in ipairs(fieldBalloons:GetChildren()) do
				hideBalloonVisuals(balloon)
			end
			Connections:Add("hideballoons", fieldBalloons.ChildAdded:Connect(function(balloon)
				task.defer(hideBalloonVisuals, balloon)
			end))
		end
	else
		Connections:Cancel("hideballoons")
	end
end, "antilag", "balloons")
local destroyTexturesSwitch = antiLagFolder.AddSwitch("Destroy Textures", function(enabled)
	if enabled then
		local stickerPrinterModel = workspace.Toys["Sticker Printer"].StickerPrinterModel
		local stackModel = workspace.Toys["Sticker Stack"].StackModel
		local collectibles = workspace:FindFirstChild("Collectibles")
		local particles = workspace.Particles
		local packed = table.pack(workspace:GetDescendants())
		for _, object in ipairs(table.unpack(packed, 1, packed.n)) do
			local className = object.ClassName
			if className == "BasePart" or className == "Part" or className == "WedgePart" or className == "TrussPart"
				or className == "UnionOperation" or className == "SpawnLocation" then
				if object.CollisionGroup == "BoostBallBarrier" then
					object:Destroy()
				else
					object.Material = Enum.Material.Plastic
					object.Reflectance = 0
				end
			else
				local allowed, item15 = (className == "Decal" or className == "Texture") and object.Texture ~= "rbxassetid://3581259086"
					and not object:IsDescendantOf(stickerPrinterModel) and not object:IsDescendantOf(stackModel)
				local noIsDescendantOf
				if allowed then
					local hive = State.hive
					noIsDescendantOf = if hive then not object:IsDescendantOf(State.hive) else not hive
				else
					noIsDescendantOf = allowed
				end
				if noIsDescendantOf and (if collectibles then not object:IsDescendantOf(collectibles) else not collectibles)
					and not object:IsDescendantOf(particles) then
					object:Destroy()
				elseif className == "ParticleEmitter" then
					if object.Name ~= "PuffshroomSpores" and not (object:IsDescendantOf(particles)) then
						object:Destroy()
					end
				end
			end
		end
	end
	Settings.antilag.textures = enabled
	saveConfig()
end)
antiLagFolder.AddSwitch("Destroy Decorations", function(enabled)
	if enabled then
		local amulets = workspace:FindFirstChild("Amulets")
		if amulets then
			amulets:Destroy()
		end
		local shellAmulets = workspace:FindFirstChild("Shell Amulets")
		if shellAmulets then
			shellAmulets:Destroy()
		end
		local stickbugAmulets = workspace:FindFirstChild("Stickbug Amulets")
		if stickbugAmulets then
			stickbugAmulets:Destroy()
		end
		local ballArrowFolder = workspace:FindFirstChild("BallArrowFolder")
		if ballArrowFolder then
			ballArrowFolder:Destroy()
		end
		local boostBalls = workspace:FindFirstChild("BoostBalls")
		if boostBalls then
			boostBalls:Destroy()
		end
		local campsite = workspace:FindFirstChild("Campsite")
		if campsite then
			campsite:Destroy()
		end
		local classicMinigame = workspace:FindFirstChild("ClassicMinigame")
		if classicMinigame then
			classicMinigame:Destroy()
		end
		local cubs = workspace:FindFirstChild("Cubs")
		if cubs then
			cubs:Destroy()
		end
		local faces = workspace:FindFirstChild("Faces")
		if faces then
			faces:Destroy()
		end
		local fieldDecos = workspace:FindFirstChild("FieldDecos")
		if fieldDecos then
			fieldDecos:Destroy()
		end
		local frame = workspace:FindFirstChild("Frame")
		if frame then
			frame:Destroy()
		end
		local frogs = workspace:FindFirstChild("Frogs")
		if frogs then
			frogs:Destroy()
		end
		local item16 = workspace:FindFirstChild("Goo")
		if item16 then
			item16:Destroy()
		end
		local paths = workspace:FindFirstChild("Paths")
		if paths then
			paths:Destroy()
		end
		local invisibleWalls = workspace:FindFirstChild("Invisible Walls")
		if invisibleWalls then
			invisibleWalls:Destroy()
		end
		local leaderboards = workspace:FindFirstChild("Leaderboards")
		if leaderboards then
			leaderboards:Destroy()
		end
		local territories = workspace:FindFirstChild("Territories")
		if territories then
			territories:Destroy()
		end
		local theGamesEvent = workspace:FindFirstChild("TheGamesEvent")
		if theGamesEvent then
			theGamesEvent:Destroy()
		end
		local theGamesWideBanners = workspace:FindFirstChild("TheGames_WideBanners")
		if theGamesWideBanners then
			theGamesWideBanners:Destroy()
		end
		local beeBearHive = workspace:FindFirstChild("Bee Bear Hive")
		if beeBearHive then
			beeBearHive:Destroy()
		end
		local noobBear = workspace:FindFirstChild("Noob Bear")
		if noobBear then
			noobBear:Destroy()
		end
		local onettNPC = workspace:FindFirstChild("OnettNPC")
		if onettNPC then
			onettNPC:Destroy()
		end
		local proBear = workspace:FindFirstChild("Pro Bear")
		if proBear then
			proBear:Destroy()
		end
		local topBear = workspace:FindFirstChild("Top Bear")
		if topBear then
			topBear:Destroy()
		end
		local buckoAtHQ = workspace:FindFirstChild("BuckoAtHQ")
		if buckoAtHQ then
			buckoAtHQ:Destroy()
		end
		local rileyAtHQ = workspace:FindFirstChild("RileyAtHQ")
		if rileyAtHQ then
			rileyAtHQ:Destroy()
		end
		local honey = workspace:FindFirstChild("Honey")
		if honey then
			honey:Destroy()
		end
		local lion = workspace:FindFirstChild("Lion")
		if lion then
			lion:Destroy()
		end
		local object = workspace:FindFirstChild("Map")
		if object and object:FindFirstChild("Fences") then
			object.Fences:Destroy()
		end
		local hiveDeco = workspace:FindFirstChild("HiveDeco")
		if hiveDeco then
			local hiveModels = hiveDeco:FindFirstChild("HiveModels")
			if hiveModels then
				hiveModels:Destroy()
			end
			local stickerCanvases = hiveDeco:FindFirstChild("StickerCanvases")
			if stickerCanvases then
				stickerCanvases:Destroy()
			end
		end
		local hivePlatforms = workspace:FindFirstChild("HivePlatforms")
		if hivePlatforms then
			for _, child in ipairs(hivePlatforms:GetChildren()) do
				for _, child in ipairs(child:GetChildren()) do
					if child.Name == "Platform" then
						child.CanCollide = false
					elseif child.Name ~= "Hive" then
						if child.Name ~= "PlayerRef" then
							child:Destroy()
						end
					end
				end
			end
		end
		local decorations = workspace:FindFirstChild("Decorations")
		if decorations then
			local misc = decorations:FindFirstChild("Misc")
			if misc then
				for _, child in ipairs(misc:GetChildren()) do
					if string.find(child.Name, "Blue Flower") then
						child:Destroy()
					elseif child.Name == "Bamboo" then
						child:Destroy()
					elseif child.Name == "Bush" then
						child:Destroy()
					elseif child.Name == "Mushroom" then
						child:Destroy()
					end
				end
			end
			local zoneCave35 = decorations:FindFirstChild("35ZoneCave")
			if zoneCave35 then
				zoneCave35:Destroy()
			end
			local bubbleWandChimney = decorations:FindFirstChild("BubbleWandChimney")
			if bubbleWandChimney then
				bubbleWandChimney:Destroy()
			end
			local treatBooth = decorations:FindFirstChild("TreatBooth")
			if treatBooth then
				treatBooth:Destroy()
			end
			local coconutField = decorations:FindFirstChild("Coconut Field")
			if coconutField then
				coconutField:Destroy()
			end
			local pepperPatch = decorations:FindFirstChild("Pepper Patch")
			if pepperPatch then
				pepperPatch:Destroy()
			end
			local pineTree = decorations:FindFirstChild("Pine Tree")
			if pineTree then
				pineTree:Destroy()
			end
			local spiderCave = decorations:FindFirstChild("SpiderCave")
			if spiderCave then
				spiderCave:Destroy()
			end
			local petalShop = decorations:FindFirstChild("Petal Shop")
			if petalShop then
				petalShop:Destroy()
			end
			local jumpGames = decorations:FindFirstChild("JumpGames")
			if jumpGames then
				jumpGames:Destroy()
			end
			local pEggMaze = decorations:FindFirstChild("PEggMaze")
			if pEggMaze then
				pEggMaze:Destroy()
			end
			for _, child in ipairs(decorations:GetChildren()) do
				if string.find(child.Name, "Dandelion") or string.find(child.Name, "Clover") or string.find(child.Name, "Rose")
					or string.find(child.Name, "Sign") then
					child:Destroy()
				elseif string.find(child.Name, "Glider") then
					child:Destroy()
				elseif child.Name == "ShopWord" then
					child:Destroy()
				end
			end
		end
		for _, child in ipairs(workspace:GetChildren()) do
			if child.ClassName == "Part" and child.CollisionGroup == "BoostBallBarrier" then
				child:Destroy()
			end
		end
		for _, navLinkName in ipairs(removelinks) do
			navPoints[navLinkName] = nil
			navLinks[navLinkName] = nil
			for _, navLink in pairs(navLinks) do
				navLink[navLinkName] = nil
			end
		end
	end
end, "antilag", "decorations")
destroyTexturesSwitch.Set(Settings.antilag.textures)
antiLagFolder.AddSwitch("Disable 3D Rendering", function(enabled)
	RunService:Set3dRenderingEnabled(not enabled)
	if enabled then
		local packed = table.pack(Instance.new("Frame"))
		packed[1].Size = UDim2.new(1, 0, 1, 0)
		local item = packed[1]
		item.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		item.BorderSizePixel = 0
		item.ZIndex = 0
		item.Parent = screenGui
	else
		local frame = screenGui:FindFirstChild("Frame")
		if frame then
			frame:Destroy()
		end
	end
end, "antilag", "norender")
antiLagFolder.AddSwitch("Hide Other Players", function(enabled)
	if enabled and not Connections:Get("antilagplayers") then
		for _, item4 in game.Players:GetPlayers() do
			if item4 ~= LocalPlayer then
				item4.Character:Destroy()
			end
		end
		Connections:Add("antilagplayers", game.Players.PlayerAdded:Connect(function(player)
			if player ~= LocalPlayer then
				threadCount += 1

				local function item7(value8)
					value8:Destroy()
				end

				Connections:Add(threadCount, player.CharacterAdded:Connect(item7))
			end
		end))
	end
end, "antilag", "players")
antiLagFolder.AddSwitch("Hide BSS UI", function(enabled)
	LocalPlayer.PlayerGui.ScreenGui.Enabled = not enabled
end, "antilag", "bssui")
antiLagFolder.AddSwitch("Anti Lag", function(enabled)
	if not enabled or Connections:Get("antilag") then
		return
	end
	settings().Rendering.QualityLevel = "Level01"
	workspace.Terrain.WaterWaveSize = 0
	workspace.Terrain.WaterWaveSpeed = 0
	workspace.Terrain.WaterReflectance = 0
	workspace.Terrain.WaterTransparency = 0
	Lighting.GlobalShadows = false
	Lighting.FogEnd = math.huge
	Lighting.FogStart = math.huge
	Lighting.Brightness = 0
	Connections:Add("antilag", Lighting.Changed:Connect(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = math.huge
		Lighting.FogStart = math.huge
		Lighting.Brightness = 0
	end))
	Game:Event("PlayerSettingsEvent", "PollenPopUps", false)
end, "antilag", "main")
antiLagFolder.Toggle(true, true)
detectedFeaturesFolder.AddLabel("Use this at your own risk")
