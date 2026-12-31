function petalHeight(petal)
	if petal.Name ~= true then
		return petal.Position.Y
	end
	local progress = (os.clock() - petal.Start) / petal.Duration
	return petal.Position.Y + 25 - 27 * math.clamp((progress - 0.15) / 0.85, 0, 1)
end

function pickTarget(options)
	local autofarm = Settings.autofarm
	local allowed = autofarm.autoxflame
		and (not options.rbc and (not options.nowait and (not options.avoid and (not options.petals and not options.dupedtokens))))
	local done = nil
	if allowed then
		local ignorefield = options.ignorefield
		done = nil
		if not ignorefield then
			done = nil
			if not options.range then
				done = nil
				if not options.origin then
					done = nil
					for _, child in ipairs(State.passivesgrid:GetChildren()) do
						local object = child:FindFirstChild("BG")
						if object then
							local icon = object:FindFirstChild("Icon")
							if icon and icon.Image == "rbxassetid://2594637519" then
								done = nil
								if icon.ImageTransparency == 0 then
									local number = tonumber(object.Text.Text)
									done = nil
									if number >= 18 then
										options.origin = fieldCenter
										options.range = number >= 22 and 30 or 40
										done = true
									end
								end
								break
							end
						end
						done = nil
					end
				end
			end
		end
	end
	local scorchingStarAura, standInPrecise, best, best2

	local function pickCrosshair()
		if options.avoid then
			for crosshair in pairs(avoidedCrosshairs) do
				options.avoid[crosshair] = nil
			end
		end
		table.clear(avoidedCrosshairs)
		if scorchingStarAura then
			local count = 0
			for object in pairs(Objects.precisemark) do
				count += 1
			end
			if count < 3 then
				scorchingStarAura = false
			end
		end
		local precision = Buffs.Precision
		local crosshairs = listCrosshairs()
		trackCrosshairGap(crosshairs)
		local markReady = autofarm.farmprecisemark and not scorchingStarAura and precision and precision.Text.Text == "x10"
			and precision.Percent.Size.Y.Scale * 60 > math.max(autofarm.precisemin, State.crosshairgap and math.min(State.crosshairgap * 2 + 5, 50) or 0)
		for _, crosshair in ipairs(crosshairs) do
			local key = crosshair.Part or crosshair
			if crosshair.Touched and not standInPrecise or isCrosshairUsed(crosshair, standInPrecise) then
				continue
			end
			local kind = standInPrecise and "Precise Convert" or "Precise"
			if markReady and not isMarkLost(crosshair, crosshairs) then
				if not crosshair.Mark then
					avoidedCrosshairs[key] = true
					continue
				end
				kind = standInPrecise and "Precise Mark Convert" or "Precise Mark"
			end
			if canReachCrosshair(crosshair, options) then
				local distance = distanceTo(crosshair.Position, true)
				if not best2 or distance < best2.d then
					best2 = { name = kind, d = distance, v = crosshair }
				end
			end
		end
		for crosshair in pairs(avoidedCrosshairs) do
			if not options.avoid then
				options.avoid = {}
			end
			options.avoid[crosshair] = 7
		end
	end

	local function pickComboCoconut()
		local wantedCombo = autofarm.comboamount
		local lastCombo = Objects.comboamount
		if wantedCombo ~= 0 and lastCombo and os.clock() - lastCombo.time <= 30 and lastCombo.amount >= wantedCombo then
			return
		end
		local closest = nil
		for coconut in pairs(Objects.combococonuts) do
			local coconutField = fieldAt(coconut.Position)
			local allowed = if options.ignorefield then not coconutField else coconutField == fieldPart
			if allowed and (not options.avoid or not crossesDanger(coconut.Position, options.avoid)) then
				local distance = distanceTo(coconut.Position, true)
				if not closest or distance < closest.distance then
					closest = { distance = distance, coconut = coconut }
				end
			end
		end
		if not closest then
			return
		end
		local coconut = closest.coconut
		if wantedCombo ~= 0 then
			Objects.comboamount = {
				time = os.clock(),
				amount = coconut.Name == true and coconut.Points or tonumber(string.match(coconut.GuiAttach.Gui.TextLabel.Text, "%d+")) or 1,
			}
		end
		return coconut
	end

	if done or options.loot then
		best = nil
		local coconut = options.combo and pickComboCoconut()
		if coconut then
			return "Combo Coconut", coconut
		end
	else
		scorchingStarAura = autofarm.autoscorchingstar and Buffs["Scorching Star Aura"]
		standInPrecise = Settings.convert.standInPrecise and not State.unloadfailed
			and LocalPlayer.CoreStats.Pollen.Value / LocalPlayer.CoreStats.Capacity.Value * 100 >= Settings.convert.standInPreciseAt
		best = nil
		local coconut = autofarm.farmcombococonuts and pickComboCoconut()
		if coconut then
			return "Combo Coconut", coconut
		end
		if standInPrecise or autofarm.farmprecise or autofarm.farmprecisemark then
			pickCrosshair()
		end
		if not options.nowait and autofarm.farmshowers then
			if Settings.detected.fastshowertween then
				for shower in pairs(Objects.showers) do
					local start = shower.Name == true and shower.Start or shower.Transparency
					local noField = not best or start < best.t
					if noField then
						noField = if options.ignorefield then not fieldAt(shower.Position) or not options.ignorefield and fieldAt(shower.Position) == fieldPart else not options.ignorefield and fieldAt(shower.Position) == fieldPart
					end
					if noField and (not options.avoid or not crossesDanger(shower.Position, options.avoid)) then
						best = { t = start, v = shower }
					end
				end
			else
				for shower, showerInfo in pairs(Objects.showers) do
					local ratio = distanceTo(shower.Position, true) / getHumanoid().WalkSpeed
					local start = shower.Name == true and shower.Start or showerInfo
					local now = os.time() + ratio
					if now < start + 1.9 then
						local elapsed = start + ratio + start + 1.9 - now
						local noField = not best or elapsed < best.score
						if noField then
							noField = if options.ignorefield then not fieldAt(shower.Position) or not options.ignorefield and fieldAt(shower.Position) == fieldPart else not options.ignorefield and fieldAt(shower.Position) == fieldPart
						end
						if noField and (not options.avoid or not crossesDanger(shower.Position, options.avoid)) then
							best = { v = shower, score = elapsed }
						end
					end
				end
			end
			if best then
				return "Shower", best.v
			end
		end
		if best2 then
			return best2.name, best2.v
		end
		if autofarm.farmdupedtokens or options.dupedtokensquest then
			for objectInfo, objectInfo2 in pairs(Objects.dupedsmiley) do
				if type(objectInfo) == "number" then
					objectInfo = objectInfo2
				end
				local offset = objectInfo.Position - Vector3.new(0, 10, 0)
				local noField = os.clock() - (objectInfo.Name == true and objectInfo.Start or objectInfo2) > Settings.autofarm.smileytime
				if noField then
					noField = if options.ignorefield then not fieldAt(offset) or not options.ignorefield and fieldAt(offset) == fieldPart else not options.ignorefield and fieldAt(offset) == fieldPart
				end
				if noField and (not options.avoid or not crossesDanger(offset, options.avoid)) then
					return "Duped Smiley", objectInfo
				end
			end
			if not Buffs.Bear then
				for objectInfo, objectInfo2 in pairs(Objects.dupedbear) do
					if type(objectInfo) == "number" then
						objectInfo = objectInfo2
					end
					local offset = objectInfo.Position - Vector3.new(0, 10, 0)
					local noField = os.clock() - (objectInfo.Name == true and objectInfo.Start or objectInfo2) > 10
					if noField then
						noField = if options.ignorefield then not fieldAt(offset) or not options.ignorefield and fieldAt(offset) == fieldPart else not options.ignorefield and fieldAt(offset) == fieldPart
					end
					if noField and (not options.avoid or not crossesDanger(offset, options.avoid)) then
						return "Duped Bear", objectInfo
					end
				end
			end
		end
		if autofarm.farmblooms or autofarm.farmpetals or options.petals then
			for petal, size in pairs(Objects.petals) do
				local collected = petal.Name ~= true and petal.Size ~= size
				local allowed = not collected and (options.ignorefield and not fieldAt(petal.Position) or petal.Name == true and petal.ZoneName == fieldName
					or petal.Name ~= true and not options.ignorefield and fieldAt(petal.Position) == fieldPart) and (not options.avoid or not crossesDanger(petal.Position, options.avoid))
				if allowed then
					local distance = distanceTo(petal.Position, true)
					local level = math.floor(petalHeight(petal) / 5)
					if not best or level < best.level or level == best.level and distance < best.d then
						best = { d = distance, level = level, v = petal }
					end
				end
			end
			if best then
				return "Petal", best.v
			end
		end
		if autofarm.farmdupedtokens or options.dupedtokensquest then
			for dupedtoken, dupedtokenInfo in pairs(Objects.dupedtokens) do
				if type(dupedtoken) == "number" then
					dupedtoken = dupedtokenInfo
				end
				local offset = dupedtoken.Position - Vector3.new(0, 10, 0)
				local noAvoid = os.clock() - (dupedtoken.Name == true and dupedtoken.Start or dupedtokenInfo.time) > 2 and (options.dupedtokensquest
					or tokenIds.duped[string.match(dupedtoken.Name == true and dupedtoken.Icon or dupedtokenInfo.decal.Texture, "%d+")])
				if noAvoid then
					noAvoid = if options.ignorefield then not fieldAt(offset) or not options.ignorefield and fieldAt(offset) == fieldPart else not options.ignorefield and fieldAt(offset) == fieldPart
				end
				if noAvoid then
					noAvoid = not options.avoid or not crossesDanger(offset, options.avoid)
				end
				if noAvoid then
					local distance = distanceTo(offset, true)
					if not best or distance < best.d then
						best = { d = distance, v = dupedtoken }
					end
				end
			end
			if best then
				return "Duped", best.v
			end
		end
		if autofarm.farmpuppyball
			and (not Buffs.ReindeerFetch or Buffs.ReindeerFetch.Text.Text ~= "x10" or Buffs.ReindeerFetch.Percent.Size.Y.Scale < 0.5) then
			for usedCrosshairName in pairs(Objects.puppyball) do
				local allowed = not usedCrosshairs[usedCrosshairName] and (if options.ignorefield then not fieldAt(usedCrosshairName.Position)
					or not options.ignorefield and fieldAt(usedCrosshairName.Position) == fieldPart else not options.ignorefield and fieldAt(usedCrosshairName.Position) == fieldPart)
				if allowed and (not options.avoid or not crossesDanger(usedCrosshairName.Position, options.avoid)) then
					return "Puppy Ball", usedCrosshairName
				end
			end
		end
		if not options.nowait and (autofarm.farmcoconuts or questNeeds("Coconuts")) or Settings.convert.coconut
			and LocalPlayer.CoreStats.Pollen.Value / LocalPlayer.CoreStats.Capacity.Value * 100 >= Settings.convert.coconutAt then
			if Settings.detected.fastcoconuttween then
				for coconut in pairs(Objects.coconuts) do
					local start = coconut.Name == true and coconut.Start or coconut.Transparency
					local noAvoid = not best or start < best.t
					if noAvoid then
						noAvoid = if options.ignorefield then not fieldAt(coconut.Position) or not options.ignorefield and fieldAt(coconut.Position) == fieldPart else not options.ignorefield and fieldAt(coconut.Position) == fieldPart
					end
					if noAvoid then
						noAvoid = not options.avoid or not crossesDanger(coconut.Position, options.avoid)
					end
					if noAvoid then
						best = { t = start, v = coconut }
					end
				end
			else
				for coconut, coconutInfo in pairs(Objects.coconuts) do
					local ratio = distanceTo(coconut.Position, true) / getHumanoid().WalkSpeed
					local start = coconut.Name == true and coconut.Start or coconutInfo
					local now = os.time() + ratio
					if now < start + 2.4 then
						local elapsed = start + ratio + start + 2.4 - now
						local noAvoid = not best or elapsed < best.score
						if noAvoid then
							noAvoid = if options.ignorefield then not fieldAt(coconut.Position) or not options.ignorefield and fieldAt(coconut.Position) == fieldPart else not options.ignorefield and fieldAt(coconut.Position) == fieldPart
						end
						if noAvoid then
							noAvoid = not options.avoid or not crossesDanger(coconut.Position, options.avoid)
						end
						if noAvoid then
							best = { v = coconut, score = elapsed }
						end
					end
				end
			end
			if best then
				return "Coconut", best.v
			end
		end
		if not options.nowait and autofarm.farmlobs then
			local now = workspace:GetServerTimeNow()
			local walkSpeed = math.max(getHumanoid().WalkSpeed, 16)
			for _, lob in pairs(Objects.lobs) do
				if not updateLob(lob) then
					continue
				end
				local inField = if options.ignorefield then not fieldAt(lob.Position) else fieldAt(lob.Position) == fieldPart
				if not inField or (options.avoid and crossesDanger(lob.Position, options.avoid)) then
					continue
				end
				local distance = distanceTo(lob.Position, true)
				local timeLeft = lob.LandTime - now
				local walkTime = math.max(distance - (lob.Reach or 9) * 0.6, 0) / walkSpeed
				if (timeLeft > -0.15 and walkTime <= timeLeft + 0.2) or lob.GroundBounces > 0 then
					local score = lob.LandTime + distance * 0.005
					if not best or score < best.score then
						best = { score = score, v = lob }
					end
				end
			end
			if best then
				return "Lob", best.v
			end
		end
		if options.blooms and not options.origin and not options.range
			and (not autofarm.autoscorchingstar or not Buffs["Scorching Star Aura"]) then
			local best = nil
			for bloom in pairs(Objects.blooms) do
				local stem = bloom:FindFirstChild("Stem")
				local noAvoid
				if stem then
					noAvoid = if options.ignorefield then not fieldAt(stem.Position) or not options.ignorefield and fieldAt(stem.Position) == fieldPart else not options.ignorefield and fieldAt(stem.Position) == fieldPart
					if noAvoid then
						noAvoid = not options.avoid or not crossesDanger(stem.Position, options.avoid)
					end
				else
					noAvoid = stem
				end
				if noAvoid then
					local distance = distanceTo(stem.Position, true)
					if not best or distance < best.d then
						best = { d = distance, v = stem }
					end
				end
			end
			if best then
				options.origin = best.v.Position
				options.range = 25
			end
		end
	end
	local link = nil
	for part in pairs(Objects.tokenlink) do
		local noAvoid = (options.ignorefield or options.loot2 or not Inventory.GetIgnoredName(part))
			and (not options.checkheight or math.abs(part.Position.Y - getRoot().Position.Y) < 6)
		if noAvoid then
			noAvoid = if options.ignorefield then not fieldAt(part.Position) or not options.ignorefield and fieldAt(part.Position) == fieldPart else not options.ignorefield and fieldAt(part.Position) == fieldPart
		end
		if noAvoid then
			noAvoid = not options.avoid or not crossesDanger(part.Position, options.avoid)
		end
		if noAvoid then
			local distance = distanceTo(part.Position, true)
			if not link or distance < link.d then
				link = { d = distance, v = part }
			end
		end
	end
	local best3, best4
	while true do
		if not best3 then
			best4 = nil
			for token in pairs(Objects.tokens) do
				local matches = token.Name == true
				local icon = matches and token.Icon or token.FrontDecal.Texture
				local loot2 = options.loot2 or not options.loot
				local ignoredName = (not options.ignorefield and not options.loot2) and Inventory.GetIgnoredName(token) or nil
				local noAvoid = (loot2 or icon ~= "rbxassetid://1472135114" and icon ~= "rbxassetid://2028574353")
					and not ignoredName
					and (not options.checkheight or math.abs(token.Position.Y - getRoot().Position.Y) < 6)
				if noAvoid then
					noAvoid = if options.ignorefield then not fieldAt(token.Position) or not options.ignorefield and fieldAt(token.Position) == fieldPart else not options.ignorefield and fieldAt(token.Position) == fieldPart
				end
				if noAvoid then
					noAvoid = not options.avoid or not crossesDanger(token.Position, options.avoid)
				end
				if noAvoid then
					local distance = distanceTo(token.Position, true)
					local rank, shared = nil, false
					if not options.ignoreprio then
						local id = string.match(icon, "%d+")
						local group = if options.loot then "sprout" else "autofarm"
						local rainbow = if matches then token.Rainbow else token:FindFirstChild("Spots")
						rank = if rainbow then 0 else tokenIds.order[group][id] or tokenIds[group][id] and math.huge
						shared = id ~= "1472135114" and (rainbow or options.loot or tokenIds.order.sprout[id] ~= nil)
					end
					if options.loot and not rank and Inventory.IsDrop(token)
						and (not options.range or (options.origin - token.Position).magnitude < options.range) then
						rank = math.huge
						shared = true
					end
					if rank and (not best3 or rank < best3.rank or rank == best3.rank and distance < best3.d) then
						best3 = { d = distance, v = token, rank = rank, shared = shared }
					elseif not options.range or (options.origin - token.Position).magnitude < options.range then
						local buffTokenName = buffTokenNames[icon]
						local ratio = nil
						if buffTokenName then
							local buffTile = secureCall(Game.BuffTile, buffTokenName)
							ratio = nil
							if buffTile then
								local timerDur = buffTile.TimerDur
								local timerStart = buffTile.TimerStart
								local timerDur2 = buffTile.TimerDur
								local rawRatio = (timerDur - (os.time() - timerStart)) / timerDur2
								if rawRatio < 0.35 then
									ratio = rawRatio
								end
							end
						end
						local loot = not best4
						if best4 then
							loot = ratio and (not best4.timeleft or ratio < best4.timeleft)
								or not best4.timeleft and distance < best4.d
						end
						if loot then
							loot = options.loot or options.skipoverlap
								or not Settings.autofarm.farmballoons2 and not Settings.autofarm.farmmarks or Overlap:check(token.Position)
						end
						if loot then
							best4 = { d = distance, v = token, timeleft = ratio }
						end
					end
				end
			end
		end
		local linkRank = not options.loot and not options.ignoreprio and tokenIds.order.autofarm["1629547638"]
		if link and (not best3 or (if linkRank then linkRank < best3.rank else not best3.shared)) then
			return "Token", link.v
		end
		if not best3 then
			break
		end
		return "Token", best3.v
	end
	if not options.loot then
		if autofarm.farmclouds then
			local jump = false
			if Buffs.Cloud then
				local scale = Buffs.Cloud.Size.Y.Scale
				if scale and scale >= 0.25 then
					jump = true
				end
			end
			if not jump then
				for cloud in pairs(Objects.clouds) do
					local noField = if options.ignorefield then not fieldAt(cloud.Plane.Position)
						or not options.ignorefield and fieldAt(cloud.Plane.Position) == fieldPart else not options.ignorefield and fieldAt(cloud.Plane.Position) == fieldPart
					if noField and (not options.avoid or not crossesDanger(cloud.Plane.Position, options.avoid)) then
						local distance = distanceTo(cloud.Plane.Position, true)
						if not best or distance < best.d then
							best = { d = distance, v = cloud.Plane }
						end
					end
				end
				if best then
					return "Cloud", best.v
				end
			end
		end
		if autofarm.farmfuzzbombs then
			for fuzzbomb in pairs(Objects.fuzzbombs) do
				local noAvoid = fuzzbomb:FindFirstChild("Plane")
					and (not options.range or (options.origin - fuzzbomb.Plane.Position).magnitude < options.range)
				if noAvoid then
					noAvoid = if options.ignorefield then not fieldAt(fuzzbomb.Plane.Position)
						or not options.ignorefield and fieldAt(fuzzbomb.Plane.Position) == fieldPart else not options.ignorefield and fieldAt(fuzzbomb.Plane.Position) == fieldPart
				end
				if noAvoid then
					noAvoid = not options.avoid or not crossesDanger(fuzzbomb.Plane.Position, options.avoid)
				end
				if noAvoid then
					local distance = distanceTo(fuzzbomb.Plane.Position, true)
					if not best or distance < best.d then
						best = { d = distance, v = fuzzbomb.Plane }
					end
				end
			end
			if best then
				return "Fuzz", best.v
			end
		end
		if autofarm.farmbubbles or questNeeds("Bubbles") or autofarm.autopopstar and (Buffs["Pop Star Aura"] or Buffs["Tidal Surge"]) then
			for bubble, bubbleInfo in pairs(Objects.bubbles) do
				if type(bubble) ~= "number" then
					bubbleInfo = bubble
				end
				local noAvoid = not options.range or (options.origin - bubbleInfo.Position).magnitude < options.range
				if noAvoid then
					noAvoid = if options.ignorefield then not fieldAt(bubbleInfo.Position) or not options.ignorefield and fieldAt(bubbleInfo.Position) == fieldPart else not options.ignorefield and fieldAt(bubbleInfo.Position) == fieldPart
				end
				if noAvoid then
					noAvoid = not options.avoid or not crossesDanger(bubbleInfo.Position, options.avoid)
				end
				if noAvoid then
					local distance = distanceTo(bubbleInfo.Position, true)
					if not best or distance < best.d then
						best = { d = distance, v = bubbleInfo }
					end
				end
			end
			if best then
				return "Bubble", best.v
			end
		end
		local jump = false
		local jump2 = false
		if autofarm.farmfires then
			if (Buffs.Flame and Buffs.Flame.Size.Y.Scale or 0) < 0.85 then
				jump2 = true
			end
		end
		if not jump2 then
			local jump2 = false
			if autofarm.autoscorchingstar and Buffs["Scorching Star Aura"] then
				if Settings.autofarm.scorchingscore == 0
					or (tonumber(string.match(Buffs["Scorching Star Aura"].Text, "%d+")) or 0) < Settings.autofarm.scorchingscore then
					jump2 = true
				end
			end
			if not jump2 then
				if autofarm.farmtriangulate then
					for part in pairs(Objects.triangulate) do
						local noField = not options.range or (options.origin - part.Position).magnitude < options.range
						if noField then
							noField = if options.ignorefield then not fieldAt(part.Position) or not options.ignorefield and fieldAt(part.Position) == fieldPart else not options.ignorefield and fieldAt(part.Position) == fieldPart
						end
						if noField and (not options.avoid or not crossesDanger(part.Position, options.avoid)) then
							return "Triangulate"
						end
					end
				end
				jump = true
			end
		end
		if not jump then
			local list = {}
			for flame, flameInfo in pairs(Objects.flames) do
				local matches = type(flameInfo) ~= "number"
				if not matches then
					flameInfo = flame
				end
				local fire = not matches and flameInfo:FindFirstChild("PF")
				local noAvoid
				if fire and flameInfo.PF.Size.Keypoints[1].Value > 1.4 then
					noAvoid = not options.range or (options.origin - flameInfo.Position).magnitude < options.range
				elseif matches then
					noAvoid = flameInfo.Size > 1.4
						and (not options.range or (options.origin - flameInfo.Position).magnitude < options.range)
				else
					noAvoid = matches
				end
				if noAvoid then
					noAvoid = if options.ignorefield then not fieldAt(flameInfo.Position) or not options.ignorefield and fieldAt(flameInfo.Position) == fieldPart else not options.ignorefield and fieldAt(flameInfo.Position) == fieldPart
				end
				if noAvoid then
					noAvoid = not options.avoid or not crossesDanger(flameInfo.Position, options.avoid)
				end
				if noAvoid then
					local done = nil
					for key, entry in pairs(list) do
						if (entry[1].Position - flameInfo.Position).magnitude < 15 then
							table.insert(list[key], flameInfo)
							done = true
						else
							done = nil
							continue
						end
						break
					end
					if not done then
						table.insert(list, { flameInfo })
					end
				else
					Objects.flames[flameInfo] = nil
					Objects.flames[flameInfo.Position] = nil
				end
			end
			local list2 = nil
			for _, entry in pairs(list) do
				if not list2 or #entry > list2[2] then
					list2 = { entry[1], #entry }
				end
			end
			if list2 then
				return "Flame", list2[1]
			end
			if autofarm.farmtriangulate then
				for part in pairs(Objects.triangulate) do
					local noField = not options.range or (options.origin - part.Position).magnitude < options.range
					if noField then
						noField = if options.ignorefield then not fieldAt(part.Position) or not options.ignorefield and fieldAt(part.Position) == fieldPart else not options.ignorefield and fieldAt(part.Position) == fieldPart
					end
					if noField and (not options.avoid or not crossesDanger(part.Position, options.avoid)) then
						return "Triangulate"
					end
				end
			end
		end
	end
	if best4 then
		return "Token", best4.v
	end
	while true do
		if not options.loot and autofarm.farmleaves then
			for leave in pairs(Objects.leaves) do
				local noAvoid = not options.range or (options.origin - leave.Position).magnitude < options.range
				if noAvoid then
					noAvoid = if options.ignorefield then not fieldAt(leave.Position) or not options.ignorefield and fieldAt(leave.Position) == fieldPart else not options.ignorefield and fieldAt(leave.Position) == fieldPart
				end
				if noAvoid then
					noAvoid = not options.avoid or not crossesDanger(leave.Position, options.avoid)
				end
				if noAvoid then
					local distance = distanceTo(leave.Position, true)
					if not best or distance < best.d then
						best = { d = distance, v = leave }
					end
				end
			end
			if best then
				break
			end
		end
		return
	end
	return "Leaf", best.v
end
