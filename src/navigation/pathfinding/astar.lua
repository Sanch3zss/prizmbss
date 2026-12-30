navPoints = nil
navLinks = nil
cannonLinks = nil
jumpLinks = nil
SpecialMoves = {}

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
	if key and parent then
		local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		local maxJumpHeight = nil
		if humanoid then
			if humanoid.UseJumpPower then
				maxJumpHeight = (humanoid.JumpPower ^ 2) / (2 * workspace.Gravity)
			else
				maxJumpHeight = humanoid.JumpHeight
			end
		end

		local function runAStar(checkJumpHeight)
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
						if checkJumpHeight and maxJumpHeight then
							local label = connection.label
							if (label == "Jump" or label == "Jump1") and (nextPos.Y - currentPos.Y) > maxJumpHeight - 0.5 then
								continue
							elseif label == "MultiJump" and maxJumpHeight < 8 then
								continue
							end
						end
						local noIgnoreLabels = not ignoreLabels or connection.label == ""
						local newG
						if noIgnoreLabels or connection.label == "Jump" or connection.label == "Jump1" then
							newG = currentG + (nextPos - currentPos).magnitude
						else
							local stepCost = if connection.label == "CoconutJump" or connection.label == "MultiJump" or connection.label == "Drop"
								or connection.label == "Wait" or (from - to).magnitude < 300 then (nextPos - currentPos).magnitude else (from - currentPos).magnitude * 0.7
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

		return runAStar(true) or runAStar(false)
	end
end
