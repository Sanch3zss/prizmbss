function Game.SetupSecureCall()
	if secureCall then
		return
	end
	secureCall = newcclosure(function(callback, ...)
		local ok = nil
		local result = nil
		local done = nil
		threadCount += 1
		Threads.list[threadCount] = task.spawn(function(...)
			setthreadidentity(5)
			ok, result = pcall(function(...)
				return table.pack(callback(...))
			end, ...)
			done = true
		end, ...)
		local threadCount2 = threadCount
		while not done do
			task.wait()
		end
		Threads.list[threadCount2] = nil
		if not ok then
			error(result)
		end
		return table.unpack(result)
	end)
end
