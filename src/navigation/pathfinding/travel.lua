function formatPosition(position)
	return string.format("%.0f, %.0f, %.0f", position.X, position.Y, position.Z)
end

local function describeStall(target)
	local position = getRoot().Position
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = { LocalPlayer.Character }
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local hit = workspace:Raycast(position, target - position, rayParams)
	return "stuck at " .. formatPosition(position) .. " going to " .. formatPosition(target)
		.. (if hit then ", blocked by " .. hit.Instance:GetFullName() else ", nothing in the way")
end

local function describeInterrupt()
	if getHumanoid().Health == 0 then
		return "died"
	end
	return if State.fasttween then "interrupted by a rare item" else "interrupted"
end

function tweenTo(position, slow, keepHeight)
	State.travelproblem = nil
	if getHumanoid().Health == 0 then
		error("return", 0)
	end
	local character = LocalPlayer.Character
	local root = getRoot()
	local humanoid = getHumanoid()
	if State.bees and State.bees >= 15 and distanceTo(ShopPositions.GummyBearShop) < 500 then
		getHumanoid().Health = 0
		LocalPlayer.CharacterAdded:Wait()
		task.wait(1)
		error("return", 0)
	end
	if not keepHeight and State.bees then
		local rayParams = RaycastParams.new()
		rayParams.FilterDescendantsInstances = { workspace.Cave }
		rayParams.FilterType = Enum.RaycastFilterType.Include
		local offset = position - root.Position
		if workspace:Raycast(root.Position, offset.unit * offset.magnitude, rayParams) then
			tweenTo(workspace.FlowerZones[State.bees >= 25 and "Mountain Top Field" or "Spider Field"].Position + Vector3.new(0, if State.bees >= 25 then -20 else 60, 0), nil, true)
		end
	end
	if Settings.vars.tweenspeed > 12 and _G.unlocktween ~= true then
		Settings.vars.tweenspeed = 12
	elseif Settings.vars.tweenspeed < 1 then
		Settings.vars.tweenspeed = 1
	end
	stopMovement()
	local tweenspeed = Settings.vars.tweenspeed * 10
	local ratio = distanceTo(position) / tweenspeed
	create("AlignPosition", {
		Mode = Enum.PositionAlignmentMode.OneAttachment,
		Attachment0 = root.RootAttachment,
		Responsiveness = slow and 10 or 20,
		MaxForce = math.huge,
		MaxVelocity = tweenspeed,
		Position = position,
		Parent = root,
	})
	create("AlignOrientation", {
		Attachment0 = root.RootAttachment,
		Mode = Enum.OrientationAlignmentMode.OneAttachment,
		RigidityEnabled = true,
		CFrame = root.CFrame,
		Parent = root,
	})
	humanoid:ChangeState(Enum.HumanoidStateType.Physics)
	if State.tweennoclip then
		State.tweennoclip:Disconnect()
		State.tweennoclip = nil
	end
	State.tweennoclip = RunService.PreSimulation:Connect(function()
		for _, descendant in ipairs(character:GetDescendants()) do
			if descendant:IsA("BasePart") and descendant.CanCollide then
				descendant.CanCollide = false
			end
		end
	end)
	local tweennoclip = State.tweennoclip
	local startTime = os.clock()
	while tweennoclip == State.tweennoclip and os.clock() - startTime < ratio + 2
		and (os.clock() - startTime < 30 and getHumanoid().Health > 0) and distanceTo(position) > 4 do
		RunService.Heartbeat:Wait()
	end
	if tweennoclip ~= State.tweennoclip then
		State.travelproblem = "flight " .. describeInterrupt()
		return
	end
	if distanceTo(position) > 4 then
		State.travelproblem = if getHumanoid().Health == 0 then "died" else "flight timed out"
	end
	stopMovement()
end

function keepTravelSpeed(placeName)
	local onField = fieldPart and fieldAt(getRoot().Position) == fieldPart
	State.traveluntil = if onField or placeName == "Night Memory Match" then nil else os.clock() + 0.3
end

