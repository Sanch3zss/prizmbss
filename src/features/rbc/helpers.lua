RoboBear = {
	all = {
		"Blue Flower Field", "Clover Field", "Dandelion Field", "Sunflower Field", "Mushroom Field", "Bamboo Field",
		"Spider Field", "Strawberry Field", "Pineapple Patch", "Stump Field", "Pine Tree Forest", "Rose Field",
		"Cactus Field", "Pumpkin Patch", "Mountain Top Field", "Coconut Field", "Pepper Patch", "Blue Pollen",
		"Blue Flowers", "Red Pollen", "Red Flowers", "White Pollen", "White Flowers",
	},
	blue = { "Blue Flower Field", "Bamboo Field", "Stump Field", "Pine Tree Forest", "Mountain Top Field" },
	red = { "Mushroom Field", "Strawberry Field", "Rose Field", "Mountain Top Field", "Pepper Patch" },
	white = { "Sunflower Field", "Dandelion Field", "Spider Field", "Pineapple Patch", "Coconut Field" },
	bluebees = {
		Digital = 1, Windy = 2, Bear = 3, Tabby = 4, Vicious = 5, Cobalt = 6, Basic = 7, Cool = 8, Fuzzy = 9,
		Music = 10, Rage = 11, Commander = 12, Frosty = 13, Bubble = 14, Tadpole = 15, Looker = 16, Ninja = 17,
		Bomber = 18, Buoyant = 19, Bucko = 20, Bumble = 21, Shocked = 22, Gummy = 23, Puppy = 24,
	},
	redbees = {
		Digital = 1, Vicious = 2, Bear = 3, Tabby = 4, Photon = 5, Festive = 6, Crimson = 7, Basic = 8, Riley = 9,
		Rad = 10, Brave = 11, Commander = 12, Carpenter = 13, Precise = 14, Spicy = 15, Vector = 16, Fuzzy = 17,
	},
	whitebees = { Digital = 1, Tabby = 2, Bear = 3, Photon = 4, Gummy = 5, Vector = 6 },
	cogupgrades = { "Botnet", "Credit", "RAM", "Subscribe", "beeBay", "Stack Overflow" },
	upgrades = {},
	bluepollen = { "Blue Pollen", "Blue Flowers" },
	redpollen = { "Red Pollen", "Red Flowers" },
	whitepollen = { "White Pollen", "White Flowers" },
	frame = LocalPlayer.PlayerGui.ScreenGui.RoboBearPrompt,
	challenge = LocalPlayer.PlayerGui.ScreenGui.ChallengeInfo.RBChallengeInfo,
}

function RoboBear:HandleCogmowers(label)
	local part = nil
	local object = nil
	local cogGroup = nil
	if Settings.rbc.goldcogmowers then
		part, object = self.Mob("goldcogs", true)
		cogGroup = "goldcogs"
	end
	if not part and label then
		part, object = self.Mob("cogs", true)
		cogGroup = "cogs"
	end
	if not part then
		return
	end
	if Settings.rbc.mask and not LocalPlayer.Character:FindFirstChild(Settings.rbc.redmask) then
		equipMask(Settings.rbc.redmask)
	end
	if cogGroup == "goldcogs" then
		tokenIds.autofarm["11804999942"] = true
		Console.log("RBC: Killing gold cogmowers in", object.Name)
	else
		Console.log("RBC: Killing cogmowers in", object.Name)
	end
	local startTime = os.clock()
	setField(object.Name)
	logActivity(3, cogGroup == "goldcogs" and "Killing gold cogmowers" or "Killing cogmowers")
	while os.clock() - startTime < (cogGroup == "goldcogs" and 6 or 1) and RunService.Heartbeat:Wait() do
		if part then
			startTime = os.clock()
		end
		part = self.Mob(cogGroup)
		if object.Name == "Mountain Top Field" and Objects.mondo then
			killMondo(true, true)
		else
			local avoid = {}
			goToField()
			if Settings.combat.avoidmobs then
				fightNearbyBugs()
			end
			if Settings.autofarm.autosprinkler and Sprinklers.field ~= object.Name then
				Sprinklers:Handle()
			end
			if Settings.rbc.materialsenabled then
				local options = {
					RBC = true,
					Round = "Round " .. (tonumber(string.match(self.challenge.MainFrame.RoundLabel.Text, "%d+")) or 99),
				}
				local mobs = {}
				mobs[cogGroup == "goldcogs" and "Golden Cogmowers" or "Field Cogmowers"] = true
				options.Mobs = mobs
				useMaterials(options)
			end
			if Settings.face.shiftlock then
				Interface:handleShiftLock(true)
			end
			if Settings.rbc.trackmobs then
				for key, list in pairs(getupvalue(require(ReplicatedStorage.LocalFlyingEntity).Destroy, 3)) do
					if key ~= "Bee" and key ~= "Mechsquito" then
						for key in pairs(list) do
							if key.Alive then
								local field = fieldAt(key.Pos)
								if field and field.Name == object.Name then
									avoid[key.Pos] = 15
									if key.Moving and key.PosNext then
										RoboBear.Avoid(avoid, key.Pos, key.PosNext, 10)
									end
								end
							end
						end
					end
				end
			else
				for object in pairs(Objects.cogs) do
					local body = object:FindFirstChild("Body")
					if body then
						avoid[body.Position] = 20
					end
				end
				for goldcog in pairs(Objects.goldcogs) do
					local body = goldcog:FindFirstChild("Body")
					if body then
						avoid[body.Position] = 20
					end
				end
				for cogturret in pairs(Objects.cogturrets) do
					local body = cogturret:FindFirstChild("Body")
					if body then
						avoid[body.Position] = 20
					end
				end
			end
			for cogsaw in pairs(Objects.cogsaws) do
				RoboBear.Avoid(avoid, cogsaw.Start, cogsaw.End, 10)
			end
			farmStep({
				rbc = true,
				avoid = avoid,
				origin = part and part.Position or nil,
				range = part and 44 or nil,
				skipoverlap = true,
			})
		end
	end
	if (not label or string.find(label.Text, "Complete"))
		and (not Settings.rbc.goldcogmowers or not self.Mob("goldcogs", true)) then
		return true
	end
	self:HandleCogmowers(label)
