function Menu.IsSelected(item, name)
	if not item.multiple then
		return item.value == name
	end
	local listed = item.value and item.value[name] or false
	return listed ~= (item.blacklist or false)
end

function Menu.Summary(item)
	if item.kind == "order" then
		return Menu.ChoiceText(item.list[1]) .. ", " .. Menu.ChoiceText(item.list[2]) .. "…"
	elseif not item.multiple then
		return if item.value then Menu.ChoiceText(item.value) else ""
	end
	local names = item.choices()
	local selected = {}
	for _, name in ipairs(names) do
		if Menu.IsSelected(item, name) then
			table.insert(selected, name)
		end
	end
	if #selected == 0 then
		return Gui.Translate("None picked")
	elseif #selected == 1 then
		return Menu.ChoiceText(selected[1])
	elseif #selected == #names then
		return Gui.Translate("All")
	end
	return #selected .. " / " .. #names
end

function Menu.ItemRow(group, item, crumb)
	local kind = item.kind
	if kind == "label" and (not string.find(item.title, ": ") or string.sub(item.title, -1) == ".") then
		local row = Menu.Row(group, Gui.Translate(item.title), { TextSize = 16, Color = "label2" })
		row.frame.Visible = item.visible
		return row
	end
	local note = item.note and string.gsub(Gui.Translate(item.note), "\n", " ")
	if crumb then
		local place = Gui.Translate(item.folder.tab.name)
		if item.folder.title ~= item.folder.tab.name then
			place ..= ", " .. Gui.Translate(item.folder.title)
		end
		note = if note then place .. "\n" .. note else place
	end
	local options = { Icon = group.icons and Menu.RowIcon(item), IconColor = webhookIcons[item.title] and "tintText", Note = note, Item = if kind ~= "label" and kind ~= "button" and kind ~= "text" then item else nil }
	if kind == "switch" then
		options.Width = 48
		options.Button = true
	elseif kind == "label" then
		options.Width = 200
		options.Shrink = true
	elseif kind == "button" then
		options.Click = item.click
		options.Color = if string.find(item.title, "^Delete") or string.find(item.title, "^Reset") then "red" else "tintText"
	elseif kind == "segments" or kind == "color" then
		options.Width = 304
		options.Stacked = true
	else
		options.Width = 236
		options.Stacked = kind == "slider"
		options.Shrink = kind ~= "slider"
	end
	local row = Menu.Row(group, Gui.Translate(item.title), options)

	local function get()
		return item.value
	end

	local refreshControl
	if kind == "switch" then
		local press
		refreshControl, press = Menu.SwitchControl(row, function()
			return item.sync()
		end, item.toggle)
		row.frame.MouseButton1Click:Connect(press)
	elseif kind == "slider" then
		refreshControl = Menu.SliderControl(row, item.minimum, item.maximum, item.step, get, item.assign)
	elseif kind == "dropdown" or kind == "order" then
		refreshControl = Menu.PickControl(row, icons.choose, function()
			return Menu.Summary(item)
		end, function(button)
			Menu.ChoicePopup(button, item)
		end)
	elseif kind == "page" then
		refreshControl = Menu.PickControl(row, icons.forward, item.summary, function()
			Menu.OpenPage(item)
		end)
	elseif kind == "key" then
		refreshControl = Menu.PickControl(row, icons.choose, item.text, item.listen)
		row.frame.Destroying:Connect(function()
			if Menu.listening == item then
				Menu.listening = nil
			end
		end)
	elseif kind == "segments" then
		refreshControl = Menu.Segments(row.controls, item.list, get, item.assign)
	elseif kind == "color" then
		refreshControl = Menu.ColorControl(row, get, item.assign)
	elseif kind == "label" then
		local value = Menu.Text("", 18, "label2", "Regular", {
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = row.controls,
		})
		refreshControl = function()
			local name, text = string.match(Gui.Translate(Gui.GetText(item.label)), "^(.-): (.+)$")
			row.label.Text = name or ""
			value.Text = text or ""
		end
		local connection = item.label:GetPropertyChangedSignal("Text"):Connect(refreshControl)
		row.frame.Destroying:Connect(function()
			connection:Disconnect()
		end)
		refreshControl()
	elseif kind == "text" then
		local box = Menu.TextBox({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 32),
			Parent = row.controls,
		})
		Menu.Paint(box, { BackgroundColor3 = "fill2", TextColor3 = "label", PlaceholderColor3 = "label2" }, true)
		Menu.Round(box, 8)
		Menu.New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = box })
		refreshControl = function()
			box.Text = item.value
		end
		refreshControl()
		box.FocusLost:Connect(function()
			item.submit(box.Text)
		end)
	end

	local function refresh(instant)
		if kind ~= "label" then
			row.label.Text = Gui.Translate(item.title)
		end
		if refreshControl then
			refreshControl(instant)
		end
		if row.icon then
			row.icon.Image = Menu.RowIcon(item) or row.icon.Image
		end
		if row.shown ~= item.visible then
			Menu.Slide(row, item.visible)
		end
	end

	row.frame.Visible = item.visible
	row.shown = item.visible
	Menu.Bind(item, row.frame, refresh)
	return row
