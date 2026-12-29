function shouldConvert(force, checkBalloon, farmCapacity)
	local matches
	local matches2 = force
	local pollenPercent = getPollenPercent(farmCapacity)
	if matches2 then
		local matches2 = Settings.convert.convertHoney
		if matches2 then
			local festiveBlessing = Buffs.FestiveBlessing
			matches2 = not festiveBlessing
			if not festiveBlessing then
				matches2 = pollenPercent >= Settings.convert.convertHoneyAt
				if matches2 then
					local jump = false
					if Cache.Materials.coconut then
						local coconut = Cache.Materials.coconut
						matches2 = os.time() - coconut > 10
						if not matches2 then
							jump = true
						end
					end
					if not jump then
						local microconverter = Cache.Materials.microconverter
						matches2 = not microconverter
						if microconverter then
							local microconverter = Cache.Materials.microconverter
							matches2 = os.time() - microconverter > 5
						end
					end
				end
			end
		end
		if matches2 then
			if Settings.beesmas.snowflake and not Buffs.CoolBreeze and Settings.beesmas.snowflakeAt <= pollenPercent then
				local jump = false
				if Cache.Materials.snowflake then
					local snowflake = Cache.Materials.snowflake
					if os.time() - snowflake <= 3 then
						jump = true
					end
				end
				if not jump and (fieldPart and fieldAt(getRoot().Position) == fieldPart and Inventory:Use("Snowflake", true)) then
					Cache.Materials.snowflake = os.time()
					return
				end
			end
			if Settings.convert.coconut and pollenPercent >= Settings.convert.coconutAt then
				local jump = false
				if Cache.Materials.coconut then
					local coconut = Cache.Materials.coconut
					if os.time() - coconut <= 10 then
						jump = true
					end
				end
				if not jump and (fieldPart and fieldAt(getRoot().Position) == fieldPart and Inventory:Use("Coconut", true)) then
					Cache.Materials.coconut = os.time()
					return
				end
			end
		end
		if Cache.Materials.coconut then
			local coconut = Cache.Materials.coconut
			if os.time() - coconut < 10 then
				return
			end
		end
		local matches3 = Cache.Materials.microconverter
		if matches3 then
			local microconverter = Cache.Materials.microconverter
			matches3 = os.time() - microconverter < 5
		end
		if matches3 or Buffs.FestiveBlessing
			or Settings.autofarm.autopopstar and (Buffs["Pop Star Aura"] or Buffs["Tidal Surge"]) or Settings.autofarm.autoscorchingstar and Buffs["Scorching Star Aura"] or Settings.autofarm.autogummystar and Buffs["Gummy Star Aura"] then
			return
		end
		matches = Settings.convert.convertHoney and (Settings.convert.instantToggle
			and (Settings.convert.instantType and (not Buffs.FestiveBlessing and pollenPercent >= Settings.convert.convertHoneyAt)))
		if matches then
			local jump = false
			if Cache.Materials.coconut then
				local coconut = Cache.Materials.coconut
				matches = os.time() - coconut > 10
				if not matches then
					jump = true
				end
			end
			if not jump then
				local microconverter = Cache.Materials.microconverter
				matches = not microconverter
				if microconverter then
					local microconverter = Cache.Materials.microconverter
					matches = os.time() - microconverter > 5
				end
			end
		end
	else
		matches = matches2
	end
	if matches then
		local converted = useInstantConverter()
		if converted then
			return shouldConvert(true)
		end
		if converted == "continue" then
			return
		end
	end
	if checkBalloon and (pollenPercent > 0 or Settings.convert.convertHiveBalloon and hasHiveBalloon() and (Settings.convert.alwaysConvertBalloon
		or Settings.convert.convert6xBubbleBloat and Buffs.BubbleBloat and Buffs.BubbleBloat.Size.Y.Scale > 0.8)) then
		return true
	end
	local blessingLeft = Buffs.Balloon and Buffs.Balloon.Percent.Size.Y.Scale * 60 or 0
	local urgentBlessing = blessingLeft <= math.min(Settings.convert.convertHiveBalloonAt, 15)
	if Settings.convert.convertHiveBalloon and hasHiveBalloon() and blessingLeft <= Settings.convert.convertHiveBalloonAt
		and (checkBalloon or urgentBlessing or pollenPercent >= Settings.convert.convertHoneyAt) then
		if Settings.convert.resetWhenConverting and distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
			getHumanoid().Health = 0
			LocalPlayer.CharacterAdded:Wait()
		else
			if matches2 then
				if Settings.convert.autoHoneyMask and not LocalPlayer.Character:FindFirstChild("Honey Mask") then
					equipMask("Honey Mask")
				end
				matches2 = Settings.convert.instantToggle
				if matches2 then
					matches2 = Settings.convert.instantType
					if matches2 then
						matches2 = Settings.convert.instantType.Whirligig
						if matches2 then
							local whirligig = Cache.Materials.whirligig
							matches2 = not whirligig
							if whirligig then
								local whirligig = Cache.Materials.whirligig
								matches2 = os.time() - whirligig > 180
							end
						end
					end
				end
			end
			if not matches2 or (distanceTo(LocalPlayer.SpawnPos.Value.Position, true) <= 9 or not Inventory:Use("Whirligig")) then
				return true
			end
			Cache.Materials.whirligig = os.time()
		end
		task.wait(1)
		return true
	end
	if Settings.convert.convertHiveBalloon and hasHiveBalloon() and Settings.convert.convertHoneyAt <= pollenPercent then
		local noConvertField = not Settings.convert.convertField
			or (if fieldPart then fieldAt(getRoot().Position) == fieldPart or distanceTo(ShopPositions.Ace) < 20 else distanceTo(ShopPositions.Ace) < 20)
		if noConvertField and (Settings.convert.alwaysConvertBalloon
			or Settings.convert.convert6xBubbleBloat and Buffs.BubbleBloat and Buffs.BubbleBloat.Size.Y.Scale > 0.8) then
			if Settings.convert.waitBeforeConverting then
				local lastfullbag = State.lastfullbag
				if os.clock() - lastfullbag < Settings.convert.timeToWait then
					return
				end
			end
			if Settings.convert.resetWhenConverting and distanceTo(LocalPlayer.SpawnPos.Value.Position, true) > 9 then
				getHumanoid().Health = 0
				LocalPlayer.CharacterAdded:Wait()
			elseif matches2 then
				if Settings.convert.autoHoneyMask and not LocalPlayer.Character:FindFirstChild("Honey Mask") then
					equipMask("Honey Mask")
				end
				if not Settings.convert.instantToggle or not Settings.convert.instantType
					or not Settings.convert.instantType.Whirligig then
					return true
				end
				if Cache.Materials.whirligig then
					local whirligig = Cache.Materials.whirligig
					if os.time() - whirligig <= 180 then
						return true
					end
				end
				if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) <= 9 or not Inventory:Use("Whirligig") then
					return true
				end
				Cache.Materials.whirligig = os.time()
			else
				return true
			end
			task.wait(1)
			return true
		end
	end
	if Settings.convert.convertHoney and Settings.convert.convertHoneyAt <= pollenPercent and not Buffs.FestiveBlessing then
		if Settings.convert.convertField
			and not (if fieldPart then fieldAt(getRoot().Position) == fieldPart or distanceTo(ShopPositions.Ace) < 20 else distanceTo(ShopPositions.Ace) < 20) then
			return
		end
		if Settings.convert.waitBeforeConverting then
			local lastfullbag = State.lastfullbag
			if os.clock() - lastfullbag < Settings.convert.timeToWait then
				return
			end
		end
		if not Settings.convert.resetWhenConverting then
			return true
		end
	else
		return
	end
	if distanceTo(LocalPlayer.SpawnPos.Value.Position, true) <= 9 then
		return true
	end
	getHumanoid().Health = 0
	LocalPlayer.CharacterAdded:Wait()
	task.wait(1)
	if Settings.convert.convertHiveBalloon and hasHiveBalloon() then
		return true
	end
end
