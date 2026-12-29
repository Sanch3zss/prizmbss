function Webhook.SendGraph(isTest)
	local url = if Settings.webhook.graphurl == "" then Settings.webhook.url else Settings.webhook.graphurl
	if State.disconnect or url == "" then
		return
	end
	while #Report.stats.samples == 0 do
		task.wait(1)
	end
	local ok, image = pcall(Report.Render)
	if not ok then
		Console.warn("Failed to draw graph:", image)
		return
	end
	local executor = identifyexecutor()
	local report = {
		author = {
			name = (isTest and "Webhook Test" or "Hourly Report") .. (executor and " - " .. executor or ""),
			icon_url = assetUrl("icon.png"),
		},
		image = { url = "attachment://statistics.png" },
	}
	local contentType, body = Report.Form(
		HttpService:JSONEncode({ username = "Prizm BSS", avatar_url = assetUrl("icon.png"), embeds = { report } }), image)
	return httprequest({
		Method = "POST",
		Url = url,
		Headers = { ["Content-Type"] = contentType },
		Body = body,
	}, "Failed to send graph:")
end

function Webhook.GraphStart(enabled)
	if not enabled then
		Threads:Cancel("webhookgraph")
	elseif not Threads:Get("webhookgraph") then
		Threads:Add("webhookgraph", function()
			while task.wait(3600) do
				Webhook.SendGraph()
			end
		end)
	end
end

function Webhook.Items(onlyChanged)
	if not Inventory.start then
		Inventory.start = Inventory:Fetch()
		return
	end
	if onlyChanged then
		local fetch = Inventory:Fetch()
		if fetch then
			local list = {}
			local list2 = {}
			local list3 = {}
			local list4 = {}
			local list5 = {}
			local list6 = {}
			local entryNames = {
				"Treat",
				"Sunflower Seed",
				"Strawberry",
				"Pineapple",
				"Blueberry",
				"Bitterberry",
				"Neonberry",
				"Moon Charm",
			}
			local entryNames2 = {
				"Gingerbread Bear", "Tropical Drink", "Marshmallow Bee", "Super Smoothie", "Purple Potion",
				"Loaded Dice", "Blue Extract", "Red Extract", "Atomic Treat", "Star Treat", "Magic Bean", "Enzymes",
				"Glitter", "Glue", "Oil",
			}
			for key, entry in pairs(fetch) do
				if Inventory.start[key] ~= entry and not string.find(key, "Planter")
					and (not string.find(key, "Token") and not string.find(key, "Beequip")) and (not string.find(key, "Quest Tracker") and not string.find(key, "The Games") and not string.find(key, "Xmas")
					and not string.find(key, "Cheater Flag")) and (not string.find(string.lower(key), "roblox") and not string.find(string.lower(key), "plastic egg")) then
					if string.find(key, "Egg") or string.find(key, "Jelly") and not string.find(key, "Bean") then
						table.insert(list, key .. ": " .. entry - (Inventory.start[key] or 0))
					elseif table.find(entryNames, key) then
						table.insert(list2, key .. ": " .. entry - (Inventory.start[key] or 0))
					else
						if not string.find(key, "Wax") and not string.find(key, "Turpentine") then
							if table.find(entryNames2, key) then
								table.insert(list4, key .. ": " .. entry - (Inventory.start[key] or 0))
							else
								table.insert(list5, key .. ": " .. entry - (Inventory.start[key] or 0))
							end
							continue
						end
						table.insert(list3, key .. ": " .. entry - (Inventory.start[key] or 0))
					end
				end
			end
			for key, entry in pairs(Inventory.start) do
				if not fetch[key] and not string.find(key, "Planter") and not string.find(key, "Token")
					and not string.find(key, "Beequip") and not string.find(key, "Quest Tracker") and not string.find(key, "The Games") and not string.find(key, "Xmas") and not string.find(key, "Cheater Flag") and not string.find(string.lower(key), "roblox") and not string.find(string.lower(key), "plastic egg") then
					if string.find(key, "Egg") or string.find(key, "Jelly") and not string.find(key, "Bean") then
						table.insert(list, key .. ": -" .. entry)
					elseif table.find(entryNames, key) then
						table.insert(list2, key .. ": -" .. entry)
					elseif string.find(key, "Wax") or string.find(key, "Turpentine") then
						table.insert(list3, key .. ": -" .. entry)
					elseif table.find(entryNames2, key) then
						table.insert(list4, key .. ": -" .. entry)
					else
						table.insert(list5, key .. ": -" .. entry)
					end
				end
			end
			if #list > 0 then
				table.sort(list)
				table.insert(list6, "Eggs:\n" .. table.concat(list, "\n"))
			end
			if #list2 > 0 then
				table.sort(list2)
				table.insert(list6, "Treats:\n" .. table.concat(list2, "\n"))
			end
			if #list3 > 0 then
				table.sort(list3)
				table.insert(list6, "Waxes:\n" .. table.concat(list3, "\n"))
			end
			if #list4 > 0 then
				table.sort(list4)
				table.insert(list6, "Rares:\n" .. table.concat(list4, "\n"))
			end
			if #list5 > 0 then
				table.sort(list5)
				table.insert(list6, "Others:\n" .. table.concat(list5, "\n"))
			end
			if #list6 > 0 then
				return table.concat(list6, "\n\n")
			end
			return
		end
	end
end