end

function RoboBear.Mob(groupName, anyField)
	local best = nil
	for object in pairs(Objects[groupName]) do
		local body = object:FindFirstChild("Body")
		if body then
			local field = fieldAt(body.Position)
			if field and (anyField and unlockedFields[field.Name] or field == fieldPart) then
				local distance = distanceTo(body.Position)
				if not best or distance < best.d then
					best = { d = distance, v = body, field = field }
				end
			end
		end
	end
	if best then
		return best.v, best.field
	end
end

function RoboBear.DefaultMask()
	if Settings.rbc.mask or Settings.rbc.tool then
		if Settings.rbc.mask
			and not LocalPlayer.Character:FindFirstChild(Settings.rbc[string.lower(Settings.rbc.preset) .. "mask"]) then
			equipMask(Settings.rbc[string.lower(Settings.rbc.preset) .. "mask"], true)
		end
		if Settings.rbc.tool
			and not LocalPlayer.Character:FindFirstChild(Settings.rbc[string.lower(Settings.rbc.preset) .. "tool"]) then
			equipTool(Settings.rbc[string.lower(Settings.rbc.preset) .. "tool"], true)
		end
		if distanceTo(ShopPositions.GummyBearShop) < 500 then
			getHumanoid().Health = 0
			LocalPlayer.CharacterAdded:Wait()
			task.wait(1)
			return
		end
	end
end

function RoboBear.Avoid(dangers, from, to, spacing)
	local offset = to - from
	local distance = offset.magnitude
	if distance >= spacing then
		local direction = offset.unit
		for i = 1, math.floor(distance / spacing) - 1 do
			dangers[from + direction * i * spacing] = 15
		end
	end
end

function RoboBear.Priority(quest, pollen)
	if not quest.Pollen and not quest.Field then
		return 100
	end
	if quest.Pollen ~= pollen and not findInText(RoboBear[string.lower(pollen)], quest.Text.Text) then
		if quest.Pollen ~= "White" and not findInText(RoboBear.white, quest.Text.Text) then
			return 10
		end
		return 2
	end
	return 1
end

function RoboBear.EquipForColor(colorName)
	local mask = Settings.rbc[colorName .. "mask"]
	local tool = Settings.rbc[colorName .. "tool"]
	if Settings.rbc.mask and not LocalPlayer.Character:FindFirstChild(mask) then
		equipMask(mask, true)
	end
	if Settings.rbc.tool and not LocalPlayer.Character:FindFirstChild(tool) then
		equipTool(tool, true)
	end
end

