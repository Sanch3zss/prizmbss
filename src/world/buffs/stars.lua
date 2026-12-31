-- Sanch3zss

local starAuras = {
	PopStar = "Pop Star Aura",
	ScorchingStar = "Scorching Star Aura",
	GummyStar = "Gummy Star Aura",
}
local activeStars = {}
local passives = {}

local function getPassive(name)
	if passives[name] == nil then
		local abilities = Game:Cache("Abilities")
		local ability = abilities and abilities[name]
		if ability then
			local values = ability.TriggerValues
			passives[name] = { count = values and tonumber(values[1]) or 0, updated = os.clock() }
		end
	end
	return passives[name] or nil
end

function hasPassive(name)
	return getPassive(name) ~= nil
end

function getPassiveCount(name)
	local passive = getPassive(name)
	return passive and passive.count or 0
end

function isStarNear()
	if not Settings.autofarm.autoscorchingstar or not fieldAt(getRoot().Position) then
		return false
	end
	local passive = getPassive("Scorching Star")
	return passive ~= nil and passive.count >= 26 and os.clock() - passive.updated < 60
end

local function isStarActive(effect)
	local star = activeStars[effect]
	return star and star.character == LocalPlayer.Character and os.clock() < star.expires
end

local function updateStars()
	for effect, starAura in pairs(starAuras) do
		local tile = secureCall(Game.BuffTile, starAura)
		if tile and tile.Obj then
			Buffs[starAura] = tile.Obj.BG.Text
		elseif isStarActive(effect) then
			Buffs[starAura] = { Text = "" }
		else
			Buffs[starAura] = nil
		end
	end
end

local events = ReplicatedStorage.Events
Connections:Add("stars", events.LocalFX.OnClientEvent:Connect(function(effect, info)
	local character = LocalPlayer.Character
	if type(info) ~= "table" or not character then
		return
	end
	if starAuras[effect] and info.Char == character then
		if info.Action == "Make" or info.Action == "Grow" and not activeStars[effect] then
			activeStars[effect] = {
				character = character,
				expires = os.clock() + ReplicatedStorage.Config[effect .. "Dur"].Value,
			}
		elseif info.Action == "Destroy" then
			activeStars[effect] = nil
		end
	elseif effect == "StarSaw" and info.Root and info.Root:IsDescendantOf(character) then
		State.starsaw = os.clock() - math.max(workspace.ServerTick.Value - info.Start, 0)
	end
end))
Connections:Add("passives", events.PlayerAbilityEvent.OnClientEvent:Connect(function(changes)
	for name, change in pairs(changes) do
		if change.Action == "Remove" then
			passives[name] = false
		else
			local count = change.Action ~= "Use" and change.Values and tonumber(change.Values[1]) or 0
			local passive = passives[name]
			if not passive or passive.count ~= count then
				passives[name] = { count = count, updated = os.clock() }
			end
		end
	end
end))
Threads:Add("stars", function()
	while task.wait(0.25) do
		if Game.BuffTile then
			local ok, err = pcall(updateStars)
			if not ok then
				Console.warn("Stars:", err)
				task.wait(5)
			end
		end
	end
end)
