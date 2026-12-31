-- Sanch3zss

local DEFAULT_BRANCHES = { "tokens", "stars", "convert", "events", "pattern" }
local DEFAULT_SUBORDERS = {
	tokens = { "tok_priority", "tok_lobs", "tok_bubbles", "tok_precise", "tok_marks", "tok_duped" },
	stars = { "star_pop", "star_scorch", "star_gummy", "star_guiding" },
	convert = { "conv_bag", "conv_balloon", "conv_mask" },
	events = { "ev_sprouts", "ev_puff", "ev_anomalies" },
	pattern = { "pat_natro", "pat_face" },
}
local DEFAULT_ENABLED = {
	tokens = true,
	stars = true,
	convert = true,
	events = true,
	pattern = false,
}
local DEFAULT_EXPANDED = {
	tokens = true,
	stars = false,
	convert = false,
	events = false,
	pattern = false,
}

local function mergeOrder(saved, defaults)
	local out, seen = {}, {}
	if type(saved) == "table" then
		for _, id in ipairs(saved) do
			if table.find(defaults, id) and not seen[id] then
				table.insert(out, id)
				seen[id] = true
			end
		end
	end
	for _, id in ipairs(defaults) do
		if not seen[id] then
			table.insert(out, id)
			seen[id] = true
		end
	end
	return out
end

function Menu.EnsurePriorityTree()
	local af = Settings.autofarm
	if type(af.prioritytree) ~= "table" then
		af.prioritytree = {}
	end
	local pt = af.prioritytree
	pt.branches = mergeOrder(pt.branches, DEFAULT_BRANCHES)
	if type(pt.enabled) ~= "table" then pt.enabled = {} end
	if type(pt.expanded) ~= "table" then pt.expanded = {} end
	if type(pt.suborders) ~= "table" then pt.suborders = {} end
	for _, id in ipairs(DEFAULT_BRANCHES) do
		if pt.enabled[id] == nil then pt.enabled[id] = DEFAULT_ENABLED[id] end
		if pt.expanded[id] == nil then pt.expanded[id] = DEFAULT_EXPANDED[id] end
		pt.suborders[id] = mergeOrder(pt.suborders[id], DEFAULT_SUBORDERS[id])
	end

	return pt
end

Prizm.EnsurePriorityTree = Menu.EnsurePriorityTree

