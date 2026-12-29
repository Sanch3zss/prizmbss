function chooseDialogOption(frame, optionText, firstOption)
	local optionFrame = frame.OptionFrame
	local startTime = os.clock()
	while frame.Visible and os.clock() - startTime < 20 do
		if optionFrame.Visible then
			Interface:pressButton(firstOption and optionFrame.Option1 or optionFrame.Option3.Visible and optionFrame.Option3
				or optionFrame.Option2.Visible and optionFrame.Option2 or optionFrame.Option1, true, true)
		else
			local incrementDialogue = LocalPlayer.PlayerGui.Camera.Controllers.NPC.IncrementDialogue
			secureCall(incrementDialogue.Invoke, incrementDialogue)
			RunService.Heartbeat:Wait()
		end
	end
end

function closeGameWindows()
	local dialog = gameFrames.Dialog
	local beeStats = LocalPlayer.PlayerGui.ScreenGui.BeeStats
	local beePopUp = LocalPlayer.PlayerGui.ScreenGui.BeePopUp
	local windShrineGui = LocalPlayer.PlayerGui.ScreenGui.WindShrineGui
	local questionBox = LocalPlayer.PlayerGui.ScreenGui.QuestionBox
	local quantityBox = LocalPlayer.PlayerGui.ScreenGui.QuantityBox
	if dialog.Visible then
		chooseDialogOption(dialog)
	end
	if windShrineGui.Visible then
		local cancelButton = windShrineGui.Box.CancelButton
		while windShrineGui.Visible do
			Interface:pressButton(cancelButton, true, true)
		end
		local startTime = os.clock()
		while not dialog.Visible and os.clock() - startTime < 2 do
			RunService.Heartbeat:Wait()
		end
		if dialog.Visible then
			chooseDialogOption(dialog)
		end
	end
	if questionBox.Visible then
		local noButton = questionBox.Box.NoButton
		while questionBox.Visible do
			Interface:pressButton(noButton, true, true)
		end
	end
	if quantityBox.Visible then
		local cancelButton = quantityBox.Box.CancelButton
		while quantityBox.Visible do
			Interface:pressButton(cancelButton, true, true)
		end
	end
	if beeStats.Visible then
		local wait = secureCall
		local heartbeat = require(ReplicatedStorage.Gui.BeeInspector).Close
		while true do
			wait(heartbeat)
			if not beeStats.Visible or beeStats.AbsoluteSize.X <= 10 then
				break
			end
			local heartbeat2 = RunService.Heartbeat
			heartbeat = heartbeat2
			wait = heartbeat2.Wait
		end
	end
	if beePopUp.Visible then
		secureCall(require(ReplicatedStorage.Gui.BeePopUp).Close)
		while beePopUp.Visible and beePopUp.AbsoluteSize.X > 10 do
			RunService.Heartbeat:Wait()
		end
	end
	if LocalPlayer.PlayerGui.ScreenGui.RewardsPopUp.Visible then
		handleAmulet()
	end
	local minigameLayer = gameFrames.MinigameLayer
	if Buffs.AntChallenge then
		getHumanoid().Health = 0
		LocalPlayer.CharacterAdded:Wait()
		task.wait(1)
	end
	if minigameLayer.Visible then
		for _, child in ipairs(minigameLayer:GetChildren()) do
			local guiGrid = child:FindFirstChild("GuiGrid")
			if guiGrid and child.Position.Y.Scale ~= 1 and child:FindFirstChild("ChancesFrame")
				and child.ChancesFrame.CountLabel.Text ~= "0" then
				for _, child2 in ipairs(guiGrid:GetChildren()) do
					if child2:FindFirstChild("MemoryMatchGuiSlot") then
						MemoryMatch:Do(child, child2, child2:GetChildren())
					else
						continue
					end
					break
				end
			end
		end
	end
end
