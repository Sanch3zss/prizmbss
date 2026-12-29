function Menu.OrderPopup(button, item, rowHeight)
	local names = item.list
	Menu.Popup(button, Menu.Scaled(34) + #names * rowHeight + Menu.Scaled(10), function(frame)
		Menu.Text(Gui.Translate("Drag to change the order"), 15, "label2", "Regular", {
			Position = UDim2.new(0, 14, 0, 0),
			Size = Menu.Wide(14, 0, 33),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = frame,
		})
		Menu.New("Frame", { Position = UDim2.new(0, 0, 0, 33), Size = UDim2.new(1, 0, 0, 1), Parent = frame }, { BackgroundColor3 = "separator" })
		local list = Menu.PopupList(frame, 34, rowHeight, #names)
		local rows = {}

		local function place(instant)
			for index, name in ipairs(names) do
				rows[name].number.Text = tostring(index)
				Menu.Animate(rows[name].frame, { Position = Pixels(0, Menu.Scaled(5), 0, Menu.Scaled(5) + (index - 1) * rowHeight) }, 0.24, instant)
			end
		end

		for index, name in ipairs(names) do
			local row, check = Menu.PopupRow(list, index, rowHeight, Menu.ChoiceText(name))
			check:Destroy()
			local number = Menu.Text("", 15, "label2", "Regular", {
				Size = UDim2.new(0, 24, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = row,
			})
			Menu.Icon(icons.grip, 16, "label3", { Position = UDim2.new(1, -16, 0.5, 0), Parent = row })
			local icon = Menu.ItemIcon(name)
			if icon then
				Menu.Icon(icon, 22, nil, { Position = UDim2.new(1, -44, 0.5, 0), Parent = row })
			end
			rows[name] = { frame = row, number = number }
			row.InputBegan:Connect(function(input)
				if not isPress(input) then
					return
				end
				list.ScrollingEnabled = false
				Menu.Drag(input, function(position)
					local y = position.Y - list.AbsolutePosition.Y
					if y < 20 then
						list.CanvasPosition -= Vector2.new(0, 10)
					elseif y > list.AbsoluteSize.Y - 20 then
						list.CanvasPosition += Vector2.new(0, 10)
					end
					local target = math.clamp(math.ceil((y + list.CanvasPosition.Y - 5) / rowHeight), 1, #names)
					local current = table.find(names, name)
					if target ~= current then
						table.remove(names, current)
						table.insert(names, target, name)
						place()
						item.callback(names)
						Menu.Refresh(item)
					end
				end, function()
					list.ScrollingEnabled = true
				end)
			end)
		end
		place(true)
	end)
end

function Menu.Ask(title, text, action, callback)
	local veil = Menu.New("TextButton", { Name = "Alert", Active = true, Size = UDim2.new(1, 0, 1, 0), ZIndex = 20, Parent = screenGui }, { BackgroundColor3 = "veil" })
	local frame = Menu.New("Frame", {
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.new(0, 290, 0, 150),
		Parent = veil,
	}, { BackgroundColor3 = "popup" })
	Menu.Round(frame, 24)
	Menu.Animate(frame, { Position = UDim2.new(0.5, 0, 0.5, 0) }, 0.3)
	Menu.Text(Gui.Translate(title), 18, "label", "SemiBold", {
		Position = UDim2.new(0, 16, 0, 18),
		Size = Menu.Wide(16, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = frame,
	})
	Menu.Text(Gui.Translate(text), 16, "label", "Regular", {
		Position = UDim2.new(0, 16, 0, 42),
		Size = Menu.Wide(16, 0, 44),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = frame,
	})
	for index, name in ipairs({ "Cancel", action }) do
		local button = Menu.New("TextButton", {
			Position = UDim2.new((index - 1) / 2, if index == 1 then 14 else 4, 1, -50),
			Size = UDim2.new(0.5, -18, 0, 36),
			Parent = frame,
		}, { BackgroundColor3 = "fill" })
		Menu.Round(button, 10)
		Menu.Text(Gui.Translate(name), 18, if index == 1 then "label" else "red", "SemiBold", {
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = button,
		})
		button.MouseButton1Click:Connect(function()
			if not veil.Active then
				return
			end
			veil.Active = false
			Menu.Fade(veil, false, 0.2)
			Menu.After(0.2, function()
				veil:Destroy()
			end)
			if index == 2 then
				callback()
			end
		end)
	end
	Menu.Fade(veil, true, 0.2)
end

function Menu.SearchBox(parent, height)
	local frame = Menu.New("Frame", { Name = "Search", Size = UDim2.new(1, 0, 0, height), Parent = parent }, { BackgroundColor3 = "fill" })
	Menu.Round(frame, 10)
	Menu.Icon(icons.search, 16, "label2", { Position = UDim2.new(0, 16, 0.5, 0), Parent = frame })
	local box = Menu.TextBox({
		Position = UDim2.new(0, 30, 0, 0),
		Size = UDim2.new(1, -58, 1, 0),
		Parent = frame,
	})
	Gui.SetText(box, "Search", "PlaceholderText")
	local clear = Menu.New("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -4, 0.5, 0),
		Size = UDim2.new(0, 24, 0, 24),
		Visible = false,
		Parent = frame,
	})
	Menu.Icon(icons.clear, 14, "label2", { Parent = clear })
	box:GetPropertyChangedSignal("Text"):Connect(function()
		clear.Visible = box.Text ~= ""
	end)
	clear.MouseButton1Click:Connect(function()
		box.Text = ""
	end)
	return box
end
