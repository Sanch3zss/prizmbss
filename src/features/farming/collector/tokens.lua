function triangulateToken()
	local x = fieldSize.X
	local z = fieldSize.Z
	local ratio = fieldCenter.Z - z / 2
	local position = Vector3.new(fieldCenter.X - x / 2, getRoot().Position.Y, ratio)
	local ratio2 = fieldCenter.Z + z / 2
	local position2 = Vector3.new(fieldCenter.X + x / 2, getRoot().Position.Y, ratio2)
	local ratio3 = fieldCenter.Z + z / 2
	local position3 = Vector3.new(fieldCenter.X - x / 2, getRoot().Position.Y, ratio3)
	local ratio4 = fieldCenter.Z - z / 2
	local position4 = Vector3.new(fieldCenter.X + x / 2, getRoot().Position.Y, ratio4)
	local distance = distanceTo(position)
	if distanceTo(position2) >= distance then
		position = position2
	end
	local distance2 = distanceTo(position3)
	if distanceTo(position) >= distance2 then
		position3 = position
	end
	local distance3 = distanceTo(position4)
	if distanceTo(position3) >= distance3 then
		position4 = position3
	end
	if distanceTo(position4) > 4 then
		getHumanoid():MoveTo(position4)
	end
	local startTime = os.clock()
	while os.clock() - startTime < 3 and RunService.Heartbeat:Wait() do
		task.wait(0.2)
		local done = nil
		for object in pairs(Objects.triangulate) do
			done = true
		end
		if not done then
			break
		end
	end
	return true
end

function collectDupedToken(token, group)
	if distanceTo(token.Position, true) > 4 then
		getHumanoid():MoveTo(token.Position)
	end
	local startTime = os.clock()
	while RunService.Heartbeat:Wait() do
		if os.clock() - startTime > 6 or token.Name ~= true and not token.Parent
			or token.Name == true and not Objects[group][token.ID] or token.Name ~= true and token.Attachment.BillboardGuiBack.FrontCircle1.Rotation < 90 then
			Objects[group][token] = nil
			return true
		end
		if token.Name == true and token.ChargeStart then
			local chargeStart = token.ChargeStart
			if os.clock() - chargeStart > 1 then
				Objects[group][token] = nil
				return true
			end
		end
	end
end

function slowDown()
	local gameSpeed = getGameSpeed()
	if gameSpeed then
		State.slowuntil = os.clock() + 0.5
		if getHumanoid().WalkSpeed > gameSpeed then
			setWalkSpeed(gameSpeed)
		end
	end
end

function speedUp()
	if State.slowuntil then
		State.slowuntil = nil
		if Settings.vars.walkspeedenabled then
			applyWalkSpeed()
		end
	end
end

function collectLinkToken(token)
	getHumanoid():MoveTo(token.Position)
	local startTime = os.clock()
	local tries = Inventory.tokenTries[token] or 0
	local giveUpAt = startTime + math.min(1.5 + distanceTo(token.Position, true) / math.max(getHumanoid().WalkSpeed, 16), 8)
	local stayTime = 0.1 + tries * 0.25
	local touchTime = nil
	local runsThrough = getHumanoid().WalkSpeed <= 50
	local lastPosition, movedAt, detourUntil = getRoot().Position, startTime, nil

	local function walkAroundObstacle()
		local position = getRoot().Position
		if detourUntil then
			if os.clock() > detourUntil then
				detourUntil = nil
				lastPosition, movedAt = position, os.clock()
				getHumanoid():MoveTo(token.Position)
			end
		elseif (position - lastPosition).Magnitude > 1 then
			lastPosition, movedAt = position, os.clock()
			getHumanoid():MoveTo(token.Position)
		elseif os.clock() - movedAt > 0.25 then
			local flatOffset = (token.Position - position) * Vector3.new(1, 0, 1)
			if flatOffset.Magnitude > 0.1 then
				local direction = flatOffset.Unit
				local side = Vector3.new(-direction.Z, 0, direction.X) * (if tries % 2 == 0 then 1 else -1)
				local duration = math.min(10 / math.max(getHumanoid().WalkSpeed, 16), 0.6)
				detourUntil = os.clock() + duration
				giveUpAt = math.min(giveUpAt + duration, startTime + 8)
				getHumanoid():MoveTo(position + side * 12)
			else
				getHumanoid():MoveTo(token.Position)
			end
		else
			getHumanoid():MoveTo(token.Position)
		end
	end

	while RunService.Heartbeat:Wait() and (token.Name == true or token.Parent) and distanceTo(token.Position) <= 200 do
		local distance = distanceTo(token.Position, true)
		if Settings.vars.tokenspeed and Settings.vars.walkspeedenabled and distance < 8 then
			slowDown()
		end
		if distance < 4 then
			touchTime = touchTime or os.clock()
			getHumanoid():MoveTo(token.Position)
		else
			if touchTime and distance > 6 then
				touchTime = nil
			end
			walkAroundObstacle()
		end
		local collected = Inventory.IsCollected(token)
		local leaveTime = 3 / math.max(getHumanoid().WalkSpeed, 16)
		local canPass = touchTime and runsThrough and distance < 1.5 and os.clock() - touchTime + leaveTime >= stayTime
		local passed = touchTime and (canPass or os.clock() - touchTime > 1)
		if collected then
			speedUp()
			Objects.tokenlink[token] = nil
			Objects.tokens[token] = nil
			return true
		end
		if passed or not touchTime and os.clock() > giveUpAt then
			speedUp()
			Inventory.PassToken(token)
			return true
		end
	end
	speedUp()
