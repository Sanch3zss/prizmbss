function trackBalloons(enable)
	if enable then
		if not Connections:Get("balloons") then
			local fieldBalloons = workspace.Balloons:FindFirstChild("FieldBalloons")
			if fieldBalloons then
				Connections:Add("balloons", fieldBalloons.ChildAdded:Connect(function(child)
					Objects.balloons[child] = true
				end))
				Connections:Add("balloons2", fieldBalloons.ChildRemoved:Connect(function(child)
					Objects.balloons[child] = nil
				end))
				for _, child in ipairs(fieldBalloons:GetChildren()) do
					Objects.balloons[child] = true
				end
				return
			end
		end
	elseif not Settings.autofarm.farmballoons2 and not Settings.face.balloons and not Settings.face.gballoons then
		Connections:Cancel("balloons")
		Connections:Cancel("balloons2")
		return
	end
end

function trackClouds(enable)
	if enable then
		if not Connections:Get("clouds") then
			Connections:Add("clouds", workspace.Clouds.ChildAdded:Connect(function(child)
				Objects.clouds[child] = true
			end))
			Connections:Add("clouds2", workspace.Clouds.ChildRemoved:Connect(function(child)
				Objects.clouds[child] = nil
			end))
			for _, cloud in ipairs(workspace.Clouds:GetChildren()) do
				Objects.clouds[cloud] = true
			end
			return
		end
	elseif not Settings.combat.killwindy and not Settings.autofarm.farmclouds then
		Connections:Cancel("clouds")
		Connections:Cancel("clouds2")
		return
	end
end

function trackDupedTokens(enable)
	if enable then
		if not Connections:Get("dupedtokens") then
			local dupedTokens = workspace.Camera:FindFirstChild("DupedTokens")
			if dupedTokens then
				Connections:Add("dupedtokens", dupedTokens.ChildAdded:Connect(function(child)
					local frontDecal = child:FindFirstChild("FrontDecal")
					if not frontDecal then
						Objects.dupedtokens[child] = { decal = frontDecal, time = os.clock() }
						return
					end
					local dupedsmiley
					if frontDecal.Texture == "rbxassetid://1472425802" or frontDecal.Texture == "rbxassetid://1472580249"
						or frontDecal.Texture == "rbxassetid://1472532912" or frontDecal.Texture == "rbxassetid://2032949183" or frontDecal.Texture == "rbxassetid://1472491940" or frontDecal.Texture == "rbxassetid://1489734171" or frontDecal.Texture == "rbxassetid://1837410537" then
						dupedsmiley = Objects.dupedbear
					else
						if frontDecal.Texture ~= "rbxassetid://5877939956" then
							Objects.dupedtokens[child] = { decal = frontDecal, time = os.clock() }
							return
						end
						dupedsmiley = Objects.dupedsmiley
					end
					dupedsmiley[child] = os.clock()
				end))
				Connections:Add("dupedtokens2", dupedTokens.ChildRemoved:Connect(function(child)
					Objects.dupedbear[child] = nil
					Objects.dupedsmiley[child] = nil
					Objects.dupedtokens[child] = nil
				end))
				return
			end
		end
	elseif not Settings.autoquest.dupedtokens and not Settings.autofarm.farmdupedtokens then
		Connections:Cancel("dupedtokens")
		Connections:Cancel("dupedtokens2")
		return
	end
end

