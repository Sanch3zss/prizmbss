fieldPart = nil
fieldCenter = nil
fieldName = nil
fieldSize = nil
unlockedFields = {}

function setField(fieldName2)
	if fieldName == fieldName2 then
		return
	end
	fieldPart = workspace.FlowerZones[fieldName2]
	fieldCenter = fieldPart.Position
	fieldName = fieldName2
	local x = fieldPart.Size.X
	local z = fieldPart.Size.Z
	if fieldName2 == "Bamboo Field" then
		x -= 6
		z -= 8
	elseif fieldName2 == "Clover Field" or fieldName2 == "Coconut Field" or fieldName2 == "Dandelion Field"
		or fieldName2 == "Mountain Top Field" or fieldName2 == "Mushroom Field" then
		x -= 5
		z -= 5
	elseif fieldName2 == "Pine Tree Forest" then
		x -= 5
		z -= 5
	elseif fieldName2 == "Pineapple Patch" or fieldName2 == "Pumpkin Patch" or fieldName2 == "Rose Field"
		or fieldName2 == "Spider Field" or fieldName2 == "Strawberry Field" then
		x -= 5
		z -= 5
	elseif fieldName2 == "Stump Field" then
		x -= 20
		z -= 20
	elseif fieldName2 == "Sunflower Field" then
		x -= 5
		z -= 5
	end
	fieldSize = Vector3.new(x - 5, nil, z - 5)
end

function fieldAt(position)
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = { workspace.FlowerZones }
	rayParams.FilterType = Enum.RaycastFilterType.Include
	local hit = workspace:Raycast(position - Vector3.new(0, 35, 0), Vector3.new(0, 50, 0), rayParams)
	if hit and hit.Instance.Parent.Name == "FlowerZones" then
		return hit.Instance
	end
end

function crossesDanger(from, dangers, standing, ignoreMeteors, relaxed)
	local position = getRoot().Position
	local from2 = from - position
	local distance = from2.magnitude
	local direction = from2.unit
	for key, danger in pairs(dangers) do
		local danger2
		if danger > 100 then
			danger2 = 24
		else
			danger2 = danger
			danger = nil
		end
		if type(key) ~= "vector" then
			if key.Name == true then
				key = key.Position
			else
				local plane = key:FindFirstChild("Plane")
				key = if plane then plane.Position else key.Position
			end
		end
		if (from - key).magnitude < danger2
			or not ignoreMeteors and danger2 == 24 and 2.2 - (os.time() - danger) < distance / getHumanoid().WalkSpeed then
			return true
		end
		if (not standing or (position - key).magnitude > (relaxed and danger2 - 6 or danger2))
			and (key - (position + from2 * math.clamp((key - position):Dot(direction) / distance, 0, 1))).magnitude < danger2 then
			return true
		end
	end
end

function randomFieldPoint(options, widen, simple)
	local x = fieldSize.X
	local z = fieldSize.Z
	if not options.avoid and not options.range then
		local y = fieldCenter.Y
		local z2 = fieldCenter.Z
		return Vector3.new(fieldCenter.X + math.random(-x / 2, x / 2), y, z2 + math.random(-z / 2, z / 2))
	end
	if widen then
		x += 20
		z += 20
	end
	local count = 0
	repeat
		local y = fieldCenter.Y
		local z2 = fieldCenter.Z
		local position = Vector3.new(fieldCenter.X + math.random(-x / 2, x / 2), y, z2 + math.random(-z / 2, z / 2))
		count += 1
		if options.avoid and (not options.range or (options.origin - position).magnitude < options.range)
			and not crossesDanger(position, options.avoid, true, options.rbc) or not options.avoid and (options.origin - position).magnitude < options.range then
			return position
		end
	until count >= 100
	if options.avoid and options.range then
		local count = 0
		while true do
			local y = fieldCenter.Y
			local z2 = fieldCenter.Z
			local position = Vector3.new(fieldCenter.X + math.random(-x / 2, x / 2), y, z2 + math.random(-z / 2, z / 2))
			count += 1
			if crossesDanger(position, options.avoid, true, options.rbc) then
				if count < 100 then
					continue
				end
				break
			end
			return position
		end
	elseif simple then
		local count = 0
		while true do
			local y = fieldCenter.Y
			local z2 = fieldCenter.Z
			local position = Vector3.new(fieldCenter.X + math.random(-x / 2, x / 2), y, z2 + math.random(-z / 2, z / 2))
			count += 1
			if crossesDanger(position, options.avoid, true, true) then
				if count < 100 then
					continue
				end
				break
			end
			return position
		end
	end
	task.wait(0.1)
end