end

function collectTarget(options)
	local kind, target = pickTarget(options)
	if kind == "Token" then
		return collectLinkToken(target)
	elseif kind == "Shower" then
		return waitUntilGone(target, "showers", 5, true, nil, Settings.detected.fastshowertween)
	elseif kind == "Combo Coconut" then
		return waitUntilGone(target, "combococonuts", 10, true, nil, Settings.detected.fastcoconuttween)
	elseif kind == "Coconut" then
		return waitUntilGone(target, "coconuts", 10, true, nil, Settings.detected.fastcoconuttween)
	elseif kind == "Lob" then
		return collectLob(target, options)
	elseif kind == "Precise Convert" then
		return standInCrosshair(target, options)
	elseif kind == "Precise Mark Convert" then
		return standInCrosshair(target, options, true)
	elseif kind == "Precise Mark" then
		return walkOntoCrosshair(target, true)
	elseif kind == "Precise" then
		return walkOntoCrosshair(target)
	elseif kind == "Puppy Ball" then
		return waitAtTarget(target)
	elseif kind == "Duped Smiley" then
		return collectDupedToken(target, "dupedsmiley")
	elseif kind == "Duped Bear" then
		return collectDupedToken(target, "dupedbear")
	elseif kind == "Duped" then
		return collectDupedToken(target, "dupedtokens")
	elseif kind == "Petal" then
		return collectPetal(target, options)
	elseif kind == "Cloud" then
		return waitUntilGone(target, nil, 10, true, true, nil, true)
	elseif kind == "Fuzz" then
		return waitUntilGone(target, "fuzzbombs", 2, nil, true)
	elseif kind == "Bubble" then
		return waitUntilGone(target, "bubbles", 8.5, nil, nil, nil, nil, true)
	elseif kind == "Flame" then
		return waitUntilGone(target, "flames")
	elseif kind == "Triangulate" then
		return triangulateToken()
	elseif kind then
		return waitUntilGone(target)
	end
end

function farmStep(options)
	if not collectTarget(options) and not options.ignoreflower and (not nextMoveTime or os.clock() > nextMoveTime) then
		local underBalloon = not options.loot and not options.skipoverlap
			and Settings.autofarm.farmballoons2 and Overlap.itemtype == "balloons" and Overlap.center
			and fieldPart and fieldAt(Overlap.center) == fieldPart
		local point
		if underBalloon then
			local angle = math.random() * math.pi * 2
			local radius = distanceTo(Overlap.center, true) > 14 and math.random(0, 5) or math.random(3, 10)
			local candidate = Vector3.new(
				Overlap.center.X + math.cos(angle) * radius,
				getRoot().Position.Y,
				Overlap.center.Z + math.sin(angle) * radius
			)
			point = fieldAt(candidate) == fieldPart and candidate or Vector3.new(Overlap.center.X, getRoot().Position.Y, Overlap.center.Z)
		else
			point = randomFieldPoint(options)
		end
		if point and (underBalloon or options.loot or options.skipoverlap or not Settings.autofarm.farmballoons2 and not Settings.autofarm.farmmarks
			or Overlap:check(point)) then
			local distance = distanceTo(point, true)
			if distance <= 5 then
				nextMoveTime = os.clock() + 0.2
				return
			end
			local ratio = distance / math.max(getHumanoid().WalkSpeed, 16)
			local startTime = os.clock()
			if ratio > 1 then
				ratio = 1
			end
			nextMoveTime = startTime + ratio
			getHumanoid():MoveTo(point)
			return
		end
		nextMoveTime = os.clock() + 0.2
	end
end
