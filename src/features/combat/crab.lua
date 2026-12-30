function Bosses.FightCrabOnPlatform()
	local position = Vector3.new(-258, 106, 483)
	local platform = Bosses.PlacePlatform(position, fieldSize + Vector3.new(10, 1, 10))
	if distanceTo(position) > 50 then
		goTo(Vector3.new(-450, 123, 483), "Crab Wait")
		task.wait(8)
	end
	goTo(position + Vector3.new(0, 10, 0), "Crab Platform")
	local crab = Bosses.WaitForAttacking(Objects.cococrab, 6)
	if not crab then
		return false
	end
	State.stopfasttween = true
	logActivity(3, "Killing Coconut Crab")
	while crab.Parent and getHumanoid().Health ~= 0 and RunService.Heartbeat:Wait() do
		Bosses.TryStep(function()
			if math.abs(getRoot().Position.Y - position.Y) > 10 then
				goTo(position + Vector3.new(0, 5, 0), "Crab Platform")
			end
			local combat = Settings.combat
			local stingers, starsaw = Bosses.GetWeapons("Coconut Crab")
			if not combat.stingers or not combat.wlstingers then
				starsaw = combat.wlstarsaw and combat.wlstarsaw["Coconut Crab"]
			end
			useMaterials({ Skip = true, Stingers = stingers, Starsaw = starsaw, Oil = combat.craboil })
			farmStep({
				origin = position,
				loot = true,
				range = 30,
				ignorefield = true,
				ignoreflower = true,
				checkheight = true,
			})
		end)
	end
	platform:Destroy()
	for i = 1, 4 do
		if pcall(goToField) then
			return true
		end
	end
	return false
end

function Bosses.FightCrabInField()
	goToField()
	State.coconuts = 0
	local crab, root = Bosses.WaitForAttacking(Objects.cococrab, 6, true)
	if not crab then
		return false
	end
	local moving = nil
	local point = nil
	State.stopfasttween = true
	logActivity(3, "Killing Coconut Crab")
	while crab.Parent and getHumanoid().Health ~= 0 and RunService.Heartbeat:Wait() do
		Bosses.TryStep(function()
			goToField()
			local stingers, starsaw = Bosses.GetWeapons("Coconut Crab")
			local oil = Settings.combat.craboil
			if stingers or starsaw or oil then
				useMaterials({ Skip = true, Stingers = stingers, Starsaw = starsaw, Oil = oil })
			end
			local avoid = { [root.Position] = 44 }
			local emergencyAvoid = { [root.Position] = 28 }
			for coconut, radius in pairs(Objects.crabcoconuts) do
				avoid[coconut] = radius
				emergencyAvoid[coconut] = radius
			end
			for i = 1, 5 do
				avoid[root.Position + Vector3.new(30 * i, 0, 0)] = 28
				avoid[root.Position + Vector3.new(30 * -i, 0, 0)] = 28
			end
			State.coconuts = 0
			for i = 1, 4 do
				avoid[root.Position + Vector3.new(0, 0, 40 * i)] = 36
				avoid[root.Position + Vector3.new(0, 0, 40 * -i)] = 36
			end
			local curPos = getRoot().Position
			local standingInDanger = crossesDanger(curPos, emergencyAvoid, true)
			local targetInDanger = point and crossesDanger(point, emergencyAvoid, true)
			if standingInDanger or targetInDanger then
				moving = nil
				point = nil
			end
			local options = { nowait = true, avoid = avoid, skipoverlap = true }
			if not standingInDanger then
				if collectTarget(options) or point and distanceTo(point, true) < 4 then
					moving = nil
				end
				if moving and os.clock() - nextMoveTime <= 2 or collectTarget(options) then
					return
				end
			end
			local newPoint = randomFieldPoint(options, nil, true)
			if not newPoint then
				newPoint = randomFieldPoint({ avoid = emergencyAvoid }, nil, true)
			end
			if not newPoint then
				nextMoveTime = os.clock() + 0.5
			elseif distanceTo(newPoint, true) > 5 or standingInDanger then
				point = newPoint
				moving = true
				nextMoveTime = os.clock()
				getHumanoid():MoveTo(newPoint)
			else
				nextMoveTime = os.clock() + 1.2
			end
		end)
	end
	return getHumanoid().Health ~= 0
end

function Bosses.KillCrab()
	Bosses.EquipDemonMask("Coconut Crab")
	State.task = "Killing Coconut Crab"
	Console.log("Killing Coconut Crab")
	setField("Coconut Field")
	local fight = if Settings.combat.crabmethod == "Tween" then Bosses.FightCrabOnPlatform else Bosses.FightCrabInField
	if not fight() then
		ToyUser.time.crab = os.clock()
		State.stopfasttween = nil
		return false
	end
	local startTime = os.clock()
	Bosses.CountKill("Total Boss Kills")
	while os.clock() - startTime < 40 and RunService.Heartbeat:Wait() do
		goToField()
		farmStep({ loot = true })
	end
	State.stopfasttween = nil
	return true
end
