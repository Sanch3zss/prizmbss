Connections = { list = {} }


function Connections:Add(name, connection)
	local entry = self.list[name]
	if entry and entry ~= connection then
		pcall(function()
			entry:Disconnect()
		end)
	end
	self.list[name] = connection
end

function Connections:Get(name)
	return self.list[name]
end

function Connections:Cancel(name)
	local entry = self.list[name]
	if entry then
		pcall(function()
			entry:Disconnect()
		end)
		self.list[name] = nil
		return
	end
end

function Connections:CancelAll()
	for key, entry in pairs(Connections.list) do
		pcall(function()
			entry:Disconnect()
		end)
		self.list[key] = nil
	end
end

do
	local lastHoney = LocalPlayer.CoreStats.Honey.Value
	Connections:Add("honeymade", LocalPlayer.CoreStats.Honey.Changed:Connect(function(honey)
		if honey > lastHoney then
			State.honeymade = State.honeymade + honey - lastHoney
		end
		lastHoney = honey
	end))
end
