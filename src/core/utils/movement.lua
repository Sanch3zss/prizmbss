function waitForLanding()
	local startTime = os.clock()
	while (getHumanoid().Jump or getHumanoid():GetState() == Enum.HumanoidStateType.Freefall
		or getHumanoid():GetState() == Enum.HumanoidStateType.Landed or LocalPlayer.Character:FindFirstChild("Glider")) and os.clock() - startTime < 4 do
		RunService.Heartbeat:Wait()
	end
end

function jump()
	local list = {}
	pcall(function()
		for _, signalConnection in pairs(getconnections(UserInputService.JumpRequest)) do
			table.insert(list, signalConnection)
			signalConnection:Disable()
		end
	end)
	getHumanoid().Jump = true
	for _, entry in ipairs(list) do
		entry:Enable()
	end
end

function distanceTo(position, flat)
	local position2 = getRoot().Position
	if flat then
		local z = position.Z
		position = Vector3.new(position.X, getRoot().Position.Y, z)
	end
	return (position2 - position).magnitude
end
