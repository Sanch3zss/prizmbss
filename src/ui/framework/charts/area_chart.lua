function Menu.Area(plot)
	local fills, lines = {}, {}
	local valueAt, colorAt

	local function take(pool, index, color)
		local object = pool[index]
		local property = if pool == lines then "Color3" else "BackgroundColor3"
		local colors = { [property] = color }
		if not object then
			if pool == lines then
				object = Menu.New("Path2D", { Thickness = 2, ZIndex = 2, Parent = plot }, colors)
			else
				object = Menu.New("Frame", { Parent = plot }, colors)
				Menu.New("UIGradient", { Rotation = 90, Parent = object })
			end
			pool[index] = object
		elseif Menu.paints[object][property] ~= color then
			Menu.Paint(object, colors, true)
		end
		object.Visible = true
		return object
	end

	local function redraw()
		local width, height = plot.AbsoluteSize.X, plot.AbsoluteSize.Y
		if not valueAt or width <= 0 then
			return
		end
		local count = math.ceil(width / 2)
		local tops, runs, paths = {}, {}, {}
		for index = 0, count do
			tops[index] = 1 + (1 - math.clamp(valueAt(index / count), 0, 1)) * (height - 2)
		end
		for index = 1, count do
			local color = colorAt((index - 0.5) / count)
			local top = math.round((tops[index - 1] + tops[index]) / 2)
			local run, path = runs[#runs], paths[#paths]
			if run and run.top == top and run.color == color then
				run.last = index
			else
				table.insert(runs, { first = index - 1, last = index, top = top, color = color })
			end
			if not path or path.color ~= color or #path.points == 100 then
				path = { color = color, points = { Path2DControlPoint.new(Pixels(0, index * 2 - 2, 0, tops[index - 1])) } }
				table.insert(paths, path)
			end
			table.insert(path.points, Path2DControlPoint.new(Pixels(0, math.min(index * 2, width), 0, tops[index])))
		end
		for index, run in ipairs(runs) do
			local left, right = run.first * 2, math.min(run.last * 2, width)
			local fill = take(fills, index, run.color)
			fill.Position = Pixels(0, left, 0, run.top)
			fill.Size = Pixels(0, right - left, 0, height - run.top)
			fill.UIGradient.Transparency = NumberSequence.new(0.6 + 0.37 * run.top / height, 0.97)
		end
		for index, path in ipairs(paths) do
			take(lines, index, path.color):SetControlPoints(path.points)
		end
		for index = #runs + 1, #fills do
			fills[index].Visible = false
		end
		for index = #paths + 1, #lines do
			lines[index].Visible = false
		end
	end

	plot:GetPropertyChangedSignal("AbsoluteSize"):Connect(redraw)
	return function(newValueAt, newColorAt)
		valueAt, colorAt = newValueAt, newColorAt
		redraw()
	end
end

function Menu.AreaChart(card, top, height)
	local chart = Menu.New("Frame", { Active = true, Position = UDim2.new(0, 16, 0, top), Size = Menu.Wide(16, 0, height), Parent = card })
	local plot = Menu.New("Frame", { Name = "Plot", Size = UDim2.new(1, -58, 1, -24), Parent = chart })
	local ticks, times = {}, {}
	for index = 0, 2 do
		Menu.New("Frame", { Position = Pixels(0, 0, index / 2, 0), Size = Pixels(1, 0, 0, 1), Parent = plot }, { BackgroundColor3 = "separator" })
		ticks[index + 1] = Menu.Text("", 13, "label2", "Regular", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(1, 6, index / 2, 0),
			Size = UDim2.new(0, 52, 0, 16),
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = plot,
		})
	end
	for index, alignment in ipairs({ Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right }) do
		times[index] = Menu.Text("", 13, "label2", "Regular", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, -58, 0, 16),
			TextXAlignment = alignment,
			Parent = chart,
		})
	end
	local drawArea = Menu.Area(plot)
	return function(valueAt, colorAt, tickTexts, seconds)
		drawArea(valueAt, colorAt)
		local timeTexts = Report.Times(seconds, 3)
		for index = 1, 3 do
			ticks[index].Text = tickTexts[index]
			times[index].Text = timeTexts[index]
		end
	end, chart, plot
end

function Menu.GraphCard(page, title, describe)
	local group = Menu.Group(page)
	local card = Menu.Card(group, 196)
	Menu.RefreshGroup(group)
	Menu.Text(Gui.Translate(title), 18, "label", "SemiBold", {
		Position = UDim2.new(0, 16, 0, 12),
		Size = Menu.Wide(16, 0, 20),
		Parent = card,
	})
	local value = Menu.Text("", 16, "label2", "Regular", {
		Position = UDim2.new(0, 16, 0, 12),
		Size = Menu.Wide(16, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = card,
	})
	local drawChart, chart, plot = Menu.AreaChart(card, 48, 136)
	local marker = Menu.New("Frame", { Size = Pixels(0, 1, 1, 0), Visible = false, ZIndex = 3, Parent = plot }, { BackgroundColor3 = "label" })
	local summary, hovered = "", nil

	local function showValue()
		marker.Visible = hovered ~= nil
		value.Text = summary
		if hovered then
			local seconds = #Report.stats.samples * Report.step
			marker.Position = Pixels(hovered, 0, 0, 0)
			value.Text = describe(hovered) .. ", " .. agoText((1 - hovered) * seconds)
		end
	end

	local function point(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseMovement or kind == Enum.UserInputType.Touch then
			hovered = math.clamp((input.Position.X - plot.AbsolutePosition.X) / plot.AbsoluteSize.X, 0, 1)
			showValue()
		end
	end

	local function leave()
		hovered = nil
		showValue()
	end

	chart.InputBegan:Connect(point)
	chart.InputChanged:Connect(point)
	chart.MouseLeave:Connect(leave)
	chart.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			leave()
		end
	end)
	return function(newSummary, ...)
		summary = newSummary
		drawChart(...)
		showValue()
	end
end
