function Inventory.GetName(inventory, itemName)
	if not inventory.names then
		local eggTypes = secureCall(Game.EggTypes)
		inventory.names = {}
		for key, eggType in pairs(eggTypes) do
			inventory.names[key] = eggType.DisplayName
		end
	end
	return inventory.names[itemName]
end

Inventory.itemTokens = {
	"Honey", "Treat", "Sunflower Seed", "Strawberry", "Blueberry", "Pineapple", "Coconut", "Bitterberry", "Neonberry",
	"Gumdrops", "Royal Jelly", "Star Jelly", "Star Treat", "Ticket", "Stinger", "Magic Bean", "Moon Charm", "Honeysuckle",
	"Micro-Converter", "Enzymes", "Oil", "Glue", "Glitter", "Red Extract", "Blue Extract", "Tropical Drink", "Purple Potion",
	"Field Dice", "Jelly Beans", "Snowflake", "Gingerbread Bear", "Ant Pass", "Robo Pass", "Silver Egg", "Gold Egg",
	"Diamond Egg", "Star Egg", "Mythic Egg", "Stickers & Beequips", "Other Items",
}
Inventory.abilityTokens = {
	"Baby Love", "Beamstorm", "Bear Morph", "Blue Boost", "Cog", "Festive Gift", "Festive Mark", "Fetch", "Flame Fuel", "Focus", "Fuzz Bombs", "Glitch",
	"Glob", "Gummy Storm", "Haste", "Honey Mark", "Impale", "Inferno", "Inflate Balloon", "Inspire", "Map Corruption",
	"Mark Surge", "Melody", "Mind Hack", "Pollen Bomb", "Pollen Haze", "Pollen Mark", "Pulse", "Puppy Love", "Rage", "Rain Call",
	"Red Boost", "Scratch", "Smile Token", "Snowglobe Shake", "Summon Frog", "Surprise Party", "Tabby Love", "Target Practice",
	"Token Link", "Tornado", "Triangulate", "White Boost",
}
Inventory.tokenNames = {
	["1442863423"] = "Blue Boost", ["1442859163"] = "Red Boost", ["65867881"] = "Haste", ["1629649299"] = "Focus",
	["1472256444"] = "Baby Love", ["253828517"] = "Melody", ["8083436978"] = "Inflate Balloon", ["8083943936"] = "Surprise Party",
	["4889322534"] = "Fuzz Bombs", ["4889470194"] = "Pollen Haze", ["8173559749"] = "Target Practice", ["4519549299"] = "Inferno",
	["4528208186"] = "Flame Fuel", ["4528414666"] = "Summon Frog", ["4519523935"] = "Triangulate", ["2499540966"] = "Pollen Mark",
	["2499514197"] = "Honey Mark", ["4528379338"] = "Mark Surge", ["1874564120"] = "Festive Gift", ["3582519526"] = "Tornado",
	["2000457501"] = "Inspire", ["1472425802"] = "Bear Morph", ["1472580249"] = "Bear Morph", ["1472532912"] = "Bear Morph",
	["1472491940"] = "Bear Morph", ["1837410537"] = "Bear Morph", ["2032949183"] = "Bear Morph", ["1489734171"] = "Bear Morph",
	["1472135114"] = "Honey", ["2028574353"] = "Treat", ["1629547638"] = "Token Link", ["5877939956"] = "Smile Token",
	["1442700745"] = "Rage", ["1753904608"] = "Tabby Love",
}

Inventory.tokenTries = setmetatable({}, { __mode = "k" })

function Inventory.LoadTokenIcons()
	for _, child in ipairs(ReplicatedStorage.Buffs:GetChildren()) do
		local buffName = string.match(child.Name, "^(.+) Icon$")
		local name = if buffName and string.find(buffName, "Bear Morph") then "Bear Morph" else buffName
		local id = child:IsA("Decal") and table.find(Inventory.abilityTokens, name) and string.match(child.Texture, "%d+")
		if id and not Inventory.tokenNames[id] then
			Inventory.tokenNames[id] = name
		end
	end
	for _, collectible in ipairs(ReplicatedStorage.Collectibles:GetChildren()) do
		local name = collectible.Name == "PollenBomb" and "Pollen Bomb" or collectible.Name
		if table.find(Inventory.abilityTokens, name) then
			for _, child in ipairs(collectible:GetChildren()) do
				local id = child:IsA("Decal") and string.match(child.Texture, "%d+")
				if id and not Inventory.tokenNames[id] then
					Inventory.tokenNames[id] = name
				end
			end
		end
	end
end

function Inventory.GetIgnoredName(token)
	local ignored = Settings.autofarm.ignoredtokens
	if not ignored then
		return
	end
	if not fieldAt(token.Position) then
		return
	end
	local isEvent = token.Name == true
	local id = string.match(isEvent and token.Icon or token.FrontDecal.Texture, "%d+")
	local name = Inventory.tokenNames[id] or State.looticons and State.looticons[id]
	if isEvent and token.Rainbow or not isEvent and token:FindFirstChild("Spots") then
		name = "Stickers & Beequips"
	elseif name and not Inventory.tokenNames[id] and not table.find(Inventory.itemTokens, name) then
		name = "Other Items"
	end
	return ignored[name] and name
end

function Inventory.IsCollected(token)
	if token.Name == true then
		return token.Collected
	end
	return not token.Parent or token.CFrame.UpVector.Y < 0.9
end

function Inventory.PassToken(token)
	for _, group in ipairs({ "tokenlink", "tokens" }) do
		local spawnedAt = Objects[group][token]
		if spawnedAt then
			Objects[group][token] = nil
			Objects.passedtokens[token] = true
			task.delay(0.6, function()
				if not Objects or not Objects.passedtokens[token] then
					return
				end
				Objects.passedtokens[token] = nil
				if Inventory.IsCollected(token) then
					return
				end
				local tries = (Inventory.tokenTries[token] or 0) + 1
				Inventory.tokenTries[token] = tries
				if tries < 4 then
					Objects[group][token] = spawnedAt
				elseif tries < 7 and token.Name ~= true then
					task.delay(4, function()
						if Objects and not Inventory.IsCollected(token) then
							Objects[group][token] = spawnedAt
						end
					end)
				end
			end)
		end
	end
end

function Inventory.IsDrop(token)
	local isEvent = token.Name == true
	if isEvent and token.Rainbow or not isEvent and token:FindFirstChild("Spots") then
		return true
	end
	local id = string.match(isEvent and token.Icon or token.FrontDecal.Texture, "%d+")
	local name = State.looticons and State.looticons[id]
	return name ~= nil and name ~= "Honey"
end
