-- Made by Sanch3zss

do
	if not isfolder("prizm") then
		makefolder("prizm")
	end

	local function migrateLegacyFiles()
		if isfolder("atlas") and type(listfiles) == "function" then
			local ok, files = pcall(listfiles, "atlas")
			if ok and type(files) == "table" then
				for _, filePath in ipairs(files) do
					local normalized = string.gsub(filePath, "\\", "/")
					local fileName = string.match(normalized, "([^/]+)$")
					if fileName and string.find(fileName, "%.json$") and fileName ~= "default.json" then
						local dstPath = "prizm/" .. fileName
						if not isfile(dstPath) then
							local okRead, content = pcall(readfile, filePath)
							if okRead and type(content) == "string" and #content > 0 then
								pcall(writefile, dstPath, content)
							end
						end
					end
				end
			end
		end

		local legacyFiles = {
			{ old = "atlas-" .. LocalPlayer.Name .. ".json", new = "prizm-" .. LocalPlayer.Name .. ".json" },
			{ old = "atlascache-" .. LocalPlayer.Name .. ".json", new = "prizmcache-" .. LocalPlayer.Name .. ".json" },
			{ old = "atlasplanters-" .. LocalPlayer.Name .. ".json", new = "prizmplanters-" .. LocalPlayer.Name .. ".json" },
		}
		for _, entry in ipairs(legacyFiles) do
			if not isfile(entry.new) and isfile(entry.old) then
				local okRead, content = pcall(readfile, entry.old)
				if okRead and type(content) == "string" and #content > 0 then
					pcall(writefile, entry.new, content)
				end
			end
		end
	end

	migrateLegacyFiles()
	local allowed
	local count

	local function loadPlanterTimers()
		local ok, result = pcall(HttpService.JSONDecode, HttpService, readfile("prizmplanters-" .. LocalPlayer.Name .. ".json"))
		if ok then
			PlanterData.timers = result
		else
			warn(result)
			Gui.Notify("Timers Error", "Failed to load planter monthly timers")
		end
	end

	local function loadCache()
		local ok, result = pcall(HttpService.JSONDecode, HttpService, readfile("prizmcache-" .. LocalPlayer.Name .. ".json"))
		if ok then
			Cache = result
			Cache.WealthClock = nil
		else
			warn(result)
			Gui.Notify("Timers Error", "Failed to load timers")
		end
	end

	writefile("prizm/default.json", HttpService:JSONEncode(Settings))
	if isfile("prizm-" .. LocalPlayer.Name .. ".json") then
		local fileText = readfile("prizm-" .. LocalPlayer.Name .. ".json")
		if isfile("prizm/" .. fileText) then
			local ok, result = pcall(HttpService.JSONDecode, HttpService, readfile("prizm/" .. fileText))
			if ok then
				State.config = string.gsub(fileText, ".json", "")
				mergeConfig(Settings, result)
			else
				warn(result)
				Gui.Notify("Config Error", "Failed to load config")
			end
		end
	end
	local jump = false
	if State.config then
		if isfile("prizmcache-" .. LocalPlayer.Name .. ".json") then
			loadCache()
		end
		if isfile("prizmplanters-" .. LocalPlayer.Name .. ".json") then
			loadPlanterTimers()
		end
		count = 0
		allowed = not pcall(Game.SetupSecureCall) or not pcall(Game.Setup, Game)
	else
		State.config = "Preset 1"
		if isfile("prizm/Preset 1.json") then
			local ok, result = pcall(HttpService.JSONDecode, HttpService, readfile("prizm/Preset 1.json"))
			if ok then
				mergeConfig(Settings, result)
				if isfile("prizmcache-" .. LocalPlayer.Name .. ".json") then
					loadCache()
				end
				if isfile("prizmplanters-" .. LocalPlayer.Name .. ".json") then
					loadPlanterTimers()
				end
				count = 0
				allowed = not pcall(Game.SetupSecureCall) or not pcall(Game.Setup, Game)
			else
				warn(result)
				Gui.Notify("Config Error", "Failed to load config")
				if isfile("prizmcache-" .. LocalPlayer.Name .. ".json") then
					loadCache()
					if isfile("prizmplanters-" .. LocalPlayer.Name .. ".json") then
						loadPlanterTimers()
					end
					count = 0
					allowed = not pcall(Game.SetupSecureCall) or not pcall(Game.Setup, Game)
				else
					if isfile("prizmplanters-" .. LocalPlayer.Name .. ".json") then
						loadPlanterTimers()
						count = 0
						allowed = not pcall(Game.SetupSecureCall) or not pcall(Game.Setup, Game)
					else
						count = 0
						local ok = pcall(Game.SetupSecureCall)
						allowed = not ok
						if ok then
							allowed = not pcall(Game.Setup, Game)
						else
							if allowed then
								task.wait(0.1)
								count += 1
								if count < 5 then
									allowed = not pcall(Game.SetupSecureCall) or not pcall(Game.Setup, Game)
								else
									if count == 5 then
										return getService("StarterGui"):SetCore("SendNotification", { Title = "Warning", Text = "Your executor is not supported.", Duration = 10 })
									else
										jump = true
									end
								end
							else
								jump = true
							end
						end
					end
				end
			end
		else
			saveConfig()
			if isfile("prizmcache-" .. LocalPlayer.Name .. ".json") then
				loadCache()
			end
			if isfile("prizmplanters-" .. LocalPlayer.Name .. ".json") then
				loadPlanterTimers()
			end
			count = 0
			allowed = not pcall(Game.SetupSecureCall) or not pcall(Game.Setup, Game)
		end
	end
	if not jump then
		while allowed do
			task.wait(0.1)
			count += 1
			if count >= 5 then
				break
			end
			allowed = not pcall(Game.SetupSecureCall) or not pcall(Game.Setup, Game)
		end
		if count == 5 then
			return getService("StarterGui"):SetCore("SendNotification", { Title = "Warning", Text = "Your executor is not supported.", Duration = 10 })
		end
	end
	local packed = table.pack(os.time())
	table.pack(table.unpack(packed, 1, packed.n))
	if tonumber(tostring(table.unpack(packed, 1, packed.n))) ~= os.time() or os.time() ~= os.time() or os.time() < 1.7e9
		or os.time() > 2e9 then
		LocalPlayer:Kick("This version of the script is outdated")
		task.wait(2)
		LPH_CRASH()
		nextMoveTime = nil
		handlePlanters = nil
		useBlender = nil
		shouldConvert = nil
		farmPuffshrooms = nil
		doStickBug = nil
		farmSprouts = nil
		killCommando = nil
		killBosses = nil
		doRoboChallenge = nil
		doRoboParty = nil
		deepCopy = nil
		dumpTable = nil
		Gui = nil
		mainWindow = nil
		fieldPart = nil
		fieldCenter = nil
		fieldName = nil
		fieldSize = nil
		Objects = nil
		isMobReady = nil
		navPoints = nil
		cannonLinks = nil
		jumpLinks = nil
		SpecialMoves = nil
		useCannon = nil
		tweenTo = nil
		Buffs = nil
		useFieldBoosters = nil
		navLinks = nil
		mergeConfig = nil
		Settings = nil
		Cache = nil
		State = nil
		threadCount = nil
		secureCall = nil
		Progression = nil
		Quests = nil
		Console = nil
		Spawners = nil
		Game = nil
		ToyUser = nil
		Inventory = nil
		while true do
		end
	end
	while true do
		local stats = Game:Cache()
		local userId = stats.UserId
		local loadTime = stats.LoadTime
		if userId and (tonumber(tostring(userId)) == userId and userId > 0 and loadTime) then
			local packed = table.pack(tostring(loadTime))
			table.pack(table.unpack(packed, 1, packed.n))
			if tonumber(table.unpack(packed, 1, packed.n)) == loadTime and loadTime >= 1.7e9 and loadTime <= 2e9
				and not isfunctionhooked(os.time) and not isfunctionhooked(os.date) and not isfunctionhooked(Game.ClientStatCache.Get) then
				if not Cache.Materials then
					Cache.Materials = {}
				end
				if not State.beesmas then
					Settings.autoquest.beebear = false
					Settings.autoquest.gummybear = false
					Settings.autoquest.stickbug = false
					Settings.autoquest.xmas = false
					Settings.beesmas = {}
					saveConfig()
				end
				_G.loading = nil
				setupHive()
				if not Settings then
					return
				end
				break
			end
		end
		return
	end
	updateFields()
end
homeFolder.Toggle(true)