local NODE_DEFS = {
	root = {
		title = "Autofarm",
		get = function() return Settings.autofarm.enabled end,
		set = function(v) Settings.autofarm.enabled = v end,
		sub = function() return Settings.autofarm.field1 or "Pine Tree Forest" end,
	},
	tokens = { title = "Tokens & Field", branch = true },
	stars = { title = "Stars & Passives", branch = true },
	convert = { title = "Convert & Hive", branch = true },
	events = { title = "Field Events", branch = true },
	pattern = { title = "Pattern & Face", branch = true },

	tok_priority = {
		title = "Priority Tokens",
		get = function() return Settings.autofarm.prioritytokens ~= false end,
		set = function(v)
			if v and not Settings.autofarm.prioritytokens then
				Settings.autofarm.prioritytokens = {}
			elseif not v then
				Settings.autofarm.prioritytokens = false
			end
		end,
		sub = function() return if Settings.autofarm.prioritytokens then "Strict Order" else "Off" end,
	},
	tok_lobs = {
		title = "Lobs",
		get = function() return Settings.autofarm.farmlobs end,
		set = function(v) Settings.autofarm.farmlobs = v end,
		sub = function() return if Settings.autofarm.farmlobs then "Active" else "Off" end,
	},
	tok_bubbles = {
		title = "Bubbles & Balloons",
		get = function() return Settings.autofarm.farmbubbles or Settings.autofarm.farmballoons2 end,
		set = function(v)
			Settings.autofarm.farmbubbles = v
			Settings.autofarm.farmballoons2 = v
		end,
		sub = function()
			if Settings.autofarm.farmbubbles and Settings.autofarm.farmballoons2 then return "Active" end
			if Settings.autofarm.farmbubbles then return "Bubbles" end
			if Settings.autofarm.farmballoons2 then return "Balloons" end
			return "Off"
		end,
	},
	tok_precise = {
		title = "Precise Targets",
		get = function() return Settings.autofarm.farmprecise end,
		set = function(v) Settings.autofarm.farmprecise = v end,
		sub = function() return if Settings.autofarm.farmprecise then tostring(Settings.autofarm.precisemin or 30) .. "s" else "Off" end,
	},
	tok_marks = {
		title = "Marks & Blooms",
		get = function() return Settings.autofarm.farmmarks or Settings.autofarm.farmblooms end,
		set = function(v)
			Settings.autofarm.farmmarks = v
			Settings.autofarm.farmblooms = v
		end,
		sub = function() return if (Settings.autofarm.farmmarks or Settings.autofarm.farmblooms) then "Active" else "Off" end,
	},
	tok_duped = {
		title = "Duped Tokens",
		get = function() return Settings.autofarm.farmdupedtokens end,
		set = function(v) Settings.autofarm.farmdupedtokens = v end,
		sub = function() return if Settings.autofarm.farmdupedtokens then tostring(Settings.autofarm.smileytime or 4) .. "s" else "Off" end,
	},

	star_pop = {
		title = "Auto Pop Star",
		get = function() return Settings.autofarm.autopopstar end,
		set = function(v) Settings.autofarm.autopopstar = v end,
	},
	star_scorch = {
		title = "Auto Scorching Star",
		get = function() return Settings.autofarm.autoscorchingstar end,
		set = function(v) Settings.autofarm.autoscorchingstar = v end,
	},
	star_gummy = {
		title = "Auto Gummy Star",
		get = function() return Settings.autofarm.autogummystar end,
		set = function(v) Settings.autofarm.autogummystar = v end,
	},
	star_guiding = {
		title = "Guiding Star",
		get = function() return Settings.autofarm.autoguidingstar end,
		set = function(v) Settings.autofarm.autoguidingstar = v end,
	},

	conv_bag = {
		title = "Convert Honey",
		get = function() return Settings.convert.convertHoney end,
		set = function(v) Settings.convert.convertHoney = v end,
		sub = function() return if Settings.convert.convertHoney then (tostring(Settings.convert.convertHoneyAt or 100) .. "%") else "Off" end,
	},
	conv_balloon = {
		title = "Hive Balloon",
		get = function() return Settings.convert.convertHiveBalloon end,
		set = function(v) Settings.convert.convertHiveBalloon = v end,
		sub = function() return if Settings.convert.convertHiveBalloon then (tostring(Settings.convert.convertHiveBalloonAt or 30) .. " min") else "Off" end,
	},
	conv_mask = {
		title = "Auto Honey Mask",
		get = function() return Settings.convert.autoHoneyMask end,
		set = function(v) Settings.convert.autoHoneyMask = v end,
		sub = function() return if Settings.convert.autoHoneyMask then (Settings.convert.defaultMask or "Diamond Mask") else "Off" end,
	},

	ev_sprouts = {
		title = "Sprouts",
		get = function() return Settings.sprouts.enabled end,
		set = function(v) Settings.sprouts.enabled = v end,
	},
	ev_puff = {
		title = "Puffshrooms",
		get = function() return Settings.puffshrooms.enabled end,
		set = function(v) Settings.puffshrooms.enabled = v end,
		sub = function() return if Settings.puffshrooms.enabled then ("Max Lv." .. tostring(Settings.puffshrooms.max or 15)) else "Off" end,
	},
	ev_anomalies = {
		title = "Anomalies",
		get = function() return Settings.anomalies.enabled end,
		set = function(v) Settings.anomalies.enabled = v end,
	},

	pat_natro = {
		title = "Natro Pattern",
		get = function() return Settings.autofarm.patternenabled end,
		set = function(v) Settings.autofarm.patternenabled = v end,
		sub = function() return if Settings.autofarm.patternenabled then (Settings.autofarm.pattern or "CornerXSnake") else "Off" end,
	},
	pat_face = {
		title = "Face Bubbles",
		get = function() return Settings.face.bubbles end,
		set = function(v) Settings.face.bubbles = v end,
		sub = function() return if Settings.face.bubbles then (Settings.face.method or "BodyGyro") else "Off" end,
	},
}

