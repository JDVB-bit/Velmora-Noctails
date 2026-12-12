--!strict
-- HealthCheckController: prints a startup line using Config to verify bootstrap

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)

local HealthCheckController = {}

function HealthCheckController.Init()
	-- No initialization needed
end

function HealthCheckController.Start()
	print(string.format("[Client] HealthCheckController: %s v%s is healthy", Config.gameName, Config.version))
end

return HealthCheckController
