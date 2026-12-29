function Menu.OptionRow(group, option, index, get, set)
	local title = Gui.Translate(option.title)
	if option.names then
		local pick = {
			multiple = true, blacklist = true, value = get(), views = {},
			choices = function()
				return option.names
			end,
		}
		local row = Menu.Row(group, title, { Width = 236, Shrink = true, Index = index })
		local refresh = Menu.PickControl(row, icons.choose, function()
			return Menu.Summary(pick)
		end, function(button)
			Menu.ChoicePopup(button, pick)
		end)
		pick.assign = function(value)
			pick.value = value
			set(value)
			refresh()
		end
		return row
	elseif option.maximum then
		local row = Menu.Row(group, title, { Width = 236, Stacked = true, Index = index })
		Menu.SliderControl(row, option.minimum, option.maximum, option.step or 1, get, set)
		return row
	end
	local row = Menu.Row(group, title, { Width = 48, Index = index })
	Menu.SwitchControl(row, get, function()
		set(not get())
	end)
	return row
end

function Menu.ListPage(page, title, list, descriptions)
	local modal = modals[title]
	local section = Settings[modal.section]
	section[modal.key] = section[modal.key] or {}
	local entries = section[modal.key]
	local rows = {}
	local box
	if #list > 9 then
		box = Menu.SearchBox(page, 36)
		box.Parent.LayoutOrder = 0
	end
	local group = Menu.Group(page)
	local function titleOf(name)
		return if descriptions and descriptions[name] then descriptions[name][1] else name
	end

	group.icons = Menu.HasIcons(list, function(name)
		return Menu.TitleIcon(titleOf(name))
	end)
	for _, name in ipairs(list) do
		local description = descriptions and descriptions[name]
		local expanded
		local row

		local function getEntry()
			if not entries[name] then
				entries[name] = modal.create(name, description)
			end
			return entries[name]
		end

		local function toggleOptions()
			if expanded then
				for _, optionRow in ipairs(expanded) do
					Menu.Slide(optionRow, false, function()
						table.remove(group.rows, table.find(group.rows, optionRow))
						optionRow.frame:Destroy()
					end)
				end
				expanded = nil
			else
				expanded = {}
				local index = table.find(group.rows, row)
				for offset, option in ipairs(modal.options(name, description)) do
					local optionRow = Menu.OptionRow(group, option, index + offset, function()
						local entry = entries[name] or modal.create(name, description)
						return entry[option.index]
					end, function(value)
						getEntry()[option.index] = value
						saveConfig()
					end)
					optionRow.separator.Position = UDim2.new(0, 32, 0, 0)
					optionRow.separator.Size = UDim2.new(1, -32, 0, 1)
					table.insert(expanded, optionRow)
					optionRow.frame.Visible = false
					Menu.Slide(optionRow, true)
				end
			end
			Menu.Fade(row.arrow, false, 0.1)
			Menu.After(0.1, function()
				row.arrow.Image = if expanded then icons.down else icons.forward
				Menu.Fade(row.arrow, true, 0.2)
			end)
			Menu.RefreshGroup(group)
		end

		row = Menu.Row(group, Gui.Translate(titleOf(name)), {
			Width = 78,
			Icon = group.icons and Menu.TitleIcon(titleOf(name)),
			Click = toggleOptions,
		})
		row.arrow = Menu.Icon(icons.forward, 16, "label3", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Parent = row.controls,
		})
		Menu.SwitchControl(row, function()
			return entries[name] and entries[name][1]
		end, function()
			local entry = getEntry()
			entry[1] = not entry[1]
			saveConfig()
			if entry[1] ~= (expanded ~= nil) then
				toggleOptions()
			end
		end)
		rows[name] = { row = row, getExpanded = function()
			return expanded or {}
		end }
	end
	Menu.RefreshGroup(group)
	if box then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			for name, entry in pairs(rows) do
				local description = descriptions and descriptions[name]
				local visible = Gui.MatchesSearch(if description then description[1] else name, box.Text)
				entry.row.frame.Visible = visible
				for _, optionRow in ipairs(entry.getExpanded()) do
					optionRow.frame.Visible = visible
				end
			end
			Menu.RefreshGroup(group)
		end)
	end
end
