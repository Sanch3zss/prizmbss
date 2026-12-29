function Menu.ValueRow(group, title, width, icon)
	local row = Menu.Row(group, Gui.Translate(title), { Width = width, Shrink = true, Icon = icon })
	return Menu.Text("", 18, "label2", "Regular", {
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row.controls,
	}), row
end

function Menu.BarRow(group, title, width, color, icon)
	local value, row = Menu.ValueRow(group, title, width, icon)
	local track = Menu.New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, -62, 0, 4),
		Parent = row.controls,
	}, { BackgroundColor3 = "fill" })
	Menu.Round(track, 2)
	local bar = Menu.New("Frame", { Size = UDim2.new(0, 0, 1, 0), Parent = track }, { BackgroundColor3 = color })
	Menu.Round(bar, 2)
	return function(ratio)
		value.Text = math.floor(ratio * 100) .. "%"
		Menu.Animate(bar, { Size = UDim2.new(ratio, 0, 1, 0) }, 0.5)
	end, row
end

function Menu.Card(group, height)
	local card = Menu.New("Frame", { Name = "Card", Size = UDim2.new(1, 0, 0, height), Parent = group.frame })
	table.insert(group.rows, { frame = card, separator = Menu.New("Frame", { Size = UDim2.new(), Parent = card }) })
	return card
end

function Menu.Figure(card, title, top, alignment)
	Menu.Text(Gui.Translate(title), 16, "label2", "Regular", {
		Position = UDim2.new(0, 16, 0, top),
		Size = Menu.Wide(16, 0, 18),
		TextXAlignment = alignment,
		Parent = card,
	})
	return Menu.Text("", 33, "label", "Bold", {
		Position = UDim2.new(0, 16, 0, top + 19),
		Size = Menu.Wide(16, 0, 34),
		TextXAlignment = alignment,
		Parent = card,
	})
end

function Menu.HomePage(page)
	local stats = Menu.stats
	local group = Menu.Group(page)
	local card = Menu.Card(group, 68)
	local honey = Menu.Figure(card, "Session honey", 12, Enum.TextXAlignment.Left)
	local rate = Menu.Figure(card, "per hour", 12, Enum.TextXAlignment.Right)
	local drawChart = Menu.Chart(card)
	local doing = Menu.ValueRow(group, "Doing", 300)
	local setBackpack = Menu.BarRow(group, "Backpack", 236, "tint")
	local uptime = Menu.ValueRow(group, "Uptime", 120)
	local server = Menu.ValueRow(group, "Server Uptime", 120)
	local statisticsRow = Menu.Row(group, Gui.Translate("Detailed statistics"), {
		Width = 20,
		Click = function()
			Menu.custom = { title = "Detailed statistics", build = Menu.StatisticsPage }
			Menu.Render("push")
		end,
	})
	Menu.PickControl(statisticsRow, icons.forward, function()
		return ""
	end)
	local stopItem = Menu.FindItem("Home/Home/Stop Everything")
	if stopItem then
		local row = Menu.Row(group, "", { Color = "red", Click = stopItem.toggle })
		local function refresh()
			row.label.Text = Gui.Translate(if stopItem.value then "Resume" else "Stop Everything")
			Menu.Paint(row.label, { TextColor3 = if stopItem.value then "tintText" else "red" }, true)
		end
		refresh()
		Menu.Bind(stopItem, row.frame, refresh)
	end
	local keyItem = Menu.FindItem("Home/Home/Stop Key")
	if keyItem and UserInputService.KeyboardEnabled then
		Menu.ItemRow(group, keyItem)
	end
	Menu.RefreshGroup(group)

	local favourites = Menu.Group(page, "Favourites")
	for _, id in ipairs(Settings.look.favourites or {}) do
		local item = Menu.FindItem(id)
		if item then
			Menu.ItemRow(favourites, item, true)
		end
	end
	if #favourites.rows == 0 then
		Menu.Row(favourites, Gui.Translate("Star any setting and it shows up here."), { TextSize = 16, Color = "label2" })
	end
	Menu.RefreshGroup(favourites)

	local function showFolder(title, header)
		for _, folder in ipairs(Menu.tab.folders) do
			if folder.title == title then
				local group = Menu.Group(page, header)
				for _, item in ipairs(folder.items) do
					Menu.ItemRow(group, item)
				end
				Menu.RefreshGroup(group)
			end
		end
	end

	showFolder("Better Combo", "Better Combo")
	local collected = Menu.Group(page, "Collected this session")
	local counts = {}
	for index, entry in ipairs(stats.items) do
		counts[index] = Menu.ValueRow(collected, entry.title, 90, Menu.ItemIcon(entry.title))
	end
	Menu.RefreshGroup(collected)

	showFolder("HUD", "On screen")

	local drawn = nil

	local function refresh()
		honey.Text = shortNumber(stats.honey)
		rate.Text = shortNumber(stats.rate)
		doing.Text = Menu.DoingText()
		uptime.Text = formatTime(stats.uptime)
		server.Text = formatTime(stats.server)
		setBackpack(Menu.Backpack())
		for index, label in ipairs(counts) do
			label.Text = "+" .. (stats.items[index].count or 0)
		end
		if drawn ~= Menu.samples then
			Menu.Animate(card, { Size = UDim2.new(1, 0, 0, if #Menu.history > 1 then 228 else 76) }, 0.3, drawn == nil)
			drawn = Menu.samples
			drawChart()
		end
	end

	refresh()
	Menu.Bind(stats, card, refresh)
end
