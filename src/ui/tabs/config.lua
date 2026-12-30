do
	local config = Controls.config
	local lookFolder = config.AddFolder("Appearance and language")
	lookFolder.AddSegments("segments", "Language", { "English", "Russian" }, Gui.ChangeLanguage, "misc", "language")
	lookFolder.AddSegments("segments", "Theme", { "Auto", "Light", "Dark" }, Gui.ChangeLook, "look", "theme")
	lookFolder.AddSegments("color", "Accent colour", nil, Gui.ChangeLook, "look", "accent")
	lookFolder.AddSegments("segments", "Menu size", { "70%", "80%", "90%", "100%", "115%" }, Gui.ChangeSize, "look", "size")
	lookFolder.AddSwitch("Animations", nil, "look", "animations")
	local movementFolder = config.AddFolder("Movement")
	local settingsFolder = config.AddFolder("Settings", true)
	local useRedCannonSwitch = nil
	local useJumpShortcutsSwitch = nil
	local tweenSpeedSlider = nil
	local movementDropdown = movementFolder.AddDropdown("Movement", { "Tween", "Walk" }, nil, function(choice, previous)
		if useRedCannonSwitch then
			if previous ~= choice and Threads:Get("Autofarm") then
				Threads:Cancel("Autofarm")
				stopMovement()
				if not State.stop and Settings.autofarm.enabled and not Threads:Get("Autofarm") then
					Threads:Add("Autofarm", startMainLoop)
				end
			end
			local beeGate15 = workspace.Gates:FindFirstChild("15 Bee Gate")
			if beeGate15 then
				beeGate15.Frame.CanCollide = false
			end
			local matches = choice == "Walk"
			useRedCannonSwitch.SetVisible(matches)
			useJumpShortcutsSwitch.SetVisible(matches)
			tweenSpeedSlider.SetVisible(not matches)
			movementFolder.Refresh()
			pcall(function()
				UserSettings().GameSettings.TouchCameraMovementMode = 1
			end)
			if choice == "Tween" then
				pcall(function()
					for _, child in ipairs(workspace.Decorations["Diamond Mask Hall"]:GetChildren()) do
						if child:FindFirstChild("TouchInterest") then
							child.CanTouch = false
						end
					end
					workspace.RetroEvent.RetroChallengePortal.Trigger.CanTouch = false
					workspace.Decorations["30BeeZone"].Pit.CanTouch = false
				end)
			elseif previous == "Tween" and choice == "Walk" then
				pcall(function()
					for _, child in ipairs(workspace.Decorations["Diamond Mask Hall"]:GetChildren()) do
						if child:FindFirstChild("TouchInterest") then
							child.CanTouch = true
						end
					end
					workspace.RetroEvent.RetroChallengePortal.Trigger.CanTouch = true
					workspace.Decorations["30BeeZone"].Pit.CanTouch = true
				end)
			end
		end
	end, "vars", "movement", { Width = 250 })
	movementFolder.AddLabel("Warning: Use Tween at your own risk")
	movementFolder.AddSwitch("Use Tween Only For Stick Bug", nil, "vars", "stickbugtween")
	if Settings.vars.movement == "Tween" then
		Settings.vars.cannon = false
		Settings.vars.jumpshortcuts = false
	end
	useRedCannonSwitch = movementFolder.AddSwitch("Use Red Cannon", function(enabled)
		enableCannonLinks(enabled)
	end, "vars", "cannon")
	useJumpShortcutsSwitch = movementFolder.AddSwitch("Use Jump Shortcuts", function(enabled)
		enableJumpLinks(enabled)
	end, "vars", "jumpshortcuts")
	Controls["Use Red Cannon"] = useRedCannonSwitch
	local speedSlider = nil
	local maximumSlider = nil
	local multiplierSlider = nil
	if Settings.vars.tweenspeed > 12 and _G.unlocktween ~= true then
		Settings.vars.tweenspeed = 12
	end
	movementFolder.AddSwitch("Enable Walk Speed", function(enabled)
		if not enabled then
			Threads:Cancel("walkspeed")
			return
		end
		Threads:Add("walkspeed", function()
			while task.wait(0.1) do
				if not State.slowuntil or State.slowuntil < os.clock() then
					applyWalkSpeed()
				end
			end
		end)
	end, "vars", "walkspeedenabled")
	local dynamicWalkSpeedSwitch = movementFolder.AddSwitch("Dynamic Walk Speed", function(enabled)
		if speedSlider then
			speedSlider.SetVisible(not enabled)
			maximumSlider.SetVisible(enabled)
			multiplierSlider.SetVisible(enabled)
			movementFolder.Refresh()
		end
	end, "vars", "walkdynamic")
	movementFolder.AddLabel("Dynamic speed is recommended instead of the regular one")
	speedSlider = movementFolder.AddSlider("Walk Speed", nil, 30, 49, "vars", "walkspeed", { Left = true })
	maximumSlider = movementFolder.AddSlider("Maximum Walk Speed", nil, 30, 70, "vars", "walkspeedmax", { Left = true })
	multiplierSlider = movementFolder.AddSlider("Walk Speed Multiplier", nil, 1, 1.2, "vars", "walkspeed2", { Left = true, Decimal = true })
	movementFolder.AddSlider("Travel Speed", nil, 30, 90, "vars", "travelspeed", { Left = true })
	movementFolder.AddLabel("Used when walking between places, not on the farming field")
	tweenSpeedSlider = movementFolder.AddSlider("Tween Speed", function()
		if Threads:Get("Autofarm") then
			Threads:Cancel("Autofarm")
			stopMovement()
			if not State.stop and Settings.autofarm.enabled and not Threads:Get("Autofarm") then
				Threads:Add("Autofarm", startMainLoop)
			end
		end
	end, 1, _G.unlocktween and 40 or 12, "vars", "tweenspeed", { Left = true })
	movementFolder.AddSwitch("Original Speed Near Tokens", nil, "vars", "tokenspeed")
	movementFolder.AddLabel("If your character is sliding or stuck on ledges change it")
	movementFolder.Toggle(true, true)
	dynamicWalkSpeedSwitch.Set(Settings.vars.walkdynamic)
	movementDropdown.Set(Settings.vars.movement)
	movementFolder.AddButton("Copy Discord", function()
		setclipboard("discord.gg/DH6BuW9W4x")
		Gui.Notify("Discord", "Copied the invite! (discord.gg/DH6BuW9W4x)")
	end, 96)
	movementFolder.Toggle(true)
	local text = State.config
	local startTime = nil
	local selectedConfigDropdown = settingsFolder.AddDropdown("Selected Config", nil, nil, function(E)
		text = E
	end)
	selectedConfigDropdown.SetValue(text)
	for _, file in ipairs(listfiles("prizm")) do
		local text = string.gsub(file, "\\", "/")
		if text ~= "prizm/default.json" and string.find(text, ".json") then
			local addConfig = selectedConfigDropdown.Add
			local text2 = string.gsub(string.gsub(text, "prizm/", ""), ".json", "")
			addConfig(text2)
		end
	end
	settingsFolder.AddTextBox("Autoload For Username", function(text2)
		if text2 == "" then
			Gui.Notify("Config", "Invalid username")
			return
		end
		writefile("prizm-" .. text2 .. ".json", text .. ".json")
		Gui.Notify("Config", "Set autoload for " .. text2 .. " to " .. text)
	end, nil, nil, { Clear = true, Size = 200 })
	settingsFolder.AddTextBox("Rename Config", function(text2)
		if text2 ~= "" then
			local lowerText = string.lower(text2)
			if text2 and lowerText ~= "default" then
				if string.len(text2) > 50 then
					Gui.Notify("Config", "Config name too long")
					return
				end
				if not isfile("prizm/" .. text .. ".json") then
					Gui.Notify("Config", "Config not found")
					return
				end
				flushConfig()
				selectedConfigDropdown.Remove(text)
				selectedConfigDropdown.Add(text2)
				writefile("prizm/" .. text2 .. ".json", readfile("prizm/" .. text .. ".json"))
				delfile("prizm/" .. text .. ".json")
				if State.config == text then
					State.config = text2
					writefile("prizm-" .. LocalPlayer.Name .. ".json", text2 .. ".json")
				end
				text = text2
				selectedConfigDropdown.SetValue(text2)
				Gui.Notify("Config", "Renamed config to " .. text2)
				return
			end
		end
		Gui.Notify("Config", "Invalid config name")
	end, nil, nil, { Clear = true, Size = 200 })
	settingsFolder.AddButton("Export Config To Clipboard", function()
		flushConfig()
		if not isfile("prizm/" .. text .. ".json") then
			Gui.Notify("Config", "Config not found")
			return
		end
		local ok, result = pcall(HttpService.JSONDecode, HttpService, readfile("prizm/" .. text .. ".json"))
		if not ok then
			warn(result)
			Gui.Notify("Config Error", "Failed to load config")
			return
		end
		result.webhook = {}
		result.detected = {}
		result.toys.stackselect = false
		result.toys.discardselect = false
		setclipboard(HttpService:JSONEncode(result))
		Gui.Notify("Config", "Exported config " .. text .. " to clipboard")
	end, 175)
	settingsFolder.AddButton("Delete Config", function()
		if not isfile("prizm/" .. text .. ".json") then
			Gui.Notify("Config", "Config not found")
			return
		end
		if State.config == text then
			Gui.Notify("Config", "Cannot delete currently loaded config")
			return
		end
		if startTime and os.clock() - startTime <= 5 then
			selectedConfigDropdown.Remove(text)
			selectedConfigDropdown.SetValue(State.config)
			delfile("prizm/" .. text .. ".json")
			Gui.Notify("Config", "Deleted config " .. text)
			return
		end
		startTime = os.clock()
		Gui.Notify("Config Warning", "Are you sure you want to delete\nconfig " .. text .. "?")
	end, 96)
	settingsFolder.AddButton("Load Config", function()
		if not isfile("prizm/" .. text .. ".json") then
			Gui.Notify("Config", "Config not found")
			return
		end
		writefile("prizm-" .. LocalPlayer.Name .. ".json", text .. ".json")
		task.wait(0.1)
		task.defer(State.reload)
	end, 86)
	settingsFolder.AddHorizontalAlignment(10)
	settingsFolder.AddDropdown("Create Config", { "Default", "Blue", "Red" }, nil, function(choice)
		local text = "Preset 1.json"
		while isfile("prizm/" .. text) do
			text = string.gsub(text, "%d", function(matched)
				return tonumber(matched) + 1
			end)
		end
		if choice == "Default" then
			writefile("prizm/" .. text, readfile("prizm/default.json"))
		elseif choice == "Blue" then
			writefile("prizm/" .. text, fetchAsset("configblue.json"))
		elseif choice == "Red" then
			writefile("prizm/" .. text, fetchAsset("configred.json"))
		end
		Gui.Notify("Config", "Created config " .. string.gsub(text, ".json", ""))
		local addConfig = selectedConfigDropdown.Add
		local text2 = string.gsub(text, ".json", "")
		addConfig(text2)
	end)
	settingsFolder.AddTextBox("Import Config", function(text)
		if text == "" or not string.find(text, "{") or not string.find(text, "}") then
			Gui.Notify("Config", "Invalid config data")
			return
		end
		local ok, result = pcall(HttpService.JSONDecode, HttpService, text)
		if not ok then
			warn(result)
			Gui.Notify("Config Error", "Failed to import config")
			return
		end
		local text2 = "Preset 1.json"
		while isfile("prizm/" .. text2) do
			text2 = string.gsub(text2, "%d", function(matched)
				return tonumber(matched) + 1
			end)
		end
		result.webhook = nil
		result.detected = nil
		if result.toys then
			result.toys.stackselect = nil
		end
		if result.toys then
			result.toys.discardselect = nil
		end
		local addConfig = selectedConfigDropdown.Add
		local text3 = string.gsub(text2, ".json", "")
		addConfig(text3)
		writefile("prizm/" .. text2, HttpService:JSONEncode(result))
		Gui.Notify("Config", "Imported config as " .. string.gsub(text2, ".json", ""))
	end, nil, nil, { Clear = true, Size = 200 })
	settingsFolder.Toggle(true, true)
end
