rounds = {}
for i = 1, 25 do
	table.insert(rounds, "Round " .. i)
end
stingerMobs = {
	"Field Cogmowers", "Quest Cogmowers", "Golden Cogmowers", "Field Mechsquitoes", "Quest Mechsquitoes",
	"Field Mega Mechsquitoes", "Quest Mega Mechsquitoes", "Cogturrets",
}

function intervalOption(name)
	local seconds = name == "Gumdrops" or name == "Stinger" or name == "Snowflake"
	return { title = if seconds then "Interval (secs)" else "Interval (mins)", index = 2, minimum = 1, maximum = 60 }
end

modals = {
	Mutations = {
		section = "hive", key = "mutas3",
		create = function(_, description)
			return { false, description[2] }
		end,
		options = function(_, description)
			return {
				{
					title = "Minimum", index = 2, minimum = description[2], maximum = description[3],
					step = if description[2] < 1 then 0.01 else 1,
				},
			}
		end,
	},
	["BQs To Buy"] = {
		section = "misc", key = "bqbuyconf",
		create = function()
			return { false, 0 }
		end,
		options = function()
			return { { title = "Minimum Potential To Buy", index = 2, minimum = 0, maximum = 5 } }
		end,
	},
	["BQs To Delete"] = {
		section = "misc", key = "bqdelconf",
		create = function()
			return { false, 1, false }
		end,
		options = function()
			return {
				{ title = "Always Delete", index = 3 },
				{ title = "Minimum Potential To Keep", index = 2, minimum = 1, maximum = 5 },
			}
		end,
	},
	["RBC Materials"] = {
		section = "rbc", key = "materials",
		create = function(name)
			return if name == "Stinger" then { false, 15, {}, {}, false } else { false, 15, {} }
		end,
		options = function(name)
			local options = { intervalOption(name), { title = "Rounds To Use At", index = 3, names = rounds } }
			if name == "Stinger" then
				table.insert(options, { title = "Mobs To Use For", index = 4, names = stingerMobs })
				table.insert(options, { title = "Auto Star Saw", index = 5 })
			end
			return options
		end,
	},
	["RBC Upgrades"] = {
		section = "rbc", key = "upgrades",
		create = function()
			return { false, false, 100, {} }
		end,
		options = function()
			return {
				{ title = "Lock Upgrade", index = 2 },
				{ title = "Maximum Level", index = 3, minimum = 1, maximum = 100 },
				{ title = "Rounds To Buy At", index = 4, names = rounds },
			}
		end,
	},
	Materials = {
		section = "toys", key = "materials2",
		create = function(name)
			return if name == "Stinger" then { false, 15, true, false, false, false, false } else { false, 15, true, false, false, false }
		end,
		options = function(name)
			local options = {
				intervalOption(name),
				{ title = "Use On Interval", index = 3 },
				{ title = "Use During Pop Star", index = 4 },
				{ title = "Use During Scorching Star", index = 5 },
				{ title = "Use During Gummy Star", index = 6 },
			}
			if name == "Stinger" then
				table.insert(options, { title = "Star Saw During Stars", index = 7 })
			end
			return options
		end,
	},
}
