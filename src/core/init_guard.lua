while not LocalPlayer.PlayerGui:FindFirstChild("LoadingScreenGui")
	or LocalPlayer.PlayerGui.LoadingScreenGui.LoadingMessage.Visible do
	RunService.Heartbeat:Wait()
end

function assetUrl(path)
	local base = _G.weburl or (PrizmConfig and (PrizmConfig.baseUrl .. "/assets")) or "https://chris12089.github.io/atlas"
	return base .. "/" .. path
end

function fetchAsset(path)
	if not _G.weburl and Loader and type(Loader.fetch) == "function" then
		return Loader.fetch("assets/" .. path)
	end
	return game:HttpGet(assetUrl(path))
end

function loadCustomIcon(assetName, cacheFile)
	local getAsset = getcustomasset or getsynasset
	if type(getAsset) ~= "function" or type(writefile) ~= "function" then
		return nil
	end
	local path = cacheFile or ("prizm_" .. assetName)
	local ok, data = pcall(fetchAsset, assetName)
	if ok and type(data) == "string" and #data > 0 then
		pcall(writefile, path, data)
	end
	if type(isfile) == "function" and not isfile(path) then
		return nil
	end
	local ok2, assetId = pcall(getAsset, path)
	if ok2 and type(assetId) == "string" and assetId ~= "" then
		return assetId
	end
	return nil
end

if game.PlaceId ~= 1537690962 then
	getService("StarterGui"):SetCore("SendNotification", { Title = "Warning", Text = "You're not in Bee Swarm Simulator.", Duration = 5 })
	return false
end
