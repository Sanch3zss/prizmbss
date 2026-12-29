function growthTicks(low, high)
	local texts = {}
	for index = 1, 5 do
		texts[index] = shortNumber(high - (high - low) * (index - 1) / 4)
	end
	return texts
end

function drawTotals(canvas, x, y, width, title, facts, activityTime, growth, seconds)
	local top = y + 46 + #facts * 24
	canvas:Panel(x, y, width, 268 + #facts * 24, title)
	for index, fact in ipairs(facts) do
		local baseline = y + 32 + index * 24
		canvas:Text(fact[1], x + width // 2 - 8, baseline, "text", "label2", 1)
		local textWidth = canvas:Text(fact[2], x + width // 2 + 10, baseline, "text", "label")
		if fact[3] then
			canvas:Text(fact[3], x + width // 2 + 18 + textWidth, baseline, "text", "label2")
		end
	end
	local total = math.max(activityTime[1] + activityTime[2] + activityTime[3], 1)
	local slices = {}
	for index, activity in ipairs(Report.activities) do
		local ratio = activityTime[index] / total
		local baseline = top + 16 + index * 22
		slices[index] = { ratio, activity[2] }
		canvas:Text(activity[1], x + 192, baseline, "tiny", "label", 1)
		canvas:Round(x + 200, baseline - 11, 12, 12, 2, activity[2])
		canvas:Text(formatTime(activityTime[index]), x + 218, baseline, "tiny", "label")
		canvas:Text(math.round(ratio * 100) .. "%", x + width - 24, baseline, "tiny", "label", 1)
	end
	canvas:Disc(x + 84, top + 54, 38, -1, slices)
	local curve, low, high, colorAt = table.unpack(growth)
	canvas:Grid(x + 76, top + 108, width - 104, 80, growthTicks(low, high), Report.Times(seconds, 4))
	canvas:Area(x + 76, top + 108, width - 104, 80, function(ratio)
		return (curve(ratio) - low) / (high - low)
	end, colorAt)
end

function drawBuffs(canvas, x, y, width, height, levels, marks, seconds)
	canvas:Panel(x, y, width, height, "BUFF UPTIME")
	local left, plotWidth = x + 76, width - 100
	local top = y + 44
	canvas:Grid(left, top, plotWidth, height - 80, {}, Report.Times(seconds, 7))
	for _, row in ipairs(levels) do
		local buff = row.buff
		canvas:Text(string.format("x%.2f", row.average), x + 38, top + 11, "tiny", buff.color, 0.5)
		canvas:Picture(buff.icon, x + 24, top + 15)
		canvas:Text("x0-" .. row.limit, x + 38, top + 57, "tiny", "label", 0.5)
		canvas:Area(left, top + 2, plotWidth, 58, row.height, function()
			return buff.color
		end)
		top += 62
		canvas:Rect(left, top, plotWidth, 1, "track")
	end
	for _, row in ipairs(marks) do
		canvas:Picture(row.buff.icon, x + 24, top + 3)
		canvas:Round(left, top + 12, plotWidth, 10, 5, "grid")
		for _, span in ipairs(Report.Spans(row.points)) do
			local barWidth = math.max(math.floor((span[2] - span[1]) * plotWidth), 10)
			local first = math.min(math.floor(span[1] * plotWidth), plotWidth - barWidth)
			canvas:Round(left + first, top + 12, barWidth, 10, 5, row.buff.color)
		end
		top += 34
		canvas:Rect(left, top, plotWidth, 1, "track")
	end
end

function drawCurrent(canvas, x, y, width)
	local stats = Report.stats
	local latest = stats.samples[#stats.samples].buffs
	canvas:Panel(x, y, width, 200, "BUFFS")
	for index, buff in ipairs(Report.current) do
		local center = x + 44 + (index - 1) * 73
		canvas:Picture(buff.icon, center - 26, y + 42)
		local text = "x" .. (latest[buff.name] or 0)
		for _, shift in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }) do
			canvas:Text(text, center + 23 + shift[1], y + 90 + shift[2], "text", "window", 1)
		end
		canvas:Text(text, center + 23, y + 90, "text", "label", 1)
		local nectar = Report.nectars[index]
		local ratio = stats.nectars[nectar[1]] or 0
		canvas:Disc(center, y + 138, 30, 22, { { ratio, nectar[3] }, { 1, "track" } })
		canvas:Text(math.floor(ratio * 100) .. "%", center, y + 143, "tiny", nectar[3], 0.5)
		canvas:Text(nectar[2], center, y + 188, "tiny", nectar[3], 0.5)
	end
end

function Report.Render()
	fonts = fonts or { tiny = loadFont(Report.fonts.tiny), text = loadFont(Report.fonts.text), title = loadFont(Report.fonts.title) }
	pictures = pictures or loadPictures(Report.pictures)
	lastBreath = os.clock()
	local stats = Report.stats
	local levels, marks = Report.Rows(Report.levels), Report.Rows(Report.marks)
	local planters = { table.unpack(stats.planters, 1, 3) }
	local planterHeight = if #planters > 0 then 166 else 0
	local rightHeight = 316 + 340 + 200 + planterHeight + 370 + (if #planters > 0 then 80 else 60)
	local buffHeight = 84 + #levels * 62 + #marks * 34
	local height = math.max(rightHeight, buffHeight + 40 + 220 + 150)
	local spare = height - 40 - buffHeight
	local backpackHeight = math.floor(spare * 0.4)
	local honeyHeight = spare - backpackHeight
	local canvas = Canvas.new(1448, height + 56)
	local x, y, width = 28, 28, 992
	local hourHoney, hourTime = Report.HourTotals()
	local hourSeconds = #stats.samples * Report.step
	local sessionSeconds = stats.activityTime[1] + stats.activityTime[2] + stats.activityTime[3]

	local rate, peak = Report.HoneyRate()
	local ticks = {}
	peak = math.max(peak, 1)
	for index = 1, 5 do
		ticks[index] = shortNumber(peak * (5 - index) / 4)
	end
	canvas:Panel(x, y, width, honeyHeight, "HONEY/SEC")
	canvas:Grid(x + 76, y + 44, width - 100, honeyHeight - 80, ticks, Report.Times(hourSeconds, 7))
	canvas:Area(x + 76, y + 44, width - 100, honeyHeight - 80, function(ratio)
		return rate(ratio) / peak
	end, Report.Activity)
	y += honeyHeight + 20

	canvas:Panel(x, y, width, backpackHeight, "BACKPACK")
	canvas:Grid(x + 76, y + 44, width - 100, backpackHeight - 80, { "100%", "50%", "0%" }, Report.Times(hourSeconds, 7))
	canvas:Area(x + 76, y + 44, width - 100, backpackHeight - 80, Report.Backpack(), function()
		return "green"
	end, function(level)
		return { 60 + 180 * math.min(level * 1.5, 1), 220 - 170 * math.max(level * 1.6 - 0.6, 0), 100 - 60 * level }
	end)
	y += backpackHeight + 20
	drawBuffs(canvas, x, y, width, buffHeight, levels, marks, hourSeconds)

	x, y, width = 1040, 28, 380
	local curve, low, high = Report.HourGrowth()
	drawTotals(canvas, x, y, width, "LAST HOUR", {
		{ "Honey Earned", shortNumber(hourHoney) },
		{ "Hourly Average", shortNumber(stats.honey / math.max(sessionSeconds, 1) * 3600) },
	}, hourTime, { curve, low, high, Report.Activity }, hourSeconds)
	y += 336
	curve, low, high = Report.SessionGrowth()
	drawTotals(canvas, x, y, width, "SESSION", {
		{ "Current Honey", shortNumber(stats.total) }, { "Session Honey", shortNumber(stats.honey) },
		{ "Session Time", formatTime(sessionSeconds) },
	}, stats.activityTime, { curve, low, high, function()
		return "blue"
	end }, sessionSeconds)
	y += 360
	drawCurrent(canvas, x, y, width)
	y += 220
	if #planters > 0 then
		canvas:Panel(x, y, width, planterHeight, "PLANTERS")
		for index, planter in ipairs(planters) do
			local center = x + math.round(width * (index - 0.5) / #planters)
			canvas:Picture(string.match(Report.planterIcons[planter.name] or "", "%d+"), center - 32, y + 40)
			canvas:Text((string.gsub(string.gsub(planter.field, " Field$", ""), " Patch$", "")), center, y + 126, "text", "label", 0.5)
			canvas:Text(planter.text, center, y + 148, "tiny", "label2", 0.5)
		end
		y += planterHeight + 20
	end
	canvas:Panel(x, y, width, height + 28 - y, "STATS")
	for index, counter in ipairs(Report.counters) do
		local baseline = y + 32 + index * 26
		local change = Report.Change(counter)
		canvas:Text(counter, x + 214, baseline, "text", "label2", 1)
		canvas:Text(tostring(stats.counters[counter] or 0), x + 234, baseline, "text", "label")
		if change > 0 then
			for row = 0, 9 do
				canvas:Rect(x + 296 - row // 2, baseline - 11 + row, row // 2 * 2 + 1, 1, "up")
			end
			canvas:Text(tostring(change), x + 308, baseline, "tiny", "up")
		else
			canvas:Rect(x + 291, baseline - 6, 11, 2, "label2")
		end
	end
	canvas:Text("Prizm", x + width // 2, height + 28 - 40, "text", "label", 0.5)
	canvas:Text(table.concat(Report.Times(hourSeconds, 2), " - ") .. ", " .. os.date("%d.%m.%Y", stats.time),
		x + width // 2, height + 28 - 16, "text", "yellow", 0.5)
	return "\137PNG\r\n\26\n"
		.. pngChunk("IHDR", string.pack(">I4I4BBBBB", canvas.width, canvas.height, 8, 2, 0, 0, 0))
		.. pngChunk("IDAT", deflate(canvas.pixels, canvas.stride))
		.. pngChunk("IEND", "")
end
