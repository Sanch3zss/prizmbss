Report = {
	step = 5,
	stats = {
		samples = {}, growth = {}, activityTime = { 0, 0, 0 }, nectars = {}, planters = {}, counters = {},
		honey = 0, total = 0, time = 0, sampled = 0,
	},
	activities = { { "Gather", "green" }, { "Convert", "orange" }, { "Other", "gray" } },
	levels = {
		{ name = "blueboost", title = "Blue Boost", icon = "1442863423", color = "blue", tile = { 30, 62, 98 }, limit = 10 },
		{ name = "redboost", title = "Red Boost", icon = "1442859163", color = "red", tile = { 98, 34, 36 }, limit = 10 },
		{ name = "haste", title = "Haste", icon = "65867881", color = "gray", tile = { 222, 222, 226 }, limit = 10 },
		{ name = "focus", title = "Focus", icon = "1629649299", color = "green", tile = { 22, 150, 40 }, limit = 10 },
		{ name = "bombcombo", title = "Bomb Combo", icon = "1442725244", color = "gray", tile = { 20, 20, 22 }, limit = 10 },
		{ name = "balloonaura", title = "Balloon Aura", icon = "8083447646", color = "indigo", tile = { 58, 82, 190 }, limit = 10 },
		{ name = "inspire", title = "Inspire", icon = "2000457501", color = "yellow", tile = { 214, 176, 0 }, limit = 15 },
		{ name = "precision", title = "Precision", icon = "8172818074", color = "purple", tile = { 124, 58, 168 }, limit = 10 },
	},
	marks = {
		{ name = "honeymark", title = "Honey Mark", icon = "2499514197", color = "yellow", tile = { 46, 74, 46 } },
		{ name = "pollenmark", title = "Pollen Mark", icon = "2499540966", color = "orange", tile = { 46, 74, 46 } },
		{ name = "festivemark", title = "Festive Mark", icon = "6077288982", color = "red", tile = { 34, 92, 56 } },
		{ name = "popstar", title = "Pop Star", icon = "5101328809", color = "blue", tile = { 24, 62, 86 } },
		{ name = "scorchingstar", title = "Scorching Star", icon = "5101329167", color = "red", tile = { 82, 34, 24 }, optional = true },
		{ name = "gummystar", title = "Gummy Star", icon = "5101329457", color = "pink", tile = { 74, 40, 84 }, optional = true },
		{ name = "guiding", title = "Guiding Star", icon = "5101691186", color = "yellow", tile = { 60, 58, 92 }, optional = true },
		{ name = "melody", title = "Melody", icon = "253828517", color = "gray", tile = { 20, 20, 22 } },
		{ name = "bear", title = "Bear Morph", icon = "1472425802", color = "brown", tile = { 172, 122, 66 } },
		{ name = "babylove", title = "Baby Love", icon = "1472256444", color = "teal", tile = { 146, 212, 214 } },
		{ name = "jbshare", title = "Jelly Beans", icon = "3080919019", color = "pink", tile = { 226, 190, 236 }, optional = true },
		{ name = "flameheat", title = "Flame Heat", icon = "4097473201", color = "red", tile = { 196, 60, 30 }, optional = true },
		{ name = "reindeerfetch", title = "Reindeer Fetch", icon = "6077286858", color = "brown", tile = { 34, 92, 56 }, optional = true },
	},
	current = {
		{ name = "clock", icon = "247421299", tile = { 226, 164, 44 } },
		{ name = "blessing", icon = "8083443467", tile = { 58, 82, 190 } },
		{ name = "bloat", icon = "5144723635", tile = { 40, 96, 176 } },
		{ name = "tideblessing", icon = "7052520309", tile = { 74, 132, 184 } },
		{ name = "mondo", icon = "4866023853", tile = { 214, 178, 186 } },
	},
	nectars = {
		{ "Comforting", "COM", "blue" }, { "Motivating", "MOT", "purple" }, { "Satisfying", "SAT", "pink" },
		{ "Refreshing", "REF", "green" }, { "Invigorating", "INV", "red" },
	},
	counters = {
		"Quests Done", "Total Boss Kills", "Total Sprouts", "Total Windy Kills", "Total Planters", "Total Bug Kills", "Disconnects",
		"Total Vicious Kills", "Total Anomalies", "Collected Tickets",
	},
	colors = {
		window = { 16, 16, 17 }, panel = { 38, 37, 41 }, plot = { 27, 27, 29 }, grid = { 48, 48, 51 }, track = { 66, 65, 70 },
		label = { 255, 255, 255 }, label2 = { 178, 178, 184 }, green = { 160, 248, 112 }, orange = { 255, 196, 64 },
		gray = { 150, 162, 182 }, blue = { 84, 164, 240 }, indigo = { 92, 116, 236 }, red = { 236, 82, 78 }, yellow = { 250, 226, 40 },
		purple = { 178, 132, 226 }, pink = { 232, 150, 190 }, brown = { 168, 108, 60 }, teal = { 112, 186, 192 }, up = { 40, 226, 70 },
	},
	planterIcons = {
		["Paper Planter"] = "rbxassetid://8310368347",
		["Ticket Planter"] = "rbxassetid://8346910600",
		["Sticker Planter"] = "rbxassetid://15742519363",
		["Festive Planter"] = "rbxassetid://8310370747",
		["Plastic Planter"] = "rbxassetid://8284642158",
		["Candy Planter"] = "rbxassetid://8284643507",
		["Red Clay Planter"] = "rbxassetid://8284644329",
		["Blue Clay Planter"] = "rbxassetid://8284645953",
		["Tacky Planter"] = "rbxassetid://8284648621",
		["Pesticide Planter"] = "rbxassetid://8284650236",
		["Petal Planter"] = "rbxassetid://8284657454",
		["Heat-Treated Planter"] = "rbxassetid://8284652694",
		["Hydroponic Planter"] = "rbxassetid://8284655951",
		["The Planter Of Plenty"] = "rbxassetid://8310373847",
	},
}

