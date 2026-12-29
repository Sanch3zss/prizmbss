function Quests.GetTaskKind(questTask)
	local autoquest = Settings.autoquest
	local kind = questTask.Type
	local tag = questTask.Tag
	local antsAllowed = autoquest.ants and State.bees >= 15
	if kind == "Collect Pollen" then
		return autoquest.pollen and "Farm"
	elseif kind == "Collect Goo" then
		return autoquest.goo and "Goo"
	elseif kind == "Defeat Monsters" then
		if antsAllowed and string.find(questTask.MonsterType, "Ant") then
			return "Ant"
		end
		return autoquest.mobs and "Mob"
	elseif kind == "Collect Tokens" then
		return autoquest.dupedtokens and tag == "Duped Ability" and "Duped" or autoquest.ragetokens and tag == "Rage" and "Rage"
	elseif kind == "Match Pairs" then
		return autoquest.memorymatch and "Match"
	elseif string.find(kind, "Puffshroom") then
		return autoquest.puffshrooms and "Puffshrooms"
	elseif kind == "Donate To Wind Shrine" then
		return autoquest.windshrine and State.bees == 35 and "Donate"
	elseif kind == "Use Toy" then
		return autoquest.toys and (string.find(questTask.Toy, "Field Booster") or string.find(questTask.Toy, "Portal")) and "Toy"
	elseif kind == "Share Jelly Beans" then
		return autoquest.sharebeans and "Share"
	elseif kind == "Craft Ingredients" then
		return autoquest.craft and "Craft"
	elseif kind == "Have Total" and type(tag) == "table" then
		if autoquest.blooms and tag[1] == "Petals" and (not tag[4] or unlockedFields[tag[4]]) then
			return "Blooms"
		end
		return autoquest.stickerseeker and tag[2] == "HiddenFound" and "Stickers"
	elseif kind == "Use Items" then
		if questTask.Item == "RoyalJelly" then
			return autoquest.rj and "RJ"
		end
		return autoquest.feedbees and "Items"
	elseif kind == "Have Bees" then
		return autoquest.levelbees and questTask.Level and "Level"
	elseif kind == "Catch Falling Coconuts" then
		return autoquest.coconuts and "Coconuts"
	elseif kind == "Catch Mythic Meteors" then
		return autoquest.meteors and "Meteors"
	elseif kind == "Pop Bubbles" then
		return autoquest.bubbles and "Bubbles"
	elseif kind == "Convert Pollen" then
		return autoquest.hiveconvert and questTask.AtHive and "Hive"
	elseif kind == "Get Score" then
		return antsAllowed and questTask.Challenge == "AntChallenge" and "Ant"
	end
end

function Quests.ReadActive()
	local autoquest = Settings.autoquest
	local stats = Game:Cache()
	local farmTasks = {}
	local actionTasks = {}

	local function addTask(quest, questTask, progress)
		local kind = Quests.GetTaskKind(questTask)
		if not kind then
			return
		end
		local description = questTask.Description
		if type(description) ~= "string" then
			description = secureCall(description, stats)
		end
		if type(description) ~= "string" then
			return
		end
		local entry = { Type = kind, Theme = quest.Theme, Description = description, Title = quest.Name }
		if kind == "Farm" or kind == "Goo" then
			if kind == "Farm" and autoquest.ants and State.bees >= 15 and questTask.Zone == "Ant Field" then
				entry.Type = "Ant"
				table.insert(actionTasks, entry)
			elseif questTask.Zone and unlockedFields[questTask.Zone] then
				entry.Type2 = "Field"
				entry.Field = questTask.Zone
				table.insert(farmTasks, entry)
			elseif questTask.Color then
				entry.Type2 = "Color"
				entry.Color = questTask.Color
				table.insert(farmTasks, entry)
			elseif autoquest.tools and questTask.Tag and table.find(Quests.tools, questTask.Tag) then
				entry.Type = "Tool"
				entry.Tool = questTask.Tag
				table.insert(actionTasks, entry)
			end
		elseif kind == "Duped" then
			if Objects.corruptedfield then
				entry.Field = Objects.corruptedfield
				table.insert(farmTasks, entry)
			end
		elseif kind == "Blooms" then
			entry.Field = questTask.Tag[4]
			if not entry.Field then
				entry.Color = findInText(Quests.petaltypes, description)
			end
			if entry.Field or entry.Color then
				table.insert(farmTasks, entry)
			end
		elseif kind == "Bubbles" then
			entry.Color = "Blue"
			table.insert(farmTasks, entry)
		elseif kind == "Items" then
			if string.find(description, "Feed") then
				entry.Type = "Feed"
				entry.Progress = progress
				table.insert(actionTasks, entry)
			end
		elseif kind ~= "Level" then
			if kind == "Craft" or kind == "Share" or kind == "RJ" or kind == "Donate" then
				entry.Progress = progress
			end
			table.insert(actionTasks, entry)
		end
	end

	for _, activeQuest in ipairs(stats.Quests.Active) do
		local quest = secureCall(Game.Quests.Get, nil, activeQuest.Name)
		local progress = quest and isQuestEnabled(quest) and secureCall(Game.Quests.Progress, nil, quest.Name, stats)
		if type(progress) == "table" then
			local tasks = quest.Tasks
			if type(tasks) == "function" then
				tasks = secureCall(tasks, stats)
			end
			for index, taskProgress in pairs(progress) do
				if taskProgress[1] < 1 then
					addTask(quest, tasks[index], taskProgress)
				end
			end
		end
	end
	return farmTasks, actionTasks
end

function Quests.GetTaskNumbers(entry)
	if entry.Progress then
		return entry.Progress[2], entry.Progress[3]
	end
	local current, needed = string.match(string.gsub(entry.Description, ",", ""), "(%d+%a?)/(%d+%a?)")
	return tonumber(current), tonumber(needed)
end
