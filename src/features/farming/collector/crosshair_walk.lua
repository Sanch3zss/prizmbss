function isCrosshairActive(crosshair)
	if crosshair.Part then
		return Objects.precise[crosshair.Part]
	end
	return Objects.precise2[crosshair.ID]
end

function isCrosshairTouched(crosshair)
	if crosshair.Part then
		return crosshairColors[crosshair.Part.Color:ToHex()] == "Touched"
	end
	return crosshair.Touched
end

function steerAroundCrosshairs(target)
	local position = getRoot().Position
	local offset = (target.Position - position) * Vector3.new(1, 0, 1)
	local distance = offset.Magnitude
	if distance < 0.1 then
		return target.Position
	end
	local direction = offset / distance
	local right = Vector3.new(-direction.Z, 0, direction.X)
	local others = {}
	local blocker = nil
	for _, crosshair in ipairs(listCrosshairs()) do
		if not crosshair.Touched and not crosshair.Mark then
			local clearance = math.clamp(((crosshair.Position - target.Position) * Vector3.new(1, 0, 1)).Magnitude - 0.5, 4.75, 7)
			local offset = crosshair.Position - position
			local ahead = offset:Dot(direction)
			local side = offset:Dot(right)
			table.insert(others, crosshair.Position)
			if ahead > 0 and ahead < distance and math.abs(side) < clearance and (not blocker or ahead < blocker.ahead) then
				blocker = { position = crosshair.Position, ahead = ahead, side = side, clearance = clearance }
			end
		end
	end
	if not blocker then
		return target.Position
	end

	local function sidePoint(sign)
		local point = blocker.position + right * sign * (blocker.clearance + 1.5)
		local free = math.abs(point.X - fieldCenter.X) < fieldSize.X / 2 and math.abs(point.Z - fieldCenter.Z) < fieldSize.Z / 2
		for _, other in ipairs(others) do
			if other ~= blocker.position and ((other - point) * Vector3.new(1, 0, 1)).Magnitude < 6 then
				free = false
			end
		end
		return point, free
	end

	local sign = blocker.side > 0 and -1 or 1
	local point, free = sidePoint(sign)
	if not free then
		local otherPoint, otherFree = sidePoint(-sign)
		if otherFree then
			return otherPoint
		end
	end
	return point
end

function walkOntoCrosshair(crosshair, avoidOthers)
	local startTime = os.clock()
	local reachedAt = nil
	State.break1 = nil
	while isCrosshairActive(crosshair) and not isCrosshairTouched(crosshair) and not State.break1
		and getHumanoid().Health > 0 and os.clock() - startTime < 4 do
		if distanceTo(crosshair.Position, true) < 2 then
			reachedAt = reachedAt or os.clock()
			if os.clock() - reachedAt > 0.5 then
				break
			end
		end
		getHumanoid():MoveTo(avoidOthers and steerAroundCrosshairs(crosshair) or crosshair.Position)
		RunService.Heartbeat:Wait()
	end
	local key = crosshair.Part or crosshair
	usedCrosshairs[key] = true
	task.delay(3, function()
		usedCrosshairs[key] = nil
	end)
	return true
end

function standInCrosshair(crosshair, options, markOnly)
	local shotAt = crosshair.Spawned + ReplicatedStorage.Config.TargetPracticeBeamDur.Value
	while true do
		walkOntoCrosshair(crosshair, markOnly)
		local best = nil
		for _, other in ipairs(listCrosshairs()) do
			if not markOnly and not other.Touched and not usedCrosshairs[other.Part or other] and isSameGroup(crosshair, other)
				and canReachCrosshair(other, options) then
				local distance = distanceTo(other.Position, true)
				if (not best or distance < best.d) and os.clock() + distance / getHumanoid().WalkSpeed < shotAt - 0.8 then
					best = { d = distance, v = other }
				end
			end
		end
		if not best then
			break
		end
		crosshair = best.v
	end
	local pollen = LocalPlayer.CoreStats.Pollen
	local lastPollen = pollen.Value
	local leaveAt = shotAt + 1.5
	while os.clock() < leaveAt and getHumanoid().Health > 0 do
		if distanceTo(crosshair.Position, true) > 1 then
			getHumanoid():MoveTo(crosshair.Position)
		end
		RunService.Heartbeat:Wait()
		if pollen.Value < lastPollen then
			leaveAt = math.max(shotAt, os.clock()) + 0.5
		end
		lastPollen = pollen.Value
	end
	if lastPollen / LocalPlayer.CoreStats.Capacity.Value * 100 >= Settings.convert.convertHoneyAt then
		State.unloadfailed = true
	end
	return true
end
