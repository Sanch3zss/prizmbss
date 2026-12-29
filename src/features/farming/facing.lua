function faceTarget(enable)
	if enable then
		if not Threads:Get("face") then
			Threads:Add("face", function()
				while RunService.Heartbeat:Wait() do
					if Settings.autofarm.enabled and not State.stop and not State.stopface then
						local field = fieldAt(getRoot().Position)
						local options = nil
						if field then
							options = nil
							if Settings.face.bubbles then
								options = nil
								for bubble, bubbleInfo in pairs(Objects.bubbles) do
									if type(bubble) ~= "number" then
										bubbleInfo = bubble
									end
									if distanceTo(bubbleInfo.Position, true) > 6 and fieldAt(bubbleInfo.Position) == field then
										local distance = distanceTo(bubbleInfo.Position, true)
										if not options or options.d < distance then
											options = { d = distance, v = bubbleInfo }
										end
									end
								end
							end
							if Settings.face.gbubbles then
								for bubble, bubbleInfo in pairs(Objects.bubbles) do
									if type(bubble) ~= "number" then
										bubbleInfo = bubble
									end
									if (bubbleInfo.Name == true and bubbleInfo.Gold
										or bubbleInfo.Name ~= true and bubbleInfo.BrickColor.Name == "Fire Yellow") and distanceTo(bubbleInfo.Position, true) > 6 and fieldAt(bubbleInfo.Position) == field then
										local distance = distanceTo(bubbleInfo.Position, true)
										if not options or options.d < distance then
											options = { d = distance, v = bubbleInfo }
										end
									end
								end
							end
							if Settings.face.balloons and Buffs["Tidal Surge"] then
								for balloon in pairs(Objects.balloons) do
									if balloon:FindFirstChild("BalloonBody") and balloon:FindFirstChild("PlayerName")
										and balloon.PlayerName.Value == LocalPlayer.Name and distanceTo(balloon.BalloonBody.Position, true) > 6 and fieldAt(balloon.BalloonBody.Position) == field then
										local distance = distanceTo(balloon.BalloonBody.Position, true)
										if options then
											if options.d < distance then
												options = { d = distance, v = balloon.BalloonBody }
											end
										else
											options = { d = distance, v = balloon.BalloonBody }
										end
									end
								end
							end
							if Settings.face.gballoons and Buffs["Tidal Surge"] then
								for balloon in pairs(Objects.balloons) do
									if balloon:FindFirstChild("BalloonBody") and balloon:FindFirstChild("PlayerName")
										and balloon.PlayerName.Value == LocalPlayer.Name and balloon.BalloonBody.BrickColor.Name == "Gold" and distanceTo(balloon.BalloonBody.Position, true) > 6 and fieldAt(balloon.BalloonBody.Position) == field then
										local distance = distanceTo(balloon.BalloonBody.Position, true)
										if options then
											if options.d < distance then
												options = { d = distance, v = balloon.BalloonBody }
											end
										else
											options = { d = distance, v = balloon.BalloonBody }
										end
									end
								end
							end
							if Settings.face.blooms then
								for bloom in pairs(Objects.blooms) do
									local stem = bloom:FindFirstChild("Stem")
									if stem and distanceTo(stem.Position, true) > 6 and fieldAt(stem.Position) == field then
										local distance = distanceTo(stem.Position, true)
										if not options or distance > options.d then
											options = { d = distance, v = stem }
										end
									end
								end
							end
							if Settings.face.fires and Settings.face.refresh then
								local done = nil
								for flame, flameInfo in pairs(Objects.flames) do
									local matches = type(flameInfo) ~= "number"
									if matches then
										flame = flameInfo
									end
									local matches2 = not matches
									local allowed = (if matches then matches2 else flame:FindFirstChild("PF"))
										and flame.PF.Size.Keypoints[1].Value > 1.4 and flame.PF.Color.Keypoints[1].Value.G > 0.2 or matches and flame.Size > 1.4 and not flame.Dark
									if allowed and fieldAt(flame.Position) == field then
										local distance = distanceTo(flame.Position, true)
										local allowed
										if matches and flame.T > 3 then
											allowed = distance < 30
											if not allowed then
												allowed = (if matches then matches2 else os.clock() - flameInfo < 3) and distance < 30
											end
										else
											allowed = (if matches then matches2 else os.clock() - flameInfo < 3) and distance < 30
										end
										if allowed then
											done = true
										end
										local allowed2
										if matches and flame.T < 3 and distance > 4 then
											allowed2 = distance < 30 or matches2 and distance > 4 and distance < 30
										else
											if not matches then
												matches2 = os.clock() - flameInfo > 3
											end
											allowed2 = matches2 and distance > 4 and distance < 30
										end
										if allowed2 then
											allowed2 = not options or not options.flame or distance < options.d
										end
										if allowed2 then
											options = { flame = true }
										else
											if distance <= 4 or options and (options.flame or distance >= options.d) then
												continue
											end
											options = {}
										end
										options.d = distance
										options.v = flame
									end
								end
								if options and options.flame then
									State.stopdig = nil
								else
									State.stopdig = done
								end
							elseif Settings.face.fires then
								for flame, flameInfo in pairs(Objects.flames) do
									local matches = type(flameInfo) ~= "number"
									if not matches then
										flameInfo = flame
									end
									local allowed = if matches or not flameInfo:FindFirstChild("PF") or flameInfo.PF.Size.Keypoints[1].Value <= 1.4 then matches and flameInfo.Size > 1.4 and not flameInfo.Dark else flameInfo.PF.Color.Keypoints[1].Value.G > 0.2
										or matches and flameInfo.Size > 1.4 and not flameInfo.Dark
									if allowed and fieldAt(flameInfo.Position) == field then
										local distance = distanceTo(flameInfo.Position, true)
										if distance > 4 and (not options or distance < options.d) then
											options = { d = distance, v = flameInfo }
										end
									end
								end
							end
							if (not options or not options) and (Settings.face.center and distanceTo(fieldCenter, true) > 6) then
								options = { v = field }
							end
						end
						if Settings.face.method == "BodyGyro" then
							local root = getRoot()
							local bodyGyro = State.gyro
							if not bodyGyro then
								bodyGyro = create("BodyGyro", { D = 0, P = 5000, Parent = root })
								State.gyro = bodyGyro
							end
							if options then
								bodyGyro.MaxTorque = Vector3.new(0, math.huge, 0)
								bodyGyro.CFrame = CFrame.new(root.Position, options.v.Position)
							else
								bodyGyro.MaxTorque = Vector3.new(0, 0, 0)
							end
						elseif options then
							if UserInputService.MouseIcon ~= "rbxasset://textures/MouseLockedCursor.png" then
								Interface.prepareInput()
								Interface.pressKey(Enum.KeyCode.LeftShift)
							end
							local valuePosition = options.v.Position
							local currentCamera = workspace.CurrentCamera
							currentCamera.CFrame = CFrame.lookAt(currentCamera.CFrame.Position, Vector3.new(valuePosition.X, currentCamera.CFrame.Position.Y - 30, valuePosition.Z))
						end
					elseif not State.questgyro and State.gyro then
						State.gyro:Destroy()
						State.gyro = nil
					else
						State.stopdig = nil
					end
				end
			end)
			return
		end
	elseif not Settings.face.balloons and not Settings.face.gballoons then
		if not Settings.face.bubbles and not Settings.face.gbubbles and not Settings.face.blooms and not Settings.face.center
			and not Settings.face.fires then
			Threads:Cancel("face")
			State.stopdig = nil
			if not State.questgyro and State.gyro then
				State.gyro:Destroy()
				State.gyro = nil
			end
		end
		return
	end
end
