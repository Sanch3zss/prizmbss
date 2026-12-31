function waitUntilGone(target, group, radius, keepWaiting, follow, tween, underCloud, byId)
	if not tween and (radius or 5) < distanceTo(target.Position, true) then
		getHumanoid():MoveTo(target.Position)
	end
	local startTime = os.clock()
	if tween then
		TweenService:Create(getRoot(), TweenInfo.new(distanceTo(target.Position) / 400, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { CFrame = CFrame.new(target.Position) }):Play()
	end
	local jump = false
	while true do
		if (not underCloud or (Buffs.Cloud and Buffs.Cloud.Size.Y.Scale or 0) < 0.8) and RunService.Heartbeat:Wait() then
			if target.Name == true or target.Parent then
				if target.Name == true and group then
					if (byId or Objects[group][target]) and (not byId or Objects[group][target.ID])
						and (keepWaiting and 5 or 3) >= os.clock() - startTime and (keepWaiting or distanceTo(target.Position, true) >= (radius or 5)) then
						if not tween and ((follow and (not underCloud or distanceTo(target.Position, true) > 6)) or distanceTo(target.Position, true) >= (radius or 5)) then
							getHumanoid():MoveTo(target.Position)
						end
						continue
					end
				elseif (keepWaiting and 5 or 3) >= os.clock() - startTime then
					if keepWaiting or distanceTo(target.Position, true) >= (radius or 5) then
						if not tween and ((follow and (not underCloud or distanceTo(target.Position, true) > 6)) or distanceTo(target.Position, true) >= (radius or 5)) then
							getHumanoid():MoveTo(target.Position)
						end
						continue
					end
				end
			end
			jump = true
		end
		break
	end
	if not jump then
		return
	end
	if group then
		if group == "flames" then
			return true
		end
		Objects[group][target.Name == true and byId and target.ID or target] = nil
		return true
	end
	usedCrosshairs[target] = true
	task.delay(3, function()
		usedCrosshairs[target] = nil
	end)
	return true
end

function collectPetal(petal, options)
	local startTime = os.clock()
	local size = Objects.petals[petal]
	while Objects.petals[petal] and (petal.Name == true or petal.Size == size) and os.clock() - startTime < 10
		and getHumanoid().Health > 0 and (not options.avoid or not crossesDanger(petal.Position, options.avoid)) do
		local distance = distanceTo(petal.Position, true)
		if petal.Name == true and distance < 3 and petalHeight(petal) < getRoot().Position.Y + 2 then
			break
		end
		if distance > 1 then
			getHumanoid():MoveTo(petal.Position)
		end
		RunService.Heartbeat:Wait()
	end
	Objects.petals[petal] = nil
	return true
end

function collectLob(lob, options)
	local startTime = os.clock()
	local lastPos = nil
	while Objects.lobs[lob.ID] == lob and updateLob(lob) and os.clock() - startTime < 8
		and (lob.GroundBounces > 0 or workspace:GetServerTimeNow() <= lob.LandTime + 0.25)
		and getHumanoid().Health > 0 and (not options.avoid or not crossesDanger(lob.Position, options.avoid)) do
		local pos = lob.Position
		if distanceTo(pos, true) > 2.5 or (lastPos and (pos - lastPos).Magnitude > 1) then
			getHumanoid():MoveTo(pos)
			lastPos = pos
		end
		RunService.Heartbeat:Wait()
	end
	return true
end

function waitAtTarget(token)
	local startTime = os.clock()
	while RunService.Heartbeat:Wait() do
		if token.Parent and os.clock() - startTime <= 3 and distanceTo(token.Position, true) >= 2 then
			getHumanoid():MoveTo(token.Position)
			continue
		end
		usedCrosshairs[token] = true
		task.delay(1, function()
			usedCrosshairs[token] = nil
		end)
		return true
	end
end
