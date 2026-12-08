local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local byPath = {}
local byName = {}

local function add(module, path)
	local previous = byPath[path]
	if previous and previous ~= module then
		error("Flux: duplicate module path '" .. path .. "'")
	end
	byPath[path] = module

	local candidates = byName[module.Name]
	if not candidates then
		candidates = {}
		byName[module.Name] = candidates
	end
	for _, candidate in ipairs(candidates) do
		if candidate.module == module then
			return
		end
	end
	candidates[#candidates + 1] = { module = module, path = path }
end

local function index(root, prefix)
	local pending = { { instance = root, path = prefix } }
	local cursor = 1
	while cursor <= #pending do
		local node = pending[cursor]
		cursor += 1
		for _, child in ipairs(node.instance:GetChildren()) do
			local path
			if node.path == "" then
				path = child.Name
			else
				path = node.path .. "." .. child.Name
			end
			if child:IsA("ModuleScript") then
				if prefix == "" and string.sub(path, 1, 7) == "Shared." then
					error("Flux: module path '" .. path .. "' is reserved for ReplicatedStorage.Shared")
				end
				add(child, path)
			end
			pending[#pending + 1] = { instance = child, path = path }
		end
	end
end

local function resolve(name)
	if type(name) ~= "string" or name == "" then
		error("Flux: unknown module '" .. tostring(name) .. "'")
	end

	local module = byPath[name]
	if module then
		return module
	end

	local candidates = byName[name]
	if candidates then
		if #candidates == 1 then
			return candidates[1].module
		end
		local paths = {}
		for index, candidate in ipairs(candidates) do
			paths[index] = candidate.path
		end
		error("Flux: ambiguous module '" .. name .. "'; candidates: " .. table.concat(paths, ", "))
	end

	error("Flux: unknown module '" .. name .. "'")
end

local entry
if Players.LocalPlayer then
	entry = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Flux/client")
else
	entry = game:GetService("ServerScriptService"):WaitForChild("Flux/server")
end

index(entry, "")
index(ReplicatedStorage:WaitForChild("Shared"), "Shared")

return function(...)
	local names = table.pack(...)
	local values = table.pack()
	for position = 1, names.n do
		values[position] = require(resolve(names[position]))
	end
	return table.unpack(values, 1, names.n)
end
