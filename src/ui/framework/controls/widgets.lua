function Menu.StarButton(row, item)
	local star = Menu.New("TextButton", { Size = UDim2.new(0, 22, 0, 20), Parent = row.label })
	local icon = Menu.Icon(icons.star, 16, "label3", { Parent = star })

	local function place()
		star.Position = Pixels(0, row.label.TextBounds.X + Menu.Scaled(4), 0, 0)
	end

	local function refresh(hovered)
		local favourite = Menu.IsFavourite(item)
		icon.Visible = favourite or hovered or touch
		Menu.Paint(icon, { ImageColor3 = if favourite then "star" else "label3" }, true)
	end

	place()
	refresh(false)
	row.label:GetPropertyChangedSignal("TextBounds"):Connect(place)
	row.frame.MouseEnter:Connect(function()
		refresh(true)
	end)
	row.frame.MouseLeave:Connect(function()
		refresh(false)
	end)
	star.MouseButton1Click:Connect(function()
		Menu.ToggleFavourite(item)
		refresh(true)
	end)
end

function Menu.SwitchControl(row, get, toggle)
	local button = Menu.New("TextButton", {
		Name = "Switch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 48, 0, 28),
		Parent = row.controls,
	}, { BackgroundColor3 = "fill" })
	Menu.Round(button, 14)
	local inset = Menu.Scaled(2)
	local knobSize = Menu.Scaled(28) - inset * 2
	local travel = Menu.Scaled(48) - inset * 2 - knobSize
	local knob = Menu.New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = Pixels(0, knobSize, 0, knobSize),
		Parent = button,
	}, { BackgroundColor3 = "thumb" })
	Menu.Round(knob, 12)

	local function refresh(instant)
		local enabled = get()
		Menu.Paint(button, { BackgroundColor3 = if enabled then "green" else "fill" }, instant)
		Menu.Animate(knob, { Position = Pixels(0, inset + (if enabled then travel else 0), 0.5, 0) }, 0.26, instant)
	end

	local function press()
		local enabled = get()
		toggle()
		if get() ~= enabled then
			refresh()
			return
		end
		Menu.Animate(knob, { Position = Pixels(0, inset + travel / 2, 0.5, 0) }, 0.2)
		Menu.After(0.12, refresh)
	end

	refresh(true)
	button.MouseButton1Click:Connect(press)
	return refresh, press
end

function Menu.SliderControl(row, minimum, maximum, step, get, set)
	local area = Menu.New("TextButton", { Name = "Slider", Size = UDim2.new(1, -62, 1, 0), Parent = row.controls })
	local track = Menu.New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 4),
		Parent = area,
	}, { BackgroundColor3 = "fill" })
	Menu.Round(track, 2)
	local bar = Menu.New("Frame", { Parent = track }, { BackgroundColor3 = "tint" })
	Menu.Round(bar, 2)
	local thumb = Menu.New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.new(0, 24, 0, 24),
		Parent = area,
	}, { BackgroundColor3 = "thumb" })
	Menu.Round(thumb, 12)
	Menu.New("UIStroke", { Thickness = 1, Parent = thumb }, { Color = "edge" })
	local box = Menu.TextBox({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 48, 0, 28),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = row.controls,
	})
	Menu.Paint(box, { BackgroundColor3 = "fill2", TextColor3 = "label", PlaceholderColor3 = "label2" }, true)
	Menu.Round(box, 7)

	local function refresh(instant)
		instant = instant or Menu.drag ~= nil
		local value = tonumber(get()) or minimum
		local ratio = if maximum > minimum then math.clamp((value - minimum) / (maximum - minimum), 0, 1) else 0
		Menu.Animate(bar, { Size = UDim2.new(ratio, 12 - 24 * ratio, 1, 0) }, 0.26, instant)
		Menu.Animate(thumb, { Position = UDim2.new(ratio, -24 * ratio, 0.5, 0) }, 0.26, instant)
		box.Text = tostring(value)
	end

	local function change(value)
		value = math.clamp(math.round(value / step) * step, minimum, maximum)
		value = math.round(value * 100) / 100
		if value ~= get() then
			set(value)
		end
		refresh(true)
	end

	local function follow(position)
		local ratio = math.clamp((position.X - area.AbsolutePosition.X - Menu.Scaled(12)) / (area.AbsoluteSize.X - Menu.Scaled(24)), 0, 1)
		change(minimum + ratio * (maximum - minimum))
	end

	refresh(true)
	area.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end
		local page = Menu.page
		page.ScrollingEnabled = false
		follow(input.Position)
		Menu.Drag(input, follow, function()
			page.ScrollingEnabled = true
		end)
	end)
	box.FocusLost:Connect(function()
		local number = tonumber((string.gsub(box.Text, ",", ".")))
		if number then
			change(number)
		else
			refresh(true)
		end
	end)
	return refresh
