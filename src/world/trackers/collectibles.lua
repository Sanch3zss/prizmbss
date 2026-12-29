if workspace:FindFirstChild("Collectibles") then
	local function tweenToItem(position)
		local distance = distanceTo(position)
		local tween = TweenService:Create(getRoot(), TweenInfo.new(distance / 200, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { CFrame = CFrame.new(position) })
		stopMovement()
		Console.log("Collecting rare item")
		State.fasttween = true
		tween:Play()
		tween.Completed:Wait()
		task.wait(distance > 200 and 0.3 or 0.1)
		State.fasttween = nil
	end

	local function registerCollectible(child)
		local decal = child:FindFirstChild("FrontDecal") or child:WaitForChild("FrontDecal", 2)
		if not decal or not child.Parent then
			return
		end
		local texture = decal.Texture
		local rare = Settings.detected.fastraretween and not State.stop and not State.fasttween and not State.stopfasttween
		if rare then
			local matched = string.match(texture, "%d+")
			rare = if State.rares[matched] then State.rares[matched] else State.rares.Sticker and child:FindFirstChild("Spots")
		end
		if rare then
			tweenToItem(child.Position)
			if not Inventory.IsCollected(child) then
				Objects.tokens[child] = os.clock()
			end
		elseif texture == "rbxassetid://1629547638" then
			Objects.tokenlink[child] = true
		else
			Objects.tokens[child] = os.clock()
			if Inventory.TrackLoot then
				Inventory.TrackLoot(texture, child.Position)
			end
		end
	end

	Connections:Add("collectibles", workspace.Collectibles.ChildAdded:Connect(registerCollectible))
	for _, child in ipairs(workspace.Collectibles:GetChildren()) do
		task.spawn(registerCollectible, child)
	end
	Connections:Add("collectibles2", workspace.Collectibles.ChildRemoved:Connect(function(child)
		Objects.tokenlink[child] = nil
		Objects.tokens[child] = nil
		Objects.passedtokens[child] = nil
	end))
end
local options = {
	["rbxassetid://3690982763"] = "sprinkler",
	["rbxassetid://3012679515"] = "coconut",
	["rbxassetid://2863122826"] = "microconverter",
	["rbxassetid://2863468407"] = "fielddice",
	["rbxassetid://1838129169"] = "gumdrops",
	["rbxassetid://2314214749"] = "stinger",
}
for _, child in ipairs(LocalPlayer.PlayerGui.ScreenGui.PlayerActivesGui:GetChildren()) do
	threadCount += 1
	Connections:Add(threadCount, child.ChildAdded:Connect(function(child2)
		if child2.Name == "ProtoTile" then
			local entry = options[child2.Stage.IconLabel.Image]
			if entry then
				Objects.slots[entry] = child
			end
		end
	end))
	threadCount += 1
	Connections:Add(threadCount, child.ChildRemoved:Connect(function(child)
		if child.Name == "ProtoTile" then
			local entry = options[child.Stage.IconLabel.Image]
			if entry then
				Objects.slots[entry] = nil
			end
		end
	end))
	local protoTile = child:FindFirstChild("ProtoTile")
	if protoTile then
		local entry = options[protoTile.Stage.IconLabel.Image]
		if entry then
			Objects.slots[entry] = child
		end
	end
end
