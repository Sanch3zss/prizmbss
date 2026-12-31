function collectSproutLoot(collectDrop)
	local startTime = os.clock()
	while os.clock() - startTime < 60 and RunService.Heartbeat:Wait() do
		goToField()
		if not (collectDrop or Inventory.CollectSproutToken)(startTime) then
			if os.clock() - startTime > 10 then
				return
			end
			farmStep({ loot = true })
		end
	end
end

do
	local function flatPosition(position)
		return Vector3.new(position.X, fieldCenter.Y, position.Z)
	end

	local function insideField(position)
		local x, z = fieldSize.X / 2, fieldSize.Z / 2
		return Vector3.new(
			math.clamp(position.X, fieldCenter.X - x, fieldCenter.X + x),
			fieldCenter.Y,
			math.clamp(position.Z, fieldCenter.Z - z, fieldCenter.Z + z)
		)
	end

	local planStep, planSteps = 0.1, 16

	local function addHazard(hazards, positionAt, radiusAt, options)
		options = options or {}
		local hazard = {
			xs = {}, zs = {}, radii = {}, weight = options.weight or 1, chase = options.chase,
			edge = options.edge or 0.1, fade = options.fade or 0.03,
		}
		for index = 1, planSteps do
			local seconds = index * planStep
			local position = positionAt(seconds)
			hazard.xs[index], hazard.zs[index], hazard.radii[index] = position.X, position.Z, radiusAt(seconds)
		end
		table.insert(hazards, hazard)
	end

	local function pathCost(point, speed, hazards, cells, limit)
		local position = getRoot().Position
		local x, z = position.X, position.Z
		local offsetX, offsetZ = point.X - x, point.Z - z
		local distance = math.sqrt(offsetX * offsetX + offsetZ * offsetZ)
		local chaserX, chaserZ = {}, {}
		local lastX, lastZ = {}, {}
		local cost = 0
		for index = 1, planSteps do
			local share = if distance > 0.1 then math.min(speed * planStep * index / distance, 1) else 1
			local stepX, stepZ = x + offsetX * share, z + offsetZ * share
			local importance = 1.3 - index * 0.03
			for number, hazard in ipairs(hazards) do
				local hazardX, hazardZ = hazard.xs[index], hazard.zs[index]
				if hazard.chase then
					hazardX, hazardZ = chaserX[number] or hazard.xs[1], chaserZ[number] or hazard.zs[1]
					local awayX, awayZ = stepX - hazardX, stepZ - hazardZ
					local away = math.sqrt(awayX * awayX + awayZ * awayZ)
					if away > 0.1 then
						local moved = math.min(hazard.chase * planStep / away, 1)
						hazardX += awayX * moved
						hazardZ += awayZ * moved
					end
					chaserX[number], chaserZ[number] = hazardX, hazardZ
				end
				local radius = hazard.radii[index]
				if radius > 0 then
					local awayX, awayZ = stepX - hazardX, stepZ - hazardZ
					local previousX, previousZ = lastX[number], lastZ[number]
					lastX[number], lastZ[number] = awayX, awayZ
					if previousX then
						local moveX, moveZ = awayX - previousX, awayZ - previousZ
						local length = moveX * moveX + moveZ * moveZ
						if length > 0.01 then
							local along = math.clamp(-(previousX * moveX + previousZ * moveZ) / length, 0, 1)
							awayX, awayZ = previousX + moveX * along, previousZ + moveZ * along
						end
					end
					local away = math.sqrt(awayX * awayX + awayZ * awayZ)
					if away < radius then
						cost += (2 - away / radius) * (1.3 - index * hazard.fade) * hazard.weight
					elseif away < radius + 2 then
						cost += hazard.edge * hazard.weight
					end
				else
					lastX[number] = nil
				end
			end
			if cells and cells[math.floor(stepX / 2) * 10000 + math.floor(stepZ / 2)] then
				cost += 0.35 * importance
			end
			if cost > limit then
				break
			end
		end
		return cost
	end

	local function moveSafely(goal, center, radius, hazards, cells)
		local humanoid = getHumanoid()
		if #hazards == 0 and not cells then
			Anomalies.danger = false
			humanoid:MoveTo(goal)
			return
		end
		if Anomalies.planned and os.clock() - Anomalies.planned < 0.04 then
			return
		end
		Anomalies.planned = os.clock()
		local from = flatPosition(getRoot().Position)
		local speed = humanoid.WalkSpeed
		local best, bestCost = from, math.huge

		local function consider(point, bonus)
			local offset = point - from
			local reached = if offset.Magnitude > speed * planStep * planSteps then from + offset.Unit * speed * planStep * planSteps else point
			local pull = math.max((reached - center).Magnitude - radius, 0) * 0.1 + (reached - goal).Magnitude * 0.05 - (bonus or 0)
			if pull < bestCost then
				local cost = pull + pathCost(point, speed, hazards, cells, bestCost - pull)
				if cost < bestCost then
					best, bestCost = point, cost
				end
			end
		end

		consider(goal)
		consider(from)
		if Anomalies.target then
			consider(insideField(Anomalies.target), 0.05)
		end
		for angle = 0, 345, 15 do
			local direction = Vector3.new(math.cos(math.rad(angle)), 0, math.sin(math.rad(angle)))
			for _, distance in ipairs({ 5, 12, 22, 36 }) do
				consider(insideField(from + direction * distance))
			end
			if angle % 45 == 0 then
				consider(insideField(center + direction * radius))
			end
		end
		Anomalies.danger = pathCost(from, speed, hazards, nil, 1) > 0
		Anomalies.target = best
		humanoid:MoveTo(best)
	end

	local function columnAt(position, columns, margin)
		for _, column in ipairs(columns or {}) do
			if (position - column.position).Magnitude < column.radius + margin then
				return column
			end
		end
	end

	local function pushOut(position, columns, gap)
		local column = columnAt(position, columns, gap)
		if not column then
			return position
		end
		local offset = position - column.position
		if offset.Magnitude < 0.1 then
			offset = flatPosition(getRoot().Position) - column.position
		end
		local angle = math.atan2(offset.Z, offset.X)
		local side = nil
		for turn = 0, 180, 30 do
			for _, sign in ipairs({ 1, -1 }) do
				local turned = angle + math.rad(turn) * sign
				side = column.position + Vector3.new(math.cos(turned), 0, math.sin(turned)) * (column.radius + gap + 0.1)
				if (insideField(side) - side).Magnitude < 0.1 and not columnAt(side, columns, 1.2) then
					return side
				end
			end
		end
		return side
	end

	local function isPathClear(from, goal, columns)
		local offset = goal - from
		local length = offset.Magnitude
		for _, column in ipairs(columns) do
			local toColumn = column.position - from
			local along = if length > 0 then math.clamp(toColumn:Dot(offset) / length, 0, length) else 0
			local closest = if length > 0 then toColumn - offset * (along / length) else toColumn
			if along > 0 and closest.Magnitude < math.min(column.radius + 1.2, toColumn.Magnitude - 0.3) then
				return false
			end
		end
		return true
	end

	local function goAround(goal, columns)
		local from = flatPosition(getRoot().Position)
		if isPathClear(from, goal, columns) then
			return goal, (goal - from).Magnitude
		end
		local route = Anomalies.route
		if route and os.clock() - route.time < 0.15 and (route.goal - goal).Magnitude < 1 and (route.waypoint - from).Magnitude > 1 then
			return route.waypoint, route.length
		end
		local nodes = { { position = from, length = 0 }, { position = goal, length = math.huge } }
		for _, column in ipairs(columns) do
			for angle = 0, 315, 45 do
				local side = column.position + Vector3.new(math.cos(math.rad(angle)), 0, math.sin(math.rad(angle))) * (column.radius + 2)
				if (insideField(side) - side).Magnitude < 0.1 and not columnAt(side, columns, 1.2) then
					table.insert(nodes, { position = side, length = math.huge })
				end
			end
		end
		while true do
			local node = nil
			for _, other in ipairs(nodes) do
				if not other.done and other.length < math.huge and (not node or other.length < node.length) then
					node = other
				end
			end
			if not node or node == nodes[2] then
				break
			end
			node.done = true
			for _, other in ipairs(nodes) do
				local length = node.length + (other.position - node.position).Magnitude
				if not other.done and length < other.length and isPathClear(node.position, other.position, columns) then
					other.length, other.previous = length, node
				end
			end
		end
		local node = nodes[2]
		while node.previous and (node.previous.position - from).Magnitude > 1 do
			node = node.previous
		end
		Anomalies.route = { goal = goal, time = os.clock(), waypoint = node.position, length = math.min(nodes[2].length, 1000) }
		return node.position, Anomalies.route.length
	end

	local function tokenRank(token)
		if Inventory.IsDrop(token) then
			return -1
		elseif Objects.tokenlink[token] then
			return 0
		end
		local id = string.match(token.Name == true and token.Icon or token.FrontDecal.Texture, "%d+")
		return tokenIds.order.autofarm[id] or tokenIds.autofarm[id] and 1000 or math.huge
	end

	local function pickToken(center, radius, farRadius, columns)
		local best = nil
		for _, group in ipairs({ Objects.tokenlink, Objects.tokens }) do
			for token in pairs(group) do
				local position = flatPosition(token.Position)
				local away = (position - center).Magnitude
				local reachable = not columns or not columnAt(position, columns, -0.5) and token.Position.Y - fieldCenter.Y < 8
				if reachable and away < math.max(radius, farRadius) and not Inventory.GetIgnoredName(token) then
					local rank = tokenRank(token)
					local distance = distanceTo(position, true)
					local reach = if rank <= 0 then farRadius elseif rank < math.huge then radius + 4 else radius
					if away < reach and (not best or rank < best.rank or rank == best.rank and distance < best.distance) then
						best = { distance = distance, token = token, position = position, rank = rank, outside = away > radius }
					end
				end
			end
		end
		if not best then
			Anomalies.token = nil
			return
		end
		if not Anomalies.token or Anomalies.token.value ~= best.token then
			Anomalies.token = { value = best.token, since = os.clock() }
		end
		local tracked = Anomalies.token
		if best.distance < 2 then
			tracked.near = tracked.near or os.clock()
		end
		local stayTime = if getHumanoid().WalkSpeed <= 50 then 0.05 else 0.6
		if tracked.near and os.clock() - tracked.near > stayTime + (Inventory.tokenTries[best.token] or 0) * 0.25 or os.clock() - tracked.since > 4 then
			Inventory.PassToken(best.token)
			Anomalies.token = nil
			return
		end
		return best.position, best.outside or best.rank < 0
	end

	local function farmCircle(center, radius, hazards, cells, farRadius, columns)
		local goal, leaveCircle = pickToken(center, radius, farRadius or radius, columns)
		if leaveCircle then
			goal = insideField(goal)
			center, radius = goal, 2
		elseif not goal then
			local wander = Anomalies.wander
			if not wander or os.clock() - wander.time > 0.8 or wander.offset.Magnitude > radius
				or distanceTo(center + wander.offset, true) < 2 then
				local offset
				for i = 1, 10 do
					local angle, distance = math.random() * math.pi * 2, math.sqrt(math.random()) * radius
					offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
					local point = center + offset
					local blocked = cells and cells[math.floor(point.X / 2) * 10000 + math.floor(point.Z / 2)]
						or columns and (columnAt(point, columns, 2) or not isPathClear(flatPosition(getRoot().Position), point, columns))
					if not blocked then
						break
					end
				end
				wander = { offset = offset, time = os.clock() }
				Anomalies.wander = wander
			end
			goal = insideField(center + wander.offset)
		end
		if columns then
			goal = goAround(pushOut(goal, columns, 1.3), columns)
			for _, column in ipairs(if #hazards > 0 then columns else {}) do
				addHazard(hazards, function()
					return column.position
				end, function()
					return column.radius + 0.5
				end, { edge = 0 })
			end
		end
		moveSafely(goal, center, radius, hazards, cells)
	end

	local function mobHazards()
		local hazards = {}
		for mob in pairs(Objects.mobs) do
			local target = mob:FindFirstChild("Target")
			local mobRoot = mob:FindFirstChild("HumanoidRootPart")
			if mobRoot and target and target.Value and target.Value.Name == LocalPlayer.Name and distanceTo(mobRoot.Position, true) < 50 then
				addHazard(hazards, function(seconds)
					return mobRoot.Position + mobRoot.AssemblyLinearVelocity * math.min(seconds, 0.5)
				end, function()
					return 6
				end, { weight = 0.4 })
			end
		end
		return hazards
	end

	local function beamPosition(beam, now)
		local path = beam:GetAttribute("RagePath")
		if type(path) == "string" and path ~= "" then
			local points = string.split(path, ";")
			local elapsed = now - (tonumber(points[1]) or math.huge)
			local previous = nil
			for index = 2, #points do
				local values = string.split(points[index], ",")
				local x, z, time = tonumber(values[1]), tonumber(values[2]), tonumber(values[3])
				if not time or elapsed < 0 then
					break
				end
				local point = Vector3.new(x, fieldCenter.Y, z)
				if elapsed <= time then
					return if previous then previous.point:Lerp(point, (elapsed - previous.time) / math.max(time - previous.time, 0.01)) else point
				end
				previous = { point = point, time = time }
			end
			if previous and beam:GetAttribute("Rage") == 2 then
				return previous.point
			end
		end
		local position = beam:GetAttribute("Pos")
		local velocity, updated = beam:GetAttribute("Vel"), beam:GetAttribute("At")
		if velocity and updated then
			position += velocity * math.clamp(now - updated, 0, 2)
		end
		return flatPosition(position)
	end

	local function farmBeams(folder)
		local now = workspace:GetServerTimeNow()
		local escapeTime = 45 / math.max(getHumanoid().WalkSpeed, 1)
		local goodName = "Beam" .. tostring(folder:GetAttribute("Good"))
		if Anomalies.goodname ~= goodName then
			Anomalies.grace = Anomalies.goodname and { name = Anomalies.goodname, till = now + 1.2 }
			Anomalies.goodname = goodName
		end
		local good, hazards = nil, mobHazards()
		for _, beam in ipairs(folder:GetChildren()) do
			if beam:GetAttribute("Pos") then
				if beam.Name == goodName then
					good = beam
				else
					local radius = (beam:GetAttribute("Radius") or 13.5) + 1.5
					local pulseAt = beam:GetAttribute("PulseAt") or 0
					local velocity = beam:GetAttribute("Vel")
					local grace = if Anomalies.grace and Anomalies.grace.name == beam.Name then Anomalies.grace.till else 0
					local chases = beam:GetAttribute("Chase") == LocalPlayer.UserId and (beam:GetAttribute("RagePath") or "") == ""
					addHazard(hazards, function(seconds)
						return beamPosition(beam, now + seconds)
					end, function(seconds)
						local time = now + seconds
						if time < grace or chases and seconds > escapeTime then
							return 0
						end
						return if pulseAt > 0 and time > pulseAt - 0.2 and time < pulseAt + 0.6 then radius * 1.45 else radius
					end, { chase = chases and (if velocity then math.max(velocity.Magnitude, 8) else 8), edge = 0.03, fade = 0.06 })
				end
			end
		end
		if good then
			farmCircle(insideField(beamPosition(good, now + 0.2)), (good:GetAttribute("Radius") or 13.5) * 0.7, hazards, nil, 20)
		else
			farmCircle(fieldCenter, 25, hazards)
		end
	end

	local function measureBramble(bramble, center, pulsing)
		local id = bramble:GetAttribute("BrambleID") or bramble.Name
		local measured = Anomalies.brambles[id]
		if measured and (pulsing or os.clock() - measured.time < 1) then
			return measured
		end
		local width, reach, body = 6, 10, 4
		local cells = {}
		for _, part in ipairs(bramble:GetDescendants()) do
			if part:IsA("BasePart") and part:GetAttribute("T") then
				local frame, size = part.CFrame, part.Size
				if part:GetAttribute("B") then
					local tip = part.Position + frame.UpVector * (math.max(size.Y * 3, 7) - size.Y / 2)
					reach = math.max(reach, (flatPosition(tip) - center).Magnitude + 2)
					if part.Position.Y - fieldCenter.Y < 6 then
						body = math.max(body, (flatPosition(part.Position + frame.UpVector * (size.Y / 2)) - center).Magnitude)
					end
				else
					width = math.max(width, (flatPosition(part.Position) - center).Magnitude)
					if part.Position.Y - fieldCenter.Y < 6 then
						local axis, length = frame.LookVector, size.Z
						if size.Y > length then
							axis, length = frame.UpVector, size.Y
						end
						if size.X > length then
							axis, length = frame.RightVector, size.X
						end
						for along = -length / 2, length / 2, 1.5 do
							local point = part.Position + axis * along
							body = math.max(body, (flatPosition(point) - center).Magnitude)
							cells[math.floor(point.X / 2) * 10000 + math.floor(point.Z / 2)] = true
						end
					end
				end
			end
		end
		measured = { time = os.clock(), width = math.min(width, 12), reach = math.min(reach, 18), body = math.min(body, 14), cells = cells }
		Anomalies.brambles[id] = measured
		return measured
	end

	local function waveHazards(hazards, now)
		for id, wave in pairs(Anomalies.waves) do
			if (now - wave.Start) * wave.Speed > wave.Dist then
				Anomalies.waves[id] = nil
			else
				local direction = Vector3.new(wave.Dir.X, 0, wave.Dir.Z).Unit
				local measured = Anomalies.brambles[wave.Bramble]
				local radius = (if measured then measured.width else 8) + 1.5
				addHazard(hazards, function(seconds)
					return wave.From + direction * (math.max(now + seconds - wave.Start, 0) * wave.Speed)
				end, function(seconds)
					return if (now + seconds - wave.Start) * wave.Speed > wave.Dist + 2 then 0 else radius
				end, { weight = 1.5 })
			end
		end
	end

	local function farmBrambles(folder)
		local function findRange(target, position)
			local range = Anomalies.bramblerange or 30
			local meter, away = target:GetAttribute("Meter") or 0, distanceTo(position, true)
			local watch = Anomalies.meterwatch
			local isFull = LocalPlayer.CoreStats.Pollen.Value >= LocalPlayer.CoreStats.Capacity.Value
			if not watch or watch.target ~= target or isFull or Anomalies.danger or away > 30 then
				Anomalies.meterwatch = { target = target, meter = meter, time = os.clock(), closest = away }
				return range
			end
			watch.closest = math.min(watch.closest, away)
			if os.clock() - watch.time > 1.5 then
				range = if meter > watch.meter then math.max(range, watch.closest) else math.min(range, watch.closest - 0.5)
				Anomalies.bramblerange = range
				Anomalies.meterwatch = nil
			end
			return range
		end

		local now = workspace:GetServerTimeNow()
		local best, hazards, cells, columns = nil, mobHazards(), {}, {}
		local pulseAt = folder:GetAttribute("PulseAt") or 0
		for _, bramble in ipairs(folder:GetChildren()) do
			if bramble:GetAttribute("State") == "Up" then
				local position = flatPosition(bramble:GetPivot().Position)
				local away = distanceTo(position, true)
				local pulse = Anomalies.pulses[bramble:GetAttribute("BrambleID")]
				local isPulsing = pulse and now <= pulse.till + 0.5
				local measured = measureBramble(bramble, position, isPulsing)
				if away < 60 then
					for cell in pairs(measured.cells) do
						cells[cell] = true
					end
					table.insert(columns, { position = position, radius = measured.body, bramble = bramble })
					addHazard(hazards, function()
						return position
					end, function(seconds)
						local time = now + seconds
						local pulses = if isPulsing then time >= pulse.from - 0.15 and time <= pulse.till + 0.1
							else time >= pulseAt - 0.1 and time <= pulseAt + 1
						return if pulses then measured.reach else 0
					end)
				end
				local filled = (bramble:GetAttribute("Meter") or 0) / math.max(bramble:GetAttribute("Need") or 1, 1)
				local score = filled * 100 - away / 10 + (if bramble:GetAttribute("Tenacious") then 1000 else 0)
				if not best or score > best.score then
					best = { score = score, position = position, bramble = bramble, body = measured.body }
				end
			end
		end
		waveHazards(hazards, now)
		if best then
			local range = findRange(best.bramble, best.position)
			local gap = math.clamp(range - best.body - 2.5, -4, 1.5)
			for _, column in ipairs(columns) do
				column.radius = math.max(column.radius + (if column.bramble == best.bramble then gap else 1.5), 3)
			end
			farmCircle(best.position, math.clamp(range, best.body + gap + 1.5, best.body + gap + 4), hazards, cells, 45, columns)
		else
			farmCircle(fieldCenter, 25, hazards, cells)
		end
	end

	local farmBamboo, flyToBambooDrop

	do
		local function platformTop(shoot)
			local platform = shoot.Platform
			return platform.Position + Vector3.new(0, platform.Size.X / 2, 0)
		end

		local function listColumns(folder, minimumTop)
			local columns = {}
			for _, shoot in ipairs(folder:GetChildren()) do
				local platform = shoot:FindFirstChild("Platform")
				if platform and shoot:GetAttribute("Solid") and platformTop(shoot).Y > minimumTop then
					table.insert(columns, { position = flatPosition(platform.Position), radius = platform.Size.Y / 2 })
				end
			end
			return columns
		end

		local function flyTo(position)
			tweenTo(position, nil, true)
			local root = getRoot()
			if distanceTo(position) < 6 then
				root.CFrame = root.CFrame.Rotation + position
				root.AssemblyLinearVelocity = Vector3.zero
			end
		end

		local function flyOver(position)
			local root = getRoot()
			if getHumanoid().FloorMaterial ~= Enum.Material.Air then
				local startTime = os.clock()
				getHumanoid():ChangeState(Enum.HumanoidStateType.Freefall)
				root.CFrame += Vector3.new(0, 6, 0)
				root.AssemblyLinearVelocity = Vector3.zero
				while getHumanoid().FloorMaterial ~= Enum.Material.Air and os.clock() - startTime < 0.2 do
					RunService.Heartbeat:Wait()
				end
			end
			local start = root.Position
			local height = math.max(start.Y, position.Y + 6)
			flyTo(Vector3.new(start.X, height, start.Z))
			flyTo(Vector3.new(position.X, height, position.Z))
			flyTo(position)
		end

		local function holdAt(position, duration, isDone)
			local startTime = os.clock()
			while os.clock() - startTime < duration and getHumanoid().Health > 0 and distanceTo(position) < 6 and not isDone() do
				local root = getRoot()
				root.CFrame = root.CFrame.Rotation + position
				root.AssemblyLinearVelocity = Vector3.zero
				RunService.Heartbeat:Wait()
			end
		end

		local function landOnField(columns)
			local position = flatPosition(getRoot().Position)
			if getRoot().Position.Y - fieldCenter.Y > 8 or columnAt(position, columns, 1) then
				flyTo(insideField(pushOut(position, columns, 2.5)) + Vector3.new(0, 4, 0))
			end
		end

		local function flyToDrop(columns, onlyUnreachable)
			local best = nil
			for token in pairs(Objects.tokens) do
				local position = flatPosition(token.Position)
				local unreachable = token.Position.Y - fieldCenter.Y >= 8 or columnAt(position, columns, -0.5)
				if Inventory.IsDrop(token) and (unreachable or not onlyUnreachable) and not Inventory.GetIgnoredName(token)
					and fieldAt(position) == fieldPart then
					local distance = distanceTo(token.Position)
					if not best or distance < best.distance then
						best = { token = token, distance = distance }
					end
				end
			end
			if not best then
				return
			end
			State.task = "Collecting loot"
			local token = best.token
			local position = token.Position + Vector3.new(0, 1, 0)
			flyTo(position)
			holdAt(position, 1, function()
				return Inventory.IsCollected(token) or not Objects.tokens[token]
			end)
			if Inventory.IsCollected(token) then
				Objects.tokens[token] = nil
			else
				Inventory.PassToken(token)
			end
			landOnField(columns)
			return true
		end

		function flyToBambooDrop(folder)
			return flyToDrop(listColumns(folder, fieldCenter.Y + 3))
		end

		local function walkToShoot(shoot, folder)
			local columns = listColumns(folder, fieldCenter.Y + 3)
			local startTime = os.clock()
			local side = pushOut(flatPosition(shoot.Platform.Position), columns, 2.5)
			while distanceTo(side, true) > 1.5 and os.clock() - startTime < 6 and getHumanoid().Health > 0 and RunService.Heartbeat:Wait() do
				getHumanoid():MoveTo(goAround(side, columns))
			end
		end

		local function climbBamboo(folder)
			local function landOnShoot(shoot)
				local radius = shoot.Platform.Size.Y / 2
				flyOver(platformTop(shoot) + Vector3.new(0, 4, 0))
				local startTime = os.clock()
				local landedAt = nil
				while os.clock() - startTime < 2 and getHumanoid().Health > 0 and RunService.Heartbeat:Wait() do
					local top = platformTop(shoot)
					local standing = distanceTo(top, true) < radius + 1.5 and math.abs(getRoot().Position.Y - top.Y) < 5
						and getHumanoid().FloorMaterial ~= Enum.Material.Air
					landedAt = if standing then landedAt or os.clock() else nil
					if landedAt and os.clock() - landedAt > 0.4 then
						return true
					end
				end
			end

			local info = Anomalies.bamboo
			local shoots = {}
			for _, shoot in ipairs(folder:GetChildren()) do
				if shoot:GetAttribute("Solid") and shoot:FindFirstChild("Platform") then
					table.insert(shoots, shoot)
				end
			end

			local function takeClosest()
				local closest = nil
				for i, shoot in ipairs(shoots) do
					if not closest or distanceTo(shoot.Platform.Position, true) < distanceTo(shoots[closest].Platform.Position, true) then
						closest = i
					end
				end
				return table.remove(shoots, closest)
			end

			local function isUnlocked()
				return info and Anomalies.bamboo.Status == "Unlocked"
			end

			if #shoots == 0 then
				return
			end
			local shoot = takeClosest()
			walkToShoot(shoot, folder)
			while shoot and not isUnlocked() do
				if not landOnShoot(shoot) then
					Console.log("Missed bamboo shoot")
				end
				shoot = takeClosest()
			end
			local tokenPosition = info and info.TokenPos or fieldCenter + Vector3.new(0, 31, 0)
			flyOver(tokenPosition)
			holdAt(tokenPosition, 2, function()
				return Anomalies.bamboo and Anomalies.bamboo.Status == "Claimed"
			end)
			landOnField(listColumns(folder, fieldCenter.Y + 3))
		end

		function farmBamboo(folder)
			local best = nil
			for _, shoot in ipairs(folder:GetChildren()) do
				local platform = shoot:FindFirstChild("Platform")
				if platform and not shoot:GetAttribute("Locked") then
					local position = flatPosition(platform.Position)
					local filled = (shoot:GetAttribute("Meter") or 0) / math.max(shoot:GetAttribute("Need") or 1, 1)
					local score = filled * 100 - distanceTo(position, true) / 10
					if not best or score > best.score then
						best = { score = score, position = position }
					end
				end
			end
			local columns = listColumns(folder, getRoot().Position.Y - 2)
			local status = Anomalies.bamboo and Anomalies.bamboo.Status
			local rested = not Anomalies.climbed or os.clock() - Anomalies.climbed > 2
			local isEnding = Anomalies.bamboo and Anomalies.bamboo.endsAt - os.clock() < 30
			if (status == "Claimed" or not isEnding) and flyToDrop(listColumns(folder, fieldCenter.Y + 3), status ~= "Claimed") then
				return
			end
			if status ~= "Claimed" and (isEnding or not best) and Anomalies.climbs < 10 and rested then
				Anomalies.climbs += 1
				logActivity(1, "Climbing bamboo")
				climbBamboo(folder)
				Anomalies.climbed = os.clock()
			elseif best then
				farmCircle(best.position, 10, mobHazards(), nil, 45, columns)
			else
				farmCircle(fieldCenter, 25, mobHazards(), nil, nil, columns)
			end
		end
	end

	local farmers = {
		SunflowerBeamsAnomaly = farmBeams,
		BrambleAnomaly = farmBrambles,
		BambooMinigame = farmBamboo,
	}

	local function isAnomalyActive(anomaly, folder)
		return folder.Parent and Anomalies.ended[anomaly.name] ~= folder
			and (#folder:GetChildren() > 0 or folder:GetAttribute("RosebudLevel"))
	end

	local function isAnomalyAllowed(anomaly)
		local blacklist = Settings.anomalies.fieldsblacklist
		return unlockedFields[anomaly.field] and not (blacklist and blacklist[anomaly.field])
	end

	local function findAnomaly()
		for _, anomaly in ipairs(Anomalies.list) do
			local folder = workspace.Happenings:FindFirstChild(anomaly.name)
			if folder and isAnomalyAllowed(anomaly) and isAnomalyActive(anomaly, folder) then
				return anomaly, folder
			end
		end
	end

	local function waitForAnomaly(seconds)
		local startTime = os.clock()
		while not findAnomaly() and os.clock() - startTime < seconds do
			RunService.Heartbeat:Wait()
		end
	end

	local function runeAction(model)
		local text = secureCall(Game.LocalRunes.GetButtonText, LocalPlayer, model)
		if text == Game.RuneTexts.Activate then
			return "Activate"
		elseif text == Game.RuneTexts.Change and Settings.anomalies.changeshape then
			return "Change"
		end
		return nil, string.match(text or "", "^[^%(]*[^%(%s]")
	end

	local function useRune()
		if Anomalies.checked and os.clock() - Anomalies.checked < 5 then
			return
		end
		Anomalies.checked = os.clock()
		local folder = workspace:FindFirstChild("PlayerRunes")
		if not folder or not Game.LocalRunes then
			return
		end

		local function runeAnomaly(rune)
			local closest = nil
			for _, anomaly in ipairs(Anomalies.list) do
				if rune.Field == anomaly.field then
					return anomaly
				end
				local distance = (workspace.FlowerZones[anomaly.field].Position - rune.CFrame.Position).Magnitude
				if not closest or distance < closest.distance then
					closest = { distance = distance, anomaly = anomaly }
				end
			end
			return closest.anomaly
		end

		local function goToRune(rune)
			local front = (rune.CFrame * CFrame.new(0, 0, 6)).Position
			local rayParams = RaycastParams.new()
			rayParams.FilterDescendantsInstances = { LocalPlayer.Character, folder }
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			local ground = workspace:Raycast(front, Vector3.new(0, -30, 0), rayParams)
			local spot = if ground then ground.Position + Vector3.new(0, 3, 0) else front

			local function isInReach()
				local offset = rune.CFrame.Position - getRoot().Position
				return math.abs(offset.Y) < 13 and (offset * Vector3.new(1, 0, 1)).Magnitude < 13
			end

			State.travelproblem = nil
			local ok, result = pcall(goTo, spot, "Rune")
			local problem = State.travelproblem
			if not ok and result ~= "return" then
				error(result, 0)
			end
			if State.stop or getHumanoid().Health == 0 then
				error("return", 0)
			end
			if not isInReach() then
				if distanceTo(spot) < 150 then
					tweenTo(if math.abs(rune.CFrame.Position.Y - spot.Y) < 13 then spot else front, nil, true)
					problem = (problem or "walk ended early") .. "; " .. (State.travelproblem or "flight ended out of reach")
				else
					problem = (problem or "walk ended early") .. "; too far to fly"
				end
			end
			State.stopface = nil
			return isInReach(), problem
		end

		for _, model in ipairs(folder:GetChildren()) do
			local id = model:GetAttribute("ID")
			if not Anomalies.runes[id] and (not Anomalies.listed or os.clock() - Anomalies.listed > 30) then
				Anomalies.listed = os.clock()
				Game:Event("RuneEvent", "List")
				while not Anomalies.runes[id] and os.clock() - Anomalies.listed < 3 do
					RunService.Heartbeat:Wait()
				end
			end
			local rune = Anomalies.runes[id]
			local anomaly = rune and runeAnomaly(rune)
			local tried = Anomalies.tried[id]
			local action, reason = nil, nil
			if not rune then
				reason = "no data from the game"
			elseif isAnomalyAllowed(anomaly) and (not tried or os.clock() - tried > 300) then
				action, reason = runeAction(model)
			end
			if reason and Anomalies.reasons[id] ~= reason then
				Anomalies.reasons[id] = reason
				Console.log("Rune", if anomaly then "in " .. anomaly.field .. ":" else tostring(id) .. ":", reason)
			end
			if action then
				Anomalies.reasons[id] = nil
				Anomalies.tried[id] = os.clock() - 270
				Console.log(if action == "Change" then "Changing rune shape:" else "Activating rune:", anomaly.field)
				logActivity(3, "Going to rune")
				local reached, problem = goToRune(rune)
				if not reached then
					Console.warn("Failed to reach the rune in", anomaly.field)
					Console.warn("Reason:", problem)
					Console.warn("Player at", formatPosition(getRoot().Position), "rune at", formatPosition(rune.CFrame.Position),
						"distance", math.round(distanceTo(rune.CFrame.Position)))
					return
				end
				stopMovement()
				task.wait(0.5)
				secureCall(Game.LocalRunes.Press, LocalPlayer, model)
				if action == "Change" then
					Anomalies.tried[id] = os.clock() - 290
				else
					waitForAnomaly(15)
					if not findAnomaly() then
						Console.warn("The rune did not start an anomaly in", anomaly.field)
						Anomalies.tried[id] = os.clock() - 240
					end
				end
				return
			end
		end
	end

	local function useRuneShards()
		if Anomalies.shardsused and os.clock() - Anomalies.shardsused < 245 then
			return
		end
		if (Inventory:Get("Rune Shards") or 0) <= Settings.anomalies.keepshards then
			return
		end
		for _, anomaly in ipairs(Anomalies.list) do
			if isAnomalyAllowed(anomaly) then
				Anomalies.shardsused = os.clock()
				Console.log("Using Rune Shards in", anomaly.field)
				logActivity(1, "Using Rune Shards")
				setField(anomaly.field)
				goToField()
				if Inventory:Use("Rune Shards") then
					Interface:questionBox(true, 2)
					waitForAnomaly(15)
				end
				return
			end
		end
	end

	function Anomalies.Track(enabled)
		if not enabled then
			for _, anomaly in ipairs(Anomalies.list) do
				Connections:Cancel(anomaly.name)
			end
			Connections:Cancel("runes")
			return
		end
		local events = ReplicatedStorage.Events
		for _, anomaly in ipairs(Anomalies.list) do
			local event = events:FindFirstChild(anomaly.name .. "Event")
			if event then
				Connections:Add(anomaly.name, event.OnClientEvent:Connect(function(info)
					if type(info) ~= "table" then
						return
					end
					if info.Action == "Start" then
						Anomalies.ended[anomaly.name] = nil
						if anomaly.name == "BambooMinigame" then
							Anomalies.bamboo = table.clone(info)
							Anomalies.bamboo.endsAt = os.clock() + (info.TimeLeft or 0)
							Anomalies.climbs = 0
						end
					elseif info.Action == "End" then
						Anomalies.ended[anomaly.name] = workspace.Happenings:FindFirstChild(anomaly.name)
						table.clear(Anomalies.waves)
						table.clear(Anomalies.pulses)
						table.clear(Anomalies.brambles)
						Anomalies.bramblerange = nil
					elseif info.Action == "State" and Anomalies.bamboo then
						Anomalies.bamboo.Status = info.Status or Anomalies.bamboo.Status
					elseif info.Action == "Wave" and info.ID then
						Anomalies.waves[info.ID] = info
					elseif info.Action == "ThornPulse" and info.Bramble and info.Start then
						Anomalies.pulses[info.Bramble] = {
							from = info.Start + (info.Warn or 0.5),
							till = info.Start + (info.Warn or 0.5) + (info.Out or 0.1) + (info.Hold or 0.2) + (info.Back or 0.1),
						}
					end
				end))
			end
		end
		local runeEvent = events:FindFirstChild("RuneOwnEvent")
		if runeEvent then
			Connections:Add("runes", runeEvent.OnClientEvent:Connect(function(_, info)
				if type(info) ~= "table" then
					return
				end
				for _, rune in ipairs(if info.ID then { info } else info) do
					Anomalies.runes[rune.ID] = rune
				end
			end))
		end
	end

	function Anomalies.Farm()
		local anomaly, folder = findAnomaly()
		if not anomaly and Settings.anomalies.runes then
			useRune()
			anomaly, folder = findAnomaly()
		end
		if not anomaly and Settings.anomalies.shards then
			useRuneShards()
			anomaly, folder = findAnomaly()
		end
		if not anomaly then
			return
		end
		if Anomalies.counted ~= folder then
			Anomalies.counted = folder
			local stats = Webhook.stats
			stats["Total Anomalies"] = stats["Total Anomalies"] + 1
			Console.log("Anomaly: Found in", anomaly.field)
		end
		setField(anomaly.field)
		local level = nil
		local health, lost = getHumanoid().Health, 0
		local startTime = os.clock()
		while isAnomalyActive(anomaly, folder) and isAnomalyAllowed(anomaly) and RunService.Heartbeat:Wait() do
			lost += math.max(health - getHumanoid().Health, 0)
			health = getHumanoid().Health
			if health == 0 then
				Console.log("Anomaly: Died in", anomaly.field)
				error("return", 0)
			end
			if os.clock() - startTime > 900 then
				Anomalies.ended[anomaly.name] = folder
				break
			end
			if not Settings.convert.convertHoney and not Settings.convert.convertHiveBalloon
				or Inventory.CanUnloadOnCrosshair() or not shouldConvert(true) then
				logActivity(1, "Farming anomaly")
				goToField()
				if Settings.autofarm.autosprinkler and Sprinklers.field ~= anomaly.field and not Anomalies.danger then
					Sprinklers:Handle()
				end
				farmers[anomaly.name](folder)
				level = folder:GetAttribute("Level") or folder:GetAttribute("RosebudLevel") or level
			elseif shouldConvert() then
				convertHoney()
			end
		end
		Console.log("Anomaly: Finished in", anomaly.field, level and "(level " .. level .. ")" or "", "lost", math.round(lost), "health")
		State.task = "Collecting loot"
		collectSproutLoot(anomaly.name == "BambooMinigame" and function()
			return flyToBambooDrop(folder)
		end)
	end
end