function updateFields(reset)
	local autoquest = Settings.autoquest
	local bees = State.bees
	local rbc = Settings.rbc
	for _, fieldName in ipairs({ "Blue Flower Field", "Clover Field", "Dandelion Field", "Sunflower Field", "Mushroom Field" }) do
		unlockedFields[fieldName] = true
		if fieldName ~= "Clover Field" then
			local flowerZone = workspace.FlowerZones[fieldName]
			local whitefields
			if flowerZone:FindFirstChild("ColorGroup") and flowerZone.ColorGroup.Value == "Blue" then
				whitefields = State.bluefields
			elseif flowerZone:FindFirstChild("ColorGroup") and flowerZone.ColorGroup.Value == "Red" then
				whitefields = State.redfields
			else
				whitefields = State.whitefields
			end
			whitefields[fieldName] = 0
		end
	end
	if bees >= 5 then
		for _, fieldName in ipairs({ "Bamboo Field", "Spider Field", "Strawberry Field" }) do
			unlockedFields[fieldName] = true
			local flowerZone = workspace.FlowerZones[fieldName]
			local whitefields
			if flowerZone:FindFirstChild("ColorGroup") and flowerZone.ColorGroup.Value == "Blue" then
				whitefields = State.bluefields
			elseif flowerZone:FindFirstChild("ColorGroup") and flowerZone.ColorGroup.Value == "Red" then
				whitefields = State.redfields
			else
				whitefields = State.whitefields
			end
			whitefields[fieldName] = 5
		end
	end
	if bees >= 10 then
		for _, fieldName in ipairs({ "Pineapple Patch", "Stump Field" }) do
			unlockedFields[fieldName] = true
			local flowerZone = workspace.FlowerZones[fieldName]
			local whitefields
			if flowerZone:FindFirstChild("ColorGroup") and flowerZone.ColorGroup.Value == "Blue" then
				whitefields = State.bluefields
			elseif flowerZone:FindFirstChild("ColorGroup") and flowerZone.ColorGroup.Value == "Red" then
				whitefields = State.redfields
			else
				whitefields = State.whitefields
			end
			whitefields[fieldName] = 10
		end
	end
	if bees >= 15 then
		for _, fieldName in ipairs({ "Pine Tree Forest", "Rose Field", "Cactus Field", "Pumpkin Patch" }) do
			unlockedFields[fieldName] = true
			if fieldName ~= "Cactus Field" then
				local flowerZone = workspace.FlowerZones[fieldName]
				local whitefields
				if flowerZone:FindFirstChild("ColorGroup") and flowerZone.ColorGroup.Value == "Blue" then
					whitefields = State.bluefields
				elseif flowerZone:FindFirstChild("ColorGroup") and flowerZone.ColorGroup.Value == "Red" then
					whitefields = State.redfields
				else
					whitefields = State.whitefields
				end
				whitefields[fieldName] = 15
			end
		end
	end
	if bees >= 25 then
		for _, fieldName in ipairs({ "Mountain Top Field" }) do
			unlockedFields[fieldName] = true
		end
	end
	if bees == 35 then
		local options = { [1] = "Coconut Field", [2] = "Pepper Patch" }
		local redfields
		for _, option in ipairs(options) do
			unlockedFields[option] = true
			local flowerZone = workspace.FlowerZones[option]
			if flowerZone:FindFirstChild("ColorGroup") and flowerZone.ColorGroup.Value == "Blue" then
				redfields = State.bluefields
			else
				if flowerZone:FindFirstChild("ColorGroup") then
					redfields = if flowerZone.ColorGroup.Value == "Red" then State.redfields else State.whitefields
					redfields[option] = 35
				else
					State.whitefields[option] = 35
				end
				continue
			end
			redfields[option] = 35
		end
	end
	for _, color2 in ipairs({ "blue", "red", "white" }) do
		if reset or not autoquest["best" .. color2 .. "field"] or not unlockedFields[autoquest["best" .. color2 .. "field"]] then
			local list = {}
			for key, bees in pairs(State[color2 .. "fields"]) do
				table.insert(list, { name = key, bees = bees })
			end
			table.sort(list, function(left, right)
				return left.bees > right.bees
			end)
			autoquest["best" .. color2 .. "field"] = list[1].name
			if not reset and (rbc["best" .. color2 .. "field"] and unlockedFields[rbc["best" .. color2 .. "field"]]) then
				continue
			end
		elseif rbc["best" .. color2 .. "field"] and unlockedFields[rbc["best" .. color2 .. "field"]] then
			continue
		end
		local list = {}
		for key, bees in pairs(State[color2 .. "fields"]) do
			table.insert(list, { name = key, bees = bees })
		end
		table.sort(list, function(left, right)
			return left.bees > right.bees
		end)
		rbc["best" .. color2 .. "field"] = list[1].name
	end
end
