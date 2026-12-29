window = Menu.New("Frame", {
	Name = "Window",
	Active = true,
	AnchorPoint = Vector2.new(0.5, 0.5),
	ZIndex = 3,
	Parent = screenGui,
})
mainWindow = window
Prizm.mainWindow = mainWindow
Menu.LoadColors()
shell = Menu.New("Frame", {
	Name = "Shell",
	ClipsDescendants = true,
	Size = UDim2.new(1, 0, 1, 0),
	Parent = window,
}, { BackgroundColor3 = "window" })
shellCorner = Menu.Round(shell, 20)
sideClip = Menu.New("Frame", { Name = "SideClip", ClipsDescendants = true, Parent = shell })
sidePlate = Menu.New("Frame", { Size = UDim2.new(1, 40, 1, 0), Parent = sideClip }, { BackgroundColor3 = "side" })
Menu.Round(sidePlate, 20)
content = Menu.New("Frame", {
	Name = "Content",
	Parent = shell,
})
side = Menu.New("Frame", { Name = "Side", Parent = content })
sideBar = Menu.New("Frame", { Active = true, Parent = side })
searchBox = Menu.SearchBox(sideBar, 32)
rail = Menu.New("ScrollingFrame", {
	Name = "Rail",
	ScrollBarThickness = 0,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	Parent = side,
})
highlight = Menu.New("Frame", {
	Name = "Highlight",
	ClipsDescendants = true,
	Position = UDim2.new(0, 12, 0, 0),
	Size = Menu.Wide(12, 0, 42),
	ZIndex = 2,
	Parent = rail,
}, { BackgroundColor3 = "tint" })
Menu.Round(highlight, 10)
highlightRows = Menu.New("Frame", { Size = UDim2.new(1, 0, 1, 0), Parent = highlight })
main = Menu.New("Frame", { Name = "Main", Parent = content })
nav = Menu.New("Frame", { Name = "Nav", Active = true, Parent = main })
pages = Menu.New("Frame", { Name = "Pages", ClipsDescendants = true, Parent = main })
backButton = Menu.New("TextButton", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Parent = nav })
Menu.Icon(icons.back, 22, "tintText", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Parent = backButton })
backText = Menu.Text("", 18, "tintText", "Regular", {
	Position = UDim2.new(0, 23, 0, 0),
	Size = UDim2.new(1, -23, 1, 0),
	TextTruncate = Enum.TextTruncate.AtEnd,
	Parent = backButton,
})
titleButton = Menu.New("TextButton", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Parent = nav,
})
titleText = Menu.Text("", 18, "label", "SemiBold", {
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = titleButton,
})
titleArrow = Menu.Icon(icons.down, 16, "label2", { AnchorPoint = Vector2.new(0, 0.5), Parent = titleButton })
titleText:GetPropertyChangedSignal("TextBounds"):Connect(function()
	titleArrow.Position = Pixels(0.5, titleText.TextBounds.X / 2 + Menu.Scaled(4), 0.5, 1)
end)

function Menu.ToolButton(parent, index, click)
	local button = Menu.New("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12 - (index - 1) * 40, 0.5, 0),
		Size = UDim2.new(0, 32, 0, 32),
		Parent = parent,
	}, { BackgroundColor3 = "fill2" })
	Menu.Round(button, 16)
	button.MouseEnter:Connect(function()
		Menu.Paint(button, { BackgroundColor3 = "fill" })
	end)
	button.MouseLeave:Connect(function()
		Menu.Paint(button, { BackgroundColor3 = "fill2" })
	end)
	button.MouseButton1Click:Connect(click)
	return button
end

Menu.Icon(icons.minus, 18, "label", {
	Parent = Menu.ToolButton(nav, 1, function()
		Menu.SetOpen(false)
	end),
})
sideMinus = Menu.ToolButton(sideBar, 1, function()
	Menu.SetOpen(false)
end)
Menu.Icon(icons.minus, 18, "label", { Parent = sideMinus })
grip = Menu.Grip(content)

function Menu.TabRow(tab, index, parent, color)
	local function place(row)
		row.Position = Pixels(0, if color == "label" then Menu.Scaled(12) else 0, 0, (index - 1) * Menu.Scaled(44))
		row.Size = if color == "label" then Menu.Wide(12, 0, 42) else UDim2.new(1, 0, 0, 42)
	end

	local row = Menu.Build(function()
		local row = Menu.New(if color == "label" then "TextButton" else "Frame", { Parent = parent })
		Menu.Icon(tab.image, 20, color, { Position = UDim2.new(0, 22, 0.5, 0), Parent = row })
		Gui.SetText(Menu.Text("", 18, color, "Regular", {
			Position = UDim2.new(0, 46, 0, 0),
			Size = UDim2.new(1, -66, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		}), tab.name)
		return row
	end)
	place(row)
	table.insert(Menu.resizers, function()
		place(row)
	end)
	return row
end

function Menu.MoveHighlight(instant)
	local index = table.find(Menu.tabs, Menu.tab)
	highlight.Visible = Menu.query == "" and not Menu.narrow
	Menu.Animate(highlight, { Position = Pixels(0, Menu.Scaled(12), 0, (index - 1) * Menu.Scaled(44)) }, 0.4, instant)
	Menu.Animate(highlightRows, { Position = Pixels(0, 0, 0, -(index - 1) * Menu.Scaled(44)) }, 0.4, instant)
end

function Menu.HoldContent()
	local left, top = shell.Position.X.Offset, shell.Position.Y.Offset
	content.Position = Pixels(0, -left, 0, -top)
	local side = Menu.sideWidth or 0
	if Menu.resizing then
		sideClip.Size = Pixels(side / window.Size.X.Offset, 0, 1, 0)
	else
		sideClip.Size = Pixels(0, math.max(side - left, 0), 1, 0)
	end
end

shell:GetPropertyChangedSignal("Position"):Connect(Menu.HoldContent)
