function rollStarAmulet()
	local done
	while RunService.Heartbeat:Wait() and not done do
		local ok, result = pcall(function()
			if not Settings.amulet.star3 or not Settings.amulet.star4 then
				Gui.Notify("Auto Star Amulet", "No amulet config set")
				Controls["Auto Star Amulet"].Set(false)
				done = true
				return
			end
			Console.log("Doing", Settings.amulet.star3, "Star Amulet Generator")
			local text = Settings.amulet.star3 .. " Star Amulet Generator"
			local generator = workspace.Toys[text]
			goTo(generator.Platform.Position, text)
			local rewardsPopUp = LocalPlayer.PlayerGui.ScreenGui.RewardsPopUp
			local activateButton = gameFrames.ActivateButton
			while LocalPlayer.CoreStats.Honey.Value > 1e10 and RunService.Heartbeat:Wait() do
				if not rewardsPopUp.Visible or not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Supreme Star Amulet") then
					local startTime = os.clock()
					while activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) and os.clock() - startTime < 2 do
						RunService.Heartbeat:Wait()
					end
					secureCall(Game.Toys, LocalPlayer, generator)
					if Settings.amulet.star3 == "Supreme" and LocalPlayer.CoreStats.Honey.Value > 5e11 then
						Interface:questionBox(Settings.misc.rolldouble, 2)
					end
				end
				local startTime = os.clock()
				while not rewardsPopUp.Visible and os.clock() - startTime < 2 do
					RunService.Heartbeat:Wait()
				end
				task.wait(0.5)
				if not rewardsPopUp.Visible then
					Console.warn("Failed to get info for Star Amulet")
					return
				end
				if string.find(rewardsPopUp.AmuletFrame.Title.Text, "Star Amulet")
					and amuletMatches(Settings.amulet.star4, rewardsPopUp.AmuletFrame.Title.Text) then
					Console.log("Found", Settings.amulet.star4, "Star Amulet")
					while rewardsPopUp.Visible do
						task.wait(1)
					end
				end
				if rewardsPopUp.Visible then
					local noButton = rewardsPopUp.NoButton
					while rewardsPopUp.Visible do
						Interface:pressButton(noButton, true, true)
					end
				end
			end
		end)
		if not ok and result ~= "return" then
			task.wait()
			Console.warn(result)
			task.wait(1)
		end
	end
end

function rollMoonAmulet()
	local done
	while RunService.Heartbeat:Wait() and not done do
		local ok, result = pcall(function()
			if not Settings.amulet.moon4 then
				Gui.Notify("Auto Moon Amulet", "No amulet config set")
				Controls["Auto Moon Amulet"].Set(false)
				done = true
				return
			end
			Console.log("Doing", "Moon Amulet Generator")
			local generator = workspace.Toys["Moon Amulet Generator"]
			goTo(generator.Platform.Position, "Moon Amulet Generator")
			local playerGui = LocalPlayer.PlayerGui
			if not goTo then
				return
			end
			local rewardsPopUp = playerGui.ScreenGui.RewardsPopUp
			local activateButton = gameFrames.ActivateButton
			while true do
				if string.find(Interface:pressActivateButton(), "You need") or not RunService.Heartbeat:Wait() then
					return
				end
				if not rewardsPopUp.Visible or not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Moon Amulet") then
					local startTime = os.clock()
					while activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) and os.clock() - startTime < 2 do
						RunService.Heartbeat:Wait()
					end
					secureCall(Game.Toys, LocalPlayer, generator)
				end
				local startTime = os.clock()
				while not rewardsPopUp.Visible and os.clock() - startTime < 2 do
					RunService.Heartbeat:Wait()
				end
				task.wait(0.5)
				if not rewardsPopUp.Visible then
					break
				end
				if string.find(rewardsPopUp.AmuletFrame.Title.Text, "Moon Amulet")
					and amuletMatches(Settings.amulet.moon4, "Moon Amulet") then
					Console.log("Found Moon Amulet")
					while rewardsPopUp.Visible do
						task.wait(1)
					end
				end
				if rewardsPopUp.Visible then
					local noButton = rewardsPopUp.NoButton
					while rewardsPopUp.Visible do
						Interface:pressButton(noButton, true, true)
					end
				end
			end
			Console.warn("Failed to get info for Moon Amulet")
		end)
		if not ok and result ~= "return" then
			task.wait()
			Console.warn(result)
			task.wait(1)
		end
	end
end
