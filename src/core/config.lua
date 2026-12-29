function mergeConfig(target, source)
	for key, target2 in pairs(target) do
		if type(target2) == "table" and type(source[key]) == "table" then
			if next(source[key]) ~= nil then
				mergeConfig(target2, source[key])
			end
		elseif source[key] ~= nil then
			target[key] = source[key]
		end
	end
end

function writeConfig()
	State.configsave = nil
	writefile("prizm/" .. State.config .. ".json", HttpService:JSONEncode(Settings))
end

function flushConfig()
	if State.configsave then
		task.cancel(State.configsave)
		writeConfig()
	end
end

function saveConfig(cacheOnly)
	if cacheOnly then
		writefile("prizmcache-" .. LocalPlayer.Name .. ".json", HttpService:JSONEncode(Cache))
	elseif not State.configsave then
		State.configsave = task.delay(1, writeConfig)
	end
end
