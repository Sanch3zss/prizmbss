do
	local roboBearChallengeFolder = Controls.rbc.AddFolder("Robo Bear Challenge")
	local questSettingsFolder = Controls.rbc.AddFolder("Quest Settings", true)
	local upgradeSettingsFolder = Controls.rbc.AddFolder("Upgrade Settings", true)
	local equipmentSettingsFolder = Controls.rbc.AddFolder("Equipment Settings", true)
	local amuletSettingsFolder = Controls.rbc.AddFolder("Amulet Settings", true)
	Controls["Auto RBC"] = roboBearChallengeFolder.AddSwitch("Auto RBC", function(enabled)
		trackRoboMobs(enabled)
	end, "rbc", "enabled")
	roboBearChallengeFolder.AddDropdown("Preset", { "Blue", "Red", "White" }, nil, nil, "rbc", "preset")
	if not Settings.rbc.buydrives then
		Settings.rbc.buydrives = { Blue = true, Red = true, White = true, Glitched = true }
	end
	roboBearChallengeFolder.AddDropdown("Drives To Buy", { "Blue", "Red", "White", "Glitched" }, nil, nil, "rbc", "buydrives", { Multiple = true })
	if not Settings.rbc.usedrives then
		Settings.rbc.usedrives = { Blue = true, Red = true, White = true, Glitched = true }
	end
	roboBearChallengeFolder.AddDropdown("Drives To Use", { "Blue", "Red", "White", "Glitched" }, nil, nil, "rbc", "usedrives", { Multiple = true })
	roboBearChallengeFolder.AddSwitch("Quit After Round", nil, "rbc", "stoproundend")
	roboBearChallengeFolder.AddSwitch("Disable RBC After Round", nil, "rbc", "disableroundend", { Tooltip = "This is useful for when you want to do\nthe next round manually" })
	roboBearChallengeFolder.AddSlider("Maximum Round", nil, 4, 25, "rbc", "maxround", { Left = true })
	roboBearChallengeFolder.AddSwitch("Auto Buy Robo Pass", nil, "rbc", "buypass")
	roboBearChallengeFolder.AddSlider("Purchase Cooldown (mins)", nil, 0, 120, "rbc", "passcooldown", { Left = true })
	roboBearChallengeFolder.AddSwitch("Maintain 10x Precision", nil, "rbc", "precise")
	roboBearChallengeFolder.AddSlider("Minimum Round", nil, 1, 15, "rbc", "precisemin", { Left = true })
	roboBearChallengeFolder.AddSwitch("Reroll Bees For Digital", nil, "rbc", "rerollbees")
	roboBearChallengeFolder.AddSlider("Maximum Rerolls", nil, 0, 5, "rbc", "rerollbeesmax", { Left = true })
	roboBearChallengeFolder.AddSwitch("Kill Gold Cogmowers", nil, "rbc", "goldcogmowers")
	roboBearChallengeFolder.AddSwitch("Track Mobs", function(enabled)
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
				Gui.Notify("Track Mobs", "Failed to hook function:\n" .. tostring(packed[2]))
			end
		end
	end, "rbc", "trackmobs", {
		Hook = true,
		Tooltip = [[This tracks where the starting and endingpositions of mobs are using remotes formore accurate dodging]],
	})
	Controls["Auto Use Materials"] = roboBearChallengeFolder.AddSwitch("Auto Use Materials", nil, "rbc", "materialsenabled")
	local addModal = roboBearChallengeFolder.AddModal
	addModal("Configure Materials", {
		[1] = "Gumdrops",
		[2] = "Stinger",
		[3] = "Enzymes",
		[4] = "Glue",
		[5] = "Oil",
		[6] = "Snowflake",
		[7] = "Blue Extract",
		[8] = "Red Extract",
		[9] = "Jelly Beans",
		[10] = "Tropical Drink",
		[11] = "Purple Potion",
		[12] = "Super Smoothie",
	}, 135, "RBC Materials")
	roboBearChallengeFolder.Toggle(true)
	questSettingsFolder.AddDropdown("Best Blue Field", State.bluefields, true, nil, "rbc", "bestbluefield", { Field = true, Width = 250 })
	questSettingsFolder.AddDropdown("Best Red Field", State.redfields, true, nil, "rbc", "bestredfield", { Field = true, Width = 250 })
	questSettingsFolder.AddDropdown("Best White Field", State.whitefields, true, nil, "rbc", "bestwhitefield", { Field = true, Width = 250 })
	questSettingsFolder.AddDropdown("Goo Method", { "Passive", "Gumdrops" }, nil, nil, "rbc", "goomethod")
	questSettingsFolder.AddSwitch("Auto Homepage", nil, "rbc", "homepage")
	questSettingsFolder.AddSlider("Minimum Level", nil, 1, 10, "rbc", "homepagemin", { Left = true })
	questSettingsFolder.AddSwitch("Choose Highest Cog Quest", nil, "rbc", "highestcog")
	questSettingsFolder.AddSwitch("Allow Convert For Cogs", nil, "rbc", "cogconvert")
	questSettingsFolder.AddSlider("Maximum Round For Cog Quest", nil, 1, 15, "rbc", "highestcogmax", { Left = true })
	questSettingsFolder.AddSwitch("Reroll If Hive Color Not Met", nil, "rbc", "rerollquests")
	questSettingsFolder.AddSlider("Minimum Round For Reroll", nil, 4, 25, "rbc", "rerollmin", { Left = true })
	questSettingsFolder.Toggle(true, true)
	upgradeSettingsFolder.AddSwitch("Buy Cog Upgrades", nil, "rbc", "cogupgrades")
	Controls["Auto Buy Upgrades"] = upgradeSettingsFolder.AddSwitch("Auto Buy Upgrades", nil, "rbc", "upgradesenabled")
	upgradeSettingsFolder.AddSwitch("Reroll After Buying", nil, "rbc", "rerollupgrades")
	upgradeSettingsFolder.AddSlider("Maximum Rerolls", nil, 0, 5, "rbc", "rerollupgmax", { Left = true })
	upgradeSettingsFolder.AddModal("Configure Upgrades", {
		"Botnet", "Credit", "Defragment", "Homepage", "Iterate", "Overfit: Blue", "Overfit: Red", "Overfit: White",
		"Sharpen", "APM", "Blue Screen", "Commit", "Crypto", "Dynamo", "Equalize", "Expansion", "GPU", "Multithread",
		"Nullify", "Outsource", "RAM", "Router", "Saturate", "SSD: Blue", "SSD: Red", "SSD: White", "Subscribe",
		"Virus", "VPN", "Bandwidth", "Base-15", "beeBay", "Client-Side", "Demarcate", "F5", "Fission", "FOV", "Furnace",
		"HDD", "Inject", "Invert", "Malware", "Network", "NFT", "Normalize", "Pop-Up", "Proxy", "Refactor",
		"Respec: Blue", "Respec: Red", "Respec: White", "RGB", "Synchronize", "Torrent", "Trojan", "Virtual Pet",
		"White Noise", "Bluetooth", "Bruteforce", "Codec", "Corrupt", "Fluid Simulation", "Optimize", "Overclock",
		"Pseudo-RNG", "Reboot", "Stack Overflow", "The Cloud", "Wifi",
	}, 135, "RBC Upgrades")
	upgradeSettingsFolder.Toggle(true, true)
	Controls["Auto RBC Mask"] = equipmentSettingsFolder.AddSwitch("Auto Equip Mask", nil, "rbc", "mask")
	equipmentSettingsFolder.AddSlider("Minimum Round", nil, 4, 25, "rbc", "maskround", { Left = true })
	local maskNames = { "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" }
	local entryNames = { "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" }
	equipmentSettingsFolder.AddDropdown("Best Blue Mask", maskNames, nil, nil, "rbc", "bluemask", { Width = 250 })
	equipmentSettingsFolder.AddDropdown("Best Red Mask", maskNames, nil, nil, "rbc", "redmask", { Width = 250 })
	equipmentSettingsFolder.AddDropdown("Best White Mask", maskNames, nil, nil, "rbc", "whitemask", { Width = 250 })
	Controls["Auto RBC Tool"] = equipmentSettingsFolder.AddSwitch("Auto Equip Tool", nil, "rbc", "tool")
	equipmentSettingsFolder.AddSlider("Minimum Round", nil, 4, 25, "rbc", "toolround", { Left = true })
	equipmentSettingsFolder.AddDropdown("Best Blue Tool", entryNames, nil, nil, "rbc", "bluetool", { Width = 250 })
	equipmentSettingsFolder.AddDropdown("Best Red Tool", entryNames, nil, nil, "rbc", "redtool", { Width = 250 })
	equipmentSettingsFolder.AddDropdown("Best White Tool", entryNames, nil, nil, "rbc", "whitetool", { Width = 250 })
	equipmentSettingsFolder.Toggle(true, true)
	amuletSettingsFolder.AddSwitch("Auto Cog Amulet", nil, "amulet", "rbc")
	amuletSettingsFolder.AddSwitch("Auto Keep Old", nil, "amulet", "rbc2")
	amuletSettingsFolder.AddAmuletModal("Cog Amulet", "rbc")
	amuletSettingsFolder.Toggle(true, true)
end
