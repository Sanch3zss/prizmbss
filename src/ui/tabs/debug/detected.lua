local startTime2 = nil

local function glideTo(part, group)
	local startTime, done = os.clock()
	local root = getRoot()
	local humanoid = getHumanoid()
	for _, child in ipairs(root:GetChildren()) do
		if child.ClassName == "AlignPosition" or child.ClassName == "AlignOrientation" then
			child:Destroy()
		end
	end
	humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
	local alignPosition = create("AlignPosition", {
		Mode = Enum.PositionAlignmentMode.OneAttachment,
		Attachment0 = root.RootAttachment,
		Responsiveness = 200,
		MaxForce = math.huge,
		MaxVelocity = 300,
		Position = part.Position,
		Parent = root,
	})
	local alignOrientation = create("AlignOrientation", {
		Attachment0 = root.RootAttachment,
		Mode = Enum.OrientationAlignmentMode.OneAttachment,
		RigidityEnabled = true,
		CFrame = root.CFrame,
		Parent = root,
	})
	humanoid:ChangeState(Enum.HumanoidStateType.Physics)
	repeat
		if State.fasttween or not RunService.Heartbeat:Wait() then
			return
		end
		if not done and distanceTo(part.Position, true) < 4 then
			humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
			done = true
		end
	until part.Name ~= true and not part.Parent or part.Name == true and not Objects[group][part] or os.clock() - startTime > 5
	alignPosition:Destroy()
	alignOrientation:Destroy()
	Objects[group][part] = nil
end

