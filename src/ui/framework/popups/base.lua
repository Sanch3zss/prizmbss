function Menu.ClosePopup()
	local popup = Menu.popup
	if not popup then
		return
	end
	Menu.popup = nil
	popup.veil:Destroy()
	Menu.Fade(popup.frame, false, 0.2)
	Menu.After(0.2, function()
		popup.frame:Destroy()
	end)
end

function Menu.Popup(button, height, fill, center)
	Menu.ClosePopup()
	local veil = Menu.New("TextButton", { Name = "Veil", Size = UDim2.new(1, 0, 1, 0), ZIndex = 10, Parent = screenGui })
	veil.InputBegan:Connect(function(input)
		if isPress(input) then
			Menu.ClosePopup()
		end
	end)
	local screen = screenGui.AbsoluteSize
	local corner = button.AbsolutePosition - screenGui.AbsolutePosition
	height = math.min(height, Menu.Scaled(380), screen.Y - 16)
	local width = Menu.Scaled(264)
	local right = if center then corner.X + button.AbsoluteSize.X / 2 + width / 2 else corner.X + button.AbsoluteSize.X + 6
	right = math.clamp(right, width + 8, math.max(screen.X - 8, width + 8))
	local top = corner.Y + button.AbsoluteSize.Y + 5
	if top + height > screen.Y - 8 then
		top = if corner.Y - height - 5 > 8 then corner.Y - height - 5 else screen.Y - height - 8
	end
	local frame = Menu.New("Frame", {
		Name = "Popup",
		Active = true,
		AnchorPoint = Vector2.new(if center then 0.5 else 1, 0),
		ClipsDescendants = true,
		Position = Pixels(0, math.round(if center then right - width / 2 else right), 0, math.round(top)),
		Size = Pixels(0, width, 0, math.round(height * 0.6)),
		ZIndex = 11,
		Parent = screenGui,
	}, { BackgroundColor3 = "popup" })
	Menu.Round(frame, 14)
	Menu.New("UIStroke", { Thickness = 1, Parent = frame }, { Color = "edge" })
	local body = Menu.New("Frame", { Name = "Body", Size = Pixels(1, 0, 0, height), Parent = frame })
	Menu.popup = { frame = frame, veil = veil }
	fill(body)
	Menu.Fade(frame, true, 0.2)
	Menu.Animate(frame, { Size = Pixels(0, width, 0, height) }, 0.3)
end

function Menu.PopupList(frame, top, rowHeight, count)
	return Menu.New("ScrollingFrame", {
		Name = "List",
		CanvasSize = Pixels(0, 0, 0, count * rowHeight + Menu.Scaled(10)),
		Position = UDim2.new(0, 0, 0, top),
		ScrollBarImageTransparency = 0.5,
		ScrollBarThickness = 3,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Size = UDim2.new(1, 0, 1, -top),
		Parent = frame,
	}, { ScrollBarImageColor3 = "label3" })
end

function Menu.PopupRow(list, index, rowHeight, text, right)
	local row = Menu.New("TextButton", {
		Name = "Option",
		Position = Pixels(0, Menu.Scaled(5), 0, Menu.Scaled(5) + (index - 1) * rowHeight),
		Size = Pixels(1, -2 * Menu.Scaled(5), 0, rowHeight),
		Parent = list,
	})
	local plate = Menu.New("Frame", { Size = UDim2.new(1, 0, 1, 0), Parent = row }, { BackgroundColor3 = "clear" })
	Menu.Round(plate, 8)
	Menu.Hover(row, plate, "fill")
	local check = Menu.Icon(icons.check, 16, "tintText", { Position = UDim2.new(0, 17, 0.5, 0), Parent = row })
	Menu.Text(text, 18, "label", "Regular", {
		Position = UDim2.new(0, 33, 0, 0),
		Size = UDim2.new(1, -33 - (right or 33), 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	return row, check
end

function Menu.DragRow(handle, list, rowHeight, moved)
	handle.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end
		list.ScrollingEnabled = false
		local start, dragging = input.Position, false
		Menu.Drag(input, function(position)
			if not dragging and math.abs(position.Y - start.Y) < 6 then
				return
			end
			dragging = true
			local y = position.Y - list.AbsolutePosition.Y
			if y < 20 then
				list.CanvasPosition -= Vector2.new(0, 10)
			elseif y > list.AbsoluteSize.Y - 20 then
				list.CanvasPosition += Vector2.new(0, 10)
			end
			moved(math.ceil((y + list.CanvasPosition.Y - Menu.Scaled(5)) / rowHeight))
		end, function()
			list.ScrollingEnabled = true
		end)
	end)
end
