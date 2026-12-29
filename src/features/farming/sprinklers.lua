Sprinklers = {}
Connections:Add("died", getHumanoid().Died:Connect(function()
	Sprinklers.field = nil
end))
Connections:Add("char", LocalPlayer.CharacterAdded:Connect(function()
	threadCount += 1
	local humanoid = getHumanoid()
	Connections:Add(threadCount, humanoid.Died:Connect(function()
		Sprinklers.field = nil
	end))
end))

function Sprinklers:Place(list, sprinklerName)
	if sprinklerName then
		for sprinkler in pairs(Objects.sprinklers) do
			if sprinkler.Name == sprinklerName and sprinkler:FindFirstChild("Base")
				and fieldAt(sprinkler.Base.Position) == fieldPart then
				break
			end
		end
	end
	for index, entry in ipairs(list) do
		if fieldAt(getRoot().Position) ~= fieldPart then
			self.field = nil
			return false
		end
		local arrived = nil
		for i = 1, 4 do
			arrived = arrived or pcall(walkTo, entry, true)
		end
		if not arrived then
			error("return", 0)
		end
		if index > 1 then
			task.wait(0.1)
			jump()
			task.wait(0.2)
		else
			task.wait(0.1)
		end
		Game:Event("PlayerActivesCommand", { Name = "Sprinkler Builder" })
		if #list > 1 and index < #list then
			task.wait(0.8)
		end
	end
	return true
end

function Sprinklers:Handle()
	local placed = true
	local stats = Game:Cache("EquippedSprinkler")
	if stats == "The Supreme Saturator" or stats == "Basic Sprinkler" then
		local place = self.Place
		local list = {}
		local fieldCenter2
		if Settings.autofarm.sprinklerpos == "Top" then
			fieldCenter2 = fieldCenter + Vector3.new(0, 0, -fieldSize.Z / 4)
		elseif Settings.autofarm.sprinklerpos == "Bottom" then
			fieldCenter2 = fieldCenter + Vector3.new(0, 0, fieldSize.Z / 4)
		else
			fieldCenter2 = fieldCenter
		end
		list[1] = fieldCenter2
		placed = place(self, list, stats)
	elseif stats == "Silver Soakers" then
		placed = self:Place({ fieldCenter + Vector3.new(-12, 0, -12), fieldCenter + Vector3.new(12, 0, 12) }, stats)
	elseif stats == "Golden Gushers" then
		placed = self:Place({
			fieldCenter + Vector3.new(12, 0, -12),
			fieldCenter + Vector3.new(-16, 0, -12),
			fieldCenter + Vector3.new(0, 0, 12),
		}, stats)
	elseif stats == "Diamond Drenchers" then
		placed = self:Place({
			fieldCenter + Vector3.new(-16, 0, 0),
			fieldCenter + Vector3.new(16, 0, 0),
			fieldCenter + Vector3.new(0, 0, 16),
			fieldCenter + Vector3.new(0, 0, -16),
		}, stats)
	end
	if placed then
		self.field = fieldName
	end
end

function Overlap:check(position)
	if not self.items then
		return true
	end
	for _, item in ipairs(self.items) do
		local allowed = self.itemtype == "marks" and item.Size.X / 2 - 2 or 10
		if math.abs(position.X - item.Position.X) < allowed and math.abs(position.Z - item.Position.Z) < allowed then
			return true
		end
	end
end

function Overlap:task(name)
	if name then
		if not Threads:Get("overlap") then
			Threads:Add("overlap", function()
				while task.wait(1) do
					local list = {}
					if Settings.autofarm.farmballoons2 then
						for balloon in pairs(Objects.balloons) do
							local balloonBody = balloon:FindFirstChild("BalloonBody")
							local playerName = balloon:FindFirstChild("PlayerName")
							if balloonBody and playerName and playerName.Value == LocalPlayer.Name
								and fieldAt(balloonBody.Position) == fieldPart then
								local list2 = {}
								for balloon in pairs(Objects.balloons) do
									local balloonBody2 = balloon:FindFirstChild("BalloonBody")
									local playerName = balloon:FindFirstChild("PlayerName")
									if balloonBody2 and playerName
										and (playerName.Value == LocalPlayer.Name and fieldAt(balloonBody2.Position) == fieldPart) and (balloonBody.Position - balloonBody2.Position).magnitude < 10 then
										table.insert(list2, balloonBody2)
									end
								end
								if #list >= #list2 then
									if #list2 ~= #list then
										continue
									end
									local best = nil
									for _, object in ipairs(list2) do
										local balloonBody = object:FindFirstChild("BalloonBody")
										local playerName = object:FindFirstChild("PlayerName")
										if balloonBody and playerName and playerName.Value == LocalPlayer.Name then
											local distance = distanceTo(balloonBody.Position, true)
											if not best or distance < best.d then
												best = { d = distance, v = balloonBody }
											end
										end
									end
									local best2 = nil
									for _, object in ipairs(list) do
										local balloonBody = object:FindFirstChild("BalloonBody")
										local playerName = object:FindFirstChild("PlayerName")
										if balloonBody and playerName and playerName.Value == LocalPlayer.Name then
											local distance = distanceTo(balloonBody.Position, true)
											if not best2 or distance < best2.d then
												best2 = { d = distance, v = balloonBody }
											end
										end
									end
									if not best or not best2 or best.d >= best2.d then
										continue
									end
								end
								list = list2
							end
						end
					end
					if #list > 0 then
						self.items = list
						self.itemtype = "balloons"
					elseif Settings.autofarm.farmmarks then
						for mark, markInfo in pairs(Objects.marks) do
							if type(mark) ~= "number" then
								markInfo = mark
							end
							if fieldAt(markInfo.Position) == fieldPart then
								local list2 = {}
								for mark, markInfo2 in pairs(Objects.marks) do
									if type(mark) ~= "number" then
										markInfo2 = mark
									end
									if fieldAt(markInfo2.Position) == fieldPart
										and (markInfo.Position - markInfo2.Position).magnitude < markInfo.Size.X / 2 + markInfo2.Size.X / 2 then
										table.insert(list2, markInfo2)
									end
								end
								if #list < #list2 then
									list = list2
								elseif #list2 == #list then
									local best = nil
									for _, part in ipairs(list2) do
										local distance = distanceTo(part.Position, true)
										if not best or distance < best.d then
											best = { d = distance, v = part }
										end
									end
									local best2 = nil
									for _, part in ipairs(list) do
										local distance = distanceTo(part.Position, true)
										if not best2 or distance < best2.d then
											best2 = { d = distance, v = part }
										end
									end
									if best and best2 and best.d < best2.d then
										list = list2
									end
								end
							end
						end
						if #list > 0 then
							self.items = list
							self.itemtype = "marks"
						else
							self.items = nil
						end
					else
						self.items = nil
					end
				end
			end)
			return
		end
	elseif not Settings.autofarm.farmballoons2 and not Settings.autofarm.farmmarks then
		Threads:Cancel("overlap")
		return
	end
end
