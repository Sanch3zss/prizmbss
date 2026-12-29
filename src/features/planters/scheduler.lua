function handlePlanters()
	local list = {}
	if Settings.planters.rewards.enabled and not Settings.planters.rewards.smoothie then
		local rewards = Settings.planters.rewards
		local count = 0
		if rewards.swirledwax and rewards.swirledwaxp then
			for key in pairs(rewards.swirledwaxp) do
				count += 1
			end
		end
		if rewards.causticwax and rewards.causticwaxp then
			for key in pairs(rewards.causticwaxp) do
				count += 1
			end
		end
		if count == 0 then
			Controls["Auto Monthly Rewards"].Set(false)
			Gui.Notify("Auto Monthly Rewards", "You must select at least one planter")
		end
	end
	if Settings.planters.method == "Nectar" then
		local nectar = Settings.planters.nectar
		if not nectar.allowedplanters then
			Controls["Auto Planters"].Set(false)
			Gui.Notify("Auto Planters", "You must select at least one planter")
			return
		end
		local count = 0
		for key in pairs(nectar.allowedplanters) do
			count += 1
		end
		if count == 0 then
			Controls["Auto Planters"].Set(false)
			Gui.Notify("Auto Planters", "You must select at least one planter")
			return
		end
		if not nectar.comforting and not nectar.motivating and not nectar.satisfying and not nectar.refreshing
			and not nectar.invigorating then
			Controls["Auto Planters"].Set(false)
			Gui.Notify("Auto Planters", "You must select at least one nectar type")
			return
		end
		if not nectar.harvestatpercentage and not nectar.harvestaftertime then
			Controls["Auto Planters"].Set(false)
			Gui.Notify("Auto Planters", "You must select a harvest condition")
			return
		end
	end
	local lastcycle = nil
	if Settings.planters.method == "Cycles" then
		local cycles = Settings.planters.cycles
		local jump = false
		if cycles.lastcycle and cycles.started then
			local entry = cycles["cycle" .. cycles.lastcycle]
			if not entry.harvestatpercentage and not entry.harvestaftertime then
				Gui.Notify("Auto Planters", "You must select a harvest condition")
				Controls["Auto Planters"].Set(false)
				return
			end
			local jump2 = false
			if entry.harvestaftertime then
				local started = cycles.started
				if entry.timetoharvest * 3600 < os.time() - started then
					jump2 = true
					lastcycle = cycles.lastcycle == 5 and 1 or cycles.lastcycle + 1
				end
			end
			if not jump2 then
				lastcycle = nil
				if entry.harvestatpercentage then
					local done = nil
					for _, planter in ipairs(Objects.planters) do
						if planter.percent.Value * 100 < entry.harvestat then
							done = true
						else
							done = nil
							continue
						end
						break
					end
					lastcycle = nil
					if done then
						if not lastcycle then
							jump = true
						end
					else
						if cycles.lastcycle == 5 then
							lastcycle = 1
						else
							lastcycle = cycles.lastcycle + 1
						end
					end
				else
					if not lastcycle then
						jump = true
					end
				end
			end
		else
			lastcycle = 1
		end
		if not jump then
			local entry = cycles["cycle" .. lastcycle]
			local count = 0
			for i = 1, 3 do
				if entry["planter" .. i].planter == "None" then
					count += 1
				end
			end
			if count == 3 and lastcycle == 1 then
				Controls["Auto Planters"].Set(false)
				Gui.Notify("Auto Planters", "You must select at least one planter\nfor cycle 1")
				return
			end
			if count == 3 then
				cycles.lastcycle = lastcycle
				saveConfig()
				handlePlanters()
				return
			end
			if not entry.harvestatpercentage and not entry.harvestaftertime then
				Gui.Notify("Auto Planters", "You must select a harvest condition")
				Controls["Auto Planters"].Set(false)
				return
			end
		end
	end
	if Settings.planters.method == "Manual" then
		local i
		local done = false
		local done2 = false
		local jump = false
		for i2 = 1, 3 do
			local entry = Settings.planters.manual["planter" .. i2]
			if entry.plant then
				done = true
			end
			if entry.harvest then
				if entry.harvestatpercentage or entry.harvestaftertime then
					done2 = true
					continue
				end
				jump = true
			else
				continue
			end
			i = i2
			break
		end
		if jump then
			Controls["Auto Harvest" .. i].Set(false)
			Gui.Notify("Auto Planters", "You must select a harvest condition")
			return
		end
		if not done2 then
			Controls["Auto Planters"].Set(false)
			Gui.Notify("Auto Planters", "You must enable at least one planter to harvest")
			return
		end
		if not done then
			Controls["Auto Planters"].Set(false)
			Gui.Notify("Auto Planters", "You must enable at least one planter to plant")
			return
		end
	end
	if Settings.autoquest.enabled and Settings.autoquest.planters then
		local allowedplanters = Settings.autoquest.allowedplanters
		local count = 0
		if allowedplanters then
			for key in pairs(allowedplanters) do
				count += 1
			end
		end
		if count == 0 then
			Controls["Auto Quest Planters"].Set(false)
			Gui.Notify("Auto Quest Planters", "You must select at least one planter")
			return
		end
	end
	if Settings.planters.rewards.enabled then
		for i = #Objects.planters, 1, -1 do
			local planter = Objects.planters[i]
			local entry = PlanterData.swirled[planter.name]
			local entry2 = PlanterData.caustic[planter.name]
			if entry or entry2 then
				local entry3
				if entry and entry.field == planter.field then
					entry3 = "swirled"
				elseif entry2 then
					if entry2.field ~= planter.field then
						continue
					end
					entry3 = "caustic"
				else
					entry3 = entry2
					if not entry3 then
						continue
					end
				end
				if planter.percent.Value == 1 then
					local timer = PlanterData.timers[entry3]
					local entry = timer and timer[planter.name]
					local matches = not entry
					if entry then
						local cooldown = PlanterData[entry3][planter.name].cooldown
						matches = os.time() - entry > cooldown
					end
					if matches then
						if not PlanterData.timers[entry3] then
							PlanterData.timers[entry3] = {}
						end
						PlanterData.timers[entry3][planter.name] = os.time()
						writefile("prizmplanters-" .. LocalPlayer.Name .. ".json", HttpService:JSONEncode(PlanterData.timers))
						harvestPlanter(planter)
					end
				else
					list[planter.name] = true
				end
			end
		end
	end
	if Settings.autoquest.enabled and Settings.autoquest.planters then
		if not PlanterData.data or os.clock() - PlanterData.time > 5 then
			local stats = Game:Cache()
			local questTasks = {}
			for _, activeQuest in ipairs(stats.Quests.Active) do
				local quest = secureCall(Game.Quests.Get, nil, activeQuest.Name)
				local progress = quest and quest.NPC ~= "Sticker-Seeker" and isQuestEnabled(quest)
					and secureCall(Game.Quests.Progress, nil, quest.Name, stats)
				if type(progress) == "table" then
					for index, taskProgress in pairs(progress) do
						local questTask = quest.Tasks[index]
						local kind = nil
						if taskProgress[1] < 1 then
							if questTask.Type == "Collect Tokens" and string.find(questTask.Tag, "Planter") then
								kind = "Planter Tokens"
							elseif questTask.Type == "Collect Items" and questTask.Source == "Planter" then
								kind = "Planter Items"
							elseif questTask.Type == "Collect Nectar" then
								kind = "Planter Nectar"
							end
						end
						if kind then
							local description = questTask.Description
							if type(description) ~= "string" then
								description = secureCall(description, stats)
							end
							if type(description) == "string" then
								local entry = { Type = kind, Description = description, Title = quest.Name }
								if kind == "Planter Tokens" then
									entry.Field = findInText(unlockedFields, description, true) or nil
									entry.Planter = findInText(PlanterData.planters, description, true) or nil
								elseif kind == "Planter Items" then
									entry.Item = questTask.Item
								else
									entry.NectarType = questTask.NectarType
									entry.Progress = taskProgress
								end
								table.insert(questTasks, entry)
							end
						end
					end
				end
			end
			PlanterData.time = os.clock()
			PlanterData.data = questTasks
		end
		local data = PlanterData.data
		if data[1] then
			for _, entry in ipairs(data) do
				if entry.Type == "Planter Items" then
					for _, planter in ipairs(Objects.planters) do
						if canPlanterDrop(planter.name, planter.field, entry.Item) then
							if planter.percent.Value == 1 then
								harvestPlanter(planter)
							else
								list[planter.name] = true
							end
						end
					end
				elseif entry.Type == "Planter Tokens" then
					for _, planter in ipairs(Objects.planters) do
						if planter.percent.Value == 1 then
							harvestPlanter(planter)
						elseif not entry.Field or entry.Field == planter.field then
							list[planter.name] = true
						end
					end
				end
			end
		end
	end
	if Settings.planters.method == "Nectar" then
		local nectar = Settings.planters.nectar
		for i = #Objects.planters, 1, -1 do
			local planter = Objects.planters[i]
			local matches = not list[planter.name] and (not nectar.ignoresmoking or not planter.puffshrooms.Enabled)
			if matches then
				matches = if planter.name == "Ticket Planter" or planter.name == "Sticker Planter" then planter.percent.Value == 1 else planter.name ~= "Festive Planter" or planter.percent.Value == 1
			end
			if matches and (planter.percent.Value == 1 or nectar.harvestatpercentage and planter.percent.Value * 100 >= nectar.harvestat or nectar.harvestaftertime and PlanterData[planter.name]
				and planter.percent.Value * PlanterData[planter.name] >= nectar.timetoharvest) then
				local entryName = nil
				for _, entryName2 in ipairs({ "comforting", "motivating", "satisfying", "refreshing", "invigorating" }) do
					if table.find(PlanterData[entryName2], planter.field) then
						entryName = entryName2
					else
						entryName = nil
						continue
					end
					break
				end
				if entryName then
					nectar[entryName .. "lastfield"] = planter.field
					saveConfig()
				end
				harvestPlanter(planter)
			end
		end
	end
	if Settings.planters.method == "Cycles" and lastcycle then
		local cycles = Settings.planters.cycles
		local entry = cycles["cycle" .. lastcycle]
		for i = #Objects.planters, 1, -1 do
			local planter = Objects.planters[i]
			local matches = not list[planter.name] and (not entry.ignoresmoking or not planter.puffshrooms.Enabled)
			if matches then
				matches = if planter.name == "Ticket Planter" or planter.name == "Sticker Planter" then planter.percent.Value == 1 else planter.name ~= "Festive Planter" or planter.percent.Value == 1
			end
			if matches then
				matches = planter.percent.Value == 1 or entry.harvestatpercentage and planter.percent.Value * 100 >= entry.harvestat
				if not matches then
					matches = entry.harvestaftertime
					if matches then
						matches = cycles.started
						if matches then
							matches = PlanterData[planter.name]
							if matches then
								local started = cycles.started
								matches = os.time() - started > entry.timetoharvest * 3600
							end
						end
					end
				end
			end
			if matches then
				harvestPlanter(planter)
			end
		end
	end
	if Settings.planters.method == "Manual" then
		for i = 1, 3 do
			local entry = Settings.planters.manual["planter" .. i]
			if entry.harvest then
				local planter = findPlanter(entry.planter)
				local matches = planter and (not list[planter.name] and (not entry.ignoresmoking or not planter.puffshrooms.Enabled))
				if matches then
					matches = if entry.planter == "Ticket Planter" or entry.planter == "Sticker Planter" then planter.percent.Value == 1 else entry.planter ~= "Festive Planter" or planter.percent.Value == 1
				end
				local allowed = matches and (planter.percent.Value == 1 or entry.harvestatpercentage and planter.percent.Value * 100 >= entry.harvestat or entry.harvestaftertime and PlanterData[entry.planter]
					and planter.percent.Value * PlanterData[entry.planter] >= entry.timetoharvest)
				if allowed then
					Settings.planters.manual["planter" .. i].lastfield = planter.field
					saveConfig()
					harvestPlanter(planter)
				end
			end
		end
	end
	local nectar

	local function plantCycles()
		if Settings.planters.method == "Cycles" and (lastcycle or #Objects.planters < 3) then
			local cycles = Settings.planters.cycles
			local entry = lastcycle and cycles["cycle" .. lastcycle] or cycles["cycle" .. cycles.lastcycle]
			for i = 1, 3 do
				local entry2 = entry["planter" .. i]
				if entry2.planter ~= "None" and #Objects.planters < 3 and not findPlanter(entry2.planter)
					and Inventory.planters[entry2.planter] then
					local field = entry2.field
					local done = nil
					for _, planter in ipairs(Objects.planters) do
						if planter.field == field then
							done = true
						else
							done = nil
							continue
						end
						break
					end
					if not done and plantPlanter(entry2.planter, field) then
						if lastcycle then
							cycles.lastcycle = lastcycle
						end
						cycles.started = os.time()
						saveConfig()
					end
				end
			end
		end
		if Settings.planters.method == "Manual" then
			for i = 1, 3 do
				local entry = Settings.planters.manual["planter" .. i]
				if entry.plant and #Objects.planters < 3 and not findPlanter(entry.planter) and Inventory.planters[entry.planter] then
					local field4 = entry.field1
					if entry.lastfield == entry.field1 and entry.field2 ~= "None" then
						field4 = entry.field2
					elseif entry.lastfield == entry.field2 and entry.field3 ~= "None" then
						field4 = entry.field3
					elseif entry.lastfield == entry.field3 and entry.field4 ~= "None" then
						field4 = entry.field4
					end
					local done = nil
					for _, planter in ipairs(Objects.planters) do
						if planter.field == field4 then
							Controls["Auto Plant" .. i].Set(false)
							done = true
						else
							done = nil
							continue
						end
						break
					end
					if not done then
						plantPlanter(entry.planter, field4)
					end
				end
			end
		end
	end

	local function plantForQuests()
		local autoquest = Settings.autoquest
		local stats = Game:Cache()
		local data = {}
		for _, object in ipairs(stats.Quests.Active) do
			local result = secureCall(Game.Quests.Get, nil, object.Name)
			if result and (not result.Hidden and (autoquest.xmas and result.Theme == "Xmas" or result.Theme ~= "Xmas")) then
				local text = result.NPC
				if text then
					local blackbear = text == "Black Bear" and not result.Repeatable and autoquest.blackbear
						or text == "Mother Bear" and autoquest.motherbear
					local allowed = blackbear or text == "Panda Bear" and autoquest.pandabear
						or text == "Science Bear" and autoquest.sciencebear or text == "Dapper Bear" and autoquest.dapperbear or text == "Onett" and autoquest.onett or text == "Spirit Bear" and autoquest.spiritbear or text == "Black Bear" and result.Repeatable and autoquest.blackbear2 or text == "Brown Bear" and autoquest.brownbear or text == "Bucko Bee" and autoquest.buckobee or text == "Riley Bee" and autoquest.rileybee or text == "Honey Bee" and autoquest.honeybee or text == "Polar Bear" and autoquest.polarbear or text == "Stick Bug" and autoquest.stickbug or string.find(text, "Gummy Bear") and autoquest.gummybear
					if allowed or string.find(text, "Bee Bear") and autoquest.beebear then
						local progress = secureCall(Game.Quests.Progress, nil, result.Name, stats)
						if progress and type(progress) == "table" then
							for key, progress in pairs(progress) do
								if progress[1] < 1 then
									local taskValue = result.Tasks[key]
									local list = {}
									if taskValue.Type == "Collect Tokens" and string.find(taskValue.Tag, "Planter") then
										list.Type = "Planter Tokens"
									elseif taskValue.Type == "Collect Items" and taskValue.Source == "Planter" then
										list.Type = "Planter Items"
									elseif taskValue.Type == "Collect Nectar" then
										list.Type = "Planter Nectar"
									end
									if list.Type then
										local description = taskValue.Description
										local result2 = if type(description) == "string" then description else secureCall(description, stats)
										if type(result2) == "string" then
											list.Description = result2
											list.Title = result.Name
											if list.Type == "Planter Tokens" then
												local inText = findInText(unlockedFields, list.Description, true)
												local inText2 = findInText(PlanterData.planters, list.Description, true)
												if inText then
													list.Field = inText
												end
												if inText2 then
													list.Planter = inText2
												end
											elseif list.Type == "Planter Items" then
												list.Item = taskValue.Item
											else
												if list.Type ~= "Planter Nectar" then
													continue
												end
												list.NectarType = taskValue.NectarType
												list.Progress = progress
											end
											table.insert(data, list)
										end
									end
								end
							end
						end
					end
				end
			end
		end
		PlanterData.time = os.clock()
		PlanterData.data = data
	end

	local function plantForNectar()
		if Settings.planters.method == "Nectar" then
			local jump
			local list
			nectar = Settings.planters.nectar
			local allowedplanters = nectar.allowedplanters
			local count = 0
			while true do
				if #Objects.planters < 3 then
					list = {}
					count += 1
					for _, nectar2 in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
						local lowerText = string.lower(nectar2)
						if nectar[lowerText] then
							local count = 0
							for _, planter in ipairs(Objects.planters) do
								if table.find(PlanterData[lowerText], planter.field) then
									count += 1
								end
							end
							local entry = Buffs.Nectar[nectar2]
							local allowed = entry and entry.Size.Y.Scale * 24 or 0
							if count == 0 or count == 1 and allowed < nectar[lowerText .. "min2"] then
								table.insert(list, { name = lowerText, nectar = allowed, p = nectar[lowerText .. "p"] })
								if allowed < nectar[lowerText .. "min2"] then
									table.insert(list, { name = lowerText, nectar = allowed, p = nectar[lowerText .. "p"] })
								end
							end
						end
					end
					table.sort(list, function(left, right)
						local count, count2
						if left.nectar < right.nectar then
							count = 1
							count2 = 0
						else
							count = 0
							count2 = 1
						end
						if left.nectar < nectar[left.name .. "min2"] then
							if left.p < right.p then
								count += 1
							else
								count2 += 1
							end
							count += 2
						end
						if right.nectar < nectar[right.name .. "min2"] then
							if left.p < right.p then
								count += 1
							else
								count2 += 1
							end
							count2 += 2
						end
						return count > count2
					end)
					jump = false
					for _, entry in ipairs(list) do
						if #Objects.planters > 2 then
							jump = true
						else
							local name = entry.name
							local nectarType = 0
							local key = nil
							local field = nil
							for _, field2 in ipairs(PlanterData[name]) do
								local done = nil
								for _, planter in ipairs(Objects.planters) do
									if planter.field == field2 then
										done = true
									else
										done = nil
										continue
									end
									break
								end
								if not done and unlockedFields[field2]
									and (nectar.ignorefielddeg or nectar[name .. "lastfield"] ~= field2) and (not nectar.blacklistedfields or not nectar.blacklistedfields[field2]) then
									for key2, planter in pairs(PlanterData.planters) do
										if allowedplanters[key2] and not findPlanter(key2) and Inventory.planters[key2] then
											local nectarType2 = planter.NectarTypes[name] or 0
											local growthField = planter.GrowthFields[field2] or 0
											if nectarType < nectarType2 + growthField then
												nectarType = nectarType2 + growthField
												key = key2
												field = field2
											end
										end
									end
								end
							end
							if not key or not plantPlanter(key, field, name) then
								continue
							end
						end
						break
					end
					if jump then
						break
					end
					if count < 4 then
						continue
					end
				end
				plantCycles()
				break
			end
		else
			plantCycles()
		end
	end

	local function plantForRewards()
		if #Objects.planters < 3 then
			if Settings.planters.rewards.enabled then
				local rewards = Settings.planters.rewards
				if rewards.swirledwax and rewards.swirledwaxp then
					for key in pairs(rewards.swirledwaxp) do
						if #Objects.planters > 2 then
							break
						end
						if not findPlanter(key) and rewards.swirledwaxp[key] and Inventory.planters[key] then
							local swirled = PlanterData.timers.swirled
							local entry = swirled and swirled[key]
							local matches = not entry
							if entry then
								local cooldown = PlanterData.swirled[key].cooldown
								matches = os.time() - entry > cooldown
							end
							if matches then
								plantPlanter(key, PlanterData.swirled[key].field, "swirled monthly")
							end
						end
					end
				end
				if rewards.causticwax and rewards.causticwaxp then
					for key in pairs(rewards.causticwaxp) do
						if #Objects.planters > 2 then
							break
						end
						if not findPlanter(key) and rewards.causticwaxp[key] and Inventory.planters[key] then
							local caustic = PlanterData.timers.caustic
							local entry = caustic and caustic[key]
							local matches = not entry
							if entry then
								local cooldown = PlanterData.caustic[key].cooldown
								matches = os.time() - entry > cooldown
							end
							if matches then
								plantPlanter(key, PlanterData.caustic[key].field, "caustic monthly")
							end
						end
					end
				end
				if rewards.smoothie and #Objects.planters < 3
					and (not findPlanter("The Planter Of Plenty") and Inventory.planters["The Planter Of Plenty"]) then
					plantPlanter("The Planter Of Plenty", "Bamboo Field", "super smoothie monthly")
				end
			end
			if Settings.autoquest.enabled and Settings.autoquest.planters then
				if PlanterData.data then
					local time = PlanterData.time
					if os.clock() - time > 5 then
						plantForQuests()
					end
				else
					plantForQuests()
				end
				local jump = false
				for _, entry in ipairs(PlanterData.data) do
					if #Objects.planters > 2 then
						jump = true
					else
						if entry.Type == "Planter Items" then
							local done = nil
							for _, planter in ipairs(Objects.planters) do
								if canPlanterDrop(planter.name, planter.field, entry.Item) then
									done = true
								else
									done = nil
									continue
								end
								break
							end
							if not done then
								local allowedplanters = Settings.autoquest.allowedplanters
								local planterField, fieldName
								if entry.Item == "Gumdrops" then
									local allowed = allowedplanters["Candy Planter"] and not findPlanter("Candy Planter")
									planterField = nil
									fieldName = nil
									if allowed then
										planterField = nil
										fieldName = nil
										if Inventory.planters["Candy Planter"] then
											planterField, fieldName = pickPlanterField({ "Blue Flower Field", "Strawberry Field", "Pineapple Patch" }, "Candy Planter")
										end
									end
									if not planterField and allowedplanters["The Planter Of Plenty"]
										and not findPlanter("The Planter Of Plenty") and Inventory.planters["The Planter Of Plenty"] then
										planterField, fieldName = pickPlanterField(nil, "The Planter Of Plenty")
									end
									if not planterField then
										local planterField2, pickedField = pickPlanterField({ [1] = "Stump Field" })
										planterField = planterField2
										fieldName = pickedField
									end
								elseif entry.Item == "Blueberry" then
									local planterField2, pickedField = pickPlanterField({ "Blue Flower Field", "Bamboo Field", "Stump Field", "Pine Tree Forest" })
									planterField = planterField2
									fieldName = pickedField
								elseif entry.Item == "Strawberry" then
									local planterField2, pickedField = pickPlanterField({ "Mushroom Field", "Strawberry Field", "Rose Field", "Pepper Patch" })
									planterField = planterField2
									fieldName = pickedField
								elseif entry.Item == "Pineapple" then
									local planterField2, pickedField = pickPlanterField({ [1] = "Pineapple Patch" })
									planterField = planterField2
									fieldName = pickedField
								elseif entry.Item == "SunflowerSeed" then
									local tackyPlanter = allowedplanters["Tacky Planter"] and not findPlanter("Tacky Planter")
										and Inventory.planters["Tacky Planter"]
									planterField = nil
									fieldName = nil
									if tackyPlanter then
										planterField, fieldName = pickPlanterField(nil, "Tacky Planter")
									end
									if not planterField then
										local planterField2, pickedField = pickPlanterField({ [1] = "Sunflower Field" })
										planterField = planterField2
										fieldName = pickedField
									end
								elseif entry.Item == "Honeysuckle" then
									local blueClayPlanter = allowedplanters["Blue Clay Planter"] and not findPlanter("Blue Clay Planter")
										and Inventory.planters["Blue Clay Planter"]
									planterField = nil
									fieldName = nil
									if blueClayPlanter then
										planterField, fieldName = pickPlanterField(nil, "Blue Clay Planter")
									end
									if not planterField then
										local planterField2, pickedField = pickPlanterField({ "Sunflower Field", "Blue Flower Field", "Rose Field" })
										planterField = planterField2
										fieldName = pickedField
									end
								elseif entry.Item == "Stinger" then
									local heatTreatedPlanter = allowedplanters["Heat-Treated Planter"] and not findPlanter("Heat-Treated Planter")
										and Inventory.planters["Heat-Treated Planter"]
									planterField = nil
									fieldName = nil
									if heatTreatedPlanter then
										planterField, fieldName = pickPlanterField({ "Cactus Field" }, "Heat-Treated Planter")
									end
									if not planterField then
										local planterField2, pickedField = pickPlanterField({ "Cactus Field", "Rose Field" })
										planterField = planterField2
										fieldName = pickedField
									end
								elseif entry.Item == "Whirligig" then
									local planterField2, pickedField = pickPlanterField({ [1] = "Pine Tree Forest" })
									planterField = planterField2
									fieldName = pickedField
								elseif entry.Item == "Micro-Converter" then
									local thePlanterOfPlenty = allowedplanters["The Planter Of Plenty"] and not findPlanter("The Planter Of Plenty")
										and Inventory.planters["The Planter Of Plenty"]
									planterField = nil
									fieldName = nil
									if thePlanterOfPlenty then
										planterField, fieldName = pickPlanterField(nil, "The Planter Of Plenty")
									end
									if not planterField and allowedplanters["Blue Clay Planter"]
										and not findPlanter("Blue Clay Planter") and Inventory.planters["Blue Clay Planter"] then
										local planterField2, pickedField = pickPlanterField({ "Spider Field" }, "Blue Clay Planter")
										planterField = planterField2
										fieldName = pickedField
									end
								elseif entry.Item == "JellyBeans" then
									local thePlanterOfPlenty = allowedplanters["The Planter Of Plenty"] and not findPlanter("The Planter Of Plenty")
										and Inventory.planters["The Planter Of Plenty"]
									planterField = nil
									fieldName = nil
									if thePlanterOfPlenty then
										planterField, fieldName = pickPlanterField(nil, "The Planter Of Plenty")
									end
									if not planterField and allowedplanters["Petal Planter"] and not findPlanter("Petal Planter")
										and Inventory.planters["Petal Planter"] then
										planterField, fieldName = pickPlanterField(nil, "Petal Planter")
									end
									if not planterField and allowedplanters["Candy Planter"] and not findPlanter("Candy Planter")
										and Inventory.planters["Candy Planter"] then
										local planterField2, pickedField = pickPlanterField(nil, "Candy Planter")
										planterField = planterField2
										fieldName = pickedField
									end
								elseif entry.Item == "BlueExtract" then
									local hydroponicPlanter = allowedplanters["Hydroponic Planter"] and not findPlanter("Hydroponic Planter")
										and Inventory.planters["Hydroponic Planter"]
									planterField = nil
									fieldName = nil
									if hydroponicPlanter then
										local planterField2, pickedField = pickPlanterField(nil, "Hydroponic Planter")
										planterField = planterField2
										fieldName = pickedField
									end
								elseif entry.Item == "RedExtract" then
									local heatTreatedPlanter = allowedplanters["Heat-Treated Planter"] and not findPlanter("Heat-Treated Planter")
										and Inventory.planters["Heat-Treated Planter"]
									planterField = nil
									fieldName = nil
									if heatTreatedPlanter then
										planterField, fieldName = pickPlanterField(nil, "Heat-Treated Planter")
									end
									if not planterField and allowedplanters["Red Clay Planter"]
										and not findPlanter("Red Clay Planter") and Inventory.planters["Red Clay Planter"] then
										local planterField2, pickedField = pickPlanterField(nil, "Red Clay Planter")
										planterField = planterField2
										fieldName = pickedField
									end
								elseif entry.Item == "Glue" then
									local candyPlanter = allowedplanters["Candy Planter"] and not findPlanter("Candy Planter")
										and Inventory.planters["Candy Planter"]
									planterField = nil
									fieldName = nil
									if candyPlanter then
										local planterField2, pickedField = pickPlanterField({ "Stump Field" }, "Candy Planter")
										planterField = planterField2
										fieldName = pickedField
									end
								elseif entry.Item == "Oil" then
									local hydroponicPlanter = allowedplanters["Hydroponic Planter"] and not findPlanter("Hydroponic Planter")
										and Inventory.planters["Hydroponic Planter"]
									planterField = nil
									fieldName = nil
									if hydroponicPlanter then
										planterField, fieldName = pickPlanterField({ "Sunflower Field" }, "Hydroponic Planter")
										if not planterField then
											planterField, fieldName = pickPlanterField(nil, "Hydroponic Planter")
										end
									end
									if not fieldName then
										local planterField2, pickedField = pickPlanterField({ [1] = "Sunflower Field" })
										planterField = planterField2
										fieldName = pickedField
									end
								elseif entry.Item == "Enzymes" then
									local heatTreatedPlanter = allowedplanters["Heat-Treated Planter"] and not findPlanter("Heat-Treated Planter")
										and Inventory.planters["Heat-Treated Planter"]
									planterField = nil
									fieldName = nil
									if heatTreatedPlanter then
										planterField, fieldName = pickPlanterField({ "Pineapple Patch" }, "Heat-Treated Planter")
										if not planterField then
											planterField, fieldName = pickPlanterField(nil, "Heat-Treated Planter")
										end
									end
									if not fieldName then
										local planterField2, pickedField = pickPlanterField({ [1] = "Pineapple Patch" })
										planterField = planterField2
										fieldName = pickedField
									end
								else
									planterField = nil
									fieldName = nil
									if entry.Item == "Neonberry" then
										local thePlanterOfPlenty = allowedplanters["The Planter Of Plenty"] and not findPlanter("The Planter Of Plenty")
											and Inventory.planters["The Planter Of Plenty"]
										planterField = nil
										fieldName = nil
										if thePlanterOfPlenty then
											planterField, fieldName = pickPlanterField(nil, "The Planter Of Plenty")
										end
										if not planterField and allowedplanters["Pesticide Planter"]
											and not findPlanter("Pesticide Planter") and Inventory.planters["Pesticide Planter"] then
											local planterField2, pickedField = pickPlanterField(nil, "Pesticide Planter")
											planterField = planterField2
											fieldName = pickedField
										end
									end
								end
								if planterField then
									plantPlanter(planterField, fieldName, entry.Title .. ": " .. entry.Item)
								end
							end
						end
						continue
					end
					break
				end
				if not jump then
					local jump = false
					for _, entry in ipairs(PlanterData.data) do
						if #Objects.planters > 2 then
							jump = true
						else
							if entry.Type == "Planter Tokens" then
								local done = nil
								for _, planter in ipairs(Objects.planters) do
									if not entry.Field or entry.Field == planter.field then
										done = true
									else
										done = nil
										continue
									end
									break
								end
								if not done then
									local planterField, fieldName = pickPlanterField(entry.Field and { entry.Field }, entry.Planter)
									if planterField then
										plantPlanter(planterField, fieldName, entry.Title .. ": Tokens")
									end
								end
							elseif entry.Type == "Planter Nectar" and entry.NectarType then
								local item = entry.Progress[3] - entry.Progress[2]
								local count = 0
								for _, planter in ipairs(Objects.planters) do
									local field = planter.field
									if table.find(PlanterData[string.lower(entry.NectarType)], field) then
										count += PlanterData[planter.name] or 0
									end
								end
								local count2 = 0
								while count2 <= 3 and count * 3600 < item do
									count2 += 1
									local allowedplanters = Settings.autoquest.allowedplanters
									local lowerText = string.lower(entry.NectarType)
									local nectarType = 0
									local key = nil
									local field = nil
									for _, field2 in ipairs(PlanterData[lowerText]) do
										local done = nil
										for _, planter in ipairs(Objects.planters) do
											if planter.field == field2 then
												done = true
											else
												done = nil
												continue
											end
											break
										end
										if not done and unlockedFields[field2] then
											for key2, planter in pairs(PlanterData.planters) do
												if allowedplanters[key2] and not findPlanter(key2) and Inventory.planters[key2] then
													local nectarType2 = planter.NectarTypes[lowerText] or 0
													local growthField = planter.GrowthFields[field2] or 0
													if nectarType < nectarType2 + growthField then
														nectarType = nectarType2 + growthField
														key = key2
														field = field2
													end
												end
											end
										end
									end
									if key then
										plantPlanter(key, field, entry.Title .. ": " .. entry.NectarType)
									end
								end
							end
							continue
						end
						break
					end
					if not jump then
						plantForNectar()
					end
				end
			else
				plantForNectar()
			end
		end
	end

	if #Objects.planters < 3 and not Inventory.planters then
		local fetch = Inventory:Fetch()
		if fetch then
			local planters = {}
			for key in pairs(fetch) do
				if string.find(key, "Planter") then
					planters[key] = true
				end
			end
			for _, planter in ipairs(Objects.planters) do
				planters[planter.name] = true
			end
			Inventory.planters = planters
			plantForRewards()
		end
	else
		plantForRewards()
	end
end
