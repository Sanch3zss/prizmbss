Buffs = {}
Prizm.Buffs = Buffs
fieldByIcon = {
	["2908769047"] = "Dandelion Field",
	["2908769405"] = "Sunflower Field",
	["2908769124"] = "Mushroom Field",
	["2908768973"] = "Clover Field",
	["2908768899"] = "Blue Flower Field",
	["2908768829"] = "Bamboo Field",
	["2908769301"] = "Spider Field",
	["2908769330"] = "Strawberry Field",
	["2908769153"] = "Pineapple Patch",
	["2908769372"] = "Stump Field",
	["2908768937"] = "Cactus Field",
	["2908769220"] = "Pumpkin Patch",
	["2908769190"] = "Pine Tree Forest",
	["2908818982"] = "Rose Field",
	["2908769086"] = "Mountain Top Field",
	["2908769010"] = "Coconut Field",
	["3835712489"] = "Pepper Patch",
}
list = {}
for _, child in ipairs(LocalPlayer.PlayerGui.ScreenGui:GetChildren()) do
	if child.Name == "TileGrid" then
		table.insert(list, child)
	end
end
table.sort(list, function(left, right)
	return left.AbsolutePosition.Y < right.AbsolutePosition.Y
end)
State.boostsgrid = list[1]
State.passivesgrid = list[3] or list[2]
Buffs.Materials = {}
Buffs.Fields = {}
Buffs.Nectar = {}
Buffs.Graph = {}
Buffs.Winds = {}
graphIcons = {
	["1442863423"] = "blueboost", ["1442859163"] = "redboost", ["65867881"] = "haste", ["1629649299"] = "focus",
	["1442725244"] = "bombcombo", ["8083447646"] = "balloonaura", ["2000457501"] = "inspire",
	["2499514197"] = "honeymark", ["2499540966"] = "pollenmark", ["6077288982"] = "festivemark",
	["253828517"] = "melody", ["3080919019"] = "jbshare", ["5101691186"] = "guiding", ["247421299"] = "clock",
	["7052520309"] = "tideblessing", ["4866023853"] = "mondo", ["8173559749"] = "precisemark",
}
materialIcons = {
	["3835877932"] = "TropicalDrink",
	["2495936060"] = "BlueExtract",
	["2495935291"] = "RedExtract",
	["2314214749"] = "Stinger",
	["2584584968"] = "Enzymes",
	["2504978518"] = "Glue",
	["2545746569"] = "Oil",
}
nectarIcons = {
	["8137322789"] = "Comforting",
	["8137317537"] = "Motivating",
	["8137320184"] = "Satisfying",
	["8137318809"] = "Refreshing",
	["8137321630"] = "Invigorating",
}
bearIcons = { "1472425802", "1472580249", "1472532912", "1472491940", "1837410537", "2032949183", "1489734171" }
buffIcons = {
	["5144723635"] = { name = "BubbleBloat", value = "Bar", graph = "bloat" },
	["5101328809"] = { name = "Pop Star Aura", graph = "popstar" },
	["5101329167"] = { name = "Scorching Star Aura", value = "Text", graph = "scorchingstar" },
	["5101329457"] = { name = "Gummy Star Aura", graph = "gummystar" },
	["1472256444"] = { name = "BabyLove", graph = "babylove" },
	["8172818074"] = { name = "Precision", value = "Both", graph = "precision" },
	["15460474729"] = { name = "PuffBlessing", value = "Both" },
	["6299503651"] = { name = "NymphBlessing", value = "Both" },
	["8083443467"] = { name = "Balloon", value = "Both", graph = "blessing" },
	["6077286858"] = { name = "ReindeerFetch", value = "Both", graph = "reindeerfetch" },
	["247422112"] = { name = "PolarBear", value = "Text" },
	["3809516302"] = { name = "Cloud", value = "Bar" },
	["3582501342"] = { name = "Cloud", value = "Bar" },
	["15943639398"] = { name = "Sticker Stacker" },
	["1838129169"] = { name = "UnlimitedGumdrops" },
	["2652424740"] = { name = "FestiveBlessing" },
	["2060626811"] = { name = "AntChallenge" },
	["6087969886"] = { name = "CoolBreeze" },
}
for _, icon in ipairs(bearIcons) do
	buffIcons[icon] = { name = "Bear", graph = "bear" }
end

local function isCloseColor(a, b)
	return math.abs(a.R - b.R) < 0.03 and math.abs(a.G - b.G) < 0.03 and math.abs(a.B - b.B) < 0.03
end

function updateBuff(child, active)
	if not child:FindFirstChild("BG") or not child.BG:FindFirstChild("Icon") then
		return
	end
	local label = child.BG.Text
	local bar = child.BG.Bar
	local image = child.BG.Icon.Image
	local icon = string.match(image, "%d+")
	local buff = buffIcons[icon]
	if icon == "7052520309" and string.find(label.Text, "%", 1, true) then
		buff = { name = "Tidal Surge" }
	elseif icon == "4097473201" and string.find(label.Text, ".", 1, true) then
		buff = { name = "Flame", value = "Bar", graph = "flameheat" }
	end
	if buff then
		local value = true
		if buff.value == "Text" then
			value = label
		elseif buff.value == "Bar" then
			value = bar
		elseif buff.value == "Both" then
			value = { Text = label, Percent = bar }
		end
		Buffs[buff.name] = active and value or nil
		if buff.graph then
			Buffs.Graph[buff.graph] = active and label or nil
		end
	elseif graphIcons[icon] then
		Buffs.Graph[graphIcons[icon]] = active and label or nil
	elseif materialIcons[icon] then
		Buffs.Materials[materialIcons[icon]] = active and true or nil
	elseif nectarIcons[icon] then
		Buffs.Nectar[nectarIcons[icon]] = active and bar or nil
	elseif icon and fieldByIcon[icon] then
		local fieldName = fieldByIcon[icon]
		if isCloseColor(bar.BackgroundColor3, Color3.fromRGB(255, 228, 81)) then
			Buffs.Fields[fieldName] = active and { Text = label, Percent = bar } or nil
		elseif isCloseColor(bar.BackgroundColor3, Color3.fromRGB(231, 248, 255)) then
			local amount = string.gsub(label.Text, "x", "")
			Buffs.Winds[fieldName] = active and (tonumber(amount) or 1) or nil
		end
	end
end

local function watchTile(child)
	updateBuff(child, true)
	local bg = child:FindFirstChild("BG")
	if not bg then
		return
	end
	local iconObj = bg:FindFirstChild("Icon")
	local barObj = bg:FindFirstChild("Bar")
	if iconObj then
		iconObj:GetPropertyChangedSignal("Image"):Connect(function()
			if child.Parent == State.boostsgrid then
				updateBuff(child, true)
			end
		end)
	end
	if barObj then
		barObj:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			if child.Parent == State.boostsgrid then
				updateBuff(child, true)
			end
		end)
	end
end

Connections:Add("boosts", State.boostsgrid.ChildAdded:Connect(function(child)
	watchTile(child)
end))
Connections:Add("boosts2", State.boostsgrid.ChildRemoved:Connect(function(child)
	updateBuff(child, false)
end))
for _, child in ipairs(State.boostsgrid:GetChildren()) do
	watchTile(child)
end
