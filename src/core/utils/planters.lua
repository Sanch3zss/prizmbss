function canPlanterDrop(planterName, fieldName, itemName)
	if itemName == "Gumdrops" then
		if planterName == "The Planter Of Plenty" or planterName == "Candy Planter" or fieldName == "Stump Field" then
			return true
		end
	elseif itemName ~= "Blueberry" then
		if itemName ~= "Strawberry" then
			if itemName == "Pineapple" then
				if fieldName == "Pineapple Patch" then
					return true
				end
				return
			end
			if itemName == "SunflowerSeed" and (planterName == "Tacky Planter" or fieldName == "Sunflower Field") then
				return true
			end
			if itemName == "Honeysuckle" then
				if planterName == "Blue Clay Planter" or fieldName == "Sunflower Field" or fieldName == "Blue Flower Field"
					or fieldName == "Rose Field" then
					return true
				end
			else
				if itemName == "Stinger" then
					if planterName == "Heat-Treated Planter" and fieldName == "Cactus Field" or fieldName == "Cactus Field"
						or fieldName == "Rose Field" then
						return true
					end
				else
					if itemName == "Whirligig" and fieldName == "Pine Tree Forest" then
						return true
					end
					if itemName == "Micro-Converter" then
						if planterName == "The Planter Of Plenty" then
							return true
						end
						if planterName == "Blue Clay Planter" then
							if fieldName == "Spider Field" or (itemName == "BlueExtract" and planterName == "Hydroponic Planter" or itemName == "RedExtract"
								and (planterName == "Heat-Treated Planter" or planterName == "Red Clay Planter")) then
								return true
							end
							if itemName == "Glue" and planterName == "Candy Planter" and fieldName == "Stump Field"
								or itemName == "Oil" and (planterName == "Hydroponic Planter" or fieldName == "Sunflower Field") or itemName == "Enzymes" and (planterName == "Heat-Treated Planter" or fieldName == "Pineapple Patch") then
								return true
							end
							if itemName == "Neonberry"
								and (planterName == "The Planter Of Plenty" or planterName == "Pesticide Planter") then
								return true
							end
						end
					elseif itemName == "JellyBeans" then
						if planterName == "The Planter Of Plenty" or planterName == "Petal Planter" or planterName == "Candy Planter" or (itemName == "BlueExtract" and planterName == "Hydroponic Planter"
							or itemName == "RedExtract" and (planterName == "Heat-Treated Planter" or planterName == "Red Clay Planter")) then
							return true
						end
						if itemName == "Glue" and planterName == "Candy Planter" and fieldName == "Stump Field"
							or itemName == "Oil" and (planterName == "Hydroponic Planter" or fieldName == "Sunflower Field") or itemName == "Enzymes" and (planterName == "Heat-Treated Planter" or fieldName == "Pineapple Patch") then
							return true
						end
						if itemName == "Neonberry" and (planterName == "The Planter Of Plenty" or planterName == "Pesticide Planter") then
							return true
						end
					else
						if itemName == "BlueExtract" and planterName == "Hydroponic Planter" then
							return true
						end
						if itemName == "RedExtract" then
							if planterName == "Heat-Treated Planter" or planterName == "Red Clay Planter" then
								return true
							end
							return
						end
						if (itemName ~= "Glue" or planterName ~= "Candy Planter" or fieldName ~= "Stump Field")
							and (itemName ~= "Oil" or planterName ~= "Hydroponic Planter" and fieldName ~= "Sunflower Field") and (itemName ~= "Enzymes" or planterName ~= "Heat-Treated Planter" and fieldName ~= "Pineapple Patch") then
							if itemName == "Neonberry"
								and (planterName == "The Planter Of Plenty" or planterName == "Pesticide Planter") then
								return true
							end
							return
						end
						return true
					end
					return
				end
				return
			end
			return
		end
		if fieldName == "Mushroom Field" or fieldName == "Strawberry Field" or fieldName == "Rose Field"
			or fieldName == "Pepper Patch" then
			return true
		end
	elseif fieldName == "Blue Flower Field" or fieldName == "Bamboo Field" or fieldName == "Stump Field"
		or fieldName == "Pine Tree Forest" then
		return true
	end
end
