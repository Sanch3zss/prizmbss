function Interface.prepareInput()
	VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, LocalPlayer, 1)
	VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, LocalPlayer, 1)
	RunService.Heartbeat:Wait()
end

function Interface.pressKey(keyCode, holdTime)
	VirtualInputManager:SendKeyEvent(true, keyCode, false, LocalPlayer)
	if holdTime then
		RunService.Heartbeat:Wait()
		RunService.Heartbeat:Wait()
	end
	VirtualInputManager:SendKeyEvent(false, keyCode, false, LocalPlayer)
	RunService.Heartbeat:Wait()
end

function Interface.getButtonPosition(frame)
	local offset = frame.AbsolutePosition + LocalPlayer.PlayerGui.ScreenGui.AbsolutePosition - screenGui.AbsolutePosition + frame.AbsoluteSize / 2
	return offset.X, offset.Y
end

function Interface:pressButton(button, instant, force, activated)
	secureCall(firesignal, if activated then button.Activated else button.MouseButton1Click)
	RunService.Heartbeat:Wait()
end

function Interface:pressActivateButton(press, quiet)
	waitForLanding()
	local activateButton = gameFrames.ActivateButton
	local startTime = os.clock()
	while activateButton.Position.Y.Offset < 0 and os.clock() - startTime < 2 do
		RunService.Heartbeat:Wait()
	end
	if activateButton.Position.Y.Offset < 0 then
		if not quiet then
			return
		end
		error("return", 0)
	end
	if press then
		self.prepareInput()
		self.pressKey(Enum.KeyCode.E)
		return true
	end
	return activateButton.TextBox.Text
end

function Interface:open(frame, title, methodName, argument)
	for i = 1, 2 do
		if not frame.Visible then
			self:pressActivateButton()
			secureCall(Game[methodName], LocalPlayer, argument)
			local startTime = os.clock()
			while not frame.Visible and os.clock() - startTime < 2 do
				RunService.Heartbeat:Wait()
			end
		end
	end
	if frame.Visible then
		return
	end
	Console.warn("Failed to open", title)
	getHumanoid().Health = 0
	LocalPlayer.CharacterAdded:Wait()
	task.wait(1)
	error("return", 0)
end

function Interface:questionBox(accept, timeout)
	local questionBox = LocalPlayer.PlayerGui.ScreenGui.QuestionBox
	local startTime = os.clock()
	while not questionBox.Visible and os.clock() - startTime < timeout do
		RunService.Heartbeat:Wait()
	end
	if not questionBox.Visible then
		return
	end
	local yesButton = accept and questionBox.Box.YesButton or questionBox.Box.NoButton
	local startTime2 = os.clock()
	while questionBox.Visible and os.clock() - startTime2 < 2 do
		self:pressButton(yesButton, true, true)
	end
	return true
end

function Interface:handleShiftLock()
	if UserInputService.MouseIcon == "rbxasset://textures/MouseLockedCursor.png" then
		return
	end
	self.prepareInput()
	self.pressKey(Enum.KeyCode.LeftShift)
	local sldirection = Settings.face.sldirection
	local size
	if sldirection == "North" then
		size = Vector2.new(1, 0)
	elseif sldirection == "South" then
		size = Vector2.new(-1, 0)
	elseif sldirection == "East" then
		size = Vector2.new(0, 1)
	elseif sldirection == "West" then
		size = Vector2.new(0, -1)
	else
		size = Vector2.new(1, 0)
	end
	local currentCamera = workspace.CurrentCamera
	currentCamera.CFrame = CFrame.new(currentCamera.CFrame.Position) * CFrame.Angles(0, math.atan2(size.X, size.Y), 0) * CFrame.Angles(-0.52359877559829882, 0, 0)
end

function Interface:closeEggMenu()
	local menus = LocalPlayer.PlayerGui.ScreenGui.Menus
	local content = menus.Children.Eggs.Content
	if content:FindFirstChild("EggRows") then
		self:pressButton(menus.ChildTabs["Eggs Tab"])
		local startTime = os.clock()
		while content:FindFirstChild("EggRows") and os.clock() - startTime < 2 do
			RunService.Heartbeat:Wait()
		end
	end
end
