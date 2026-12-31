do
	local farming = Controls.farming
	local farmingFolder = farming.AddFolder("Farming")
	farming.AddPriorityTree("Priority Tree")
	local farmSettingsFolder = farming.AddFolder("Farm Settings")
	local convertSettingsFolder = farming.AddFolder("Convert Settings")
	local guidingStarSettingsFolder = farming.AddFolder("Guiding Star Settings")
	local sproutSettingsFolder = farming.AddFolder("Sprout Settings", true)
	local anomaliesFolder = farming.AddFolder("Anomalies")
	local natroPatternsFolder = farming.AddFolder("Natro Patterns")
	local faceSettingsFolder = farming.AddFolder("Face Settings")
	local puffshroomsFolder = farming.AddFolder("Puffshrooms", true)
	local followPlayerFolder = farming.AddFolder("Follow Player", true)
	local badgesFolder = farming.AddFolder("Badges", true)
	Controls.Field = farmingFolder.AddDropdown("Field", unlockedFields, true, function(choice, previous)
		if previous ~= choice and Threads:Get("Autofarm") then
			Threads:Cancel("Autofarm")
			stopMovement()
			Threads:Add("Autofarm", startMainLoop)
		end
	end, "autofarm", "field1", { Field = true })
	local field2Dropdown = farmingFolder.AddDropdown("Field 2", unlockedFields, true, function(choice, previous)
		if previous ~= choice and Threads:Get("Autofarm") then
			Threads:Cancel("Autofarm")
			stopMovement()
			Threads:Add("Autofarm", startMainLoop)
		end
	end, "autofarm", "field2", { Field = true, Start = "None" })
	field2Dropdown.SetVisible(false)
	Controls["Field 2"] = field2Dropdown
	local field3Dropdown = farmingFolder.AddDropdown("Field 3", unlockedFields, true, function(choice, previous)
		if previous ~= choice and Threads:Get("Autofarm") then
			Threads:Cancel("Autofarm")
			stopMovement()
			Threads:Add("Autofarm", startMainLoop)
		end
	end, "autofarm", "field3", { Field = true, Start = "None" })
	field3Dropdown.SetVisible(false)
	Controls["Field 3"] = field3Dropdown
	local fieldIntervalMinutesSlider = farmingFolder.AddSlider("Field Interval (minutes)", nil, 1, 60, "autofarm", "fieldinterval", { Left = true })
	Controls["Field Interval"] = fieldIntervalMinutesSlider
	fieldIntervalMinutesSlider.SetVisible(false)
	farmingFolder.AddSwitch("Autofarm", function(enabled)
		if enabled and not State.stop and not Threads:Get("Autofarm") then
			Threads:Add("Autofarm", startMainLoop)
		elseif not enabled and Threads:Get("Autofarm") then
			Threads:Cancel("Autofarm")
			stopMovement()
		end
	end, "autofarm", "enabled")
	Controls["Auto Sprinkler"] = farmingFolder.AddSwitch("Auto Sprinkler", function(enabled)
		if enabled and not Connections:Get("sprinklers") then
			Connections:Add("sprinklers", workspace.Gadgets.ChildAdded:Connect(function(child)
				Objects.sprinklers[child] = true
			end))
			Connections:Add("sprinklers2", workspace.Gadgets.ChildRemoved:Connect(function(child)
				Objects.sprinklers[child] = nil
			end))
			local packed = table.pack(workspace.Gadgets:GetChildren())
			for _, sprinklerName in ipairs(table.unpack(packed, 1, packed.n)) do
				Objects.sprinklers[sprinklerName] = true
			end
		elseif not enabled then
			Connections:Cancel("sprinklers")
			Connections:Cancel("sprinklers2")
		end
	end, "autofarm", "autosprinkler")
	farmingFolder.AddSwitch("Auto Dig", function(enabled)
		if enabled and not Threads:Get("autodig") then
			Threads:Add("autodig", function()
				while RunService.Heartbeat:Wait() do
					if not State.stop and not State.stopdig then
						secureCall(Game.LocalCollect)
						task.wait(0.1)
					end
				end
			end)
		elseif not enabled then
			Threads:Cancel("autodig")
		end
	end, "autofarm", "autodig")
	farmingFolder.Toggle(true)
	Controls.Farming = farmingFolder
	Prizm.EnsurePriorityTree()
	farmSettingsFolder.AddSwitch("Auto Pop Star", nil, "autofarm", "autopopstar")
	farmSettingsFolder.AddSwitch("Auto Scorching Star", function(enabled)
		trackFlames(enabled)
	end, "autofarm", "autoscorchingstar")
	farmSettingsFolder.AddSlider("Maximum Scorching Score", nil, 0, 250, "autofarm", "scorchingscore", { Left = true })
	farmSettingsFolder.AddSwitch("Auto Line Up X-Flame", nil, "autofarm", "autoxflame")
	farmSettingsFolder.AddSwitch("Auto Gummy Star", nil, "autofarm", "autogummystar")
	farmSettingsFolder.AddSwitch("Farm Blooms", function(enabled)
		trackBlooms(enabled)
	end, "autofarm", "farmblooms")
	farmSettingsFolder.AddSwitch("Farm Petals", nil, "autofarm", "farmpetals")
	farmSettingsFolder.AddSwitch("Farm Bubbles", nil, "autofarm", "farmbubbles")
	farmSettingsFolder.AddSwitch("Farm Coconuts", nil, "autofarm", "farmcoconuts")
	farmSettingsFolder.AddSwitch("Farm Combo Coconuts", nil, "autofarm", "farmcombococonuts", { Tooltip = "Maximum Combo 0 = No Limit" })
	farmSettingsFolder.AddSlider("Maximum Combo Amount", nil, 0, 20, "autofarm", "comboamount", { Left = true })
	farmSettingsFolder.AddSwitch("Change Field During Combo (Alt)", nil, "autofarm", "combofield")
	farmSettingsFolder.AddSwitch("Farm Duped Tokens", function(enabled)
		trackDupedTokens(enabled)
	end, "autofarm", "farmdupedtokens")
	farmSettingsFolder.AddSlider("Smiley Token Wait Duration (secs)", nil, 0, 8, "autofarm", "smileytime", { Left = true })
	farmSettingsFolder.AddSwitch("Farm Fires", function(enabled)
		trackFlames(enabled)
	end, "autofarm", "farmfires")
	farmSettingsFolder.AddSwitch("Farm Fireflies", function(enabled)
		trackNpcBees(enabled)
	end, "autofarm", "farmfireflies")
	farmSettingsFolder.AddSwitch("Farm Fuzz Bombs", nil, "autofarm", "farmfuzzbombs")
	farmSettingsFolder.AddSwitch("Farm Leaves", function(enabled)
		trackFlowers(enabled)
	end, "autofarm", "farmleaves")
	farmSettingsFolder.AddSwitch("Farm Lobs", nil, "autofarm", "farmlobs")
	farmSettingsFolder.AddSwitch("Farm Marks", function(enabled)
		Overlap:task(enabled)
	end, "autofarm", "farmmarks")
	farmSettingsFolder.AddSwitch("Farm Meteor Showers", nil, "autofarm", "farmmeteorshowers")
	farmSettingsFolder.AddSwitch("Farm Precise", function(enabled)
		trackCrosshairs(enabled)
	end, "autofarm", "farmprecise")
	farmSettingsFolder.AddSwitch("Farm Precise Mark", function(enabled)
		trackCrosshairs(enabled)
	end, "autofarm", "farmprecisemark")
	farmSettingsFolder.AddSwitch("Track Precise", function(enabled)
		if enabled then
			local packed = table.pack(pcall(function()
				local localFX = require(ReplicatedStorage.LocalFX)
				if not isfunctionhooked(localFX.ClientRun) then
					local clientRun = localFX.ClientRun
					local original = nil
					original = hookfunction(clientRun, newcclosure(function(...)
						if ... then
							local effect = ...
							local info = select(2, ...)
							if info and Objects and not GameEvents:LocalFX(effect, info) then
								return
							end
						end
						return original(...)
					end))
					GameEvents.list[clientRun] = true
					State.precise = true
				end
			end))
			if not packed[1] then
				Gui.Notify("Track Precise", "Failed to hook function:\n" .. tostring(packed[2]))
			end
		end
	end, "autofarm", "trackprecise", {
		Hook = true,
		Tooltip = [[This will detect which targets are fromwhich bees and get all 3 targets if2 were hit by mistake while getting mark]],
	})
	farmSettingsFolder.AddSlider("Minimum Time Left To Farm Precise (secs)", nil, 0, 60, "autofarm", "precisemin", { Left = true })
	farmSettingsFolder.AddSwitch("Farm Puppy Ball", function(enabled)
		if enabled and not Connections:Get("puppyball") then
			Connections:Add("puppyball", workspace.ChildAdded:Connect(function(child)
				if child.Name == "ReindeerBall" or child.Name == "TennisBall" then
					Objects.puppyball[child] = true
				end
			end))
			Connections:Add("puppyball2", workspace.ChildRemoved:Connect(function(child)
				if child.Name == "ReindeerBall" or child.Name == "TennisBall" then
					Objects.puppyball[child] = nil
				end
			end))
		elseif not enabled then
			Connections:Cancel("puppyball")
			Connections:Cancel("puppyball2")
		end
	end, "autofarm", "farmpuppyball")
	farmSettingsFolder.AddSwitch("Farm Showers", nil, "autofarm", "farmshowers")
	farmSettingsFolder.AddSwitch("Farm Triangulate", nil, "autofarm", "farmtriangulate")
	farmSettingsFolder.AddSwitch("Farm Under Clouds", function(enabled)
		trackClouds(enabled)
	end, "autofarm", "farmclouds")
	farmSettingsFolder.AddSwitch("Farm Under Balloons", function(enabled)
		trackBalloons(enabled)
		Overlap:task(enabled)
	end, "autofarm", "farmballoons2")
	if Settings.autofarm.ignorehoneytokens then
		Settings.autofarm.ignorehoneytokens = false
		Settings.autofarm.ignoredtokens = { Honey = true, Treat = true }
		saveConfig()
	end
	Inventory.LoadTokenIcons()
	local ignorableTokens = table.clone(Inventory.itemTokens)
	table.move(Inventory.abilityTokens, 1, #Inventory.abilityTokens, #ignorableTokens + 1, ignorableTokens)
	farmSettingsFolder.AddDropdown("Ignored Tokens", ignorableTokens, nil, nil, "autofarm", "ignoredtokens", { Multiple = true })
	farmSettingsFolder.AddSwitch("Farm Near Position", nil, "autofarm", "farmposenabled")
	farmSettingsFolder.AddDropdown("Field Position", { "Left", "Right", "Center" }, nil, nil, "autofarm", "farmposition")
	local options = {
		["Blue Boost"] = "1442863423", ["Red Boost"] = "1442859163", Haste = "65867881", Focus = "1629649299",
		["Baby Love"] = "1472256444", Melody = "253828517", ["Inflate Balloon"] = "8083436978",
		["Surprise Party"] = "8083943936", ["Fuzz Bombs"] = "4889322534", ["Pollen Haze"] = "4889470194",
		["Target Practice"] = "8173559749", Inferno = "4519549299", ["Flame Fuel"] = "4528208186",
		["Summon Frog"] = "4528414666", Triangulate = "4519523935", ["Pollen Mark"] = "2499540966",
		["Honey Mark"] = "2499514197", ["Mark Surge"] = "4528379338", ["Festive Gift"] = "1874564120",
		Tornado = "3582519526",
	}
	local options2 = {
		Snowflake = "6087969886",
		["Gingerbread Bear"] = "6077173317",
		Stinger = "2314214749",
		["Sunflower Seed"] = "1952682401",
		Strawberry = "1952740625",
		Pineapple = "1952796032",
		Blueberry = "2028453802",
		Coconut = "3012679515",
		Neonberry = "4483267595",
		Bitterberry = "6087985073",
		Honey = "1472135114",
	}
	local list = {}
	for key, option in pairs(options) do
		list[key] = option
	end
	for key, option in pairs(options2) do
		list[key] = option
	end
	for id, name in pairs(Inventory.tokenNames) do
		if table.find(Inventory.abilityTokens, name) then
			list[name] = list[name] or id
		end
		if name == "Bear Morph" then
			tokenIds.autofarm[id] = true
		end
	end
	farmSettingsFolder.AddDropdown("Priority Tokens", list, true, function()
		local order = Settings.autofarm.tokenorder
		local autofarmOrder, sproutOrder = {}, {}

		local function addToken(id, name)
			local rank = table.find(order, name)
			autofarmOrder[id] = rank or autofarmOrder[id]
			if options2[name] then
				sproutOrder[id] = rank or sproutOrder[id]
			end
		end

		for name, id in pairs(list) do
			addToken(id, name)
		end
		for id, name in pairs(Inventory.tokenNames) do
			addToken(id, name)
		end
		for id, name in pairs(State.looticons or {}) do
			addToken(id, name)
		end
		tokenIds.order.autofarm = autofarmOrder
		tokenIds.order.sprout = sproutOrder
	end, "autofarm", "prioritytokens", { Multiple = true, Order = "tokenorder" })
	farmSettingsFolder.AddDropdown("Allowed Duped Tokens", options, true, function(choice)
		for key, option in pairs(options) do
			tokenIds.duped[option] = choice[key] and true or nil
		end
	end, "autofarm", "dupedtokens", { Multiple = true })
	convertSettingsFolder.AddSwitch("Convert Honey", nil, "convert", "convertHoney")
	convertSettingsFolder.AddSlider("Convert Honey At", nil, 1, 100, "convert", "convertHoneyAt")
	convertSettingsFolder.AddSwitch("Convert Hive Balloon", nil, "convert", "convertHiveBalloon")
	convertSettingsFolder.AddSlider("Convert Balloon At (blessing minutes)", nil, 5, 55, "convert", "convertHiveBalloonAt")
	convertSettingsFolder.AddSwitch("Wait Before Converting", nil, "convert", "waitBeforeConverting")
	convertSettingsFolder.AddSlider("Time To Wait (seconds)", nil, 1, 60, "convert", "timeToWait")
	convertSettingsFolder.AddSwitch("Stand In Precise Crosshair", function(enabled)
		trackCrosshairs(enabled)
	end, "convert", "standInPrecise")
	convertSettingsFolder.AddSlider("Stand In Precise Crosshair At", nil, 1, 100, "convert", "standInPreciseAt")
	Controls["Coconut Convert"] = convertSettingsFolder.AddSwitch("Use Coconut To Convert", nil, "convert", "coconut")
	convertSettingsFolder.AddSlider("Use Coconut At Percentage", nil, 1, 100, "convert", "coconutAt")
	if State.beesmas then
		convertSettingsFolder.AddSwitch("Use Snowflake To Convert", nil, "beesmas", "snowflake")
		convertSettingsFolder.AddSlider("Use Snowflake At Percentage", nil, 1, 100, "beesmas", "snowflakeAt")
	end
	convertSettingsFolder.AddSwitch("Instant Convert", nil, "convert", "instantToggle")
	local entryNames = { "Honey Wreath", "Micro Converter", "Ticket Converters", "Whirligig" }
	if not State.beesmas then
		if Settings.convert.instantType then
			Settings.convert.instantType["Honey Wreath"] = nil
		end
		table.remove(entryNames, 1)
	end
	Controls["Instant Convert Type"] = convertSettingsFolder.AddDropdown("Instant Convert Type", entryNames, nil, nil, "convert", "instantType", { Multiple = true, Width = 250 })
	Controls["Auto Honey Mask"] = convertSettingsFolder.AddSwitch("Auto Honey Mask For Balloon", nil, "convert", "autoHoneyMask")
	convertSettingsFolder.AddDropdown("Default Mask", { "Demon Mask", "Diamond Mask", "Gummy Mask", "Bubble Mask", "Fire Mask" }, nil, nil, "convert", "defaultMask", { Width = 250 })
	if State.beesmas then
		convertSettingsFolder.AddSwitch("Auto Honey Mask For Honey Wreath", nil, "beesmas", "honeymaskforwreath")
	end
	convertSettingsFolder.AddSwitch("Collect Festive Blessing", nil, "convert", "festivegift")
	convertSettingsFolder.AddSwitch("Convert Only When In Field", nil, "convert", "convertField")
	convertSettingsFolder.AddSwitch("Convert Balloon When Bag Full", nil, "convert", "alwaysConvertBalloon")
	convertSettingsFolder.AddSwitch("Convert Balloon When Bag Full + 6x Bubble Bloat", nil, "convert", "convert6xBubbleBloat")
	if State.beesmas then
		convertSettingsFolder.AddSwitch("Maintain Cool Breeze When Converting", nil, "beesmas", "coolbreeze")
	end
	convertSettingsFolder.AddSwitch("Use Enzymes For Converting Balloon", nil, "convert", "useEnzymesBalloon")
	convertSettingsFolder.AddSwitch("Reset When Converting", nil, "convert", "resetWhenConverting")
	guidingStarSettingsFolder.AddSwitch("Auto Guiding Star", nil, "autofarm", "autoguidingstar")
	guidingStarSettingsFolder.AddDropdown("Allowed Fields", unlockedFields, true, nil, "autofarm", "guidingfieldblacklist", { Field = true, Multiple = true, Blacklist = true })
	Controls["Farm Sprouts"] = sproutSettingsFolder.AddSwitch("Farm Sprouts", function(enabled)
		if enabled and not Connections:Get("sprouts") then
			Connections:Add("sprouts", workspace.Sprouts.ChildAdded:Connect(function(child)
				if child.Name == "Sprout" then
					Objects.sprouts[child] = true
				end
			end))
			Connections:Add("sprouts2", workspace.Sprouts.ChildRemoved:Connect(function(child)
				if child.Name == "Sprout" then
					Objects.sprouts[child] = nil
				end
			end))
			local packed = table.pack(workspace.Sprouts:GetChildren())
			for _, sproutName in ipairs(table.unpack(packed, 1, packed.n)) do
				if sproutName.Name == "Sprout" then
					Objects.sprouts[sproutName] = true
				end
			end
		elseif not enabled then
			Connections:Cancel("sprouts")
			Connections:Cancel("sprouts2")
		end
	end, "sprouts", "enabled")
	sproutSettingsFolder.AddDropdown("Allowed Fields", unlockedFields, true, nil, "sprouts", "fieldsblacklist", { Field = true, Multiple = true, Blacklist = true })
	sproutSettingsFolder.AddDropdown("Sprout Rarity", { "Basic", "Rare", "Moon", "Gummy", "Epic+" }, nil, nil, "sprouts", "rarity3", { Multiple = true, Blacklist = true })
	sproutSettingsFolder.AddDropdown("Priority (drag to move)", Settings.sprouts.priority, nil, function()
		saveConfig()
	end, nil, nil, { Movable = true })
	sproutSettingsFolder.AddSwitch("Auto Plant Sprouts", nil, "sprouts", "plant")
	sproutSettingsFolder.AddSwitch("Collect Tokens", nil, "sprouts", "collect")
	sproutSettingsFolder.AddSwitch("Plant During Day Only", nil, "sprouts", "plantday")
	sproutSettingsFolder.AddSwitch("Plant During Night Only", nil, "sprouts", "plantnight")
	sproutSettingsFolder.AddTextBox("Amount To Plant", function(text)
		local number = tonumber(text)
		local number2, matches
		if number then
			number2 = number
			matches = number2 > 0
		else
			number2 = number
			matches = number
		end
		if matches then
			Gui.SetText(Controls["Sprouts Left"], "Amount Left: " .. number2)
			Settings.sprouts.amount = number2
			Settings.sprouts.left = number2
		else
			Gui.SetText(Controls["Sprouts Left"], "Amount Left: ?")
			Settings.sprouts.amount = false
			Settings.sprouts.left = 0
		end
		saveConfig()
	end, Settings.sprouts.amount, true)
	Controls["Sprouts Left"] = sproutSettingsFolder.AddLabel("Amount Left: " .. (Settings.sprouts.amount and Settings.sprouts.left or "?"))
	sproutSettingsFolder.Toggle(true, true)
	anomaliesFolder.AddSwitch("Farm Anomalies", Anomalies.Track, "anomalies", "enabled")
	anomaliesFolder.AddDropdown("Allowed Fields", { "Sunflower Field", "Rose Field", "Bamboo Field" }, nil, nil, "anomalies", "fieldsblacklist", { Field = true, Multiple = true, Blacklist = true })
	anomaliesFolder.AddSwitch("Activate Runes", nil, "anomalies", "runes")
	anomaliesFolder.AddSwitch("Change Rune Shape", nil, "anomalies", "changeshape")
	anomaliesFolder.AddSwitch("Use Rune Shards", nil, "anomalies", "shards")
	anomaliesFolder.AddSlider("Keep Rune Shards", nil, 0, 100, "anomalies", "keepshards", { Left = true })
	natroPatternsFolder.AddSwitch("Use Pattern", nil, "autofarm", "patternenabled")
	local patternDropdown = natroPatternsFolder.AddDropdown("Pattern", { "CornerXSnake", "Tideshift", "Diamond", "Square", "E_lol" }, nil, nil, "autofarm", "pattern")
	if Settings.misc.custompatterns then
		for key, custompattern in pairs(Settings.misc.custompatterns) do
			patternDropdown.Add(key)
			patterns[key] = custompattern
		end
	end
	natroPatternsFolder.AddDropdown("Pattern Start", { [1] = "Top Left", [2] = "Top Right", [3] = "Center", [4] = "Bottom Left", [5] = "Bottom Right" }, nil, nil, "autofarm", "patternstart")
	natroPatternsFolder.AddDropdown("Sprinkler Position", { "Top", "Center", "Bottom" }, nil, nil, "autofarm", "sprinklerpos")
	natroPatternsFolder.AddDropdown("Allowed Fields", unlockedFields, true, nil, "autofarm", "patternblacklist", { Field = true, Multiple = true, Blacklist = true })
	natroPatternsFolder.AddTextBox("Import Pattern", function(text)
		if text == "" then
			return
		end
		local ok, result = pcall(HttpService.JSONDecode, HttpService, text)
		if ok then
			local item = result[1]
			if type(item) == "string" and type(result[2]) == "number" and type(result[3]) == "number"
				and type(result[4]) == "number" and type(result[5]) == "number" then
				if not Settings.misc.custompatterns then
					Settings.misc.custompatterns = {}
				end
				if patterns[item] then
					Gui.Notify("Custom Pattern", "Pattern with name " .. item .. " already exists")
				else
					local list = {}
					for index, entry in ipairs(result) do
						if index > 1 then
							list[index - 1] = entry
						end
					end
					patterns[item] = list
					Settings.misc.custompatterns[item] = list
					patternDropdown.Add(item)
					Gui.Notify("Custom Pattern", "Loaded custom pattern " .. item)
					saveConfig()
				end
				return
			end
		else
			warn(result)
		end
		Gui.Notify("Custom Pattern", "Failed to import custom pattern")
	end, nil, nil, { Clear = true, Size = 200 })
	natroPatternsFolder.AddTextBox("Delete Pattern", function(text)
		if text == "" or text == "CornerXSnake" or text == "Diamond" or text == "Square" or text == "E_lol"
			or text == "Tideshift" or not patterns[text] then
			Gui.Notify("Custom Pattern", "Pattern not found")
			return
		end
		Settings.misc.custompatterns[text] = nil
		saveConfig()
		patterns[text] = nil
		patternDropdown.Remove(text)
		Gui.Notify("Custom Pattern", "Deleted custom pattern " .. text)
	end, nil, nil, { Clear = true, Size = 200 })
	natroPatternsFolder.AddButton("Export Pattern", function()
		local pattern = Settings.autofarm.pattern
		local pattern2 = patterns[pattern]
		if not pattern2 then
			return
		end
		local list = { pattern }
		for _, entry in ipairs(pattern2) do
			table.insert(list, entry)
		end
		setclipboard(HttpService:JSONEncode(list))
		Gui.Notify("Custom Pattern", "Copied custom pattern " .. pattern)
	end, 100)
	faceSettingsFolder.AddSwitch("Face Balloons During Tidal Surge", function(enabled)
		trackBalloons(enabled)
		faceTarget(enabled)
	end, "face", "balloons")
	faceSettingsFolder.AddSwitch("Face Golden Balloons During Tidal Surge", function(enabled)
		trackBalloons(enabled)
		faceTarget(enabled)
	end, "face", "gballoons")
	faceSettingsFolder.AddSwitch("Face Bubbles", function(enabled)
		faceTarget(enabled)
	end, "face", "bubbles")
	faceSettingsFolder.AddSwitch("Face Golden Bubbles", function(enabled)
		faceTarget(enabled)
	end, "face", "gbubbles")
	faceSettingsFolder.AddSwitch("Face Blooms", function(enabled)
		faceTarget(enabled)
		trackBlooms(enabled)
	end, "face", "blooms")
	faceSettingsFolder.AddSwitch("Face Center", function(enabled)
		faceTarget(enabled)
	end, "face", "center")
	faceSettingsFolder.AddSwitch("Face Fires", function(enabled)
		trackFlames(enabled)
		faceTarget(enabled)
	end, "face", "fires")
	faceSettingsFolder.AddSwitch("Refresh Flames", nil, "face", "refresh", { FaceFires = true })
	faceSettingsFolder.AddSwitch("Farm With Shift Lock", nil, "face", "shiftlock")
	faceSettingsFolder.AddDropdown("Face Method", { "Shift Lock", "BodyGyro" }, nil, nil, "face", "method")
	faceSettingsFolder.AddDropdown("Shift Lock Direction", { "North", "East", "South", "West" }, nil, nil, "face", "sldirection")
	puffshroomsFolder.AddSwitch("Farm Puffshrooms", function(enabled)
		if enabled and not Connections:Get("puffshrooms") then
			Connections:Add("puffshrooms", workspace.Happenings.Puffshrooms.ChildAdded:Connect(function(child)
				Objects.puffshrooms[child] = true
			end))
			Connections:Add("puffshrooms2", workspace.Happenings.Puffshrooms.ChildRemoved:Connect(function(child)
				State.deaths[child] = os.clock()
				Objects.puffshrooms[child] = nil
			end))
			local packed = table.pack(workspace.Happenings.Puffshrooms:GetChildren())
			for _, puffshroomName in ipairs(table.unpack(packed, 1, packed.n)) do
				Objects.puffshrooms[puffshroomName] = true
			end
		elseif not enabled then
			Connections:Cancel("puffshrooms")
			Connections:Cancel("puffshrooms2")
		end
	end, "puffshrooms", "enabled")
	puffshroomsFolder.AddSwitch("High Level Priority", nil, "puffshrooms", "highlvlpriority")
	puffshroomsFolder.AddSwitch("Maintain 100x Blessing", nil, "puffshrooms", "maintain")
	puffshroomsFolder.AddSlider("Minimum Level", nil, 1, 30, "puffshrooms", "min", { Left = true })
	puffshroomsFolder.AddSlider("Maximum Level", nil, 1, 30, "puffshrooms", "max", { Left = true })
	puffshroomsFolder.AddSlider("Minimum Time (seconds)", nil, 1, 60, "puffshrooms", "mintime", { Left = true })
	puffshroomsFolder.AddDropdown("Minimum Rarity", { "Common", "Rare", "Epic" }, nil, nil, "puffshrooms", "rarity")
	puffshroomsFolder.AddDropdown("Allowed Fields", unlockedFields, true, nil, "puffshrooms", "blacklistedfields", { Field = true, Multiple = true, Blacklist = true })
	puffshroomsFolder.AddDropdown("Priority Fields", unlockedFields, true, nil, "puffshrooms", "priorityfields", { Field = true, Multiple = true })
	followPlayerFolder.AddLabel("This will not work if hide other players is enabled")
	followPlayerFolder.AddDropdown("Follow Player", "Players", nil, nil, "misc", "follow", { Start = "None" })
	followPlayerFolder.AddDropdown("Allowed Fields", unlockedFields, true, nil, "misc", "followfieldblacklist", { Field = true, Multiple = true, Blacklist = true })
	Controls["Farm Badges"] = badgesFolder.AddSwitch("Farm Badges", nil, "autofarm", "farmbadges")
	badgesFolder.AddSwitch("Auto Claim Badges", nil, "autofarm", "badgesclaim")
	badgesFolder.AddDropdown("Allowed Badges", unlockedFields, true, nil, "autofarm", "badgebl", { Field = true, Multiple = true, Blacklist = true })
	badgesFolder.AddDropdown("Priority", { "Highest Level", "Lowest Level", "Lowest Pollen Needed" }, nil, nil, "autofarm", "badgep")
end