end

function Menu.PickControl(row, icon, get, click)
	local button = Menu.New(if click then "TextButton" else "Frame", {
		Name = "Pick",
		Size = UDim2.new(1, 0, 1, 0),
		Parent = row.controls,
	})
	local value = Menu.Text("", 18, "label2", "Regular", {
		Size = UDim2.new(1, -20, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = button,
	})
	Menu.Icon(icon, 16, "label3", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Parent = button,
	})

	local function refresh()
		value.Text = get()
	end

	refresh()
	if click then
		button.MouseButton1Click:Connect(function()
			click(button)
		end)
	end
	return refresh
end

function Menu.Segments(parent, choices, get, set)
	local frame = Menu.New("Frame", { Name = "Segments", Size = UDim2.new(1, 0, 0, 32), Parent = parent }, { BackgroundColor3 = "fill" })
	Menu.Round(frame, 9)
	local inner = Menu.New("Frame", { Position = UDim2.new(0, 2, 0, 2), Size = Pixels(1, -2 * Menu.Scaled(2), 1, -2 * Menu.Scaled(2)), Parent = frame })
	local thumb = Menu.New("Frame", { Size = UDim2.new(1 / #choices, 0, 1, 0), Parent = inner }, { BackgroundColor3 = "segment" })
	Menu.Round(thumb, 7)
	local labels = {}

	local function refresh(instant)
		local current = get()
		for index, choice in ipairs(choices) do
			labels[index].FontFace = if choice == current then fonts.SemiBold else fonts.Regular
			if choice == current then
				Menu.Animate(thumb, { Position = UDim2.new((index - 1) / #choices, 0, 0, 0) }, 0.3, instant)
			end
		end
	end

	for index, choice in ipairs(choices) do
		local button = Menu.New("TextButton", {
			Position = UDim2.new((index - 1) / #choices, 0, 0, 0),
			Size = UDim2.new(1 / #choices, 0, 1, 0),
			Parent = inner,
		})
		labels[index] = Menu.Text(Menu.ChoiceText(choice), 16, "label", "Regular", {
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = button,
		})
		button.MouseButton1Click:Connect(function()
			if choice ~= get() then
				set(choice)
				refresh()
			end
		end)
	end
	refresh(true)
	return refresh
end

function Menu.ColorControl(row, get, set)
	local rings, buttons = {}, {}

	local function lay()
		local size, margin = Menu.Scaled(22), Menu.Scaled(4)
		local last = row.controls.AbsoluteSize.X - margin - size
		local step = math.floor((last - margin) / (#buttons - 1))
		for index, button in ipairs(buttons) do
			button.Position = Pixels(0, last - (#buttons - index) * step, 0.5, 0)
		end
	end

	local function refresh(instant)
		for name, ring in pairs(rings) do
			local selected = name == get()
			Menu.Animate(ring.stroke, { Transparency = if selected then 0 else 1 }, 0.3, instant)
			Menu.Animate(ring.halo, { Size = if selected then UDim2.new(1, 6, 1, 6) else UDim2.new(1, -4, 1, -4) }, 0.3, instant)
		end
	end

	for index, name in ipairs(accentNames) do
		local color = Color3.fromRGB(table.unpack(accents[name][1]))
		local button = Menu.New("TextButton", {
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.new(0, 22, 0, 22),
			Parent = row.controls,
		})
		local dot = Menu.New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = color, BackgroundTransparency = 0, Parent = button })
		Menu.Round(dot, 11)
		local halo = Menu.New("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Parent = button,
		})
		Menu.Round(halo, 14)
		buttons[index] = button
		rings[name] = { halo = halo, stroke = Menu.New("UIStroke", { Color = color, Thickness = 2, Parent = halo }) }
		button.MouseButton1Click:Connect(function()
			set(name)
		end)
	end
	lay()
	row.controls:GetPropertyChangedSignal("AbsoluteSize"):Connect(lay)
	refresh(true)
	return refresh
end