end

function Menu.FolderGroups(page, folder)
	local named = headings[folder.title]
	local groups = {}
	local places = {}
	if named then
		for _, header in ipairs(named) do
			groups[header] = Menu.Group(page, header)
			table.insert(groups, groups[header])
		end
		for _, item in ipairs(folder.items) do
			places[item] = groups[named[item.title] or "Collect"]
		end
	else
		local group
		for _, item in ipairs(folder.items) do
			if item.header or not group then
				group = Menu.Group(page, item.header)
				table.insert(groups, group)
			end
			if item.kind ~= "header" then
				places[item] = group
			end
		end
	end
	local members = {}
	for item, group in pairs(places) do
		members[group] = members[group] or {}
		table.insert(members[group], item)
	end
	for group, items in pairs(members) do
		group.icons = Menu.HasIcons(items, Menu.RowIcon)
	end
	for _, item in ipairs(folder.items) do
		if places[item] then
			Menu.ItemRow(places[item], item)
		end
	end
	for _, group in ipairs(groups) do
		Menu.RefreshGroup(group)
	end
end

function Menu.ResetRow(page, folder)
	local group = Menu.Group(page)
	local row = Menu.Row(group, Gui.Translate("Reset section"), {
		Color = "red",
		Click = function()
			Menu.Ask("Reset this section?", "All settings here return to their defaults.", "Reset", function()
				for _, item in ipairs(folder.items) do
					if item.default ~= nil and not isSame(item.setting[item.settingName], item.default) then
						item.assign(if type(item.default) == "table" then deepCopy(item.default) else item.default)
					end
				end
			end)
		end,
	})

	local function refresh()
		local changed = false
		for _, item in ipairs(folder.items) do
			if item.default ~= nil and not isSame(item.setting[item.settingName], item.default) then
				changed = true
			end
		end
		row.frame.Visible = changed
		Menu.RefreshGroup(group)
	end

	refresh()
	Menu.Bind(folder, row.frame, refresh)
end

function Menu.FolderLinks(page, tab, header)
	local group = Menu.Group(page, header)
	for _, folder in ipairs(tab.folders) do
		if folder == tab.main then
			continue
		end
		local row = Menu.Row(group, Gui.Translate(folder.title), {
			Width = 120,
			Click = function()
				tab.folder = folder
				Menu.Render("push")
			end,
		})
		local refreshStatus = Menu.PickControl(row, icons.forward, function()
			return Menu.FolderStatus(folder)
		end)
		row.frame.Visible = folder.visible
		row.shown = folder.visible
		Menu.Bind(folder, row.frame, function()
			refreshStatus()
			if row.shown ~= folder.visible then
				Menu.Slide(row, folder.visible)
			end
		end)
	end
	Menu.RefreshGroup(group)
end

function Menu.SearchPage(page)
	local count = 0
	for _, exact in ipairs({ true, false }) do
		for _, tab in ipairs(Menu.tabs) do
			local group
			for _, folder in ipairs(tab.folders) do
				for _, item in ipairs(folder.items) do
					local matches = Gui.MatchesSearch(item.title, Menu.query)
					if not exact then
						matches = not matches and Gui.MatchesSearch(folder.title, Menu.query)
					end
					if matches and count < 60 and folder.visible and item.visible and item.kind ~= "label" and item.kind ~= "header" then
						group = group or Menu.Group(page, tab.name)
						group.icons = Menu.itemIcons ~= nil
						count += 1
						Menu.ItemRow(group, item, true)
					end
				end
			end
			if group then
				Menu.RefreshGroup(group)
			end
		end
	end
	if count == 0 then
		Menu.EmptyText(page, "Nothing found")
	end
end

function Menu.EmptyText(page, text)
	Menu.order += 1
	return Menu.Text(Gui.Translate(text), 18, "label2", "Regular", {
		LayoutOrder = Menu.order,
		Size = UDim2.new(1, 0, 0, 52),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = page,
	})
end
