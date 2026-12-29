homeFolder = Controls.home.AddFolder("Home")
serverTime = workspace.ServerTime
Threads:Add("Stats", function()
	while true do
		local uptime = os.clock() - State.start
		Gui.SetStats({
			honey = State.honeymade,
			rate = State.honeymade / math.max(uptime, 1) * 3600,
			uptime = uptime,
			server = serverTime.Value,
		})
		task.wait(1)
	end
end)
Threads:Add("Statistics", function()
	local stats = Report.stats
	local lastHoney = State.honeymade
	local startTickets
	while task.wait(Report.step) do
		local coreStats = LocalPlayer.CoreStats
		local activity = Threads:Get("Autofarm") and State.activity or 3
		local buffs, nectars, planters = {}, {}, {}
		for name, label in pairs(Buffs.Graph) do
			buffs[name] = tonumber((string.gsub(label.Text, "x", ""))) or 1
		end
		for name, bar in pairs(Buffs.Nectar) do
			nectars[name] = math.clamp(bar.Size.Y.Scale, 0, 1)
		end
		pcall(function()
			for _, planter in ipairs(Objects.planters) do
				table.insert(planters, { name = planter.name, field = planter.field, text = (string.gsub(planterText(planter), " left", "")) })
			end
		end)
		table.insert(stats.samples, {
			honey = State.honeymade - lastHoney,
			backpack = math.clamp(coreStats.Pollen.Value / math.max(coreStats.Capacity.Value, 1), 0, 1),
			activity = activity,
			buffs = buffs,
		})
		if #stats.samples > 720 then
			table.remove(stats.samples, 1)
		end
		lastHoney = State.honeymade
		stats.activityTime[activity] += Report.step
		stats.sampled += 1
		stats.counters = table.clone(Webhook.stats)
		if Game.ClientStatCache then
			local received = Inventory.GetReceived(Game:Cache("Totals"), "Ticket")
			startTickets = startTickets or received
			stats.counters["Collected Tickets"] = received - startTickets
		end
		stats.honey, stats.total, stats.time = State.honeymade, coreStats.Honey.Value, os.time()
		stats.nectars, stats.planters = nectars, planters
		if stats.sampled % 12 == 0 then
			table.insert(stats.growth, { honey = stats.honey, counters = stats.counters })
		end
	end
end)
Threads:Add("Session Items", function()
	local rows = {
		{ itemType = "Blueberry", title = "Blueberry" },
		{ itemType = "Strawberry", title = "Strawberry" },
		{ itemType = "Pineapple", title = "Pineapple" },
		{ itemType = "SunflowerSeed", title = "Sunflower Seed" },
	}
	Gui.SetStats({ items = rows })
	while not Game.ClientStatCache do
		task.wait(1)
	end
	local totals = Game:Cache("Totals")
	for _, row in ipairs(rows) do
		row.start = Inventory.GetReceived(totals, row.itemType)
	end
	while task.wait(1) do
		totals = Game:Cache("Totals")
		for _, row in ipairs(rows) do
			row.count = Inventory.GetReceived(totals, row.itemType) - row.start
		end
	end
end)
Controls["Stop Everything"] = homeFolder.AddSwitch("Stop Everything", function(enabled)
	local enabled2
	local state
	if enabled then
		local state
		if Threads:Get("Autofarm") then
			Threads:Cancel("Autofarm")
			stopMovement()
			state = State
			enabled = enabled or nil
		else
			state = State
		end
		state.stop = enabled
		return
	end
	for _, entryName in ipairs({ "Moon Amulet", "Star Amulet", "Mutations", "Royal Jelly", "Gifted Basic" }) do
		if Threads:Get("Auto " .. entryName) then
			Gui.Notify("Warning", "Auto " .. entryName .. " is still running")
			Controls["Stop Everything"].Set(true)
			return
		end
	end
	if Settings.autofarm.enabled then
		if not Threads:Get("Autofarm") then
			Threads:Add("Autofarm", startMainLoop)
		end
		state = State
		enabled2 = nil
	else
		state = State
		enabled2 = enabled or nil
	end
	state.stop = enabled2
end)
homeFolder.AddKey("Stop Key", function()
	local stop = not State.stop
	Controls["Stop Everything"].Set(stop)
	if (State.stop == true) == stop then
		Gui.Notify("Stop Everything", if stop then "Everything is stopped" else "Working again")
	end
end, "misc", "stopkey", { Tooltip = "Press it to stop, press again to resume" })
Console.log("Started")
