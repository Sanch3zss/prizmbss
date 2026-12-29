function Menu.ChoiceText(name)
	return Gui.Translate(if name == "None" then "Not chosen" else name)
end

function Menu.IsFavourite(item)
	local favourites = Settings.look.favourites
	return favourites and table.find(favourites, item.id) ~= nil
end

function Menu.ToggleFavourite(item)
	local favourites = Settings.look.favourites or {}
	Settings.look.favourites = favourites
	local index = table.find(favourites, item.id)
	if index then
		table.remove(favourites, index)
	else
		table.insert(favourites, item.id)
	end
	saveConfig()
	if Menu.tab.name == "Home" and not Menu.custom and Menu.query == "" then
		Menu.Render()
	end
end

function Menu.FolderStatus(folder)
	local count = 0
	local main
	for _, item in ipairs(folder.items) do
		if item.kind == "switch" then
			if not main or item.title == mainSwitches[folder.title] then
				main = item
			end
			if item.sync() and item.visible then
				count += 1
			end
		end
	end
	if not main then
		return ""
	elseif countedFolders[folder.title] then
		return if count > 0 then tostring(count) else ""
	end
	return Gui.Translate(if main.value then "On" else "Off")
end

function Menu.Bind(target, frame, refresh)
	target.views[frame] = refresh
	frame.Destroying:Connect(function()
		target.views[frame] = nil
	end)
end

function Menu.Refresh(item, instant)
	for _, refresh in pairs(item.views) do
		refresh(instant)
	end
	for _, refresh in pairs(item.folder.views) do
		refresh(instant)
	end
end

function Menu.Queue(folder)
	if Menu.queued or not Menu.page or folder ~= Menu.tab.folder and folder.tab ~= Menu.tab then
		return
	end
	Menu.queued = true
	task.defer(function()
		if Menu.queued and _G.prizm == screenGui then
			Menu.Render()
		end
	end)
end

function Menu.AddItem(folder, item)
	item.folder = folder
	item.visible = true
	item.views = {}
	item.id = folder.tab.name .. "/" .. folder.title .. "/" .. item.title
	while Menu.FindItem(item.id) do
		item.id ..= "+"
	end
	local original = type(item.setting) == "table" and findDefaults(Settings, defaults, item.setting)
	if original then
		item.default = original[item.settingName]
	end
	table.insert(folder.items, item)
	Menu.Queue(folder)
	return item
end

function Menu.FindItem(id)
	for _, tab in ipairs(Menu.tabs) do
		for _, folder in ipairs(tab.folders) do
			for _, item in ipairs(folder.items) do
				if item.id == id then
					return item
				end
			end
		end
	end
end

function Menu.ItemControls(item)
	local controls = {}

	function controls.SetTitle(title)
		item.title = title
		Menu.Refresh(item)
	end

	function controls.IsVisible()
		return item.visible
	end

	function controls.SetVisible(visible)
		item.visible = visible
		Menu.Refresh(item)
	end

	return controls
end

function Menu.Blocked(options, clicked)
	if not options then
		return
	elseif options.Tween and Settings.vars.movement == "Walk" then
		return "Tween must be enabled in config tab", true
	elseif options.Hook and getthreadidentity() < 8 then
		return "Your exploit does not support hooking functions", true
	elseif options.FaceFires and not Settings.face.fires then
		return "Face fires must be enabled"
	elseif options.Cannon and Settings.vars.movement == "Walk" and not Settings.vars.cannon then
		return "You must enable the red cannon"
	elseif options.Group and not LocalPlayer:IsInGroup(3982592) then
		return "You must join the bss group"
	elseif clicked and options.Bee and not Settings.hive.bee then
		return "No bee selected"
	elseif options.Link and Settings.webhook.url == "" and Settings.webhook[options.Link] == "" then
		return "Paste the webhook link first"
	end
end
