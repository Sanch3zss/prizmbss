-- Made by Sanch3zss

Templates = {}
Prizm.Templates = Templates
if _G.atlas then
	_G.atlas:Destroy()
	_G.atlas = nil
end
if _G.prizm then
	_G.prizm:Destroy()
	local startTime = os.clock()
	while _G.prizm and os.clock() - startTime < 3 do
		RunService.Heartbeat:Wait()
	end
end
screenGui = create("ScreenGui", { ScreenInsets = Enum.ScreenInsets.None, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
Prizm.screenGui = screenGui
screenGui.Parent = gethui() or getService("CoreGui")
_G.prizm = screenGui
mainWindow = nil
Prizm.mainWindow = mainWindow

Menu = {
	tabs = {}, paints = {}, tweens = {}, made = {}, resizers = {}, samples = 0, titleIcons = {}, history = {}, open = true, settled = true, query = "", inside = false,
	stats = {
		honey = 0, rate = 0, uptime = 0, server = 0, doing = "Idle", items = {}, views = {},
	},
}
defaults = deepCopy(Settings)
Pixels = UDim2.new
historyStep = 15

function Menu.ReadScale()
	return (tonumber(string.match(tostring(Settings.look.size), "%d+")) or 80) / 100
end

function Menu.Scaled(value, scale)
	scale = scale or Menu.scale
	return if value % 2 == 0 then math.round(value * scale / 2) * 2 else math.round(value * scale)
end

Menu.scale = 1
UDim2 = {
	new = function(x, width, y, height)
		return Pixels(x or 0, Menu.Scaled(width or 0), y or 0, Menu.Scaled(height or 0))
	end,
}
newUDim = UDim.new
UDim = {
	new = function(scale, offset)
		return newUDim(scale, Menu.Scaled(offset))
	end,
}
touch = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
consoleSize = Vector2.new(450, 280)
headings = {
	["Farm Settings"] = {
		"Collect", "Stars and flames", "Coconuts", "Precise", "Tokens", "Position",
		["Auto Pop Star"] = "Stars and flames", ["Auto Scorching Star"] = "Stars and flames",
		["Maximum Scorching Score"] = "Stars and flames", ["Auto Line Up X-Flame"] = "Stars and flames",
		["Auto Gummy Star"] = "Stars and flames", ["Farm Fires"] = "Stars and flames",
		["Farm Coconuts"] = "Coconuts", ["Farm Combo Coconuts"] = "Coconuts", ["Maximum Combo Amount"] = "Coconuts",
		["Change Field During Combo (Alt)"] = "Coconuts", ["Farm Precise"] = "Precise", ["Farm Precise Mark"] = "Precise",
		["Track Precise"] = "Precise", ["Minimum Time Left To Farm Precise (secs)"] = "Precise",
		["Farm Duped Tokens"] = "Tokens", ["Allowed Duped Tokens"] = "Tokens",
		["Smiley Token Wait Duration (secs)"] = "Tokens", ["Ignored Tokens"] = "Tokens", ["Priority Tokens"] = "Tokens",
		["Farm Near Position"] = "Position", ["Field Position"] = "Position",
	},
}
mainSwitches = {
	["Sprout Settings"] = "Farm Sprouts", Anomalies = "Farm Anomalies", ["Natro Patterns"] = "Use Pattern", Badges = "Farm Badges",
	["Stump Snail"] = "Train Stump Snail", Webhook = "Enable Webhook", ["Convert Settings"] = "Convert Honey",
}
countedFolders = {
	["Farm Settings"] = true, ["Face Settings"] = true, ["Quest Settings"] = true, ["What To Send"] = true,
	["Upgrade Settings"] = true, ["Equipment Settings"] = true, ["Amulet Settings"] = true, ["Feed Settings"] = true,
	["Main Quest Toggles"] = true, ["Repeatable Quest Toggles"] = true, Bosses = true, Monsters = true,
	Dispensers = true, ["Memory Match"] = true, Miscellaneous = true, Stickers = true, Hive = true, Movement = true,
	Settings = true, ["Anti Lag"] = true, ["Detected Features"] = true, ["Planter 1"] = true, ["Planter 2"] = true,
	["Planter 3"] = true, ["Cycle 1"] = true, ["Cycle 2"] = true, ["Cycle 3"] = true, ["Cycle 4"] = true,
	Nectar = true, Materials = true, Beesmas = true, Progression = true,
}
icons = {
	back = "rbxassetid://10709791281",
	forward = "rbxassetid://10709791437",
	down = "rbxassetid://10709790948",
	choose = "rbxassetid://10709797508",
	check = "rbxassetid://10709790644",
	grip = "rbxassetid://10723405236",
	menu = "rbxassetid://10734887784",
	minus = "rbxassetid://10734896206",
	star = "rbxassetid://10734966248",
	search = "rbxassetid://10734943674",
	clear = "rbxassetid://10747384394",
}
fieldIcons = {
	["Dandelion Field"] = "rbxassetid://2908769047",
	["Sunflower Field"] = "rbxassetid://2908769405",
	["Mushroom Field"] = "rbxassetid://2908769124",
	["Clover Field"] = "rbxassetid://2908768973",
	["Blue Flower Field"] = "rbxassetid://2908768899",
	["Bamboo Field"] = "rbxassetid://2908768829",
	["Spider Field"] = "rbxassetid://2908769301",
	["Strawberry Field"] = "rbxassetid://2908769330",
	["Pineapple Patch"] = "rbxassetid://2908769153",
	["Stump Field"] = "rbxassetid://2908769372",
	["Cactus Field"] = "rbxassetid://2908768937",
	["Pumpkin Patch"] = "rbxassetid://2908769220",
	["Pine Tree Forest"] = "rbxassetid://2908769190",
	["Rose Field"] = "rbxassetid://2908818982",
	["Mountain Top Field"] = "rbxassetid://2908769086",
	["Coconut Field"] = "rbxassetid://2908769010",
	["Pepper Patch"] = "http://www.roblox.com/asset/?id=3835712489",
}
planterIcons = Report.planterIcons
webhookIcons = {
	["Webhook URL"] = "rbxassetid://10723426722",
	["Check Webhook"] = "rbxassetid://10734943902",
	["Status: ?"] = "rbxassetid://10709752035",
	["Enable Webhook"] = "rbxassetid://10709775704",
	["Webhook Interval (minutes)"] = "rbxassetid://10709805144",
	["Send Graph Every Hour"] = "rbxassetid://10723426393",
	["Send Graph Now"] = "rbxassetid://10734943902",
	["Other Graph URL"] = "rbxassetid://10723426722",
	["Send Nectars"] = "rbxassetid://10723344432",
	["Send Planters"] = "rbxassetid://10734965572",
	["Send Balloon Pollen"] = "rbxassetid://10723377305",
	["Send Items"] = "rbxassetid://10709769841",
	["Send Digital Bee Drives"] = "rbxassetid://10723405749",
	["Send Dapper Bear Shop"] = "rbxassetid://10734952479",
	["Send Stickers"] = "rbxassetid://10734972234",
	["Send Beequips"] = "rbxassetid://10734952036",
	["Send Quest Done"] = "rbxassetid://10709798443",
	["Send Disconnect"] = "rbxassetid://10747382268",
	["Disconnect Ping ID"] = "rbxassetid://10709769286",
	["Send Console"] = "rbxassetid://10734982144",
}
accentNames = { "Blue", "Indigo", "Purple", "Pink", "Red", "Orange", "Yellow", "Green", "Mint", "Teal" }
accents = {
	Blue = { { 0, 136, 255 }, { 0, 145, 255 }, { 30, 110, 244 }, { 92, 184, 255 } },
	Indigo = { { 97, 85, 245 }, { 109, 124, 255 }, { 86, 74, 222 }, { 167, 170, 255 } },
	Purple = { { 203, 48, 224 }, { 219, 52, 242 }, { 176, 47, 194 }, { 234, 141, 255 } },
	Pink = { { 255, 45, 85 }, { 255, 55, 95 }, { 231, 18, 77 }, { 255, 138, 196 } },
	Red = { { 255, 56, 60 }, { 255, 66, 69 }, { 233, 21, 45 }, { 255, 97, 101 } },
	Orange = { { 255, 141, 40 }, { 255, 146, 48 }, { 197, 83, 0 }, { 255, 160, 86 }, dark = true },
	Yellow = { { 255, 204, 0 }, { 255, 214, 0 }, { 161, 106, 0 }, { 254, 223, 67 }, dark = true },
	Green = { { 52, 199, 89 }, { 48, 209, 88 }, { 0, 137, 50 }, { 74, 217, 104 }, dark = true },
	Mint = { { 0, 200, 179 }, { 0, 218, 195 }, { 0, 133, 117 }, { 84, 223, 203 }, dark = true },
	Teal = { { 0, 195, 208 }, { 0, 210, 224 }, { 0, 129, 152 }, { 59, 221, 236 }, dark = true },
}
themes = {
	Light = {
		label = { 0, 0, 0, 1 }, label2 = { 60, 60, 67, 0.76 }, label3 = { 60, 60, 67, 0.42 },
		separator = { 60, 60, 67, 0.2 }, fill = { 120, 120, 128, 0.2 }, fill2 = { 120, 120, 128, 0.14 },
		window = { 242, 242, 247, 1 }, side = { 229, 229, 235, 1 }, plate = { 250, 250, 252, 1 },
		group = { 255, 255, 255, 1 }, popup = { 255, 255, 255, 1 },
		green = { 52, 199, 89, 1 }, red = { 233, 21, 45, 1 }, ready = { 0, 137, 50, 1 },
		warning = { 161, 106, 0, 1 }, thumb = { 255, 255, 255, 1 }, segment = { 255, 255, 255, 1 }, star = { 255, 190, 0, 1 },
		veil = { 0, 0, 0, 0.28 }, edge = { 0, 0, 0, 0.16 },
		blue = { 0, 136, 255, 1 }, orange = { 255, 141, 40, 1 }, yellow = { 235, 180, 0, 1 },
		purple = { 175, 82, 222, 1 }, pink = { 255, 100, 150, 1 }, gray = { 142, 142, 147, 1 },
		indigo = { 97, 85, 245, 1 }, brown = { 172, 127, 94, 1 }, teal = { 0, 185, 200, 1 },
	},
	Dark = {
		label = { 255, 255, 255, 1 }, label2 = { 235, 235, 245, 0.66 }, label3 = { 235, 235, 245, 0.34 },
		separator = { 140, 140, 150, 0.34 }, fill = { 120, 120, 128, 0.36 }, fill2 = { 120, 120, 128, 0.24 },
		window = { 28, 28, 30, 1 }, side = { 38, 38, 41, 1 }, plate = { 28, 28, 30, 1 },
		group = { 44, 44, 46, 1 }, popup = { 58, 58, 61, 1 },
		green = { 48, 209, 88, 1 }, red = { 255, 97, 101, 1 }, ready = { 48, 209, 88, 1 },
		warning = { 255, 214, 0, 1 }, thumb = { 255, 255, 255, 1 }, segment = { 99, 99, 102, 1 }, star = { 255, 204, 0, 1 },
		veil = { 0, 0, 0, 0.4 }, edge = { 255, 255, 255, 0.12 },
		blue = { 64, 156, 255, 1 }, orange = { 255, 159, 10, 1 }, yellow = { 255, 214, 0, 1 },
		purple = { 191, 90, 242, 1 }, pink = { 255, 130, 170, 1 }, gray = { 142, 142, 147, 1 },
		indigo = { 109, 124, 255, 1 }, brown = { 183, 138, 102, 1 }, teal = { 64, 200, 210, 1 },
	},
}
transparencies = {
	BackgroundColor3 = "BackgroundTransparency",
	TextColor3 = "TextTransparency",
	ImageColor3 = "ImageTransparency",
	Color = "Transparency",
}
fonts = {}
for _, weight in ipairs({ "Regular", "SemiBold", "Bold" }) do
	fonts[weight] = Font.new("rbxassetid://12187365364", Enum.FontWeight[weight])
end

function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

function isSame(left, right)
	if type(left) ~= "table" or type(right) ~= "table" then
		return left == right or not left and type(right) == "table" and next(right) == nil
			or not right and type(left) == "table" and next(left) == nil
	end
	for key, value in pairs(left) do
		if not isSame(value, right[key]) then
			return false
		end
	end
	for key in pairs(right) do
		if left[key] == nil then
			return false
		end
	end
	return true
end

function findDefaults(current, original, target)
	if current == target then
		return original
	end
	for key, value in pairs(current) do
		if type(value) == "table" and type(original[key]) == "table" then
			local found = findDefaults(value, original[key], target)
			if found then
				return found
			end
		end
	end
end

function sortedKeys(list)
	local keys = {}
	for key in pairs(list) do
		table.insert(keys, key)
	end
	table.sort(keys)
	return keys
end



Prizm.Menu = Menu
