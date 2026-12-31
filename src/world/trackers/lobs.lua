-- Sanch3zss

local lobPathModule = ReplicatedStorage:FindFirstChild("LobPath")
local okLobPath, LobPath = pcall(function()
	return lobPathModule and require(lobPathModule)
end)
if not okLobPath then
	LobPath = nil
end

local function wallsFrom(walls)
	if type(walls) ~= "table" then
		return nil
	end
	for _, key in ipairs({ "MinX", "MaxX", "MinZ", "MaxZ" }) do
		if type(walls[key]) ~= "number" then
			return nil
		end
	end
	return walls
end

local function computeLanding(lob)
	if not LobPath or not lob.Flight then
		return
	end
	local flight = lob.Flight
	local startTime = lob.StartTime
	local walls = lob.Walls
	local wallBounces = lob.WallBounces
	if walls then
		for _ = 1, LobPath.MAX_TURNS_A_STEP do
			local okTurn, turnKind, t = pcall(LobPath.NextTurn, flight, lob.Radius, walls, false)
			if not okTurn or turnKind ~= "Wall" or not t then
				break
			end
			local okRef, pos, vel = pcall(LobPath.Reflect, flight, t, walls, lob.Radius)
			if not okRef or not pos or not vel then
				break
			end
			if wallBounces then
				wallBounces -= 1
				if wallBounces <= 0 then
					walls = nil
				end
			end
			flight = LobPath.MakeFrom(pos, vel, flight.Gravity, flight.FloorY, flight.TopY)
			startTime += t
			if not walls then
				break
			end
		end
	end
	local catchAge = lob.GroundBounces > 0 and LobPath.LandAge(flight, lob.Radius) or flight.TimeFloor
	lob.Position = LobPath.CatchSpotAt(flight, catchAge)
	lob.CatchStart = startTime + flight.TimeUp
	lob.LandTime = startTime + catchAge
	lob.ExpireTime = startTime + flight.TimeEnd + (lob.MayBounce and 1 or 0)
end

function updateLob(lob)
	if not lob or not Objects or Objects.lobs[lob.ID] ~= lob then
		return false
	end
	local now = workspace:GetServerTimeNow()
	if LobPath and lob.Flight and (lob.Walls or lob.GroundBounces > 0) then
		local changed = false
		for _ = 1, LobPath.MAX_TURNS_A_STEP do
			local okTurn, turnKind, t = pcall(LobPath.NextTurn, lob.Flight, lob.Radius, lob.Walls, lob.GroundBounces > 0)
			if not okTurn or not turnKind or not t or now - lob.StartTime < t then
				break
			end
			local pos, vel
			if turnKind == "Land" then
				local okReb, _, rPos, rVel = pcall(LobPath.Rebound, lob.Flight, lob.Radius)
				if not okReb or not rPos or not rVel then
					lob.GroundBounces = 0
					break
				end
				pos, vel = rPos, rVel
				lob.GroundBounces -= 1
			else
				local okRef, rPos, rVel = pcall(LobPath.Reflect, lob.Flight, t, lob.Walls, lob.Radius)
				if not okRef or not rPos or not rVel then
					lob.Walls = nil
					break
				end
				pos, vel = rPos, rVel
				if lob.WallBounces then
					lob.WallBounces -= 1
					if lob.WallBounces <= 0 then
						lob.Walls = nil
					end
				end
			end
			lob.Flight = LobPath.MakeFrom(pos, vel, lob.Flight.Gravity, lob.Flight.FloorY, lob.Flight.TopY)
			lob.StartTime += t
			changed = true
		end
		if changed then
			computeLanding(lob)
		end
	end
	if now >= lob.ExpireTime then
		Objects.lobs[lob.ID] = nil
		return false
	end
	return true
end

Connections:Add("lobs", ReplicatedStorage.Events.LocalFX.OnClientEvent:Connect(function(effect, data)
	if effect ~= "Lob" or type(data) ~= "table" or not Objects then
		return
	end
	if data.Caught ~= nil then
		Objects.lobs[data.Caught] = nil
		return
	end
	if data.Bounce ~= nil then
		local lob = Objects.lobs[data.Bounce]
		if not lob or not LobPath then
			return
		end
		if typeof(data.Pos) ~= "Vector3" or typeof(data.Velocity) ~= "Vector3" or type(data.Gravity) ~= "number" then
			return
		end
		local flight = lob.Flight
		local startTime = data.StartTime or workspace:GetServerTimeNow()
		local floorY = type(data.FloorY) == "number" and data.FloorY or (flight and flight.FloorY or data.Pos.Y - 3)
		local topY = type(data.TopY) == "number" and data.TopY or (flight and flight.TopY or floorY)
		lob.Flight = LobPath.MakeFrom(data.Pos, data.Velocity, data.Gravity, floorY, topY)
		lob.StartTime = startTime
		if type(data.GroundBounces) == "number" and data.GroundBounces >= 0 then
			lob.GroundBounces = math.floor(data.GroundBounces)
		end
		if type(data.WallBounces) == "number" then
			lob.WallBounces = math.floor(data.WallBounces)
			if lob.WallBounces <= 0 then
				lob.Walls = nil
			end
		end
		computeLanding(lob)
		return
	end
	if data.ID == nil or typeof(data.Start) ~= "Vector3" or typeof(data.Goal) ~= "Vector3" then
		return
	end
	local now = workspace:GetServerTimeNow()
	for id, existing in pairs(Objects.lobs) do
		if existing.GroundBounces <= 0 and now >= existing.ExpireTime then
			Objects.lobs[id] = nil
		end
	end
	local startTime = data.StartTime or now
	local floorY = data.FloorY or data.Start.Y - 3
	local groundBounces = (type(data.GroundBounces) == "number" and data.GroundBounces >= 1) and math.floor(data.GroundBounces) or 0
	local wallBounces = (type(data.WallBounces) == "number" and data.WallBounces >= 1) and math.floor(data.WallBounces) or nil
	local diameter = (type(data.Size) == "number" and data.Size > 0) and data.Size or (LobPath and LobPath.BALL_DIAMETER or 3.85)
	local flight = LobPath and LobPath.Make(data.Start, data.Goal, floorY, data.TopY, data.PeakHeight, data.FlightTime) or nil
	local flightTime = data.FlightTime or (LobPath and LobPath.FLIGHT_TIME or 2)
	local lob = {
		Name = true,
		ID = data.ID,
		Position = Vector3.new(data.Goal.X, (data.TopY or floorY) + 3, data.Goal.Z),
		Flight = flight,
		StartTime = startTime,
		Radius = diameter * 0.5,
		Reach = LobPath and LobPath.Reach(diameter) or (diameter * 0.5 + 7.1),
		GroundBounces = groundBounces,
		Walls = wallsFrom(data.Walls),
		WallBounces = wallBounces,
		MayBounce = data.MayBounce and true or false,
		IsItem = data.Item and true or false,
		CatchStart = startTime + flightTime * 0.5,
		LandTime = startTime + flightTime,
		ExpireTime = startTime + flightTime + (data.MayBounce and 1.5 or 0.5),
	}
	if flight then
		computeLanding(lob)
	end
	if lob.GroundBounces <= 0 and now >= lob.ExpireTime then
		return
	end
	Objects.lobs[data.ID] = lob
end))
