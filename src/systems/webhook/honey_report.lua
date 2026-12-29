function Webhook:SendHoney(isTest)
	if (isTest or Settings.webhook.enabled) and Settings.webhook.url ~= "" and not State.disconnect then
		local start = State.start
		local elapsed = os.clock() - start
		if elapsed == 0 then
			elapsed = 1
		end
		local honey = State.honeymade
		local ratio = honey / elapsed * 3600
		local coreStats = LocalPlayer.CoreStats
		local meters = LocalPlayer.PlayerGui.ScreenGui.MeterHUD
		local text = identifyexecutor()
		local options2 = { username = "Prizm BSS", avatar_url = assetUrl("icon.png") }
		local embeds = {}
		local list = {}
		local fields = {}
		local options3 = { name = "Honey Per Hour:", value = shortNumber(ratio), inline = true }
		local options4 = { name = "Session Honey:", value = shortNumber(honey), inline = true }
		local options5 = { name = "Uptime:", value = formatTime(elapsed), inline = true }
		fields[1] = options3
		fields[2] = options4
		fields[3] = options5
		list.fields = fields
		local options6 = { name = (isTest and "Webhook Test" or "Honey Update") .. (text and " - " .. text or "") }
		options6.icon_url = assetUrl("icon.png")
		list.author = options6
		list.description = "Honey: " .. shortNumber(coreStats.Honey.Value) .. " " .. meters.HoneyMeter.Bar.PerSecLabel.Text
			.. "\nPollen: " .. shortNumber(coreStats.Pollen.Value) .. "/" .. shortNumber(coreStats.Capacity.Value) .. " " .. meters.PollenMeter.Bar.PerSecLabel.Text
		embeds[1] = list
		options2.embeds = embeds
		local fields2 = options2.embeds[1].fields
		local list2 = {}
		if Settings.webhook.nectars then
			local list = {}
			local nectars = self.emojis.nectars
			pcall(function()
				for key, frame in pairs(Buffs.Nectar) do
					table.insert(list, (nectars[key] or key) .. " " .. formatTime(frame.Size.Y.Scale * 24 * 60 * 60))
				end
			end)
			if #list > 0 then
				table.insert(fields2, { name = "Nectars:", value = table.concat(list, "\n"), inline = true })
			end
		end
		if Settings.webhook.planters then
			local list = {}
			local emojis = self.emojis
			local fields = emojis.fields
			local planters = emojis.planters
			local nectars = emojis.nectars
			pcall(function()
				for _, planter in ipairs(Objects.planters) do
					local entry = fields[planter.field] or planter.field .. " "
					if Settings.planters.method == "Nectar" then
						for _, nectar in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
							local field = planter.field
							if table.find(PlanterData[string.lower(nectar)], field) then
								local entry2 = nectars[nectar]
								if entry2 then
									entry ..= entry2
								end
								break
							end
						end
					end
					table.insert(list, entry .. (planters[planter.name] or " " .. planter.name) .. " " .. planterText(planter))
				end
			end)
			if #list > 0 then
				table.insert(fields2, { name = "Planters:", value = table.concat(list, "\n"), inline = true })
			end
		end
		if Settings.webhook.balloon then
			local number = 0
			pcall(function()
				local packed = table.pack(workspace.Balloons.HiveBalloons:GetChildren())
				for _, entry in ipairs(table.unpack(packed, 1, packed.n)) do
					if entry.BalloonRoot.Position.X == LocalPlayer.SpawnPos.Value.Position.X then
						number = tonumber((string.gsub(entry.BalloonBody.GuiAttach.Gui.Bar.TextLabel.Text, ",", ""))) or 0
					end
				end
			end)
			local options = { name = "Balloon:" }
			options.value = "Pollen: " .. (number and shortNumber(number) or "0") .. "\nBlessing: " .. (Buffs.Balloon and Buffs.Balloon.Text.Text or "x0")
			options.inline = true
			table.insert(fields2, options)
		end
		if Settings.webhook.drives then
			local list = {}
			local drives = self.emojis.drives
			pcall(function()
				for key, stat in pairs(Game:Cache({ "MiscInfo", "DBDrives", "Counts" })) do
					table.insert(list, drives[key] .. " x" .. (stat > 500 and 500 or stat))
				end
			end)
			if #list > 0 then
				table.insert(fields2, { name = "Drives:", value = table.concat(list, "\n"), inline = true })
			end
		end
		if not isMobReady(Spawners.StumpSnail) then
			local ok, result = pcall(function()
				for object in pairs(Objects.stumpsnail) do
					local target = object:FindFirstChild("Target")
					if target and target.Value and target.Value.Name == LocalPlayer.Name then
						return shortNumber(object.Humanoid.Health)
					end
				end
			end)
			if ok and result then
				table.insert(fields2, { name = "Stump Snail:", value = result, inline = true })
			end
		end
		if Settings.webhook.dappershop then
			local list = {}
			local nextUpdate = nil
			local emojis = self.emojis.bq
			pcall(function()
				for key, entry in pairs(secureCall(Game.CyclingShopTools.GetCache)) do
					if string.match(key, "%d") == "1" then
						nextUpdate = entry.NextUpdate
					end
					local displayName = entry.DisplayName
					local quality = entry.Packs[1].Quality
					local entry2 = emojis[displayName]
					list[tonumber(string.match(key, "%d"))] = (entry2 and entry2 .. " " or "") .. displayName .. " - " .. math.round(quality * 5 * 10) / 10 .. " potential"
				end
			end)
			if #list > 0 then
				table.insert(fields2, {
					name = "Dapper Shop:",
					value = nextUpdate and "Resets in <t:" .. nextUpdate .. ":R>\n" .. table.concat(list, "\n")
						or table.concat(list, "\n"),
					inline = true,
				})
			end
		end
		if #fields2 == 5 or #fields2 == 8 then
			table.insert(fields2, { name = utf8.char(8203), value = utf8.char(8203), inline = true })
		end
		if Settings.webhook.items then
			local ok, result = pcall(function()
				local itemsText = self.Items(true)
				if not itemsText then
					return
				end
				if #itemsText > 1000 then
					Webhook.Split(options2, list2, itemsText, "Items")
					return
				end
				table.insert(fields2, { name = "Items:", value = "```" .. itemsText .. "```", inline = false })
			end)
			if not ok then
				task.wait()
				Console.warn(result)
			end
		end
		local ok, result = pcall(function()
			local sent = httprequest({
				Method = "POST",
				Url = Settings.webhook.url,
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode(options2),
			}, "Failed to send webhook:")
			if sent then
				for _, entry in ipairs(list2) do
					httprequest({
						Method = "POST",
						Url = Settings.webhook.url,
						Headers = { ["Content-Type"] = "application/json" },
						Body = HttpService:JSONEncode({ username = options2.username, avatar_url = options2.avatar_url, embeds = { entry } }),
					}, "Failed to send webhook2:")
				end
			end
			return sent
		end)
		if not ok then
			task.wait()
			Console.warn(result)
			return
		end
		return result
	end
end
