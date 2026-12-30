function Menu.Layout(instant)
	local size = window.Size
	content.Size = size
	local width = size.X.Offset / Menu.scale
	local barHeight = if screenGui.AbsoluteSize.Y < 500 then 48 else 56
	local sideWidth = if barHeight == 48 then 208 else 236
	local narrow = width < 640
	if narrow ~= Menu.narrow then
		instant = true
	end
	local changed = Menu.narrow ~= nil and narrow ~= Menu.narrow
	Menu.narrow = narrow
	local tight = width - (if narrow then 0 else sideWidth) < 520
	changed = changed or Menu.tight ~= nil and tight ~= Menu.tight
	Menu.tight = tight
	if narrow then
		side.Size = UDim2.new(1, 0, 1, 0)
		main.Size = UDim2.new(1, 0, 1, 0)
		Menu.Animate(side, { Position = UDim2.new(if Menu.inside then -1 else 0, 0, 0, 0) }, 0.4, instant)
		Menu.Animate(main, { Position = UDim2.new(if Menu.inside then 0 else 1, 0, 0, 0) }, 0.4, instant)
	else
		side.Size = UDim2.new(0, sideWidth, 1, 0)
		main.Size = UDim2.new(1, -sideWidth, 1, 0)
		Menu.Animate(side, { Position = UDim2.new() }, 0, true)
		Menu.Animate(main, { Position = UDim2.new(0, sideWidth, 0, 0) }, 0, true)
	end
	Menu.sideWidth = Menu.Scaled(sideWidth)
	Menu.HoldContent()
	sideClip.Visible = (content.Visible or Menu.resizing == true) and not narrow
	sideMinus.Visible = narrow
	sideBar.Size = UDim2.new(1, 0, 0, barHeight)
	searchBox.Parent.AnchorPoint = Vector2.new(0, 0.5)
	searchBox.Parent.Position = UDim2.new(0, 12, 0.5, 0)
	searchBox.Parent.Size = if narrow then UDim2.new(1, -64, 0, 32) else Menu.Wide(12, 0, 32)
	rail.Position = UDim2.new(0, 0, 0, barHeight)
	rail.Size = UDim2.new(1, 0, 1, -barHeight)
	rail.CanvasSize = Pixels(0, 0, 0, #Menu.tabs * Menu.Scaled(44) + 10)
	nav.Size = UDim2.new(1, 0, 0, barHeight)
	pages.Position = UDim2.new(0, 0, 0, barHeight)
	pages.Size = UDim2.new(1, 0, 1, -barHeight)
	backButton.Size = UDim2.new(0, if narrow or tight then 36 else 160, 0, 36)
	backText.Visible = not (narrow or tight)
	titleButton.Size = UDim2.new(1, if narrow or tight then -112 else -346, 0, 36)
	titleText.Size = Menu.Wide(20, 1, 0)
	titleText.Position = UDim2.new(0, 20, 0, 0)
	grip.Visible = not touch
	if instant and changed and narrow then
		Menu.inside = true
		side.Position = UDim2.new(-1, 0, 0, 0)
		main.Position = UDim2.new()
	end
	if changed and Menu.page then
		Menu.Render()
	end
end

function Menu.Page(fullCanvas)
	if fullCanvas then
		return Menu.New("Frame", {
			Name = "Page",
			ClipsDescendants = true,
			Size = UDim2.new(1, 0, 1, 0),
			Parent = pages,
		})
	end
	local page = Menu.New("ScrollingFrame", {
		Name = "Page",
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Size = UDim2.new(1, 0, 1, 0),
		Parent = pages,
	})
	local inset = if Menu.narrow then 16 else 20
	Menu.New("UIPadding", {
		PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 24),
		PaddingLeft = UDim.new(0, inset), PaddingRight = UDim.new(0, inset),
		Parent = page,
	})
	Menu.New("UIListLayout", { Padding = UDim.new(0, 22), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page })
	return page
end

function Menu.FillPage(page)
	local tab = Menu.tab
	if Menu.query ~= "" then
		Menu.SearchPage(page)
	elseif Menu.custom then
		Menu.custom.build(page)
	elseif tab.folder and tab.folder.customBuild then
		tab.folder.customBuild(page)
	elseif tab.folder then
		Menu.FolderGroups(page, tab.folder)
		Menu.ResetRow(page, tab.folder)
	elseif tab.name == "Home" then
		Menu.HomePage(page)
	else
		if tab.main then
			Menu.FolderGroups(page, tab.main)
		end
		if #tab.folders > (if tab.main then 1 else 0) then
			Menu.FolderLinks(page, tab, if tab.main then "Sections" else nil)
		end
	end
