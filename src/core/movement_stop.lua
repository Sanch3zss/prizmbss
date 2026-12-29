stopMovement = function()
	local humanoid = getHumanoid()
	if humanoid.health ~= 0 then
		local root = getRoot()
		humanoid:MoveTo(root.Position)
		if Settings.vars.movement == "Tween" or State.tweennoclip then
			for _, child in ipairs(root:GetChildren()) do
				if child.ClassName == "AlignPosition" or child.ClassName == "AlignOrientation" then
					child:Destroy()
				end
			end
			if State.tweennoclip then
				State.tweennoclip:Disconnect()
				State.tweennoclip = nil
			end
			humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		else
			State.break1 = true
		end
		if State.gyro then
			State.gyro:Destroy()
			State.gyro = nil
			return
		end
	end
end
