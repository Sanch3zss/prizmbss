Threads = { list = {} }

function Threads:Add(name, callback)
	local thread = task.spawn(function(...)
		pcall(callback, ...)
		self.list[name] = nil
	end)
	if thread and coroutine.status(thread) ~= "dead" then
		self.list[name] = thread
		return
	end
end

function Threads:Get(name)
	return self.list[name]
end

function Threads:Cancel(name)
	local entry = self.list[name]
	if entry then
		pcall(function()
			task.cancel(entry)
		end)
		self.list[name] = nil
		return
	end
end

function Threads:CancelAll()
	for key, entry in pairs(self.list) do
		pcall(function()
			task.cancel(entry)
		end)
		self.list[key] = nil
	end
end
