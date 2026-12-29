function collectHiddenSticker()
	local best = nil
	for sticker in pairs(Objects.stickers) do
		if not sticker.Parent or (sticker.Position - Vector3.new(96, 30, 595)).magnitude < 300 then
			Objects.stickers[sticker] = nil
		elseif sticker.ClickDetector.MaxActivationDistance > 0 then
			local distance = distanceTo(sticker.Position)
			if not best or distance < best.d then
				best = { d = distance, v = sticker }
			end
		end
	end
	if best then
		local value = best.v
		State.task = "Collecting hidden sticker"
		Console.log("Collecting hidden sticker")
		local matches = false
		for i = 1, 4 do
			if not matches then
				pcall(tweenTo, value.Position)
				matches = distanceTo(value.Position) < 5
			end
		end
		if not matches then
			Objects.stickers[value] = nil
			error("return", 0)
		end
		local startTime = os.clock()
		fireclickdetector(value.ClickDetector, 5)
		while value.Parent and os.clock() - startTime < 2 do
			RunService.Heartbeat:Wait()
		end
		task.wait(1)
		Objects.stickers[value] = nil
		error("return", 0)
	end
end

function useToys(onlyKind)
	local honey = LocalPlayer.CoreStats.Honey.Value
	local bees = State.bees
	if Settings.dispensers.honey then
		ToyUser:Do("Honey Dispenser")
	end
	if bees >= 20 and Settings.dispensers.antpass then
		ToyUser:Do("Free Ant Pass Dispenser")
	end
	if bees >= 20 and Settings.dispensers.glue then
		ToyUser:Do("Glue Dispenser")
	end
	if Settings.beesmas.gummybeacon and Settings.beesmas.gummybeacon2
		and (Settings.vars.cannon or Settings.vars.movement == "Tween") then
		ToyUser:Do("Gummy Beacon")
	end
	if Settings.dispensers.royaljelly then
		if Settings.vars.cannon then
			ToyUser:Do("Free Royal Jelly Dispenser")
		elseif Settings.vars.movement == "Tween" then
			ToyUser:Do("Free Royal Jelly Dispenser")
		end
	end
	if Settings.beesmas.gingerbreadhouse then
		ToyUser:Do("Gingerbread House")
	end
	if Settings.toys.wealthclock then
		ToyUser:Do("Wealth Clock")
	end
	if Settings.beesmas.stockings then
		ToyUser:Do("Stockings")
	end
	if Settings.toys.honeystorm then
		ToyUser:Do("Honeystorm")
	end
	if bees >= 15 and Settings.beesmas.snowmachine then
		ToyUser:Do("Snow Machine")
	end
	if Settings.dispensers.blueberry and State.bluehq then
		ToyUser:Do("Blueberry Dispenser")
	end
	if bees >= 15 and Settings.beesmas.beesmasfeast then
		ToyUser:Do("Beesmas Feast")
	end
	if bees >= 30 and Settings.beesmas.onettlidart then
		ToyUser:Do("Onett's Lid Art")
	end
	if bees >= 25 and Settings.toys.stickerprinter and Settings.toys.printereggs then
		if getCachedTime("Sticker Printer") then
			local now = os.time()
			if getCachedTime("Sticker Printer") < now then
				useStickerPrinter("Sticker Printer")
			end
		else
			useStickerPrinter("Sticker Printer")
		end
	end
	if Settings.toys.hiddenstickers and Settings.vars.movement == "Tween" then
		collectHiddenSticker()
	end
	if bees >= 30 and ((Settings.memorymatch.night or onlyKind == "Match") and honey > 5000000
		and (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5)) and (Settings.vars.movement == "Tween" or getHumanoid().WalkSpeed <= 50) then
		ToyUser:Do("Night Memory Match")
	end
	if bees >= 30 and Settings.dispensers.robopass then
		ToyUser:Do("Free Robo Pass Dispenser")
	end
	if bees >= 10 and (Settings.memorymatch.basic or onlyKind == "Match") and honey > 25000 then
		ToyUser:Do("Memory Match")
	end
	if bees >= 10 and Settings.dispensers.treat then
		ToyUser:Do("Treat Dispenser")
	end
	if bees >= 15 and Settings.beesmas.samovar then
		ToyUser:Do("Samovar")
	end
	if bees >= 15 and (Settings.misc.bqbuy or Settings.misc.bqdel2) then
		if Settings.misc.bqbuy then
			local bQShop = ToyUser.time.BQShop
			local matches = not bQShop
			if bQShop then
				local bQShop = ToyUser.time.BQShop
				matches = os.clock() > bQShop
			end
			if matches then
				local count = 0
				if Settings.misc.bqbuyconf then
					for key in pairs(Settings.misc.bqbuyconf) do
						count += 1
					end
				end
				if count == 0 then
					Controls["Auto Beequips"].Set(false)
					Gui.Notify("Auto Beequips", "No beequips selected")
				else
					local honey = LocalPlayer.CoreStats.Honey.Value
					local stats = Game:Cache()
					for key, entry in pairs(secureCall(Game.CyclingShopTools.GetCache)) do
						local entry2 = Settings.misc.bqbuyconf[entry.DisplayName]
						if string.match(key, "%d+") == "1" then
							local nextUpdate = entry.NextUpdate
							ToyUser.time.BQShop = os.clock() + nextUpdate - workspace:GetServerTimeNow()
						end
						if entry2 and entry2[1] and entry.CycleCount < entry.CycleLimit and entry2[2] < entry.Packs[1].Quality * 5 then
							local dapperslots = Settings.misc.dapperslots
							if tonumber(string.match(key, "%d+")) <= dapperslots then
								local done = true
								for _, entry in ipairs(entry.Cost) do
									local matches = if entry.Category == "Honey" then honey < entry.Amount
										or entry.Category ~= "Honey" and not secureCall(Game.ItemPackages.PlayerHas, entry, stats) else entry.Category ~= "Honey" and not secureCall(Game.ItemPackages.PlayerHas, entry, stats)
									if matches then
										done = false
									else
										continue
									end
									break
								end
								if done and entry.Requirements then
									for _, requirement in ipairs(entry.Requirements) do
										if secureCall(Game.StatReqs, stats, requirement) then
											continue
										end
										done = false
										break
									end
								end
								if done then
									State.task = "Buying beequip"
									Console.log("Buying", entry.DisplayName, "from Dapper Bear Shop")
									goTo(Vector3.new(504, 139, -366), "Dapper Bear")
									task.wait(0.25)
									if Game:Event("ItemPackageEvent", "Purchase", { Type = key, Category = "Bundle", Amount = 1 }) then
										Console.log("Purchased", entry.DisplayName, "with", math.round(entry.Packs[1].Quality * 5 * 100) / 100, "potential")
										stats = Game:CacheUpdate()
									else
										Console.warn("Failed to buy", entry.DisplayName)
									end
								end
							end
						end
					end
				end
			end
		end
		if Settings.misc.bqdel2 then
			local lastDelete = ToyUser.time.BQDel
			if not lastDelete or os.clock() - lastDelete > 60 then
				if Settings.misc.bqdelconf and next(Settings.misc.bqdelconf) then
					ToyUser.time.BQDel = os.clock()
					local beequips = Game:Cache("Beequips")
					for _, storageName in ipairs({ "Storage", "Inbox" }) do
						for _, beequip in ipairs(beequips[storageName]) do
							local beequipName = secureCall(beequip.GetTypeDef, beequip).DisplayName
							local rule = Settings.misc.bqdelconf[beequipName]
							local potential = beequip.Q * 5
							if rule and rule[1] and (rule[3] or math.floor(potential) < rule[2]) then
								Console.log("Discarding", beequipName, "with", math.round(potential * 10) / 10, "potential")
								Game:Event("BeequipEvent", "Discard", { BeequipIDs = beequip.IDs })
								task.wait(0.25)
							end
						end
					end
				else
					Controls["Auto BQ Delete"].Set(false)
					Gui.Notify("Auto Beequips", "No beequips to delete selected")
				end
			end
		end
	end
	if bees >= 15 and Settings.beesmas.wintermm then
		ToyUser:Do("Winter Memory Match")
	end
	if bees >= 15 and Settings.toys.stickerstacker and not Buffs["Sticker Stacker"] then
		if ToyUser.time["Sticker Stacker"] then
			local stickerStacker = ToyUser.time["Sticker Stacker"]
			if os.clock() - stickerStacker > 60 then
				useStickerStacker("Sticker Stack")
			end
		else
			useStickerStacker("Sticker Stack")
		end
	end
	if Settings.toys.discardstickers then
		if Inventory.time.discardstickers then
			local discardstickers = Inventory.time.discardstickers
			if os.clock() - discardstickers > 120 then
				discardStickers()
			end
		else
			discardStickers()
		end
	end
	if bees >= 15 and (Settings.memorymatch.mega or onlyKind == "Match") and honey > 500000 then
		ToyUser:Do("Mega Memory Match")
	end
	if bees >= 15 and Settings.beesmas.candles and State.redhq then
		ToyUser:Do("Honeyday Candles")
	end
	if bees >= 15 and Settings.dispensers.strawberry and State.redhq then
		ToyUser:Do("Strawberry Dispenser")
	end
	if bees >= 15 and Settings.toys.sproutsummoner then
		ToyUser:Do("Sprout Summoner")
	end
	if bees == 35 and Settings.toys.nectarcondenser then
		useNectarCondenser("Nectar Condenser")
		if (Settings.memorymatch.extreme or onlyKind == "Match") and honey > 25000000 then
			ToyUser:Do("Extreme Memory Match")
			if Settings.toys.windshrine or Settings.combat.donatevials then
				donateToWindShrine()
			end
		elseif bees == 35 then
			if Settings.toys.windshrine or Settings.combat.donatevials then
				donateToWindShrine()
			end
		end
	elseif bees == 35 then
		if (Settings.memorymatch.extreme or onlyKind == "Match") and honey > 25000000 then
			ToyUser:Do("Extreme Memory Match")
			if Settings.toys.windshrine or Settings.combat.donatevials then
				donateToWindShrine()
			end
		elseif bees == 35 then
			if Settings.toys.windshrine or Settings.combat.donatevials then
				donateToWindShrine()
			end
		end
	elseif bees == 35 and (Settings.toys.windshrine or Settings.combat.donatevials) then
		donateToWindShrine()
	end
	if bees == 35 and Settings.dispensers.coconut and isMobReady(Spawners.CoconutCrab) then
		ToyUser:Do("Coconut Dispenser")
	end
	if bees >= 15 and Settings.toys.meteor and (Settings.vars.cannon or Settings.vars.movement == "Tween") then
		ToyUser:Do("Mythic Meteor Shower")
		return
	end
end
