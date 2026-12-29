function niceStep(range)
	local power = 10 ^ math.floor(math.log10(range))
	for _, step in ipairs({ 1, 2, 5 }) do
		if range <= step * power then
			return step * power
		end
	end
	return power * 10
end

function smoothCurve(points)
	local count = #points
	local slopes, tangents = {}, {}
	for index = 1, count - 1 do
		slopes[index] = points[index + 1] - points[index]
	end
	for index = 1, count do
		local before, after = slopes[index - 1] or slopes[index], slopes[index] or slopes[index - 1]
		tangents[index] = if before * after <= 0 then 0 else 2 * before * after / (before + after)
	end
	return function(ratio)
		local place = ratio * (count - 1)
		local index = math.clamp(math.floor(place) + 1, 1, count - 1)
		local t = place - index + 1
		return (2 * t ^ 3 - 3 * t ^ 2 + 1) * points[index] + (t ^ 3 - 2 * t ^ 2 + t) * tangents[index]
			+ (3 * t ^ 2 - 2 * t ^ 3) * points[index + 1] + (t ^ 3 - t ^ 2) * tangents[index + 1]
	end
end

function agoText(seconds)
	local minutes = math.round(seconds / 60)
	return if minutes < 1 then Gui.Translate("now") else minutes .. " " .. Gui.Translate("min ago")
end

