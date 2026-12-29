nextMoveTime = nil
usedCrosshairs = {}
avoidedCrosshairs = {}
crosshairColors = {
	["7755ff"] = "Mark", ["118613"] = "Touched", ["5a3dff"] = "Touched", ["64635c"] = "Other Player",
}

function listCrosshairs()
	local crosshairs = {}
	if State.precise then
		for _, crosshair in pairs(Objects.precise2) do
			table.insert(crosshairs, crosshair)
		end
		return crosshairs
	end
	for part, crosshair in pairs(Objects.precise) do
		local color = crosshairColors[part.Color:ToHex()]
		if color ~= "Other Player" then
			crosshair.Position = part.Position
			crosshair.Mark = crosshair.Mark or color == "Mark"
			crosshair.Touched = color == "Touched"
			table.insert(crosshairs, crosshair)
		end
	end
	return crosshairs
end

function isSameGroup(crosshair, other)
	if crosshair.Part then
		return math.abs(crosshair.Spawned - other.Spawned) < 0.5
	end
	return crosshair.Group == other.Group
end

function isCrosshairUsed(crosshair, standing)
	if standing and crosshair.Touched then
		return os.clock() >= crosshair.Spawned + ReplicatedStorage.Config.TargetPracticeBeamDur.Value
	end
	return usedCrosshairs[crosshair.Part or crosshair]
end

function trackCrosshairGap(crosshairs)
	local newest = State.lastcrosshairs or 0
	for _, crosshair in ipairs(crosshairs) do
		newest = math.max(newest, crosshair.Spawned)
	end
	if State.lastcrosshairs and newest - State.lastcrosshairs > 0.5 then
		State.crosshairgap = math.clamp(newest - State.lastcrosshairs, (State.crosshairgap or 0) * 0.8, 45)
	end
	State.lastcrosshairs = newest
end

function isMarkLost(crosshair, crosshairs)
	for _, other in ipairs(crosshairs) do
		if other.Touched and not other.Mark and isSameGroup(crosshair, other) then
			return true
		end
	end
end

function canReachCrosshair(crosshair, options)
	local field = fieldAt(crosshair.Position)
	local reachable = if options.ignorefield then not field else field == fieldPart
	return reachable and (not options.avoid or not crossesDanger(crosshair.Position, options.avoid))
end

function Inventory.CanUnloadOnCrosshair()
	local convert = Settings.convert
	local pollenPercent = LocalPlayer.CoreStats.Pollen.Value / (State.capacity or LocalPlayer.CoreStats.Capacity.Value) * 100
	if pollenPercent < convert.convertHoneyAt then
		State.unloadfailed = nil
	end
	if not convert.standInPrecise or pollenPercent < convert.standInPreciseAt or State.unloadfailed then
		return
	end
	for _, crosshair in ipairs(listCrosshairs()) do
		if not isCrosshairUsed(crosshair, true) and canReachCrosshair(crosshair, {}) then
			return true
		end
	end
end
