do
	local webhook = Controls.webhook
	local webhookFolder = webhook.AddFolder("Webhook")
	local contentFolder = webhook.AddFolder("What To Send", true)
	local webhook2 = Settings.webhook
	local statusLabel, enableSwitch

	local function refreshStatus()
		Gui.SetText(statusLabel, "Status: " .. (if webhook2.url == "" then "No link yet" elseif webhook2.enabled then "Working" else "Turned off"))
	end

	local function saveLink(box, key, text)
		text = string.match(text, "^%s*(.-)%s*$")
		if text == webhook2[key] then
			return false
		end
		if text ~= "" and not string.find(text, "discord.com/api/webhooks/")
			and not string.find(text, "discordapp.com/api/webhooks/") then
			box.Set(webhook2[key])
			Gui.Notify("Webhook", "This is not a Discord webhook link")
			return false
		end
		webhook2[key] = text
		saveConfig()
		return true
	end

	local function sendTest(send, key, notice)
		if webhook2.url == "" and webhook2[key] == "" then
			Gui.Notify("Webhook", "Paste the webhook link first")
			return
		end
		if notice then
			Gui.Notify("Webhook", notice)
		end
		Gui.Notify("Webhook", if send() then "Sent, check your Discord channel" else "Discord did not accept it, check the link")
	end

	webhookFolder.AddHorizontalAlignment()
	webhookFolder.AddLabel("1. Connect Discord")
	webhookFolder.AddLabel("Discord channel settings, Integrations, Webhooks, New Webhook, Copy Webhook URL. Paste the link below.")
	local webhookUrlBox = nil
	webhookUrlBox = webhookFolder.AddTextBox("Webhook URL", function(text)
		if saveLink(webhookUrlBox, "url", text) then
			enableSwitch.Set(webhook2.url ~= "")
			if webhook2.enabled then
				Gui.Notify("Webhook", "Link saved, messages are on")
			end
		end
	end, webhook2.url, true)
	webhookFolder.AddButton("Check Webhook", function()
		sendTest(function()
			return Webhook:SendHoney(true)
		end, "url")
	end)
	statusLabel = webhookFolder.AddLabel("Status: ?")
	refreshStatus()
	webhookFolder.AddHorizontalAlignment()
	webhookFolder.AddLabel("2. Text messages")
	enableSwitch = webhookFolder.AddSwitch("Enable Webhook", function(enabled)
		refreshStatus()
		if not enabled then
			Threads:Cancel("webhook")
			return
		end
		if webhook2.items and not Inventory.start then
			pcall(Webhook.Items)
		end
		if Threads:Get("webhook") then
			return
		end
		Threads:Add("webhook", function()
			while true do
				Webhook:SendHoney()
				task.wait(webhook2.interval * 60)
			end
		end)
	end, "webhook", "enabled", { Link = "url", Tooltip = "Honey, pollen, nectars, planters" })
	webhookFolder.AddSlider("Webhook Interval (minutes)", function(amount)
		if Threads:Get("webhook") then
			Threads:Cancel("webhook")
			if webhook2.enabled then
				Threads:Add("webhook", function()
					while task.wait(amount * 60) do
						Webhook:SendHoney()
					end
				end)
				return
			end
		end
	end, 1, 60, "webhook", "interval", { Left = true })
	webhookFolder.AddHorizontalAlignment()
	webhookFolder.AddLabel("3. Picture with graphs")
	webhookFolder.AddSwitch("Send Graph Every Hour", Webhook.GraphStart, "webhook", "graph", {
		Link = "graphurl", Tooltip = "The first picture comes in an hour",
	})
	webhookFolder.AddButton("Send Graph Now", function()
		sendTest(function()
			return Webhook.SendGraph(true)
		end, "graphurl", "Drawing the picture, wait a little")
	end)
	local graphUrlBox = nil
	graphUrlBox = webhookFolder.AddTextBox("Other Graph URL", function(text)
		saveLink(graphUrlBox, "graphurl", text)
	end, webhook2.graphurl, true, { Tooltip = "Only if you want graphs in another channel" })
	webhookFolder.Toggle(true)
	contentFolder.AddHorizontalAlignment()
	contentFolder.AddLabel("In every message")
	contentFolder.AddSwitch("Send Nectars", nil, "webhook", "nectars")
	contentFolder.AddSwitch("Send Planters", nil, "webhook", "planters")
	contentFolder.AddSwitch("Send Balloon Pollen", nil, "webhook", "balloon")
	contentFolder.AddSwitch("Send Items", function(enabled)
		if enabled and webhook2.enabled and not Inventory.start then
			pcall(Webhook.Items)
		end
	end, "webhook", "items")
	contentFolder.AddSwitch("Send Digital Bee Drives", nil, "webhook", "drives")
	contentFolder.AddSwitch("Send Dapper Bear Shop", nil, "webhook", "dappershop")
	contentFolder.AddHorizontalAlignment()
	contentFolder.AddLabel("As separate messages")
	contentFolder.AddSwitch("Send Stickers", function(enabled)
		trackAlerts(enabled)
	end, "webhook", "stickers")
	contentFolder.AddSwitch("Send Beequips", function(enabled)
		if not enabled then
			Threads:Cancel("beequips")
			return
		end
		if Threads:Get("beequips") then
			return
		end
		Threads:Add("beequips", function()
			local stats = Game:Cache()
			while task.wait(30) do
				if webhook2.enabled and webhook2.url ~= "" and not State.disconnect then
					local stats2 = Game:Cache()
					local list = {}
					for _, entryName in ipairs({ "Case", "Storage", "Inbox" }) do
						for _, entry in ipairs(stats2.Beequips[entryName]) do
							if entry.IDs then
								local done = nil
								for _, entryName in ipairs({ "Case", "Storage", "Inbox" }) do
									for _, entry2 in ipairs(stats.Beequips[entryName]) do
										if entry2.IDs then
											local done2 = true
											for index, entry in ipairs(entry.IDs) do
												if entry == entry2.IDs[index] then
													continue
												end
												done2 = false
												break
											end
											if not done2 then
												continue
											end
											done = true
										else
											continue
										end
										break
									end
									if done then
										break
									end
								end
								if not done then
									local fetchBeequip = entryName == "Case" and secureCall(entry.FetchBeequip, entry, stats2) or entry
									table.insert(list, secureCall(fetchBeequip.GetTypeDef, fetchBeequip).DisplayName .. " - " .. math.round(entry.Q * 5 * 10) / 10 .. " potential")
								end
							end
						end
					end
					if #list > 0 then
						Webhook.Send("Collected Beequip(s)", table.concat(list, "\n") .. "\nTimestamp: <t:" .. os.time() .. ":R>")
					end
					stats = stats2
				end
			end
		end)
	end, "webhook", "beequips")
	contentFolder.AddSwitch("Send Quest Done", function(enabled)
		if enabled then
			local packed = table.pack(pcall(function()
				local events = require(Game.Events)
				if not isfunctionhooked(events.ClientCall) then
					local clientCall = events.ClientCall
					local original = nil
					original = hookfunction(clientCall, function(...)
						local list = { ... }
						local item = list[1]
						if (if item == "CompleteQuest" then item == "CompleteQuest" else item == "CompleteQuestFromPool") and State
							and (not State.disconnect and Settings.webhook.enabled) and Settings.webhook.questdone2 and Settings.webhook.url ~= "" then
							threadCount += 1
							Threads:Add(threadCount, function()
								GameEvents.ClientCall(item, list[2])
							end)
						end
						return original(...)
					end)
					GameEvents.list[clientCall] = true
				end
			end))
			if not packed[1] then
				Gui.Notify("Send Quest Done", "Failed to hook function:\n" .. tostring(packed[2]))
			end
		end
	end, "webhook", "questdone2", { Hook = true })
	contentFolder.AddSwitch("Send Disconnect", nil, "webhook", "disconnect")
	contentFolder.AddTextBox("Disconnect Ping ID", function(text)
		webhook2.disconnectid = text
		saveConfig()
	end, webhook2.disconnectid, true, { Tooltip = "Your Discord user ID, to get a mention" })
	contentFolder.AddSwitch("Send Console", nil, "webhook", "console", { Tooltip = "Everything Prizm writes to its console" })
	contentFolder.Toggle(true, true)
end
