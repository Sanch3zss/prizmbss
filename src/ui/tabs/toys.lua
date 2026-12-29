do
	local toys = Controls.toys
	local toysFolder = toys.AddFolder("Toys")
	local beesmasFolder = State.beesmas and toys.AddFolder("Beesmas", true)
	local gummyBeaconFolder = State.beesmas and toys.AddFolder("Gummy Beacon", true)
	local miscellaneousFolder = toys.AddFolder("Miscellaneous", true)
	local boostersFolder = toys.AddFolder("Boosters")
	local dispensersFolder = toys.AddFolder("Dispensers")
	local memoryMatchFolder = toys.AddFolder("Memory Match")
	local windShrineFolder = toys.AddFolder("Wind Shrine")
	local materialsFolder = toys.AddFolder("Materials")
	local stickersFolder = toys.AddFolder("Stickers")
	local amountOfConversionsSlider = nil
	local gatherInterruptWhitelistDropdown = nil
	toysFolder.AddSwitch("Auto Toys", nil, "toys", "enabled")
	toysFolder.AddSwitch("Allow Gather Interrupt", function(enabled)
		if gatherInterruptWhitelistDropdown then
			amountOfConversionsSlider.SetVisible(not enabled)
			gatherInterruptWhitelistDropdown.SetVisible(not enabled)
			toysFolder.Refresh()
		end
	end, "toys", "interrupt", { Tooltip = "If to stop farming when planters\nor other things are ready" })
	amountOfConversionsSlider = toysFolder.AddSlider("Amount Of Conversions", nil, 1, 10, "toys", "conversions", { Left = true })
	gatherInterruptWhitelistDropdown = toysFolder.AddDropdown("Gather Interrupt Whitelist", { "Combat", "Planters", "Toys" }, nil, nil, "toys", "intwhitelist", { Multiple = true, Width = 250 })
	toysFolder.AddButton("Reset Timers", function()
		Cache = { Materials = {} }
		ToyUser.time = {}
		Inventory.time = {}
		saveConfig(true)
	end, 96)
	if Settings.toys.interrupt then
		amountOfConversionsSlider.SetVisible(false)
		gatherInterruptWhitelistDropdown.SetVisible(false)
	end
	toysFolder.Toggle(true)
	if beesmasFolder then
		for _, entry in ipairs({
			{ "Auto Beesmas Feast", "beesmasfeast" },
			{ "Auto Candles", "candles" },
			{ "Auto Gingerbread House", "gingerbreadhouse" },
			{ "Auto Onett's Lid Art", "onettlidart" },
			{ "Auto Samovar", "samovar" },
			{ "Auto Stockings", "stockings" },
			{ "Auto Snow Machine", "snowmachine" },
		}) do
			Controls[entry[1]] = beesmasFolder.AddSwitch(entry[1], nil, "beesmas", entry[2])
		end
		beesmasFolder.Toggle(true, true)
		gummyBeaconFolder.AddSwitch("Auto Gummy Beacon", function(enabled)
			trackAlerts(enabled)
		end, "beesmas", "gummybeacon")
		Controls["Auto Gummy Beacon"] = gummyBeaconFolder.AddSwitch("Auto Activate", nil, "beesmas", "gummybeacon2")
		gummyBeaconFolder.AddDropdown("Allowed Fields", unlockedFields, true, nil, "beesmas", "gummybeacon3", { Field = true, Multiple = true, Blacklist = true })
	end
	for _, entry in ipairs({
		{ "Auto Honeystorm", "honeystorm" },
		{ "Auto Wealth Clock", "wealthclock" },
		{ "Auto Sprout Summoner", "sproutsummoner" },
		{ "Auto Meteor Shower", "meteor" },
	}) do
		local item = entry[1]
		local addSwitch = miscellaneousFolder.AddSwitch
		local item2 = entry[1]
		local item3 = entry[2]
		local options
		if entry[1] == "Auto Meteor Shower" then
			options = { Cannon = true }
		else
			options = nil
		end
		Controls[item] = addSwitch(item2, nil, "toys", item3, options)
	end
	if not State.beesmas then
		miscellaneousFolder.Toggle(true, true)
	end
	boostersFolder.AddSwitch("Auto Boosters", function(enabled)
		trackAlerts(enabled)
	end, "boosters", "enabled2")
	boostersFolder.AddSwitch("Require Field Booster", nil, "boosters", "required", { Tooltip = "Requires a field booster before using\nany other boosters" })
	boostersFolder.AddDropdown("Allowed Fields", unlockedFields, true, nil, "boosters", "fieldsblacklist", { Field = true, Multiple = true, Blacklist = true })
	Controls.Boosters = boostersFolder.AddDropdown("Allowed Boosters", { "Field Booster", "Blue Field Booster", "Red Field Booster", "Loaded Dice", "Field Dice", "Glitter" }, nil, nil, "boosters", "allowed", { Multiple = true })
	boostersFolder.AddSlider("Minimum Field Boost To Farm", nil, 1, 4, "boosters", "min", { Left = true })
	boostersFolder.AddSlider("Wanted Field Boost", nil, 1, 4, "boosters", "wanted", { Left = true })
	dispensersFolder.AddSwitch("Auto Blueberry Dispenser", nil, "dispensers", "blueberry", { Group = true })
	dispensersFolder.AddSwitch("Auto Honey Dispenser", nil, "dispensers", "honey", { Group = true })
	dispensersFolder.AddSwitch("Auto Strawberry Dispenser", nil, "dispensers", "strawberry", { Group = true })
	dispensersFolder.AddSwitch("Auto Treat Dispenser", nil, "dispensers", "treat", { Group = true })
	dispensersFolder.AddSwitch("Auto Coconut Dispenser", nil, "dispensers", "coconut")
	Controls["Auto Ant Pass Dispenser"] = dispensersFolder.AddSwitch("Auto Ant Pass Dispenser", nil, "dispensers", "antpass")
	Controls["Auto Robo Pass Dispenser"] = dispensersFolder.AddSwitch("Auto Robo Pass Dispenser", nil, "dispensers", "robopass")
	Controls["Auto Royal Jelly Dispenser"] = dispensersFolder.AddSwitch("Auto Royal Jelly Dispenser", nil, "dispensers", "royaljelly", { Cannon = true })
	Controls["Auto Glue Dispenser"] = dispensersFolder.AddSwitch("Auto Glue Dispenser", nil, "dispensers", "glue")
	local options = {
		Treat = "2028574353",
		["Sunflower Seed"] = "1952682401",
		Strawberry = "1952740625",
		Pineapple = "1952796032",
		Blueberry = "2028453802",
		Coconut = "3012679515",
		Gumdrops = "1838129169",
		["Field Dice"] = "2863468407",
		["Jelly Beans"] = "3080740120",
		["Moon Charm"] = "2306224708",
		["Royal Jelly"] = "1471882621",
	}
	memoryMatchFolder.AddDropdown("Blacklisted Items", options, true, function(choice)
		local blacklist = MemoryMatch.blacklist
		for key, option in pairs(options) do
			blacklist[option] = choice[key] and true or nil
		end
	end, "memorymatch", "blacklist", { Multiple = true, Width = 250 })
	memoryMatchFolder.AddSwitch("Auto Memory Match", nil, "memorymatch", "basic")
	memoryMatchFolder.AddSwitch("Auto Mega Memory Match", nil, "memorymatch", "mega")
	memoryMatchFolder.AddSwitch("Auto Night Memory Match", nil, "memorymatch", "night")
	memoryMatchFolder.AddSwitch("Auto Extreme Memory Match", nil, "memorymatch", "extreme")
	if State.beesmas then
		Controls["Auto Winter Memory Match"] = memoryMatchFolder.AddSwitch("Auto Winter Memory Match", nil, "beesmas", "wintermm")
	end
	Controls["Auto Wind Shrine"] = windShrineFolder.AddSwitch("Auto Wind Shrine", nil, "toys", "windshrine")
	windShrineFolder.AddSwitch("Farm Winds", nil, "toys", "farmwinds")
	windShrineFolder.AddDropdown("Allowed Fields", unlockedFields, true, nil, "toys", "windsblacklist", { Field = true, Multiple = true, Blacklist = true })
	windShrineFolder.AddTextBox("Item Name", function(text)
		Settings.toys.shrineitem = text
		saveConfig()
	end, Settings.toys.shrineitem, true, { Size = 200 })
	local shrineAmountBox = nil
	shrineAmountBox = windShrineFolder.AddTextBox("Amount", function(text)
		if text > 500 then
			shrineAmountBox.Set(500)
			Settings.toys.shrineamount = 500
		else
			Settings.toys.shrineamount = text
		end
		saveConfig()
	end, Settings.toys.shrineamount, true, { Size = 200, Number = true })
	windShrineFolder.AddButton("Check Favour", function()
		local stats = Game:Cache({ "WindShrine", "WindyFavor" })
		if stats then
			Gui.Notify("Wind Shrine Favour", "Favour: " .. shortNumber(stats))
			return
		end
	end, 100)
	materialsFolder.AddSwitch("Auto Use Materials", nil, "toys", "materials", { Tooltip = "Enable to use gumdrops during\ninfinite gumdrop ability" })
	materialsFolder.AddModal("Configure Materials", {
		"Gumdrops",
		"Stinger",
		"Enzymes",
		"Glue",
		"Oil",
		"Snowflake",
		"Blue Extract",
		"Red Extract",
		"Jelly Beans",
		"Tropical Drink",
		"Purple Potion",
		"Super Smoothie",
	}, 135, "Materials")
	Controls["Auto Sticker Stacker"] = stickersFolder.AddSwitch("Auto Sticker Stacker", nil, "toys", "stickerstacker")
	stickersFolder.AddDropdown("Stack Method", { "Tickets", "Stickers" }, nil, nil, "toys", "stackmethod")
	local manageStackerStickersDropdown = nil
	manageStackerStickersDropdown = stickersFolder.AddDropdown("Manage Stacker Stickers", nil, nil, function(choice)
		manageStackerStickersDropdown.Remove(choice)
		Settings.toys.stackselect[choice] = nil
		saveConfig()
	end, nil, nil, { Noupdate = true })
	if Settings.toys.stackselect then
		for key in pairs(Settings.toys.stackselect) do
			manageStackerStickersDropdown.Add(key)
		end
	end
	stickersFolder.AddTextBox("Add Sticker", function(text)
		if not Settings.toys.stackselect then
			Settings.toys.stackselect = {}
		end
		if text ~= "" then
			local text2 = string.gsub(text, "\n", "")
			Settings.toys.stackselect[text2] = true
			manageStackerStickersDropdown.Add(text2)
			saveConfig()
			return
		end
	end, nil, true, { Clear = true, Size = 200 })
	stickersFolder.AddButton("Add Stickers In Inventory", function()
		if not Settings.toys.stackselect then
			Settings.toys.stackselect = {}
		end
		local donatableStickerFiles = secureCall(Game.StickerStack.GetDonatableStickerFiles, Game:Cache())
		local done = false
		for _, donatableStickerFile in ipairs(donatableStickerFiles) do
			local typeName = secureCall(donatableStickerFile.GetTypeName, donatableStickerFile)
			if typeName and not string.find(typeName, "Star Sign") and not string.find(typeName, "Cub Skin") then
				Settings.toys.stackselect[typeName] = true
				saveConfig()
				manageStackerStickersDropdown.Add(typeName)
				done = true
			end
		end
		if done then
			Gui.Notify("Auto Sticker Stacker", "Donatable stickers added to list")
			return
		end
		Gui.Notify("Auto Sticker Stacker", "No donatable stickers found")
	end, 165)
	Controls["Auto Delete Stickers"] = stickersFolder.AddSwitch("Auto Delete Stickers", nil, "toys", "discardstickers")
	local manageDiscardStickersDropdown = nil
	manageDiscardStickersDropdown = stickersFolder.AddDropdown("Manage Discard Stickers", nil, nil, function(choice)
		Settings.toys.discardselect[choice] = nil
		manageDiscardStickersDropdown.Remove(choice)
		saveConfig()
	end, nil, nil, { Noupdate = true })
	if Settings.toys.discardselect then
		for key in pairs(Settings.toys.discardselect) do
			manageDiscardStickersDropdown.Add(key)
		end
	end
	stickersFolder.AddTextBox("Add Sticker", function(text)
		if not Settings.toys.discardselect then
			Settings.toys.discardselect = {}
		end
		if text ~= "" then
			local text2 = string.gsub(text, "\n", "")
			Settings.toys.discardselect[text2] = true
			manageDiscardStickersDropdown.Add(text2)
			saveConfig()
			return
		end
	end, nil, true, { Clear = true, Size = 200 })
	stickersFolder.AddButton("Add Leaves Stickers", function()
		if not Settings.toys.discardselect then
			Settings.toys.discardselect = {}
		end
		for _, entryName in ipairs({
			"Blowing Leaf",
			"Cordate Leaf",
			"Cunate Leaf",
			"Elliptic Leaf",
			"Hastate Leaf",
			"Lanceolate Leaf",
			"Lyrate Leaf",
			"Oblique Leaf",
			"Rhomboid Leaf",
			"Reniform Leaf",
			"Spatulate Leaf",
		}) do
			Settings.toys.discardselect[entryName] = true
			manageDiscardStickersDropdown.Add(entryName)
		end
		saveConfig()
		Gui.Notify("Auto Delete Stickers", "Leaves added to list")
	end, 140)
	Controls["Auto Sticker Printer"] = stickersFolder.AddSwitch("Auto Sticker Printer", nil, "toys", "stickerprinter")
	stickersFolder.AddDropdown("Egg Types", {
		"Basic Egg",
		"Silver Egg",
		"Gold Egg",
		"Diamond Egg",
		"Mythic Egg",
		"Star Egg",
		"Gifted Silver Egg",
		"Gifted Gold Egg",
		"Gifted Diamond Egg",
		"Gifted Mythic Egg",
	}, nil, nil, "toys", "printereggs", { Multiple = true })
	stickersFolder.AddSwitch("Auto Collect Hidden Stickers", function(enabled)
		if enabled and not Connections:Get("stickers") then
			Connections:Add("stickers", workspace.HiddenStickers.ChildAdded:Connect(function(child)
				Objects.stickers[child] = true
			end))
			Connections:Add("stickers2", workspace.HiddenStickers.ChildRemoved:Connect(function(child)
				Objects.stickers[child] = nil
			end))
			local packed = table.pack(workspace.HiddenStickers:GetChildren())
			for _, stickerName in ipairs(table.unpack(packed, 1, packed.n)) do
				Objects.stickers[stickerName] = true
			end
		elseif not enabled then
			Connections:Cancel("stickers")
			Connections:Cancel("stickers2")
		end
	end, "toys", "hiddenstickers", { Tween = true })
	local progressionFolder = toys.AddFolder("Progression")
	progressionFolder.AddLabel("Default route is blue.")
	Controls["Next Item"] = progressionFolder.AddLabel("Next item: ?")
	Controls["Hive Slot"] = progressionFolder.AddLabel("Next hive slot: 0?")
	Controls["Auto Progression"] = progressionFolder.AddSwitch("Auto Progression", nil, "toys", "prog")
	progressionFolder.AddSwitch("Show Blender Messages", nil, "toys", "progblender")
	progressionFolder.AddTextBox("Import Route", function(text)
		if text == "" or not string.find(text, "{") or not string.find(text, "}") then
			Gui.Notify("Auto Progression", "Invalid route data")
			return
		end
		local ok, result = pcall(HttpService.JSONDecode, HttpService, text)
		if ok then
			Progression.time = nil
			Gui.Notify("Auto Progression", "Route imported")
			Settings.toys.route = result
			saveConfig()
			return
		end
		warn(result)
		Gui.Notify("Auto Progression", "Failed to import route")
	end, nil, nil, { Clear = true, Size = 200 })
	progressionFolder.AddButton("Export Route", function()
		setclipboard(HttpService:JSONEncode(Settings.toys.route or Progression.default))
		Gui.Notify("Auto Progression", "Exported route to clipboard")
	end, 95)
	progressionFolder.AddButton("Reset Route", function()
		Settings.toys.route = false
		saveConfig()
	end, 90)
	local dapperBearShopFolder = toys.AddFolder("Dapper Bear Shop", true)
	Controls["Auto Beequips"] = dapperBearShopFolder.AddSwitch("Auto Buy Beequips", nil, "misc", "bqbuy")
	dapperBearShopFolder.AddModal("Beequips To Buy", {
		"Bandage", "Bottle Cap", "Sweatband", "Paperclip", "Thumbtack", "Smiley Sticker", "Thimble", "Camo Bandana",
		"Bang Snap", "Pink Eraser", "Whistle", "Charm Bracelet", "Beret", "Bead Lizard", "Kazoo", "Camphor Lip Balm",
		"Candy Ring", "Rose Headband", "Demon Talisman", "Autumn Sunhat",
	}, 120, "BQs To Buy")
	Controls["Dapper Slots"] = dapperBearShopFolder.AddSlider("Allowed Slots", nil, 1, 5, "misc", "dapperslots", { Left = true })
	Controls["Auto BQ Delete"] = dapperBearShopFolder.AddSwitch("Auto Delete Beequips", nil, "misc", "bqdel2")
	dapperBearShopFolder.AddModal("Configure Delete", {
		"Thimble", "Sweatband", "Paperclip", "Bandage", "Thumbtack", "Bottle Cap", "Camo Bandana", "Smiley Sticker",
		"Charm Bracelet", "Kazoo", "Whistle", "Beret", "Bang Snap", "Bead Lizard", "Pink Shades", "Lei",
		"Demon Talisman", "Camphor Lip Balm", "Autumn Sunhat", "Rose Headband", "Pink Eraser", "Candy Ring", "Elf Cap",
		"Single Mitten", "Warm Scarf", "Peppermint Antennas", "Beesmas Top", "Pinecone", "Icicles", "Beesmas Tree Hat",
		"Bubble Light", "Snow Tiara", "Snowglobe", "Reindeer Antlers", "Toy Horn", "Paper Angel", "Toy Drum",
		"Lump Of Coal", "Poinsettia", "Electric Candle", "Festive Wreath",
	}, 120, "BQs To Delete")
	dapperBearShopFolder.AddSwitch("Show Real Potential", function(enabled)
		if enabled then
			local ok, result = pcall(function()
				local updateAppearance = require(ReplicatedStorage.Gui.BeequipMenus.BeequipRow).UpdateAppearance
				if not isfunctionhooked(updateAppearance) then
					local original = nil
					original = hookfunction(updateAppearance, newcclosure(function(beeModel)
						original(beeModel)
						if not beeModel.Gui or not beeModel.Gui.Parent or not beeModel.File then
							return
						end
						beeModel.Gui.TypeName.Text = beeModel.File:GetTypeDef().DisplayName .. " [⭐" .. math.round(beeModel.File.Q * 5 * 100) / 100 .. "]"
					end))
					GameEvents.list[updateAppearance] = true
				end
				local setBeequipFile = require(ReplicatedStorage.Gui.BeequipMenus.BeequipInspector).SetBeequipFile
				if not isfunctionhooked(setBeequipFile) then
					local original = nil
					original = hookfunction(setBeequipFile, function(filePath, data)
						original(filePath, data)
						local boxQuality = filePath.GeneralInfoGuiBox.BoxQuality
						boxQuality.Text = " Potential: " .. math.round(data.Q * 5 * 100) / 100
						boxQuality.TextLabel.Text = ""
						State.box = boxQuality
					end)
					GameEvents.list[setBeequipFile] = true
				end
				local description = require(ReplicatedStorage.ItemPackages.Bundle).Description
				if isfunctionhooked(description) then
					return
				end
				local original = nil
				original = hookfunction(description, newcclosure(function(item)
					local bundleInfo = secureCall(Game.CyclingShopTools.GetBundleInfo, item.Type)
					return (string.gsub(original(item), "Potential:[^\n]*", "Potential: " .. math.round(bundleInfo.Packs[1].Quality * 5 * 100) / 100))
				end))
				GameEvents.list[description] = true
			end)
			if not ok then
				Gui.Notify("Show Real Potential", "Failed to hook function:\n" .. tostring(result))
			end
			return
		end
		local updateAppearance = require(ReplicatedStorage.Gui.BeequipMenus.BeequipRow).UpdateAppearance
		if isfunctionhooked(updateAppearance) then
			restorefunction(updateAppearance)
			GameEvents.list[updateAppearance] = nil
		end
		local setBeequipFile = require(ReplicatedStorage.Gui.BeequipMenus.BeequipInspector).SetBeequipFile
		if isfunctionhooked(setBeequipFile) then
			restorefunction(setBeequipFile)
			GameEvents.list[setBeequipFile] = nil
		end
		local description = require(ReplicatedStorage.ItemPackages.Bundle).Description
		if isfunctionhooked(description) then
			restorefunction(description)
			GameEvents.list[description] = nil
		end
		if State.box then
			State.box.Text = " Potential: "
			State.box = nil
		end
	end, "misc", "realpot", { Hook = true })
	local nectarCondenserFolder = toys.AddFolder("Nectar Condenser", true)
	Controls["Auto Condenser"] = nectarCondenserFolder.AddSwitch("Auto Nectar Condenser", nil, "toys", "nectarcondenser")
	nectarCondenserFolder.AddDropdown("Nectars", { "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }, nil, nil, "toys", "nectars", { Multiple = true })
	local autoMoonAmuletFolder = toys.AddFolder("Auto Moon Amulet", true)
	Controls["Auto Moon Amulet"] = autoMoonAmuletFolder.AddSwitch("Auto Moon Amulet", function(enabled)
		local autoMoonAmulet
		if not enabled then
			if not Threads:Get("Auto Moon Amulet") then
				return
			end
			Threads:Cancel("Auto Moon Amulet")
			stopMovement()
			Controls["Stop Everything"].Set(false)
			return
		end
		if Threads:Get("Auto Moon Amulet") then
			return
		end
		for _, entryName in ipairs({ "Star Amulet", "Mutations", "Royal Jelly", "Gifted Basic" }) do
			if Threads:Get("Auto " .. entryName) then
				Gui.Notify("Warning", "Auto " .. entryName .. " is still running")
				autoMoonAmulet = Controls["Auto Moon Amulet"]
				autoMoonAmulet.Set(false)
				return
			end
		end
		Threads:Add("Auto Moon Amulet", rollMoonAmulet)
		Controls["Stop Everything"].Set(true)
	end, nil, nil, { Tween = true, Tooltip = "This will stop after finding an amulet\nto replace" })
	autoMoonAmuletFolder.AddAmuletModal("Moon Amulet", "moon", true)
	local autoStarAmuletFolder = toys.AddFolder("Auto Star Amulet", true)
	Controls["Auto Star Amulet"] = autoStarAmuletFolder.AddSwitch("Auto Star Amulet", function(enabled)
		if enabled then
			if not Threads:Get("Auto Star Amulet") then
				for _, entryName in ipairs({ "Moon Amulet", "Mutations", "Royal Jelly", "Gifted Basic" }) do
					if Threads:Get("Auto " .. entryName) then
						Gui.Notify("Warning", "Auto " .. entryName .. " is still running")
						Controls["Auto Star Amulet"].Set(false)
						return
					end
				end
				Threads:Add("Auto Star Amulet", rollStarAmulet)
				Controls["Stop Everything"].Set(true)
				return
			end
		elseif Threads:Get("Auto Star Amulet") then
			Threads:Cancel("Auto Star Amulet")
			stopMovement()
			Controls["Stop Everything"].Set(false)
			return
		end
	end, nil, nil, { Cannon = true, Tooltip = "This will stop after finding an amulet\nto replace" })
	autoStarAmuletFolder.AddSwitch("Roll Double Passive", nil, "misc", "rolldouble")
	autoStarAmuletFolder.AddAmuletModal("Star Amulet", "star")
	local hive = Settings.hive
	local hiveFolder = toys.AddFolder("Hive", true)
	hiveFolder.AddBeeModal("Select Position", "hive", "bee")
	local options2 = {
		[1] = "Basic", [2] = "Bomber", [3] = "Brave", [4] = "Bumble", [5] = "Cool", [6] = "Hasty", [7] = "Looker",
		[8] = "Rad", [9] = "Rascal", [10] = "Stubborn", [11] = "Bubble", [12] = "Bucko", [13] = "Commander",
		[14] = "Demo", [15] = "Exhausted", [16] = "Fire", [17] = "Frosty", [18] = "Honey", [19] = "Rage",
		[20] = "Riley", [21] = "Shocked", [22] = "Baby", [23] = "Carpenter", [24] = "Demon", [25] = "Diamond",
		[26] = "Lion", [27] = "Music", [28] = "Ninja", [29] = "Shy", [30] = "Buoyant", [31] = "Fuzzy", [32] = "Precise",
		[33] = "Spicy", [34] = "Tadpole", [35] = "Vector",
	}
	Controls["Auto Royal Jelly"] = hiveFolder.AddSwitch("Auto Royal Jelly", function(enabled)
		if enabled then
			if not Threads:Get("Auto Royal Jelly") then
				for _, amuletName in ipairs({ "Moon Amulet", "Star Amulet", "Mutations", "Gifted Basic" }) do
					if Threads:Get("Auto " .. amuletName) then
						Gui.Notify("Warning", "Auto " .. amuletName .. " is still running")
						Controls["Auto Royal Jelly"].Set(false)
						return
					end
				end
				Threads:Add("Auto Royal Jelly", rollRoyalJelly)
				Controls["Stop Everything"].Set(true)
				return
			end
		elseif Threads:Get("Auto Royal Jelly") then
			Threads:Cancel("Auto Royal Jelly")
			stopMovement()
			Controls["Stop Everything"].Set(false)
			return
		end
	end, nil, nil, { Bee = true })
	hiveFolder.AddSwitch("Stop On Any Gifted", nil, "hive", "stoprjgifted")
	hiveFolder.AddDropdown("Bee Types", options2, nil, nil, "hive", "rjbeetypes", { Multiple = true })
	hiveFolder.AddDropdown("Stop On Bee Rarity", { "Any Common", "Any Rare", "Any Epic", "Any Legendary", "Any Mythic" }, nil, nil, "hive", "rjrarity", { Multiple = true })
	Controls["Auto Gifted Basic"] = hiveFolder.AddSwitch("Auto Gifted Basic Bee", function(enabled)
		if enabled then
			if not Threads:Get("Auto Gifted Basic") then
				for _, amuletName in ipairs({ "Moon Amulet", "Star Amulet", "Mutations", "Royal Jelly" }) do
					if Threads:Get("Auto " .. amuletName) then
						Gui.Notify("Warning", "Auto " .. amuletName .. " is still running")
						Controls["Auto Gifted Basic"].Set(false)
						return
					end
				end
				Threads:Add("Auto Gifted Basic", rollGiftedBasic)
				Controls["Stop Everything"].Set(true)
				return
			end
		elseif Threads:Get("Auto Gifted Basic") then
			Threads:Cancel("Auto Gifted Basic")
			stopMovement()
			Controls["Stop Everything"].Set(false)
			return
		end
	end, nil, nil, { Bee = true })
	Controls["Auto Mutations"] = hiveFolder.AddSwitch("Auto Mutations", function(enabled)
		local autoMutations
		if not enabled then
			if not Threads:Get("Auto Mutations") then
				return
			end
			Threads:Cancel("Auto Mutations")
			stopMovement()
			Controls["Stop Everything"].Set(false)
			return
		end
		if Threads:Get("Auto Mutations") then
			return
		end
		for _, amuletName in ipairs({ "Moon Amulet", "Star Amulet", "Royal Jelly", "Gifted Basic" }) do
			if Threads:Get("Auto " .. amuletName) then
				Gui.Notify("Warning", "Auto " .. amuletName .. " is still running")
				autoMutations = Controls["Auto Mutations"]
				autoMutations.Set(false)
				return
			end
		end
		Threads:Add("Auto Mutations", rollMutations)
		Controls["Stop Everything"].Set(true)
	end, nil, nil, { Bee = true })
	local bitterberryFeedAmountSlider = nil
	local beeTypesDropdown = nil
	hiveFolder.AddSwitch("Feed Neonberry", nil, "hive", "neonberry")
	hiveFolder.AddDropdown("Feed Type", { "Bitterberry", "Royal Jelly" }, nil, function(choice)
		if beeTypesDropdown and choice == "Royal Jelly" then
			beeTypesDropdown.SetVisible(true)
			bitterberryFeedAmountSlider.SetVisible(false)
		elseif beeTypesDropdown then
			beeTypesDropdown.SetVisible(false)
			bitterberryFeedAmountSlider.SetVisible(true)
		end
	end, "hive", "feedtype")
	bitterberryFeedAmountSlider = hiveFolder.AddSlider("Bitterberry Feed Amount", nil, 1, 200, "hive", "amount", { Left = true })
	beeTypesDropdown = hiveFolder.AddDropdown("Bee Types", options2, nil, nil, "hive", "beetypes", { Multiple = true })
	;(if hive.feedtype == "Royal Jelly" then bitterberryFeedAmountSlider.SetVisible else beeTypesDropdown.SetVisible)(false)
	hiveFolder.AddModal("Configure Mutations", {
		"AbilityRate",
		"AttackAdd",
		"AttackMul",
		"ConvRateAdd",
		"ConvRateMul",
		"CriticalChance",
		"Energy",
		"GatherAdd",
		"GatherMul",
		"InstantConversion",
		"Movespeed",
	}, 135, "Mutations", {
		AbilityRate = { "+% Bee Ability Rate", 0.01, 0.05 },
		AttackAdd = { "+ Attack", 1, 2 },
		AttackMul = { "+% Attack", 0.05, 0.2 },
		ConvRateAdd = { "+ Convert Amount", 20, 80 },
		ConvRateMul = { "+% Convert Amount", 0.1, 0.3 },
		CriticalChance = { "+% Critical Chance", 0.01, 0.03 },
		Energy = { "+% Energy", 0.1, 0.4 },
		GatherAdd = { "+ Gather Amount", 2, 10 },
		GatherMul = { "+% Gather Amount", 0.1, 0.3 },
		InstantConversion = { "+% Instant Conversion", 0.08, 0.2 },
		Movespeed = { "+ Movespeed", 2, 6 },
	})
end
