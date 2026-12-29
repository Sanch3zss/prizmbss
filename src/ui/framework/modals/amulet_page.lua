function modKind(text, kind)
	if string.find(text, "+Passive:") then
		return "+Passive:"
	elseif string.find(text, "-%d*%%") then
		return "-%"
	elseif string.find(text, "%%") then
		return "+%"
	end
	return if kind ~= "Mul" then "+" else "x"
end

function Menu.AmuletPage(page, title, slot, shared)
	local amulets = Settings.amulet
	amulets[slot .. "4"] = amulets[slot .. "4"] or {}
	amulets[slot .. "3"] = amulets[slot .. "3"] or "Bronze"
	if not State.amulets then
		State.amulets = HttpService:JSONDecode(fetchAsset("amulets.json"))
		if page ~= Menu.page then
			return
		end
	end
	local blocks = {}

	local function addModRows(group, entries, mod, chance, optional)
		local text = modKind(mod.Desc, mod.Op) .. " " .. string.match(mod.Desc, "%s(.+)")
		local minimum, maximum = mod.Value[1], mod.Value[2] or mod.Value[1]
		local passive = string.find(text, "Passive") ~= nil
		local optionRows = {}

		local function getEntry()
			if not entries[text] then
				entries[text] = { false, false, if passive then nil else minimum }
			end
			return entries[text]
		end

		local function refreshRows()
			for _, row in ipairs(optionRows) do
				row.frame.Visible = entries[text] ~= nil and entries[text][1] == true
			end
			Menu.RefreshGroup(group)
		end

		local row = Menu.Row(group, Gui.Translate(text), {
			Width = 48,
			Note = if chance then Gui.Translate("Chance: " .. chance .. "%") else nil,
		})
		Menu.SwitchControl(row, function()
			return entries[text] and entries[text][1]
		end, function()
			local entry = getEntry()
			entry[1] = not entry[1]
			saveConfig()
			refreshRows()
		end)
		if optional then
			table.insert(optionRows, Menu.OptionRow(group, { title = "Required" }, nil, function()
				return entries[text] and entries[text][2]
			end, function(value)
				getEntry()[2] = value
				saveConfig()
			end))
		end
		if not passive then
			local step = mod.Resolution or 0.01
			table.insert(optionRows, Menu.OptionRow(group, {
				title = "Minimum", minimum = minimum, maximum = maximum, step = step,
			}, nil, function()
				return entries[text] and entries[text][3] or minimum
			end, function(value)
				getEntry()[3] = value
				saveConfig()
			end))
		end
		refreshRows()
	end

	local function chanceOf(mod)
		return mod.Chance and mod.Chance ~= 1 and math.floor(mod.Chance * 1000) / 10 or nil
	end

	local function showAmulet()
		for _, block in ipairs(blocks) do
			block:Destroy()
		end
		blocks = {}
		local selected = amulets[slot .. "4"]
		for index, pool in ipairs(State.amulets[if shared then title else amulets[slot .. "3"] .. " " .. title] or {}) do
			local entries = selected["P" .. index] or {}
			selected["P" .. index] = entries
			local several = pool.Pool and pool.Select > 1
			local group = Menu.Group(page, "Pool " .. index .. if several then ": " .. pool.Select .. " Mod(s)" else "")
			table.insert(blocks, group.block)
			for _, mod in ipairs(pool.Pool or { pool }) do
				local chance = chanceOf(mod) or pool.Pool and chanceOf(pool)
				addModRows(group, entries, mod, chance, several or chance ~= nil)
			end
		end
	end

	if not shared then
		local kinds = { "Bronze", "Silver", "Gold", "Diamond" }
		if title ~= "Stick Bug Amulet" then
			table.insert(kinds, "Supreme")
		end
		local holder = Menu.New("Frame", { Size = UDim2.new(1, 0, 0, 32), Parent = page })
		Menu.Segments(holder, kinds, function()
			return amulets[slot .. "3"]
		end, function(kind)
			amulets[slot .. "4"] = {}
			amulets[slot .. "3"] = kind
			saveConfig()
			showAmulet()
		end)
	end
	showAmulet()
end