function Report.Curve(points)
	local count = #points
	local slopes = {}
	for index = 1, count do
		local before = (points[index] or 0) - (points[index - 1] or points[index])
		local after = (points[index + 1] or points[index]) - points[index]
		slopes[index] = if before * after > 0 then 2 * before * after / (before + after) else 0
	end
	return function(ratio)
		local place = math.clamp(ratio, 0, 1) * (count - 1) + 1
		local index = math.floor(place)
		local value = points[index] or 0
		local following = points[index + 1]
		if not following then
			return value
		end
		local t = place - index
		return value + (following - value) * t * t * (3 - 2 * t) + (slopes[index] * (1 - t) - slopes[index + 1] * t) * t * (1 - t)
	end
end

function Report.Smooth(points)
	local size = math.max(math.ceil(#points / 60), 1)
	local averages = {}
	for last = #points, 1, -size do
		local total, count = 0, 0
		for index = math.max(last - size + 1, 1), last do
			total += points[index]
			count += 1
		end
		table.insert(averages, 1, total / count)
	end
	local smooth = {}
	for index, average in ipairs(averages) do
		smooth[index] = ((averages[index - 1] or average) + average * 2 + (averages[index + 1] or average)) / 4
	end
	return smooth
end

function Report.Activity(ratio)
	local samples = Report.stats.samples
	local sample = samples[math.clamp(math.ceil(ratio * #samples), 1, #samples)]
	return Report.activities[sample.activity][2]
end

function Report.HoneyRate()
	local points, peak = {}, 0
	for index, sample in ipairs(Report.stats.samples) do
		points[index] = sample.honey / Report.step
	end
	points = Report.Smooth(points)
	for _, point in ipairs(points) do
		peak = math.max(peak, point)
	end
	return Report.Curve(points), peak
end

function Report.Backpack()
	local points = {}
	for index, sample in ipairs(Report.stats.samples) do
		points[index] = sample.backpack
	end
	return Report.Curve(Report.Smooth(points))
end

function Report.HourGrowth()
	local stats = Report.stats
	local points = { [#stats.samples + 1] = stats.total }
	for index = #stats.samples, 1, -1 do
		points[index] = points[index + 1] - stats.samples[index].honey
	end
	return Report.Curve(points), points[1], math.max(stats.total, points[1] + 1)
end

function Report.SessionGrowth()
	local stats = Report.stats
	local points = {}
	for index, entry in ipairs(stats.growth) do
		points[index] = stats.total - stats.honey + entry.honey
	end
	table.insert(points, stats.total)
	return Report.Curve(points), points[1], math.max(stats.total, points[1] + 1)
end

function Report.HourTotals()
	local honey, activityTime = 0, { 0, 0, 0 }
	for _, sample in ipairs(Report.stats.samples) do
		honey += sample.honey
		activityTime[sample.activity] += Report.step
	end
	return honey, activityTime
end

function Report.Times(seconds, count)
	local texts = {}
	for index = 1, count do
		texts[index] = os.date(if seconds < 900 then "%H:%M:%S" else "%H:%M", math.floor(Report.stats.time - seconds * (count - index) / (count - 1)))
	end
	return texts
end

function Report.Change(counter)
	local stats = Report.stats
	local hourAgo = stats.growth[#stats.growth - 59]
	return (stats.counters[counter] or 0) - (hourAgo and hourAgo.counters[counter] or 0)
end

function Report.Rows(list)
	local samples = Report.stats.samples
	local rows = {}
	for _, buff in ipairs(list) do
		local points, total, active, peak = {}, 0, 0, 0
		for index, sample in ipairs(samples) do
			local amount = sample.buffs[buff.name]
			points[index] = amount or 0
			total += amount or 0
			active += if amount then 1 else 0
			peak = math.max(peak, amount or 0)
		end
		if active > 0 or not buff.optional then
			local limit = math.max(buff.limit or 1, math.ceil(peak))
			local curve = Report.Curve(Report.Smooth(points))
			table.insert(rows, {
				buff = buff, limit = limit, average = total / math.max(#samples, 1), uptime = active / math.max(#samples, 1),
				points = points,
				height = function(ratio)
					return curve(ratio) / limit
				end,
			})
		end
	end
	return rows
end

function Report.Form(payload, image)
	local boundary = "PrizmStatistics"
	return "multipart/form-data; boundary=" .. boundary, table.concat({
		"--" .. boundary,
		'Content-Disposition: form-data; name="payload_json"',
		"Content-Type: application/json",
		"",
		payload,
		"--" .. boundary,
		'Content-Disposition: form-data; name="files[0]"; filename="statistics.png"',
		"Content-Type: image/png",
		"",
		image,
		"--" .. boundary .. "--",
		"",
	}, "\r\n")
end

function Report.Spans(points)
	local spans = {}
	local first
	for index = 1, #points + 1 do
		local active = (points[index] or 0) > 0
		if active and not first then
			first = index
		elseif first and not active then
			table.insert(spans, { (first - 1) / #points, (index - 1) / #points })
			first = nil
		end
	end
	return spans
end
