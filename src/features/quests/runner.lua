function doQuests(fromStart)
	local current2
	local fieldName, field
	local autoquest = Settings.autoquest
	local autofarm = Settings.autofarm
	local starAura = autofarm.autopopstar and (Buffs["Pop Star Aura"] or Buffs["Tidal Surge"])
		or autofarm.autoscorchingstar and Buffs["Scorching Star Aura"] or autofarm.autogummystar and Buffs["Gummy Star Aura"] or isStarNear()
	if not starAura then
		if autoquest.enabled and autoquest.stickerseeker then
			Quests.UseSeekerMachine()
		end
		if autoquest.claim2 then
			Quests.ClaimAll()
		end
	end
	if not autoquest.enabled then
		return
	end
	if not Quests.data or os.clock() - Quests.time > 3 then
		local farmTasks, actionTasks = Quests.ReadActive()
		Quests.time = os.clock()
		Quests.data = farmTasks
		Quests.data2 = actionTasks
		local needs = {}
		for _, tasks in ipairs({ farmTasks, actionTasks }) do
			for _, entry in ipairs(tasks) do
				needs[entry.Type] = true
			end
		end
		State.questneeds = needs
	end
	local data = Quests.data
	if not starAura then
		Quests.DoActions(Quests.data2, fromStart)
	end

	local function collectIn(fieldName)
		local what = current2.Type == "Goo" and "goo" or current2.Type == "Bubbles" and "bubbles" or string.lower(current2.Color) .. " pollen"
		Quests:Status("Auto Quest: Collecting", what, "in", fieldName, "(" .. current2.Title .. ")")
		if current2.Type == "Goo" and autoquest.goomethod == "Gumdrops" then
			fromStart.gooquest = true
		end
		Quests.Current = current2
		field = fieldName
	end

	local function taskPoints(questTask)
		local points = 0
		if questTask.Type == "Duped" then
			points = 10
		elseif questTask.Type2 == "Field" then
			points = 2
		elseif questTask.Type2 == "Color" then
			points = 1
		end
		if questTask.Type == "Goo" then
			points += 5
		end
		if questTask.Theme == "Xmas" then
			points += 3
		end
		return points
	end

	local function taskAmount(questTask)
		local text = string.gsub(questTask.Description, ",", "")
		return tonumber(string.match(text, "%d+")) or string.len(text)
	end

	local function isCurrentTask(questTask)
		local current = Quests.Current
		return current and questTask.Title == current.Title and questTask.Description == current.Description
	end

	table.sort(data, function(left, right)
		if isCurrentTask(left) then
			return true
		end
		if isCurrentTask(right) then
			return false
		end
		local leftPoints = taskPoints(left)
		local rightPoints = taskPoints(right)
		if leftPoints ~= rightPoints then
			return leftPoints > rightPoints
		end
		return taskAmount(left) < taskAmount(right)
	end)
	local action
	for _, current3 in ipairs(data) do
		if current3.Type == "Farm" or current3.Type == "Goo" or current3.Type == "Bubbles" then
			if current3.Field and (current3.Field ~= "Mountain Top Field" or not Objects.mondo)
				and (current3.Field ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab)) then
				action = "field"
				current2 = current3
				break
			end
			if current3.Color == "Blue" then
				action = "blue"
				current2 = current3
				break
			end
			if current3.Color == "Red" then
				action = "red"
				current2 = current3
				break
			end
			if current3.Color ~= "White" then
				if not current3.Field and current3.Type == "Goo" and autoquest.goomethod == "Gumdrops" then
					fromStart.gooquest = true
				end
				continue
			end
			action = "white"
			current2 = current3
			break
		end
		if current3.Type == "Duped" and (current3.Field ~= "Mountain Top Field" or not Objects.mondo)
			and (current3.Field ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab)) then
			action = "duped"
			current2 = current3
			break
		end
		if current3.Type ~= "Blooms" then
			continue
		end
		if current3.Field then
			action = "petals"
			current2 = current3
			break
		end
		if current3.Color then
			for _, fieldName2 in ipairs(Quests.petalfields[string.gsub(current3.Color, " Bloom", "")] or {}) do
				if unlockedFields[fieldName2] and (fieldName2 ~= "Stump Field" or isMobReady(Spawners.StumpSnail))
					and (fieldName2 ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab)) and (fieldName2 ~= "Mountain Top Field" or not Objects.mondo) then
					fieldName = fieldName2
				else
					continue
				end
				break
			end
			if fieldName then
				local text = "(" .. current3.Title .. ")"
				Quests:Status("Auto Quest: Collecting", string.lower(current3.Color) .. " petals in", fieldName, text)
				fromStart.petals = true
				Quests.Current = current3
				setField(fieldName)
				return
			end
		end
	end
	if action == "duped" then
		Quests:Status("Auto Quest: Collecting duped tokens in " .. current2.Field .. " (" .. current2.Title .. ")")
		fromStart.dupedtokensquest = true
		field = current2.Field
	elseif action == "blue" then
		if autoquest.bestbluefield == "Stump Field" and not isMobReady(Spawners.StumpSnail) then
			Controls.bestbluefield.Set(unlockedFields["Pine Tree Forest"] and "Pine Tree Forest" or "Bamboo Field")
		end
		collectIn(autoquest.bestbluefield)
	elseif action == "red" then
		collectIn(autoquest.bestredfield)
	elseif action == "white" then
		if autoquest.bestwhitefield == "Coconut Field" and not isMobReady(Spawners.CoconutCrab) then
			autoquest.bestwhitefield = "Spider Field"
		end
		collectIn(autoquest.bestwhitefield)
	elseif action == "field" then
		Quests:Status("Auto Quest: Collecting", current2.Type == "Goo" and "goo" or "pollen", "in", current2.Field, "(" .. current2.Title .. ")")
		if current2.Type == "Goo" and autoquest.goomethod == "Gumdrops" then
			fromStart.gooquest = true
		end
		Quests.Current = current2
		field = current2.Field
	elseif action == "petals" then
		Quests:Status("Auto Quest: Collecting petals in", current2.Field, "(" .. current2.Title .. ")")
		fromStart.petals = true
		Quests.Current = current2
		field = current2.Field
	else
		return
	end
	setField(field)
end
