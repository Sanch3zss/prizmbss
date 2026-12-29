function findInText(list, text, exact)
	if exact then
		for key in pairs(list) do
			if string.find(text, key, 1, true) then
				return key
			end
		end
	else
		for _, entry in ipairs(list) do
			if string.find(text, entry, 1, true) then
				return entry
			end
		end
	end
end

function shortNumber(amount)
	local rounded = math.round(amount)
	if rounded == 0 then
		return "0"
	end
	local matches = rounded < 0
	local amount2 = math.abs(rounded)
	if amount2 < 1000 then
		return tostring(amount2)
	end
	local entryNames = { "k", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "O", "N" }
	local entryName = 0
	local text = ""
	while amount2 > 999 do
		entryName += 1
		amount2 /= 1000
		text = math.floor(amount2 * 100) / 100 .. (entryNames[entryName] or "?")
	end
	if matches then
		return "-" .. text
	end
	return text
end

function formatTime(seconds)
	return string.format("%02i:%02i:%02i", math.floor(seconds / 60 / 60), math.floor(seconds / 60 % 60), math.floor(seconds % 60))
end

function deepCopy(list)
	local list2 = {}
	for key, list in pairs(list) do
		if type(list) == "table" then
			list2[key] = deepCopy(list)
		else
			list2[key] = list
		end
	end
	return list2
end


function dumpTable(list, depth)
	local depth2 = depth or 0
	local padding = string.rep("\t", depth2 + 1)
	if type(list) ~= "table" or depth2 >= 5 then
		return
	end
	local entryNames = { "{" }
	for key, list in pairs(list) do
		local allowed
		if type(list) == "table" then
			allowed = dumpTable(list, depth2 + 1) or "" or tostring(list)
		else
			local matches = type(list) == "string"
			allowed = matches and "\"" .. string.gsub(list, "\n", "\\n") .. "\"" or (matches or tostring(list))
		end
		table.insert(entryNames, padding .. key .. " = " .. allowed)
	end
	table.insert(entryNames, string.sub(padding, 2) .. "}")
	return table.concat(entryNames, "\n")
end
