function findSprout()
	local options = {}
	local entry, noField, matches, noField2, matches2, allowed, allowed2, allowed3
	for sprout in pairs(Objects.sprouts) do
		local allowed4
		local brickColorName = sprout.BrickColor.Name
		local field = fieldAt(sprout.Position)
		local jump = false
		if brickColorName == "Sage green" then
			allowed4 = "Basic"
		else
			if brickColorName == "Light grey metallic" then
				allowed4 = "Rare"
			else
				local jump2 = false
				if brickColorName == "Medium blue" then
					allowed4 = "Moon"
					noField = not field or not unlockedFields[field.Name] or field.Name ~= Settings.autofarm.field1
						and (Settings.sprouts.fieldsblacklist and Settings.sprouts.fieldsblacklist[field.Name])
					local jump = false
					local jump3 = false
					if not noField then
						if field.Name == "Coconut Field" and not isMobReady(Spawners.CoconutCrab) then
							Console.log("Sprout: Cannot farm in Coconut Field: Coconut Crab is alive")
						else
							matches = field.Name == Settings.autofarm.field1 or (not Settings.sprouts.rarity3 or allowed4 == "Basic")
								or allowed4 == "Rare" or (not Settings.sprouts.rarity3.Moon or allowed4 == "Gummy") or allowed4 == "Epic+"
							if matches then
								if options.rarity and options.rarity ~= "Basic" and options.rarity ~= "Rare" then
									jump = true
								else
									jump3 = true
								end
							else
								jump = true
							end
						end
					end
					if not jump3 then
						if not jump then
							Objects.sprouts[sprout] = nil
						end
						jump2 = true
					end
				else
					allowed4 = brickColorName == "Alder" and "Gummy" or "Epic+"
					entry = not field or not unlockedFields[field.Name] or field.Name ~= Settings.autofarm.field1
						and (Settings.sprouts.fieldsblacklist and Settings.sprouts.fieldsblacklist[field.Name])
					if entry then
						Objects.sprouts[sprout] = nil
						jump2 = true
					elseif field.Name == "Coconut Field" and not isMobReady(Spawners.CoconutCrab) then
						Console.log("Sprout: Cannot farm in Coconut Field: Coconut Crab is alive")
						Objects.sprouts[sprout] = nil
						jump2 = true
					else
						allowed = field.Name == Settings.autofarm.field1 or not Settings.sprouts.rarity3
							or allowed4 == "Basic" and not Settings.sprouts.rarity3.Basic or allowed4 == "Rare" and not Settings.sprouts.rarity3.Rare or allowed4 == "Moon" and not Settings.sprouts.rarity3.Moon or allowed4 == "Gummy" and not Settings.sprouts.rarity3.Gummy or allowed4 == "Epic+" and not Settings.sprouts.rarity3["Epic+"]
						if allowed then
							if options.rarity and (allowed4 ~= "Rare" or options.rarity ~= "Basic") then
								allowed2 = allowed4 == "Moon" and (options.rarity == "Basic" or options.rarity == "Rare")
								if not allowed2 then
									allowed3 = allowed4 == "Epic"
										and (options.rarity == "Basic" or (options.rarity == "Rare" or options.rarity == "Moon"))
									if not allowed3 then
										jump2 = true
									end
								end
							end
						else
							jump2 = true
						end
					end
				end
				jump = true
				if not jump2 then
					options = { rarity = allowed4, v = sprout, field = field }
				end
			end
		end
		if not jump then
			noField2 = not field
			local jump = false
			local jump2 = false
			local jump3 = false
			if field then
				entry = not unlockedFields[field.Name] or field.Name ~= Settings.autofarm.field1
					and (Settings.sprouts.fieldsblacklist and Settings.sprouts.fieldsblacklist[field.Name])
				if entry then
					Objects.sprouts[sprout] = nil
					jump2 = true
				elseif field.Name == "Coconut Field" then
					if not isMobReady(Spawners.CoconutCrab) then
						Console.log("Sprout: Cannot farm in Coconut Field: Coconut Crab is alive")
						Objects.sprouts[sprout] = nil
						jump2 = true
					end
				end
			else
				if noField2 then
					Objects.sprouts[sprout] = nil
					jump2 = true
				else
					local jump = false
					local jump4 = false
					local jump5 = false
					if field.Name == Settings.autofarm.field1 then
						if field.Name ~= "Coconut Field" then
							matches2 = field.Name == Settings.autofarm.field1 or not Settings.sprouts.rarity3
								or allowed4 == "Basic" and not Settings.sprouts.rarity3.Basic
							local jump2 = false
							if not matches2 then
								matches2 = allowed4 == "Rare"
								if matches2 then
									allowed = not Settings.sprouts.rarity3.Rare or allowed4 == "Moon" and not Settings.sprouts.rarity3.Moon
									if allowed then
										jump2 = true
									else
										allowed = allowed4 == "Gummy"
										jump2 = true
										if allowed then
											allowed = not Settings.sprouts.rarity3.Gummy
										end
									end
								end
							end
							if jump2 then
								jump4 = true
							else
								local jump2 = false
								local jump3 = false
								if matches2 then
									if options.rarity then
										if allowed4 == "Rare" then
											if options.rarity ~= "Basic" then
												jump2 = true
											end
										elseif allowed4 ~= "Moon" or options.rarity ~= "Basic" and options.rarity ~= "Rare" then
											if allowed4 == "Epic" then
												if options.rarity ~= "Basic" and options.rarity ~= "Rare" then
													allowed3 = options.rarity == "Moon"
													if not allowed3 then
														jump2 = true
													end
												end
											else
												jump2 = true
											end
										end
									end
								else
									if allowed4 == "Moon" and not Settings.sprouts.rarity3.Moon then
										if options.rarity and options.rarity ~= "Basic" and options.rarity ~= "Rare" then
											jump2 = true
										end
									else
										if allowed4 == "Gummy" then
											allowed = not Settings.sprouts.rarity3.Gummy
											jump3 = true
										else
											if allowed4 == "Epic+" and not Settings.sprouts.rarity3["Epic+"] then
												if options.rarity then
													jump2 = true
												end
											else
												jump2 = true
											end
										end
									end
								end
								if jump3 then
									jump4 = true
								else
									if not jump2 then
										options = { rarity = allowed4, v = sprout, field = field }
									end
									jump = true
								end
							end
						end
					else
						local jump2 = false
						if Settings.sprouts.fieldsblacklist then
							entry = Settings.sprouts.fieldsblacklist[field.Name]
							if entry then
								Objects.sprouts[sprout] = nil
								jump2 = true
							end
						end
						if jump2 then
							jump = true
						else
							if field.Name ~= "Coconut Field" then
								jump5 = true
							end
						end
					end
					if not jump5 then
						if jump4 then
							jump3 = true
						else
							if jump then
								jump2 = true
							elseif not isMobReady(Spawners.CoconutCrab) then
								Console.log("Sprout: Cannot farm in Coconut Field: Coconut Crab is alive")
								Objects.sprouts[sprout] = nil
								jump2 = true
							end
						end
					end
				end
			end
			if not jump3 then
				if jump2 then
					jump = true
				else
					allowed = field.Name == Settings.autofarm.field1 or not Settings.sprouts.rarity3
						or allowed4 == "Basic" and not Settings.sprouts.rarity3.Basic or allowed4 == "Rare" and not Settings.sprouts.rarity3.Rare or allowed4 == "Moon" and not Settings.sprouts.rarity3.Moon or allowed4 == "Gummy" and not Settings.sprouts.rarity3.Gummy
				end
			end
			if not jump then
				if not allowed then
					allowed = allowed4 == "Epic+" and not Settings.sprouts.rarity3["Epic+"]
				end
				if allowed then
					local jump = false
					if options.rarity and (allowed4 ~= "Rare" or options.rarity ~= "Basic") then
						allowed2 = allowed4 == "Moon" and (options.rarity == "Basic" or options.rarity == "Rare")
						if not allowed2 then
							allowed3 = allowed4 == "Epic"
								and (options.rarity == "Basic" or (options.rarity == "Rare" or options.rarity == "Moon"))
							if not allowed3 then
								jump = true
							end
						end
					end
					if not jump then
						options = { rarity = allowed4, v = sprout, field = field }
					end
				end
			end
		end
	end
	return options.v, options.rarity, options.field
end
