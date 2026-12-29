consoleFrame = Menu.New("Frame", {
	Name = "Console",
	Active = true,
	Position = UDim2.new(0, 16, 1, -consoleSize.Y - 16),
	Size = UDim2.new(0, consoleSize.X, 0, consoleSize.Y),
	Visible = false,
	ZIndex = 2,
	Parent = screenGui,
}, { BackgroundColor3 = "plate" })
Menu.Round(consoleFrame, 14)
Gui.SetText(Menu.Text("", 15, "label2", "SemiBold", {
	Position = UDim2.new(0, 14, 0, 0),
	Size = Menu.Wide(14, 0, 32),
	Parent = consoleFrame,
}), "Console")
scrollingFrame = Menu.New("ScrollingFrame", {
	AutomaticCanvasSize = Enum.AutomaticSize.XY,
	CanvasSize = UDim2.new(),
	ElasticBehavior = Enum.ElasticBehavior.Never,
	Position = UDim2.new(0, 14, 0, 32),
	ScrollBarImageTransparency = 0.5,
	ScrollBarThickness = 4,
	ScrollingDirection = Enum.ScrollingDirection.XY,
	Size = UDim2.new(1, -20, 1, -44),
	Parent = consoleFrame,
}, { ScrollBarImageColor3 = "label3" })
Menu.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = scrollingFrame })
consoleGrip = Menu.Grip(consoleFrame)
Menu.Draggable(consoleFrame, consoleFrame, function(position)
	return position
end)
consoleGrip.InputBegan:Connect(function(input)
	if isPress(input) then
		local from, size = input.Position, consoleFrame.Size
		Menu.Drag(input, function(position)
			consoleFrame.Size = Pixels(
				0, math.max(size.X.Offset + position.X - from.X, 280), 0, math.max(size.Y.Offset + position.Y - from.Y, 120)
			)
		end)
	end
end)

Console.visible = false

function Console.toggle(visible)
	Console.visible = visible
	consoleFrame.Visible = visible
end

function Console.size()
	return consoleFrame.AbsoluteSize, consoleFrame.AbsolutePosition
end

list2 = {}
list3 = {}

function Console.print(kind, textColor, ...)
	local list4 = { ... }
	local separator, concat, object
	if kind == "Table" then
		object = table.create(#list4)
		for i = 1, #list4 do
			local entry = list4[i]
			local list
			if type(entry) == "table" then
				list = entry
			else
				list = { entry }
			end
			object[i] = dumpTable(list)
		end
		separator = "\n"
		concat = table.concat
	else
		for i = 1, #list4 do
			list4[i] = tostring(list4[i])
		end
		separator = " "
		concat = table.concat
		object = list4
	end
	local text = concat(object, separator)
	local text2 = "[" .. os.date("%X") .. "] [" .. kind .. "] "
	local matches = scrollingFrame.CanvasPosition.Y >= scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y - 5
	for part in string.gmatch(text, "([^\n]+)") do
		local text = text2 .. part
		local textLabel = Menu.Text("", 15, textColor, "Regular", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, 17),
			Parent = scrollingFrame,
		})
		Gui.SetText(textLabel, text)
		table.insert(list3, textLabel)
		if #list3 > 30 then
			local oldest = table.remove(list3, 1)
			if not State.disconnect and Settings.webhook.enabled and Settings.webhook.console and Settings.webhook.url ~= "" then
				table.insert(list2, Gui.GetText(oldest))
				if #list2 >= 20 then
					local line = table.clone(list2)
					table.clear(list2)
					threadCount += 1
					Threads:Add(threadCount, function()
						Webhook.Send("Prizm Console", "```" .. table.concat(line, "\n") .. "```", true)
					end)
				end
			end
			oldest:Destroy()
		end
		text2 = ""
	end
	if matches then
		scrollingFrame.CanvasPosition = Vector2.new(0, scrollingFrame.AbsoluteCanvasSize.Y)
		return
	end
end

function Console.log(...)
	Console.print("Info", "label", ...)
end

function Console.debug(...)
	Console.print("Debug", "label", ...)
end

function Console.warn(...)
	Console.print("Warn", "warning", ...)
end

function Console.error(...)
	Console.print("Error", "red", ...)
end

function Console.table(...)
	Console.print("Table", "label", ...)
end
