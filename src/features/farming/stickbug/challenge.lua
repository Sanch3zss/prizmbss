function doStickBug()
	local sBChallengeInfo = LocalPlayer.PlayerGui.ScreenGui.ChallengeInfo.SBChallengeInfo
	if sBChallengeInfo.Visible and sBChallengeInfo.Position.X.Scale < 0.9 then
		local targetValue = sBChallengeInfo.TargetValue
		local inText = findInText(unlockedFields, targetValue.Text, true)
		if inText then
			if Settings.stickbug.totem then
				farmTotem()
			end
			local humanoidRootPart = nil
			local done = nil
			for object in pairs(Objects.stickbug) do
				if object:FindFirstChild("HumanoidRootPart") and string.find(object.Name, "Stick Bug") then
					humanoidRootPart = object.HumanoidRootPart
				else
					continue
				end
				break
			end
			if not humanoidRootPart then
				error("return", 0)
			end
			if Settings.combat.demonmask and Settings.combat.dmwhitelist and Settings.combat.dmwhitelist["Stick Bug"]
				and not LocalPlayer.Character:FindFirstChild("Demon Mask") then
				equipMask("Demon Mask")
			end
			setField(inText)
			local part = State.platform
			local startTime = os.clock()
			if part and part.Parent then
				part.Orientation = Vector3.new(0, 0, 0)
				part.Size = Vector3.new(200, 1, 200)
			else
				part = create("Part", {
					Anchored = true,
					CanCollide = true,
					Transparency = 1,
					Size = Vector3.new(200, 1, 200),
					Parent = workspace,
				})
				State.platform = part
			end
			Threads:Cancel("stickbugfield")
			Threads:Add("stickbugfield", function()
				while sBChallengeInfo.Visible and sBChallengeInfo.Position.X.Scale < 0.9 and os.clock() - startTime < 600
					and RunService.Heartbeat:Wait() do
					local inText2 = findInText(unlockedFields, targetValue.Text, true)
					if not inText2 then
						break
					end
					if inText2 ~= inText then
						local startTime = os.clock()
						while not LocalPlayer.Character:FindFirstChild("Splinter Trap") and os.clock() - startTime < 4 do
							RunService.Heartbeat:Wait()
						end
						local startTime2 = os.clock()
						while LocalPlayer.Character:FindFirstChild("Splinter Trap") and os.clock() - startTime2 < 30 do
							RunService.Heartbeat:Wait()
						end
						if Settings.stickbug.loot then
							local options = { loot = true, loot2 = true }
							done = true
							local startTime = os.clock()
							while pickTarget(options) and os.clock() - startTime < 10 do
								RunService.Heartbeat:Wait()
							end
							done = nil
						end
						if os.clock() - startTime < 6 and Settings.vars.movement == "Tween" then
							task.wait(6 - (os.clock() - startTime))
						end
						humanoidRootPart = nil
						inText = inText2
						for object in pairs(Objects.stickbug) do
							if object:FindFirstChild("HumanoidRootPart") and string.find(object.Name, "Stick Bug") then
								humanoidRootPart = object.HumanoidRootPart
							else
								continue
							end
							break
						end
					end
				end
				inText = nil
			end)
			local direction = "d"
			while inText and RunService.Heartbeat:Wait() do
				if Settings.stickbug.totem then
					farmTotem()
				end
				if inText and humanoidRootPart then
					logActivity(3, "Stick Bug Challenge")
					setField(inText)
					local allowed = humanoidRootPart.Position.Y < 300 and fieldAt(humanoidRootPart.Position) == fieldPart
					local done2 = true
					for object in pairs(Objects.stickbug) do
						local humanoidRootPart = object:FindFirstChild("HumanoidRootPart")
						if humanoidRootPart and fieldAt(humanoidRootPart.Position) == fieldPart then
							done2 = nil
						end
					end
					if done2 then
						part.Position = Vector3.new(0, 0, 0)
						if fieldAt(getRoot().Position) ~= fieldPart then
							local position = getRoot().Position
							local fieldCenter2 = fieldCenter + Vector3.new(0, 3, 0)
							local clamped = math.clamp(position.X, fieldCenter2.X - fieldSize.X / 2, fieldCenter2.X + fieldSize.X / 2)
							local clamped2 = math.clamp(position.Z, fieldCenter2.Z - fieldSize.Z / 2, fieldCenter2.Z + fieldSize.Z / 2)
							goTo(Vector3.new(clamped, fieldCenter2.Y, clamped2), inText)
						end
						if Settings.autofarm.autosprinkler and Sprinklers.field ~= inText then
							Sprinklers:Handle()
						end
						local avoid = {}
						local options = {}
						local part2 = nil
						for part in pairs(Objects.stickbugtext) do
							local field = fieldAt(part.Position)
							if field and field.Name == inText then
								part2 = part
							else
								part2 = nil
								continue
							end
							break
						end
						if inText == "Mountain Top Field" and Objects.mondo then
							local humanoidRootPart = Objects.mondo:FindFirstChild("HumanoidRootPart")
							if humanoidRootPart then
								avoid[humanoidRootPart.Position] = 40
							end
						end
						for object, objectInfo in pairs(Objects.avoid) do
							avoid[object] = objectInfo
						end
						if part2 then
							options.origin = part2.Position
							options.range = 20
						end
						if done then
							options.loot = true
							options.loot2 = true
						else
							options.skipoverlap = true
						end
						options.avoid = avoid
						farmStep(options)
					else
						local stickBug = Settings.combat.stingers and Settings.combat.wlstingers and Settings.combat.wlstingers["Stick Bug"]
						local stickBug2 = Settings.combat.starsaw and Settings.combat.wlstarsaw and Settings.combat.wlstarsaw["Stick Bug"]
						if stickBug or stickBug2 then
							useMaterials({ Skip = true, Stingers = stickBug, Starsaw = stickBug2 })
						end
						if Settings.vars.movement == "Tween" then
							local center = allowed and humanoidRootPart.Position or fieldCenter
							local platformName = allowed and "Stickbug Platform" or "Sticknymph Platform"
							if Settings.stickbug.circle then
								if direction == "d" then
									part.Position = center + Vector3.new(-20, 20, 0)
									direction = "l"
								elseif direction == "l" then
									part.Position = center + Vector3.new(0, 20, -20)
									direction = "u"
								elseif direction == "u" then
									part.Position = center + Vector3.new(20, 20, 0)
									direction = "r"
								else
									part.Position = center + Vector3.new(0, 20, 20)
									direction = "d"
								end
								goTo(part.Position, platformName, true)
							else
								local position = center + Vector3.new(0, 20, 25)
								if distanceTo(position) > 30 or math.abs(getRoot().Position.Y - center.Y - 20) > 10 then
									part.Position = position
									goTo(position + Vector3.new(0, 10, 0), platformName)
								end
								farmStep({
									origin = part.Position,
									loot = true,
									range = 30,
									ignoreflower = true,
									ignorefield = true,
									checkheight = true,
								})
							end
						else
							part.Position = Vector3.new(0, 0, 0)
							goToField()
							if Settings.autofarm.autosprinkler and Sprinklers.field ~= inText then
								Sprinklers:Handle()
							end
							local avoid = {}
							local threats = {}
							for object in pairs(Objects.stickbug) do
								local mobRoot = object:FindFirstChild("HumanoidRootPart")
								if mobRoot and fieldAt(mobRoot.Position) == fieldPart then
									local radius = string.find(object.Name, "Stick Bug") and 13 or 10
									avoid[mobRoot.Position] = radius
									table.insert(threats, mobRoot.Position)
								end
							end
							if inText == "Mountain Top Field" and Objects.mondo then
								local mondoRoot = Objects.mondo:FindFirstChild("HumanoidRootPart")
								if mondoRoot then
									avoid[mondoRoot.Position] = 40
								end
							end
							for object, objectInfo in pairs(Objects.avoid) do
								avoid[object] = objectInfo
							end
							local walkOptions = { nowait = true, avoid = avoid, skipoverlap = true }
							if not collectTarget(walkOptions) then
								local safePoint = randomFieldPoint(walkOptions, nil, true)
								if safePoint then
									getHumanoid():MoveTo(safePoint)
								elseif #threats > 0 then
									local rootPos = getRoot().Position
									local escape = Vector3.zero
									for _, mobPos in ipairs(threats) do
										local delta = (rootPos - mobPos) * Vector3.new(1, 0, 1)
										local mag = delta.Magnitude
										if mag > 0.1 and mag < 28 then
											escape += delta / (mag * mag)
										end
									end
									if escape.Magnitude > 0.001 then
										local targetPos = rootPos + escape.Unit * 16
										local clampedX = math.clamp(targetPos.X, fieldCenter.X - fieldSize.X / 2, fieldCenter.X + fieldSize.X / 2)
										local clampedZ = math.clamp(targetPos.Z, fieldCenter.Z - fieldSize.Z / 2, fieldCenter.Z + fieldSize.Z / 2)
										getHumanoid():MoveTo(Vector3.new(clampedX, rootPos.Y, clampedZ))
									end
								end
							end
						end
					end
				end
			end
			Threads:Cancel("stickbugfield")
			return
		end
	elseif Settings.stickbug.spawn and (Settings.vars.movement == "Tween" or Settings.vars.stickbugtween) then
		local optionFrame, buttonOverlay, text, matched
		if Settings.stickbug.tickets or not getCachedTime("Stick Bug") or getCachedTime("Stick Bug") < os.time() then
			if not Settings.stickbug.maintain or not Buffs.NymphBlessing
				or (Buffs.NymphBlessing.Text.Text ~= "x250" or Buffs.NymphBlessing.Percent.Size.Y.Scale < 0.1) then
				if not Settings.stickbug.tickets and not getCachedTime("Stick Bug") then
					local stats = Game:Cache({ "SystemTimes", "StickBugFreeEntry" })
					if stats and workspace:GetServerTimeNow() - stats < 129600 then
						setCachedTime("Stick Bug", os.time() + 129600 - (workspace:GetServerTimeNow() - stats))
						return
					end
				end
				if Settings.combat.demonmask and (Settings.combat.dmwhitelist and Settings.combat.dmwhitelist["Stick Bug"]
					and not LocalPlayer.Character:FindFirstChild("Demon Mask")) then
					equipMask("Demon Mask")
				end
				logActivity(3, "Stick Bug Challenge")
				Console.log("Doing Stick Bug Challenge")
				local stickBug = workspace.NPCs["Stick Bug"]
				if Settings.vars.movement == "Tween" then
					goTo(stickBug.Platform.Position, "Stick Bug")
				else
					tweenTo(stickBug.Platform.Position + Vector3.new(0, 7, 0))
				end
				local frame = LocalPlayer.PlayerGui.ScreenGui.NPC
				Interface:open(frame, "Stick Bug", "NPCs", stickBug)
				local optionFrame2 = frame.OptionFrame
				if optionFrame2.Visible and optionFrame2.Option2.Visible then
					Interface:pressButton(optionFrame2.Option2, true, true)
					local startTime = os.clock()
					while not string.find(frame.TextBox.Text, "Hey there") and os.clock() - startTime < 2 do
						RunService.Heartbeat:Wait()
					end
				end
				if not string.find(frame.TextBox.Text, "Hey there") then
					Controls["Auto Stick Bug"].Set(false)
					chooseDialogOption(frame, true)
					return
				end
				local questionBox = LocalPlayer.PlayerGui.ScreenGui.QuestionBox
				local startTime, done = os.clock()
				while frame.Visible and os.clock() - startTime < 4 and RunService.Heartbeat:Wait() do
					if questionBox.Visible then
						Interface:questionBox(Settings.stickbug.tickets, 2, true)
						continue
					end
					optionFrame = frame.OptionFrame
					if not optionFrame.Visible then
						buttonOverlay = frame.ButtonOverlay
						Interface:pressButton(buttonOverlay, true, true)
						continue
					end
					buttonOverlay = optionFrame.Option1
					if buttonOverlay then
						if buttonOverlay.TextTransparency ~= 0 and Settings.stickbug.tickets then
							buttonOverlay = optionFrame.Option2
						elseif buttonOverlay.TextTransparency ~= 0 then
							text = optionFrame.Option1.Text
							matched = string.match(text, "%(([^)]+)%)")
							if not matched then
								Console.warn(text)
								return
							end
							local unitSeconds = { 1, 60, 3600, 86400 }
							local parts = string.split(matched, ":")
							local remaining = 0
							for i, part in ipairs(parts) do
								remaining += (tonumber(string.match(part, "%d+")) or 0) * unitSeconds[#parts - i + 1]
							end
							setCachedTime("Stick Bug", os.time() + remaining)
							buttonOverlay = optionFrame.Option3
							done = true
						end
					else
						buttonOverlay = frame.ButtonOverlay
					end
					Interface:pressButton(buttonOverlay, true, true)
				end
				if not done then
					local startTime = os.clock()
					while (not sBChallengeInfo.Visible or sBChallengeInfo.Position.X.Scale > 0.9) and os.clock() - startTime < 4 do
						RunService.Heartbeat:Wait()
					end
					if sBChallengeInfo.Visible and sBChallengeInfo.Position.X.Scale < 0.9 then
						doStickBug()
					end
				end
			end
		end
	end
end
