function Menu.ItemIcon(name)
	if not Menu.itemIcons and Game.EggTypes then
		Menu.itemIcons = {}
		Menu.wordIcons = {}
		local function addIcons(getTypes, property)
			pcall(function()
				for key, itemType in pairs(secureCall(getTypes)) do
					if type(itemType[property]) == "string" then
						local name = itemType.DisplayName or key
						Menu.itemIcons[name] = itemType[property]
						if getTypes == Game.EggTypes and #tostring(name) > 2 then
							Menu.wordIcons[name] = true
						end
					end
				end
			end)
		end
		for id, tokenName in pairs(Inventory.tokenNames) do
			Menu.itemIcons[tokenName] = "rbxassetid://" .. id
			Menu.wordIcons[tokenName] = true
		end
		addIcons(function()
			return require(ReplicatedStorage.Stickers.StickerTypes).GetTypes()
		end, "Image")
		addIcons(function()
			return require(ReplicatedStorage.Beequips.BeequipTypes).GetTypes()
		end, "Icon")
		addIcons(Game.EggTypes, "Icon")
	end
	return Menu.itemIcons and Menu.itemIcons[name] or fieldIcons[name] or planterIcons[name]
end

function plainWords(text)
	local words = {}
	for word in string.gmatch(string.lower(text), "[%w']+") do
		table.insert(words, if #word > 3 then (string.gsub(word, "s$", "")) else word)
	end
	return " " .. table.concat(words, " ") .. " "
end

function Menu.FindIcon(title)
	local text = plainWords(title)
	local found
	for _, names in ipairs({ Menu.wordIcons, fieldIcons, planterIcons }) do
		for name in pairs(names) do
			if (not found or #name > #found) and string.find(text, plainWords(name), 1, true) then
				found = name
			end
		end
	end
	if found then
		return Menu.ItemIcon(found)
	end
end

function Menu.TitleIcon(title)
	title = string.match(title, "^(.-):") or title
	local icon = Menu.ItemIcon(title)
	if icon or not Menu.itemIcons then
		return icon
	end
	if Menu.titleIcons[title] == nil then
		Menu.titleIcons[title] = Menu.FindIcon(title) or false
	end
	return Menu.titleIcons[title] or nil
end

function Menu.HasIcons(titles, getIcon)
	local count = 0
	for _, title in ipairs(titles) do
		count += if (getIcon or Menu.TitleIcon)(title) then 1 else 0
	end
	return count > 0 and count * 2 >= #titles
end

function Menu.RowIcon(item)
	if item.kind == "label" and not string.find(item.title, ": ") then
		return
	end
	local choice = item.kind == "dropdown" and type(item.value) == "string" and Menu.ItemIcon(item.value)
	return choice or webhookIcons[item.title] or Menu.TitleIcon(item.title)
end

function Menu.FieldColor(fieldName)
	local zone = workspace.FlowerZones:FindFirstChild(fieldName)
	local group = zone and zone:FindFirstChild("ColorGroup")
	return group and (group.Value == "Blue" or group.Value == "Red") and group.Value or "White"
end
