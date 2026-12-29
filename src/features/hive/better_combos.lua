do
	local function setupCombos()
		local combos, combosMenu, comboText, beeTypes, beeMutations, statCache, listVersion, allCombos
		local gameGrid, gridCombos, gridVersion
		local openList = nil
		local searchChanges = 0
		local query = ""
		local color, bee, boost, hive, sorting = nil, nil, nil, nil, nil
		local hiveStates = { "Can Build", "Need Levels", "One Bee Away" }
		local sortings = { "Closest To My Hive", "Lowest Level", "Highest Level", "Name" }
		local colors = {
			Red = Color3.fromRGB(243, 73, 45),
			Blue = Color3.fromRGB(59, 142, 209),
			White = Color3.fromRGB(255, 255, 255),
		}
		local darkColor = Color3.fromRGB(27, 42, 53)
		local flatSlots = { { 1, 1, "Basic" }, { 1, 2, "Basic" }, { 1, 3, "Basic" } }

		local function comboBoosts(combo)
			local boosts = {}
			for _, line in ipairs(comboText.GetLines(combo, false)) do
				if line.Kind ~= "Level" and not line.Negative then
					local text = string.gsub(line.Text, "^%[.-%]%s*", "")
					text = string.gsub(text, "^[%+%-xX]?%d[%d%.,]*%%?%s+", "")
					text = string.gsub(text, "%s*%([%d%+%-%.,]+%)$", "")
					boosts[text] = true
				end
			end
			return boosts
		end

		local function boostsColor(boosts)
			for name in pairs(boosts) do
				if string.find(name, "%f[%a]" .. color .. "%f[%A]") and (string.find(name, "Pollen") or string.find(name, "Gather")) then
					return true
				end
			end
			return false
		end

		local function comboBees(combo)
			local bees = {}
			for _, slot in ipairs(combo.Slots) do
				local needed = bees[slot[3]] or { total = 0, gifted = 0 }
				bees[slot[3]] = needed
				needed.total += 1
				needed.gifted += if slot.Gifted then 1 else 0
			end
			return bees
		end

		local function sortedNames(list)
			local names = {}
			for name in pairs(list) do
				table.insert(names, name)
			end
			table.sort(names)
			return names
		end

		local function matchesQuery(combo, boosts, bees)
			local text = string.lower(table.concat({
				combo.PlainName or combo.Name, table.concat(sortedNames(bees), " "), table.concat(sortedNames(boosts), " "),
			}, " "))
			for word in string.gmatch(string.lower(query), "%S+") do
				if not string.find(text, word, 1, true) then
					return false
				end
			end
			return true
		end

		local function readHive()
			local owned = {}
			for _, line in pairs(statCache:Get().Honeycomb or {}) do
				for _, cell in pairs(line) do
					if type(cell) == "table" and cell.Type then
						owned[cell.Type] = owned[cell.Type] or {}
						table.insert(owned[cell.Type], cell)
					end
				end
			end
			return owned
		end

		local function hasMutation(cell, group)
			for name in pairs(cell.Mutas or {}) do
				local mutation = beeMutations.GetMutationDef(name)
				if mutation and mutation.Group == group then
					return true
				end
			end
			return false
		end

		local function compareHive(combo, bees, owned)
			local result = { missing = 0, low = 0 }
			for name, needed in pairs(bees) do
				local total, gifted, readyTotal, readyGifted = 0, 0, 0, 0
				for _, cell in ipairs(owned[name] or {}) do
					if not combo.Mutation or hasMutation(cell, combo.Mutation) then
						local one = if cell.Traits and table.find(cell.Traits, "Gifted") then 1 else 0
						total += 1
						gifted += one
						if (cell.Lvl or 1) >= combo.Level then
							readyTotal += 1
							readyGifted += one
						end
					end
				end
				local missing = math.max(needed.total - total, needed.gifted - gifted, 0)
				result.missing += missing
				result.low += math.max(needed.total - readyTotal, needed.gifted - readyGifted, 0) - missing
				if missing > 0 then
					result.bee = name
					result.gifted = needed.gifted > gifted
				end
			end
			if result.missing == 0 then
				result.state = if result.low == 0 then "Can Build" else "Need Levels"
			elseif result.missing == 1 then
				result.state = "One Bee Away"
			end
			return result
		end

		local function isFiltering()
			return color or bee or boost or hive or query ~= ""
		end

		local function comesFirst(left, right)
			if left.combo.Hidden or right.combo.Hidden then
				if left.combo.Hidden and right.combo.Hidden then
					return left.index < right.index
				end
				return right.combo.Hidden == true
			end
			if sorting == "Name" then
				local leftName, rightName = left.combo.PlainName or left.combo.Name, right.combo.PlainName or right.combo.Name
				if leftName ~= rightName then
					return leftName < rightName
				end
			elseif sorting == "Closest To My Hive" then
				if left.match.missing ~= right.match.missing then
					return left.match.missing < right.match.missing
				elseif left.match.low ~= right.match.low then
					return left.match.low < right.match.low
				end
			elseif left.combo.Level ~= right.combo.Level then
				return (left.combo.Level < right.combo.Level) == (sorting == "Lowest Level")
			end
			return left.index < right.index
		end

		local function filterCombos()
			local found = { list = {}, known = 0, bees = {}, boosts = {}, hive = {} }
			for _, name in ipairs(hiveStates) do
				found.hive[name] = 0
			end
			local owned = readHive()

			local function count(counts, names)
				for name in pairs(names) do
					counts[name] = (counts[name] or 0) + 1
				end
			end

			for index, combo in ipairs(allCombos()) do
				if combo.Hidden then
					if not isFiltering() then
						table.insert(found.list, { combo = combo, index = index })
					end
					continue
				end
				found.known += 1
				local boosts, bees = comboBoosts(combo), comboBees(combo)
				local match = compareHive(combo, bees, owned)
				if query ~= "" and not matchesQuery(combo, boosts, bees) then
					continue
				end
				local inHive = not hive or match.state == hive
				if inHive then
					count(found.bees, bees)
				end
				if (not bee or bees[bee]) and (not color or boostsColor(boosts)) then
					if inHive then
						count(found.boosts, boosts)
					end
					if not boost or boosts[boost] then
						if match.state then
							found.hive[match.state] += 1
						end
						if inHive then
							table.insert(found.list, { combo = combo, index = index, match = match })
						end
					end
				end
			end
			if sorting then
				table.sort(found.list, comesFirst)
			end
			return found
		end

		local function getListVersion()
			if not isFiltering() and not sorting then
				return listVersion()
			end
			local names = {}
			for index, entry in ipairs(gridCombos or {}) do
				names[index] = entry.Name
			end
			return "Prizm/" .. combos.GetVersion() .. "/" .. (sorting or "") .. "/" .. table.concat(names, "/")
		end

		local function getAll()
			return gridCombos or allCombos()
		end

		local function markMissing(grid, entries)
			for _, entry in ipairs(entries) do
				local tile = grid.Panel:FindFirstChild(entry.combo.Name)
				local beeType = entry.match and entry.match.bee and beeTypes:Get(entry.match.bee)
				if tile and beeType then
					local badge = create("ImageLabel", {
						Name = "MissingBee", AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = colors.White, BorderSizePixel = 0,
						Position = UDim2.new(1, -5, 1, -5), Size = UDim2.fromScale(0.36, 0.36), ZIndex = 5,
						Image = if entry.match.gifted then beeType.GiftedThumbnail else beeType.Thumbnail, Parent = tile,
					})
					create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = badge })
					create("UIStroke", { Color = colors.Red, Thickness = 2, Parent = badge })
				end
			end
		end

		local function makeGrid(content)
			if not isFiltering() and not sorting then
				gridVersion = nil
				return gameGrid(content)
			end
			local entries = filterCombos().list
			gridCombos = {}
			for index, entry in ipairs(entries) do
				gridCombos[index] = entry.combo
			end
			local version = getListVersion()
			if sorting and version ~= gridVersion then
				local slots = {}
				for index, combo in ipairs(gridCombos) do
					slots[index] = combo.Slots
					combo.Slots = flatSlots
				end
				local ok, grid = pcall(gameGrid, content)
				for index, combo in ipairs(gridCombos) do
					combo.Slots = slots[index]
				end
				if ok then
					grid:Destroy()
				end
			end
			gridVersion = version
			local ok, grid = pcall(gameGrid, content)
			gridCombos = nil
			if not ok then
				error(grid)
			end
			if hive == "One Bee Away" then
				markMissing(grid, entries)
			end
			return grid
		end

		local refresh

		local function addButton(parent, text, position, size, background, selected, callback, image, count)
			local textColor = if selected and background ~= colors.White then colors.White else darkColor
			local button = create("TextButton", {
				AutoButtonColor = true, BackgroundColor3 = background, BorderSizePixel = 0, Position = position, Size = size,
				Font = Enum.Font.Highway, Text = "", AutoLocalize = false, Parent = parent,
			})
			create("UICorner", { CornerRadius = UDim.new(0, math.min(math.floor(size.Y.Offset / 4), 10)), Parent = button })
			if image then
				create("ImageLabel", {
					BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 3),
					Size = UDim2.fromScale(0.64, 0.64), Image = image, ScaleType = Enum.ScaleType.Fit, Parent = button,
				})
				create("TextLabel", {
					BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -5, 0, 3),
					Size = UDim2.fromScale(0.3, 0.22), Font = Enum.Font.Highway, Text = count, TextColor3 = textColor,
					TextScaled = true, TextXAlignment = Enum.TextXAlignment.Right, AutoLocalize = false, Parent = button,
				})
			end
			if selected then
				create("UIStroke", { Color = darkColor, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = button })
			end
			create("TextLabel", {
				BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, if image then 0.82 else 0.5),
				Size = UDim2.new(1, -8, if size.Y.Offset > size.X.Offset / 2 then 0.27 else 0.62, 0), Font = Enum.Font.Highway, Text = text, TextColor3 = textColor,
				TextScaled = true, AutoLocalize = false, Name = "Title", Parent = button,
			})
			button.MouseButton1Click:Connect(function()
				callback()
				refresh()
			end)
			return button
		end

		local function resetFilters()
			color, bee, boost, hive, sorting = nil, nil, nil, nil, nil
			query, openList = "", nil
		end

		local function fillFilters(row, content)
			local panel = content.HiveCombosCount.Panel
			local left, width = panel.Position.X.Offset, panel.Size.X.Offset
			local height = math.floor(content.HiveCombosCount.Size.Y.Offset * 0.85)
			local gap = math.max(2, math.floor(height / 7))
			local background = panel.BackgroundColor3
			local found = filterCombos()
			local old = row:FindFirstChild("Filters")
			if old then
				old:Destroy()
			end
			local filters = create("Frame", {
				Name = "Filters", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(left, height + gap), Parent = row,
			})
			local y = 0
			local buttonWidth = math.floor((width - gap * 3) / 4)
			for index, name in ipairs({ "All", "Red", "Blue", "White" }) do
				local buttonColor = if name ~= "All" then name else nil
				local selected = color == buttonColor
				local position = UDim2.fromOffset((index - 1) * (buttonWidth + gap), y)
				local size = UDim2.fromOffset(buttonWidth, height)
				addButton(filters, name, position, size, if selected then colors[name] or darkColor else background, selected, function()
					color, boost = buttonColor, nil
				end)
			end
			y += height + gap

			local function addOptions(list)
				local names = { list.reset }
				for _, name in ipairs(list.names or sortedNames(list.counts)) do
					table.insert(names, name)
				end
				local rowHeight = if list.getImage then height * 2 else height
				local size = UDim2.fromOffset(math.floor((width - gap * (list.columns - 1)) / list.columns), rowHeight)
				for index, name in ipairs(names) do
					local choice = if index > 1 then name else nil
					local count = choice and list.counts and list.counts[name]
					local image = choice and list.getImage and list.getImage(name)
					local text = if count and not image then name .. " (" .. count .. ")" else name
					local position = UDim2.fromOffset((index - 1) % list.columns * (size.X.Offset + gap), y)
					local selected = list.selected == choice
					addButton(filters, text, position, size, if selected then darkColor else background, selected, function()
						list.choose(choice)
						openList = nil
					end, image, count)
					if index % list.columns == 0 or index == #names then
						y += rowHeight + gap
					end
				end
			end

			local function addLists(lists)
				local size = UDim2.fromOffset(math.floor((width - gap) / 2), height)
				for index, list in ipairs(lists) do
					local isOpen = openList == list.title
					local selected = list.selected ~= nil
					local button = addButton(filters, list.selected or list.title, UDim2.fromOffset((index - 1) * (size.X.Offset + gap), y), size,
						if selected then darkColor else background, selected, function()
							openList = if isOpen then nil else list.title
						end)
					local arrow = math.floor(height * 0.6)
					button.Title.Size = UDim2.new(1, -arrow * 2 - 8, 0.62, 0)
					create("ImageLabel", {
						BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0),
						Size = UDim2.fromOffset(arrow, arrow), Rotation = if isOpen then 180 else 0,
						Image = "rbxassetid://10709790948", ImageColor3 = if selected then colors.White else darkColor, Parent = button,
					})
				end
				y += height + gap
				for _, list in ipairs(lists) do
					if openList == list.title then
						addOptions(list)
					end
				end
			end

			addLists({
				{
					title = "Any Bee", reset = "Any Bee", selected = bee, counts = found.bees, columns = 4,
					choose = function(choice)
						color, bee, boost = nil, choice, nil
					end,
					getImage = function(name)
						local beeType = beeTypes:Get(name)
						return beeType and beeType.Thumbnail
					end,
				},
				{
					title = "Any Boost", reset = "Any Boost", selected = boost, counts = found.boosts, columns = 2,
					choose = function(choice)
						boost = choice
					end,
				},
			})
			addLists({
				{
					title = "My Hive", reset = "Don't Compare", selected = hive, counts = found.hive, names = hiveStates, columns = 2,
					choose = function(choice)
						hive = choice
					end,
				},
				{
					title = "Sort", reset = "Game Order", selected = sorting, names = sortings, columns = 2,
					choose = function(choice)
						sorting = choice
					end,
				},
			})
			local text = "Known " .. found.known .. " of " .. #allCombos() .. ". The game keeps the rest hidden"
			if isFiltering() then
				text = "Found " .. #found.list .. " of " .. found.known .. " known combos"
			end
			local resetWidth = if isFiltering() or sorting then buttonWidth + gap else 0
			create("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(0, y + math.floor(height * 0.2)),
				Size = UDim2.fromOffset(width - resetWidth, math.floor(height * 0.6)), Font = Enum.Font.Highway, Text = text,
				TextColor3 = darkColor, TextScaled = true, AutoLocalize = false, Parent = filters,
			})
			if resetWidth > 0 then
				addButton(filters, "Reset", UDim2.fromOffset(width - buttonWidth, y), UDim2.fromOffset(buttonWidth, height), background, false, function()
					resetFilters()
					row.Search.Text = ""
				end)
			end
			y += height
			filters.Size = UDim2.fromOffset(width, y)
			row.Size = UDim2.fromOffset(left * 2 + width, height + gap + y)
		end

		local function makeFilterRow(content)
			local panel = content.HiveCombosCount.Panel
			local height = math.floor(content.HiveCombosCount.Size.Y.Offset * 0.85)
			local row = create("Frame", { Name = "HiveCombosFilter", BackgroundTransparency = 1, BorderSizePixel = 0 })
			local search = create("TextBox", {
				Name = "Search", BackgroundColor3 = colors.White, BorderSizePixel = 0, ClearTextOnFocus = false, Font = Enum.Font.Highway,
				PlaceholderText = "Search: name, bee or boost", Position = UDim2.fromOffset(panel.Position.X.Offset, 0),
				Size = UDim2.fromOffset(panel.Size.X.Offset, height), Text = query, TextColor3 = darkColor,
				TextSize = math.floor(height * 0.6), TextTruncate = Enum.TextTruncate.AtEnd, AutoLocalize = false, Parent = row,
			})
			create("UICorner", { CornerRadius = UDim.new(0, math.min(math.floor(height / 4), 10)), Parent = search })
			search:GetPropertyChangedSignal("Text"):Connect(function()
				local text = string.match(search.Text, "^%s*(.-)%s*$")
				if text == query then
					return
				end
				query = text
				searchChanges += 1
				local change = searchChanges
				task.delay(0.2, function()
					if change == searchChanges and gameGrid and search.Parent then
						refresh()
					end
				end)
			end)
			fillFilters(row, content)
			return row
		end

		function refresh()
			local menu = combosMenu.GetMenu()
			local content = menu.Frame:FindFirstChild("Content")
			local row = content and content:FindFirstChild("HiveCombosFilter")
			local old = content and content:FindFirstChild("HiveComboGrid")
			if not menu.IsOpen or not row or not old then
				return
			end
			secureCall(fillFilters, row, content)
			old:Destroy()
			local grid = secureCall(makeGrid, content)
			local y = row.Position.Y.Offset + row.Size.Y.Offset + menu.RowPadY
			grid.Position = UDim2.fromOffset(0, y)
			grid.Parent = content
			content.CanvasSize = UDim2.new(1, 0, 0, math.max(y + grid.Size.Y.Offset + menu.RowPadY, content.AbsoluteSize.Y + 1))
		end

		local function rebuild()
			local menu = combosMenu.GetMenu()
			if menu.IsOpen then
				secureCall(menu.ConstructContent)
			end
		end

		local function install()
			if gameGrid or not listVersion then
				return
			end
			combos.GetListVersion = getListVersion
			combos.GetAll = getAll
			local rows = combosMenu.GetMenu().Rows
			gameGrid = rows[#rows]
			rows[#rows] = makeGrid
			table.insert(rows, #rows, makeFilterRow)
			rebuild()
		end

		local function uninstall()
			if not gameGrid then
				return
			end
			combos.GetListVersion = listVersion
			combos.GetAll = allCombos
			local rows = combosMenu.GetMenu().Rows
			rows[table.find(rows, makeGrid)] = gameGrid
			table.remove(rows, table.find(rows, makeFilterRow))
			gameGrid, gridVersion = nil, nil
			resetFilters()
			rebuild()
		end

		Threads:Add("hivecombos", function()
			local packed = table.pack(pcall(function()
				combos = require(ReplicatedStorage:WaitForChild("HiveCombos", 10))
				comboText = require(ReplicatedStorage.HiveComboText)
				beeTypes = require(ReplicatedStorage.BeeTypes)
				beeMutations = require(ReplicatedStorage.BeeStats.BeeMutations)
				statCache = require(ReplicatedStorage.ClientStatCache)
				combosMenu = require(ReplicatedStorage.Gui.HiveComboMenu)
				while not combosMenu.GetMenu() do
					task.wait(1)
				end
				listVersion, allCombos = combos.GetListVersion, combos.GetAll
				if Settings.misc.bettercombos then
					install()
				end
			end))
			if not packed[1] then
				Console.warn("Hive Combos filter: " .. tostring(packed[2]))
			end
		end)
		screenGui.Destroying:Connect(uninstall)

		Controls.home.AddFolder("Better Combo").AddSwitch("Improve Hive Combos Menu", function(enabled)
			if enabled then
				install()
			else
				uninstall()
			end
		end, "misc", "bettercombos", { Tooltip = "Adds search, sorting and filters by hive, color, bee and boost to the game's menu" })
	end
	setupCombos()
end
