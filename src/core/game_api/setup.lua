function Game.Setup(api)
	api.Events = ReplicatedStorage.Events
	api.Badges = require(ReplicatedStorage.Badges)
	api.ItemPackages = require(ReplicatedStorage.ItemPackages)
	api.ClientStatCache = require(ReplicatedStorage.ClientStatCache)
	api.CyclingShopTools = require(ReplicatedStorage.ShopTools.CyclingShopTools)
	api.StickerStack = require(ReplicatedStorage.StickerStack)
	api.Quests = require(ReplicatedStorage.Quests)
	api.BuffTile = require(ReplicatedStorage.Gui.TileDisplay.BuffTile).GetBuffTile
	api.MemoryMatch = require(ReplicatedStorage.Gui.MemoryMatch).RegisterTileSelected
	api.LocalCollect = require(ReplicatedStorage.Collectors.LocalCollect).Run
	local localRunes = ReplicatedStorage:FindFirstChild("LocalRunes")
	if localRunes then
		local runes = require(ReplicatedStorage.Runes)
		api.LocalRunes = require(localRunes)
		api.RuneTexts = { Activate = runes.Config.TEXT_BUTTON, Change = runes.Config.TEXT_BUTTON_CHANGE }
	end
	api.LocalPlanters = require(ReplicatedStorage.LocalPlanters).CheckForNearbyHarvestablePlanters
	api.MemoryMatchManager = require(ReplicatedStorage.MemoryMatchManager).SetActiveGame
	api.ClientMonsterTools = require(ReplicatedStorage.ClientMonsterTools).GetSpawnerCooldown
	api.RoboBearGuiClose = require(ReplicatedStorage.Gui.RoboBearGui).ClosePromptBox
	api.GateManager = require(ReplicatedStorage.GateManager).UpdateGateColors
	api.Blender = require(ReplicatedStorage.BlenderRecipes).Get
	api.EggTypes = require(ReplicatedStorage.EggTypes).GetTypes
	api.StatReqs = require(ReplicatedStorage.StatReqs).Check
	api.BeeMutations = require(ReplicatedStorage.BeeStats.BeeMutations)
	api.BeeStats = require(ReplicatedStorage.BeeStats)
	api.LocalBees = require(ReplicatedStorage.LocalAnimation.LocalBees)
	local activatables = ReplicatedStorage.Activatables
	api.Hives = require(activatables.Hives).ButtonEffect
	api.NPCs = require(activatables.NPCs).ButtonEffect
	api.Shops = require(activatables.Shops).ButtonEffect
	api.Toys = require(activatables.Toys).ButtonEffect
	api.ToysText = require(activatables.Toys).ButtonText
	secureCall(api.LocalCollect)
	if type(debug.getupvalue(api.LocalPlanters, 1)) ~= "table" then
		error("debug.getupvalue failed")
	end
	if getconnections(gameFrames.Dialog.ButtonOverlay.MouseButton1Click)[1].Function then
		return
	end
	error("getconnections failed")
end

function Game:Cache(...)
	return secureCall(self.ClientStatCache.Get, nil, ...)
end

function Game:CacheUpdate(...)
	return secureCall(self.ClientStatCache.Update, nil, ...)
end

function Game:CacheSet(...)
	return secureCall(self.ClientStatCache.Set, nil, ...)
end

function Game:Event(eventName, ...)
	local event = self.Events[eventName]
	return (if event:IsA("RemoteEvent") then event.FireServer else event.InvokeServer)(event, ...)
end

function Game:CanBuy(player, item, amount)
	if item then
		if not item[1] then
			item = { item }
		end
		for _, entry in ipairs(item) do
			if entry.Category == "Honey" and LocalPlayer.CoreStats.Honey.Value < entry.Amount
				or entry.Category ~= "Honey" and not secureCall(self.ItemPackages.PlayerHas, entry, player) then
				return false
			end
		end
	else
		local list = secureCall(self.ItemPackages.GetCost, amount, player)
		if not list then
			return false
		end
		if not list[1] then
			list = { list }
		end
		for _, entry in ipairs(list) do
			if entry.Category == "Honey" and LocalPlayer.CoreStats.Honey.Value < entry.Amount
				or entry.Category ~= "Honey" and not secureCall(self.ItemPackages.PlayerHas, entry, player) then
				return false
			end
		end
	end
	return true
end
