do
	local hudFolder = Controls.home.AddFolder("HUD", true)
	local panelNames = { "Status", "Session", "Timers", "Planters" }
	local bosses = {
		["Coconut Crab"] = "CoconutCrab", ["Commando Chick"] = "Commando Chick", ["Stump Snail"] = "StumpSnail",
		["Tunnel Bear"] = "TunnelBear", ["King Beetle"] = "King Beetle Cave", Werewolf = "WerewolfCave",
		Spider = "Spider Cave", Scorpion = "RoseBush",
	}
	local enabled = false
	local selected = {}
	local flagCheckedAt = nil
	local flagged = false
	local panels = {
		Status = Gui.AddPanel("Status", 0.35),
		Session = Gui.AddPanel("Session", 0.5),
		Timers = Gui.AddPanel("Timers", 0.6),
		Planters = Gui.AddPanel("Planters", 0.58),
	}
	local fullGrowthPlanters = { ["Ticket Planter"] = true, ["Sticker Planter"] = true, ["Festive Planter"] = true }
	local getRows = {}

	local function currentTask(humanoid)
		if State.stop then
			return "Stopped"
		elseif not Threads:Get("Autofarm") then
			return "Idle"
		elseif not humanoid or humanoid.Health == 0 then
			return "Respawning"
		elseif State.fasttween then
			return "Collecting rare item"
		elseif State.task then
			return State.task
		elseif State.activity == 1 then
			return State.stopface and "Going to field" or "Farming"
		end
		return "Choosing task"
	end

	function getRows.Status()
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChild("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local field = root and fieldAt(root.Position)
		local rows = { { label = "Doing", value = currentTask(humanoid) } }
		if Threads:Get("Autofarm") and State.activity == 1 and not State.task and fieldName then
			table.insert(rows, { label = "Field", value = fieldName })
		elseif field then
			table.insert(rows, { label = "Field", value = field.Name })
		end
		if Settings.autoquest.enabled and Quests.text and os.clock() - Quests.texttime < 35 then
			local text = string.gsub(Quests.text, "^Auto Quest: ", "")
			table.insert(rows, { label = "Quest", value = text })
		end
		return rows
	end

	function getRows.Session()
		local uptime = os.clock() - State.start
		if not flagCheckedAt or os.clock() - flagCheckedAt > 60 then
			flagCheckedAt = os.clock()
			flagged = (Game:Cache("Eggs").CheaterFlag or 0) > 0
		end
		local debuffed = secureCall(Game.BuffTile, "Cheater Debuff") ~= nil
		return {
			{ label = "Honey", value = shortNumber(State.honeymade) },
			{ label = "Per Hour", value = shortNumber(State.honeymade / uptime * 3600) },
			{ label = "Uptime", value = formatTime(uptime) },
			{
				label = "Cheater Flag",
				value = flagged and "Flagged" or "Not found",
				color = flagged and "red" or "ready",
			},
			{
				label = "Cheater Debuff",
				value = debuffed and "Pollen x0.1" or "Not found",
				color = debuffed and "red" or "ready",
			},
		}
	end

	function getRows.Timers()
		local rows = {}
		for bossName, spawnerName in pairs(bosses) do
			local spawner = Spawners[spawnerName]
			if spawner then
				local timeLeft = isMobReady(spawner, true)
				table.insert(rows, {
					label = bossName,
					value = timeLeft or "Ready",
					color = not timeLeft and "ready" or nil,
					readyAt = timeLeft and getCachedTime(spawner.Name) or 0,
				})
			end
		end
		table.sort(rows, function(left, right)
			if left.readyAt == right.readyAt then
				return left.label < right.label
			end
			return left.readyAt < right.readyAt
		end)
		return rows
	end

	local function getGrowthRate(planter)
		local percent = planter.percent.Value
		local hours = PlanterData[planter.name]
		local info = PlanterData.planters[planter.name]
		local expected = hours and (info and info.GrowthFields[planter.field] or 1) / (hours * 3600)
		local growth = planter.growth
		if not growth or percent < growth.last or percent - growth.last > 0.05 then
			planter.growth = { last = percent }
			return expected
		end
		if percent > growth.last then
			growth.last = percent
			if not growth.time then
				growth.time = os.clock()
				growth.start = percent
			elseif os.clock() - growth.time > 120 then
				growth.rate = (percent - growth.start) / (os.clock() - growth.time)
			end
		end
		return growth.rate or expected
	end

	local function getHarvestRule(planter)
		local planters = Settings.planters
		if not planters.enabled then
			return
		end
		if planters.method == "Nectar" then
			return planters.nectar
		elseif planters.method == "Cycles" then
			return planters.cycles.lastcycle and planters.cycles["cycle" .. planters.cycles.lastcycle]
		end
		for i = 1, 3 do
			local entry = planters.manual["planter" .. i]
			if entry.harvest and entry.planter == planter.name then
				return entry
			end
		end
	end

	local function getHarvestTime(planter)
		local rate = getGrowthRate(planter)
		local rule = getHarvestRule(planter)
		local hours = PlanterData[planter.name]
		local target = 1
		local timeLeft = math.huge
		if rule and not fullGrowthPlanters[planter.name] and not Inventory.NeedsFullGrowth(planter) then
			if rule.harvestatpercentage then
				target = rule.harvestat / 100
			end
			if rule.harvestaftertime then
				if Settings.planters.method ~= "Cycles" then
					target = hours and math.min(target, rule.timetoharvest / hours) or target
				elseif Settings.planters.cycles.started then
					timeLeft = rule.timetoharvest * 3600 - (os.time() - Settings.planters.cycles.started)
				end
			end
		end
		if planter.percent.Value >= target then
			return 0
		end
		return rate and math.min(timeLeft, (target - planter.percent.Value) / rate)
	end

	function getRows.Planters()
		local rows = {}
		for _, planter in ipairs(Objects.planters) do
			local shortName = string.gsub(planter.name, " Planter$", "")
			local fieldName = string.gsub(string.gsub(string.gsub(planter.field, " Field$", ""), " Patch$", ""), " Forest$", "")
			local timeLeft = getHarvestTime(planter)
			local value = string.format("%.1f%%", math.floor(planter.percent.Value * 1000) / 10)
			if timeLeft and timeLeft > 0 then
				local minutes = math.ceil(timeLeft / 60)
				value ..= minutes >= 60 and string.format(", %dh %dm", minutes // 60, minutes % 60) or ", " .. minutes .. "m"
			end
			local ready = timeLeft and timeLeft <= 0
			table.insert(rows, {
				label = shortName .. " (" .. fieldName .. ")",
				value = ready and "Ready" or value,
				color = ready and "ready" or nil,
			})
		end
		return rows
	end

	local function refresh()
		for _, name in ipairs(panelNames) do
			local rows = nil
			if enabled and selected[name] then
				local ok, result = pcall(getRows[name])
				rows = ok and result or nil
			end
			panels[name](rows)
		end
		local ok, status = pcall(getRows.Status)
		if ok then
			Gui.SetStats({ doing = status[1].value, field = status[2] and status[2].label == "Field" and status[2].value })
		end
	end

	hudFolder.AddSwitch("Show HUD", function(state)
		enabled = state
		refresh()
	end, "hud", "enabled")
	hudFolder.AddDropdown("Panels", panelNames, nil, function(choice)
		selected = choice
		refresh()
	end, "hud", "panels", { Multiple = true })
	hudFolder.AddSwitch("Show Prizm Console", function(state)
		Console.toggle(state)
	end, "misc", "console")
	hudFolder.Toggle(true, true)
	Threads:Add("HUD", function()
		while task.wait(1) do
			refresh()
		end
	end)
end
