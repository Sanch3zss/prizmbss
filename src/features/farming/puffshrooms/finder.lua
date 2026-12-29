function findPuffshroom(fieldName, current2, rarity)
	local jump, text, item, matched, matched2, number, text2, matched3, number2, field, field2, allowed, distance, allowed2, allowed3, matches, priorityfield, noPriofield, allowed4, allowed5, allowed6, allowed7, matches2
	if not fieldName and Settings.puffshrooms.maintain and Buffs.PuffBlessing and Buffs.PuffBlessing.Text.Text == "x100"
		and Buffs.PuffBlessing.Percent.Size.Y.Scale > 0.3 then
		return
	end
	local best = nil
	for puffshroom in pairs(Objects.puffshrooms) do
		local function considerPuffshroom()
			if noPriofield then
				noPriofield = not Settings.puffshrooms.highlvlpriority and distance < best.d
					or Settings.puffshrooms.highlvlpriority and (number2 > best.lvl or number2 == best.lvl and distance < best.d)
			end
		end

		local puffballTop = puffshroom:FindFirstChild("Puffball Top")
		if puffballTop and puffballTop:FindFirstChild("Attachment") and puffballTop.Attachment:FindFirstChild("Gui")
			and puffballTop.Attachment.Gui:FindFirstChild("NameRow") then
			jump = false
			for _, child in pairs(puffballTop.Attachment.Gui:GetChildren()) do
				if child.Name == "BarRow" and child:FindFirstChild("Bar") then
					local numberLabel = child.Bar:FindFirstChild("NumberLabel")
					if not numberLabel then
						continue
					end
					text = numberLabel.Text
					item = table.pack(string.gsub(text, ":", ""))[2]
					if item <= 0 and not string.find(text, "s") then
						continue
					end
					jump = true
				else
					continue
				end
				break
			end
			if not jump then
				continue
			end
			if item == 1 then
				matched, matched2 = string.match(text, "(%d+):(%d+)")
			else
				matched2 = string.match(text, "%d+")
				matched = nil
			end
			number = (tonumber(matched) or 0) * 60 + (tonumber(matched2) or 0)
			if Settings.puffshrooms.mintime < number then
				text2 = puffballTop.Attachment.Gui.NameRow.TextLabel.Text
				matched3 = string.match(text2, "(%a*)%s+Puffshroom") or "Common"
				number2 = tonumber(string.match(text2, "Lvl (%d+)")) or 1
				if number2 <= Settings.puffshrooms.max and Settings.puffshrooms.min <= number2
					and puffshroom:FindFirstChild("Puffball Stem") then
					field = fieldAt(puffshroom["Puffball Stem"].Position)
					local jump = false
					if field then
						field2 = unlockedFields[field.Name]
						if field2 then
							local blacklistedfields = Settings.puffshrooms.blacklistedfields
							field2 = not blacklistedfields
							if blacklistedfields then
								allowed4 = not Settings.puffshrooms.blacklistedfields[field.Name]
									and (field.Name ~= "Mountain Top Field" or not Objects.mondo)
								if allowed4 then
									allowed5 = not rarity and (Settings.puffshrooms.rarity == "Common"
										or Settings.puffshrooms.rarity == "Rare" and matched3 ~= "Common" or Settings.puffshrooms.rarity == "Epic" and (matched3 ~= "Common" and matched3 ~= "Rare"))
									if allowed5 then
										distance = distanceTo(puffballTop.Position)
										local jump2 = false
										if best and (matched3 ~= "Rare" or best.rarity ~= "Common") then
											allowed6 = matched3 == "Epic" and (best.rarity == "Common" or best.rarity == "Rare")
											if not allowed6 then
												allowed7 = matched3 == "Legendary"
													and (best.rarity == "Common" or (best.rarity == "Rare" or best.rarity == "Epic"))
												if not allowed7 then
													local jump = false
													if matched3 == "Mythic" then
														matches2 = best.rarity == "Common" or best.rarity == "Rare"
															or (best.rarity == "Epic" or best.rarity == "Legendary")
														if matches2 then
															jump = true
														end
													end
													if not jump then
														if matched3 == best.rarity then
															priorityfield = fieldName == field.Name or Settings.puffshrooms.priorityfields
																and Settings.puffshrooms.priorityfields[field.Name]
															local jump = false
															if priorityfield then
																noPriofield = not best.priofield
																	or not Settings.puffshrooms.highlvlpriority and distance < best.d or Settings.puffshrooms.highlvlpriority
																	and (number2 > best.lvl or number2 == best.lvl and distance < best.d)
																if noPriofield then
																	jump = true
																end
															end
															if not jump then
																noPriofield = not priorityfield and not best.priofield
																considerPuffshroom()
															end
															jump2 = true
															if noPriofield then
																best = {
																	d = distance,
																	rarity = matched3,
																	lvl = number2,
																	v = puffshroom,
																	priofield = priorityfield,
																}
															end
														else
															jump2 = true
														end
													end
												end
											end
										end
										jump = true
										if not jump2 then
											best = { d = distance, rarity = matched3, lvl = number2, v = puffshroom }
										end
									else
										if rarity and current2 ~= puffshroom then
											if rarity == "Common" and matched3 ~= "Common" then
												return true
											end
											local jump = false
											if rarity == "Rare" and matched3 ~= "Common" and matched3 ~= "Rare" then
												jump = true
											end
											if jump or (rarity == "Epic" and matched3 ~= "Common" and matched3 ~= "Rare" and matched3 ~= "Epic" or rarity == "Legendary" and matched3 ~= "Common"
												and (matched3 ~= "Rare" and matched3 ~= "Epic") and matched3 ~= "Legendary") then
												return true
											end
										end
										jump = true
									end
								else
									jump = true
								end
							elseif field2 then
								field2 = field.Name ~= "Mountain Top Field" or not Objects.mondo
							end
						end
					else
						field2 = field
					end
					if not jump and field2 then
						allowed = not rarity and (Settings.puffshrooms.rarity == "Common"
							or Settings.puffshrooms.rarity == "Rare" and matched3 ~= "Common" or Settings.puffshrooms.rarity == "Epic" and (matched3 ~= "Common" and matched3 ~= "Rare"))
						if allowed then
							distance = distanceTo(puffballTop.Position)
							local jump = false
							if best and (matched3 ~= "Rare" or best.rarity ~= "Common") then
								allowed2 = matched3 == "Epic" and (best.rarity == "Common" or best.rarity == "Rare")
								if not allowed2 then
									allowed3 = matched3 == "Legendary"
										and (best.rarity == "Common" or (best.rarity == "Rare" or best.rarity == "Epic"))
									if not allowed3 then
										local jump2 = false
										if matched3 == "Mythic" then
											matches = best.rarity == "Common" or best.rarity == "Rare"
												or (best.rarity == "Epic" or best.rarity == "Legendary")
											if matches then
												jump2 = true
											end
										end
										if not jump2 then
											if matched3 == best.rarity then
												priorityfield = fieldName == field.Name
												local jump2 = false
												if not priorityfield then
													priorityfield = Settings.puffshrooms.priorityfields
													if priorityfield then
														priorityfield = Settings.puffshrooms.priorityfields[field.Name]
														local jump = false
														if priorityfield then
															noPriofield = not best.priofield
																or not Settings.puffshrooms.highlvlpriority and distance < best.d
															local jump2 = false
															if not noPriofield then
																noPriofield = Settings.puffshrooms.highlvlpriority
																if noPriofield then
																	noPriofield = number2 > best.lvl
																	if not noPriofield then
																		noPriofield = number2 == best.lvl
																		if noPriofield then
																			noPriofield = distance < best.d
																			jump2 = true
																			if not noPriofield then
																				noPriofield = not priorityfield
																			end
																		end
																	end
																end
															end
															if jump2 then
																jump = true
															else
																if noPriofield then
																	jump = true
																end
															end
														end
														if not jump then
															noPriofield = not priorityfield and not best.priofield
															considerPuffshroom()
														end
														jump2 = true
														if noPriofield then
															best = {
																d = distance,
																rarity = matched3,
																lvl = number2,
																v = puffshroom,
																priofield = priorityfield,
															}
														end
													end
												end
												if jump2 then
													jump = true
												else
													local jump2 = false
													if priorityfield then
														noPriofield = not best.priofield
															or not Settings.puffshrooms.highlvlpriority and distance < best.d
														if noPriofield then
															if not noPriofield then
																noPriofield = not priorityfield
															end
															if not noPriofield then
																jump2 = true
															end
														else
															noPriofield = Settings.puffshrooms.highlvlpriority
															if noPriofield then
																if number2 <= best.lvl then
																	noPriofield = number2 == best.lvl
																	if noPriofield then
																		noPriofield = distance < best.d or not priorityfield
																	elseif not noPriofield then
																		noPriofield = not priorityfield and not best.priofield
																		considerPuffshroom()
																	end
																	if not noPriofield then
																		jump2 = true
																	end
																end
															else
																if not noPriofield then
																	noPriofield = not priorityfield
																end
																if not noPriofield then
																	jump2 = true
																end
															end
														end
													else
														noPriofield = not best.priofield
														considerPuffshroom()
														if not noPriofield then
															jump2 = true
														end
													end
													jump = true
													if not jump2 then
														best = {
															d = distance,
															rarity = matched3,
															lvl = number2,
															v = puffshroom,
															priofield = priorityfield,
														}
													end
												end
											else
												jump = true
											end
										end
									end
								end
							end
							if not jump then
								best = { d = distance, rarity = matched3, lvl = number2, v = puffshroom }
							end
						elseif rarity and current2 ~= puffshroom then
							if rarity == "Common" and matched3 ~= "Common" then
								return true
							end
							local jump = false
							if rarity == "Rare" then
								if matched3 == "Common" then
									jump = true
								elseif matched3 ~= "Rare" then
									return true
								end
							end
							if not jump and (rarity == "Epic" and matched3 ~= "Common" and matched3 ~= "Rare" and matched3 ~= "Epic" or rarity == "Legendary" and matched3 ~= "Common" and (matched3 ~= "Rare" and matched3 ~= "Epic")
								and matched3 ~= "Legendary") then
								return true
							end
						end
					end
				end
			else
				Objects.puffshrooms[puffshroom] = nil
			end
		end
	end
	if best then
		return best.v, best.rarity, best.lvl
	end
end


function isSproutFirst(rarity)
	if not Settings.sprouts.enabled or rarity ~= "Common" and rarity ~= "Rare" then
		return
	end
	local autofarm = Settings.autofarm
	if autofarm.autopopstar and (Buffs["Pop Star Aura"] or Buffs["Tidal Surge"])
		or autofarm.autoscorchingstar and Buffs["Scorching Star Aura"] or autofarm.autogummystar and Buffs["Gummy Star Aura"] then
		return
	end
	return findSprout() ~= nil
end