function Menu.Chart(parent)
	local chart = Menu.New("Frame", {
		Name = "Chart",
		Active = true,
		Position = UDim2.new(0, 16, 0, 78),
		Size = Menu.Wide(16, 0, 140),
		Parent = parent,
	})
	local grid = Menu.New("Frame", { Size = UDim2.new(1, 0, 1, 0), Parent = chart })
	local plot = Menu.New("Frame", { Name = "Plot", ClipsDescendants = true, Position = UDim2.new(0, 0, 0, 8), Size = UDim2.new(1, -52, 1, -30), Parent = chart })
	local marker = Menu.New("Frame", { Name = "Marker", Size = Pixels(0, 1, 1, 0), Visible = false, ZIndex = 3, Parent = plot }, { BackgroundColor3 = "label2" })
	local markerDot = Menu.New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(0, 10, 0, 10),
		Visible = false,
		ZIndex = 4,
		Parent = plot,
	}, { BackgroundColor3 = "tint" })
	Menu.Round(markerDot, 5)
	local bubble = Menu.New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.new(0, 132, 0, 24),
		Visible = false,
		ZIndex = 5,
		Parent = chart,
	}, { BackgroundColor3 = "popup" })
	Menu.Round(bubble, 8)
	Menu.New("UIStroke", { Thickness = 1, Parent = bubble }, { Color = "edge" })
	local bubbleText = Menu.Text("", 14, "label", "SemiBold", { TextXAlignment = Enum.TextXAlignment.Center, Parent = bubble })
	local lines = Menu.New("Frame", { Size = UDim2.new(1, 0, 1, 0), Parent = plot })
	local columns, segments = {}, {}
	local curve, count, lowest, highest

	local function height(ratio)
		local size = plot.AbsoluteSize.Y - 8
		return 4 + (1 - (curve(ratio) - lowest) / (highest - lowest)) * size
	end

	local function drawGrid(step)
		grid:ClearAllChildren()
		local ticks = math.round((highest - lowest) / step)
		for index = 0, ticks do
			local y = plot.Position.Y.Offset + 4 + math.round((plot.AbsoluteSize.Y - 8) * (1 - index / ticks))
			Menu.New("Frame", { Position = Pixels(0, 0, 0, y), Size = UDim2.new(1, -52, 0, 1), Parent = grid }, { BackgroundColor3 = "separator" })
			Menu.Text(shortNumber(lowest + step * index), 13, "label2", "Regular", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = Pixels(1, 0, 0, y),
				Size = UDim2.new(0, 46, 0, 16),
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = grid,
			})
		end
		for index, ratio in ipairs({ 0, 1 }) do
			Menu.Text(agoText((1 - ratio) * (count - 1) * historyStep), 13, "label2", "Regular", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.new(1, -52, 0, 16),
				TextXAlignment = if index == 1 then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right,
				Parent = grid,
			})
		end
	end

	local function addColumn()
		local column = Menu.New("Frame", { Parent = lines }, { BackgroundColor3 = "tint" })
		Menu.New("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.68), NumberSequenceKeypoint.new(1, 1) }),
			Parent = column,
		})
		return column
	end

	local function addSegment()
		local segment = Menu.New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2, Parent = lines }, { BackgroundColor3 = "tint" })
		Menu.Round(segment, 1)
		return segment
	end

	local function drawCurve()
		local width = plot.AbsoluteSize.X
		if not curve or width <= 0 then
			return
		end
		local used = math.ceil(width / 4)
		for index = 1, math.max(used, #columns) do
			columns[index] = columns[index] or addColumn()
			columns[index].Visible = index <= used
			if index <= used then
				local x = (index - 1) * 4
				local top = math.round(height(math.min((x + 2) / width, 1)))
				columns[index].Position = Pixels(0, x, 0, top)
				columns[index].Size = Pixels(0, math.min(4, width - x), 1, -top)
			end
		end
		local x, y = 0, height(0)
		for index = 1, 60 do
			local segment = segments[index] or addSegment()
			segments[index] = segment
			local x2, y2 = width * index / 60, height(index / 60)
			segment.Position = Pixels((index - 0.5) / 60, 0, (y + y2) / 2 / plot.AbsoluteSize.Y, 0)
			segment.Rotation = math.deg(math.atan2(y2 - y, x2 - x))
			segment.Size = Pixels(0, math.ceil(math.sqrt((x2 - x) ^ 2 + (y2 - y) ^ 2)) + 2, 0, 2)
			x, y = x2, y2
		end
	end

	local function draw()
		local points = table.clone(Menu.history)
		table.insert(points, Menu.stats.rate)
		chart.Visible = #points > 2
		if #points < 3 then
			return
		end
		local low, high = math.min(table.unpack(points)), math.max(table.unpack(points))
		local step = niceStep(math.max(high - low, high * 0.1, 1) / 2)
		count = #points
		lowest = math.floor(low / step) * step
		highest = math.max(math.ceil(high / step) * step, lowest + step)
		curve = smoothCurve(points)
		drawGrid(step)
		drawCurve()
	end

	local function point(input)
		local kind = input.UserInputType
		if not curve or kind ~= Enum.UserInputType.MouseMovement and kind ~= Enum.UserInputType.Touch then
			return
		end
		local width = plot.AbsoluteSize.X
		local index = math.round(math.clamp((input.Position.X - plot.AbsolutePosition.X) / width, 0, 1) * (count - 1))
		local ratio = index / (count - 1)
		local x, half = math.round(ratio * width), bubble.AbsoluteSize.X / 2
		marker.Position = Pixels(0, math.min(x, width - 1), 0, 0)
		markerDot.Position = Pixels(0, x, 0, math.round(height(ratio)))
		bubble.Position = Pixels(0, math.clamp(x, half, math.max(width - half, half)), 0, -plot.Position.Y.Offset)
		bubbleText.Text = shortNumber(curve(ratio)) .. ", " .. agoText((1 - ratio) * (count - 1) * historyStep)
		if not marker.Visible then
			for _, object in ipairs({ marker, markerDot, bubble }) do
				object.Visible = true
				Menu.Fade(object, true, 0.15)
			end
		end
	end

	local function leave()
		for _, object in ipairs({ marker, markerDot, bubble }) do
			object.Visible = false
		end
	end

	chart.InputBegan:Connect(point)
	chart.InputChanged:Connect(point)
	chart.MouseLeave:Connect(leave)
	chart.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			leave()
		end
	end)
	plot:GetPropertyChangedSignal("AbsoluteSize"):Connect(drawCurve)
	draw()
	return draw
end