function Menu.BuildPriorityTree(page)
	local pt = Menu.EnsurePriorityTree()
	local conns = {}
	local function track(c)
		table.insert(conns, c)
		return c
	end

	local ROOT_W, NODE_W, NODE_H = 160, 212, 48
	local COL_GAP, ROW_GAP, GROUP_GAP = 56, 10, 18

	local cam = { x = 24, y = 16, scale = 1 }
	local positions = {}
	local nodeWidgets = {}
	local dragState = nil
	local panState = nil
	local wireAnimUntil = 0
	local lastVisible = {}

	local hintBar = Menu.New("Frame", {
		Name = "HintBar",
		Size = Pixels(1, 0, 0, 28),
		ZIndex = 5,
		Parent = page,
	})
	Menu.Text(Gui.Translate("Higher = higher priority · Drag cards to reorder · Scroll to zoom · Drag background to pan"), 13, "label2", "Regular", {
		Position = Pixels(0, 16, 0, 0),
		Size = Pixels(1, -32, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = hintBar,
	})
	Menu.New("Frame", {
		Position = Pixels(0, 16, 1, -1),
		Size = Pixels(1, -32, 0, 1),
		Parent = hintBar,
	}, { BackgroundColor3 = "separator" })

	local canvas = Menu.New("Frame", {
		Name = "TreeCanvas",
		Active = true,
		ClipsDescendants = true,
		Position = Pixels(0, 12, 0, 32),
		Size = Pixels(1, -24, 1, -46),
		Parent = page,
	})

	local wiresLayer = Menu.New("Frame", {
		Name = "Wires",
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = 1,
		Parent = canvas,
	})

	local viewport = Menu.New("Frame", {
		Name = "Viewport",
		Position = Pixels(0, cam.x, 0, cam.y),
		Size = Pixels(0, 2400, 0, 2400),
		ZIndex = 2,
		Parent = canvas,
	})
	local vpScale = Menu.New("UIScale", { Scale = cam.scale, Parent = viewport })

	local dropGhost = Menu.New("Frame", {
		Name = "DropGhost",
		Size = Pixels(0, NODE_W, 0, NODE_H),
		Visible = false,
		ZIndex = 2,
		Parent = viewport,
	})
	Menu.Round(dropGhost, 12)
	local ghostStroke = Menu.New("UIStroke", { Thickness = 1.5, Parent = dropGhost }, { Color = "tint" })
	ghostStroke.Transparency = 0.25

	local nodesLayer = Menu.New("Frame", {
		Name = "Nodes",
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = 3,
		Parent = viewport,
	})

	local function isNodeEnabled(id)
		local def = NODE_DEFS[id]
		if not def then return false end
		if def.branch then return pt.enabled[id] == true end
		return def.get and def.get() == true or false
	end

	local function setNodeEnabled(id, val)
		local def = NODE_DEFS[id]
		if not def then return end
		if def.branch then
			pt.enabled[id] = val
		elseif def.set then
			def.set(val)
		end
		saveConfig()
	end

	local function getParentOf(id)
		if id == "root" then return nil end
		if table.find(pt.branches, id) then return "root" end
		for _, bId in ipairs(pt.branches) do
			if table.find(pt.suborders[bId], id) then
				return bId
			end
		end
		return nil
	end

	local function getChildrenOf(id)
		if id == "root" then return pt.branches end
		return pt.suborders[id]
	end

	local function getNodeSubtext(id)
		local def = NODE_DEFS[id]
		if not def then return "" end
		if def.branch then
			if not pt.enabled[id] then return Gui.Translate("Off") end
			local list = pt.suborders[id] or {}
			local active = 0
			for _, cid in ipairs(list) do
				if isNodeEnabled(cid) then active += 1 end
			end
			return string.format("%d/%d", active, #list)
		end
		if def.sub then
			return Gui.Translate(def.sub())
		end
		return Gui.Translate(if isNodeEnabled(id) then "On" else "Off")
	end

	local function computeLayout()
		local cursorY = 24
		local visible = { root = true }
		local minRoot, maxRoot

		for bIdx, bId in ipairs(pt.branches) do
			if bIdx > 1 then
				cursorY += GROUP_GAP - ROW_GAP
			end
			visible[bId] = true
			local bx = 24 + ROOT_W + COL_GAP
			local subs = pt.suborders[bId] or {}
			if pt.expanded[bId] and #subs > 0 then
				local firstY, lastY
				for _, sId in ipairs(subs) do
					visible[sId] = true
					local sx = bx + NODE_W + COL_GAP
					local sy = cursorY
					positions[sId] = { x = sx, y = sy, w = NODE_W }
					if not firstY then firstY = sy end
					lastY = sy
					cursorY += NODE_H + ROW_GAP
				end
				local by = math.round((firstY + lastY) / 2)
				positions[bId] = { x = bx, y = by, w = NODE_W }
				if not minRoot then minRoot = firstY end
				maxRoot = lastY
			else
				local by = cursorY
				positions[bId] = { x = bx, y = by, w = NODE_W }
				if not minRoot then minRoot = by end
				maxRoot = by
				cursorY += NODE_H + ROW_GAP
			end
		end

		positions.root = { x = 24, y = math.round(((minRoot or 24) + (maxRoot or 24)) / 2), w = ROOT_W }
		lastVisible = visible
		return visible
	end

	local hasPath2D = pcall(function()
		return Path2DControlPoint.new(Pixels(0, 0, 0, 0))
	end)
	local pathPool = {}
	local pathUsed = 0

	local function getPath()
		pathUsed += 1
		local p = pathPool[pathUsed]
		if not p then
			p = Instance.new("Path2D")
			p.ZIndex = 1
			p.Parent = wiresLayer
			pathPool[pathUsed] = p
		end
		p.Visible = true
		p.ZIndex = 1
		return p
	end

	local function liveXY(id)
		local w = nodeWidgets[id]
		if w then
			return w.frame.Position.X.Offset, w.frame.Position.Y.Offset
		end
		local pos = positions[id]
		return pos.x, pos.y
	end

	local function drawBezier(x1, y1, x2, y2, active, isOff, fadeMul)
		local bg = Menu.colors.window[1]
		local target = if active then Menu.colors.tint[1] else Menu.colors.label2[1]
		local baseAlpha = if active then 0.92 elseif isOff then 0.16 else 0.42
		local alpha = baseAlpha * (fadeMul or 1)
		if alpha <= 0.01 then return end
		local col = bg:Lerp(target, alpha)

		local sx1, sy1 = cam.x + x1 * cam.scale, cam.y + y1 * cam.scale
		local sx2, sy2 = cam.x + x2 * cam.scale, cam.y + y2 * cam.scale
		local sdx = (sx2 - sx1) * 0.52

		if hasPath2D then
			local p = getPath()
			p.Color3 = col
			p.Thickness = math.max(1.2, (if active then 2.4 else 1.8) * cam.scale)
			p:SetControlPoints({
				Path2DControlPoint.new(Pixels(0, sx1, 0, sy1), Pixels(0, 0, 0, 0), Pixels(0, sdx, 0, 0)),
				Path2DControlPoint.new(Pixels(0, sx2, 0, sy2), Pixels(0, -sdx, 0, 0), Pixels(0, 0, 0, 0)),
			})
		end
	end

	local function renderWires()
		pathUsed = 0
		local rx, ry = liveXY("root")
		local rootOn = isNodeEnabled("root")
		for _, bId in ipairs(pt.branches) do
			local bw = nodeWidgets[bId]
			if bw and bw.frame.Visible then
				local bx, by = liveXY(bId)
				local active = dragState and dragState.active and dragState.id == bId
				local bOn = rootOn and isNodeEnabled(bId)
				local bFade = math.clamp(1 - bw.frame.BackgroundTransparency, 0, 1)
				drawBezier(rx + ROOT_W, ry + NODE_H / 2, bx, by + NODE_H / 2, active, not bOn, bFade)
				for _, sId in ipairs(pt.suborders[bId] or {}) do
					local sw = nodeWidgets[sId]
					if sw and sw.frame.Visible then
						local sx, sy = liveXY(sId)
						local sActive = dragState and dragState.active and (dragState.id == sId or dragState.id == bId)
						local sOn = bOn and isNodeEnabled(sId)
						local sFade = math.clamp(1 - sw.frame.BackgroundTransparency, 0, 1)
						drawBezier(bx + NODE_W, by + NODE_H / 2, sx, sy + NODE_H / 2, sActive, not sOn, sFade)
					end
				end
			end
		end
		for i = pathUsed + 1, #pathPool do
			pathPool[i].Visible = false
			pathPool[i]:SetControlPoints({})
		end
	end

	local function setWidgetAlpha(w, hidden, effOn, on, instant)
		local dur = if hidden then 0.18 else 0.22
		local edgeTr = Menu.colors.edge[2]
		local fill2Tr = Menu.colors.fill2[2]
		local tintAreaTr = Menu.colors.tintArea[2]
		local baseFrameTr = if hidden then 1 elseif effOn then 0 else 0.38
		local baseTitleTr = if hidden then 1 elseif effOn then 0 else 0.45
		local baseSubTr = if hidden then 1 elseif effOn then 0 else 0.5
		local baseStrokeTr = if hidden then 1 elseif w.isRoot then 0.55 else edgeTr
		Menu.Animate(w.frame, { BackgroundTransparency = baseFrameTr }, dur, instant)
		Menu.Animate(w.stroke, { Transparency = baseStrokeTr }, dur, instant)
		Menu.Animate(w.title, { TextTransparency = baseTitleTr }, dur, instant)
		Menu.Animate(w.sub, { TextTransparency = baseSubTr }, dur, instant)
		if w.gripIcon then
			Menu.Animate(w.gripIcon, { ImageTransparency = if hidden then 1 else Menu.colors.label3[2] }, dur, instant)
		end
		if w.expBtn and w.expIcon then
			Menu.Animate(w.expBtn, { BackgroundTransparency = if hidden then 1 else fill2Tr }, dur, instant)
			Menu.Animate(w.expIcon, { ImageTransparency = if hidden then 1 else Menu.colors.label2[2] }, dur, instant)
		end
		if hidden then
			Menu.Animate(w.cbBtn, { BackgroundTransparency = 1 }, dur, instant)
			Menu.Animate(w.cbStroke, { Transparency = 1 }, dur, instant)
			Menu.Animate(w.cbMark, { ImageTransparency = 1 }, dur, instant)
		else
			w.refreshCheck(on, instant)
		end
	end

	local function syncNodes(visible, instant)
		for id, w in pairs(nodeWidgets) do
			local isVis = visible[id] == true
			local wasShown = w.shown == true
			w.shown = isVis

			if isVis then
				w.visGen += 1
				local pos = positions[id]
				local on = isNodeEnabled(id)
				local effOn = on
				local pId = getParentOf(id)
				while pId do
					if not isNodeEnabled(pId) then effOn = false break end
					pId = getParentOf(pId)
				end

				w.sub.Text = getNodeSubtext(id)
				if w.expIcon then
					local open = pt.expanded[id] == true
					Menu.Animate(w.expIcon, { Rotation = if open then 90 else 0 }, 0.22, instant)
				end

				if not wasShown and not instant then
					w.frame.Visible = true
					w.frame.Position = Pixels(0, pos.x - 14, 0, pos.y)
					setWidgetAlpha(w, true, effOn, on, true)
					Menu.Animate(w.frame, { Position = Pixels(0, pos.x, 0, pos.y) }, 0.22, false)
					setWidgetAlpha(w, false, effOn, on, false)
				else
					w.frame.Visible = true
					if not (dragState and dragState.active and dragState.subtree[id]) then
						Menu.Animate(w.frame, { Position = Pixels(0, pos.x, 0, pos.y) }, 0.24, instant)
					end
					setWidgetAlpha(w, false, effOn, on, instant)
				end
			else
				if wasShown and not instant then
					w.visGen += 1
					local gen = w.visGen
					local curX = w.frame.Position.X.Offset
					local curY = w.frame.Position.Y.Offset
					Menu.Animate(w.frame, { Position = Pixels(0, curX - 14, 0, curY) }, 0.18, false)
					setWidgetAlpha(w, true, false, false, false)
					Menu.After(0.19, function()
						if w.visGen == gen and w.frame.Parent then
							w.frame.Visible = false
						end
					end)
				else
					w.frame.Visible = false
				end
			end
		end
	end

	local function refreshTree(instant)
		local visible = computeLayout()
		syncNodes(visible, instant)
		if instant then
			renderWires()
		else
			wireAnimUntil = os.clock() + 0.32
		end
	end

	local function buildNode(id)
		local def = NODE_DEFS[id]
		local isRoot = id == "root"
		local isBranch = def.branch == true
		local w = if isRoot then ROOT_W else NODE_W

		local frame = Instance.new("TextButton")
		frame.Name = id
		frame.AutoButtonColor = false
		frame.BorderSizePixel = 0
		frame.Text = ""
		frame.Active = true
		frame.Size = Pixels(0, w, 0, NODE_H)
		frame.ZIndex = 3
		frame.Parent = nodesLayer
		Menu.Paint(frame, { BackgroundColor3 = "group" }, true)
		Menu.Round(frame, 12)

		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Thickness = 1
		stroke.Parent = frame
		Menu.Paint(stroke, { Color = if isRoot then "tint" else "edge" }, true)
		if isRoot then stroke.Transparency = 0.55 end

		frame.MouseEnter:Connect(function()
			if not (dragState and dragState.active) then
				Menu.Paint(stroke, { Color = if isRoot then "tint" else "label3" })
			end
		end)
		frame.MouseLeave:Connect(function()
			if not (dragState and dragState.active and dragState.id == id) then
				Menu.Paint(stroke, { Color = if isRoot then "tint" else "edge" })
			end
		end)

		local leftX = 10
		local gripIcon
		if not isRoot then
			gripIcon = Instance.new("ImageLabel")
			gripIcon.BackgroundTransparency = 1
			gripIcon.Image = icons.grip
			gripIcon.ScaleType = Enum.ScaleType.Fit
			gripIcon.AnchorPoint = Vector2.new(0, 0.5)
			gripIcon.Position = Pixels(0, leftX, 0.5, 0)
			gripIcon.Size = Pixels(0, 14, 0, 14)
			gripIcon.Parent = frame
			Menu.Paint(gripIcon, { ImageColor3 = "label3" }, true)
			leftX += 18
		end

		local rightReserve = if isBranch then 58 else 36
		local title = Instance.new("TextLabel")
		title.BackgroundTransparency = 1
		title.FontFace = fonts.SemiBold
		title.Text = Gui.Translate(def.title)
		title.TextSize = 14
		title.Position = Pixels(0, leftX, 0, 7)
		title.Size = Pixels(1, -leftX - rightReserve, 0, 18)
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextYAlignment = Enum.TextYAlignment.Center
		title.TextTruncate = Enum.TextTruncate.AtEnd
		title.Parent = frame
		Menu.Paint(title, { TextColor3 = "label" }, true)

		local sub = Instance.new("TextLabel")
		sub.BackgroundTransparency = 1
		sub.FontFace = fonts.Regular
		sub.Text = ""
		sub.TextSize = 12
		sub.Position = Pixels(0, leftX, 0, 25)
		sub.Size = Pixels(1, -leftX - rightReserve, 0, 16)
		sub.TextXAlignment = Enum.TextXAlignment.Left
		sub.TextYAlignment = Enum.TextYAlignment.Center
		sub.TextTruncate = Enum.TextTruncate.AtEnd
		sub.Parent = frame
		Menu.Paint(sub, { TextColor3 = "label2" }, true)

		local expBtn, expIcon
		if isBranch then
			expBtn = Instance.new("TextButton")
			expBtn.AutoButtonColor = false
			expBtn.BorderSizePixel = 0
			expBtn.Text = ""
			expBtn.AnchorPoint = Vector2.new(1, 0.5)
			expBtn.Position = Pixels(1, -34, 0.5, 0)
			expBtn.Size = Pixels(0, 20, 0, 20)
			expBtn.Parent = frame
			Menu.Paint(expBtn, { BackgroundColor3 = "fill2" }, true)
			Menu.Round(expBtn, 6)
			expBtn.MouseEnter:Connect(function() Menu.Paint(expBtn, { BackgroundColor3 = "fill" }) end)
			expBtn.MouseLeave:Connect(function() Menu.Paint(expBtn, { BackgroundColor3 = "fill2" }) end)

			expIcon = Instance.new("ImageLabel")
			expIcon.BackgroundTransparency = 1
			expIcon.Image = icons.forward
			expIcon.ScaleType = Enum.ScaleType.Fit
			expIcon.AnchorPoint = Vector2.new(0.5, 0.5)
			expIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
			expIcon.Size = UDim2.new(0.62, 0, 0.62, 0)
			expIcon.Rotation = if pt.expanded[id] then 90 else 0
			expIcon.Parent = expBtn
			Menu.Paint(expIcon, { ImageColor3 = "label2" }, true)

			expBtn.MouseButton1Click:Connect(function()
				pt.expanded[id] = not pt.expanded[id]
				saveConfig()
				refreshTree(false)
			end)
		end

		local cbBtn = Instance.new("TextButton")
		cbBtn.AutoButtonColor = false
		cbBtn.BorderSizePixel = 0
		cbBtn.Text = ""
		cbBtn.AnchorPoint = Vector2.new(0.5, 0.5)
		cbBtn.Position = Pixels(1, -20, 0.5, 0)
		cbBtn.Size = Pixels(0, 20, 0, 20)
		cbBtn.BackgroundColor3 = Menu.colors.tint[1]
		cbBtn.BackgroundTransparency = if isNodeEnabled(id) then 0 else 1
		cbBtn.Parent = frame
		Menu.Round(cbBtn, 6)

		local cbStroke = Instance.new("UIStroke")
		cbStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		cbStroke.Thickness = 1.5
		cbStroke.Parent = cbBtn
		Menu.Paint(cbStroke, { Color = "label3" }, true)

		local cbMark = Instance.new("ImageLabel")
		cbMark.BackgroundTransparency = 1
		cbMark.Image = icons.check
		cbMark.ScaleType = Enum.ScaleType.Fit
		cbMark.AnchorPoint = Vector2.new(0.5, 0.5)
		cbMark.Position = UDim2.new(0.5, 0, 0.5, 0)
		cbMark.Size = UDim2.new(0.62, 0, 0.62, 0)
		cbMark.ImageColor3 = Menu.colors.onTint[1]
		cbMark.Parent = cbBtn

		local markScale = Instance.new("UIScale")
		markScale.Scale = if isNodeEnabled(id) then 1 else 0.72
		markScale.Parent = cbMark

		local lastCheckVal = nil

		local function refreshCheck(val, instant)
			cbBtn.BackgroundColor3 = Menu.colors.tint[1]
			cbMark.ImageColor3 = Menu.colors.onTint[1]
			local changed = lastCheckVal ~= nil and lastCheckVal ~= val
			lastCheckVal = val
			local dur = 0.28
			Menu.Animate(cbBtn, { BackgroundTransparency = if val then 0 else 1 }, dur, instant)
			Menu.Animate(cbStroke, { Transparency = if val then 1 else Menu.colors.label3[2] }, dur, instant)
			Menu.Animate(cbMark, { ImageTransparency = if val then 0 else 1 }, 0.24, instant)
			if instant or not Settings.look.animations then
				markScale.Scale = if val then 1 else 0.72
			elseif changed then
				Menu.Animate(markScale, { Scale = if val then 1 else 0.72 }, 0.26, false)
			end
		end

		cbBtn.MouseEnter:Connect(function()
			if not isNodeEnabled(id) then
				Menu.Paint(cbStroke, { Color = "label2" })
			end
		end)
		cbBtn.MouseLeave:Connect(function()
			if not isNodeEnabled(id) then
				Menu.Paint(cbStroke, { Color = "label3" })
			end
		end)

		cbBtn.MouseButton1Click:Connect(function()
			setNodeEnabled(id, not isNodeEnabled(id))
			refreshTree(false)
		end)

		frame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton3 then
				panState = { start = input.Position, cx = cam.x, cy = cam.y }
				return
			end
			if not isPress(input) then return end

			local pId = getParentOf(id)
			local list = pId and getChildrenOf(pId)
			local canDrag = list and #list > 1
			local subtree = { [id] = true }
			local orig = { [id] = { x = positions[id].x, y = positions[id].y } }
			if isBranch and pt.expanded[id] then
				for _, cid in ipairs(pt.suborders[id] or {}) do
					subtree[cid] = true
					if positions[cid] then
						orig[cid] = { x = positions[cid].x, y = positions[cid].y }
					end
				end
			end

			dragState = {
				id = id,
				list = list,
				canDrag = canDrag,
				startPos = input.Position,
				origY = positions[id].y,
				orig = orig,
				subtree = subtree,
				dy = 0,
				active = false,
			}

			Menu.Drag(input, function(pos)
				if not dragState then return end
				local dx = pos.X - dragState.startPos.X
				local dy = pos.Y - dragState.startPos.Y
				if not dragState.active then
					if not dragState.canDrag or (math.abs(dx) + math.abs(dy) < 6) then
						return
					end
					dragState.active = true
					frame.ZIndex = 20
					Menu.Paint(stroke, { Color = "tint" })
					dropGhost.Size = Pixels(0, positions[id].w, 0, NODE_H)
					dropGhost.Position = Pixels(0, positions[id].x, 0, positions[id].y)
					dropGhost.Visible = true
				end

				local worldDy = dy / cam.scale
				dragState.dy = worldDy
				for sid in pairs(dragState.subtree) do
					local sw = nodeWidgets[sid]
					local b = dragState.orig[sid]
					if sw and b then
						sw.frame.Position = Pixels(0, b.x, 0, b.y + worldDy)
					end
				end

				local sibs = dragState.list
				local idx = table.find(sibs, id)
				local centerY = dragState.origY + worldDy + NODE_H / 2
				local swapped = false
				if idx and idx > 1 then
					local prevId = sibs[idx - 1]
					if centerY < positions[prevId].y + NODE_H / 2 then
						sibs[idx], sibs[idx - 1] = prevId, id
						swapped = true
					end
				end
				if not swapped and idx and idx < #sibs then
					local nextId = sibs[idx + 1]
					if centerY > positions[nextId].y + NODE_H / 2 then
						sibs[idx], sibs[idx + 1] = nextId, id
						swapped = true
					end
				end

				if swapped then
					saveConfig()
					local visible = computeLayout()
					Menu.Animate(dropGhost, { Position = Pixels(0, positions[id].x, 0, positions[id].y) }, 0.18)
					syncNodes(visible, false)
					wireAnimUntil = os.clock() + 0.3
				end
				renderWires()
			end, function()
				if not dragState then return end
				local wasActive = dragState.active
				dragState = nil
				frame.ZIndex = 3
				dropGhost.Visible = false
				Menu.Paint(stroke, { Color = if isRoot then "tint" else "edge" })
				if wasActive then
					refreshTree(false)
				elseif isBranch then
					pt.expanded[id] = not pt.expanded[id]
					saveConfig()
					refreshTree(false)
				end
			end)
		end)

		nodeWidgets[id] = {
			id = id,
			isRoot = isRoot,
			shown = false,
			visGen = 0,
			frame = frame,
			stroke = stroke,
			title = title,
			sub = sub,
			gripIcon = gripIcon,
			expBtn = expBtn,
			expIcon = expIcon,
			cbBtn = cbBtn,
			cbStroke = cbStroke,
			cbMark = cbMark,
			refreshCheck = refreshCheck,
		}
	end

	track(RunService.RenderStepped:Connect(function()
		if (dragState and dragState.active) or os.clock() < wireAnimUntil then
			renderWires()
		end
	end))

	canvas.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton3 or isPress(input) then
			panState = { start = input.Position, cx = cam.x, cy = cam.y }
		end
	end)

	track(UserInputService.InputChanged:Connect(function(input)
		if panState and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			cam.x = math.round(panState.cx + (input.Position.X - panState.start.X))
			cam.y = math.round(panState.cy + (input.Position.Y - panState.start.Y))
			viewport.Position = Pixels(0, cam.x, 0, cam.y)
			renderWires()
		elseif input.UserInputType == Enum.UserInputType.MouseWheel then
			local m = UserInputService:GetMouseLocation()
			local ap, as = canvas.AbsolutePosition, canvas.AbsoluteSize
			if m.X >= ap.X and m.X <= ap.X + as.X and m.Y >= ap.Y and m.Y <= ap.Y + as.Y then
				local nextScale = math.clamp(math.round((cam.scale + (if input.Position.Z > 0 then 0.1 else -0.1)) * 10) / 10, 0.6, 1.3)
				if nextScale ~= cam.scale then
					local ratio = nextScale / cam.scale
					local mx, my = m.X - ap.X, m.Y - ap.Y
					cam.x = math.round(mx - (mx - cam.x) * ratio)
					cam.y = math.round(my - (my - cam.y) * ratio)
					cam.scale = nextScale
					vpScale.Scale = cam.scale
					viewport.Position = Pixels(0, cam.x, 0, cam.y)
					renderWires()
				end
			end
		end
	end))

	track(UserInputService.InputEnded:Connect(function(input)
		if panState and (input.UserInputType == Enum.UserInputType.MouseButton3 or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			panState = nil
		end
	end))

	page.Destroying:Connect(function()
		for _, c in ipairs(conns) do
			c:Disconnect()
		end
		table.clear(conns)
	end)

	buildNode("root")
	for _, bId in ipairs(pt.branches) do
		buildNode(bId)
		for _, sId in ipairs(pt.suborders[bId] or {}) do
			buildNode(sId)
		end
	end

	refreshTree(true)
end
