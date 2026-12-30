local function getActiveFieldBoosts()
	local boosts = {}
	for _, zoneName in pairs(fieldByIcon) do
		local tile = Game.BuffTile and secureCall(Game.BuffTile, zoneName .. " Boost")
		if tile then
			local dur = tonumber(tile.TimerDur) or 900
			local start = tonumber(tile.TimerStart) or 0
			local left = dur - (os.time() - start)
			if left > 0 then
				local pct = math.clamp(left / math.max(1, dur), 0, 1)
				local amt = tonumber(tile.Combo) or 1
				boosts[zoneName] = { amount = amt, percent = pct }
			end
		end
	end
	for fieldName, field in pairs(Buffs.Fields) do
		if not boosts[fieldName] then
			local text = string.gsub(field.Text.Text, "x", "")
			boosts[fieldName] = { amount = tonumber(text) or 1, percent = field.Percent.Size.Y.Scale }
		end
	end
	return boosts
end

function rankFieldBoosts()
	local list = {}
	for fieldName, info in pairs(getActiveFieldBoosts()) do
		if (not Settings.boosters.fieldsblacklist or not Settings.boosters.fieldsblacklist[fieldName])
			and (fieldName ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab)) then
			table.insert(list, { field = fieldName, percent = info.percent, amount = info.amount })
		end
	end
	table.sort(list, function(left, right)
		local amount = left.amount
		local amount2 = right.amount
		if not left.wind then
			amount += 10
		end
		if not right.wind then
			amount2 += 10
		end
		if amount == amount2 then
			if left.field == "Strawberry Field" or left.field == "Coconut Field" or left.field == "Pine Tree Forest" then
				amount += 3
			elseif left.field == "Pepper Patch" then
				amount += 2
			elseif left.field == "Rose Field" then
				amount += 1
			end
			if right.field == "Strawberry Field" then
				amount2 += 3
			elseif right.field == "Coconut Field" or right.field == "Pine Tree Forest" then
				amount2 += 3
			elseif right.field == "Pepper Patch" then
				amount2 += 2
			elseif right.field == "Rose Field" then
				amount2 += 1
			end
		end
		return amount > amount2
	end)
	local item = list[1]
	local wanted = Settings.boosters.wanted
	if item then
		return item, wanted - item.amount
	end
	return item, wanted
end

