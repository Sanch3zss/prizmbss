-- Made by Sanch3zss

function create(class, properties)
	local object = Instance.new(class)
	for name, value in pairs(properties or {}) do
		if name ~= "Parent" then
			object[name] = value
		end
	end
	object.Parent = properties and properties.Parent
	return object
end

while not game:IsLoaded() do
	task.wait()
end

function getService(serviceName)
	local service = cloneref(game:GetService(serviceName))
	if service then
		return service
	end
	return (game:GetService(serviceName))
end
