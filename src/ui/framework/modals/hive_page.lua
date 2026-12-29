function Menu.HiveFront(cells)
	for _, entry in ipairs(cells) do
		local part = entry.cell:FindFirstChild("LevelPart")
		local gui = part and part:FindFirstChild("SurfaceGui")
		if gui then
			return part.CFrame:VectorToWorldSpace(Vector3.FromNormalId(gui.Face))
		end
	end
end

function Menu.HiveCells()
	local cells, byPosition = {}, {}
	for column = 1, 5 do
		for line = 1, 10 do
			local position = column .. "," .. line
			local cell = State.hive.Cells:FindFirstChild("C" .. position)
			local backplate = cell and cell:FindFirstChild("Backplate")
			if backplate then
				byPosition[position] = backplate.Position
				if cell:FindFirstChild("Faceplate") or not cell.CellLocked.Value then
					table.insert(cells, { cell = cell, position = position, x = column, y = if column % 2 == 0 then line + 0.5 else line })
				end
			end
		end
	end
	local first, across = byPosition["1,1"], byPosition["5,1"]
	local lines = 10
	while lines > 1 and not byPosition["1," .. lines] do
		lines -= 1
	end
	if not first or not across or lines == 1 then
		return cells
	end
	local step = (across - first) * Vector3.new(0.25, 0, 0.25)
	local height = math.abs(byPosition["1," .. lines].Y - first.Y) / (lines - 1)
	if height == 0 then
		return cells
	end
	local front = Menu.HiveFront(cells) or LocalPlayer.SpawnPos.Value.Position - byPosition["3,1"]
	local mirrored = Vector3.new(0, 1, 0):Cross(front):Dot(step) < 0
	for _, entry in ipairs(cells) do
		local offset = byPosition[entry.position] - first
		entry.x = offset:Dot(step) / step:Dot(step) * (if mirrored then -1 else 1)
		entry.y = offset.Y / height
	end
	return cells
end

function Menu.HivePage(page, setting, settingName)
	if not State.hive then
		Menu.EmptyText(page, "Nothing found")
		return
	end
	local beeColors = {
		Rascal = "Red", Bumble = "Blue", Cool = "Blue", Rad = "Red", Looker = "Skip", Bubble = "Blue",
		Rage = "Red", Frosty = "Blue", Bucko = "Blue", Riley = "Red", Fire = "Red", Diamond = "Blue",
		Shy = "Red", Demon = "Red", Ninja = "Blue", Carpenter = "Skip", Cobalt = "Blue",
		Crimson = "Red", Vicious = "Blue", Festive = "Red", Tadpole = "Blue", Spicy = "Red",
		Buoyant = "Blue", Precise = "Red",
	}
	local faceColors = {
		None = Color3.fromRGB(27, 42, 53),
		Red = Color3.fromRGB(234, 75, 71),
		Blue = Color3.fromRGB(91, 159, 237),
	}
	local cells = Menu.HiveCells()
	local left, right, top, bottom = math.huge, -math.huge, -math.huge, math.huge
	for _, entry in ipairs(cells) do
		left, right = math.min(left, entry.x), math.max(right, entry.x)
		top, bottom = math.max(top, entry.y), math.min(bottom, entry.y)
	end
	if #cells == 0 then
		Menu.EmptyText(page, "Nothing found")
		return
	end
	local size, step, inset = Menu.Scaled(44), Menu.Scaled(52), Menu.Scaled(12)
	local width = math.round((right - left) * step) + size + inset * 2
	local height = math.round((top - bottom) * step) + size + inset * 2
	local holder = Menu.New("Frame", { Size = Pixels(1, 0, 0, height), Parent = page })
	local comb = Menu.New("Frame", {
		Name = "Hive",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = Pixels(0.5, 0, 0, 0),
		Size = Pixels(0, width, 0, height),
		Parent = holder,
	}, { BackgroundColor3 = "group" })
	Menu.Round(comb, 18)
	for _, entry in ipairs(cells) do
		local cell = entry.cell
		local place = Pixels(0, inset + math.round((entry.x - left) * step), 0, inset + math.round((top - entry.y) * step))
		if not cell:FindFirstChild("Faceplate") then
			local empty = Menu.New("Frame", { Position = place, Size = UDim2.new(0, 44, 0, 44), Parent = comb }, { BackgroundColor3 = "fill2" })
			Menu.Round(empty, 12)
			continue
		end
		local position = entry.position
		local beeName = string.gsub(cell.CellType.Value, "Bee", "")
		local button = Menu.New("ImageButton", {
			Name = "Bee",
			AutoButtonColor = false,
			BackgroundColor3 = cell.Backplate.Color,
			BackgroundTransparency = 0,
			Image = ReplicatedStorage.BeeModels[beeName].FaceTexture.Texture,
			Position = place,
			Size = UDim2.new(0, 44, 0, 44),
			Parent = comb,
		})
		Menu.Round(button, 12)
		if beeColors[beeName] ~= "Skip" then
			button.ImageColor3 = faceColors[beeColors[beeName] or "None"]
		end
		local level = "1"
		for _, child in ipairs(cell:GetChildren()) do
			if child.Name == "LevelPart" and child.SurfaceGui.TextLabel.Text ~= "☢️" then
				level = child.SurfaceGui.TextLabel.Text
				break
			end
		end
		local badge = Menu.New("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.35,
			Position = UDim2.new(0, 2, 1, -2),
			Size = UDim2.new(0, if #level > 1 then 24 else 16, 0, 18),
			Parent = button,
		})
		Menu.Round(badge, 6)
		Menu.Text(level, 16, "onTint", "Bold", { Name = "Level", TextXAlignment = Enum.TextXAlignment.Center, Parent = badge })
		if cell:FindFirstChild("GiftedCell") then
			Menu.Icon(icons.star, 14, nil, {
				AnchorPoint = Vector2.new(0, 0),
				ImageColor3 = Color3.fromRGB(255, 229, 0),
				Position = UDim2.new(0, 3, 0, 3),
				Parent = button,
			})
		end
		if setting[settingName] == position then
			Menu.New("UIStroke", { Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = button }, { Color = "tint" })
		end
		button.MouseButton1Click:Connect(function()
			setting[settingName] = position
			saveConfig()
			Menu.GoBack()
		end)
	end
end