end

function Menu.FinishTransition()
	local finish = Menu.finish
	Menu.finish = nil
	if finish then
		finish()
	end
end

function Menu.Render(transition)
	Menu.queued = false
	if not Menu.tab then
		return
	end
	Menu.ClosePopup()
	Menu.FinishTransition()
	local tab = Menu.tab
	local old = Menu.page
	local scroll = old and not transition and old:IsA("ScrollingFrame") and old.CanvasPosition
	local isFullCanvas = Menu.query == "" and not Menu.custom and tab.folder and tab.folder.fullCanvas == true
	local page = Menu.Page(isFullCanvas)
	Menu.page = page
	Menu.order = 0
	Menu.FillPage(page)

	local searching = Menu.query ~= ""
	local section = Menu.custom or tab.folder
	backButton.Visible = section ~= nil and not searching or Menu.narrow == true
	if Menu.custom then
		backText.Text = Gui.Translate((tab.folder or tab).title)
	else
		backText.Text = Gui.Translate(tab.name)
	end
	titleText.Text = Gui.Translate(if searching then "Search" elseif section then section.title else tab.name)
	titleArrow.Visible = section ~= nil and not Menu.custom and not searching
	Menu.MoveHighlight()

	if not old then
		return
	elseif not transition or not Settings.look.animations then
		old:Destroy()
		if scroll and scroll.Y > 0 and page:IsA("ScrollingFrame") then
			page:GetPropertyChangedSignal("AbsoluteCanvasSize"):Once(function()
				page.CanvasPosition = scroll
			end)
		end
		return
	end
	local done = false
	if transition == "push" or transition == "pop" then
		local side = if transition == "push" then 1 else -1
		page.Position = UDim2.new(side, 0, 0, 0)
		Menu.Animate(page, { Position = UDim2.new() }, 0.42)
		Menu.Animate(old, { Position = UDim2.new(-side, 0, 0, 0) }, 0.42)
		Menu.finish = function()
			old:Destroy()
			done = true
		end
	else
		local side = if transition == "down" then 1 else -1
		page.Position = UDim2.new(0, 0, 0, side * 28)
		Menu.Animate(page, { Position = UDim2.new() }, 0.42)
		Menu.Animate(old, { Position = UDim2.new(0, 0, 0, -side * 28) }, 0.22)
		Menu.Fade(old, false, 0.14)
		Menu.Fade(page, true, 0.35)
		Menu.finish = function()
			old:Destroy()
			done = true
		end
	end

	local function finish()
		if done or Menu.page ~= page then
			return
		elseif UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
			task.delay(0.1, finish)
			return
		end
		Menu.FinishTransition()
	end

	Menu.After(0.43, finish)
end

function Menu.SelectTab(tab)
	local old = Menu.tab
	if Menu.query ~= "" then
		searchBox.Text = ""
	end
	local transition
	if old ~= tab then
		transition = if table.find(Menu.tabs, tab) > table.find(Menu.tabs, old) then "down" else "up"
	elseif Menu.custom or tab.folder then
		transition = "pop"
		tab.folder = nil
	end
	Menu.tab = tab
	Menu.custom = nil
	if Menu.narrow then
		transition = nil
	end
	Menu.Render(transition)
	Menu.inside = true
	Menu.Layout()
end

function Menu.OpenPage(item)
	if Menu.query ~= "" then
		Menu.tab = item.folder.tab
		searchBox.Text = ""
	end
	Menu.tab = item.folder.tab
	Menu.tab.folder = if item.folder ~= Menu.tab.main then item.folder else nil
	Menu.custom = item
	Menu.Render("push")
end

function Menu.GoBack()
	if Menu.query ~= "" then
		searchBox.Text = ""
	elseif Menu.custom then
		Menu.custom = nil
		Menu.Render("pop")
		return
	elseif Menu.tab.folder then
		Menu.tab.folder = nil
		Menu.Render("pop")
		return
	end
	if Menu.narrow then
		Menu.inside = false
		Menu.Layout()
	end
end

backButton.MouseButton1Click:Connect(Menu.GoBack)
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	Menu.query = searchBox.Text
	Menu.custom = nil
	if Menu.query ~= "" and Menu.narrow and not Menu.inside then
		Menu.inside = true
		Menu.Layout()
	end
	Menu.Render()
end)
