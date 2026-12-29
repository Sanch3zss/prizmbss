do
	local planters = Controls.planters
	local plantersFolder = planters.AddFolder("Planters")
	local planterTimersFolder = planters.AddFolder("Planter Timers", true)
	local list = {}
	local list2 = {}
	local nectarFolder = nil
	Controls["Auto Planters"] = plantersFolder.AddSwitch("Auto Planters", nil, "planters", "enabled")
	plantersFolder.AddDropdown("Method", { "Manual", "Nectar", "Cycles" }, nil, function(choice)
		if nectarFolder then
			if choice == "Manual" then
				for _, entry in ipairs(list2) do
					entry.SetVisible(false)
				end
				for _, entry in ipairs(list) do
					entry.SetVisible(true)
				end
				nectarFolder.SetVisible(false)
			elseif choice == "Nectar" then
				for _, entry in ipairs(list2) do
					entry.SetVisible(false)
				end
				for _, entry in ipairs(list) do
					entry.SetVisible(false)
				end
				nectarFolder.SetVisible(true)
			elseif choice == "Cycles" then
				for _, entry in ipairs(list2) do
					entry.SetVisible(true)
				end
				for _, entry in ipairs(list) do
					entry.SetVisible(false)
				end
				nectarFolder.SetVisible(false)
			end
		end
	end, "planters", "method", { Width = 250 })
	plantersFolder.Toggle(true)
	local planter10Label = planterTimersFolder.AddLabel("Planter 1: 0?")
	local planter20Label = planterTimersFolder.AddLabel("Planter 2: 0?")
	local planter30Label = planterTimersFolder.AddLabel("Planter 3: 0?")
	planterTimersFolder.Toggle(true, true)
	Threads:Add("PlanterStats", function()
		while task.wait(3) do
			for i = 1, 3 do
				local text = planterText(Objects.planters[i], true) or "Planter " .. i .. ": 0?"
				if i == 1 then
					Gui.SetText(planter10Label, text)
				elseif i == 2 then
					Gui.SetText(planter20Label, text)
				elseif i == 3 then
					Gui.SetText(planter30Label, text)
				end
			end
		end
	end)
	local planterNames = {
		"Paper Planter", "Ticket Planter", "Sticker Planter", "Festive Planter", "Plastic Planter", "Candy Planter",
		"Red Clay Planter", "Blue Clay Planter", "Tacky Planter", "Pesticide Planter", "Petal Planter",
		"Heat-Treated Planter", "Hydroponic Planter", "The Planter Of Plenty",
	}
	for i = 1, 3 do
		local planterFolder = Controls.planters.AddFolder("Planter " .. i)
		local entry = Settings.planters.manual["planter" .. i]
		list[i] = planterFolder
		if Settings.planters.method ~= "Manual" then
			planterFolder.SetVisible(false)
		end
		Controls["Auto Harvest" .. i] = planterFolder.AddSwitch("Auto Harvest", nil, entry, "harvest")
		Controls["Auto Plant" .. i] = planterFolder.AddSwitch("Auto Plant", nil, entry, "plant")
		if i == 1 then
			planterFolder.AddSwitch("Farm In Field", nil, Settings.planters.manual, "farmfield")
		end
		planterFolder.AddSwitch("Don't Harvest Smoking", nil, entry, "ignoresmoking")
		planterFolder.AddDropdown("Planter", planterNames, nil, nil, entry, "planter", { Planter = true, Width = 250 })
		planterFolder.AddDropdown("Field 1", unlockedFields, true, nil, entry, "field1", { Field = true, Width = 250 })
		for i = 2, 4 do
			planterFolder.AddDropdown("Field " .. i, unlockedFields, true, nil, entry, "field" .. i, { Field = true, Start = "None", Width = 250 })
		end
		planterFolder.AddSwitch("Harvest At Percentage", nil, entry, "harvestatpercentage")
		planterFolder.AddSlider("Harvest At", nil, 1, 100, entry, "harvestat", { Left = true })
		planterFolder.AddSwitch("Harvest After Time", nil, entry, "harvestaftertime")
		planterFolder.AddSlider("Time To Harvest (hours)", nil, 1, 16, entry, "timetoharvest", { Left = true })
	end
	nectarFolder = planters.AddFolder("Nectar")
	local nectar = Settings.planters.nectar
	local list3 = {}
	local done = nil
	local done2 = nil
	if Settings.planters.method ~= "Nectar" then
		nectarFolder.SetVisible(false)
	end
	nectarFolder.AddSwitch("Farm In Field", nil, nectar, "farmfield")
	nectarFolder.AddSwitch("Don't Harvest Smoking", nil, nectar, "ignoresmoking")
	nectarFolder.AddSwitch("Ignore Field Degradation", nil, nectar, "ignorefielddeg")
	local presetDropdown = nectarFolder.AddDropdown("Preset", { "Blue", "Red", "White", "Custom" }, nil, function(choice)
		local function setPlanterReward(rewardName, bees)
			list3[rewardName].Set(true)
			list3[rewardName .. "p"].Set(bees)
			local setMinimum = list3[rewardName .. "min"].Set
			local maximum
			if bees < 4 then
				maximum = 18
			elseif bees == 4 then
				maximum = 15
			else
				maximum = 10
			end
			setMinimum(maximum)
		end

		if not done2 then
			return
		end
		done = true
		if choice == "Blue" then
			for index, nectar in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
				setPlanterReward(nectar, index)
			end
		elseif choice == "Red" then
			for index, nectar in ipairs({ "Invigorating", "Refreshing", "Motivating", "Satisfying", "Comforting" }) do
				setPlanterReward(nectar, index)
			end
		elseif choice == "White" then
			for index, nectar in ipairs({ "Satisfying", "Motivating", "Refreshing", "Comforting", "Invigorating" }) do
				setPlanterReward(nectar, index)
			end
		end
		done = nil
	end, nectar, "preset", { Width = 250 })
	Controls["Allowed Planters"] = nectarFolder.AddDropdown("Allowed Planters", planterNames, nil, nil, nectar, "allowedplanters", { Planter = true, Multiple = true, Width = 250 })
	nectarFolder.AddDropdown("Allowed Fields", unlockedFields, true, nil, nectar, "blacklistedfields", { Field = true, Multiple = true, Blacklist = true, Width = 250 })
	nectarFolder.AddSwitch("Harvest At Percentage", nil, nectar, "harvestatpercentage")
	nectarFolder.AddSlider("Harvest At", nil, 1, 100, nectar, "harvestat", { Left = true })
	nectarFolder.AddSwitch("Harvest After Time", nil, nectar, "harvestaftertime")
	nectarFolder.AddSlider("Time To Harvest (hours)", nil, 1, 6, nectar, "timetoharvest", { Left = true })
	for _, nectar2 in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
		if type(nectar[string.lower(nectar2)]) ~= "boolean" then
			nectar[string.lower(nectar2)] = false
		end
		list3[nectar2] = nectarFolder.AddSwitch("Farm " .. nectar2 .. " Nectar", function()
			if done2 and not done then
				presetDropdown.Set("Custom")
				return
			end
		end, nectar, string.lower(nectar2))
		list3[nectar2 .. "p"] = nectarFolder.AddSlider("Priority", function()
			if done2 and not done then
				presetDropdown.Set("Custom")
				return
			end
		end, 1, 5, nectar, string.lower(nectar2) .. "p", { Left = true })
		list3[nectar2 .. "min"] = nectarFolder.AddSlider("Minimum (hours)", function()
			if done2 and not done then
				presetDropdown.Set("Custom")
				return
			end
		end, 1, 24, nectar, string.lower(nectar2) .. "min2", { Left = true })
	end
	done2 = true
	nectarFolder.AddLabel("Priority 1 is more important")
	nectarFolder.Toggle(true, true)
	local list4 = {}
	table.insert(list4, "None")
	for _, planterName in ipairs(planterNames) do
		table.insert(list4, planterName)
	end
	for i = 1, 5 do
		local cycleFolder = planters.AddFolder("Cycle " .. i)
		local cycle = Settings.planters.cycles["cycle" .. i]
		list2[i] = cycleFolder
		if Settings.planters.method ~= "Cycles" then
			cycleFolder.SetVisible(false)
		end
		cycleFolder.AddSwitch("Harvest At Percentage", nil, cycle, "harvestatpercentage")
		cycleFolder.AddSlider("Harvest At", nil, 1, 100, cycle, "harvestat", { Left = true })
		cycleFolder.AddSwitch("Harvest After Time", nil, cycle, "harvestaftertime")
		cycleFolder.AddSlider("Time To Harvest (hours)", nil, 1, 6, cycle, "timetoharvest", { Left = true })
		cycleFolder.AddSwitch("Don't Harvest Smoking", nil, cycle, "ignoresmoking")
		for i = 1, 3 do
			local entry = cycle["planter" .. i]
			cycleFolder.AddHorizontalAlignment(5)
			cycleFolder.AddLabel("Planter " .. i)
			cycleFolder.AddDropdown("Planter", list4, nil, nil, entry, "planter", { Planter = true, Width = 250 })
			cycleFolder.AddDropdown("Field", unlockedFields, true, nil, entry, "field", { Field = true, Width = 250 })
		end
	end
	local monthlyRewardsFolder = planters.AddFolder("Monthly Rewards", true)
	local rewards = Settings.planters.rewards
	monthlyRewardsFolder.AddLabel("Warning: Deleting prizmplanters.json will reset all timers.")
	Controls["Auto Monthly Rewards"] = monthlyRewardsFolder.AddSwitch("Auto Monthly Rewards", nil, rewards, "enabled")
	monthlyRewardsFolder.AddSwitch("Farm Super Smoothie", nil, rewards, "smoothie", { Tooltip = "This will plant POP in Bamboo Field" })
	monthlyRewardsFolder.AddSwitch("Farm Swirled Wax", nil, rewards, "swirledwax")
	local addDropdown = monthlyRewardsFolder.AddDropdown
	Controls["Swirled Wax Planters"] = addDropdown("Swirled Wax Planters", {
		[1] = "Plastic Planter",
		[2] = "Candy Planter",
		[3] = "Red Clay Planter",
		[4] = "Blue Clay Planter",
		[5] = "Tacky Planter",
		[6] = "Pesticide Planter",
		[7] = "Heat-Treated Planter",
		[8] = "Hydroponic Planter",
		[9] = "Petal Planter",
	}, nil, nil, rewards, "swirledwaxp", { Planter = true, Multiple = true })
	monthlyRewardsFolder.AddSwitch("Farm Caustic Wax", nil, rewards, "causticwax")
	Controls["Caustic Wax Planters"] = monthlyRewardsFolder.AddDropdown("Caustic Wax Planters", {
		"Plastic Planter",
		"Candy Planter",
		"Red Clay Planter",
		"Blue Clay Planter",
		"Tacky Planter",
		"Heat-Treated Planter",
		"Hydroponic Planter",
		"Petal Planter",
	}, nil, nil, rewards, "causticwaxp", { Planter = true, Multiple = true })
	monthlyRewardsFolder.AddButton("Print Timers", function()
		local done = nil
		if PlanterData.timers.swirled then
			done = nil
			for key, entry in pairs(PlanterData.timers.swirled) do
				local elapsed = PlanterData.swirled[key].cooldown - (os.time() - entry)
				local text
				if elapsed >= 86400 then
					text = string.format("%02i:%02i:%02i:%02i", math.floor(elapsed / 86400), math.floor(elapsed % 86400 / 3600), math.floor(elapsed % 3600 / 60), math.floor(elapsed % 60))
				elseif elapsed >= 3600 then
					text = string.format("%02i:%02i:%02i", math.floor(elapsed / 3600), math.floor(elapsed % 3600 / 60), math.floor(elapsed % 60))
				elseif elapsed > 60 then
					text = string.format("%02i:%02i", math.floor(elapsed / 60), math.floor(elapsed % 60))
				else
					text = math.floor(elapsed) .. "s"
				end
				Console.log(key, PlanterData.swirled[key].field, "(Swirled):", text)
				done = true
			end
		end
		if PlanterData.timers.caustic then
			for key, entry in pairs(PlanterData.timers.caustic) do
				local elapsed = PlanterData.caustic[key].cooldown - (os.time() - entry)
				local text
				if elapsed >= 86400 then
					text = string.format("%02i:%02i:%02i:%02i", math.floor(elapsed / 86400), math.floor(elapsed % 86400 / 3600), math.floor(elapsed % 3600 / 60), math.floor(elapsed % 60))
				elseif elapsed >= 3600 then
					text = string.format("%02i:%02i:%02i", math.floor(elapsed / 3600), math.floor(elapsed % 3600 / 60), math.floor(elapsed % 60))
				elseif elapsed > 60 then
					text = string.format("%02i:%02i", math.floor(elapsed / 60), math.floor(elapsed % 60))
				else
					text = math.floor(elapsed) .. "s"
				end
				Console.log(key, PlanterData.caustic[key].field, "(Caustic):", text)
				done = true
			end
		end
		if done then
			return
		end
		Console.log("No planter timers found.")
	end, 96)
	monthlyRewardsFolder.Toggle(true, true)
end
