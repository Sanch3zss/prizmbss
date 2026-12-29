function equipMask(maskName, force)
	local done = nil
	for _, stat in ipairs(Game:Cache("Accessories")) do
		if stat == maskName then
			done = true
		else
			done = nil
			continue
		end
		break
	end
	if not done then
		Controls["Auto Honey Mask"].Set(false)
		Controls["Auto RBC Mask"].Set(false)
		if maskName == "Demon Mask" then
			Controls["Auto Demon Mask"].Set(false)
		end
		Console.warn(maskName, "is not owned")
		return
	end
	logActivity(3, "Getting " .. maskName)
	Console.log("Getting", maskName)
	local ok = false
	for i = 1, 4 do
		if not ok then
			ok = pcall(function()
				if maskName == "Bubble Mask" then
					goTo(ShopPositions.BlueHQ, maskName)
					return
				end
				local lavaShop
				if maskName == "Diamond Mask" then
					lavaShop = ShopPositions.DiamondMaskShop
				elseif maskName == "Fire Mask" then
					lavaShop = ShopPositions.RedHQ
				elseif maskName == "Demon Mask" then
					lavaShop = ShopPositions.LavaShop
				else
					if maskName ~= "Honey Mask" then
						if maskName ~= "Gummy Mask" then
							return
						end
						SpecialMoves["Glue Dispenser"](ShopPositions.GummyBearShop)
						return
					end
					lavaShop = ShopPositions.Ace
				end
				goTo(lavaShop, maskName)
			end)
		end
	end
	if not ok then
		task.wait(1)
		error("return", 0)
	end
	task.wait(0.25)
	Game:Event("ItemPackageEvent", "Equip", { Type = maskName, Category = "Accessory" })
	if force or maskName ~= "Gummy Mask" then
		return
	end
	getHumanoid().Health = 0
	LocalPlayer.CharacterAdded:Wait()
	task.wait(1)
end
