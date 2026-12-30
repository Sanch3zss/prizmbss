function clampWindow(position)
	local screen, size = screenGui.AbsoluteSize, window.Size
	local halfWidth, halfHeight = size.X.Offset / 2, size.Y.Offset / 2
	return Pixels(
		0, math.clamp(position.X.Offset, 60 - halfWidth, screen.X - 60 + halfWidth),
		0, math.clamp(position.Y.Offset, halfHeight, screen.Y - 52 + halfHeight)
	)
end

Menu.Draggable(sideBar, window, clampWindow)
Menu.Draggable(nav, window, clampWindow)
if not touch then
	Menu.Draggable(rail, window, clampWindow)
end
Menu.Draggable(titleButton, window, clampWindow, nil, function()
	if not titleArrow.Visible then
		return
	end
	local tab = Menu.tab
	local folders = {}
	for _, folder in ipairs(tab.folders) do
		if folder ~= tab.main and folder.visible then
			table.insert(folders, folder)
		end
	end
	local rowHeight = Menu.Scaled(if touch then 44 else 34)
	Menu.Popup(titleButton, #folders * rowHeight + Menu.Scaled(10), function(frame)
		local list = Menu.PopupList(frame, 0, rowHeight, #folders)
		for index, folder in ipairs(folders) do
			local row, check = Menu.PopupRow(list, index, rowHeight, Gui.Translate(folder.title))
			check.Visible = folder == tab.folder
			row.MouseButton1Click:Connect(function()
				Menu.ClosePopup()
				tab.folder = folder
				Menu.Render()
			end)
		end
	end, true)
end)
function Menu.ContentHeight()
	local list = rail.CanvasSize.Y.Offset
	local layout = Menu.page and Menu.page:FindFirstChildOfClass("UIListLayout")
	local filled = (if layout then layout.AbsoluteContentSize.Y else Menu.Scaled(520)) + Menu.Scaled(4) + Menu.Scaled(24)
	if not Menu.narrow then
		filled = math.max(filled, list)
	elseif not Menu.inside then
		filled = list
	end
	return math.clamp(nav.Size.Y.Offset + filled, Menu.Scaled(300), 900)
end

grip.InputBegan:Connect(function(input)
	if not isPress(input) then
		return
	end
	local from, size, position = input.Position, window.Size, window.Position
	local left, top = position.X.Offset - size.X.Offset / 2, position.Y.Offset - size.Y.Offset / 2
	Menu.Drag(input, function(moved)
		local width = math.clamp(size.X.Offset + moved.X - from.X, Menu.Scaled(340), 1200)
		local highest = math.max(Menu.ContentHeight(), size.Y.Offset)
		local height = math.clamp(size.Y.Offset + moved.Y - from.Y, Menu.Scaled(300), highest)
		window.Size = Pixels(0, math.round(width), 0, math.round(height))
		window.Position = Pixels(0, left + width / 2, 0, top + height / 2)
		Menu.Layout()
	end)
end)

safeGui = create("ScreenGui", { ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, Parent = screenGui.Parent })
table.insert(Templates, safeGui)

function Menu.Fit()
	local screen = safeGui.AbsoluteSize
	local offset = safeGui.AbsolutePosition - screenGui.AbsolutePosition
	local width, height = math.min(Menu.Scaled(860), screen.X - 16), Menu.Scaled(600)
	local x, y = screen.X / 2, screen.Y / 2
	if screen.Y < 500 then
		height = screen.Y - 16
	elseif screen.X < 900 or screen.Y < 640 then
		height = math.min(if screen.X < 600 then 760 else height, screen.Y - 16)
	elseif screen.X > 1180 then
		x = math.max(width / 2 + 16, (screen.X - 250) / 2)
	end
	window.Size = Pixels(0, math.round(width), 0, math.round(height))
	window.Position = Pixels(0, math.round(x + offset.X), 0, math.round(y + offset.Y))
	Menu.Layout()
end

island = Menu.New("TextButton", {
	Name = "Island",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.new(0, 200, 0, 44),
	Visible = false,
	ZIndex = 4,
	Parent = screenGui,
})
ring = Menu.New("Frame", { Name = "Ring", Parent = island })
Menu.Round(ring, 12)
ringStrokes = { Menu.New("UIStroke", { Parent = ring }, { Color = "fill" }) }
ringArcs = {}
ringGradients = {}
for index = 1, 2 do
	local half = Menu.New("Frame", {
		ClipsDescendants = true,
		Parent = ring,
	})
	local arc = Menu.New("Frame", { Parent = half })
	ringArcs[index] = { half = half, arc = arc }
	Menu.Round(arc, 12)
	local stroke = Menu.New("UIStroke", { Parent = arc }, { Color = "tint" })
	table.insert(ringStrokes, stroke)
	ringGradients[index] = Menu.New("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.501, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = stroke,
	})
