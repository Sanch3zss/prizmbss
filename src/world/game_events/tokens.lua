function GameEvents.TokenSpawn(token)
	if Settings.detected.fastraretween and not State.stop and (not State.fasttween and not State.stopfasttween)
		and (State.rares[string.match(token.Icon, "%d+")] or State.rares.Sticker and token.Rainbow) then
		local distance = distanceTo(token.Pos)
		local tween = TweenService:Create(getRoot(), TweenInfo.new(distance / 200, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { CFrame = CFrame.new(token.Pos) })
		stopMovement()
		State.fasttween = true
		tween:Play()
		threadCount += 1
		Threads:Add(threadCount, function()
			tween.Completed:Wait()
			task.wait(distance > 200 and 0.3 or 0.1)
			State.fasttween = nil
		end)
		return
	end
	if token.Icon ~= "rbxassetid://1629547638" then
		local options = { Name = true, ID = token.ID, Position = token.Pos, Rainbow = token.Rainbow, Icon = token.Icon }
		threadCount += 1
		Objects.tokens[options] = os.clock()
		Inventory.TrackLoot(token.Icon, token.Pos)
		Threads.list[threadCount] = task.delay(token.Dur, function()
			if Objects then
				Objects.tokens[options] = nil
				Objects.passedtokens[options] = nil
				return
			end
		end)
		return
	end
	local options = { Name = true, ID = token.ID, Position = token.Pos, Rainbow = token.Rainbow, Icon = token.Icon }
	threadCount += 1
	Objects.tokenlink[options] = true
	Threads.list[threadCount] = task.delay(token.Dur, function()
		if Objects then
			Objects.tokenlink[options] = nil
			Objects.passedtokens[options] = nil
			return
		end
	end)
end

function GameEvents.TokenCollect(collected)
	for _, group in ipairs({ Objects.tokens, Objects.tokenlink, Objects.passedtokens }) do
		for token in pairs(group) do
			if token.Name == true and token.ID == collected.ID then
				token.Collected = true
				group[token] = nil
			end
		end
	end
end

function GameEvents:DupedTokenSpawn(token)
	local options = { Name = true, ID = token.ID, Position = token.Pos, Icon = token.Icon, Start = os.clock() }
	local entry = self.dupedmap[token.Icon] or "dupedtokens"
	Objects[entry][token.ID] = options
	threadCount += 1
	Threads.list[threadCount] = task.delay(token.EndTime - workspace.ServerTime.Value, function()
		if Objects then
			Objects[entry][token.ID] = nil
			return
		end
	end)
end

function GameEvents.DupedTokenDestroy(dupedtokenName)
	Objects.dupedbear[dupedtokenName] = nil
	Objects.dupedsmiley[dupedtokenName] = nil
	Objects.dupedtokens[dupedtokenName] = nil
end

function GameEvents.DupedTokenCharge(dupedtokenName)
	local entry = Objects.dupedbear[dupedtokenName] or Objects.dupedsmiley[dupedtokenName] or Objects.dupedtokens[dupedtokenName]
	if not entry then
		return
	end
	entry.ChargeStart = os.clock()
end

function GameEvents.DupedTokenUncharge(dupedtokenName)
	local entry = Objects.dupedbear[dupedtokenName] or Objects.dupedsmiley[dupedtokenName] or Objects.dupedtokens[dupedtokenName]
	if not entry then
		return
	end
	entry.ChargeStart = nil
end
