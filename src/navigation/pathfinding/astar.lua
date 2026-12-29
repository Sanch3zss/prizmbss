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
		local distance = (to - from).magnitude
		local entry = points2[parent]
		local options = { [key] = { 0, distance, distance } }
		local list = {}
		local list2 = {}
		local item = math.huge
		while true do
			local item2 = math.huge
			local key = nil
			local item3 = nil
			local item4 = nil
			for key2, option in pairs(options) do
				local item = option[1]
				local item5 = option[2]
				local item6 = option[3]
				if item6 < item2 then
					item2 = item6
					key = key2
					item3 = item
					item4 = item5
				end
			end
			if not key then
				break
			end
			if item4 < item then
				item = item4
			end
			options[key] = nil
			list[key] = true
			if key == parent then
				local list = {}
				while true do
					local entry = list2[parent]
					if not entry then
						break
					end
					table.insert(list, 1, { Position = points2[parent], Label = entry.connection.label })
					parent = entry.parent
				end
				table.insert(list, { Position = to, Label = "" })
				return list
			end
			local entry2 = points2[key]
			for key2, connection in pairs(links2[key]) do
				local entry3 = points2[key2]
				if not list[key2] then
					local noIgnoreLabels = not ignoreLabels or connection.label == ""
					local distance
					if noIgnoreLabels or connection.label == "Jump" or connection.label == "Jump1" then
						distance = item3 + (entry3 - entry2).magnitude
					else
						local distance2 = if connection.label == "CoconutJump" or connection.label == "MultiJump" or connection.label == "Drop"
							or connection.label == "Wait" or (from - to).magnitude < 300 then (entry3 - entry2).magnitude else (from - entry2).magnitude * 0.7
						distance = item3 + distance2
					end
					if options[key2] then
						if distance < options[key2][1] then
							options[key2][1] = distance
							options[key2][3] = distance + options[key2][2]
							list2[key2] = { parent = key, connection = connection }
						end
					else
						local allowed = ignoreLabels and 0 or (entry3 - entry).magnitude
						options[key2] = { distance, allowed, distance + allowed }
						list2[key2] = { parent = key, connection = connection }
					end
				end
			end
		end
	end
end
