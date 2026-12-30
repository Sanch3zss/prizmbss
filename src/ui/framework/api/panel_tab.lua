function Gui.AddPanel(name, labelWidth)
	local position = Settings.hud.positions[name]
	local rows = {}
	local panel = Menu.Build(function()
		local panel = Menu.New("Frame", {
			Name = name,
			Active = true,
			Position = UDim2.new(1, position.x, 0, position.y),
			Size = UDim2.new(0, 250, 0, 40),
			Visible = false,
			ZIndex = 2,
			Parent = screenGui,
		}, { BackgroundColor3 = "plate" })
		Menu.Round(panel, 14)
		Gui.SetText(Menu.Text("", 15, "label2", "SemiBold", {
			Position = UDim2.new(0, 14, 0, 10),
			Size = Menu.Wide(14, 0, 16),
			Parent = panel,
		}), name)
		return panel
	end)
	Menu.Draggable(panel, panel, function(moved)
		return moved
	end, function()
		position.x = math.round(panel.Position.X.Offset / Menu.scale)
		position.y = math.round(panel.Position.Y.Offset / Menu.scale)
		saveConfig()
	end)

	local function addRow(index)
		local row = Menu.New("Frame", {
			Position = Pixels(0, Menu.Scaled(14), 0, Menu.Scaled(30) + (index - 1) * Menu.Scaled(22)),
			Size = Menu.Wide(14, 0, 22),
			Parent = panel,
		})
		local label = Menu.Text("", 16, "label", "Regular", {
			Size = UDim2.new(labelWidth, -5, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})
		local value = Menu.Text("", 16, "label", "SemiBold", {
			Position = UDim2.new(labelWidth, 0, 0, 0),
			Size = UDim2.new(1 - labelWidth, 0, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = row,
		})
		local icon = Menu.Icon("", 16, nil, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Parent = row })
		rows[index] = { frame = row, label = label, value = value, icon = icon }
		return rows[index]
	end

	local shownEntries

	local function update(entries)
		shownEntries = entries
		panel.Visible = entries ~= nil and #entries > 0
		if not panel.Visible then
			return
		end
		local images, count = {}, 0
		for index, entry in ipairs(entries) do
			images[index] = Menu.TitleIcon(entry.label)
			count += if images[index] then 1 else 0
		end
		local inset = if count * 2 > #entries then 22 else 0
		for index, entry in ipairs(entries) do
			local row = rows[index] or addRow(index)
			row.frame.Visible = true
			row.icon.Image = inset > 0 and images[index] or ""
			row.label.Position = UDim2.new(0, inset, 0, 0)
			row.label.Size = UDim2.new(labelWidth, -5 - inset, 1, 0)
			Gui.SetText(row.label, entry.label)
			Gui.SetText(row.value, entry.value)
			Menu.Paint(row.value, { TextColor3 = entry.color or "label" }, true)
		end
		for index = #entries + 1, #rows do
			rows[index].frame.Visible = false
		end
		panel.Size = Pixels(0, Menu.Scaled(250), 0, Menu.Scaled(40) + #entries * Menu.Scaled(22))
	end

	table.insert(Menu.resizers, function()
		Menu.Rescale(panel)
		for _, row in ipairs(rows) do
			row.frame:Destroy()
		end
		table.clear(rows)
		panel.Position = UDim2.new(1, position.x, 0, position.y)
		update(shownEntries)
	end)
	return update
end

function Gui.AddTab(tabName, image)
	local tab = { name = tabName, title = tabName, image = image, folders = {} }
	table.insert(Menu.tabs, tab)
	local row = Menu.TabRow(tab, #Menu.tabs, rail, "label")
	local plate = Menu.New("Frame", { Size = UDim2.new(1, 0, 1, 0), ZIndex = 0, Parent = row }, { BackgroundColor3 = "clear" })
	Menu.Round(plate, 10)
	Menu.Hover(row, plate, "fill2")
	row.MouseButton1Click:Connect(function()
		Menu.SelectTab(tab)
	end)
	Menu.TabRow(tab, #Menu.tabs, highlightRows, "onTint")
	rail.CanvasSize = Pixels(0, 0, 0, #Menu.tabs * Menu.Scaled(44) + 10)
	if not Menu.tab then
		Menu.tab = tab
		Menu.Render()
	end
	local list = {}

	function list.AddFolder(title)
		local folder = { title = title, tab = tab, items = {}, views = {}, visible = true }
		table.insert(tab.folders, folder)
		if not tab.main and tabName ~= "Home" and tabName ~= "Config" then
			tab.main = folder
		end
		Menu.Queue(folder)
		local list = {}
		local divided = false

		function list.AddHorizontalAlignment()
			divided = true
		end

		function list.AddLabel(text)
			local label = Instance.new("TextLabel")
			Gui.SetText(label, text)
			table.insert(Templates, label)
			local plain = not string.find(text, ": ")
			Menu.AddItem(folder, {
				kind = if divided and plain then "header" else "label",
				title = text, label = label, header = if divided then (if plain then text else "") else nil,
			})
			divided = false
			return label
		end

		function list.AddButton(text, callback)
			Menu.AddItem(folder, {
				kind = "button", title = text,
				click = function()
					if string.find(text, "^Reset") then
						Menu.Ask(text, "This cannot be undone.", "Reset", callback)
					else
						callback()
					end
				end,
			})
		end

		function list.AddSwitch(...)
			return Menu.AddSwitch(folder, ...)
		end

		function list.AddKey(...)
			return Menu.AddKey(folder, ...)
		end

		function list.AddTextBox(...)
			return Menu.AddTextBox(folder, ...)
		end

		function list.AddDropdown(...)
			return Menu.AddDropdown(folder, ...)
		end

		function list.AddSlider(...)
			return Menu.AddSlider(folder, ...)
		end

		function list.AddSegments(kind, title, choices, callback, key, settingName)
			local item = Menu.AddItem(folder, {
				kind = kind, title = title, list = choices, value = Settings[key][settingName],
				setting = Settings[key], settingName = settingName,
			})

			function item.assign(value)
				item.value = value
				Settings[key][settingName] = value
				saveConfig()
				Menu.Refresh(item)
				callback(value)
			end

			callback(item.value, true)
		end

		function list.AddModal(text, items, _, title, options)
			local modal = modals[title]
			Menu.AddItem(folder, {
				kind = "page", title = text,
				summary = function()
					local count = 0
					for _, entry in pairs(Settings[modal.section][modal.key] or {}) do
						if entry[1] then
							count += 1
						end
					end
					return if count > 0 then tostring(count) else Gui.Translate("None picked")
				end,
				build = function(page)
					Menu.ListPage(page, title, items, options)
				end,
			})
		end

		function list.AddAmuletModal(title, slot, shared)
			Menu.AddItem(folder, {
				kind = "page", title = title,
				summary = function()
					return ""
				end,
				build = function(page)
					Menu.AmuletPage(page, title, slot, shared)
				end,
			})
		end

		function list.AddBeeModal(text, key, settingName)
			Menu.AddItem(folder, {
				kind = "page", title = text,
				summary = function()
					local column, line = string.match(Settings[key][settingName] or "", "(%d+),(%d+)")
					return if column then Gui.Translate("Row") .. " " .. line .. ", " .. column else Gui.Translate("Not chosen")
				end,
				build = function(page)
					Menu.HivePage(page, Settings[key], settingName)
				end,
			})
		end

		function list.Toggle() end

		function list.Refresh() end

		function list.SetVisible(visible)
			folder.visible = visible
			for _, refresh in pairs(folder.views) do
				refresh()
			end
		end

		return list
	end

	function list.AddPriorityTree(title)
		local folder = {
			title = title or "Priority Tree",
			tab = tab,
			items = {},
			views = {},
			visible = true,
			fullCanvas = true,
			customBuild = Menu.BuildPriorityTree,
		}
		table.insert(tab.folders, folder)
		Menu.Queue(folder)
		return folder
	end

	return list
end
