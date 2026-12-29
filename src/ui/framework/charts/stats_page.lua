function Menu.Disc(parent, color, size, thickness)
	local halves, gradients = {}, {}
	for side = 0, 1 do
		local half = Menu.New("Frame", {
			ClipsDescendants = true,
			Position = Pixels(side / 2, 0, 0, 0),
			Size = Pixels(0.5, 0, 1, 0),
			Parent = parent,
		})
		halves[side] = half
		local inset = thickness or 0
		local circle = Menu.New("Frame", {
			Position = UDim2.new(-side, inset, 0, inset),
			Size = UDim2.new(2, -2 * inset, 1, -2 * inset),
			Parent = half,
		}, if thickness then nil else { BackgroundColor3 = color })
		Menu.Round(circle, size / 2)
		local shape = circle
		if thickness then
			shape = Menu.New("UIStroke", { Thickness = Menu.Scaled(thickness), Parent = circle }, { Color = color })
		end
		gradients[side] = Menu.New("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0),
				NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = shape,
		})
	end
	return function(ratio)
		halves[0].Visible = ratio >= 0.51
		halves[1].Visible = ratio >= 0.01
		gradients[0].Rotation = math.clamp(ratio * 360, 180, 360)
		gradients[1].Rotation = math.clamp(ratio * 360, 0, 180)
	end
end

function Menu.Tile(parent, buff, size, properties)
	local tile = Menu.New("Frame", {
		BackgroundColor3 = Color3.fromRGB(table.unpack(buff.tile)),
		BackgroundTransparency = 0,
		Size = UDim2.new(0, size, 0, size),
		Parent = parent,
	})
	for name, value in pairs(properties) do
		tile[name] = value
	end
	Menu.Round(tile, size / 5)
	Menu.New("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Image = "rbxassetid://" .. buff.icon,
		Position = Pixels(0.5, 0, 0.5, 0),
		Size = Pixels(0.84, 0, 0.84, 0),
		Parent = tile,
	})
	return tile
end

function Menu.TimeCard(page)
	local group = Menu.Group(page)
	local card = Menu.Card(group, 356)
	Menu.RefreshGroup(group)
	local honey = Menu.Figure(card, "Honey made", 58, Enum.TextXAlignment.Left)
	local rate = Menu.Figure(card, "per hour", 58, Enum.TextXAlignment.Right)
	local pie = Menu.New("Frame", { Position = UDim2.new(0, 16, 0, 126), Size = UDim2.new(0, 84, 0, 84), Parent = card }, { BackgroundColor3 = "gray" })
	Menu.Round(pie, 42)
	local setConvert = Menu.Disc(pie, "orange", 84)
	local setGather = Menu.Disc(pie, "green", 84)
	local legend = {}
	for index, activity in ipairs(Report.activities) do
		local row = Menu.New("Frame", {
			Position = UDim2.new(0, 124, 0, 126 + (index - 1) * 30),
			Size = UDim2.new(1, -140, 0, 24),
			Parent = card,
		})
		local dot = Menu.New("Frame", { Position = UDim2.new(0, 0, 0, 7), Size = UDim2.new(0, 10, 0, 10), Parent = row }, { BackgroundColor3 = activity[2] })
		Menu.Round(dot, 3)
		Menu.Text(Gui.Translate(activity[1]), 16, "label", "Regular", { Position = UDim2.new(0, 18, 0, 0), Size = UDim2.new(1, -18, 1, 0), Parent = row })
		legend[index] = {
			time = Menu.Text("", 16, "label", "SemiBold", {
				Size = UDim2.new(1, if Menu.tight then 0 else -52, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = row,
			}),
			percent = Menu.Text("", 16, "label2", "Regular", {
				TextXAlignment = Enum.TextXAlignment.Right,
				Visible = not Menu.tight,
				Parent = row,
			}),
		}
	end
	local drawGrowth = Menu.AreaChart(card, 228, 116)

	local function draw()
		local stats = Report.stats
		local session = Menu.statisticsPeriod == "Session"
		local earned, activityTime = Report.HourTotals()
		local curve, low, high = Report.HourGrowth()
		if session then
			earned, activityTime = stats.honey, stats.activityTime
			curve, low, high = Report.SessionGrowth()
		end
		local seconds = activityTime[1] + activityTime[2] + activityTime[3]
		local total = math.max(seconds, 1)
		honey.Text = shortNumber(earned)
		rate.Text = shortNumber(earned / total * 3600)
		pie.BackgroundTransparency = if seconds == activityTime[1] + activityTime[2] and seconds > 0 then 1 else 0
		setGather(activityTime[1] / total)
		setConvert((activityTime[1] + activityTime[2]) / total)
		for index, entry in ipairs(legend) do
			entry.time.Text = formatTime(activityTime[index])
			entry.percent.Text = math.round(activityTime[index] / total * 100) .. "%"
		end
		drawGrowth(function(ratio)
			return (curve(ratio) - low) / (high - low)
		end, if session then function()
			return "blue"
		end else Report.Activity, { shortNumber(high), shortNumber((high + low) / 2), shortNumber(low) }, seconds)
	end

	local holder = Menu.New("Frame", { Position = UDim2.new(0, 16, 0, 14), Size = Menu.Wide(16, 0, 32), Parent = card })
	Menu.Segments(holder, { "Last hour", "Session" }, function()
		return Menu.statisticsPeriod or "Last hour"
	end, function(period)
		Menu.statisticsPeriod = period
		draw()
	end)
	return draw
end

function Menu.BuffRow(group, buff, height)
	local frame = Menu.New("Frame", { Size = UDim2.new(1, 0, 0, height), Parent = group.frame })
	local separator = Menu.New("Frame", { Position = UDim2.new(0, 54, 0, 0), Size = UDim2.new(1, -54, 0, 1), Parent = frame }, { BackgroundColor3 = "separator" })
	table.insert(group.rows, { frame = frame, separator = separator })
	Menu.Tile(frame, buff, 28, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0) })
	local note
	if not Menu.tight then
		Menu.Text(buff.title, 15, "label", "Regular", {
			Position = UDim2.new(0, 54, 0.5, -17),
			Size = UDim2.new(0, 104, 0, 17),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = frame,
		})
		note = Menu.Text("", 13, "label2", "Regular", { Position = UDim2.new(0, 54, 0.5, 1), Size = UDim2.new(0, 104, 0, 15), Parent = frame })
	end
	local left = if Menu.tight then 54 else 164
	local plot = Menu.New("Frame", { Position = UDim2.new(0, left, 0, 6), Size = UDim2.new(1, -left - 16, 1, -12), Parent = frame })
	return frame, plot, note