function useFieldBoosters(fieldName, force)
	local allowed, usedice, dice1field, dice2field, field

	local function checkDiceFields()
		local jump = false
		if dice1field then
			local time = dice1field.time
			if os.time() - time <= 720 then
				allowed = dice1field.field ~= field
				if allowed then
					if dice2field then
						local time = dice2field.time
						if os.time() - time <= 720 then
							allowed = dice2field.field1 ~= field
							if allowed then
								allowed = dice2field.field2 ~= field
								if not allowed then
									jump = true
								end
							else
								jump = true
							end
						end
					end
				else
					jump = true
				end
			end
		end
		if not jump then
			allowed = not usedice or os.time() - usedice > 2
		end
	end

	if fieldName then
		for zoneName, info in pairs(getActiveFieldBoosts()) do
			if info.amount >= Settings.boosters.wanted
				and (not Settings.boosters.fieldsblacklist or not Settings.boosters.fieldsblacklist[zoneName]) and (zoneName ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab)) then
				return true
			end
		end
		return
	end
	if force then
		local loadedDice = Settings.boosters.allowed["Loaded Dice"]
		allowed = Settings.boosters.allowed["Field Dice"]
		local glitter = Settings.boosters.allowed.Glitter
		local fieldRanks, boosterRanks = rankFieldBoosts()
		if boosterRanks > 0 and Settings.boosters.allowed["Blue Field Booster"]
			and (State.bluehq and not useFieldBoosters(true)) then
			ToyUser:Do("Blue Field Booster")
			fieldRanks, boosterRanks = rankFieldBoosts()
		end
		if boosterRanks > 0 and Settings.boosters.allowed["Field Booster"] and State.bees >= 25 and not useFieldBoosters(true) then
			ToyUser:Do("Field Booster")
			fieldRanks, boosterRanks = rankFieldBoosts()
		end
		if boosterRanks > 0 and Settings.boosters.allowed["Red Field Booster"] and State.bees >= 15 and State.redhq
			and not useFieldBoosters(true) then
			ToyUser:Do("Red Field Booster")
			fieldRanks, boosterRanks = rankFieldBoosts()
		end
		if loadedDice or allowed or glitter then
			local glitter2 = Cache.Materials.glitter
			usedice = Cache.Materials.usedice
			local loaded = Cache.Materials.loaded
			dice1field = Cache.Materials.dice1field
			dice2field = Cache.Materials.dice2field
			local jump = false
			if fieldRanks then
				field = fieldRanks.field
				if field then
					jump = true
				end
			end
			if not jump then
				field = Settings.autofarm.field1
			end
			local jump3 = false
			if Settings.boosters.wanted > 2 and fieldRanks then
				if fieldRanks.amount == 1 and glitter2 then
					if os.time() - glitter2.time < 900 then
						field = glitter2.field
					end
					if boosterRanks == 0 then
						jump3 = true
					end
				else
					if boosterRanks == 0 and fieldRanks then
						jump3 = true
					end
				end
			else
				if boosterRanks == 0 and fieldRanks then
					jump3 = true
				end
			end
			if jump3 then
				local diceName
				local jump = false
				local jump2 = false
				local jump3 = false
				local jump4 = false
				if allowed then
					if loadedDice then
						allowed = fieldRanks.percent * 15 < 2
						if allowed then
							allowed = fieldRanks.percent * 15 > 0.5
							if allowed then
								checkDiceFields()
							end
						end
					elseif fieldRanks.percent < 0.3 and fieldRanks.percent > 0.1 then
						checkDiceFields()
					else
						jump4 = true
					end
				end
				if not jump4 and allowed then
					diceName = "Field Dice"
					if diceName and Inventory:Has({ Glitter = 1, ["Field Dice"] = 1 }, true, true) then
						if diceName == "Glitter" or diceName == "Loaded Dice" then
							setField(field)
							goToField()
						end
						jump2 = true
					else
						jump3 = true
					end
				end
				if jump3 then
					jump = true
				else
					if not jump2 then
						diceName = nil
						local jump2 = false
						local jump3 = false
						local jump4 = false
						local jump5 = false
						local jump6 = false
						if glitter then
							local jump = false
							if loadedDice then
								diceName = nil
								if fieldRanks.percent * 15 >= 0.5 then
									jump = true
								end
							else
								if fieldRanks.percent >= 0.1 then
									diceName = nil
									jump = true
								end
							end
							if not jump then
								local jump = false
								if glitter2 and glitter2.field == field then
									local time = glitter2.time
									diceName = nil
									if os.time() - time <= 905 then
										jump = true
									end
								end
								if not jump then
									if usedice then
										diceName = nil
										if os.time() - usedice > 2 then
											diceName = "Glitter"
											jump6 = true
										end
									else
										diceName = "Glitter"
										jump6 = true
									end
								end
							end
						end
						if not jump6 and diceName == "Loaded Dice" then
							if diceName == "Loaded Dice" then
								jump4 = true
							else
								jump5 = true
							end
						end
						if jump5 then
							jump2 = true
						else
							if not jump4 then
								if diceName and Inventory:Has({ Glitter = 1, ["Field Dice"] = 1 }, true, true) then
									if diceName ~= "Glitter" and diceName ~= "Loaded Dice" then
										jump2 = true
									end
								else
									jump3 = true
								end
							end
						end
						if jump3 then
							jump = true
						else
							if not jump2 then
								setField(field)
								goToField()
							end
						end
					end
				end
				if not jump then
					Console.log("Using item:", diceName)
					if Inventory:Use(diceName) then
						if diceName == "Field Dice" then
							Cache.Materials.usedice = os.time()
							saveConfig(true)
						else
							local jump = false
							if diceName == "Loaded Dice" then
								Cache.Materials.usedice = os.time()
								Cache.Materials.loaded = os.time()
							else
								if diceName == "Glitter" or boosterRanks < 1 then
									Cache.Materials.glitter = { field = field, time = os.time() }
								else
									jump = true
								end
							end
							if not jump then
								saveConfig(true)
								task.wait(1)
							end
						end
					end
					return
				end
			else
				local diceName = nil
				local jump3 = false
				local jump4 = false
				local jump5 = false
				local jump6 = false
				if boosterRanks > 0 then
					local jump = false
					local jump2 = false
					local jump3 = false
					if Settings.boosters.required then
						diceName = nil
						if boosterRanks >= Settings.boosters.wanted then
							if diceName == "Loaded Dice" then
								if diceName == "Loaded Dice" then
									jump = true
								else
									jump2 = true
								end
							else
								jump3 = true
							end
						end
					end
					if not jump3 then
						if jump2 then
							jump6 = true
						else
							if jump then
								jump5 = true
							else
								if loadedDice and not allowed and not glitter and ((not usedice or os.time() - usedice > 2)
									and (Settings.boosters.wanted < 4 and Inventory:Has({ ["Loaded Dice"] = 1 }, true, true))) then
									diceName = "Loaded Dice"
									if diceName == "Loaded Dice" then
										jump5 = true
									else
										jump6 = true
									end
								else
									local allowed2 = not loadedDice
									local jump2 = false
									if not loadedDice then
										if allowed then
											allowed2 = not glitter and (not usedice or os.time() - usedice > 2)
										else
											jump2 = true
										end
									end
									if not jump2
										and (allowed2 and (Settings.boosters.wanted == 1 or fieldRanks and fieldRanks.percent < 0.3)) then
										diceName = "Field Dice"
									else
										local jump = false
										local jump2 = false
										local jump3 = false
										if loadedDice then
											if boosterRanks > 2 and (not usedice or os.time() - usedice > 2) then
												local jump3 = false
												if dice1field then
													local time = dice1field.time
													if os.time() - time <= 780 then
														if dice1field.field == field then
															jump3 = true
														elseif dice2field then
															local time = dice2field.time
															if os.time() - time <= 720
																and (dice2field.field1 == field or dice2field.field2 == field) then
																jump3 = true
															end
														end
													end
												end
												if not jump3 and Inventory:Has({ ["Loaded Dice"] = 1 }, true) then
													diceName = "Loaded Dice"
													if diceName == "Loaded Dice" then
														jump = true
													else
														jump2 = true
													end
												end
											end
										else
											if not allowed and glitter then
												if glitter2 then
													local time = glitter2.time
													if os.time() - time > 905 then
														diceName = "Glitter"
														jump3 = true
													end
												else
													diceName = "Glitter"
													jump3 = true
												end
											end
										end
										if not jump3 then
											if jump2 then
												jump6 = true
											else
												if jump then
													jump5 = true
												else
													local jump = false
													if glitter and (not usedice or os.time() - usedice > 2)
														and ((not loaded or os.time() - loaded > 120) and (allowed or loadedDice)) then
														if glitter2 and glitter2.field == field then
															local time = glitter2.time
															if os.time() - time > 905 then
																diceName = "Glitter"
																jump = true
															end
														else
															diceName = "Glitter"
															jump = true
														end
													end
													if not jump then
														if allowed then
															allowed = not usedice or os.time() - usedice > 2
														end
														diceName = nil
														local jump = false
														if allowed then
															if dice1field then
																local time = dice1field.time
																if os.time() - time > 720 then
																	diceName = "Field Dice"
																	jump = true
																else
																	diceName = nil
																	if dice1field.field ~= field then
																		if dice2field then
																			local time = dice2field.time
																			if os.time() - time > 720 then
																				diceName = "Field Dice"
																				jump = true
																			else
																				diceName = nil
																				if dice2field.field1 ~= field then
																					diceName = nil
																					if dice2field.field2 ~= field then
																						diceName = "Field Dice"
																						jump = true
																					end
																				end
																			end
																		else
																			diceName = "Field Dice"
																			jump = true
																		end
																	end
																end
															else
																diceName = "Field Dice"
																jump = true
															end
														end
														if not jump and diceName == "Loaded Dice" then
															if diceName == "Loaded Dice" then
																jump5 = true
															else
																jump6 = true
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				else
					if diceName == "Loaded Dice" then
						if diceName == "Loaded Dice" then
							jump5 = true
						else
							jump6 = true
						end
					end
				end
				if jump6 then
					jump3 = true
				else
					if not jump5 then
						if diceName and Inventory:Has({ Glitter = 1, ["Field Dice"] = 1 }, true, true) then
							if diceName ~= "Glitter" and diceName ~= "Loaded Dice" then
								jump3 = true
							end
						else
							jump4 = true
						end
					end
				end
				if not jump4 then
					if not jump3 then
						setField(field)
						goToField()
					end
					Console.log("Using item:", diceName)
					if Inventory:Use(diceName) then
						if diceName == "Field Dice" then
							Cache.Materials.usedice = os.time()
							saveConfig(true)
						else
							local jump = false
							if diceName == "Loaded Dice" then
								Cache.Materials.usedice = os.time()
								Cache.Materials.loaded = os.time()
							else
								if diceName == "Glitter" or boosterRanks < 1 then
									Cache.Materials.glitter = { field = field, time = os.time() }
								else
									jump = true
								end
							end
							if not jump then
								saveConfig(true)
								task.wait(1)
							end
						end
					end
					return
				end
			end
		end
		return
	end
	local list = {}
	if Settings.toys.farmwinds then
		for key, wind in pairs(Buffs.Winds) do
			if not Settings.toys.windsblacklist or not Settings.toys.windsblacklist[key] then
				table.insert(list, { field = key, amount = wind, wind = true })
			end
		end
	end
	if Settings.boosters.enabled2 then
		for zoneName, info in pairs(getActiveFieldBoosts()) do
			if info.amount >= Settings.boosters.min
				and (not Settings.boosters.fieldsblacklist or not Settings.boosters.fieldsblacklist[zoneName]) and (zoneName ~= "Coconut Field" or isMobReady(Spawners.CoconutCrab)) then
				table.insert(list, { field = zoneName, amount = info.amount })
			end
		end
	end
	table.sort(list, function(left, right)
		local amount = left.amount
		local amount2 = right.amount
		if not left.wind then
			amount += 10
		end
		if not right.wind then
			amount2 += 10
		end
		if amount == amount2 then
			if left.field == "Pepper Patch" or left.field == "Coconut Field" or left.field == "Pine Tree Forest" then
				amount += 3
			elseif left.field == "Rose Field" then
				amount += 2
			elseif left.field == "Strawberry Field" then
				amount += 1
			end
			if right.field == "Pepper Patch" or right.field == "Coconut Field" or right.field == "Pine Tree Forest" then
				amount2 += 3
			elseif right.field == "Rose Field" then
				amount2 += 2
			elseif right.field == "Strawberry Field" then
				amount2 += 1
			end
		end
		return amount > amount2
	end)
	local item = list[1]
	if item then
		setField(item.field)
	end
end

Prizm.useFieldBoosters = useFieldBoosters
