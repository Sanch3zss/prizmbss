function Webhook.Send(title, description, withExecutor)
	local request = httprequest
	local options = { Method = "POST", Url = Settings.webhook.url, Headers = { ["Content-Type"] = "application/json" } }
	local jSONEncode = HttpService.JSONEncode
	local options2 = { username = "Prizm BSS", avatar_url = assetUrl("icon.png") }
	local embeds = {}
	local options3 = { description = description }
	local author = {}
	author.name = title .. (withExecutor and " - " .. identifyexecutor() or "")
	author.icon_url = assetUrl("icon.png")
	options3.author = author
	embeds[1] = options3
	options2.embeds = embeds
	options.Body = jSONEncode(HttpService, options2)
	request(options, "Failed to send webhook:")
end

function Webhook.Split(message, list, text, name)
	local count = 0
	for _, embed in ipairs(message.embeds) do
		if embed.description then
			count += #embed.description
		end
	end
	for _, embed in ipairs(message.embeds) do
		for _, field in ipairs(embed.fields) do
			count += #field.value
		end
	end
	local parts = text:split("\n")
	local count2 = #message.embeds + 1
	local list2 = {}
	local partName = 1
	local count3 = 0
	while partName <= #parts do
		if count + count3 + #parts[partName] + 1 < 3800 then
			table.insert(list2, parts[partName])
			count3 += #parts[partName]
			partName += 1
			continue
		end
		table.insert(list, {
			description = "```" .. table.concat(list2, "\n") .. "```",
			author = { name = name, icon_url = assetUrl("icon.png") },
		})
		return
	end
	if #list2 <= 0 then
		return
	end
	message.embeds[count2] = {
		description = "```" .. table.concat(list2, "\n") .. "```",
		author = { name = name, icon_url = assetUrl("icon.png") },
	}
end
