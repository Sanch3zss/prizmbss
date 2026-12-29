httprequest = function(request, useBackup)
	local ok, result = pcall(http_request, request)
	if not ok then
		task.wait()
		Console.warn(result)
		return
	end
	if result.Success and (result.StatusCode == 200 or result.StatusCode == 204) then
		return result.Body
	end
	if result.Headers and result.Headers["Content-Type"] and string.find(result.Headers["Content-Type"], "text/html") then
		Console.warn(useBackup, result.StatusCode)
		return
	end
	Console.warn(useBackup, result.StatusCode, "-", result.Body or result.StatusMessage)
end