function RoboBear.EquipForField(target)
	local preset = Settings.rbc.preset
	if target.Pollen then
		RoboBear.EquipForColor(string.lower(target.Pollen))
	elseif target.Field == "Mountain Top Field" and (preset == "Red" or preset == "Blue") then
		RoboBear.EquipForColor(string.lower(preset))
	else
		for _, colorName in ipairs({ "red", "blue", "white" }) do
			if findInText(RoboBear[colorName], target.Field) then
				RoboBear.EquipForColor(colorName)
				break
			end
		end
	end
	if distanceTo(ShopPositions.GummyBearShop) < 500 then
		getHumanoid().Health = 0
		LocalPlayer.CharacterAdded:Wait()
		task.wait(1)
	end
end

function RoboBear.DisableIfEmpty(choices, switchName, message)
	for _, choice in pairs(choices or {}) do
		if choice[1] then
			return
		end
	end
	Controls[switchName].Set(false)
	Gui.Notify(switchName, message)
end

function RoboBear.MaintainPrecision()
	local challenge = Game:Cache({ "RoboChallenges", "ActiveChallenge" })
	local precision = Buffs.Precision
	if Settings.rbc.precisemin ~= 1 and not (challenge and Settings.rbc.precisemin <= challenge.Round)
		or precision and precision.Text.Text == "x10" and precision.Percent.Size.Y.Scale >= 0.5 then
		return
	end
	Console.log("Maintaining 10x Precision")
	setField("Rose Field")
	local startTime = os.clock()
	while os.clock() - startTime < 90 do
		if Buffs.Precision and Buffs.Precision.Text.Text == "x10"
			and Buffs.Precision.Percent.Size.Y.Scale >= 0.5 or not RunService.Heartbeat:Wait() then
			break
		end
		if not Settings.convert.convertHoney and not Settings.convert.convertHiveBalloon
			or not shouldConvert(true) then
			logActivity(1, "Keeping 10x Precision")
			goToField()
			if Settings.combat.avoidmobs then
				fightNearbyBugs()
			end
			if Settings.autofarm.autosprinkler and Sprinklers.field ~= fieldPart.Name then
				Sprinklers:Handle()
			end
			if Settings.face.shiftlock then
				Interface:handleShiftLock(true)
			end
			farmStep({ nowait = true })
		elseif shouldConvert() then
			convertHoney()
		end
	end
end

function RoboBear.HasHomepage()
	if not Settings.rbc.homepage then
		return false
	end
	local upgrade = RoboBear.frame.MainFrame.UpgradeLog:FindFirstChild("UGEntry")
	local title = upgrade and upgrade.TitleLbl.Text
	return title and string.find(title, "Homepage") and Settings.rbc.homepagemin <= tonumber(string.match(title, "%d+"))
end

function RoboBear.PickColorField(color)
	if RoboBear.HasHomepage() then
		local homepageFields = { Red = "Mushroom Field", Blue = "Blue Flower Field", White = "Dandelion Field" }
		return homepageFields[color]
	end
	if color == "Blue" and Settings.rbc.bestbluefield == "Stump Field" and not isMobReady(Spawners.StumpSnail) then
		Settings.rbc.bestbluefield = "Pine Tree Forest"
	elseif color == "White" and Settings.rbc.bestwhitefield == "Coconut Field" and not isMobReady(Spawners.CoconutCrab) then
		Settings.rbc.bestwhitefield = "Spider Field"
	end
	return Settings.rbc["best" .. string.lower(color) .. "field"]
end

function RoboBear.HasUnfinished(labels)
	for _, label in ipairs(labels) do
		if not string.find(label.Text, "Complete") then
			return true
		end
	end
	return false
end

function RoboBear.GetMobsInField(mobs, wantedField)
	local bodies = {}
	for mob in pairs(mobs) do
		local body = mob:FindFirstChild("Body")
		local field = body and fieldAt(body.Position)
		if field and field.Name == wantedField then
			table.insert(bodies, body)
		end
	end
	return bodies
end

function RoboBear.ScoreTask(text)
	local preset = Settings.rbc.preset
	local presetName = string.lower(preset)
	if string.find(text, "Convert") then
		return -25
	elseif findInText(RoboBear[presetName], text) or findInText(RoboBear[presetName .. "pollen"], text) then
		return 2
	elseif findInText(RoboBear.white, text) or findInText(RoboBear.whitepollen, text) then
		return 1
	elseif preset == "Blue" and (findInText(RoboBear.red, text) or findInText(RoboBear.redpollen, text))
		or preset == "Red" and (findInText(RoboBear.blue, text) or findInText(RoboBear.bluepollen, text)) then
		return -1
	elseif not findInText(RoboBear.all, text) and (string.find(text, "Make") or string.find(text, "Collect")) then
		if string.find(text, "Goo") then
			return 3
		elseif string.find(text, "Honey") or string.find(text, "Pollen") then
			return 8
		end
	end
	return 0
end
