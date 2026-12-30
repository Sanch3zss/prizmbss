function ToyUser:Do(toyName, quiet)
	if toyName ~= "Ant Pass Dispenser" and toyName ~= "Robo Pass Dispenser" then
		if self.time[toyName] then
			local entry = self.time[toyName]
			if os.clock() - entry < 300 then
				return
			end
		end
		if getCachedTime(toyName) and os.time() < getCachedTime(toyName) then
			return
		end
	end
	local toy = workspace.Toys[toyName]
	local platformPosition = toy.Platform.Position
	if toyName == "Free Ant Pass Dispenser" and Inventory:Has({ ["Ant Pass"] = 10 }) then
		self.time[toyName] = os.clock()
		return
	end
	local matches = toyName == "Free Robo Pass Dispenser"
	if matches then
		matches = Inventory:Has({ ["Robo Pass"] = 10 })
	end
	if matches then
		self.time[toyName] = os.clock()
		return
	end
	if toyName == "Free Ant Pass Dispenser" then
		Inventory.time["Ant Pass"] = nil
	elseif toyName == "Free Robo Pass Dispenser" then
		Inventory.time["Robo Pass"] = nil
	end
	if not getCachedTime(toyName) and toyName ~= "Ant Pass Dispenser"
		and (toyName ~= "Robo Pass Dispenser" and toyName ~= "Blue Portal") and toyName ~= "Red Portal" then
		local toysText, toyColor = secureCall(Game.ToysText, LocalPlayer, toy)
		if not toysText then
			setCachedTime(toyName, os.time() + 30)
			return
		end
		if toyColor == "Red" then
			local text = string.gsub(string.gsub(string.lower(toysText), "%(%d+ royal jellies%)", ""), "%(rank", "")
			if string.find(text, "this wreath looks frankly uninspired") then
				return "error"
			end
			while true do
				if string.find(text, "discover 5 blue bee types") then
					Settings.boosters.allowed["Blue Field Booster"] = nil
				elseif string.find(text, "discover 5 red bee types") then
					Settings.boosters.allowed["Red Field Booster"] = nil
				else
					if not string.find(text, "discover 20 bee types") then
						break
					end
					Settings.boosters.allowed["Field Booster"] = nil
				end
				Controls.Boosters.Set(Settings.boosters.allowed)
				return
			end
			local now
			if string.find(text, "a gummy siege is in progress") then
				now = os.time() + 300
			elseif string.find(text, "a meteor shower is in progress") then
				now = os.time() + 180
			elseif string.find(text, "you need pollen") then
				now = os.time() + 30
			else
				local inText = findInText(self.messages, text, true)
				if inText then
					Controls[self.messages[inText]].Set(false)
					return
				end
				local matched = string.match(text, "%(([^)]+)%)")
				if not matched then
					Console.warn(text, toyColor)
					return
				end
				local text2 = string.gsub(matched, "s", "")
				local item = table.pack(string.gsub(text2, ":", ""))[2]
				local matched2, matched3, matched4
				if item == 2 then
					matched3, matched4, matched2 = string.match(text2, "(%d+):(%d+):(%d+)")
				elseif item == 1 then
					matched4, matched2 = string.match(text2, "(%d+):(%d+)")
					matched3 = nil
				else
					matched2 = string.match(text2, "%d+")
					matched3 = nil
					matched4 = nil
				end
				now = os.time()
				if matched3 then
					now += tonumber(matched3) * 3600
				end
				if matched4 then
					now += tonumber(matched4) * 60
				end
				if matched2 then
					now += tonumber(matched2)
				end
			end
			setCachedTime(toyName, now)
			return
		end
	end
	if not quiet then
		if toyName == "Honey Wreath" and Settings.convert.autoHoneyMask
			and (Settings.beesmas.honeymaskforwreath and not LocalPlayer.Character:FindFirstChild("Honey Mask")) then
			equipMask("Honey Mask")
		end
		logActivity(3, toyName)
		Console.log("Doing", toyName)
		if toyName == "Glue Dispenser" then
			local arrived = nil
			for i = 1, 4 do
				arrived = arrived or pcall(SpecialMoves["Glue Dispenser"], platformPosition)
			end
			if not arrived then
				self.time[toyName] = os.clock()
				return
			end
		elseif toyName == "Night Memory Match" and Settings.vars.movement == "Tween" then
			goTo(platformPosition + Vector3.new(0, 10, 0))
		elseif toyName == "Night Memory Match" or toyName == "Free Royal Jelly Dispenser" then
			local arrived = nil
			for i = 1, 4 do
				arrived = arrived or pcall(goTo, platformPosition, toyName)
			end
			if not arrived then
				self.time[toyName] = os.clock()
				return
			end
		else
			if not pcall(goTo, platformPosition, toyName) then
				self.time[toyName] = os.clock()
				return
			end
		end
		if not Interface:pressActivateButton() then
			Console.warn("Failed to activate", toyName)
			self.time[toyName] = os.clock()
			if toyName == "Glue Dispenser" then
				getHumanoid().Health = 0
				LocalPlayer.CharacterAdded:Wait()
				task.wait(1)
				return
			end
			return
		end
		local activateButton = gameFrames.ActivateButton
		if activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) then
			local lowerText = string.lower(activateButton.TextBox.Text)
			if string.find(lowerText, "this wreath looks frankly uninspired") then
				setCachedTime(toyName, nil)
				return "error"
			end
			if string.find(lowerText, "discover 5 blue bee types") then
				Settings.boosters.allowed["Blue Field Booster"] = nil
			elseif string.find(lowerText, "discover 5 red bee types") then
				Settings.boosters.allowed["Red Field Booster"] = nil
			else
				if not string.find(lowerText, "discover 20 bee types") then
					local now
					if string.find(lowerText, "a gummy siege is in progress") then
						now = os.time() + 300
					elseif string.find(lowerText, "a meteor shower is in progress") then
						now = os.time() + 180
					else
						if not string.find(lowerText, "you need pollen") then
							local matched
							local matched2
							local matched3
							local inText = findInText(self.messages, lowerText, true)
							if inText then
								Controls[self.messages[inText]].Set(false)
								setCachedTime(toyName, nil)
								return
							end
							local text = string.gsub(string.gsub(lowerText, "%(%d+ royal jell", ""), "%(rank", "")
							local matched4 = string.match(text, "%(([^)]+)%)")
							if not matched4 then
								Console.warn(text)
								return
							end
							local text2 = string.gsub(matched4, "s", "")
							local text3, colons = string.gsub(text2, ":", "")
							if colons == 2 then
								matched, matched2, matched3 = string.match(text2, "(%d+):(%d+):(%d+)")
							elseif colons == 1 then
								matched2, matched3 = string.match(text2, "(%d+):(%d+)")
								matched = nil
							else
								matched3 = string.match(text2, "%d+")
								matched = nil
								matched2 = nil
							end
							local now = os.time()
							if matched then
								now += tonumber(matched) * 3600
							end
							if matched2 then
								now += tonumber(matched2) * 60
							end
							if matched3 then
								now += tonumber(matched3)
							end
							setCachedTime(toyName, now)
							if toyName == "Glue Dispenser" then
								getHumanoid().Health = 0
								LocalPlayer.CharacterAdded:Wait()
								task.wait(1)
								return
							end
							return
						end
						now = os.time() + 30
					end
					setCachedTime(toyName, now)
					return
				end
				Settings.boosters.allowed["Field Booster"] = nil
			end
			Controls.Boosters.Set(Settings.boosters.allowed)
			setCachedTime(toyName, nil)
			return
		end
		setCachedTime(toyName, nil)
		local count = 0
		if toyName == "Sprout Summoner" and Settings.sprouts.enabled then
			for sprout in pairs(Objects.sprouts) do
				count += 1
			end
		end
		secureCall(Game.Toys, LocalPlayer, toy)
		local startTime = os.clock()
		while activateButton.BackgroundColor3 == Color3.fromRGB(50, 131, 255) and os.clock() - startTime < 2 do
			RunService.Heartbeat:Wait()
		end
		if toyName ~= "Snowbear" and toyName ~= "Robo Party Cake" and toyName ~= "Robo Pass Dispenser"
			and toyName ~= "Ant Pass Dispenser" then
			local jump = false
			if toyName == "Honey Wreath" or toyName == "Beesmas Feast" or (toyName == "Honeyday Candles" or toyName == "Samovar")
				or toyName == "Stockings" or toyName == "Onett's Lid Art" then
				local allowed
				local options = {
					ignoreflower = true,
					ignorefield = true,
					ignoreprio = true,
					origin = platformPosition,
					range = 25,
					loot2 = true,
					loot = true,
				}
				local startTime = os.clock()
				State.stopfasttween = true
				while not pickTarget(options) and os.clock() - startTime < 4 do
					RunService.Heartbeat:Wait()
				end
				local jump2 = false
				if toyName == "Stockings" then
					farmFor(options, 1)
					task.wait(0.2)
				else
					if toyName == "Beesmas Feast" then
						allowed = 10
						jump2 = true
					end
				end
				if not jump2 then
					allowed = toyName == "Honeyday Candles" and 1 or (toyName == "Samovar" and 16 or (toyName == "Stockings" and 5 or 12))
				end
				farmFor(options, allowed)
				State.stopfasttween = nil
				if toyName == "Honey Wreath" then
					jump = true
				end
			else
				if toyName == "Honeystorm" then
					local startTime = os.clock()
					setField("Clover Field")
					tokenIds.sprout["1472135114"] = true
					while not (os.clock() - startTime >= 35) and RunService.Heartbeat:Wait() do
						local function collectAllLoot()
							goToField()
							farmStep({ loot = true, loot2 = true })
						end

						local ok, result = pcall(collectAllLoot)
						if not ok and result ~= "return" and not string.find(result, "invalid key to 'next'", 1, true) then
							task.wait()
							Console.warn(result)
							task.wait(1)
						end
					end
					if Settings.autofarm.prioritytokens and not Settings.autofarm.prioritytokens["1472135114"] then
						tokenIds.sprout["1472135114"] = nil
						return
					end
				else
					if toyName == "Snow Machine" then
						local startTime = os.clock()
						setField("Blue Flower Field")
						tokenIds.sprout["6087969886"] = true
						while not (os.clock() - startTime >= 35) and RunService.Heartbeat:Wait() do
							local function collectLoot()
								goToField()
								farmStep({ loot = true })
							end

							local ok, result = pcall(collectLoot)
							if not ok and result ~= "return" and not string.find(result, "invalid key to 'next'", 1, true) then
								task.wait()
								Console.warn(result)
								task.wait(1)
							end
						end
						if Settings.autofarm.prioritytokens and not Settings.autofarm.prioritytokens["6087969886"] then
							tokenIds.sprout["6087969886"] = nil
						end
						return
					end
					if toyName == "Sprout Summoner" and Settings.sprouts.enabled then
						local function countSprouts()
							local count = 0
							for sprout in pairs(Objects.sprouts) do
								count += 1
							end
							return count
						end

						local startTime = os.clock()
						while countSprouts() <= count and os.clock() - startTime < 2 do
							RunService.Heartbeat:Wait()
						end
						if count < countSprouts() then
							error("return", 0)
						end
						return
					end
					if string.find(toyName, "Instant Converter") then
						task.wait(1)
						return true
					end
					if string.find(toyName, "Memory Match") then
						local minigameLayer = gameFrames.MinigameLayer
						local startTime = os.clock()
						while os.clock() - startTime < 2 do
							if minigameLayer.Visible then
								for _, child in ipairs(minigameLayer:GetChildren()) do
									local guiGrid = child:FindFirstChild("GuiGrid")
									if guiGrid and child.Position.Y.Scale ~= 1 and child:FindFirstChild("ChancesFrame")
										and child.ChancesFrame.CountLabel.Text ~= "0" then
										for _, child2 in ipairs(guiGrid:GetChildren()) do
											if child2:FindFirstChild("MemoryMatchGuiSlot") then
												MemoryMatch:Do(child, child2, child2:GetChildren())
											else
												continue
											end
											break
										end
									end
								end
							end
						end
					elseif string.find(toyName, "Field Booster") then
						task.wait(1.5)
					else
						if toyName == "Free Ant Pass Dispenser" then
							Inventory.time["Ant Pass"] = nil
							return
						end
						if toyName == "Free Robo Pass Dispenser" then
							Inventory.time["Robo Pass"] = nil
							return
						end
					end
				end
			end
			if not jump then
				if toyName == "Glue Dispenser" then
					getHumanoid().Health = 0
					LocalPlayer.CharacterAdded:Wait()
					task.wait(1)
					return
				end
				return
			end
		end
	end
	return true
end
