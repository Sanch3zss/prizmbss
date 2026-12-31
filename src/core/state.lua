-- Made by Sanch3zss

Cache = {}
State = {
	rares = {},
	hooks = {},
	bluefields = {},
	redfields = {},
	whitefields = {},
	questneeds = {},
	missedspawns = {},
	conversions = 0,
	honeymade = 0,
	deaths = setmetatable({}, { __mode = "k" }),
}
State.reload = PrizmReload or debug.info(1, "f")
State.beesmas = workspace.Toys:FindFirstChild("Beesmas Tree") ~= nil
State.start = os.clock()

function getRoot()
	return LocalPlayer.Character:WaitForChild("HumanoidRootPart")
end

function getHumanoid()
	return LocalPlayer.Character:WaitForChild("Humanoid")
end

threadCount = 0
secureCall = nil
Progression = nil
Quests = nil
Overlap = {}
Interface = {}
Console = {}
Spawners = {}
Game = {}
for _, monsterSpawner in ipairs(workspace.MonsterSpawners:GetChildren()) do
	Spawners[monsterSpawner.Name] = {
		MonsterType = monsterSpawner.MonsterType.Value,
		Position = monsterSpawner.Position,
		Name = monsterSpawner.Name,
	}
	local spawner, timerAttachment
	if monsterSpawner:FindFirstChild("Attachment") then
		spawner = Spawners[monsterSpawner.Name]
		timerAttachment = monsterSpawner.Attachment
	else
		spawner = Spawners[monsterSpawner.Name]
		timerAttachment = monsterSpawner.TimerAttachment
	end
	spawner.timer = timerAttachment.TimerGui.TimerLabel
end
gameFrames = {
	RBChallenge = LocalPlayer.PlayerGui.ScreenGui.ChallengeInfo.RBChallengeInfo,
	ActivateButton = LocalPlayer.PlayerGui.ScreenGui.ActivateButton,
	MinigameLayer = LocalPlayer.PlayerGui.ScreenGui.MinigameLayer,
	Dialog = LocalPlayer.PlayerGui.ScreenGui.NPC,
}

ToyUser = { time = {} }
Inventory = { time = {} }
