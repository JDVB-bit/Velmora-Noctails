--!strict
-- Server bootstrap: calls Init() then Start() on all Services

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)

local Services = script.Parent.Services

-- Load all service modules
local serviceModules: { ModuleScript } = Services:GetChildren()

local function bootstrap()
	print(string.format("[Server] %s v%s starting...", Config.gameName, Config.version))

	-- Init phase
	for _, module in serviceModules do
		if module:IsA("ModuleScript") then
			local ok, service = pcall(require, module)
			if ok and type(service) == "table" and type(service.Init) == "function" then
				service.Init()
				print(string.format("[Server] Initialized %s", module.Name))
			else
				warn(string.format("[Server] %s is not a valid Service (missing Init)", module.Name))
			end
		end
	end

	-- Start phase
	for _, module in serviceModules do
		if module:IsA("ModuleScript") then
			local ok, service = pcall(require, module)
			if ok and type(service) == "table" and type(service.Start) == "function" then
				service.Start()
				print(string.format("[Server] Started %s", module.Name))
			else
				warn(string.format("[Server] %s is not a valid Service (missing Start)", module.Name))
			end
		end
	end

	print(string.format("[Server] %s v%s started", Config.gameName, Config.version))
end

bootstrap()