end

function sizeRing()
	local size, width = Menu.Scaled(24), math.round(4 * Menu.scale)
	local margin = width + 1
	ring.Position = Pixels(0, Menu.Scaled(10), 0.5, -size / 2)
	ring.Size = Pixels(0, size, 0, size)
	for index, parts in ipairs(ringArcs) do
		parts.half.Position = Pixels(if index == 1 then 0.5 else 0, if index == 1 then 0 else -margin, 0, -margin)
		parts.half.Size = Pixels(0.5, margin, 1, margin * 2)
		parts.arc.Position = Pixels(0, if index == 1 then -size / 2 else margin, 0, margin)
		parts.arc.Size = Pixels(0, size, 0, size)
	end
	for _, stroke in ipairs(ringStrokes) do
		stroke.Thickness = width
	end
end

sizeRing()
table.insert(Menu.resizers, sizeRing)
islandText = Menu.Text("", 18, "label", "SemiBold", { Position = UDim2.new(0, 46, 0, 0), Size = UDim2.new(0, 0, 1, 0), Parent = island })
islandRate = Menu.Text("", 18, "label2", "Regular", { Size = UDim2.new(0, 0, 1, 0), Parent = island })

function layIsland()
	local textWidth = islandText.TextBounds.X
	islandRate.Position = Pixels(0, Menu.Scaled(56) + textWidth, 0, 0)
	island.Size = Pixels(0, math.ceil((Menu.Scaled(72) + textWidth + islandRate.TextBounds.X) / 2) * 2, 0, Menu.Scaled(44))
end

islandText:GetPropertyChangedSignal("TextBounds"):Connect(layIsland)
islandRate:GetPropertyChangedSignal("TextBounds"):Connect(layIsland)

roundButton = Menu.New("TextButton", {
	Name = "Button",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.new(0, 44, 0, 44),
	Visible = false,
	ZIndex = 4,
	Parent = screenGui,
})
local prismIcon = loadCustomIcon("icon.png", "prizm_icon.png")
if prismIcon then
	Menu.Icon(prismIcon, 30, nil, {
		ResampleMode = Enum.ResamplerMode.Pixelated,
		Parent = roundButton,
	})
else
	Menu.Icon(icons.menu, 22, "label", { Parent = roundButton })
end

function clampDock(position)
	local screen = screenGui.AbsoluteSize
	return Pixels(0, math.clamp(position.X.Offset, 28, screen.X - 28), 0, math.clamp(position.Y.Offset, 28, screen.Y - 28))
end

function placeDocks()
	local look, screen = Settings.look, screenGui.AbsoluteSize
	local islandPosition, buttonPosition = look.island, look.button
	island.Position = clampDock(Pixels(
		0, if islandPosition then islandPosition.x else screen.X / 2, 0, if islandPosition then islandPosition.y else 36
	))
	roundButton.Position = clampDock(Pixels(
		0, if buttonPosition then buttonPosition.x else 36, 0, if buttonPosition then buttonPosition.y else screen.Y / 2
	))
end

