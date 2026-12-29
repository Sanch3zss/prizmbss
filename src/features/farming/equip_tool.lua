function equipTool(toolName, force)
	local done = nil
	for _, stat in ipairs(Game:Cache("Collectors")) do
		if stat == toolName then
			done = true
		else
			done = nil
			continue
		end
		break
	end
	if not done then
		Console.warn(toolName, "is not owned")
		Controls["Auto RBC Tool"].Set(false)
		return
	end
	logActivity(3, "Getting " .. toolName)
	Console.log("Getting", toolName)
	local ok = false
	for i = 1, 4 do
		if not ok then
			ok = pcall(function()
				local petalShop
				if toolName == "Tide Popper" then
					petalShop = ShopPositions.BlueHQ
				elseif toolName == "Dark Scythe" then
					petalShop = ShopPositions.RedHQ
				else
					if toolName ~= "Petal Wand" then
						if toolName ~= "Gummyballer" then
							return
						end
						SpecialMoves["Glue Dispenser"](ShopPositions.GummyBearShop)
						return
					end
					petalShop = ShopPositions["Petal Shop"]
				end
				goTo(petalShop, toolName)
			end)
		end
	end
	if not ok then
		task.wait(1)
		error("return", 0)
	end
	task.wait(0.25)
	Game:Event("ItemPackageEvent", "Equip", { Type = toolName, Category = "Collector" })
	if force or toolName ~= "Gummyballer" then
		return
	end
	getHumanoid().Health = 0
	LocalPlayer.CharacterAdded:Wait()
	task.wait(1)
end
