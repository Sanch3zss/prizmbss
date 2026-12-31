GameEvents = {
	ignored = {
		AquaWave = true, BeamShot = true, BeesmasLightsFallingStar = true, Bubble = true, BubbleBloatCollect = true,
		CCRocket = true, CCRocketCrosshairs = true, CCRocketCrosshairsOld = true, DiamondDrain = true, EggShield = true,
		FallingCoal = true, FallingCoconut = true, FallingSnowflake = true, FallingStar = true, FieldRectPulses = true,
		FieldStar = true, GoldenRake = true, GummyStar = true, Gummyball = true, HoneyHammer = true, InspireStar = true,
		JellyBeanToss = true, KickableCoconut = true, KickedComboCoconut = true, Lob = true, LocalFlames = true,
		MechsquitoShot = true, MythicMeteor = true, OrbExplode = true, PartyPopper = true, PetalShuriken = true,
		PluckedPetal = true, PopStar = true, PorcelainDipperAbility = true, PuffshroomSporeThrow = true,
		RectPulse = true, RingPulse = true, ScorchingStar = true, SnowballThrow = true, SnowflakeBreeze = true,
		SpotlightBeam = true, StarSaw = true, StarShowerGuide = true, StickerTokenBeam = true, SweepArch = true,
		Triangulate = true, WaterRipple = true,
	},
	dupedmap = {
		["rbxassetid://1472425802"] = "dupedbear",
		["rbxassetid://1472580249"] = "dupedbear",
		["rbxassetid://1472532912"] = "dupedbear",
		["rbxassetid://2032949183"] = "dupedbear",
		["rbxassetid://1472491940"] = "dupedbear",
		["rbxassetid://1489734171"] = "dupedbear",
		["rbxassetid://1837410537"] = "dupedbear",
		["rbxassetid://5877939956"] = "dupedsmiley",
	},
	list = {},
}

