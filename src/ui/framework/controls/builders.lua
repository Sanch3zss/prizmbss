function Menu.AddSwitch(folder, title, callback, key, settingName, options)
	local setting = if type(key) == "string" then Settings[key] else key
	local item = Menu.AddItem(folder, {
		kind = "switch", title = title, note = options and options.Tooltip, value = false,
		setting = setting, settingName = settingName,
	})
	local controls = Menu.ItemControls(item)

	function controls.Set(value)
		item.value = value
		if setting then
			setting[settingName] = value
			saveConfig()
		end
		Menu.Refresh(item)
		if callback then
			callback(value)
		end
	end

	function item.sync()
		if setting then
			item.value = setting[settingName] or false
		end
		return item.value
	end

	function item.toggle()
		local reason = not item.sync() and Menu.Blocked(options, true)
		if reason then
			Gui.Notify(title, reason)
			return
		end
		controls.Set(not item.value)
	end

	item.assign = controls.Set
	if setting and setting[settingName] then
		local reason, notify = Menu.Blocked(options)
		if reason then
			Gui.Notify(title, reason)
			setting[settingName] = false
			saveConfig()
			if notify and callback then
				callback(false)
			end
		else
			item.value = true
			if callback then
				callback(true)
			end
		end
	end
	return controls
end

function Menu.AddSlider(folder, title, callback, minimum, maximum, key, settingName, options)
	local setting = if type(key) == "string" then Settings[key] else key
	local step = if options and options.Decimal then 0.1 else 1
	local item = Menu.AddItem(folder, {
		kind = "slider", title = title, minimum = minimum, maximum = maximum, step = step, value = minimum,
		setting = setting, settingName = settingName,
	})
	local controls = Menu.ItemControls(item)

	local function store(value)
		value = math.clamp(tonumber(value) or 0, minimum, maximum)
		item.value = if step == 1 then math.floor(value) else math.round(value * 10) / 10
		if setting then
			setting[settingName] = item.value
			saveConfig()
		end
		Menu.Refresh(item)
	end

	function controls.Set(value)
		local old = item.value
		store(value)
		if callback and item.value ~= old then
			callback(item.value)
		end
	end

	item.assign = controls.Set
	if setting and setting[settingName] then
		store(setting[settingName])
	end
	return controls
end

function Menu.AddKey(folder, title, callback, key, settingName, options)
	local setting = Settings[key]
	local item = Menu.AddItem(folder, {
		kind = "key", title = title, note = options and options.Tooltip, setting = setting, settingName = settingName,
	})

	function item.assign(name)
		setting[settingName] = name
		saveConfig()
		Menu.Refresh(item)
	end

	function item.listen()
		Menu.listening = if Menu.listening ~= item then item else nil
		Menu.Refresh(item)
		if Menu.listening then
			Gui.Notify(title, "Press Backspace to clear, Escape to cancel")
		end
	end

	function item.text()
		if Menu.listening == item then
			return Gui.Translate("Press a key")
		end
		return if setting[settingName] == "" then Gui.Translate("Not set") else setting[settingName]
	end

	Connections:Add("key" .. settingName, UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Keyboard or UserInputService:GetFocusedTextBox() then
			return
		end
		local name = input.KeyCode.Name
		if Menu.listening ~= item or not Menu.open then
			if name == setting[settingName] then
				callback()
			end
			return
		end
		if name == "Space" or name == "LeftShift" or name == "E" then
			Gui.Notify(title, "Prizm presses this key itself, choose another")
			return
		end
		Menu.listening = nil
		if name == "Escape" or name == "Unknown" then
			Menu.Refresh(item)
		else
			item.assign(if name == "Backspace" then "" else name)
		end
	end))
end

function Menu.AddTextBox(folder, title, callback, text, keepText, options)
	options = options or {}
	local item = Menu.AddItem(folder, { kind = "text", title = title, note = options.Tooltip, value = if text then tostring(text) else "" })
	local controls = Menu.ItemControls(item)

	function item.submit(entered)
		local number = tonumber(entered)
		item.value = if options.Clear or options.Number and not number then "" else entered
		Menu.Refresh(item)
		if not options.Number then
			callback(entered)
		elseif number then
			callback(number)
		end
	end

	function controls.Set(entered)
		if entered then
			item.value = tostring(entered)
			Menu.Refresh(item)
			callback(entered)
		end
	end

	if text and not keepText then
		callback(text)
	end
	return controls
end

function Menu.AddDropdown(folder, title, list, sorted, callback, key, settingName, options)
	options = options or {}
	local setting = if type(key) == "string" then Settings[key] else key
	local current = setting and setting[settingName]
	local added, removed = {}, {}
	local item = Menu.AddItem(folder, {
		kind = if options.Movable then "order" else "dropdown", title = title, value = current, setting = setting,
		settingName = settingName, multiple = options.Multiple, blacklist = options.Blacklist, field = options.Field,
		planter = options.Planter, list = list, callback = callback,
	})
	local controls = Menu.ItemControls(item)

	local function syncOrder()
		if not options.Order then
			return
		end
		local picked, order = item.value or {}, {}
		for _, name in ipairs(setting[options.Order] or {}) do
			if picked[name] and list[name] then
				table.insert(order, name)
			end
		end
		for _, name in ipairs(sortedKeys(picked)) do
			if list[name] and not table.find(order, name) then
				table.insert(order, name)
			end
		end
		item.order = order
		setting[options.Order] = order
	end
	syncOrder()

	function item.choices()
		local names = { options.Start }
		if list == "Players" then
			for _, player in ipairs(getService("Players"):GetPlayers()) do
				if player ~= LocalPlayer then
					table.insert(names, player.Name)
				end
			end
		elseif list then
			for _, name in ipairs(if sorted then sortedKeys(list) else list) do
				if not removed[name] then
					table.insert(names, name)
				end
			end
		end
		for _, name in ipairs(added) do
			table.insert(names, name)
		end
		if item.order then
			local ordered = table.clone(item.order)
			for _, name in ipairs(names) do
				if not table.find(ordered, name) then
					table.insert(ordered, name)
				end
			end
			return ordered
		end
		return names
	end

	function item.assign(value)
		local old = setting and setting[settingName]
		item.value = value
		if setting then
			setting[settingName] = value
			syncOrder()
			saveConfig()
		end
		Menu.Refresh(item)
		if callback and (value or item.multiple) then
			callback(value or {}, old)
		end
	end

	function item.reorder()
		saveConfig()
		callback(item.value or {})
	end

	function item.choose(name)
		if options.Noupdate then
			callback(name)
		else
			item.assign(name)
		end
	end

	function controls.Set(value)
		if value then
			item.assign(value)
		end
	end

	function controls.Add(name)
		removed[name] = nil
		if not table.find(item.choices(), name) then
			table.insert(added, name)
		end
		Menu.Refresh(item)
	end

	function controls.Remove(name)
		local index = table.find(added, name)
		if index then
			table.remove(added, index)
		else
			removed[name] = true
		end
		Menu.Refresh(item)
	end

	function controls.SetValue(value)
		item.value = value
		Menu.Refresh(item)
	end

	if not callback or not current then
		return controls
	end
	if not item.multiple then
		callback(current, current)
	elseif not item.blacklist then
		threadCount += 1
		Threads:Add(threadCount, function()
			task.wait(0.01)
			callback(current)
		end)
	end
	return controls
end
