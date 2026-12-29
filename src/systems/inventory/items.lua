function Inventory:Fetch()
	local stats = Game:Cache("Eggs")
	local list = {}
	for key, stat in pairs(stats) do
		local name = self:GetName(key)
		if name and stat > 0 then
			list[name] = stat
		end
	end
	return list
end

function Inventory:Has(list, refresh, exact)
	for key, entry in pairs(list) do
		local allowed = entry == "lessthan10" and key .. "lessthan10" or key
		if self.time[allowed] then
			local entry = self.time[allowed]
			if os.clock() - entry < 30 then
				return
			end
		end
	end
	local fetch = self:Fetch(refresh, exact)
	if not fetch then
		for key in pairs(list) do
			self.time[key] = os.clock()
		end
		return
	end
	local done = true
	for key, entry in pairs(list) do
		if entry == "lessthan10" then
			if (fetch[key] or 0) >= 10 then
				self.time[key .. "lessthan10"] = os.clock()
			else
				if entry == "lessthan10" or (fetch[key] or 0) >= entry then
					continue
				end
				self.time[key] = os.clock()
			end
		else
			if entry == "lessthan10" or (fetch[key] or 0) >= entry then
				continue
			end
			self.time[key] = os.clock()
		end
		done = nil
	end
	return done
end

function Inventory:Get(itemName, refresh)
	if self.time[itemName] then
		local entry = self.time[itemName]
		if os.clock() - entry < 30 then
			return
		end
	end
	local fetch = self:Fetch(refresh)
	if fetch then
		local entry = fetch[itemName]
		if entry then
			return entry
		end
	end
	self.time[itemName] = os.clock()
end

function Inventory:Use(itemName)
	if self.time[itemName] then
		local entry = self.time[itemName]
		if os.clock() - entry < 30 then
			return
		end
	end
	local fetch = self:Fetch(true, true)
	if fetch and fetch[itemName] then
		Game:Event("PlayerActivesCommand", { Name = itemName })
		return true
	end
	self.time[itemName] = os.clock()
end
