function amuletPassive(text)
	if string.find(text, "+Passive:") then
		return "+Passive:"
	end
	if string.find(text, "-%d*%%") then
		return "-%"
	end
	if string.find(text, "%%") then
		return "+%"
	end
	if string.find(text, "+") then
		return "+"
	end
	return "x"
end

function amuletMatches(list, amuletName)
	local list2 = {}
	for part in string.gmatch(LocalPlayer.PlayerGui.ScreenGui.RewardsPopUp.AmuletFrame.InfoNew.Text, "[^\r\n]+") do
		table.insert(list2, part)
	end
	if not State.amulets then
		State.amulets = HttpService:JSONDecode(fetchAsset("amulets.json"))
	end
	local amulet = State.amulets[amuletName]
	local done = nil
	for _, list in pairs(list) do
		for key, entry in pairs(list) do
			if key ~= "Amount" and entry[1] then
				done = true
			else
				continue
			end
			break
		end
	end
	if not done then
		Gui.Notify("Auto " .. amulet, "No mods configured")
		return
	end
	for key, list in pairs(list) do
		local entry = amulet[tonumber(string.match(key, "%d+"))]
		local selectValue = entry and entry.Select or 1
		local count = 0
		local count2 = 0
		for key, entry in pairs(list) do
			if key ~= "Amount" and entry[1] then
				count += 1
				if entry[2] then
					count2 += 1
				end
			end
		end
		if selectValue < count2 then
			Gui.Notify("Auto " .. amulet, "Required mods exceed pool amount")
			return
		end
		if count > 0 then
			if selectValue >= count then
				selectValue = count
			end
			local selectValue2 = 0
			for key, entry in pairs(list) do
				if key ~= "Amount" and entry[1] then
					for _, text in ipairs(list2) do
						if string.match(text, "%s(.+)") == string.match(key, "%s(.+)")
							and amuletPassive(text) == amuletPassive(key) then
							local matched = string.match(string.gsub(text, ",", ""), "([x+%-]?%d+%.?%d*)(%%?) (.+)")
							if matched then
								local number = tonumber(string.sub(matched, 2)) or tonumber(matched)
								if string.find(text, "%", 1, true) then
									number /= 100
								end
								if entry[3] <= number then
									selectValue2 += 1
									break
								end
								if entry[2] then
									return
								end
								continue
							end
							if string.match(text, "%+Passive: (.+)") then
								selectValue2 += 1
								break
							end
						end
					end
				end
				if selectValue2 == selectValue then
					break
				end
			end
			if selectValue2 ~= selectValue then
				return
			end
		end
	end
	return true
end

function handleAmulet(frame)
	local function confirmQuestion(amuletBox)
		local questionBox = LocalPlayer.PlayerGui.ScreenGui.QuestionBox
		local yesButton = amuletBox.YesButton
		local startTime = os.clock()
		while not questionBox.Visible and os.clock() - startTime < 2 do
			Interface:pressButton(yesButton, true, true)
		end
		if questionBox.Visible then
			local yesButton = questionBox.Box.YesButton
			while questionBox.Visible do
				Interface:pressButton(yesButton, true, true)
			end
		end
	end

	local rewardsPopUp = LocalPlayer.PlayerGui.ScreenGui.RewardsPopUp
	local text = rewardsPopUp.AmuletFrame.Title.Text
	if Settings.amulet.ant and string.find(text, "Ant Amulet") ~= nil then
		local slot = "ant"
		if not Settings.amulet[slot .. "2"] and Settings.amulet[slot .. "4"]
			and (string.find(text, Settings.amulet[slot .. "3"]) and amuletMatches(Settings.amulet[slot .. "4"], text)) then
			confirmQuestion(rewardsPopUp)
			return
		end
		local noButton = rewardsPopUp.NoButton
		while (not frame or not frame.Visible) and rewardsPopUp.Visible do
			Interface:pressButton(noButton, true, true)
		end
	elseif Settings.amulet.kb and string.find(text, "King Beetle Amulet") ~= nil then
		local slot = "kb"
		if not Settings.amulet[slot .. "2"] and Settings.amulet[slot .. "4"]
			and (string.find(text, Settings.amulet[slot .. "3"]) and amuletMatches(Settings.amulet[slot .. "4"], text)) then
			confirmQuestion(rewardsPopUp)
			return
		end
		local noButton = rewardsPopUp.NoButton
		while (not frame or not frame.Visible) and rewardsPopUp.Visible do
			Interface:pressButton(noButton, true, true)
		end
	elseif Settings.amulet.rbc and string.find(text, "Cog Amulet") ~= nil then
		local slot = "rbc"
		if not Settings.amulet[slot .. "2"] and Settings.amulet[slot .. "4"]
			and (string.find(text, Settings.amulet[slot .. "3"]) and amuletMatches(Settings.amulet[slot .. "4"], text)) then
			confirmQuestion(rewardsPopUp)
			return
		end
		local noButton = rewardsPopUp.NoButton
		while (not frame or not frame.Visible) and rewardsPopUp.Visible do
			Interface:pressButton(noButton, true, true)
		end
	elseif Settings.amulet.sb and string.find(text, "Stick Bug Amulet") ~= nil then
		local a5 = "sb"
		if not Settings.amulet[a5 .. "2"] and Settings.amulet[a5 .. "4"]
			and (string.find(text, Settings.amulet[a5 .. "3"]) and amuletMatches(Settings.amulet[a5 .. "4"], text)) then
			confirmQuestion(rewardsPopUp)
			return
		end
		local noButton = rewardsPopUp.NoButton
		while (not frame or not frame.Visible) and rewardsPopUp.Visible do
			Interface:pressButton(noButton, true, true)
		end
	elseif Settings.amulet.snail and string.find(text, "Shell Amulet") ~= nil then
		local a5 = "snail"
		if not Settings.amulet[a5 .. "2"] and Settings.amulet[a5 .. "4"]
			and (string.find(text, Settings.amulet[a5 .. "3"]) and amuletMatches(Settings.amulet[a5 .. "4"], text)) then
			confirmQuestion(rewardsPopUp)
			return
		end
		local noButton = rewardsPopUp.NoButton
		while (not frame or not frame.Visible) and rewardsPopUp.Visible do
			Interface:pressButton(noButton, true, true)
		end
	end
end
