function walkTo(position, precise, radius)
	if getHumanoid().Health == 0 then
		error("return", 0)
	end
	local done
	if radius == 0 then
		local startTime
		getHumanoid():MoveTo(position)
		startTime, done = os.clock()
		Connections:Add("movetofinished", getHumanoid().MoveToFinished:Connect(function()
			done = true
			Connections:Cancel("movetofinished")
		end))
		if precise == true then
			precise = 2 + distanceTo(position, true) / getHumanoid().WalkSpeed
		end
		while not done do
			if os.clock() - startTime < (precise or 5) and getHumanoid().Health > 0 then
				if radius == 0 then
					RunService.Heartbeat:Wait()
					continue
				end
				if distanceTo(position, true) > (radius or 5) then
					RunService.Heartbeat:Wait()
					continue
				end
			end
			break
		end
		if radius == 0 then
			if (precise or 5) > os.clock() - startTime then
				return
			end
		elseif (radius or 5) >= distanceTo(position, true) then
			if (precise or 5) > os.clock() - startTime then
				return
			end
		end
	else
		local startTime
		if distanceTo(position, true) < (radius or 5) then
			return
		end
		getHumanoid():MoveTo(position)
		startTime, done = os.clock()
		Connections:Add("movetofinished", getHumanoid().MoveToFinished:Connect(function()
			done = true
			Connections:Cancel("movetofinished")
		end))
		if precise == true then
			precise = 2 + distanceTo(position, true) / getHumanoid().WalkSpeed
		end
		while not done do
			if os.clock() - startTime < (precise or 5) and getHumanoid().Health > 0 then
				if radius == 0 then
					RunService.Heartbeat:Wait()
					continue
				end
				if distanceTo(position, true) > (radius or 5) then
					RunService.Heartbeat:Wait()
					continue
				end
			end
			break
		end
		if radius == 0 then
			if (precise or 5) > os.clock() - startTime then
				return
			end
		elseif (radius or 5) >= distanceTo(position, true) then
			if (precise or 5) <= os.clock() - startTime then
				error("return", 0)
				return
			end
			return
		end
		error("return", 0)
		return
	end
	error("return", 0)
end

function useCannon(fieldName, buttonText, retried)
	local toy = workspace.Toys[fieldName]
	if distanceTo(toy.Platform.Position) < 12 then
		if Interface:pressActivateButton() == buttonText then
			secureCall(Game.Toys, LocalPlayer, toy)
			task.wait(fieldName == "Red Cannon" and 0.1 or 1)
			return
		end
		Controls["Use Red Cannon"].Set(false)
	else
		if not retried then
			walkTo(toy.Platform.Position, true, 8)
			useCannon(fieldName, buttonText, true)
			return
		end
		task.wait(0.5)
	end
	error("return", 0)
end

function enableCannonLinks(enable)
	if enable and not State.cannon then
		State.cannon = true
		for key, cannonLink in pairs(cannonLinks) do
			for key2, label in pairs(cannonLink) do
				navLinks[key][key2] = { bidirectional = false, label = label }
			end
		end
	elseif not enable and State.cannon then
		State.cannon = nil
		for key, cannonLink in pairs(cannonLinks) do
			for key2 in pairs(cannonLink) do
				navLinks[key][key2] = nil
			end
		end
	end
end

function enableJumpLinks(enable)
	if enable and not State.jump then
		State.jump = true
		for key, jumpLink in pairs(jumpLinks) do
			for key2, label in pairs(jumpLink) do
				navLinks[key][key2] = { bidirectional = false, label = label }
			end
		end
	elseif not enable and State.jump then
		State.jump = nil
		for key, jumpLink in pairs(jumpLinks) do
			for key2 in pairs(jumpLink) do
				navLinks[key][key2] = nil
			end
		end
	end
end
