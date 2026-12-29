MemoryMatch = {
	blacklist = {},
	Get = function(list, opened, matched, number, visibleOnly)
		local count = 0
		local list2 = nil
		local secondCard = nil
		for index, entry in ipairs(list) do
			if not opened[index] then
				local objCard = entry.StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
				local number2
				if objCard.ObjContent.ObjImage:FindFirstChild("TextCount") then
					local text = string.gsub(objCard.ObjContent.ObjImage.TextCount.Text, "x", "")
					number2 = tonumber(text) or 1
				else
					number2 = 1
				end
				local matched2 = string.match(objCard.ObjContent.ObjImage.Image, "%d+")
				if matched ~= "3690982763"
					and (matched == matched2 and (number == number2 and (not visibleOnly or objCard.ObjBorder.Visible))) then
					count += 1
					if list2 then
						return count, list2, { entry, index }
					end
					list2 = { entry, index }
				end
			end
			secondCard = nil
		end
		return count, list2, secondCard
	end,
	Do = function(matcher, matchFrame, toyName, list)
		local countLabel = matchFrame.ChancesFrame.CountLabel
		local list2 = {}
		for _, entry in ipairs(list) do
			local objCard = entry.StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
			local number
			if objCard.ObjContent.ObjImage:FindFirstChild("TextCount") then
				local text = string.gsub(objCard.ObjContent.ObjImage.TextCount.Text, "x", "")
				number = tonumber(text) or 1
			else
				number = 1
			end
			local matched = string.match(objCard.ObjContent.ObjImage.Image, "%d+")
			if matched ~= "3690982763" then
				local pairCount, firstCard, secondCard = matcher.Get(list, list2, matched, number, true)
				if pairCount == 2 then
					list2[firstCard[2]] = true
					list2[secondCard[2]] = true
				end
			end
		end
		local startTime = os.clock()
		local upvalue = debug.getupvalue(Game.MemoryMatchManager, 2)
		if not upvalue then
			Console.warn("Active memory match game is nil")
			return
		end
		local count
		while true do
			local inputActive = upvalue.Grid.InputActive
			count = 0
			if inputActive or os.clock() - startTime >= 4 then
				break
			end
			RunService.Heartbeat:Wait()
		end
		while countLabel.Text ~= "0" and #list > 0 do
			count += 1
			local list3 = {}
			local firstPick = nil
			local secondPick = nil
			for index, entry in ipairs(list) do
				if not list2[index] then
					local objCard = entry.StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
					local number
					if objCard.ObjContent.ObjImage:FindFirstChild("TextCount") then
						local text = string.gsub(objCard.ObjContent.ObjImage.TextCount.Text, "x", "")
						number = tonumber(text) or 1
					else
						number = 1
					end
					local matched = string.match(objCard.ObjContent.ObjImage.Image, "%d+")
					if matched ~= "3690982763" then
						local pairCount, firstCard, secondCard = matcher.Get(list, list2, matched, number, false)
						if countLabel.Text ~= "1" and pairCount == 1 or matcher.blacklist[matched] then
							list3[entry] = true
						elseif pairCount == 2 then
							firstPick = firstCard
							secondPick = secondCard
						end
					end
				end
			end
			if firstPick and secondPick then
				local objCard = firstPick[1].StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
				local objCard2 = secondPick[1].StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
				local startTime = os.clock()
				if not objCard.ObjBorder.Visible then
					secureCall(Game.MemoryMatch, upvalue, secureCall(upvalue.Grid.GetTileAtIndex, upvalue.Grid, firstPick[2]))
					while not upvalue.Grid.InputActive and not upvalue.Finished and os.clock() - startTime < 2 do
						RunService.Heartbeat:Wait()
					end
					task.wait(0.15)
				end
				if not objCard2.ObjBorder.Visible then
					secureCall(Game.MemoryMatch, upvalue, secureCall(upvalue.Grid.GetTileAtIndex, upvalue.Grid, secondPick[2]))
					while not upvalue.Grid.InputActive and not upvalue.Finished and os.clock() - startTime < 2 do
						RunService.Heartbeat:Wait()
					end
					task.wait(0.15)
				end
				list2[firstPick[2]] = true
				list2[secondPick[2]] = true
			else
				local random = math.random(#list)
				local entry = list[random]
				local count = 0
				while list3[entry] or list2[random] do
					if count > 100 then
						error("return", 0)
					end
					count += 1
					random = math.random(#list)
					entry = list[random]
				end
				local startTime = os.clock()
				secureCall(Game.MemoryMatch, upvalue, secureCall(upvalue.Grid.GetTileAtIndex, upvalue.Grid, random))
				while not upvalue.Grid.InputActive and not upvalue.Finished and os.clock() - startTime < 2 do
					RunService.Heartbeat:Wait()
				end
				task.wait(0.15)
			end
			if count >= 20 then
				break
			end
		end
		local startTime2 = os.clock()
		while gameFrames.MinigameLayer.Visible and os.clock() - startTime2 < 6 do
			RunService.Heartbeat:Wait()
		end
		task.wait(0.1)
	end,
}
