do
	local combat = Controls.combat
	local combatFolder = combat.AddFolder("Combat")
	local bossTimersFolder = combat.AddFolder("Boss Timers", true)
	local bossesFolder = combat.AddFolder("Bosses")
	local monstersFolder = combat.AddFolder("Monsters")
	local viciousBeeFolder = combat.AddFolder("Vicious Bee")
	local windyBeeFolder = combat.AddFolder("Windy Bee", true)
	local coconutCrabFolder = combat.AddFolder("Coconut Crab")
	local mondoChickFolder = combat.AddFolder("Mondo Chick")
	local antChallengeFolder = combat.AddFolder("Ant Challenge", true)
	local stumpSnailFolder = combat.AddFolder("Stump Snail", true)
	local commandoChickFolder = combat.AddFolder("Commando Chick", true)
	local combat2 = Settings.combat
	Controls["Auto Demon Mask"] = combatFolder.AddSwitch("Auto Demon Mask", nil, "combat", "demonmask", { Tween = true, Tooltip = "Default mask is located in\nconvert settings" })
	local addDropdown = combatFolder.AddDropdown
	addDropdown("Demon Mask Whitelist", {
		[1] = "Ant Challenge",
		[2] = "Coconut Crab",
		[3] = "Commando Chick",
		[4] = "King Beetle",
		[5] = "Mondo Chick",
		[6] = "Robo Party",
		[7] = "Snowbear",
		[8] = "Stick Bug",
		[9] = "Stump Snail",
		[10] = "Tunnel Bear",
	}, nil, nil, "combat", "dmwhitelist", { Multiple = true })
	combatFolder.AddSwitch("Auto Stingers", nil, "combat", "stingers")
	combatFolder.AddDropdown("Stingers Whitelist", {
		"Ant Challenge",
		"Coconut Crab",
		"Commando Chick",
		"Mondo Chick",
		"Robo Party",
		"Snowbear",
		"Stick Bug",
		"Stump Snail",
	}, nil, nil, "combat", "wlstingers", { Multiple = true })
	combatFolder.AddSwitch("Auto Star Saw", nil, "combat", "starsaw")
	combatFolder.AddDropdown("Star Saw Whitelist", {
		"Ant Challenge",
		"Coconut Crab",
		"Commando Chick",
		"Mondo Chick",
		"Robo Party",
		"Snowbear",
		"Stick Bug",
		"Stump Snail",
	}, nil, nil, "combat", "wlstarsaw", { Multiple = true })
	combatFolder.Toggle(true)
	local bossTimers = {
		{ name = "Commando Chick", spawner = "Commando Chick" },
		{ name = "Coconut Crab", spawner = "CoconutCrab" },
		{ name = "Tunnel Bear", spawner = "TunnelBear" },
		{ name = "King Beetle", spawner = "King Beetle Cave" },
		{ name = "Stump Snail", spawner = "StumpSnail" },
	}
	for _, boss in ipairs(bossTimers) do
		boss.label = bossTimersFolder.AddLabel(boss.name .. ": 0?")
	end
	bossTimersFolder.Toggle(true, true)
	Threads:Add("Boss Stats", function()
		task.wait(5)
		while task.wait(1) do
			for _, boss in ipairs(bossTimers) do
				local spawner = Spawners[boss.spawner]
				if spawner then
					Gui.SetText(boss.label, boss.name .. ": " .. (isMobReady(spawner, true) or "Ready"))
				end
			end
		end
	end)
	bossesFolder.AddSwitch("Wait For Baby Love", nil, "combat", "babylove")
	bossesFolder.AddSwitch("Auto Kill Tunnel Bear", nil, "combat", "killtunnelbear")
	bossesFolder.AddSwitch("Auto Kill King Beetle", nil, "combat", "killkingbeetle")
	bossesFolder.AddSwitch("Auto King Beetle Amulet", nil, "amulet", "kb")
	bossesFolder.AddSwitch("Auto Keep Old", nil, "amulet", "kb2")
	bossesFolder.AddAmuletModal("King Beetle Amulet", "kb", true)
	monstersFolder.AddSwitch("Auto Avoid Mobs", nil, "combat", "avoidmobs")
	monstersFolder.AddSwitch("Auto Kill Aphid", nil, "combat", "killAphid")
	monstersFolder.AddSwitch("Auto Kill Ladybug", nil, "combat", "killLadybug")
	monstersFolder.AddSwitch("Auto Kill Rhino Beetle", nil, "combat", "killRhinoBeetle")
	monstersFolder.AddSwitch("Auto Kill Spider", nil, "combat", "killSpider")
	monstersFolder.AddSwitch("Auto Kill Mantis", nil, "combat", "killMantis")
	monstersFolder.AddSwitch("Auto Kill Scorpion", nil, "combat", "killScorpion")
	monstersFolder.AddSwitch("Auto Kill Werewolf", nil, "combat", "killWerewolf")
	viciousBeeFolder.AddSwitch("Auto Kill Vicious Bee", nil, "combat", "killvicious")
	viciousBeeFolder.AddSwitch("Gifted Vicious Only", nil, "combat", "giftedvicious")
	viciousBeeFolder.AddSlider("Min Level", nil, 1, 12, "combat", "viciousmin", { Left = true })
	viciousBeeFolder.AddSlider("Max Level", nil, 1, 12, "combat", "viciousmax", { Left = true })
	windyBeeFolder.AddSwitch("Auto Kill Windy Bee", function(enabled)
		trackNpcBees(enabled)
		trackClouds(enabled)
		if not enabled then
			Threads:Cancel("windyfield")
		end
	end, "combat", "killwindy")
	Controls["Auto Donate Cloud Vials"] = windyBeeFolder.AddSwitch("Auto Donate Cloud Vials", nil, "combat", "donatevials", { Tooltip = "Auto toys also needs to be enabled" })
	windyBeeFolder.AddSlider("Min Level", nil, 1, 25, "combat", "windymin", { Left = true })
	windyBeeFolder.AddSlider("Max Level", nil, 1, 25, "combat", "windymax", { Left = true })
	Controls["Auto Coconut Crab"] = coconutCrabFolder.AddSwitch("Auto Kill Coconut Crab", nil, "combat", "killcrab")
	local entryNames = { "Walk", "Tween" }
	local crabmethod = combat2.crabmethod
	local crabMethodDropdown = nil
	crabMethodDropdown = coconutCrabFolder.AddDropdown("Kill Method", entryNames, nil, function(choice)
		if choice == "Tween" and Settings.vars.movement == "Walk" then
			Gui.Notify("Coconut Crab", "Tween kill method requires\ntween movement")
			crabMethodDropdown.Set("Walk")
		else
			combat2.crabmethod = choice
			saveConfig()
		end
	end)
	crabMethodDropdown.Set(crabmethod)
	coconutCrabFolder.AddSwitch("Auto Oil", nil, "combat", "craboil")
	mondoChickFolder.AddSwitch("Auto Kill Mondo Chick", nil, "combat", "killmondochick")
	mondoChickFolder.AddSwitch("Collect Mondo Chick Loot", nil, "combat", "lootmondo")
	mondoChickFolder.AddSlider("Time To Kill Mondo Chick At (minutes)", nil, 1, 15, "combat", "mondochicktime", { Left = true })
	mondoChickFolder.AddSwitch("Prepare To Kill Mondo Chick", nil, "combat", "mondoprep")
	mondoChickFolder.AddSlider("Time Before Spawning (seconds)", nil, 1, 60, "combat", "mondopreptime", { Left = true })
	antChallengeFolder.AddLabel("Fire cannot be dodged if hide flowers is enabled")
	antChallengeFolder.AddSwitch("Auto Ant Challenge", nil, "ant", "enabled")
	antChallengeFolder.AddSwitch("Auto Buy Ant Pass", nil, "ant", "antpass")
	antChallengeFolder.AddSwitch("Auto Ant Amulet", nil, "amulet", "ant")
	antChallengeFolder.AddSwitch("Auto Keep Old", nil, "amulet", "ant2")
	antChallengeFolder.AddAmuletModal("Ant Amulet", "ant")
	commandoChickFolder.AddSwitch("Auto Kill Commando Chick", nil, "combat", "killcommando", { Tween = true })
	commandoChickFolder.AddDropdown("Kill Method", { "Walk", "Tween" }, nil, nil, "combat", "commandomethod")
	commandoChickFolder.AddSwitch("Respawn When Shell", nil, "combat", "commandoshell")
	commandoChickFolder.AddSwitch("Help Alt", nil, "combat", "commandohelp")
	stumpSnailFolder.AddSwitch("Train Stump Snail", nil, "combat", "snail")
	stumpSnailFolder.AddSwitch("Auto Shell Amulet", nil, "amulet", "snail")
	stumpSnailFolder.AddSwitch("Auto Keep Old", nil, "amulet", "snail2")
	stumpSnailFolder.AddAmuletModal("Shell Amulet", "snail")
	local stickBugChallengeFolder = combat.AddFolder("Stick Bug Challenge", true)
	Controls["Auto Stick Bug"] = stickBugChallengeFolder.AddSwitch("Auto Stick Bug", nil, "stickbug", "enabled", { Tween = true })
	stickBugChallengeFolder.AddSwitch("Tween In Circle", nil, "stickbug", "circle", { Tooltip = "This is to avoid sticknymphs launching\nup and killing you" })
	stickBugChallengeFolder.AddSwitch("Destroy Totems", nil, "stickbug", "totem")
	stickBugChallengeFolder.AddSwitch("Collect Loot", nil, "stickbug", "loot")
	stickBugChallengeFolder.AddSwitch("Auto Spawn", nil, "stickbug", "spawn")
	stickBugChallengeFolder.AddSwitch("Use Tickets", nil, "stickbug", "tickets")
	stickBugChallengeFolder.AddSwitch("Maintain Nymph Blessing", nil, "stickbug", "maintain")
	stickBugChallengeFolder.AddSwitch("Auto Stick Bug Amulet", nil, "amulet", "sb")
	stickBugChallengeFolder.AddSwitch("Auto Keep Old", nil, "amulet", "sb2")
	stickBugChallengeFolder.AddAmuletModal("Stick Bug Amulet", "sb")
	if State.beesmas then
		local beesmasFolder = combat.AddFolder("Beesmas", true)
		Controls["Auto Snowbear"] = beesmasFolder.AddSwitch("Auto Snowbear", nil, "beesmas", "snowbear")
		Controls["Auto Robo Party"] = beesmasFolder.AddSwitch("Auto Robo Party", function(enabled)
			trackRoboMobs(enabled)
		end, "beesmas", "roboparty")
		beesmasFolder.AddSwitch("Auto Spawn Robo Party", nil, "beesmas", "partyspawn")
		beesmasFolder.AddDropdown("Mobs To Kill", { "Party Cogmower", "Party Cogturret", "Party Mechsquito", "Party Mega Mechsquito" }, nil, nil, "beesmas", "partymobsbl2", { Multiple = true, Blacklist = true })
	end
end