end

function Menu.BuffRows(page)
	local group = Menu.Group(page, "Buff uptime")
	group.block.Visible = false
	local levels, marks = {}, {}

	local function addLevel(buff)
		local frame, plot, note = Menu.BuffRow(group, buff, 58)
		local drawArea = Menu.Area(plot)
		return { frame = frame, draw = function(row)
			drawArea(row.height, function()
				return buff.color
			end)
			if note then
				note.Text = string.format("x%.1f, %d%%", row.average, math.round(row.uptime * 100))
			end
		end }
	end

	local function addMark(buff)
		local frame, plot, note = Menu.BuffRow(group, buff, 44)
		local track = Menu.New("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = Pixels(0, 0, 0.5, 0),
			Size = Pixels(1, 0, 0, 8),
			Parent = plot,
		}, { BackgroundColor3 = "fill2" })
		Menu.Round(track, 4)
		local bars = {}

		local function addBar()
			local bar = Menu.New("Frame", { Parent = track }, { BackgroundColor3 = buff.color })
			Menu.Round(bar, 4)
			Menu.New("UISizeConstraint", { MinSize = Vector2.new(8, 8), Parent = bar })
			return bar
		end

		return { frame = frame, draw = function(row)
			local spans = Report.Spans(row.points)
			for index = 1, math.max(#spans, #bars) do
				bars[index] = bars[index] or addBar()
				local span = spans[index]
				bars[index].Visible = span ~= nil
				if span then
					local anchor = if span[2] == 1 then 1 else 0
					bars[index].AnchorPoint = Vector2.new(anchor, 0)
					bars[index].Position = Pixels(span[anchor + 1], 0, 0, 0)
					bars[index].Size = Pixels(span[2] - span[1], 0, 1, 0)
				end
			end
			if note then
				note.Text = math.round(row.uptime * 100) .. "%"
			end
		end }
	end

	local function drawRows(list, rows, add)
		for _, entry in pairs(rows) do
			entry.frame.Visible = false
		end
		for _, row in ipairs(Report.Rows(list)) do
			local name = row.buff.name
			if row.uptime > 0 then
				rows[name] = rows[name] or add(row.buff)
				rows[name].frame.Visible = true
				rows[name].draw(row)
			end
		end
	end

	return function()
		drawRows(Report.levels, levels, addLevel)
		drawRows(Report.marks, marks, addMark)
		Menu.RefreshGroup(group)
	end
end

function Menu.CurrentBuffs(page)
	local group = Menu.Group(page, "Buffs and nectars")
	local card = Menu.Card(group, 168)
	Menu.RefreshGroup(group)
	local amounts, rings = {}, {}
	for index, buff in ipairs(Report.current) do
		local column = Menu.New("Frame", { Position = Pixels((index - 1) / 5, 0, 0, 0), Size = Pixels(0.2, 0, 1, 0), Parent = card })
		local tile = Menu.Tile(column, buff, 44, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14) })
		local amount = Menu.Text("", 15, "label", "Bold", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 2),
			Size = UDim2.new(1, 2, 0, 18),
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 2,
			Parent = tile,
		})
		Menu.New("UIStroke", { Thickness = 2, Parent = amount }, { Color = "group" })
		amounts[index] = amount
		local nectar = Report.nectars[index]
		local ring = Menu.New("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 72),
			Size = UDim2.new(0, 54, 0, 54),
			Parent = column,
		})
		Menu.Disc(ring, "fill", 54, 6)(1)
		rings[index] = {
			set = Menu.Disc(ring, nectar[3], 54, 6),
			label = Menu.Text("", 14, "label", "SemiBold", { TextXAlignment = Enum.TextXAlignment.Center, Parent = ring }),
		}
		Menu.Text(if Menu.tight then nectar[2] else nectar[1], 13, "label2", "Regular", {
			Position = UDim2.new(0, 0, 0, 134),
			Size = UDim2.new(1, 0, 0, 18),
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = column,
		})
	end
	return function()
		local stats = Report.stats
		local latest = stats.samples[#stats.samples]
		for index, buff in ipairs(Report.current) do
			amounts[index].Text = "x" .. (latest and latest.buffs[buff.name] or 0)
			local ratio = stats.nectars[Report.nectars[index][1]] or 0
			rings[index].set(ratio)
			rings[index].label.Text = math.floor(ratio * 100) .. "%"
		end
	end
end

function Menu.PlanterCards(page)
	local group = Menu.Group(page, "Planters")
	local card = Menu.Card(group, 128)
	local columns = {}
	for index = 1, 3 do
		local column = Menu.New("Frame", { Size = Pixels(1 / 3, 0, 1, 0), Parent = card })
		local function text(size, color, weight, top)
			return Menu.Text("", size, color, weight, {
				Position = UDim2.new(0, 0, 0, top),
				Size = UDim2.new(1, 0, 0, 18),
				TextXAlignment = Enum.TextXAlignment.Center,
				Parent = column,
			})
		end
		columns[index] = {
			frame = column,
			icon = Menu.New("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 12),
				Size = UDim2.new(0, 60, 0, 60),
				Parent = column,
			}),
			field = text(15, "label", "SemiBold", 78),
			time = text(14, "label2", "Regular", 98),
		}
	end
	Menu.RefreshGroup(group)
	return function()
		local planters = Report.stats.planters
		local count = math.min(#planters, 3)
		group.block.Visible = count > 0
		for index, column in ipairs(columns) do
			local planter = planters[index]
			column.frame.Visible = planter ~= nil
			if planter then
				column.frame.Position = Pixels((index - 1) / count, 0, 0, 0)
				column.frame.Size = Pixels(1 / count, 0, 1, 0)
				column.icon.Image = Report.planterIcons[planter.name] or ""
				column.field.Text = planter.field
				column.time.Text = planter.text
			end
		end
	end
end

function Menu.StatisticsPage(page)
	local rateAt, backpackAt
	local drawTime = Menu.TimeCard(page)
	local drawHoney = Menu.GraphCard(page, "Honey per second", function(ratio)
		return shortNumber(rateAt(ratio))
	end)
	local drawBackpack = Menu.GraphCard(page, "Backpack", function(ratio)
		return math.floor(backpackAt(ratio) * 100) .. "%"
	end)
	local drawBuffs = Menu.BuffRows(page)
	local drawCurrent = Menu.CurrentBuffs(page)
	local drawPlanters = Menu.PlanterCards(page)

	local counters = Menu.Group(page, "This session")
	local counts = {}
	for _, counter in ipairs(Report.counters) do
		local value, row = Menu.ValueRow(counters, counter, 110)
		counts[counter] = { value = value, change = Menu.Text("", 15, "ready", "SemiBold", { Parent = row.controls }) }
	end
	Menu.RefreshGroup(counters)
	local drawn

	local function refresh()
		local stats = Report.stats
		if drawn == stats.sampled or #stats.samples == 0 then
			return
		end
		drawn = stats.sampled
		local seconds = #stats.samples * Report.step
		local peak
		rateAt, peak = Report.HoneyRate()
		backpackAt = Report.Backpack()
		drawTime()
		drawHoney(Gui.Translate("Peak") .. " " .. shortNumber(peak), function(ratio)
			return rateAt(ratio) / math.max(peak, 1)
		end, Report.Activity, { shortNumber(peak), shortNumber(peak / 2), "0" }, seconds)
		drawBackpack(Gui.Translate("now") .. " " .. math.floor(backpackAt(1) * 100) .. "%", backpackAt, function()
			return "blue"
		end, { "100%", "50%", "0%" }, seconds)
		drawBuffs()
		drawCurrent()
		drawPlanters()
		for counter, entry in pairs(counts) do
			local change = Report.Change(counter)
			entry.value.Text = tostring(stats.counters[counter] or 0)
			entry.change.Text = if change > 0 then "+" .. change else ""
		end
	end

	refresh()
	Menu.Bind(Menu.stats, counters.frame, refresh)
end

function Menu.Backpack()
	local coreStats = LocalPlayer.CoreStats
	return math.clamp(coreStats.Pollen.Value / math.max(coreStats.Capacity.Value, 1), 0, 1)
end

function Menu.DoingText()
	local stats = Menu.stats
	local doing = Gui.Translate(stats.doing)
	return if stats.field and stats.doing == "Farming" then doing .. ", " .. stats.field else doing
end
