--!strict
-- HealthCheckService: prints a startup line using Config to verify bootstrap

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)

local HealthCheckService = {}

function HealthCheckService.Init()
	-- No initialization needed
end

function HealthCheckService.Start()
	print(string.format("[Server] HealthCheckService: %s v%s is healthy", Config.gameName, Config.version))
end

return HealthCheckService