function walkPath(position, placeName)
	if getHumanoid().Health == 0 then
		error("return", 0)
	end
	State.travelproblem = nil
	waitForLanding()
	State.break1 = nil
	local cannon = Settings.vars.cannon
	local path, reason = findPath(getRoot().Position, position, cannon)
	if not path then
		State.travelproblem = "no path from " .. formatPosition(getRoot().Position)
		if reason == "unreachable" then
			Console.warn("No path found", placeName and "(" .. placeName .. ")" or nil)
			task.wait(0.3)
			error("return", 0)
		end
		if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
			Console.warn("No path found", placeName and "(" .. placeName .. ")" or nil)
			getHumanoid().Health = 0
			LocalPlayer.CharacterAdded:Wait()
			task.wait(1)
			error("return", 0)
		end
		Console.warn("No path found", placeName and "(" .. placeName .. ")" or nil)
		task.wait(1)
		error("return", 0)
	end
	for index, part in ipairs(path) do
		if State.break1 or getHumanoid().Health == 0 then
			State.travelproblem = "walk " .. describeInterrupt()
			break
		end
		if part.Label ~= "" and part.Label ~= "Jump" and part.Label ~= "Jump1" then
			State.traveluntil = nil
			State.pathspeedcap = nil
			State.travelproblem = "failed at " .. part.Label
			SpecialMoves[part.Label](part.Position)
			State.travelproblem = nil
			continue
		end
		local position = getRoot().Position
		local nextPart = path[index + 1]
		local isJump = part.Label == "Jump" or part.Label == "Jump1"
		local segVec = (part.Position - position) * Vector3.new(1, 0, 1)
		local segDist = segVec.Magnitude
		local segDir = segDist > 0.1 and segVec / segDist or nil
		local sharpTurn = false
		if nextPart and segDir then
			local nextVec = (nextPart.Position - part.Position) * Vector3.new(1, 0, 1)
			if nextVec.Magnitude > 0.1 and segDir:Dot(nextVec.Unit) < 0.5 then
				sharpTurn = true
			end
		end
		local nextSpecial = nextPart and nextPart.Label ~= ""
		local needsPrecision = isJump or sharpTurn or nextSpecial or not nextPart

		if needsPrecision then
			State.traveluntil = nil
			State.pathspeedcap = isJump and 42 or 48
			if getHumanoid().WalkSpeed > State.pathspeedcap then
				setWalkSpeed(State.pathspeedcap)
			end
		else
			State.pathspeedcap = nil
		end

		if isJump then
			local startTime = os.clock()
			while true do
				local allowed = distanceTo(part.Position, true) > 4 and (getHumanoid().Jump or (getHumanoid():GetState() == Enum.HumanoidStateType.Freefall
					or (getHumanoid():GetState() == Enum.HumanoidStateType.Landed or LocalPlayer.Character:FindFirstChild("Glider"))))
				if allowed and os.clock() - startTime < 4 then
					RunService.Heartbeat:Wait()
					continue
				end
				break
			end
			if distanceTo(part.Position, true) > 4 or math.abs(position.Y - part.Position.Y) > 2 then
				jump()
			end
		end
		getHumanoid():MoveTo(part.Position)
		local count = 0
		local jumpedOnStall = false
		while true do
			local dist = distanceTo(part.Position, true)
			local reachRadius = needsPrecision and 4 or math.clamp(4 + (getHumanoid().WalkSpeed - 40) * 0.08, 4, 8)
			if dist <= reachRadius then
				break
			end
			if not needsPrecision and segDir and dist < reachRadius + 4 then
				local toTarget = (part.Position - getRoot().Position) * Vector3.new(1, 0, 1)
				if toTarget:Dot(segDir) <= 0 then
					break
				end
			end
			local dt = RunService.Heartbeat:Wait()
			if State.break1 or getHumanoid().Health == 0 then
				State.travelproblem = "walk " .. describeInterrupt()
				break
			end
			if not needsPrecision then
				keepTravelSpeed(placeName)
			end
			if distanceTo(position) < 0.1 then
				count += dt
				if not isJump and not jumpedOnStall and count >= 0.15 and part.Position.Y >= getRoot().Position.Y - 1 then
					jumpedOnStall = true
					jump()
					getHumanoid():MoveTo(part.Position)
				elseif count > (jumpedOnStall and 0.55 or 0.35) then
					State.pathspeedcap = nil
					State.traveluntil = nil
					State.travelproblem = describeStall(part.Position)
					stopMovement()
					return
				end
			else
				count = 0
			end
			position = getRoot().Position
		end
	end
	State.pathspeedcap = nil
	State.traveluntil = nil
end

function goTo(position, placeName, slow)
	if distanceTo(position) <= 10 then
		return
	end
	if State.fasttween then
		State.travelproblem = "interrupted by a rare item"
		error("return", 0)
	end
	State.stopface = true
	if UserInputService.MouseIcon == "rbxasset://textures/MouseLockedCursor.png" then
		Interface.prepareInput()
		Interface.pressKey(Enum.KeyCode.LeftShift)
	end
	if Settings.vars.movement == "Tween" then
		position += Vector3.new(0, 7, 0)
		tweenTo(position, slow)
	else
		walkPath(position, placeName)
	end
	if distanceTo(position) > 10 then
		error("return", 0)
		return
	end
	State.stopface = nil
end

function goToField()
	if fieldAt(getRoot().Position) ~= fieldPart then
		if State.fasttween then
			error("return", 0)
		end
		State.stopface = true
		if UserInputService.MouseIcon == "rbxasset://textures/MouseLockedCursor.png" then
			Interface.prepareInput()
			Interface.pressKey(Enum.KeyCode.LeftShift)
		end
		if Settings.vars.movement == "Tween" then
			tweenTo(fieldCenter + Vector3.new(0, (fieldName == "Coconut Field" or fieldName == "Stump Field") and 16 or 9, if fieldName == "Coconut Field" then -10 else 0))
		else
			walkPath(fieldCenter + Vector3.new(0, 0, if fieldName == "Coconut Field" then -10 else 0), fieldName)
		end
		if fieldAt(getRoot().Position) ~= fieldPart then
			local field = fieldAt(getRoot().Position)
			Console.warn("Failed to move to", fieldName)
			Console.warn("Player field", field and field.Name or "nil")
			if State.travelproblem then
				Console.warn("Reason:", State.travelproblem)
			end
			error("return", 0)
		end
		State.stopface = nil
	end
end
