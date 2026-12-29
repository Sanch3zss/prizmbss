function mainStep()
	local autofarm = Settings.autofarm
	local toys = Settings.toys
	if Settings.anomalies.enabled then
		Anomalies.Farm()
	end
	if not Inventory.CanUnloadOnCrosshair() then
		killBosses()
		doChores()
	end
	local options, done, matches, matches2, field, fieldName2, farmposition, z, matches3, position

	local function farmSecondField()
		local field2start = State.field2start
		if os.clock() - field2start < autofarm.fieldinterval * 60 then
			setField(autofarm.field2)
			done = true
		end
	end

	local function moveToFarmPosition()
		local newVector
		local x
		local y
		local ratio
		if farmposition ~= "Right" or matches3 then
			newVector = Vector3.new
			x = fieldCenter.X
			y = getRoot().Position.Y
			ratio = fieldCenter.Z
		else
			newVector = Vector3.new
			x = fieldCenter.X
			y = getRoot().Position.Y
			ratio = fieldCenter.Z + z / 2
		end
		position = newVector(x, y, ratio)
	end

	local function claimBadges()
		if matches then
			ToyUser.time.Badges = os.clock()
			local stats = Game:Cache()
			local sets = secureCall(Game.Badges.GetSets)
			if sets then
				for key in pairs(sets) do
					local setData = secureCall(Game.Badges.GetSetData, key, stats)
					if setData and setData.NextTier and setData.PercentProgress == 1 then
						Console.log("Claiming", setData.TierName)
						Game:Event("BadgeEvent", "Collect", key)
						task.wait(0.5)
					end
				end
			end
		end
	end

	local function farmComboField()
		if State.combococonut then
			if not State.combofield then
				local best = nil
				for fieldName2 in pairs(unlockedFields) do
					if fieldName2 ~= fieldName then
						local distance = distanceTo(workspace.FlowerZones[fieldName2].Position, true)
						if not best or distance < best.d then
							best = { d = distance, v = fieldName2 }
						end
					end
				end
				if best then
					State.combofield = best.v
				end
			end
			if State.combofield then
				options.loot = true
				options.combo = true
				setField(State.combofield)
			end
		end
	end

	local function alternateFields()
		local field1start = State.field1start
		done = nil
		if os.clock() - field1start < autofarm.fieldinterval * 60 then
			setField(autofarm.field1)
		elseif not done then
			if autofarm.field2 ~= "None" then
				if not State.field2start then
					State.field2start = os.clock()
				end
				farmSecondField()
			end
			if not done and autofarm.field3 ~= "None" then
				if not State.field3start then
					State.field3start = os.clock()
				end
				local field3start = State.field3start
				if os.clock() - field3start < autofarm.fieldinterval * 60 then
					setField(autofarm.field3)
				else
					State.field1start = os.clock()
					State.field2start = nil
					State.field3start = nil
					setField(autofarm.field1)
				end
			end
		end
	end

	local function farmPattern()
		if autofarm.patternenabled and (not autofarm.patternblacklist or not autofarm.patternblacklist[fieldName]) then
			runPattern()
		elseif autofarm.farmposenabled then
			farmposition = autofarm.farmposition
			local x = fieldSize.X
			z = fieldSize.Z
			matches3 = x > z
			local jump = false
			if farmposition == "Left" and matches3 then
				local z = fieldCenter.Z
				position = Vector3.new(fieldCenter.X - x / 2, getRoot().Position.Y, z)
				if position then
					if not position then
						moveToFarmPosition()
					end
					options.origin = position
					options.range = 40
					farmStep(options)
					jump = true
				end
			end
			if not jump then
				if farmposition ~= "Left" or matches3 then
					position = farmposition == "Right"
					if position then
						if matches3 then
							local ratio = fieldCenter.X + x / 2
							local z = fieldCenter.Z
							position = Vector3.new(ratio, getRoot().Position.Y, z)
						else
							position = matches3
							moveToFarmPosition()
						end
					elseif not position then
						moveToFarmPosition()
					end
				else
					local ratio = fieldCenter.Z - z / 2
					position = Vector3.new(fieldCenter.X, getRoot().Position.Y, ratio)
					if not position then
						moveToFarmPosition()
					end
				end
				options.origin = position
				options.range = 40
				farmStep(options)
			end
		else
			farmStep(options)
		end
	end

	local function farmWithMaterials()
		if Settings.toys.materials or options.gooquest then
			useMaterials({ Gumdrops = options.gooquest })
		end
		if Settings.face.shiftlock then
			Interface:handleShiftLock(true)
		end
		farmPattern()
	end

	local function killAphids()
		if Settings.combat.killAphid then
			for aphid in pairs(Objects.aphids) do
				local startTime = os.clock()
				local humanoidRootPart = aphid:FindFirstChild("HumanoidRootPart")
				while not humanoidRootPart and aphid.Parent and os.clock() - startTime < 1 do
					humanoidRootPart = aphid:FindFirstChild("HumanoidRootPart")
					RunService.Heartbeat:Wait()
				end
				if humanoidRootPart and aphid.Parent then
					local field = fieldAt(humanoidRootPart.Position)
					local startTime = os.clock()
					if field == fieldPart then
						while aphid.Parent and os.clock() - startTime < 30 and RunService.Heartbeat:Wait() do
							if fieldAt(getRoot().Position) ~= field then
								error("return", 0)
							end
							farmStep({ avoid = { [humanoidRootPart.Position] = 20 }, loot = true })
						end
						farmFor({
							ignoreprio = true,
							loot2 = true,
							loot = true,
							origin = humanoidRootPart.Position,
							range = 25,
						}, 9)
					end
				end
			end
		end
		if autofarm.autosprinkler and Sprinklers.field ~= fieldName then
			Sprinklers:Handle()
		end
		farmWithMaterials()
	end

	local function farmFieldStep()
		logActivity(1)
		goToField()
		if State.farmfield ~= fieldPart then
			State.farmfield = fieldPart
			State.farmcapacity = nil
		end
		if fieldName == "Mountain Top Field" and Objects.mondo then
			local options = { [Objects.mondo.HumanoidRootPart.Position] = 40 }
			for optionName, objectInfo in pairs(Objects.avoid) do
				options[optionName] = objectInfo
			end
			farmStep({ avoid = options, skipoverlap = true })
		else
			if Settings.combat.avoidmobs and not Inventory.CanUnloadOnCrosshair() then
				fightNearbyBugs()
			end
			killAphids()
		end
	end

	local function farmComboCoconuts()
		if autofarm.farmcombococonuts and autofarm.combofield then
			for combococonut in pairs(Objects.combococonuts) do
				if combococonut.Name == true then
					local points = combococonut.Points
					if points then
						if points <= 0 then
							continue
						end
					else
						local number = tonumber(string.match(combococonut.GuiAttach.Gui.TextLabel.Text, "%d+"))
						if not number or number <= 0 then
							continue
						end
					end
				else
					local number = tonumber(string.match(combococonut.GuiAttach.Gui.TextLabel.Text, "%d+"))
					if not number or number <= 0 then
						continue
					end
				end
				State.combococonut = os.clock()
				break
			end
			if State.combococonut then
				local combococonut = State.combococonut
				if os.clock() - combococonut > 5 then
					State.combofield = nil
				else
					farmComboField()
				end
			else
				farmComboField()
			end
		end
		if fieldName == "Stump Field" then
			killStumpSnail(true)
		end
		farmFieldStep()
	end

	local function followGuidingStar()
		if not options.gooquest then
			if autofarm.autoguidingstar then
				local jump = false
				for fieldName, objectInfo in pairs(Objects.guiding) do
					matches2 = objectInfo ~= true
					local allowed = not matches2
					local matches
					if matches2 then
						field = allowed
						matches = unlockedFields[fieldName]
						if not matches then
							matches = (if matches2 then allowed else field) and unlockedFields[field.Name]
						end
					else
						field = fieldAt(fieldName.Position)
						matches = (if matches2 then allowed else field) and unlockedFields[field.Name]
					end
					if matches then
						if matches2 then
							matches = fieldName ~= "Coconut Field"
							if not matches then
								matches = (if matches2 then allowed else field.Name ~= "Coconut Field") or isMobReady(Spawners.CoconutCrab)
							end
						else
							matches = (if matches2 then allowed else field.Name ~= "Coconut Field") or isMobReady(Spawners.CoconutCrab)
						end
					end
					if matches then
						if autofarm.guidingfieldblacklist and autofarm.guidingfieldblacklist[matches2 and fieldName or field.Name] then
							Objects.guiding[fieldName] = nil
							continue
						end
						jump = true
					else
						Objects.guiding[fieldName] = nil
						continue
					end
					break
				end
				if jump then
					if not matches2 or not fieldName2 then
						fieldName2 = field.Name
					end
					setField(fieldName2)
				end
			end
			if toys.enabled and Settings.boosters.enabled2 and Settings.boosters.allowed then
				useFieldBoosters()
			elseif toys.farmwinds then
				useFieldBoosters()
			end
		end
	end

	local function followGummyBeacon()
		if Settings.beesmas.gummybeacon and Objects.gummybeacon
			and (not Settings.beesmas.gummybeacon3 or not Settings.beesmas.gummybeacon3[Objects.gummybeacon]) then
			setField(Objects.gummybeacon)
		end
		followGuidingStar()
	end

	local function runQuests()
		if Settings.planters.enabled and Settings.planters.method == "Manual" and Settings.planters.manual.farmfield then
			local planter = findPlanter(Settings.planters.manual.planter1.planter)
			if planter then
				setField(planter.field)
			end
		end
		if Settings.autoquest.enabled then
			doQuests(options)
		end
		followGummyBeacon()
	end

	local function followPlanters()
		if Settings.planters.enabled and Settings.planters.method == "Nectar" and Settings.planters.nectar.farmfield then
			local nextPlanter, planters, firstIndex = ipairs(Objects.planters)
			local packed = table.pack(nextPlanter(planters, firstIndex))
			if packed[1] ~= nil then
				setField(packed[2].field)
			end
		end
		runQuests()
	end

	local function checkBadges()
		if autofarm.badgesclaim then
			local badges = ToyUser.time.Badges
			matches = not badges
			if badges then
				local badges = ToyUser.time.Badges
				matches = os.clock() - badges > 10
			end
			claimBadges()
		end
		followPlanters()
	end

	local function farmBadgeField()
		if autofarm.farmbadges then
			local badge = State.badge
			local jump = false
			if badge then
				local time = badge.time
				if os.clock() - time > 3 then
					local setData = secureCall(Game.Badges.GetSetData, badge.name, Game:Cache())
					if setData and setData.PercentProgress < 1 then
						if (setData.LastTier or 0) == badge.Tier then
							badge.time = os.clock()
							setField(badge.field)
							jump = true
						else
							badge = nil
						end
					else
						badge = nil
					end
				end
			end
			if not jump then
				if badge then
					setField(badge.field)
				else
					local stats = Game:Cache()
					local options = nil
					for fieldName in pairs(unlockedFields) do
						if not autofarm.badgebl or not autofarm.badgebl[fieldName] then
							local text = string.gsub(string.gsub(string.gsub(fieldName, " Field", ""), " Patch", ""), " Forest", "")
							local setData = secureCall(Game.Badges.GetSetData, text, stats)
							local allowed
							if setData then
								allowed = setData.PercentProgress < 1
								if allowed then
									local allowed2 = not options or autofarm.badgep == "Highest Level" and (setData.LastTier or 0) > options.Tier
										or autofarm.badgep == "Lowest Level" and (setData.LastTier or 0) < options.Tier
									allowed = allowed2 or autofarm.badgep == "Lowest Pollen Needed"
										and setData.GoalAmount - setData.CurrentAmount < options.Goal - options.Current
								end
							else
								allowed = setData
							end
							if allowed then
								options = {
									Tier = setData.LastTier or 0,
									Current = setData.CurrentAmount,
									Goal = setData.GoalAmount,
									field = fieldName,
									name = text,
								}
							end
						end
					end
					if options then
						Console.log("Farming badge in", options.field)
						setField(options.field)
						options.time = os.clock()
						State.badge = options
					else
						Controls["Farm Badges"].Set(false)
						Gui.Notify("Farm Badges", "No badges found")
					end
				end
			end
		end
		checkBadges()
	end

	local function startFieldFarm()
		setField(autofarm.field1)
		options = { blooms = autofarm.farmblooms }
		local jump = false
		if Settings.misc.follow then
			if Settings.misc.follow ~= "None" then
				local found = workspace:FindFirstChild(Settings.misc.follow)
				if found then
					local field = fieldAt(found.HumanoidRootPart.Position)
					if field and field ~= State.followfield and unlockedFields[field.Name]
						and (not Settings.misc.followfieldblacklist or not Settings.misc.followfieldblacklist[field.Name]) then
						State.followfield = field
					end
				end
				if State.followfield then
					setField(State.followfield.Name)
				end
				if Settings.autoquest.enabled then
					doQuests(options)
				end
				farmComboCoconuts()
				jump = true
			end
		end
		if not jump then
			if Settings.misc.farmmultiplefields then
				if not State.field1start then
					State.field1start = os.clock()
				end
				alternateFields()
			end
			farmBadgeField()
			farmComboCoconuts()
		end
	end

	local function pickMask()
		local matches
		local jump = false
		if not Settings.convert.autoHoneyMask then
			matches = Settings.combat.demonmask
			if not matches then
				jump = true
			end
		end
		if not jump then
			matches = Settings.vars.movement == "Tween" or Settings.convert.defaultMask ~= "Demon Mask"
		end
		if matches and not LocalPlayer.Character:FindFirstChild(Settings.convert.defaultMask) then
			equipMask(Settings.convert.defaultMask)
		end
		startFieldFarm()
	end

	Inventory.TrackCapacity()
	local farmCapacity = State.farmcapacity
	if (Settings.convert.convertHoney or Settings.convert.convertHiveBalloon) and not Inventory.CanUnloadOnCrosshair()
		and shouldConvert(true, nil, farmCapacity) then
		if not shouldConvert(nil, nil, farmCapacity) then
			return
		end
	else
		logActivity(1)
		if Settings.combat.snail and State.bees >= 15 then
			killStumpSnail()
		end
		pickMask()
		return
	end
	convertHoney()
end
