function Menu.LoadColors()
	local theme = Settings.look.theme
	local hour = os.date("*t").hour
	Menu.dark = theme == "Dark" or theme == "Auto" and (hour < 7 or hour >= 20)
	Menu.colors = {}
	for name, color in pairs(themes[if Menu.dark then "Dark" else "Light"]) do
		Menu.colors[name] = { Color3.fromRGB(color[1], color[2], color[3]), 1 - color[4] }
	end
	local accent = accents[Settings.look.accent] or accents.Blue
	local tint = Color3.fromRGB(table.unpack(accent[if Menu.dark then 2 else 1]))
	Menu.colors.tint = { tint, 0 }
	Menu.colors.tintArea = { tint, 0.84 }
	Menu.colors.tintText = { Color3.fromRGB(table.unpack(accent[if Menu.dark then 4 else 3])), 0 }
	Menu.colors.onTint = { if accent.dark then Color3.new(0, 0, 0) else Color3.new(1, 1, 1), 0 }
	Menu.colors.clear = { Menu.colors.fill2[1], 1 }
end

function Menu.Animate(object, goal, duration, instant)
	local tweens = Menu.tweens[object]
	if instant or not Settings.look.animations then
		for property, value in pairs(goal) do
			if tweens and tweens[property] then
				tweens[property]:Cancel()
			end
			object[property] = value
		end
		return
	end
	if not tweens then
		tweens = {}
		Menu.tweens[object] = tweens
	end
	for property, value in pairs(goal) do
		local info = TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local tween = TweenService:Create(object, info, { [property] = value })
		tweens[property] = tween
		tween.Completed:Once(function()
			if tweens[property] == tween then
				tweens[property] = nil
				if not next(tweens) and Menu.tweens[object] == tweens then
					Menu.tweens[object] = nil
				end
			end
		end)
		tween:Play()
	end
end

function Menu.After(duration, callback)
	if not Settings.look.animations then
		callback()
		return
	end
	task.delay(duration, function()
		if _G.prizm == screenGui then
			callback()
		end
	end)
end

function Menu.Paint(object, colors, instant)
	Menu.paints[object] = colors
	local goal = {}
	for property, name in pairs(colors) do
		local color = Menu.colors[name]
		goal[property] = color[1]
		if transparencies[property] then
			goal[transparencies[property]] = color[2]
		end
	end
	Menu.Animate(object, goal, 0.35, instant)
end

function Menu.New(class, properties, colors)
	local object = Instance.new(class)
	if not string.find(class, "^UI") and class ~= "Path2D" then
		object.BorderSizePixel = 0
		object.BackgroundTransparency = 1
	end
	if class == "TextButton" then
		object.AutoButtonColor = false
		object.Text = ""
	end
	for name, value in pairs(properties) do
		if name ~= "Parent" then
			object[name] = if name == "TextSize" then math.round(value * Menu.scale) else value
		end
	end
	Menu.made[object] = properties
	if colors then
		Menu.Paint(object, colors, true)
	end
	object.Destroying:Connect(function()
		Menu.made[object] = nil
		Menu.paints[object] = nil
	end)
	object.Parent = properties.Parent
	return object
end

function scaledInset(size, position)
	if size.Scale == 1 and position and position.Offset > 0 and size.Offset == -2 * position.Offset then
		return -2 * Menu.Scaled(position.Offset)
	end
	return Menu.Scaled(size.Offset)
end

function Menu.Rescale(root)
	local objects = root:GetDescendants()
	table.insert(objects, root)
	for _, object in ipairs(objects) do
		local made = Menu.made[object]
		for name, value in pairs(made or {}) do
			if name == "TextSize" then
				object.TextSize = math.round(value * Menu.scale)
			elseif name == "Position" or name == "CanvasSize" then
				object[name] = UDim2.new(value.X.Scale, value.X.Offset, value.Y.Scale, value.Y.Offset)
			elseif name == "Size" then
				local position = made.Position
				object.Size = Pixels(
					value.X.Scale, scaledInset(value.X, position and position.X),
					value.Y.Scale, scaledInset(value.Y, position and position.Y)
				)
			elseif name == "CornerRadius" or string.find(name, "^Padding") then
				object[name] = UDim.new(value.Scale, value.Offset)
			end
		end
	end
end

function Menu.Build(create)
	local scale = Menu.scale
	Menu.scale = 1
	local root = create()
	Menu.scale = scale
	Menu.Rescale(root)
	return root
end

function Menu.Wide(inset, y, height)
	return Pixels(1, -2 * Menu.Scaled(inset), y, Menu.Scaled(height))
end

function Menu.Round(object, radius)
	return Menu.New("UICorner", { CornerRadius = UDim.new(0, radius), Parent = object })
end

function Menu.Fade(root, visible, duration, class, keep, whole)
	local objects = root:GetDescendants()
	local top = root.AbsolutePosition.Y
	local bottom = top + root.AbsoluteSize.Y
	table.insert(objects, root)
	for _, object in ipairs(objects) do
		local box = if object:IsA("GuiObject") then object else object:FindFirstAncestorWhichIsA("GuiObject")
		local outside = not whole and (box.AbsolutePosition.Y > bottom or box.AbsolutePosition.Y + box.AbsoluteSize.Y < top)
		if class and not object:IsA(class) or outside then
			continue
		end
		local goal = {}
		local colors = Menu.paints[object]
		if colors then
			for property, name in pairs(colors) do
				if transparencies[property] then
					goal[transparencies[property]] = if visible then Menu.colors[name][2] else 1
				end
			end
		elseif object:IsA("ImageLabel") then
			goal.ImageTransparency = if visible then 0 else 1
		end
		if object:IsA("ScrollingFrame") then
			goal.ScrollBarImageTransparency = if visible then 0.5 else 1
		end
		if visible and not keep then
			for property in pairs(goal) do
				object[property] = 1
			end
		end
		if next(goal) then
			Menu.Animate(object, goal, duration)
		end
	end
end
