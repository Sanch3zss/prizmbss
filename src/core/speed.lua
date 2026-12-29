function originalSpeed()
	local stats = Game:Cache({ "ModifierCaches", "Value" })
	return stats and stats.PlayerMovespeed and stats.PlayerMovespeed._
end

function getGameSpeed()
	local current = getHumanoid().WalkSpeed
	if not State.ownspeed then
		State.ownspeed = current
	elseif current ~= State.ownspeed and current ~= State.gamespeed then
		State.gamespeed = current
	end
	return State.gamespeed or originalSpeed()
end

function setWalkSpeed(speed)
	local humanoid = getHumanoid()
	getGameSpeed()
	humanoid.WalkSpeed = speed
	State.ownspeed = humanoid.WalkSpeed
end

function applyWalkSpeed()
	local gameSpeed = getGameSpeed()
	local walkspeed = Settings.vars.walkspeed
	if State.traveluntil and State.traveluntil > os.clock() then
		walkspeed = Settings.vars.travelspeed
	elseif Settings.vars.walkdynamic then
		if not gameSpeed then
			return
		end
		walkspeed = math.min(gameSpeed * Settings.vars.walkspeed2, Settings.vars.walkspeedmax)
	end
	walkspeed = math.max(walkspeed, gameSpeed or 0)
	if State.pathspeedcap then
		walkspeed = math.min(walkspeed, State.pathspeedcap)
	end
	if math.abs(getHumanoid().WalkSpeed - walkspeed) > 0.01 then
		setWalkSpeed(walkspeed)
	end
end
