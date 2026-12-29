function SpecialMoves.Night(position)
	task.wait(0.25)
	jump()
	getHumanoid():MoveTo(position)
	task.wait(1)
end

function SpecialMoves.BluePortal()
	useCannon("Blue Portal", "Enter the Portal")
end

function SpecialMoves.RedPortal()
	useCannon("Red Portal", "Enter the Portal")
end

function SpecialMoves.BlueCannon()
	useCannon("Blue Cannon", "Fire the Blue Cannon")
end

function SpecialMoves.YellowCannon()
	useCannon("Yellow Cannon", "Fire the Yellow Cannon")
end

function SpecialMoves.Slingshot()
	useCannon("Slingshot", "Use the Slingshot")
end

function SpecialMoves.KingBeetle()
	if workspace.Decorations.Misc:FindFirstChild("Blue Flower 5") then
		walkTo(Vector3.new(227, 2, 120), true, 0)
		task.wait(0.35)
		jump()
		walkTo(Vector3.new(219, 18, 132), true)
	else
		walkTo(Vector3.new(219, 2, 125), true, 0)
		task.wait(0.35)
		jump()
	end
	walkTo(Vector3.new(219, 2, 150), true)
end

function SpecialMoves.Drop()
	task.wait(0.5)
	waitForLanding()
end

function SpecialMoves.Wait(position)
	task.wait(0.2)
	getHumanoid():MoveTo(position)
	task.wait(0.2)
	getHumanoid():MoveTo(position + Vector3.new(0, 0, 2))
	task.wait(0.2)
end

SpecialMoves["Glue Dispenser"] = function(position)
	if distanceTo(position) > 500 then
		goTo(workspace.Toys["Gummy Bee Claimer"].Platform.Position + Vector3.new(-2, 0, 8), "Gummy Bee Claimer")
		if Settings.vars.movement == "Tween" then
			task.wait(0.2)
		end
		waitForLanding()
		jump()
		task.wait(1)
		Inventory:Use("Gumdrops")
		local startTime = os.clock()
		while distanceTo(position) > 500 and os.clock() - startTime < 4 do
			RunService.Heartbeat:Wait()
		end
		if distanceTo(position) > 500 then
			error("return", 0)
		end
	end
	walkTo(position, true, 10)
end

function SpecialMoves.DiamondGlider(position)
	task.wait(0.3)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space, true)
	task.wait(0.3)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	getHumanoid():MoveTo(position)
	task.wait(2.8)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	getHumanoid():MoveTo(getRoot().Position)
	waitForLanding()
end

function SpecialMoves.Diamond1()
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	local currentCamera = workspace.CurrentCamera
	currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, 1, -0.5))
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space, true)
	task.wait(0.45)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	task.wait(0.4)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	waitForLanding()
end

function SpecialMoves.Diamond2()
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	local currentCamera = workspace.CurrentCamera
	currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, 1, -0.5))
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space, true)
	task.wait(0.4)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	task.wait(0.5)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	waitForLanding()
end

function SpecialMoves.Diamond3()
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	local currentCamera = workspace.CurrentCamera
	currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, 1, -0.5))
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space, true)
	task.wait(0.4)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	task.wait(0.4)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	waitForLanding()
end

function SpecialMoves.Diamond4()
	walkTo(Vector3.new(-340, 132, -378), true, 5)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	local currentCamera = workspace.CurrentCamera
	currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, -1, -0.5))
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space, true)
	task.wait(0.4)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	task.wait(0.4)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	waitForLanding()
end

function SpecialMoves.Diamond5()
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	local currentCamera = workspace.CurrentCamera
	currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, -1, -0.5))
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space, true)
	task.wait(0.4)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	task.wait(0.5)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	waitForLanding()
end

function SpecialMoves.Diamond6()
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	local currentCamera = workspace.CurrentCamera
	currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, -1, -0.5))
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.LeftShift)
	task.wait(0.2)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space, true)
	task.wait(0.45)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	task.wait(0.4)
	Interface.prepareInput()
	Interface.pressKey(Enum.KeyCode.Space)
	waitForLanding()
end

function SpecialMoves.MultiJump(position)
	local startTime = os.clock()
	while distanceTo(position, true) > 8 and RunService.Heartbeat:Wait() do
		if os.clock() - startTime > 2 or getHumanoid().Health == 0 then
			error("return", 0)
		end
		getHumanoid():MoveTo(position)
		local y = position.Y
		if math.abs(getRoot().Position.Y - y) > 2 then
			jump()
		end
	end
end

function SpecialMoves.CoconutJump(position)
	local startTime = os.clock()
	while true do
		if distanceTo(position, true) > 4 then
			if not RunService.Heartbeat:Wait() then
				break
			end
			if os.clock() - startTime > 2 or getHumanoid().Health == 0 then
				error("return", 0)
			end
			getHumanoid():MoveTo(position)
			jump()
			continue
		end
		local y = position.Y
		if math.abs(getRoot().Position.Y - y) <= 2 or not RunService.Heartbeat:Wait() then
			break
		end
		if os.clock() - startTime > 2 or getHumanoid().Health == 0 then
			error("return", 0)
		end
		getHumanoid():MoveTo(position)
		jump()
	end
end

SpecialMoves["20BeeGate"] = function(position)
	useCannon("Red Cannon", "Fire the Red Cannon")
	task.wait(0.6)
	Interface.pressKey(Enum.KeyCode.Space)
	Interface.pressKey(Enum.KeyCode.Space)
	getHumanoid():MoveTo(position)
	task.wait(5)
	Interface.pressKey(Enum.KeyCode.Space)
	getHumanoid():MoveTo(getRoot().Position)
	waitForLanding()
end