function trackCrosshairs(enable)
	if enable then
		if not Connections:Get("stations") then
			local stations = workspace:FindFirstChild("Stations")
			if stations then
				Connections:Add("stations", stations.ChildAdded:Connect(function(child)
					local sign = child:FindFirstChild("Sign")
					if sign then
						local frontDecal = sign:FindFirstChild("FrontDecal")
						if frontDecal and frontDecal.Texture == "http://www.roblox.com/asset/?id=8173559749" then
							Objects.precisemark[child] = true
							return
						end
						return
					end
					local connection = nil
					connection = child.ChildAdded:Connect(function(child2)
						if child2.Name ~= "Sign" then
							return
						end
						local frontDecal = child2:FindFirstChild("FrontDecal")
						if frontDecal and frontDecal.Texture == "http://www.roblox.com/asset/?id=8173559749" then
							Objects.precisemark[child] = true
						else
							local connection = nil
							connection = child2.ChildAdded:Connect(function(child2)
								if child2.Name ~= "FrontDecal" then
									return
								end
								if child2.Texture == "http://www.roblox.com/asset/?id=8173559749" then
									Objects.precisemark[child] = true
								end
								connection:Disconnect()
							end)
						end
						connection:Disconnect()
					end)
				end))
				Connections:Add("stations2", stations.ChildRemoved:Connect(function(child)
					Objects.precisemark[child] = nil
				end))
				return
			end
		end
	elseif not Settings.autofarm.farmprecise and not Settings.autofarm.farmprecisemark and not Settings.convert.standInPrecise then
		Connections:Cancel("stations")
		Connections:Cancel("stations2")
		return
	end
end

function trackAlerts(enable)
	if enable then
		if not Connections:Get("alert") then
			Connections:Add("alert", LocalPlayer.PlayerGui.ScreenGui.Alerts.ChildAdded:Connect(function(child)
				RunService.Heartbeat:Wait()
				local text = child.Text
				local allowed = not State.disconnect and (Settings.webhook.enabled and (Settings.webhook.stickers
					and (Settings.webhook.url ~= "" and (string.find(text, "Sticker") and not string.find(text, "Sticker Sprout")))))
				if allowed and not string.find(text, "Sticker Stacker")
					and (not string.find(text, "Ticket (from Hidden Sticker)") and not string.find(text, "Badge")) and (not string.find(text, "Oh!") and not string.find(text, "🖨️")) then
					Webhook.Send("Collected Sticker", string.gsub(string.gsub(text, "%(Sent To Sticker Inbox%)", ""), "%(from Sprout%)", "") .. "\nTimestamp: <t:" .. os.time() .. ":R>")
					return
				end
				if Settings.beesmas.gummybeacon and string.find(text, "Sights set on") then
					local inText = findInText(unlockedFields, text, true)
					if inText then
						Objects.gummybeacon = inText
						task.wait(62)
						if Objects and Objects.gummybeacon == inText then
							Objects.gummybeacon = nil
						end
					end
					return
				end
				if Settings.autoquest.dupedtokens and string.find(text, "Science Bear") and (string.find(text, "I've managed to corrupt") or string.find(text, "It seems I was able to corrupt")
					or string.find(text, "Ah ha! My device is glitching out")) then
					local inText = findInText(unlockedFields, text, true)
					if inText then
						Objects.corruptedfield = inText
						task.wait(240)
						if Objects then
							Objects.corruptedfield = nil
							return
						end
					end
					return
				end
				if string.find(text, "The dice boosted") then
					if findInText(unlockedFields, text, true) then
						local field
						Cache.Materials.dice1field = { field = field, time = os.time() }
						saveConfig(true)
					end
				elseif string.find(text, "...and") then
					local inText = findInText(unlockedFields, text, true)
					if inText then
						if Cache.Materials.dice2field then
							local time = Cache.Materials.dice2field.time
							if os.time() - time < 5 then
								Cache.Materials.dice2field.field2 = inText
							else
								Cache.Materials.dice2field = { field1 = inText, time = os.time() }
							end
						else
							Cache.Materials.dice2field = { field1 = inText, time = os.time() }
						end
						saveConfig(true)
					end
				end
			end))
			return
		end
	elseif not Settings.beesmas.gummybeacon and not Settings.autoquest.dupedtokens and not Settings.boosters.enabled2
		and not Settings.webhook.stickers then
		Connections:Cancel("alert")
		return
	end
end
