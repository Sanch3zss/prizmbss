Connections:Add("planters", workspace.Planters.ChildAdded:Connect(function(child)
	if child.Name ~= "PlanterBulb" or not child:FindFirstChild("Gui Attach") then
		return
	end
	local textLabel = child["Gui Attach"]["Planter Gui"].Bar.TextLabel
	table.insert(Objects.planters, {
		field = fieldAt(child.Position).Name,
		position = child.Position,
		name = string.match(textLabel.Text, "(.+)%s%("),
		puffshrooms = child.PuffshroomSpores,
		percent = child.GrowthPercent,
		textLabel = textLabel,
	})
end))
Connections:Add("planters2", workspace.Planters.ChildRemoved:Connect(function(child)
	if child.Name == "PlanterBulb" and child:FindFirstChild("Gui Attach") then
		local matched = string.match(child["Gui Attach"]["Planter Gui"].Bar.TextLabel.Text, "(.+)%s%(")
		for index, planter in ipairs(Objects.planters) do
			if planter.name ~= matched then
				continue
			end
			table.remove(Objects.planters, index)
			return
		end
	end
end))
for _, planter in ipairs(workspace.Planters:GetChildren()) do
	if planter.Name == "PlanterBulb" and planter:FindFirstChild("Gui Attach") then
		local textLabel = planter["Gui Attach"]["Planter Gui"].Bar.TextLabel
		local field = fieldAt(planter.Position)
		if field then
			table.insert(Objects.planters, {
				field = field.Name,
				position = planter.Position,
				name = string.match(textLabel.Text, "(.+)%s%("),
				puffshrooms = planter.PuffshroomSpores,
				percent = planter.GrowthPercent,
				textLabel = textLabel,
			})
		end
	end
end
local options2 = {
	["Coconut Crab (Lvl 12)"] = "cococrab",
	["King Beetle (Lvl 7)"] = "kingbeetle",
	["Stump Snail (Lvl 6)"] = "stumpsnail",
	["Tunnel Bear (Lvl 9)"] = "tunnelbear",
}
local options3 = {
	Aphid = Objects.aphids,
	Stick = Objects.stickbug,
	Snowbear = Objects.snowbear,
	["Windy Bee"] = Objects.windymob,
	["Commando Chick"] = Objects.commando,
	["Gifted Vicious"] = Objects.giftedvicious,
	Vicious = Objects.vicious,
}
Connections:Add("monsters", workspace.Monsters.ChildAdded:Connect(function(child)
	local childName = child.Name
	local entry = options2[childName]
	local mobs
	if entry then
		mobs = Objects[entry]
	else
		if childName == "Mondo Chick (Lvl 8)" then
			Objects.mondo = child
			return
		end
		for key, option in pairs(options3) do
			if string.find(childName, key, 1, true) then
				option[child] = true
				return
			end
		end
		mobs = Objects.mobs
	end
	mobs[child] = true
end))
Connections:Add("monsters2", workspace.Monsters.ChildRemoved:Connect(function(child)
	State.deaths[child] = os.clock()
	local childName = child.Name
	local entry = options2[childName]
	if entry then
		Objects[entry][child] = nil
		return
	end
	if childName == "Mondo Chick (Lvl 8)" then
		Objects.mondo = nil
		return
	end
	for key, option in pairs(options3) do
		if string.find(childName, key, 1, true) then
			option[child] = nil
			return
		end
	end
	Objects.mobs[child] = nil
end))
local mobs
for _, monster in ipairs(workspace.Monsters:GetChildren()) do
	local monsterName = monster.Name
	local entry = options2[monsterName]
	if entry then
		mobs = Objects[entry]
	else
		if monsterName == "Mondo Chick (Lvl 8)" then
			Objects.mondo = monster
		else
			local done = nil
			for key, option in pairs(options3) do
				if string.find(monsterName, key, 1, true) then
					option[monster] = true
					done = true
				else
					done = nil
					continue
				end
				break
			end
			if not done then
				mobs = Objects.mobs
				mobs[monster] = true
			end
		end
		continue
	end
	mobs[monster] = true
end
Connections:Add("disconnect", getService("GuiService").ErrorMessageChanged:Connect(function(kickMessage)
	if not State.disconnect and Settings.webhook.enabled and Settings.webhook.url ~= "" then
		threadCount += 1
		Threads:Add(threadCount, function()
			httprequest({
				Method = "POST",
				Url = Settings.webhook.url,
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode({
					username = "Prizm BSS",
					avatar_url = assetUrl("icon.png"),
					content = if Settings.webhook.disconnectid == "" then kickMessage else "<@!" .. Settings.webhook.disconnectid .. "> " .. kickMessage,
				}),
			}, "Failed to send webhook:")
		end)
	end
	local stats = Webhook.stats
	stats.Disconnects = stats.Disconnects + 1
	State.disconnect = true
	flushConfig()
	if Settings.misc.autorejoin2 then
		task.wait(3)
		TeleportService:TeleportCancel()
		TeleportService:Teleport(game.PlaceId, LocalPlayer)
		return
	end
end))
Connections:Add("reconnect", TeleportService.TeleportInitFailed:Connect(function()
	task.wait(3)
	TeleportService:TeleportCancel()
	TeleportService:Teleport(game.PlaceId, LocalPlayer)
end))
