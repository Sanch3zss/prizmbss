function Inventory.LoadLootIcons()
	local icons = { ["1472135114"] = "Honey" }
	State.looticons = icons

	local function addIcon(icon, itemName)
		local id = type(icon) == "string" and string.match(icon, "%d+")
		if id and not table.find(Settings.sprouts.priority, icons[id]) then
			icons[id] = itemName
		end
	end

	local function addIcons(getTypes, property, groupName)
		pcall(function()
			for _, itemType in pairs(secureCall(getTypes)) do
				addIcon(itemType[property], groupName or itemType.DisplayName or "Other Items")
			end
		end)
	end

	addIcons(Game.EggTypes, "Icon")
	addIcons(Game.EggTypes, "ProportionateIcon")
	addIcons(function()
		return require(ReplicatedStorage.Beequips.BeequipTypes).GetTypes()
	end, "Icon", "Stickers & Beequips")
	addIcons(function()
		return require(ReplicatedStorage.Stickers.StickerTypes).GetTypes()
	end, "Image", "Stickers & Beequips")
end

function Inventory.TrackLoot(icon, position)
	if State.looticons and State.looticons[string.match(icon, "%d+")] then
		State.lastloot = { time = os.clock(), position = position }
	end
end

function Inventory.GetReceived(totals, itemType)
	local sources = totals.EggsBySource and totals.EggsBySource[itemType]
	return (totals.EggsReceived[itemType] or 0) - (sources and sources["Blender Refund"] or 0)
end
