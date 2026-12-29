function killMondo(fromQuest, wait)
	local mondo = Objects.mondo
	local jump = false
	if not mondo then
		if Settings.combat.mondoprep then
			local number
			local text = workspace.Clock.SurfaceGui.TextLabel.Text
			local matched, second = string.match(text, "(%d+):(%d+)")
			local jump2 = false
			if matched or second then
				if matched then
					number = tonumber(matched) * 60 + tonumber(second)
				else
					number = tonumber(second)
					if not number then
						jump2 = true
					end
				end
			else
				local matched = string.match(text, "%d+")
				number = tonumber(matched)
				if not number then
					jump2 = true
				end
			end
			if jump2 then
				jump = true
			else
				if number > Settings.combat.mondopreptime then
					jump = true
				else
					Console.log("Preparing to kill Mondo Chick")
					if Settings.combat.demonmask and Settings.combat.dmwhitelist and Settings.combat.dmwhitelist["Mondo Chick"]
						and not LocalPlayer.Character:FindFirstChild("Demon Mask") then
						equipMask("Demon Mask")
					end
					setField("Mountain Top Field")
					local startTime = os.clock()
					while not Objects.mondo and os.clock() - startTime < 60 and RunService.Heartbeat:Wait() do
						logActivity(1, "Waiting for Mondo Chick")
						goToField()
						if Settings.autofarm.autosprinkler and Sprinklers.field ~= fieldPart.Name then
							Sprinklers:Handle()
						end
						if Settings.face.shiftlock then
							Interface:handleShiftLock(true)
						end
						farmStep({})
					end
					if Objects.mondo then
						mondo = Objects.mondo
					else
						jump = true
					end
				end
			end
		else
			jump = true
		end
	end
	if not jump then
		local humanoidRootPart = mondo:FindFirstChild("HumanoidRootPart")
		if humanoidRootPart then
			local jump = false
			if not fromQuest and Settings.combat.mondochicktime < 15 then
				local scale = nil
				for _, child in ipairs(mondo.Head.GuiAttachment.MonsterGui:GetChildren()) do
					if child.Name == "BarRow" and child:FindFirstChild("Bar") and string.find(child.Bar.NumberLabel.Text, "Time") then
						scale = child.Bar.FillBar.Size.X.Scale
					else
						scale = nil
						continue
					end
					break
				end
				if scale and Settings.combat.mondochicktime >= scale * 15 then
					if Settings.combat.demonmask and Settings.combat.dmwhitelist
						and (Settings.combat.dmwhitelist["Mondo Chick"] and not LocalPlayer.Character:FindFirstChild("Demon Mask")) then
						equipMask("Demon Mask")
					end
				else
					jump = true
				end
			end
			if not jump then
				logActivity(3, "Killing Mondo Chick")
				setField("Mountain Top Field")
				if not fromQuest then
					Console.log("Killing Mondo Chick")
				end
				local jump = false
				while mondo.Parent and RunService.Heartbeat:Wait() do
					if getHumanoid().Health == 0 then
						error("return", 0)
					end
					if fieldAt(getRoot().Position) ~= fieldPart then
						local position = getRoot().Position
						local fieldCenter2 = fieldCenter + Vector3.new(0, 3, 0)
						local clamped = math.clamp(position.X, fieldCenter2.X - fieldSize.X / 2, fieldCenter2.X + fieldSize.X / 2)
						local clamped2 = math.clamp(position.Z, fieldCenter2.Z - fieldSize.Z / 2, fieldCenter2.Z + fieldSize.Z / 2)
						goTo(Vector3.new(clamped, fieldCenter2.Y, clamped2), "Mountain Top Field")
					end
					local allowed = Settings.combat.stingers and (Settings.combat.wlstingers and Settings.combat.wlstingers["Mondo Chick"])
					local allowed2 = Settings.combat.starsaw and (Settings.combat.wlstarsaw and Settings.combat.wlstarsaw["Mondo Chick"])
					if allowed or allowed2 then
						useMaterials({ Skip = true, Stingers = allowed, Starsaw = allowed2 })
					end
					local options = { [humanoidRootPart.Position] = 40 }
					for optionName, objectInfo in pairs(Objects.avoid) do
						options[optionName] = objectInfo
					end
					if wait then
						for object in pairs(Objects.cogs) do
							if object:FindFirstChild("Body") then
								options[object.Body] = 20
							end
						end
						for goldcog in pairs(Objects.goldcogs) do
							if goldcog:FindFirstChild("Body") then
								options[goldcog.Body] = 20
							end
						end
						for cogturret in pairs(Objects.cogturrets) do
							local body = cogturret:FindFirstChild("Body")
							if body then
								options[body.Position] = 20
							end
						end
						for object in pairs(Objects.partycog) do
							if object:FindFirstChild("Body") then
								options[object.Body] = 20
							end
						end
						for object in pairs(Objects.partycogturret) do
							if object:FindFirstChild("Body") then
								options[object.Body] = 20
							end
						end
					end
					farmStep({ avoid = options, skipoverlap = true })
					if fromQuest then
						jump = true
						break
					end
				end
				if not jump then
					if Settings.combat.lootmondo then
						local startTime = os.clock()
						while os.clock() - startTime < 60 and RunService.Heartbeat:Wait() do
							if getHumanoid().Health == 0 then
								error("return", 0)
							end
							goToField()
							farmStep({ loot = true })
						end
					elseif not fromQuest then
						local stats = Webhook.stats
						stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1
						return
					end
				end
			end
		end
	end
end
