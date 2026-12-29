function killStumpSnail(fromQuest)
	if Settings.puffshrooms.enabled and findPuffshroom() or Settings.sprouts.enabled and findSprout()
		or isMobReady(Spawners.StumpSnail) then
		return
	end
	local allowed = not fromQuest
		and (Settings.combat.demonmask and Settings.combat.dmwhitelist and Settings.combat.dmwhitelist["Stump Snail"])
	if allowed and not LocalPlayer.Character:FindFirstChild("Demon Mask") then
		equipMask("Demon Mask")
	end
	if not allowed and (Settings.convert.autoHoneyMask or Settings.combat.demonmask) and ((Settings.vars.movement == "Tween" or Settings.convert.defaultMask ~= "Demon Mask")
		and not LocalPlayer.Character:FindFirstChild(Settings.convert.defaultMask)) then
		equipMask(Settings.convert.defaultMask)
	end
	State.task = "Killing Stump Snail"
	setField("Stump Field")
	goToField()
	if not State.stumpsnail or not State.stumpsnail.Parent or not State.stumpsnail.Parent.Parent then
		for object in pairs(Objects.stumpsnail) do
			local target = object:FindFirstChild("Target")
			if target and target.Value and target.Value.Name == LocalPlayer.Name then
				State.stumpsnail = object.HumanoidRootPart
			else
				continue
			end
			break
		end
	end
	if not State.stumpsnail then
		error("return", 0)
	end
	if Settings.autofarm.autosprinkler and Sprinklers.field ~= "Stump Field" then
		Sprinklers:Handle()
	end
	local stumpSnail = Settings.combat.stingers and Settings.combat.wlstingers and Settings.combat.wlstingers["Stump Snail"]
	local stumpSnail2 = Settings.combat.starsaw and Settings.combat.wlstarsaw and Settings.combat.wlstarsaw["Stump Snail"]
	if stumpSnail or stumpSnail2 then
		useMaterials({ Skip = true, Stingers = stumpSnail, Starsaw = stumpSnail2 })
	end
	if Settings.face.shiftlock then
		Interface:handleShiftLock(true)
	end
	farmStep({ avoid = { [State.stumpsnail.Position] = 25 }, skipoverlap = true })
	error("return", 0)
end
