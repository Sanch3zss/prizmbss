function Menu.RefreshGroup(group)
	local first, last
	for index, row in ipairs(group.rows) do
		row.frame.LayoutOrder = index
		if row.frame.Visible then
			row.separator.Visible = first ~= nil
			first = first or row
			last = row
		end
	end
	for _, row in ipairs(group.rows) do
		if row.corners then
			row.corners[1].CornerRadius = UDim.new(0, if row == first then 12 else 0)
			row.corners[2].CornerRadius = UDim.new(0, if row == last then 12 else 0)
		end
	end
	group.block.Visible = first ~= nil
end

function Menu.Slide(row, visible, finished)
	local frame = row.frame
	local change = {}
	row.shown = visible
	row.change = change
	local height = if frame.Visible then frame.AbsoluteSize.Y else 0
	frame.Visible = true
	frame.AutomaticSize = Enum.AutomaticSize.None
	frame.ClipsDescendants = true
	Menu.Animate(frame, { Size = Pixels(1, 0, 0, height) }, 0, true)
	Menu.Animate(frame, { Size = if visible then row.size else Pixels(1, 0, 0, 0) }, 0.32)
	Menu.Fade(frame, visible, if visible then 0.32 else 0.16, nil, height > 0, true)
	Menu.RefreshGroup(row.group)
	Menu.After(0.32, function()
		if row.change ~= change or not frame.Parent then
			return
		end
		frame.Visible = visible
		Menu.Animate(frame, { Size = row.size }, 0, true)
		frame.AutomaticSize = Enum.AutomaticSize.Y
		frame.ClipsDescendants = false
		if finished then
			finished()
		end
		Menu.RefreshGroup(row.group)
	end)
end

function Menu.Group(page, header)
	Menu.order += 1
	local block = Menu.New("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = Menu.order,
		Size = UDim2.new(1, 0, 0, 0),
		Parent = page,
	})
	if header then
		Menu.Text(Gui.Translate(header), 16, "label2", "Regular", {
			Position = UDim2.new(0, 16, 0, 0),
			Size = Menu.Wide(16, 0, 18),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = block,
		})
	end
	local frame = Menu.New("Frame", {
		Name = "Group",
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0, 0, 0, if header then 24 else 0),
		Size = UDim2.new(1, 0, 0, 0),
		Parent = block,
	}, { BackgroundColor3 = "group" })
	Menu.Round(frame, 12)
	Menu.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = frame })
	return { block = block, frame = frame, rows = {} }
end

function Menu.Row(group, title, options)
	options = options or {}
	local stacked = options.Stacked and Menu.tight
	local width = if stacked then 0 else math.min(options.Width or 0, if Menu.tight and options.Shrink then 170 else 1000)
	local left = if options.Icon or group.icons and not options.TextSize then 52 else 16
	local frame = Menu.New(if options.Click or options.Button then "TextButton" else "Frame", {
		Name = "Row",
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, if stacked then 84 else 44),
		Parent = group.frame,
	})
	local separator = Menu.New("Frame", {
		Position = UDim2.new(0, left, 0, 0),
		Size = UDim2.new(1, -left, 0, 1),
		Parent = frame,
	}, { BackgroundColor3 = "separator" })
	local corners
	if options.Click then
		corners = {}
		for edge = 0, 1 do
			local clip = Menu.New("Frame", {
				AnchorPoint = Vector2.new(0, edge),
				ClipsDescendants = true,
				Position = UDim2.new(0, 0, edge, 0),
				Size = UDim2.new(1, 0, 0, 12),
				ZIndex = 0,
				Parent = frame,
			})
			local plate = Menu.New("Frame", {
				AnchorPoint = Vector2.new(0, edge),
				Position = UDim2.new(0, 0, edge, 0),
				Size = UDim2.new(1, 0, 0, 24),
				Parent = clip,
			}, { BackgroundColor3 = "clear" })
			corners[edge + 1] = Menu.Round(plate, 0)
			Menu.Hover(frame, plate, "fill2")
		end
		local middle = Menu.New("Frame", {
			Position = UDim2.new(0, 0, 0, 12),
			Size = Pixels(1, 0, 1, -2 * Menu.Scaled(12)),
			ZIndex = 0,
			Parent = frame,
		}, { BackgroundColor3 = "clear" })
		Menu.Hover(frame, middle, "fill2")
		frame.MouseButton1Click:Connect(options.Click)
	end
	local icon = options.Icon and Menu.Icon(options.Icon, if options.IconColor then 20 else 24, options.IconColor, {
		Position = UDim2.new(0, 28, 0.5, 0),
		Parent = frame,
	})
	local holder = Menu.New("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0, left, 0, 0),
		Size = Pixels(1, -Menu.Scaled(left) - Menu.Scaled(16) - (if width > 0 then Menu.Scaled(width) + Menu.Scaled(16) else 0), 0, Menu.Scaled(44)),
		Parent = frame,
	})
	Menu.New("UIPadding", { PaddingTop = UDim.new(0, 11), PaddingBottom = UDim.new(0, 11), Parent = holder })
	Menu.New("UIListLayout", {
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Parent = holder,
	})
	local label = Menu.Text(title, options.TextSize or 18, options.Color or "label", "Regular", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, if options.Item then -26 else 0, 0, 20),
		TextWrapped = true,
		Parent = holder,
	})
	local note
	if options.Note then
		note = Menu.Text(options.Note, 16, "label2", "Regular", {
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 18),
			TextWrapped = true,
			Parent = holder,
		})
	end
	local controls = Menu.New("Frame", {
		AnchorPoint = Vector2.new(1, if stacked then 1 else 0.5),
		Position = UDim2.new(1, -16, if stacked then 1 else 0.5, if stacked then -10 else 0),
		Size = if stacked then Menu.Wide(16, 0, 32) else UDim2.new(0, width, 0, 32),
		Parent = frame,
	})
	local row = { group = group, frame = frame, separator = separator, label = label, note = note, controls = controls, corners = corners, icon = icon, size = frame.Size }
	table.insert(group.rows, options.Index or #group.rows + 1, row)
	if options.Item then
		Menu.StarButton(row, options.Item)
	end
	return row
end