for key, dock in pairs({ island = island, button = roundButton }) do
	Menu.Draggable(dock, dock, clampDock, function()
		Settings.look[key] = { x = math.round(dock.Position.X.Offset), y = math.round(dock.Position.Y.Offset) }
		saveConfig()
	end, function()
		Menu.SetOpen(true)
	end)
end

function Menu.MoveShell(open, duration, instant)
	local goal = { Position = UDim2.new(), Size = UDim2.new(1, 0, 1, 0) }
	if not open then
		local dock = if Settings.misc.mobiletoggle then roundButton else island
		goal.Position = Pixels(
			0, math.round(dock.Position.X.Offset - dock.Size.X.Offset / 2 - window.Position.X.Offset + window.Size.X.Offset / 2),
			0, math.round(dock.Position.Y.Offset - dock.Size.Y.Offset / 2 - window.Position.Y.Offset + window.Size.Y.Offset / 2)
		)
		goal.Size = dock.Size
	end
	Menu.Animate(shell, goal, duration, instant)
end

function Menu.FollowDock()
	if not Menu.open then
		Menu.MoveShell(false, 0.3, Menu.settled)
	end
end

for _, dock in ipairs({ island, roundButton }) do
	dock:GetPropertyChangedSignal("Position"):Connect(Menu.FollowDock)
	dock:GetPropertyChangedSignal("Size"):Connect(Menu.FollowDock)
end

function Menu.SetOpen(open)
	if Menu.open == open then
		return
	end
	Menu.ClosePopup()
	Menu.resizing = nil
	Menu.open = open
	Menu.settled = false
	local change = {}
	Menu.change = change
	local dock = if Settings.misc.mobiletoggle then roundButton else island

	local function after(duration, callback)
		Menu.After(duration, function()
			if Menu.change == change then
				callback()
			end
		end)
	end

	window.Active = open
	Menu.MoveShell(open, 0.46)
	Menu.Paint(shell, { BackgroundColor3 = if open then "window" else "plate" })
	Menu.Animate(shellCorner, { CornerRadius = UDim.new(0, if open then 20 else 22) }, 0.46)
	if open then
		after(0.16, function()
			local shown = content.Visible
			content.Visible = true
			sideClip.Visible = not Menu.narrow
			Menu.Fade(content, true, 0.3, nil, shown)
			Menu.Fade(sidePlate, true, 0.3, nil, shown)
		end)
		for _, child in ipairs(dock:GetChildren()) do
			Menu.Fade(child, false, 0.12)
		end
		after(0.12, function()
			dock.Visible = false
		end)
	else
		Menu.Fade(content, false, 0.14)
		Menu.Fade(sidePlate, false, 0.14)
		after(0.14, function()
			content.Visible = false
			sideClip.Visible = false
		end)
		after(0.2, function()
			local shown = dock.Visible
			dock.Visible = true
			for _, child in ipairs(dock:GetChildren()) do
				Menu.Fade(child, true, 0.26, nil, shown)
			end
		end)
	end
	after(0.48, function()
		Menu.settled = true
	end)
end

function Menu.UpdateDock()
	island.Visible = not Menu.open and not Settings.misc.mobiletoggle
	roundButton.Visible = not Menu.open and Settings.misc.mobiletoggle
	Menu.FollowDock()
end

function Menu.UpdateIsland()
	local stats = Menu.stats
	islandText.Text = if stats.field and stats.doing == "Farming" then stats.field else Gui.Translate(stats.doing)
	islandRate.Text = shortNumber(stats.rate) .. Gui.Translate("/h")
	local backpack = Menu.Backpack()
	local angle = backpack * 360
	ringArcs[1].half.Visible = backpack >= 0.01
	ringArcs[2].half.Visible = backpack >= 0.51
	ringGradients[1].Rotation = math.clamp(angle, 0, 180)
	ringGradients[2].Rotation = math.clamp(angle, 180, 360)
end

function Menu.RefreshColors(instant)
	Menu.LoadColors()
	for object, colors in pairs(Menu.paints) do
		Menu.Paint(object, colors, instant)
	end
end
