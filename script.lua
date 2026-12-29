-- Made by Sanch3zss

local BASE_URL = string.gsub(_G.PRIZM_BASE_URL or "https://raw.githubusercontent.com/Sanch3zss/prizmbss/main", "/+$", "")

local function httpGetRaw(url)
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(body) == "string" and #body > 0 then
		return body
	end

	local req = (syn and syn.request) or http_request or request or (http and http.request)
	if type(req) == "function" then
		local ok2, res = pcall(req, { Url = url, Method = "GET" })
		if ok2 and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" then
			return res.Body
		end
	end

	return nil, body
end

local function bootstrap()
	local baseEnv = getfenv(0)
	local Env = setmetatable({}, { __index = baseEnv })
	Env.Prizm = Env
	Env.PrizmConfig = { baseUrl = BASE_URL }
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

		local url = BASE_URL .. "/" .. relPath
		local lastErr
		for attempt = 1, 3 do
			local body, err = httpGetRaw(url)
			if body then
				Loader.cache[relPath] = body
				return body
			end
			lastErr = err
			if attempt < 3 then
				task.wait(0.3 * attempt)
			end
		end

		error(string.format("[Prizm] Failed to fetch '%s' from %s (%s)", relPath, url, tostring(lastErr)), 2)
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
