function farmTotem()
	for totem in pairs(Objects.totems) do
		local part = totem:FindFirstChild("Part")
		if part then
			local field = fieldAt(part.Position)
			if field then
				setField(field.Name)
				local startTime = os.clock()
				while part.Parent and part.Parent.Parent and os.clock() - startTime < 180 and RunService.Heartbeat:Wait() do
					if not Settings.convert.convertHoney and not Settings.convert.convertHiveBalloon or not shouldConvert(true) then
						goToField()
						if Settings.combat.avoidmobs then
							fightNearbyBugs()
						end
						if Settings.autofarm.autosprinkler and Sprinklers.field ~= field.Name then
							Sprinklers:Handle()
						end
						if Settings.face.shiftlock then
							Interface:handleShiftLock(true)
						end
						if field.Name == "Mountain Top Field" and Objects.mondo then
							local avoid = { [Objects.mondo.HumanoidRootPart.Position] = 40 }
							for danger, radius in pairs(Objects.avoid) do
								avoid[danger] = radius
							end
							farmStep({ avoid = avoid, skipoverlap = true })
						else
							farmStep({ skipoverlap = true })
						end
					elseif shouldConvert() then
						convertHoney()
					end
				end
				if Settings.stickbug.loot then
					local startTime = os.clock()
					while os.clock() - startTime < 6 and RunService.Heartbeat:Wait() do
						goToField()
						farmStep({ loot = true, loot2 = true })
					end
				end
			end
		end
	end
end
