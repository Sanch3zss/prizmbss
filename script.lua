-- Made by Sanch3zss

local REPO = "Sanch3zss/prizmbss"
local BRANCH = "main"
local COMMIT_SOURCES = {
	{ url = "https://api.github.com/repos/" .. REPO .. "/git/ref/heads/" .. BRANCH, pattern = '"sha":%s*"(%x+)"' },
	{ url = "https://github.com/" .. REPO .. "/commits/" .. BRANCH .. ".atom", pattern = "Commit/(%x+)" },
}

local function isValidResponse(body)
	if type(body) ~= "string" or #body == 0 then
		return false
	end
	if string.find(body, "^%s*<!?[Dd][Oo][Cc][Tt][Yy][Pp][Ee]") or string.find(body, "^%s*<[Hh][Tt][Mm][Ll]") then
		return false
	end
	return true
end

local function httpGetRaw(url)
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and isValidResponse(body) then
		return body
	end

	local req = (syn and syn.request) or http_request or request or (http and http.request)
	if type(req) == "function" then
		local ok2, res = pcall(req, { Url = url, Method = "GET" })
		if ok2 and type(res) == "table" and res.StatusCode == 200 and isValidResponse(res.Body) then
			return res.Body
		end
	end

	return nil, body
end

local function getLatestCommit()
	local commit
	local pending = #COMMIT_SOURCES
	for _, source in ipairs(COMMIT_SOURCES) do
		task.spawn(function()
			local body = httpGetRaw(source.url)
			local sha = body and string.match(body, source.pattern)
			if sha and #sha == 40 then
				commit = commit or sha
			end
			pending -= 1
		end)
	end
	local startTime = os.clock()
	while not commit and pending > 0 and os.clock() - startTime < 6 do
		task.wait()
	end
	return commit
end

local function getMirrors()
	local ref = getLatestCommit()
	if not ref then
		warn("[Prizm] Failed to get the latest commit, files may be outdated")
		ref = BRANCH
	end
	local mirrors = {
		"https://raw.githubusercontent.com/" .. REPO .. "/" .. ref,
		"https://cdn.jsdelivr.net/gh/" .. REPO .. "@" .. ref,
	}
	if type(_G.PRIZM_BASE_URL) == "string" and _G.PRIZM_BASE_URL ~= "" then
		local customUrl = string.gsub(_G.PRIZM_BASE_URL, "/+$", "")
		table.insert(mirrors, 1, customUrl)
	end
	return mirrors
end

local function bootstrap()
	local mirrors = getMirrors()
	local baseEnv = getfenv(0)
	local Env = setmetatable({}, { __index = baseEnv })
	local mirrorIndex = 1
	Env.Prizm = Env
	Env.PrizmConfig = { baseUrl = mirrors[mirrorIndex] }
	Env.PrizmReload = bootstrap

	local subEnvs = {}
	local function getEnv(envName)
		if not envName then
			return Env
		end
		local sub = subEnvs[envName]
		if not sub then
			sub = setmetatable({}, { __index = Env })
			subEnvs[envName] = sub
		end
		return sub
	end

	local Loader = {
		cache = {},
		loaded = {},
	}
	Env.Loader = Loader

	function Loader.fetch(relPath)
		local cached = Loader.cache[relPath]
		if cached then
			return cached
		end

		local lastErr
		local startIdx = mirrorIndex
		for offset = 0, #mirrors - 1 do
			local idx = ((startIdx - 1 + offset) % #mirrors) + 1
			local base = mirrors[idx]
			local url = base .. "/" .. relPath
			for attempt = 1, 2 do
				local body, err = httpGetRaw(url)
				if body then
					if idx ~= mirrorIndex then
						mirrorIndex = idx
						Env.PrizmConfig.baseUrl = base
					end
					Loader.cache[relPath] = body
					return body
				end
				lastErr = err
				if attempt < 2 then
					task.wait(0.25)
				end
			end
		end

		error(string.format("[Prizm] Failed to fetch '%s' (%s)", relPath, tostring(lastErr)), 2)
	end

	function Loader.prefetch(relPaths, concurrency)
		local total = #relPaths
		if total == 0 then
			return
		end
		local nextIdx = 1
		local finished = 0
		local firstErr = nil
		local workers = math.min(concurrency or 20, total)

		for _ = 1, workers do
			task.spawn(function()
				while true do
					local idx = nextIdx
					if idx > total or firstErr then
						break
					end
					nextIdx = idx + 1
					local ok, err = pcall(Loader.fetch, relPaths[idx])
					if not ok and not firstErr then
						firstErr = err
					end
					finished += 1
				end
			end)
		end

		while finished < total and not firstErr do
			task.wait()
		end
		if firstErr then
			error(firstErr, 0)
		end
	end

	function Loader.compile(source, chunkName, env)
		local fn, compileErr = loadstring(source, "@" .. chunkName)
		if not fn then
			error(string.format("[Prizm] Syntax error in '%s': %s", chunkName, tostring(compileErr)), 2)
		end
		if env and type(setfenv) == "function" then
			setfenv(fn, env)
		end
		return fn
	end

	function Loader.load(modulePath, envName)
		local relPath = "src/" .. modulePath .. ".lua"
		local source = Loader.fetch(relPath)
		local fn = Loader.compile(source, relPath, getEnv(envName))
		local ok, result = xpcall(fn, function(err)
			return string.format("[Prizm] Runtime error in '%s': %s\n%s", relPath, tostring(err), debug.traceback("", 2))
		end)
		if not ok then
			error(result, 0)
		end
		Loader.loaded[modulePath] = true
		return result
	end

	local manifestSource = Loader.fetch("src/manifest.lua")
	local manifestFn = Loader.compile(manifestSource, "src/manifest.lua", Env)
	local manifest = manifestFn()
	if type(manifest) ~= "table" then
		error("[Prizm] src/manifest.lua did not return a table", 0)
	end

	local relPaths = {}
	for _, entry in ipairs(manifest) do
		local modPath = type(entry) == "string" and entry or (type(entry) == "table" and entry.path)
		if modPath then
			table.insert(relPaths, "src/" .. modPath .. ".lua")
		end
	end
	Loader.prefetch(relPaths, 20)

	for _, entry in ipairs(manifest) do
		local modPath, envName
		if type(entry) == "string" then
			modPath = entry
		elseif type(entry) == "table" then
			modPath = entry.path
			envName = entry.env
		end

		if modPath then
			local res = Loader.load(modPath, envName)
			if res == false then
				return
			end
		end
	end
end

bootstrap()
