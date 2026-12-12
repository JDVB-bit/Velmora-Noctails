--!strict
-- TEMPORARY - removed in Contract 003
-- DebugCastController: sends CastSpell for keys 1-4 using camera LookVector
-- Only active when Config.DEBUG == true

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local DefaultLoadout = require(Shared.Data.DefaultLoadout)

local DebugCastController = {}

local castSpellRemote: RemoteEvent?
local castResultRemote: RemoteEvent?

local function waitForRemotes(): boolean
	local startTime = os.clock()
	while os.clock() - startTime < 10 do
		local folder = ReplicatedStorage:FindFirstChild("Remotes")
		if folder then
			local cs = folder:FindFirstChild(Remotes.Events.CastSpell)
			local cr = folder:FindFirstChild(Remotes.Events.CastResult)
			if cs and cr then
				castSpellRemote = cs :: RemoteEvent
				castResultRemote = cr :: RemoteEvent
				return true
			end
		end
		task.wait(0.1)
	end
	warn("[DebugCastController] Timed out waiting for Remotes folder")
	return false
end

local function onCastResult(spellId: string, accepted: boolean, reason: string?)
	if accepted then
		print(string.format("[Debug] %s accepted", spellId))
	else
		print(string.format("[Debug] %s rejected: %s", spellId, reason or "unknown"))
	end
end

function DebugCastController.Init()
	if not Config.DEBUG then
		return
	end
	print("[DebugCastController] Initializing (DEBUG mode)")
end

function DebugCastController.Start()
	if not Config.DEBUG then
		return
	end

	if not waitForRemotes() then
		return
	end

	-- Listen for CastResult
	if castResultRemote then
		castResultRemote.OnClientEvent:Connect(onCastResult)
	end

	-- Handle key presses 1-4
	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.KeyCode >= Enum.KeyCode.One and input.KeyCode <= Enum.KeyCode.Four then
			local slot = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
			local spellId = DefaultLoadout[slot]
			if spellId and castSpellRemote then
				-- Use camera LookVector as direction
				local camera = workspace.CurrentCamera
				if camera then
					local lookVector = camera.CFrame.LookVector
					castSpellRemote:FireServer(spellId, lookVector)
				end
			end
		end
	end)

	print("[DebugCastController] Started (keys 1-4 cast spells)")
end

return DebugCastController
