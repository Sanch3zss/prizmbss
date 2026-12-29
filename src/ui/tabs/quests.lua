do
	local quests = Controls.quests
	local questsFolder = quests.AddFolder("Quests")
	local questSettingsFolder = quests.AddFolder("Quest Settings", true)
	local mainQuestTogglesFolder = quests.AddFolder("Main Quest Toggles")
	local repeatableQuestTogglesFolder = quests.AddFolder("Repeatable Quest Toggles")
	local feedSettingsFolder = quests.AddFolder("Feed Settings", true)
	questsFolder.AddSwitch("Auto Quest", nil, "autoquest", "enabled")
	local bearNames = {
		"Bee Bear", "Black Bear", "Brown Bear", "Bucko Bee", "Dapper Bear", "Honey Bee", "Mother Bear", "Onett",
		"Panda Bear", "Polar Bear", "Riley Bee", "Science Bear", "Spirit Bear",
	}
	if not State.beesmas then
		table.remove(bearNames, 1)
	end
	questsFolder.AddDropdown("Auto Claim Quests", bearNames, nil, nil, "autoquest", "claim2", { Multiple = true })
	questsFolder.Toggle(true)
	Controls.bestbluefield = questSettingsFolder.AddDropdown("Best Blue Field", State.bluefields, true, nil, "autoquest", "bestbluefield", { Field = true, Width = 250 })
	Controls.bestredfield = questSettingsFolder.AddDropdown("Best Red Field", State.redfields, true, nil, "autoquest", "bestredfield", { Field = true, Width = 250 })
	Controls.bestwhitefield = questSettingsFolder.AddDropdown("Best White Field", State.whitefields, true, nil, "autoquest", "bestwhitefield", { Field = true, Width = 250 })
	questSettingsFolder.AddDropdown("Goo Method", { "Passive", "Gumdrops" }, nil, nil, "autoquest", "goomethod")
	if State.beesmas then
		questSettingsFolder.AddSwitch("Do Xmas Quests", nil, "autoquest", "xmas")
	end
	questSettingsFolder.AddSwitch("Farm Pollen", nil, "autoquest", "pollen")
	questSettingsFolder.AddSwitch("Farm Goo", nil, "autoquest", "goo")
	questSettingsFolder.AddSwitch("Farm Mobs", nil, "autoquest", "mobs")
	Controls["Farm Ants"] = questSettingsFolder.AddSwitch("Farm Ants", function(enabled)
		trackFlowers(enabled)
	end, "autoquest", "ants")
	questSettingsFolder.AddSwitch("Farm Rage Tokens", nil, "autoquest", "ragetokens")
	questSettingsFolder.AddSwitch("Farm Puffshrooms", nil, "autoquest", "puffshrooms")
	questSettingsFolder.AddSwitch("Farm Blooms", nil, "autoquest", "blooms")
	questSettingsFolder.AddSwitch("Do Duped Tokens", function(enabled)
		trackDupedTokens(enabled)
		trackAlerts(enabled)
	end, "autoquest", "dupedtokens")
	questSettingsFolder.AddSwitch("Do Wind Shrine", nil, "autoquest", "windshrine")
	questSettingsFolder.AddSwitch("Do Memory Match", nil, "autoquest", "memorymatch")
	questSettingsFolder.AddSwitch("Share Jelly Beans", nil, "autoquest", "sharebeans")
	questSettingsFolder.AddSwitch("Craft Items", nil, "autoquest", "craft")
	questSettingsFolder.AddSwitch("Catch Coconuts", nil, "autoquest", "coconuts")
	questSettingsFolder.AddSwitch("Use Coconuts To Catch", nil, "autoquest", "usecoconuts", { Tooltip = "Spends coconuts from your inventory" })
	questSettingsFolder.AddSwitch("Catch Mythic Meteors", nil, "autoquest", "meteors")
	questSettingsFolder.AddSwitch("Pop Bubbles", nil, "autoquest", "bubbles")
	questSettingsFolder.AddSwitch("Convert At Hive", nil, "autoquest", "hiveconvert", { Tooltip = "No instant converters while a quest\nneeds pollen converted at the hive" })
	questSettingsFolder.AddSwitch("Use Toys", nil, "autoquest", "toys")
	questSettingsFolder.AddSwitch("Use Tools", nil, "autoquest", "tools")
	Controls["Auto Quest Planters"] = questSettingsFolder.AddSwitch("Plant Planters", nil, "autoquest", "planters")
	questSettingsFolder.AddDropdown("Allowed Planters", {
		"Paper Planter",
		"Plastic Planter",
		"Candy Planter",
		"Red Clay Planter",
		"Blue Clay Planter",
		"Tacky Planter",
		"Pesticide Planter",
		"Petal Planter",
		"Heat-Treated Planter",
		"Hydroponic Planter",
		"The Planter Of Plenty",
	}, nil, nil, "autoquest", "allowedplanters", { Planter = true, Multiple = true, Width = 250 })
	questSettingsFolder.Toggle(true, true)
	if State.beesmas then
		mainQuestTogglesFolder.AddSwitch("Auto Bee Bear", nil, "autoquest", "beebear")
		mainQuestTogglesFolder.AddSwitch("Auto Gummy Bear", nil, "autoquest", "gummybear")
		mainQuestTogglesFolder.AddSwitch("Auto Stick Bug", nil, "autoquest", "stickbug", { Tween = true })
	end
	for _, entry in ipairs({
		{ "Auto Black Bear", "blackbear" },
		{ "Auto Mother Bear", "motherbear" },
		{ "Auto Panda Bear", "pandabear" },
		{ "Auto Science Bear", "sciencebear" },
		{ "Auto Dapper Bear", "dapperbear" },
		{ "Auto Onett", "onett" },
		{ "Auto Spirit Bear", "spiritbear" },
	}) do
		mainQuestTogglesFolder.AddSwitch(entry[1], nil, "autoquest", entry[2])
	end
	mainQuestTogglesFolder.Toggle(true, true)
	for _, entry in ipairs({
		{ "Auto Black Bear", "blackbear2" },
		{ "Auto Brown Bear", "brownbear" },
		{ "Auto Bucko Bee", "buckobee" },
		{ "Auto Riley Bee", "rileybee" },
		{ "Auto Honey Bee", "honeybee" },
		{ "Auto Polar Bear", "polarbear" },
		{ "Auto Sticker-Seeker", "stickerseeker" },
	}) do
		repeatableQuestTogglesFolder.AddSwitch(entry[1], nil, "autoquest", entry[2])
	end
	repeatableQuestTogglesFolder.Toggle(true, true)
	feedSettingsFolder.AddSwitch("Feed Bees", nil, "autoquest", "feedbees")
	feedSettingsFolder.AddSwitch("Level Up Bees", nil, "autoquest", "levelbees")
	feedSettingsFolder.AddSwitch("Purchase Treats To Level Up", nil, "autoquest", "treats")
	feedSettingsFolder.AddSwitch("Use Royal Jelly", nil, "autoquest", "rj")
	feedSettingsFolder.AddDropdown("Allowed Bees To RJ", {
		"BasicBee",
		"BomberBee",
		"BraveBee",
		"BumbleBee",
		"CoolBee",
		"HastyBee",
		"LookerBee",
		"RadBee",
		"RascalBee",
		"StubbornBee",
	}, nil, nil, "autoquest", "rjbl", { Multiple = true, Blacklist = true })
	feedSettingsFolder.Toggle(true, true)
end