detectedFeaturesFolder.AddSwitch("Run without autofarm", function(enabled)
	if not enabled then
		Threads:Cancel("fasttween")
		return
	end
	if State.stop or Threads:Get("fasttween") then
		return
	end
	Threads:Add("fasttween", function()
		while RunService.Heartbeat:Wait() do
			if not State.stop and not State.fasttween and not Settings.autofarm.enabled then
				if getHumanoid().Health == 0 then
					LocalPlayer.CharacterAdded:Wait()
					task.wait(1)
				end
				local field = fieldAt(getRoot().Position)
				local options = nil
				local done = nil
				if Settings.autofarm.farmcombococonuts then
					local comboamount = Settings.autofarm.comboamount
					local comboamount2 = Objects.comboamount
					local matches = comboamount == 0 or not comboamount2
					if not matches then
						local time = comboamount2.time
						matches = os.clock() - time > 30 or comboamount2.amount < comboamount
					end
					options = nil
					done = nil
					if matches then
						options = nil
						for combococonut in pairs(Objects.combococonuts) do
							if fieldAt(combococonut.Position) == field then
								local distance = distanceTo(combococonut.Position, true)
								if not options or distance < options.d then
									options = { d = distance, v = combococonut }
								end
							end
						end
						done = nil
						if options then
							local value = options.v
							if comboamount ~= 0 then
								local objects = Objects
								objects.comboamount = {
									time = os.clock(),
									amount = if value.Name == true then value.Points or tonumber(string.match(value.GuiAttach.Gui.TextLabel.Text, "%d+")) or 1 else tonumber(string.match(value.GuiAttach.Gui.TextLabel.Text, "%d+")) or 1,
								}
							end
							glideTo(value, "combococonuts")
							done = true
						elseif not done and Settings.detected.fastshowertween and Settings.autofarm.farmshowers then
							for shower in pairs(Objects.showers) do
								local start = shower.Name == true and shower.Start or shower.Transparency
								if (not options or start < options.t) and fieldAt(shower.Position) == field then
									options = { t = start, v = shower }
								end
							end
							if options then
								glideTo(options.v, "showers")
								done = true
							end
						end
					elseif not done and Settings.detected.fastshowertween and Settings.autofarm.farmshowers then
						for shower in pairs(Objects.showers) do
							local start = shower.Name == true and shower.Start or shower.Transparency
							if (not options or start < options.t) and fieldAt(shower.Position) == field then
								options = { t = start, v = shower }
							end
						end
						if options then
							glideTo(options.v, "showers")
							done = true
						end
					end
				elseif not done and Settings.detected.fastshowertween and Settings.autofarm.farmshowers then
					for shower in pairs(Objects.showers) do
						local start = shower.Name == true and shower.Start or shower.Transparency
						if (not options or start < options.t) and fieldAt(shower.Position) == field then
							options = { t = start, v = shower }
						end
					end
					if options then
						glideTo(options.v, "showers")
						done = true
					end
				end
				if not done and Settings.detected.fastcoconuttween and (Settings.autofarm.farmcoconuts or Settings.convert.coconut
					and LocalPlayer.CoreStats.Pollen.Value / LocalPlayer.CoreStats.Capacity.Value * 100 >= Settings.convert.coconutAt) then
					for coconut in pairs(Objects.coconuts) do
						local start = coconut.Name == true and coconut.Start or coconut.Transparency
						if (not options or start < options.t) and fieldAt(coconut.Position) == field then
							options = { t = start, v = coconut }
						end
					end
					if options then
						glideTo(options.v, "coconuts")
					end
				end
			end
		end
	end)
end, "detected", "background")
local showerSwitch = nil
showerSwitch = detectedFeaturesFolder.AddSwitch("Fast Shower Tween", function(enabled)
	local matches = enabled and showerSwitch
	if matches then
		local startTime = startTime2
		matches = if startTime then os.clock() - startTime2 > 4 else not startTime
	end
	if matches then
		startTime2 = os.clock()
		showerSwitch.Set(false)
		Gui.Notify("Fast Shower Tween", "This feature is detected and can get you reset.\nAre you sure you want to enable it?")
	end
end, "detected", "fastshowertween")
local coconutSwitch = nil
coconutSwitch = detectedFeaturesFolder.AddSwitch("Fast Coconut Tween", function(enabled)
	local matches = enabled and coconutSwitch
	if matches then
		local startTime = startTime2
		matches = if startTime then os.clock() - startTime2 > 4 else not startTime
	end
	if matches then
		startTime2 = os.clock()
		coconutSwitch.Set(false)
		Gui.Notify("Fast Coconut Tween", "This feature is detected and can get you reset.\nAre you sure you want to enable it?")
	end
end, "detected", "fastcoconuttween")
local raresSwitch = nil
raresSwitch = detectedFeaturesFolder.AddSwitch("Fast Tween To Rares", function(enabled)
	local matches = enabled and raresSwitch
	if matches then
		local startTime = startTime2
		matches = if startTime then os.clock() - startTime2 > 4 else not startTime
	end
	if matches then
		startTime2 = os.clock()
		raresSwitch.Set(false)
		Gui.Notify("Fast Tween To Rares", "This feature is detected and can get you reset.\nAre you sure you want to enable it?")
	end
end, "detected", "fastraretween")
local options = {
	Sticker = "Sticker", ["Gold Egg"] = "1471849394", ["Diamond Egg"] = "1471850677", ["Mythic Egg"] = "4520739302",
	["Gifted Gold Egg"] = "1987255318", ["Gifted Diamond Egg"] = "1987257040", ["Gifted Mythic Egg"] = "6134473023",
	["Star Egg"] = "2007771339", ["Gingerbread Bear"] = "6077173317", ["Tropical Drink"] = "3835877932",
	["Marshmallow Bee"] = "3027672238", ["Super Smoothie"] = "5144657109", ["Purple Potion"] = "4935580111",
	["Loaded Dice"] = "8055428094", ["Caustic Wax"] = "8277781666", ["Swirled Wax"] = "8277783113",
	Turpentine = "8310376128", Neonberry = "4483267595", ["Cloud Vial"] = "3030569073",
	["Blue Extract"] = "2495936060", ["Red Extract"] = "2495935291", ["Star Treat"] = "2028603146",
	["Star Jelly"] = "2319943273", ["Magic Bean"] = "2529092020", Enzymes = "2584584968", Glitter = "2542899798",
	Glue = "2504978518", Oil = "2545746569",
}
detectedFeaturesFolder.AddDropdown("Rares List", options, true, function(choice)
	local rares = State.rares
	for key, option in pairs(options) do
		rares[option] = choice[key] and true or nil
	end
end, "detected", "rares", { Multiple = true })
detectedFeaturesFolder.Toggle(true, true)
