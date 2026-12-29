function runPattern()
	local x = fieldSize.X
	local z = fieldSize.Z
	local pattern = patterns[Settings.autofarm.pattern]
	local startCorner
	if Settings.autofarm.patternstart == "Top Left" then
		startCorner = 1
	elseif Settings.autofarm.patternstart == "Top Right" then
		startCorner = 2
	else
		local corner
		if Settings.autofarm.patternstart == "Bottom Left" then
			corner = 3
		elseif Settings.autofarm.patternstart == "Bottom Right" then
			corner = 4
		else
			corner = 5
		end
		startCorner = corner
	end
	local position = startCorner == 1
	if position then
		local ratio = fieldCenter.Z - z / 2 + pattern[4]
		position = Vector3.new(fieldCenter.X - x / 2 + pattern[3], getRoot().Position.Y, ratio)
	end
	local position2
	if position then
		position2 = position
	else
		local position
		if startCorner == 2 then
			position = Vector3.new(fieldCenter.X + x / 2 - pattern[3], getRoot().Position.Y, fieldCenter.Z - z / 2 + pattern[4])
		elseif startCorner == 3 then
			local ratio = fieldCenter.Z + z / 2 - pattern[4]
			position = Vector3.new(fieldCenter.X - x / 2 + pattern[3], getRoot().Position.Y, ratio)
		elseif startCorner == 4 then
			local ratio = fieldCenter.Z + z / 2 - pattern[4]
			position = Vector3.new(fieldCenter.X + x / 2 - pattern[3], getRoot().Position.Y, ratio)
		else
			position = Vector3.new(fieldCenter.X - pattern[1], getRoot().Position.Y, fieldCenter.Z - pattern[2])
		end
		position2 = position
	end

	local function parseStep(text)
		local text2 = string.match(text, "%a+")
		local allowed
		if text2 then
			if text2 == "NW" then
				allowed = 5
			elseif text2 == "NE" or text2 == "SW" or text2 == "SE" then
				allowed = 5
			else
				allowed = 10
			end
		else
			text2 = ""
			allowed = (text2 == "NE" or text2 == "SW" or text2 == "SE") and 5 or 10
		end
		local allowed2 = allowed
		local matched = string.match(text, "%d+%.?%d*") or 1
		string.gsub(text2, ".", function(matched2)
			local corner = startCorner
			local position, callback, allowed
			local allowed3
			if corner == 2 then
				position = position2
				callback = Vector3.new
				local allowed4
				if matched2 == "E" then
					allowed4 = -matched or (matched2 == "W" and matched or 0)
				elseif matched2 == "W" then
					allowed4 = matched or 0
				else
					allowed4 = 0
				end
				allowed = allowed4 * allowed2
				if matched2 == "N" then
					allowed3 = -matched or (matched2 == "S" and matched or 0)
				elseif matched2 == "S" then
					allowed3 = matched or 0
				else
					allowed3 = 0
				end
			else
				if startCorner == 3 then
					local position = position2
					local allowed
					if matched2 == "E" then
						allowed = matched or (matched2 == "W" and -matched or 0)
					elseif matched2 == "W" then
						allowed = -matched or 0
					else
						allowed = 0
					end
					local allowed3 = allowed * allowed2
					local allowed4
					if matched2 == "N" then
						allowed4 = matched or (matched2 == "S" and -matched or 0)
					elseif matched2 == "S" then
						allowed4 = -matched or 0
					else
						allowed4 = 0
					end
					position2 = position + Vector3.new(allowed3, 0, allowed4 * allowed2)
					return
				end
				position = position2
				callback = Vector3.new
				local allowed4
				if matched2 == "E" then
					allowed4 = -matched or (matched2 == "W" and matched or 0)
				elseif matched2 == "W" then
					allowed4 = matched or 0
				else
					allowed4 = 0
				end
				allowed = allowed4 * allowed2
				if matched2 == "N" then
					allowed3 = matched or (matched2 == "S" and -matched or 0)
				elseif matched2 == "S" then
					allowed3 = -matched or 0
				else
					allowed3 = 0
				end
			end
			position2 = position + callback(allowed, 0, allowed3 * allowed2)
		end)
		return position2
	end

	for index, entry in ipairs(pattern) do
		if getHumanoid().Health == 0 then
			error("return", 0)
		end
		local position
		if index == 1 then
			position = position2
		else
			if index <= 4 then
				continue
			end
			position = parseStep(entry)
		end
		walkTo(position, true, 0)
	end
end

function farmFor(options, steps, seconds)
	local startTime = os.clock()
	local count = 0
	while count <= steps and RunService.Heartbeat:Wait() do
		if (seconds or 1.2) < os.clock() - startTime then
			count += 1
		elseif getHumanoid().Health == 0 then
			error("return", 0)
		end
		farmStep(options)
	end
end
