function doRoboChallenge()
	local rewardsPopUp = LocalPlayer.PlayerGui.ScreenGui.RewardsPopUp
	if not RoboBear.frame.Visible and rewardsPopUp.Visible then
		handleAmulet(RoboBear.frame)
	end
	if Settings.rbc.materialsenabled then
		RoboBear.DisableIfEmpty(Settings.rbc.materials, "Auto Use Materials", "No materials selected")
	end
	if Settings.rbc.upgradesenabled then
		RoboBear.DisableIfEmpty(Settings.rbc.upgrades, "Auto Buy Upgrades", "No upgrades selected")
	end
	if not RoboBear.frame.Visible then
			if not RoboBear.challenge.Visible or RoboBear.challenge.Position.X.Scale >= 0.9 then
			if Inventory:Has({ ["Robo Pass"] = 1 }, true) or Inventory:Has({ Cog = 1 }) then
				if RoboBear.disableroundend then
					Controls["Auto RBC"].Set(false)
					RoboBear.disableroundend = nil
					RoboBear.DefaultMask()
					return
				end
				if Settings.combat.killcrab and State.bees == 35 then
					if ToyUser.time.crab then
						local crab = ToyUser.time.crab
						if os.clock() - crab > 600 and not isMobReady(Spawners.CoconutCrab) then
							killBosses()
						end
					elseif not isMobReady(Spawners.CoconutCrab) then
						killBosses()
					end
				end
				if Settings.puffshrooms.enabled then
					farmPuffshrooms()
				end
				if (not Settings.autofarm.autopopstar or not Buffs["Pop Star Aura"] and not Buffs["Tidal Surge"])
					and (not Settings.autofarm.autoscorchingstar or not Buffs["Scorching Star Aura"]) and (not Settings.autofarm.autogummystar or not Buffs["Gummy Star Aura"]) then
					if Settings.autofarm.farmfireflies and (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5) then
						farmFireflies()
					end
					if Settings.sprouts.enabled then
						farmSprouts()
					end
					local interrupt = Settings.toys.interrupt or State.conversions >= Settings.toys.conversions
					local intwhitelist = Settings.toys.intwhitelist
					if interrupt then
						killAllBugs()
						if Settings.planters.enabled and (interrupt or intwhitelist.Planters) then
							handlePlanters()
						end
						if Settings.toys.enabled and (interrupt or intwhitelist.Toys) then
							useToys()
						end
						State.conversions = 0
					elseif intwhitelist then
						if intwhitelist.Combat then
							killAllBugs()
						end
						if Settings.planters.enabled and (interrupt or intwhitelist.Planters) then
							handlePlanters()
						end
						if Settings.toys.enabled and (interrupt or intwhitelist.Toys) then
							useToys()
						end
					elseif Settings.toys.enabled and Settings.toys.wealthclock then
						ToyUser:Do("Wealth Clock")
					end
				end
				if Settings.rbc.precise then
					RoboBear.MaintainPrecision()
				end
				local stats = Game:Cache()
				local cogs = Inventory:Get("Cog", true) or 0
				Inventory.time.Cog = nil
				local count = 0
				if cogs >= 50 then
					while RunService.Heartbeat:Wait() do
						count += 1
						local options = nil
						for key in pairs(Settings.rbc.buydrives) do
							local amount = Inventory:Get(key .. " Drive", true) or 0
							Inventory.time[key .. " Drive"] = nil
							if amount < 5 and (not options or amount < options.amount and key ~= "Glitched"
								or options.drive == "Glitched" and key ~= "Glitched") and (key ~= "Glitched" or cogs >= 100) then
								options = { drive = key, amount = amount }
							end
						end
						if options then
							local options2 = { Category = "Bundle", Type = "Robo Bear " .. options.drive .. " Drive", Amount = 1 }
							if (options.drive ~= "Glitched" or stats.RoboChallenges.HighestRound > 14)
								and Game:CanBuy(stats, nil, options2) then
								Console.log("Buying", options.drive, "Drive")
								if distanceTo(Vector3.new(-473, 61, 111)) > 10 then
									goTo(Vector3.new(-473, 61, 111), "Digital Bee Shop")
								end
								task.wait(0.25)
								Game:Event("ItemPackageEvent", "Purchase", options2)
								stats = Game:CacheUpdate()
								cogs = Inventory:Get("Cog") or 0
								Inventory.time.Cog = nil
							end
							if cogs >= 50 and count < 5 then
								continue
							end
						end
						break
					end
				end
				local dialog = gameFrames.Dialog
				local roboBear = workspace.NPCs["Robo Bear"]
				goTo(roboBear.Platform.Position, "Robo Bear")
				if RoboBear.frame.Visible
					or rewardsPopUp.Visible and string.find(rewardsPopUp.AmuletFrame.Title.Text, "Cog Amulet") then
					handleAmulet(RoboBear.frame)
				end
				Interface:open(dialog, "Robo Bear", "NPCs", roboBear)
				local optionFrame = dialog.OptionFrame
				if optionFrame.Visible and optionFrame.Option2.Visible then
					Interface:pressButton(optionFrame.Option2, true, true)
					local startTime = os.clock()
					while not string.find(dialog.TextBox.Text, "BEEP") and not string.find(dialog.TextBox.Text, "Welcome User")
						and os.clock() - startTime < 2 do
						RunService.Heartbeat:Wait()
					end
				end
				if string.find(dialog.TextBox.Text, "BEEP") or string.find(dialog.TextBox.Text, "Welcome User") then
					local optionFrame = dialog.OptionFrame
					local startTime = os.clock()
					while dialog.Visible and os.clock() - startTime < 10 do
						if optionFrame.Visible then
							Interface:pressButton(string.find(optionFrame.Option1.Text, "Give Present") and optionFrame.Option2 or optionFrame.Option1, true, true)
						else
							local incrementDialogue = LocalPlayer.PlayerGui.Camera.Controllers.NPC.IncrementDialogue
							secureCall(incrementDialogue.Invoke, incrementDialogue)
							RunService.Heartbeat:Wait()
						end
					end
					local startTime2 = os.clock()
					while not RoboBear.frame.Visible and os.clock() - startTime2 < 2 do
						RunService.Heartbeat:Wait()
					end
					if RoboBear.frame.Visible then
						RoboBear.disableusedrives = nil
						doRoboChallenge()
						return
					end
					return
				end
				Controls["Auto RBC"].Set(false)
				chooseDialogOption(dialog, true)
			else
				if Settings.rbc.buypass and State.bees >= 30 then
					local matches = Settings.rbc.passcooldown == 0
					if not matches then
						local pass = RoboBear.pass
						matches = not pass
						if pass then
							local pass = RoboBear.pass
							matches = os.clock() - pass > Settings.rbc.passcooldown * 60
						end
					end
					if matches and Inventory:Has({ Ticket = 50, ["Robo Pass"] = "lessthan10" })
						and ToyUser:Do("Robo Pass Dispenser") then
						Inventory.time["Robo Pass"] = nil
						Inventory.time.Ticket = nil
						RoboBear.pass = os.clock()
						task.wait(0.2)
						doRoboChallenge()
						return
					end
				end
				if not Settings.rbc.mask and not Settings.rbc.tool then
					return
				end
			end
			RoboBear.DefaultMask()
			return
		end
		if not RoboBear.disableusedrives and (Settings.rbc.usedrives.Blue or Settings.rbc.usedrives.Red or Settings.rbc.usedrives.White
			or Settings.rbc.usedrives.Glitched) then
			local jump = false
			for _, child in ipairs(RoboBear.frame.MainFrame.BeeLog:GetChildren()) do
				if child.Name == "BIcon" and child.Image == "rbxassetid://11871422222" then
					jump = true
				else
					continue
				end
				break
			end
			if jump then
				local startTime = os.clock()
				while RoboBear.challenge.Visible and RoboBear.challenge.Position.X.Scale < 0.9 and os.clock() - startTime < 300
					and RunService.Heartbeat:Wait() do
					local done = nil
					for key in pairs(Settings.rbc.usedrives) do
						local drives = Inventory:Get(key .. " Drive", true) or 0
						Inventory.time[key .. " Drive"] = nil
						if drives > 1 then
							done = true
						end
						if drives > 0 and Inventory:Use(key .. " Drive", true) then
							task.wait(0.25)
						end
					end
					if done then
						task.wait(0.5)
						getHumanoid().Health = 0
						LocalPlayer.CharacterAdded:Wait()
						task.wait(1)
						continue
					end
					break
				end
			end
			RoboBear.disableusedrives = true
		end
		local mainFrame = RoboBear.challenge.MainFrame
		local number = tonumber(string.match(mainFrame.RoundLabel.Text, "%d+")) or 25
		RoboBear.disableroundend = nil
		if Settings.rbc.disableroundend and Settings.rbc.maxround <= number then
			RoboBear.disableroundend = true
		elseif Settings.rbc.stoproundend and number > Settings.rbc.maxround then
			if RoboBear.starttime then
				local starttime = RoboBear.starttime
				local elapsed = os.clock() - starttime
				if elapsed < 0.25 then
					task.wait(0.25 - elapsed)
				end
			end
			local startTime = os.clock()
			Game:Event("RoboBearRoundEnd", true)
			while RoboBear.challenge.Visible and RoboBear.challenge.Position.X.Scale < 0.9 and os.clock() - startTime < 2 do
				RunService.Heartbeat:Wait()
			end
			error("return", 0)
		end
		if Settings.toys.stickerstacker and State.bees >= 15 and not Buffs["Sticker Stacker"] then
			if ToyUser.time["Sticker Stacker"] then
				local stickerStacker = ToyUser.time["Sticker Stacker"]
				if os.clock() - stickerStacker > 30 then
					useStickerStacker("Sticker Stack")
				end
			else
				useStickerStacker("Sticker Stack")
			end
		end
		local startTime = os.clock()
		local pollenTasks = {}
		local gooTasks = {}
		local convertTasks = {}
		local cogmowerTasks = {}
		local megaMechsquitoTasks = {}
		local mechsquitoTasks = {}

		local function readFarmTask(label)
			local pollenType = findInText(Quests.pollentypes, label.Text)
			return {
				Text = label,
				Pollen = pollenType and findInText({ "Blue", "Red", "White" }, pollenType) or nil,
				Field = findInText(unlockedFields, label.Text, true),
			}
		end

		for _, child in ipairs(mainFrame.TaskFrame:GetChildren()) do
			local label = string.find(child.Name, "ProgressBar") and child.Visible and child.TextLabel
			if label and not string.find(label.Text, "Complete") then
				local text = label.Text
				if (string.find(text, "Collect") or string.find(text, "Make"))
					and (string.find(text, "Pollen") or string.find(text, "Honey")) then
					table.insert(pollenTasks, readFarmTask(label))
				elseif string.find(text, "Collect") and string.find(text, "Goo") then
					table.insert(gooTasks, readFarmTask(label))
				elseif string.find(text, "Convert") then
					table.insert(convertTasks, label)
				elseif string.find(text, "Defeat") then
					if string.find(text, "Cogmower") then
						table.insert(cogmowerTasks, label)
					elseif string.find(text, "Mega Mechsquito") then
						table.insert(megaMechsquitoTasks, label)
					elseif string.find(text, "Mechsquito") then
						table.insert(mechsquitoTasks, label)
					end
				end
			end
		end
		table.sort(pollenTasks, function(left, right)
			return RoboBear.Priority(left, Settings.rbc.preset) < RoboBear.Priority(right, Settings.rbc.preset)
		end)
		while RoboBear.challenge.Visible and RoboBear.challenge.Position.X.Scale < 0.9 and os.clock() - startTime < 300
			and RunService.Heartbeat:Wait() do
			for _, entry in ipairs(convertTasks) do
				if string.find(entry.Text, "Complete") then
					continue
				end
				if getPollenPercent() <= 50 then
					local pollen = LocalPlayer.CoreStats.Pollen.Value
					if tonumber(string.match(string.gsub(entry.Text, ",", ""), "%d+")) >= pollen then
						continue
					end
				end
				convertHoney()
				break
			end
			local entry = nil
			for _, entry2 in ipairs(cogmowerTasks) do
				if string.find(entry2.Text, "Complete") then
					entry = nil
					continue
				end
				entry = entry2
				break
			end
			if (entry or Settings.rbc.goldcogmowers and number < 20) and RoboBear:HandleCogmowers(entry) then
				doRoboChallenge()
				return
			end
			if not Settings.convert.convertHoney and not Settings.convert.convertHiveBalloon or not shouldConvert(true) then
				local matches = Settings.toys.stickerstacker
				if matches then
					matches = State.bees >= 15
					if matches then
						matches = not Buffs["Sticker Stacker"]
						if matches then
							local stickerStacker = ToyUser.time["Sticker Stacker"]
							matches = not stickerStacker
							if stickerStacker then
								local stickerStacker = ToyUser.time["Sticker Stacker"]
								matches = os.clock() - stickerStacker > 30
							end
						end
					end
				end
				if matches then
					useStickerStacker("Sticker Stack")
				end
				local options = nil
				local done = nil
				for _, entry in ipairs(pollenTasks) do
					if string.find(entry.Text.Text, "Complete") then
						options = nil
						done = nil
						continue
					end
					local field = entry.Field or entry.Pollen
					options = nil
					if field then
						options = { Field = entry.Field, Pollen = entry.Pollen }
					end
					done = true
					break
				end
				local color = if options then options.Pollen else Settings.rbc.preset
				if color == "Red" or color == "Blue" or color == "White" then
					options = { Field = RoboBear.PickColorField(color), Pollen = color }
				end
				if Settings.rbc.mask or Settings.rbc.tool then
					RoboBear.EquipForField(options)
				end
				local done2 = nil
				if Settings.rbc.goomethod == "Gumdrops" then
					done2 = nil
					for _, entry in ipairs(gooTasks) do
						if not string.find(entry.Text.Text, "Complete") and (not entry.Pollen and not entry.Field or entry.Field == options.Field
							or entry.Pollen and entry.Pollen == options.Pollen) then
							done2 = true
						end
					end
				end
				logActivity(1, "Robo Bear Challenge")
				setField(options.Field)
				goToField()
				if options.Field == "Mountain Top Field" and Objects.mondo then
					killMondo(true, true)
				end
				if Settings.combat.avoidmobs then
					fightNearbyBugs()
				end
				if Settings.autofarm.autosprinkler and Sprinklers.field ~= options.Field then
					Sprinklers:Handle()
				end
				if Settings.rbc.materialsenabled then
					local mobs = nil
					local stinger = Settings.rbc.materials.Stinger
					if stinger and stinger[1] then
						mobs = {
							["Quest Cogmowers"] = RoboBear.HasUnfinished(cogmowerTasks) or nil,
							["Quest Mega Mechsquitoes"] = RoboBear.HasUnfinished(megaMechsquitoTasks) or nil,
							["Quest Mechsquitoes"] = RoboBear.HasUnfinished(mechsquitoTasks) or nil,
							["Field Cogmowers"] = #RoboBear.GetMobsInField(Objects.cogs, options.Field) > 0 or nil,
							["Field Mechsquitoes"] = #RoboBear.GetMobsInField(Objects.mech, options.Field) > 0 or nil,
							["Field Mega Mechsquitoes"] = #RoboBear.GetMobsInField(Objects.megamech, options.Field) > 0 or nil,
							Cogturrets = #RoboBear.GetMobsInField(Objects.cogturrets, options.Field) > 0 or nil,
						}
					end
					useMaterials({
						RBC = true,
						Mobs = mobs,
						Field = done,
						Round = "Round " .. tonumber(string.match(mainFrame.RoundLabel.Text, "%d+")),
					})
				end
				if done2 then
					useMaterials({ Skip = true, Gumdrops = true })
				end
				if Settings.face.shiftlock then
					Interface:handleShiftLock(true)
				end
				local avoid = {}
				local bodyPosition
				if Settings.rbc.trackmobs then
					bodyPosition = nil
					for key, list in pairs(getupvalue(require(ReplicatedStorage.LocalFlyingEntity).Destroy, 3)) do
						if key ~= "Bee" and key ~= "Mechsquito" then
							for key in pairs(list) do
								if key.Alive then
									local field = fieldAt(key.Pos)
									if field and field.Name == options.Field then
										avoid[key.Pos] = 20
										bodyPosition = bodyPosition or key.Pos
										if key.Moving and key.PosNext then
											RoboBear.Avoid(avoid, key.Pos, key.PosNext, 10)
										end
									end
								end
							end
						end
					end
				else
					for _, entry in ipairs({ { Objects.cogturrets, 15 }, { Objects.goldcogs, 20 }, { Objects.cogs, 20 } }) do
						for _, body in ipairs(RoboBear.GetMobsInField(entry[1], options.Field)) do
							avoid[body.Position] = entry[2]
							bodyPosition = bodyPosition or body.Position
						end
					end
				end
				for cogsaw in pairs(Objects.cogsaws) do
					RoboBear.Avoid(avoid, cogsaw.Start, cogsaw.End, 10)
				end
				local options2
				if bodyPosition then
					options2 = { rbc = true, avoid = avoid, skipoverlap = true, origin = bodyPosition, range = 50 }
				else
					options2 = { rbc = true }
				end
				farmStep(options2)
			elseif shouldConvert() then
				convertHoney()
			end
		end
		if Settings.rbc.enabled then
			task.wait(0.2)
			doRoboChallenge()
		end
		return
	end
	local box = RoboBear.frame.MainFrame.Box
	local startRoundButton = box.StartRoundButton
	local questSelectScreen = box.QuestSelectScreen
	local beeSelectScreen = box.BeeSelectScreen
	local upgradeSelectScreen = box.UpgradeSelectScreen
	local visible = box.EndScreen.Visible
	local number = 25
	while RoboBear.frame.Visible and RunService.Heartbeat:Wait() do
		if questSelectScreen.Visible then
			local list = {}
			local done = nil
			for _, child in ipairs(questSelectScreen.ButtonFrame:GetChildren()) do
				if string.find(child.Name, "Button") then
					local matched = string.match(child.RewardLbl.Text, "%d+")
					local tasks = {}
					for _, child in ipairs(child:GetChildren()) do
						if string.find(child.Name, "TaskLbl") and child.Visible then
							table.insert(tasks, child.Text)
						end
					end
					if #tasks > 0 then
						Console.log(matched, "cogs", table.concat(tasks, ", "))
						table.insert(list, {
							button = child,
							index = tonumber(string.match(child.Name, "%d+")) or 1,
							reward = matched,
							tasks = tasks,
						})
					end
				end
			end
			table.sort(list, function(left, right)
				if Settings.rbc.highestcog then
					local highestcogmax = Settings.rbc.highestcogmax
					if tonumber(string.match(RoboBear.challenge.MainFrame.RoundLabel.Text, "%d+")) <= highestcogmax then
						local done = nil
						if not Settings.rbc.cogconvert then
							done = nil
							for _, taskValue in ipairs(left.tasks) do
								if string.find(taskValue, "Convert") then
									done = true
								end
							end
							for _, taskValue in ipairs(right.tasks) do
								if string.find(taskValue, "Convert") then
									done = true
								end
							end
						end
						if (not done or Settings.rbc.cogconvert) and left.reward ~= right.reward then
							return left.reward > right.reward
						end
					end
				end
				local leftScore = 0
				for _, taskText in ipairs(left.tasks) do
					leftScore += RoboBear.ScoreTask(taskText)
				end
				local rightScore = 0
				for _, taskText in ipairs(right.tasks) do
					rightScore += RoboBear.ScoreTask(taskText)
				end
				if leftScore < -14 and rightScore < -14 then
					done = true
				end
				if leftScore == rightScore then
					return left.reward > right.reward
				end
				return leftScore > rightScore
			end)
			if not done and Settings.rbc.rerollquests then
				local rerollmin = Settings.rbc.rerollmin
				if tonumber(string.match(RoboBear.challenge.MainFrame.RoundLabel.Text, "%d+")) >= rerollmin then
					done = true
					for _, taskValue in ipairs(list[1].tasks) do
						local inText = findInText(RoboBear[string.lower(Settings.rbc.preset)], taskValue)
							or findInText(RoboBear[string.lower(Settings.rbc.preset) .. "pollen"], taskValue) or findInText(RoboBear.white, taskValue) or findInText(RoboBear.whitepollen, taskValue) or not findInText(RoboBear.all, taskValue)
							and (string.find(taskValue, "Make") or string.find(taskValue, "Collect")) and string.find(taskValue, "Goo") or not findInText(RoboBear.all, taskValue)
							and (string.find(taskValue, "Make") or string.find(taskValue, "Collect")) and (string.find(taskValue, "Honey") or string.find(taskValue, "Pollen"))
						if inText then
							done = nil
						else
							continue
						end
						break
					end
				end
			end
			if done and box.RerollButton.Visible and box.RerollButton.BackgroundTransparency == 0 then
				if RoboBear.reroll then
					local reroll = RoboBear.reroll
					local elapsed = os.clock() - reroll
					if elapsed < 0.25 then
						task.wait(0.25 - elapsed)
					end
				end
				Console.log("Rerolling quests")
				local rerollButton = box.RerollButton
				local text = rerollButton.Text1.Text
				local startTime = os.clock()
				RoboBear.reroll = startTime
				Game:Event("RoboBearReroll")
				while text == rerollButton.Text1.Text and os.clock() - startTime < 2 do
					RunService.Heartbeat:Wait()
				end
				task.wait(0.25)
				error("return", 0)
			end
			if RoboBear.questselect then
				local questselect = RoboBear.questselect
				local elapsed = os.clock() - questselect
				if elapsed < 0.3 then
					task.wait(0.3 - elapsed)
				end
			end
			local startTime = os.clock()
			RoboBear.questselect = startTime
			Game:Event("RoboBearQuestSelect", list[1].index)
			while questSelectScreen.Visible and os.clock() - startTime < 2 do
				RunService.Heartbeat:Wait()
			end
		end
		local count = 0
		while count < 5 and beeSelectScreen.Visible do
			count += 1
			local options = nil
			for _, child in ipairs(beeSelectScreen.ButtonFrame:GetChildren()) do
				if string.find(child.Name, "Button") and child.Visible then
					local text = child.Text1.Text
					local number = tonumber(string.match(text, "%d+")) or 1
					local matches = string.find(text, "★", 1, true) ~= nil
					local text2 = string.gsub(string.gsub(string.gsub(text, "★ ", ""), " %(Lvl %d+%)", ""), " Bee", "")
					local entry = RoboBear[string.lower(Settings.rbc.preset) .. "bees"][text2]
					local matches2 = string.find(child.Text2.Text, "Beequip: None") == nil
					local matches3 = string.find(child.Text2.Text, "Mutation: None") == nil
					local matches4 = not options
					if options then
						if not entry then
							continue
						end
						matches4 = entry < options.priority or entry == options.priority and (not options.gifted and matches or not options.beequip and matches3
							or not options.mutated and not options.beequip and matches2 or not options.mutated and not options.beequip and options.gifted == matches and number > options.lvl)
					end
					if matches4 then
						options = {
							button = child,
							index = tonumber(string.match(child.Name, "%d+")) or 1,
							priority = entry or 51,
							beequip = matches3,
							mutated = matches2,
							gifted = matches,
							lvl = number,
						}
					end
				end
			end
			if Settings.rbc.rerollbees and box.RerollButton.Visible and box.RerollButton.BackgroundTransparency == 0
				and (RoboBear.rerollbeesround ~= box.TitleBar.Title.Text or RoboBear.rerollbees < Settings.rbc.rerollbeesmax) then
				local done = nil
				for _, child in ipairs(RoboBear.frame.MainFrame.BeeLog:GetChildren()) do
					if child.Name == "BIcon" and child.Image == "rbxassetid://11871422222" then
						done = true
					else
						done = nil
						continue
					end
					break
				end
				if not done then
					if RoboBear.reroll then
						local reroll = RoboBear.reroll
						local elapsed = os.clock() - reroll
						if elapsed < 0.25 then
							task.wait(0.25 - elapsed)
						end
					end
					Console.log("Rerolling bees")
					local rerollButton = box.RerollButton
					local text = rerollButton.Text1.Text
					local startTime = os.clock()
					RoboBear.reroll = startTime
					if RoboBear.rerollbeesround == box.TitleBar.Title.Text then
						RoboBear.rerollbees = RoboBear.rerollbees and RoboBear.rerollbees + 1 or 1
					else
						RoboBear.rerollbees = 1
					end
					RoboBear.rerollbeesround = box.TitleBar.Title.Text
					Game:Event("RoboBearReroll")
					while text == rerollButton.Text1.Text and os.clock() - startTime < 2 do
						RunService.Heartbeat:Wait()
					end
					task.wait(0.25)
					error("return", 0)
				end
			end
			if RoboBear.beeselect then
				local beeselect = RoboBear.beeselect
				local elapsed = os.clock() - beeselect
				if elapsed < 0.3 then
					task.wait(0.3 - elapsed)
				end
			end
			local text = RoboBear.frame.MainFrame.ActiveBeesTxt.Text
			local startTime = os.clock()
			RoboBear.beeselect = startTime
			Game:Event("RoboBearBeeSelect", options and options.index or 1)
			while text == RoboBear.frame.MainFrame.ActiveBeesTxt.Text and os.clock() - startTime < 2 do
				RunService.Heartbeat:Wait()
			end
		end
		if upgradeSelectScreen.Visible and (Settings.rbc.cogupgrades or Settings.rbc.upgradesenabled) then
			local done = true
			for _, child in ipairs(upgradeSelectScreen.ButtonFrame:GetChildren()) do
				if string.find(child.Name, "Button") and child.Visible and child.TextTitle.Visible then
					local inText = Settings.rbc.cogupgrades and not child.FadeOut.Visible
						and findInText(RoboBear.cogupgrades, child.TextTitle.Text)
					if not inText and Settings.rbc.upgradesenabled and Settings.rbc.upgrades then
						local number = tonumber(string.match(box.TitleBar.Title.Text, "%d+"))
						local number2 = tonumber(string.match(child.TextTitle.Text, "LVL (%d+)"))
						local text = string.gsub(string.gsub(string.match(child.TextTitle.Text, "%[.-%]") or "", "%[", ""), "%]", "")
						local upgrade = Settings.rbc.upgrades[text]
						if not number2 or not number then
							Console.warn("Failed to get info for", text, "Level:", number2, "Round:", number)
							continue
						end
						if not upgrade
							or (not upgrade[1] or (number2 > upgrade[3] or upgrade[4] and upgrade[4]["Round " .. number])) then
							continue
						end
						if child.FadeOut.Visible then
							local entry = upgradeSelectScreen.LockFrame["Button" .. (tonumber(string.match(child.Name, "%d+")) or 1)]
							local item = entry.ImageTransparency ~= 0 and upgrade[2]
							done = nil
							if item then
								Console.log("Locking upgrade", text)
								local startTime = os.clock()
								while true do
									local allowed = entry.ImageTransparency ~= 0 and os.clock() - startTime < 2
									done = nil
									if allowed then
										Interface:pressButton(entry, true, true)
										continue
									end
									break
								end
							end
							continue
						end
						Console.log("Upgrading", text, "to level", number2)
					elseif not inText then
						continue
					end
					if RoboBear.upgrade then
						local upgrade = RoboBear.upgrade
						local elapsed = os.clock() - upgrade
						if elapsed < 0.3 then
							task.wait(0.3 - elapsed)
						end
					end
					local startTime = os.clock()
					RoboBear.upgrade = startTime
					Game:Event("RoboBearUpgradeSelect", tonumber(string.match(child.Name, "%d+")) or 1)
					while child.Visible and child.TextTitle.Visible and os.clock() - startTime < 2 do
						RunService.Heartbeat:Wait()
					end
				end
			end
			if done and Settings.rbc.rerollupgrades and box.RerollButton.Visible
				and box.RerollButton.BackgroundTransparency == 0 and (RoboBear.rerollupground ~= box.TitleBar.Title.Text or RoboBear.rerollupg < Settings.rbc.rerollupgmax) then
				if RoboBear.reroll then
					local reroll = RoboBear.reroll
					local elapsed = os.clock() - reroll
					if elapsed < 0.25 then
						task.wait(0.25 - elapsed)
					end
				end
				Console.log("Rerolling upgrades")
				local rerollButton = box.RerollButton
				local text = rerollButton.Text1.Text
				local startTime = os.clock()
				RoboBear.reroll = startTime
				if RoboBear.rerollupground == box.TitleBar.Title.Text then
					RoboBear.rerollupg = RoboBear.rerollupg and RoboBear.rerollupg + 1 or 1
				else
					RoboBear.rerollupg = 1
				end
				RoboBear.rerollupground = box.TitleBar.Title.Text
				Game:Event("RoboBearReroll")
				while text == rerollButton.Text1.Text and os.clock() - startTime < 2 do
					RunService.Heartbeat:Wait()
				end
				task.wait(0.25)
				error("return", 0)
			end
		end
		if startRoundButton.Visible then
			if RoboBear.starttime then
				local starttime = RoboBear.starttime
				local elapsed = os.clock() - starttime
				if elapsed < 0.25 then
					task.wait(0.25 - elapsed)
				end
			end
			local startTime = os.clock()
			RoboBear.starttime = startTime
			if visible then
				number = tonumber(string.match(box.EndScreen.InfoLbl.Text, "Rounds Completed: (%d+)")) or 25
				if RoboBear.disableroundend then
					Controls["Auto RBC"].Set(false)
					RoboBear.disableroundend = nil
				end
			end
			Game:Event(visible and "RoboBearClaimRewards" or "RoboBearRoundStart")
			local wait, heartbeat
			local heartbeat2
			if visible then
				wait = secureCall
				heartbeat = Game.RoboBearGuiClose
			else
				if not RoboBear.frame.Visible or os.clock() - startTime >= 2 or not RunService.Heartbeat:Wait() then
					continue
				end
				local heartbeat2 = RunService.Heartbeat
				heartbeat = heartbeat2
				wait = heartbeat2.Wait
			end
			while true do
				wait(heartbeat)
				if RoboBear.frame.Visible and os.clock() - startTime < 2 and RunService.Heartbeat:Wait() then
					heartbeat2 = RunService.Heartbeat
					heartbeat = heartbeat2
					wait = heartbeat2.Wait
					continue
				end
				break
			end
		end
	end
	local startTime = os.clock()
	if visible then
		if number > 4 then
			while not rewardsPopUp.Visible and os.clock() - startTime < 2 do
				RunService.Heartbeat:Wait()
			end
		end
	else
		while (not RoboBear.challenge.Visible or RoboBear.challenge.Position.X.Scale > 0.9) and os.clock() - startTime < 2 do
			RunService.Heartbeat:Wait()
		end
	end
	if Settings.rbc.enabled or not visible and RoboBear.challenge.Visible and RoboBear.challenge.Position.X.Scale < 0.9 then
		doRoboChallenge()
		return
	end
end