function GameEvents:LocalFX(effect, info)
	if effect == "LocalTargetPracticeBeam" and info.Action == "Make" and info.Player == LocalPlayer then
		Objects.precise2[info.ID] = {
			Name = true, ID = info.ID, Position = info.Pos, Mark = info.Mark, Group = info.FEID, Spawned = os.clock(),
		}
		threadCount += 1
		Threads.list[threadCount] = task.delay(ReplicatedStorage.Config.TargetPracticeBeamDur.Value, function()
			if Objects then
				Objects.precise2[info.ID] = nil
				return
			end
		end)
		if Settings.antilag.precise then
			return
		end
	elseif effect == "LocalTargetPracticeBeam" and info.Action == "Touch" then
		local entry = Objects.precise2[info.ID]
		if entry then
			entry.Touched = true
		end
		if Settings.antilag.precise then
			return
		end
	elseif (effect ~= "LocalTargetPracticeBeam" or info.Action ~= "TurnPurple")
		and (effect ~= "PrecisionPopUp" or info.Player ~= LocalPlayer) or Settings.antilag.precise then
		if effect == "CogSawProjectile" then
			local options = { Start = info.Pos1, End = info.Pos2 }
			threadCount += 1
			Objects.cogsaws[options] = true
			Threads.list[threadCount] = task.delay(info.EndTime - workspace.ServerTime.Value, function()
				if Objects then
					Objects.cogsaws[options] = nil
					return
				end
			end)
			return true
		end
		if effect == "LocalTargetPracticeBeam" or effect == "Precise Shot" or effect == "PrecisionPopUp" then
			return
		end
		if not Settings.antilag.particles then
			return true
		end
		if effect == "Bubble" and info.Action == "Spawn" then
			local options = { Name = true, ID = info.ID, Position = info.Pos, Gold = info.Gold }
			threadCount += 1
			Objects.bubbles[info.ID] = options
			Threads.list[threadCount] = task.delay(info.Dur, function()
				if Objects then
					Objects.bubbles[info.ID] = nil
					return
				end
			end)
			return
		end
		if effect == "Bubble" and info.Action == "Pop" then
			Objects.bubbles[info.ID] = nil
			return
		end
		if effect == "FallingCoconut" then
			if not info.Friendly and info.Pos and (info.Radius or 0) >= 15 then
				local options = { Name = true, Position = info.Pos }
				if State.coconuts then
					State.coconuts = State.coconuts + 1
				end
				threadCount += 1
				Objects.crabcoconuts[options] = os.time()
				Threads.list[threadCount] = task.delay(info.Dur or 2.6, function()
					if Objects then
						Objects.crabcoconuts[options] = nil
						return
					end
				end)
				return
			end
			if info.Target == LocalPlayer or info.Combo then
				if info.Radius == 13 and info.Friendly and (info.Combo and Settings.autofarm.farmcombococonuts) then
					local options = { Name = true, Position = info.Pos, Points = info.Points }
					threadCount += 1
					Objects.combococonuts[options] = true
					Threads.list[threadCount] = task.delay(info.Dur, function()
						if Objects then
							Objects.combococonuts[options] = nil
							return
						end
					end)
					return
				end
				if info.Radius == 13 and info.Friendly then
					local options = { Name = true, Position = info.Pos, Start = os.time() }
					threadCount += 1
					Objects.coconuts[options] = true
					Threads.list[threadCount] = task.delay(info.Dur, function()
						if Objects then
							Objects.coconuts[options] = nil
							return
						end
					end)
					return
				end
			end
		else
			if (effect == "FallingStar" or effect == "BeesmasLightsFallingStar") and info.Target == LocalPlayer then
				local options = { Name = true, Position = info.Pos, Start = os.time() }
				threadCount += 1
				Objects.showers[options] = true
				Threads.list[threadCount] = task.delay(2, function()
					if Objects then
						Objects.showers[options] = nil
						return
					end
				end)
				return
			end
			if effect == "LocalFlames" and info.A == "N" and info.PID == LocalPlayer.UserId then
				local flame = Objects.flames[info.P]
				if flame then
					threadCount += 1
					flame.Dark = info.D
					flame.T = math.min(info.T, 6)
					Threads.list[threadCount] = task.delay(flame.T, function()
						if Objects then
							Objects.flames[info.P] = nil
							return
						end
					end)
				else
					local options = {
						Name = true,
						Position = info.P,
						Size = 1.4 + 0.35 * (math.min(info.T, 6) - 1) / 5,
						T = math.min(info.T, 6),
						Dark = info.D,
					}
					Objects.flames[info.P] = options
					threadCount += 1
					Threads.list[threadCount] = task.delay(options.T, function()
						if Objects and not options.Dark then
							Objects.flames[info.P] = nil
							return
						end
					end)
					threadCount += 1
					Threads:Add(threadCount, function()
						while task.wait(1) and Objects and Objects.flames[info.P] do
							options.T = options.T - 1
							options.Size = 1.4 + 0.35 * (options.T - 1) / 5
						end
					end)
				end
				return
			end
			if effect == "MythicMeteor" then
				local options = { Name = true, Position = info.Pos, Size = Vector2.new(info.Radius, 0) }
				threadCount += 1
				Objects.meteors[options] = true
				Threads.list[threadCount] = task.delay(info.FallDuration, function()
					if Objects then
						Objects.meteors[options] = nil
						return
					end
				end)
				return
			end
			if effect == "FieldStar" and (info.Action == "Make" or info.Action == "Destroy") and info.Type == "Guiding Star" then
				Objects.guiding[info.Zone] = info.Action == "Make" and 1 or nil
				return
			end
			if effect == "PluckedPetal" then
				local options = { Name = true, ZoneName = info.ZoneName, Position = info.GoalPos, Start = os.clock(), Duration = info.Duration or 2 }
				threadCount += 1
				Objects.petals[options] = true
				Threads.list[threadCount] = task.delay(options.Duration, function()
					if Objects then
						Objects.petals[options] = nil
						return
					end
				end)
				return
			end
			if not self.ignored[effect] then
				return true
			end
		end
		return
	end
	return true
end
