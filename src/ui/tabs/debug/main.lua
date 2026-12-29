debugValue = Controls.debug
debugFolder = debugValue.AddFolder("Debug")
antiLagFolder = debugValue.AddFolder("Anti Lag", true)
detectedFeaturesFolder = debugValue.AddFolder("Detected Features")
debugFolder.AddSwitch("Anonymous Mode", function(enabled)
	if State.hive then
		local text = State.hive.Display.Gui.Frame.OwnerName.Text
		if enabled then
			if text ~= "Prizm" then
				for _, honeycomb in ipairs(workspace.Honeycombs:GetChildren()) do
					honeycomb.Display.Gui.Frame.OwnerName.Text = "Prizm"
				end
				for _, hivePlatform in ipairs(workspace.HivePlatforms:GetChildren()) do
					local circle = hivePlatform:FindFirstChild("Circle")
					if circle then
						circle.SurfaceGui.TextLabel.Text = "Prizm"
					end
				end
			end
		elseif text == "Prizm" then
			for _, honeycomb in ipairs(workspace.Honeycombs:GetChildren()) do
				local owner = honeycomb.Owner.Value
				honeycomb.Display.Gui.Frame.OwnerName.Text = owner and owner.Name or ""
			end
			for _, hivePlatform in ipairs(workspace.HivePlatforms:GetChildren()) do
				local circle = hivePlatform:FindFirstChild("Circle")
				local playerRef = hivePlatform.PlayerRef.Value
				if circle then
					circle.SurfaceGui.TextLabel.Text = playerRef and playerRef.Name or ""
				end
			end
		end
	end
end, "misc", "anonymous", { Tooltip = "This hides names at hives (client side)" })
debugFolder.AddSwitch("Farm Multiple Fields", function(enabled)
	if enabled then
		if not Controls["Field 2"].IsVisible() then
			Controls.Field.SetTitle("Field 1")
			Controls.Field.SetValue(Settings.autofarm.field1)
			Controls["Field 2"].SetVisible(true)
			Controls["Field 3"].SetVisible(true)
			Controls["Field Interval"].SetVisible(true)
			Controls.Farming.Refresh()
			return
		end
	elseif Controls["Field 2"].IsVisible() then
		Controls.Field.SetTitle("Field")
		Controls.Field.SetValue(Settings.autofarm.field1)
		Controls["Field 2"].SetVisible(false)
		Controls["Field 3"].SetVisible(false)
		Controls["Field Interval"].SetVisible(false)
		Controls.Farming.Refresh()
		return
	end
end, "misc", "farmmultiplefields")
debugFolder.AddSwitch("Mobile Toggle Button", Gui.UpdateDock, "misc", "mobiletoggle")
local startTime = nil
local autoRejoinSwitch = nil
autoRejoinSwitch = debugFolder.AddSwitch("Auto Rejoin", function(enabled)
	if enabled and autoRejoinSwitch and (not startTime or os.clock() - startTime > 5) then
		startTime = os.clock()
		autoRejoinSwitch.Set(false)
		Gui.Notify("Auto Rejoin", "If you join a vip from a link you will rejoin a\npublic server.\nAre you sure you want to enable it?")
		return
	end
end, "misc", "autorejoin2", { Tooltip = "You need to have prizm in your\nautoexec folder" })
debugFolder.Toggle(true)
