function Gui.Notify(text, text2)
	Console.log(text .. ":", (string.gsub(text2, "\n", " ")))
	local old = screenGui:FindFirstChild("Tooltip")
	if old then
		old:Destroy()
	end
	local toast = Menu.New("Frame", {
		Name = "Tooltip",
		AnchorPoint = Vector2.new(0.5, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0.5, 0, 0, if Settings.look.animations then -110 else 14),
		Size = UDim2.new(0, math.min(360, (screenGui.AbsoluteSize.X - 24) / Menu.scale), 0, 0),
		ZIndex = 30,
		Parent = screenGui,
	}, { BackgroundColor3 = "popup" })
	Menu.Round(toast, 20)
	Menu.New("UIStroke", { Thickness = 1, Parent = toast }, { Color = "edge" })
	Menu.New("UIPadding", {
		PaddingTop = UDim.new(0, 11), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18),
		Parent = toast,
	})
	Menu.New("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder, Parent = toast })
	Menu.Text(Gui.Translate(text), 18, "label", "SemiBold", {
		Size = UDim2.new(1, 0, 0, 21),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = toast,
	})
	Menu.Text((string.gsub(Gui.Translate(text2), "\n", " ")), 16, "label", "Regular", {
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 18),
		TextWrapped = true,
		Parent = toast,
	})
	Menu.Animate(toast, { Position = UDim2.new(0.5, 0, 0, 14) }, 0.4)
	Threads:Add("Tooltip", function()
		task.wait(4)
		Menu.Animate(toast, { Position = UDim2.new(0.5, 0, 0, -110) }, 0.4)
		Menu.Fade(toast, false, 0.3)
		task.wait(0.4)
		toast:Destroy()
	end)
end

function Gui.SetStats(values)
	for name, value in pairs(values) do
		Menu.stats[name] = value
	end
	for _, refresh in pairs(Menu.stats.views) do
		refresh()
	end
	Menu.UpdateIsland()
end

function Gui.ChangeLanguage(_, instant)
	local function change()
		Gui.RefreshTexts()
		Menu.Render()
		Menu.UpdateIsland()
	end

	if instant then
		change()
		return
	end
	Menu.After(0.2, function()
		Menu.Fade(shell, false, 0.14, "TextLabel")
		Menu.After(0.14, function()
			change()
			Menu.Fade(shell, true, 0.3, "TextLabel")
		end)
	end)
end

function Menu.ApplyScale(scale)
	Menu.scale = scale
	for _, root in ipairs({ window, island, roundButton, consoleFrame }) do
		Menu.Rescale(root)
	end
	for _, resize in ipairs(Menu.resizers) do
		resize()
	end
	layIsland()
end

function Menu.Resize(scale)
	local size, position = window.Size, window.Position
	local ratio = scale / Menu.scale
	local scroll = Menu.page.CanvasPosition.Y * ratio
	Menu.page:Destroy()
	Menu.page = nil
	Menu.ApplyScale(scale)
	window.Size = Pixels(0, math.round(size.X.Offset * ratio), 0, math.round(size.Y.Offset * ratio))
	if touch or window.Size.X.Offset > screenGui.AbsoluteSize.X - 16 or window.Size.Y.Offset > screenGui.AbsoluteSize.Y - 16 then
		Menu.Fit()
	end
	window.Position = clampWindow(window.Position)
	Menu.Layout(true)
	Menu.Render()
	local page = Menu.page
	if scroll > 0 then
		page:GetPropertyChangedSignal("AbsoluteCanvasSize"):Once(function()
			page.CanvasPosition = Vector2.new(0, scroll)
		end)
	end
	Menu.MoveHighlight(true)
	if Menu.open then
		local new = window.Size
		Menu.Animate(shell, {
			Position = Pixels(
				0, position.X.Offset - window.Position.X.Offset + (new.X.Offset - size.X.Offset) / 2,
				0, position.Y.Offset - window.Position.Y.Offset + (new.Y.Offset - size.Y.Offset) / 2
			),
			Size = size,
		}, 0, true)
		Menu.MoveShell(true, 0.36)
	else
		Menu.FollowDock()
	end
end

function Gui.ChangeSize(_, instant)
	if instant or not Menu.page then
		return
	end
	if not Menu.open then
		Menu.Resize(Menu.ReadScale())
		return
	end
	local change = {}
	Menu.change = change

	local function after(duration, callback)
		Menu.After(duration, function()
			if Menu.change == change then
				callback()
			end
		end)
	end

	after(0.16, function()
		Menu.Fade(content, false, 0.12)
	end)
	Menu.After(0.28, function()
		if Menu.ReadScale() == Menu.scale then
			return
		end
		if Menu.open then
			content.Visible = false
			Menu.resizing = true
		end
		Menu.Resize(Menu.ReadScale())
	end)
	after(0.5, function()
		content.Visible = true
		Menu.Fade(content, true, 0.24)
	end)
	after(0.66, function()
		Menu.resizing = nil
		Menu.settled = true
		Menu.HoldContent()
	end)
end

function Gui.ChangeLook()
	Menu.RefreshColors()
	placeDocks()
end

Gui.UpdateDock = Menu.UpdateDock
Menu.ApplyScale(Menu.ReadScale())
Menu.made[consoleFrame] = nil
Menu.Fit()
placeDocks()
Menu.RefreshColors(true)
Connections:Add("menusize", safeGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	Menu.ClosePopup()
	Menu.Fit()
	placeDocks()
	Menu.FollowDock()
end))
Threads:Add("Menu", function()
	while task.wait(historyStep) do
		table.insert(Menu.history, Menu.stats.rate)
		Menu.samples += 1
		if #Menu.history > 120 then
			table.remove(Menu.history, 1)
		end
		if Settings.look.theme == "Auto" then
			local dark = Menu.dark
			Menu.LoadColors()
			if Menu.dark ~= dark then
				Menu.RefreshColors()
			end
		end
	end
end)
