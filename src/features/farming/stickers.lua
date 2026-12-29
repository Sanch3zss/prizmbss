function logActivity(activity, taskName)
	State.activity = activity or State.activity
	if taskName or activity == 1 then
		State.task = taskName
	end
end

function useStickerPrinter(name)
	if not getCachedTime(name) then
		local lastPrint = Game:Cache({ "SystemTimes", "StickerPrinter" })
		if lastPrint and workspace:GetServerTimeNow() - lastPrint <= 3600 then
			setCachedTime(name, os.time() + 3600 - (workspace:GetServerTimeNow() - lastPrint))
			return
		end
	end
	if not Settings.toys.printereggs or not next(Settings.toys.printereggs) then
		Controls["Auto Sticker Printer"].Set(false)
		Gui.Notify("Auto Sticker Printer", "No egg types selected")
		return
	end
	local items = Inventory:Fetch()
	local eggName = nil
	for selectedEgg in pairs(Settings.toys.printereggs) do
		if items[selectedEgg] then
			eggName = selectedEgg
			break
		end
	end
	if not eggName then
		setCachedTime(name, os.time() + 300)
		return
	end
	logActivity(3, "Sticker Printer")
	Console.log("Doing Sticker Printer (" .. eggName .. ")")
	goTo(workspace.Toys[name].Platform.Position, name)
	Game:Event("StickerPrinterActivate", eggName)
	task.wait(0.5)
	setCachedTime(name, os.time() + 3608)
	task.wait(8)
	Interface:closeEggMenu()
end

function useStickerStacker(placeName)
	local lastStack = ToyUser.time[placeName]
	if lastStack and os.clock() - lastStack < 300
		or Settings.toys.stackmethod == "Tickets" and not Inventory:Has({ Ticket = 25 }) then
		return
	end

	local function addToStack(item, message)
		logActivity(3, "Sticker Stacker")
		Console.log(message)
		goTo(workspace.Toys[placeName].Platform.Position, placeName)
		ToyUser.time[placeName] = os.clock()
		Game:Event("StickerStackActivate", item)
	end

	if Settings.toys.stackmethod ~= "Stickers" then
		addToStack("Tickets", "Doing Sticker Stacker")
		return
	end
	if not Settings.toys.stackselect or not next(Settings.toys.stackselect) then
		Controls["Auto Sticker Stacker"].Set(false)
		Gui.Notify("Auto Sticker Stacker", "No stickers selected")
		return
	end
	for _, sticker in ipairs(secureCall(Game.StickerStack.GetDonatableStickerFiles, Game:Cache()) or {}) do
		local typeName = secureCall(sticker.GetTypeName, sticker)
		if typeName and not string.find(typeName, "Star Sign") and not string.find(typeName, "Cub Skin")
			and Settings.toys.stackselect[typeName] then
			addToStack(sticker, "Doing Sticker Stacker (" .. typeName .. ")")
			return
		end
	end
	ToyUser.time[placeName] = os.clock()
end

function discardStickers()
	if Settings.toys.discardselect then
		local count = 0
		for key in pairs(Settings.toys.discardselect) do
			count += 1
		end
		if count ~= 0 then
			Inventory.time.discardstickers = os.clock()
			local stats = Game:Cache("Stickers")
			for _, entry in ipairs(stats.Book) do
				local typeName = secureCall(entry.GetTypeName, entry)
				if typeName and not string.find(typeName, "Star Sign")
					and (not string.find(typeName, "Cub Skin") and Settings.toys.discardselect[typeName]) then
					Console.log("Discarding", typeName)
					Game:Event("StickerDiscard", entry)
					task.wait(0.25)
				end
			end
			for _, entry in ipairs(stats.Inbox) do
				local typeName = secureCall(entry.GetTypeName, entry)
				if typeName and not string.find(typeName, "Star Sign")
					and (not string.find(typeName, "Cub Skin") and Settings.toys.discardselect[typeName]) then
					Console.log("Discarding", typeName)
					Game:Event("StickerDiscard", entry)
					task.wait(0.25)
				end
			end
			return
		end
	end
	Controls["Auto Delete Stickers"].Set(false)
	Gui.Notify("Auto Delete Stickers", "No stickers selected")
end
