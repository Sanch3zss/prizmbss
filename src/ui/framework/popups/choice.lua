function Menu.ChoicePopup(button, item)
	local rowHeight = Menu.Scaled(if touch then 44 else 34)
	if item.kind == "order" then
		Menu.OrderPopup(button, item, rowHeight)
		return
	end
	local names = item.choices()
	local header = 0
	local searchTop, colorTop, allTop
	if #names > 9 then
		searchTop = 8
		header = 46
		if item.field then
			colorTop = header
			header += 38
		end
	end
	if item.multiple then
		allTop = header + 2
		header += 30
	end
	Menu.Popup(button, Menu.Scaled(header) + math.max(#names, 1) * rowHeight + Menu.Scaled(10), function(frame)
		local query, color = "", "All"
		local list
		local rows = {}

		local function shownNames()
			local shown = {}
			for _, name in ipairs(names) do
				local matches = Gui.MatchesSearch(name, query) or name == "None" and Gui.MatchesSearch("Not chosen", query)
				if matches and (color == "All" or name ~= "None" and Menu.FieldColor(name) == color) then
					table.insert(shown, name)
				end
			end
			return shown
		end

		local function place(instant)
			names = item.choices()
			for index, name in ipairs(shownNames()) do
				local row, rank = rows[name], table.find(item.order, name)
				row.number.Text = if rank then tostring(rank) else ""
				row.grip.Visible = rank ~= nil
				Menu.Animate(row.frame, { Position = Pixels(0, Menu.Scaled(5), 0, Menu.Scaled(5) + (index - 1) * rowHeight) }, 0.24, instant)
			end
		end

		local function addOrder(row, name)
			local state = { frame = row, dragged = false }
			rows[name] = state
			state.number = Menu.Text("", 15, "tintText", "SemiBold", {
				Size = UDim2.new(0, 33, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Center,
				Parent = row,
			})
			state.grip = Menu.New("TextButton", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.new(0, 34, 1, 0),
				Parent = row,
			})
			Menu.Icon(icons.grip, 16, "label2", { Position = UDim2.new(1, -16, 0.5, 0), Parent = state.grip })
			row.InputBegan:Connect(function(input)
				if isPress(input) then
					state.dragged = false
				end
			end)

			local function moved(index)
				state.dragged = true
				local current = table.find(item.order, name)
				local shown = {}
				for _, other in ipairs(shownNames()) do
					if table.find(item.order, other) then
						table.insert(shown, other)
					end
				end
				local target = table.find(item.order, shown[math.clamp(index, 1, math.max(#shown, 1))])
				if current and target ~= current then
					table.remove(item.order, current)
					table.insert(item.order, target, name)
					place()
					item.reorder()
				end
			end

			Menu.DragRow(state.grip, list, rowHeight, moved)
			if not touch then
				Menu.DragRow(row, list, rowHeight, moved)
			end
		end

		local function draw(position)
			if list then
				list:Destroy()
			end
			table.clear(rows)
			names = item.choices()
			local shown = shownNames()
			list = Menu.PopupList(frame, header, rowHeight, #shown)
			for index, name in ipairs(shown) do
				local row, check = Menu.PopupRow(list, index, rowHeight, Menu.ChoiceText(name), item.order and 60)
				check.Visible = not item.order and Menu.IsSelected(item, name)
				local icon = if item.field then fieldIcons[name] elseif item.planter then planterIcons[name] else Menu.TitleIcon(name)
				if icon then
					Menu.Icon(icon, 22, nil, { Position = UDim2.new(1, if item.order then -44 else -19, 0.5, 0), Parent = row })
				end
				if item.order then
					addOrder(row, name)
				end
				row.MouseButton1Click:Connect(function()
					if item.order and rows[name].dragged then
						return
					end
					if not item.multiple then
						Menu.ClosePopup()
						item.choose(name)
						return
					end
					local value = table.clone(item.value or {})
					value[name] = if value[name] then nil else true
					item.assign(value)
					if item.order then
						place()
						return
					end
					check.Visible = Menu.IsSelected(item, name)
				end)
				if not item.multiple and check.Visible and not position then
					position = (index - 1) * rowHeight - 90
				end
			end
			if item.order then
				place(true)
			end
			if #shown == 0 then
				Menu.EmptyText(list, "Nothing found")
			end
			list.CanvasPosition = Vector2.new(0, math.max(position or 0, 0))
		end

		if searchTop then
			local box = Menu.SearchBox(frame, 32)
			box.Parent.Position = UDim2.new(0, 8, 0, searchTop)
			box.Parent.Size = Menu.Wide(8, 0, 32)
			box:GetPropertyChangedSignal("Text"):Connect(function()
				query = box.Text
				draw(0)
			end)
		end
		if colorTop then
			local holder = Menu.New("Frame", { Position = UDim2.new(0, 8, 0, colorTop), Size = Menu.Wide(8, 0, 32), Parent = frame })
			Menu.Segments(holder, { "All", "Blue", "Red", "White" }, function()
				return color
			end, function(choice)
				color = choice
				draw(0)
			end)
		end
		if allTop then
			for index, title in ipairs({ "Select all", "Clear" }) do
				local allButton = Menu.New("TextButton", {
					Position = UDim2.new(if index == 1 then 0 else 0.6, if index == 1 then 14 else -14, 0, allTop),
					Size = UDim2.new(if index == 1 then 0.6 else 0.4, 0, 0, 26),
					Parent = frame,
				})
				Menu.Text(Gui.Translate(title), 17, "tintText", "Regular", {
					TextXAlignment = if index == 1 then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right,
					Parent = allButton,
				})
				allButton.MouseButton1Click:Connect(function()
					local value = table.clone(item.value or {})
					for _, name in ipairs(shownNames()) do
						value[name] = if (index == 1) ~= (item.blacklist or false) then true else nil
					end
					item.assign(value)
					draw(list.CanvasPosition.Y)
				end)
			end
		end
		if header > 0 then
			Menu.New("Frame", { Position = UDim2.new(0, 0, 0, header - 1), Size = UDim2.new(1, 0, 0, 1), Parent = frame }, { BackgroundColor3 = "separator" })
		end
		draw()
	end)
end
