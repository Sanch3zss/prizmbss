function merge(base, properties)
	for name, value in pairs(properties) do
		base[name] = value
	end
	return base
end

function Menu.Text(text, size, color, weight, properties)
	return Menu.New("TextLabel", merge({
		FontFace = fonts[weight],
		Text = text,
		TextSize = size,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 1, 0),
	}, properties), { TextColor3 = color })
end

function Menu.Icon(image, size, color, properties)
	return Menu.New("ImageLabel", merge({
		Image = image,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.new(0, size, 0, size),
	}, properties), color and { ImageColor3 = color })
end

function Menu.TextBox(properties)
	return Menu.New("TextBox", merge({
		ClearTextOnFocus = false,
		FontFace = fonts.Regular,
		Text = "",
		TextSize = 18,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, properties), { TextColor3 = "label", PlaceholderColor3 = "label2" })
end

function Menu.Hover(button, plate, color)
	button.MouseEnter:Connect(function()
		Menu.Paint(plate, { BackgroundColor3 = color })
	end)
	button.MouseLeave:Connect(function()
		Menu.Paint(plate, { BackgroundColor3 = "clear" })
	end)
end

function Menu.Grip(parent)
	local grip = Menu.New("TextButton", {
		Name = "Grip",
		AnchorPoint = Vector2.new(1, 1),
		ClipsDescendants = true,
		Position = UDim2.new(1, 0, 1, 0),
		Size = UDim2.new(0, 22, 0, 22),
		ZIndex = 5,
		Parent = parent,
	})
	local corner = Menu.New("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -6, 1, -6),
		Size = UDim2.new(0, 60, 0, 60),
		Parent = grip,
	})
	Menu.Round(corner, 13)
	local stroke = Menu.New("UIStroke", { Thickness = 3, Parent = corner }, { Color = "label3" })
	grip.MouseEnter:Connect(function()
		Menu.Paint(stroke, { Color = "label2" })
	end)
	grip.MouseLeave:Connect(function()
		Menu.Paint(stroke, { Color = "label3" })
	end)
	return grip
end

function Menu.Drag(input, moved, ended)
	Menu.drag = { input = input, moved = moved, ended = ended }
end

function Menu.Draggable(handle, target, clamp, finished, clicked)
	handle.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end
		local from, start = input.Position, target.Position
		local moved = false
		Menu.Drag(input, function(position)
			local x, y = position.X - from.X, position.Y - from.Y
			if not moved and math.abs(x) + math.abs(y) < 6 then
				return
			end
			moved = true
			target.Position = clamp(Pixels(start.X.Scale, start.X.Offset + x, start.Y.Scale, start.Y.Offset + y))
		end, function()
			if moved and finished then
				finished()
			elseif not moved and clicked then
				clicked()
			end
		end)
	end)
end

Connections:Add("drag", UserInputService.InputChanged:Connect(function(input)
	local drag = Menu.drag
	if drag and (input == drag.input or input.UserInputType == Enum.UserInputType.MouseMovement) then
		drag.moved(input.Position)
	end
end))
Connections:Add("stopdrag", UserInputService.InputEnded:Connect(function(input)
	local drag = Menu.drag
	if drag and (input == drag.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
		Menu.drag = nil
		if drag.ended then
			drag.ended()
		end
	end
end))
