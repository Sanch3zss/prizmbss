questLists = {
	["Black Bear"] = "blackbear",
	["Mother Bear"] = "motherbear",
	["Panda Bear"] = "pandabear",
	["Science Bear"] = "sciencebear",
	["Dapper Bear"] = "dapperbear",
	["Spirit Bear"] = "spiritbear",
}

function GameEvents.ClientCall(eventName, text)
	if eventName ~= "CompleteQuest" and eventName ~= "CompleteQuestFromPool" then
		return
	end
	setthreadidentity(8)
	local stats = Webhook.stats
	stats["Quests Done"] = stats["Quests Done"] + 1
	local displayName = text
	local find
	if eventName == "CompleteQuest" then
		local quest = secureCall(Game.Quests.Get, nil, text)
		if quest then
			displayName = quest.DisplayName or text
			text = quest.NPC or text
		end
	else
		find = Game:Cache({ "Totals", "QuestPoolCounts", text })
	end
	if not find then
		local listName = questLists[text]
		find = listName and table.find(Quests[listName], displayName) or 0
	end
	if eventName == "CompleteQuestFromPool" then
		local stats = Game:Cache({ "Quests", "PoolLastQuests", text })
		local result = secureCall(Game.Quests.Get, nil, stats)
		displayName = result.DisplayName or result.Name
	end
	local send = Webhook.Send
	local text2 = string.gsub(string.gsub(displayName, text .. ": ", ""), "Bear 2", "Bear")
	local allowed = text == "Polar Bear"
		and "Polar Power: " .. string.gsub(Buffs.PolarBear.Text, "x", "") .. " <:PolarPower:1290695100439072798>" or "Total " .. string.gsub(text, "Bear 2", "Bear") .. " Quests: " .. find
	send(text2, allowed .. "\nTimestamp: <t:" .. os.time() .. ":R>")
end

function GameEvents.StationSpawn(station)
	Objects.marks[station.Id] = { Position = station.Model.Base.Position, Size = Vector2.new(station.Radius, 0) }
	local startTime = os.clock()
	while not station.Model:FindFirstChild("Sign") and os.clock() - startTime < 1 do
		RunService.Heartbeat:Wait()
	end
	if Objects and station.Model.Sign.FrontDecal.Texture == "http://www.roblox.com/asset/?id=8173559749" then
		Objects.precisemark[station.Id] = true
		return
	end
end
