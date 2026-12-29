Progression = {}
local default = {}
local options = {
	Type = "Purchase",
	Craft = true,
	BlenderTickets = false,
	Bees = 0,
	Data = {
		"Backpack", "Magnet", "Canister", "Vacuum", "Belt Pocket", "Basic Boots", "Compressor", "Super-Scooper",
		"Helmet", "Port-O-Hive", "Electro-Magnet", "Honey Dipper", "Propeller Hat", "Looker Guard", "Brave Guard",
		"Hiking Boots", "Belt Bag", "Bubble Wand", "Basic Sprinkler", "PlasticPlanter", "Beekeeper's Mask",
		"Beekeeper's Boots", "Mondo Belt Bag", "Blue Port-O-Hive", "Silver Soakers", "Elite Blue Guard",
		"Elite Red Guard", "CandyPlanter", "Glider", "Porcelain Dipper", "Porcelain Port-O-Hive",
		"Blue ClayPlanter", "Red ClayPlanter", "Bubble Mask", "Cobalt Guard", "Golden Gushers", "TackyPlanter",
		"Diamond Mask", "Petal Belt", "Crimson Guard", "Diamond Drenchers", "Coconut Canister", "PesticidePlanter",
		"Coconut Clogs", "Petal Wand", "The Supreme Saturator", "Tide Popper", "HydroponicPlanter", "PetalPlanter",
		"Heat-TreatedPlanter", "Gummy Boots", "Coconut Belt", "PlentyPlanter",
	},
}
default[1] = {
	Type = "Codes",
	Data = { "38217", "BeesBuzz123", "BopMaster", "Connoisseur", "Crawlers", "Nectar", "Roof", "Wax" },
}
default[2] = { Type = "Codes", Data = "777", Group = true }
default[3] = { Type = "Codes", Data = "ClubBean", Group = true, Bees = 15 }
default[4] = { Type = "Present", Data = { "Black Bear", "Robo Bear", "Bucko Bee", "Science Bear", "Spirit Bear" } }
default[5] = { Type = "Field", Data = { "Dandelion Field", "Bamboo Field", "Pineapple Patch", "Pine Tree Forest" } }
default[6] = { Type = "Event Bee", Data = { "Tabby", "Cobalt", "Festive" } }
default[7] = { Type = "Bees", Data = 50 }
default[8] = options
Progression.default = default
Progression.event = {
	Cobalt = true,
	Crimson = true,
	Festive = true,
	Gummy = true,
	Photon = true,
	Puppy = true,
	Tabby = true,
	Vicious = true,
}
Progression.items = {
	tools = {
		"Scooper", "Rake", "Clippers", "Magnet", "Vacuum", "Super-Scooper", "Pulsar", "Electro-Magnet", "Scissors",
		"Honey Dipper", "Bubble Wand", "Scythe", "Sticker-Seeker", "Golden Rake", "Spark Staff", "Porcelain Dipper",
		"Petal Wand", "Tide Popper", "Dark Scythe", "Gummyballer",
	},
	backpacks = {
		"Pouch",
		"Jar",
		"Backpack",
		"Canister",
		"Mega-Jug",
		"Compressor",
		"Elite Barrel",
		"Port-O-Hive",
		"Blue Port-O-Hive",
		"Red Port-O-Hive",
		"Porcelain Port-O-Hive",
		"Coconut Canister",
	},
	masks = {
		"Helmet",
		"Propeller Hat",
		"Beekeeper's Mask",
		"Honey Mask",
		"Fire Mask",
		"Bubble Mask",
		"Gummy Mask",
		"Demon Mask",
		"Diamond Mask",
	},
	guards = {
		"Brave Guard",
		"Hasty Guard",
		"Bomber Guard",
		"Looker Guard",
		"Blue Guard",
		"Red Guard",
		"Elite Blue Guard",
		"Elite Red Guard",
		"Bucko Guard",
		"Riley Guard",
		"Cobalt Guard",
		"Crimson Guard",
	},
	boots = { "Basic Boots", "Hiking Boots", "Beekeeper's Boots", "Coconut Clogs", "Gummy Boots" },
	belts = { "Belt Pocket", "Belt Bag", "Mondo Belt Bag", "Honeycomb Belt", "Petal Belt", "Coconut Belt" },
	sprinklers = { "Basic Sprinkler", "Silver Soakers", "Golden Gushers", "Diamond Drenchers", "The Supreme Saturator" },
	gliders = { "Parachute", "Glider" },
	planters = {
		"PlasticPlanter",
		"CandyPlanter",
		"TackyPlanter",
		"PesticidePlanter",
		"Blue ClayPlanter",
		"Red ClayPlanter",
		"Heat-TreatedPlanter",
		"HydroponicPlanter",
		"PetalPlanter",
		"PlentyPlanter",
	},
}
