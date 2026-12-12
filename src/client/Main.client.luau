--!strict
-- Client bootstrap: calls Init() then Start() on all Controllers

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayerScripts = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)

local Client = StarterPlayerScripts:WaitForChild("Client")
local Controllers = Client:WaitForChild("Controllers")

local controllerModules: { ModuleScript } = Controllers:GetChildren()

local function bootstrap()
	print(string.format("[Client] %s v%s starting...", Config.gameName, Config.version))

	-- Init phase
	for _, module in controllerModules do
		if module:IsA("ModuleScript") then
			local ok, controller = pcall(require, module)
			if ok and type(controller) == "table" and type(controller.Init) == "function" then
				controller.Init()
				print(string.format("[Client] Initialized %s", module.Name))
			else
				warn(string.format("[Client] %s is not a valid Controller (missing Init)", module.Name))
			end
		end
	end

	-- Start phase
	for _, module in controllerModules do
		if module:IsA("ModuleScript") then
			local ok, controller = pcall(require, module)
			if ok and type(controller) == "table" and type(controller.Start) == "function" then
				controller.Start()
				print(string.format("[Client] Started %s", module.Name))
			else
				warn(string.format("[Client] %s is not a valid Controller (missing Start)", module.Name))
			end
		end
	end

	print(string.format("[Client] %s v%s started", Config.gameName, Config.version))
end

bootstrap()
