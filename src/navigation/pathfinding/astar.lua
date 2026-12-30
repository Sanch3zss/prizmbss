navPoints = nil
navLinks = nil
cannonLinks = nil
jumpLinks = nil
SpecialMoves = {}

local function getClosedDoors()
	local closed = {}
	local gates = workspace:FindFirstChild("Gates")
	if not gates then
		return closed
	end
	for _, gate in ipairs(gates:GetChildren()) do
		local door = gate:FindFirstChild("Door")
		if door and door:IsA("BasePart") and door.CanCollide then
			table.insert(closed, door)
		end
	end
	return closed
end

local function isGateOpen(gateName)
	local gates = workspace:FindFirstChild("Gates")
	local gate = gates and gates:FindFirstChild(gateName)
	local door = gate and gate:FindFirstChild("Door")
	return not door or not door.CanCollide
end

local function isLinkAllowed(fromNode, label)
	if not label or label == "" then
		return true
	end
	if fromNode >= 2798 and fromNode <= 2801 then
		return isGateOpen("25 Bee Gate")
	end
	if label == "BlueCannon" then
		return isGateOpen("5 Bee Gate")
	elseif label == "YellowCannon" then
		return isGateOpen("10 Bee Gate")
	elseif label == "Slingshot" or label == "DiamondGlider" or string.sub(label, 1, 7) == "Diamond" then
		return isGateOpen("15 Bee Gate")
	elseif label == "RedPortal" then
		return isGateOpen("Red HQ Gate")
	elseif label == "BluePortal" then
		return isGateOpen("Blue HQ Gate")
	end
	return true
end

function findPath(from, to, ignoreLabels, points, links)
	local points2 = points or navPoints
	local links2 = links or navLinks
	local list = {}
	local leaderboards = workspace:FindFirstChild("Leaderboards")
	if leaderboards then
		table.insert(list, leaderboards)
	end
	for _, decoration in pairs(workspace.Decorations:GetDescendants()) do
		if decoration:IsA("Model") then
			table.insert(list, decoration)
		end
	end
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = { workspace.Map, list, workspace.Gates }
	rayParams.FilterType = Enum.RaycastFilterType.Include
	local closedDoors = getClosedDoors()
	local gateRayParams = nil
	if #closedDoors > 0 then
		gateRayParams = RaycastParams.new()
		gateRayParams.FilterDescendantsInstances = closedDoors
		gateRayParams.FilterType = Enum.RaycastFilterType.Include
	end
	local gateCache = {}
	local function isBlockedByGate(a, b, aPos, bPos)
		if not gateRayParams then
			return false
		end
		local k = if a < b then (a * 10000 + b) else (b * 10000 + a)
		local cached = gateCache[k]
		if cached ~= nil then
			return cached
		end
		local offset = bPos - aPos
		local blocked = workspace:Raycast(aPos + Vector3.new(0, 2, 0), offset, gateRayParams) ~= nil
		gateCache[k] = blocked
		return blocked
	end
	local distance = math.huge
	local key = nil
	local distance2 = math.huge
	local parent = nil
	for key2, point in pairs(points2) do
		local distance3 = (from - point).magnitude
		local distance4 = (to - point).magnitude
		if distance3 < distance and distance3 < 100 and not workspace:Raycast(from, point - from, rayParams) then
			distance = distance3
			key = key2
		end
		if distance4 < distance2 then
			distance2 = distance4
			parent = key2
		end
	end
	if not key then
		return nil, "nostart"
	end
	if not parent then
		return nil, "unreachable"
	end
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	local maxJumpHeight = nil
	if humanoid then
		if humanoid.UseJumpPower then
			maxJumpHeight = (humanoid.JumpPower ^ 2) / (2 * workspace.Gravity)
		else
			maxJumpHeight = humanoid.JumpHeight
		end
	end

	local function runAStar(jumpMargin)
		local startDist = (to - from).magnitude
		local goalPoint = points2[parent]
		local options = { [key] = { 0, startDist, startDist } }
		local visited = {}
		local cameFrom = {}
		local bestH = math.huge
		while true do
			local bestF = math.huge
			local current = nil
			local currentG = nil
			local currentH = nil
			for nodeKey, option in pairs(options) do
				local g = option[1]
				local h = option[2]
				local f = option[3]
				if f < bestF then
					bestF = f
					current = nodeKey
					currentG = g
					currentH = h
				end
			end
			if not current then
				break
			end
			if currentH < bestH then
				bestH = currentH
			end
			options[current] = nil
			visited[current] = true
			if current == parent then
				local result = {}
				local cursor = parent
				while true do
					local step = cameFrom[cursor]
					if not step then
						break
					end
					table.insert(result, 1, { Position = points2[cursor], Label = step.connection.label })
					cursor = step.parent
				end
				table.insert(result, { Position = to, Label = "" })
				return result
			end
			local currentPos = points2[current]
			for nextKey, connection in pairs(links2[current]) do
				local nextPos = points2[nextKey]
				if not visited[nextKey] then
					local label = connection.label
					if not isLinkAllowed(current, label) then
						continue
					end
					if (label == "" or label == "Jump" or label == "Jump1") and isBlockedByGate(current, nextKey, currentPos, nextPos) then
						continue
					end
					if jumpMargin and maxJumpHeight then
						if (label == "Jump" or label == "Jump1") and (nextPos.Y - currentPos.Y) > maxJumpHeight - jumpMargin then
							continue
						elseif label == "MultiJump" and maxJumpHeight < 8 then
							continue
						end
					end
					local noIgnoreLabels = not ignoreLabels or label == ""
					local newG
					if noIgnoreLabels or label == "Jump" or label == "Jump1" then
						newG = currentG + (nextPos - currentPos).magnitude
					else
						local stepCost = if label == "CoconutJump" or label == "MultiJump" or label == "Drop"
							or label == "Wait" or (from - to).magnitude < 300 then (nextPos - currentPos).magnitude else (from - currentPos).magnitude * 0.7
						newG = currentG + stepCost
					end
					if options[nextKey] then
						if newG < options[nextKey][1] then
							options[nextKey][1] = newG
							options[nextKey][3] = newG + options[nextKey][2]
							cameFrom[nextKey] = { parent = current, connection = connection }
						end
					else
						local h = ignoreLabels and 0 or (nextPos - goalPoint).magnitude
						options[nextKey] = { newG, h, newG + h }
						cameFrom[nextKey] = { parent = current, connection = connection }
					end
				end
			end
		end
	end

	local path = runAStar(0.5) or runAStar(0.1) or ((not maxJumpHeight or maxJumpHeight >= 7.5) and runAStar(nil))
	if not path then
		return nil, "unreachable"
	end
	return path
end
