--!strict
-- SpellService: server-side spell casting handler
-- Server authoritative: validates all requests, manages cooldowns and rate limits

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local Spells = require(Shared.Data.Spells)
local DefaultLoadout = require(Shared.Data.DefaultLoadout)

local Cooldown = require(Shared.Logic.Cooldown)
local RateLimiter = require(Shared.Logic.RateLimiter)
local SpellRequestValidator = require(Shared.Logic.SpellRequestValidator)

local SpellService = {}

-- Per-player cooldowns
local playerCooldowns: { [Player]: any } = {}

-- Shared rate limiter for CastSpell: capacity 6, refill 4 tokens/sec
local castSpellRateLimiter = RateLimiter.new(os.clock, 6, 4)

-- Remotes
local castSpellRemote: RemoteEvent
local castResultRemote: RemoteEvent

local function getPlayerLoadout(): { string }
	-- Every player uses DefaultLoadout for now
	return DefaultLoadout
end

local function isSpellEquipped(spellId: string): boolean
	local loadout = getPlayerLoadout()
	for _, id in loadout do
		if id == spellId then
			return true
		end
	end
	return false
end

local function getPlayerCooldowns(player: Player): any
	local cd = playerCooldowns[player]
	if not cd then
		cd = Cooldown.new(os.clock)
		playerCooldowns[player] = cd
	end
	return cd
end

local function isPlayerAlive(player: Player): boolean
	local character = player.Character
	if not character then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false
	end
	return humanoid.Health > 0
end

function SpellService.Init()
	-- Create remotes under ReplicatedStorage.Remotes
	local remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "Remotes"
	remotesFolder.Parent = ReplicatedStorage

	castSpellRemote = Instance.new("RemoteEvent")
	castSpellRemote.Name = Remotes.Events.CastSpell
	castSpellRemote.Parent = remotesFolder

	castResultRemote = Instance.new("RemoteEvent")
	castResultRemote.Name = Remotes.Events.CastResult
	castResultRemote.Parent = remotesFolder

	-- Handle CastSpell requests
	castSpellRemote.OnServerEvent:Connect(function(player: Player, spellId: string, direction: Vector3)
		-- a) Rate limit check
		if not castSpellRateLimiter:tryConsume(tostring(player.UserId)) then
			castResultRemote:FireClient(player, spellId, false, "RATE_LIMITED")
			return
		end

		-- b) Check direction is Vector3, convert to Vec3
		if typeof(direction) ~= "Vector3" then
			castResultRemote:FireClient(player, spellId, false, "BAD_PAYLOAD")
			return
		end
		local dirVec3 = { x = direction.X, y = direction.Y, z = direction.Z }

		-- c) Determine isAlive from Humanoid
		local isAlive = isPlayerAlive(player)
		if not isAlive then
			castResultRemote:FireClient(player, spellId, false, "DEAD")
			return
		end

		-- d) Validate with pure logic
		local cooldowns = getPlayerCooldowns(player)
		local result = SpellRequestValidator.validate({
			spellId = spellId,
			direction = dirVec3,
		}, {
			spells = Spells,
			isEquipped = function(id: string): boolean
				return isSpellEquipped(id)
			end,
			cooldowns = cooldowns,
			isAlive = isAlive,
		})

		-- e) Handle result
		if result.ok then
			local spell = Spells[spellId]
			cooldowns:start(spellId, spell.cooldown)
			castResultRemote:FireClient(player, spellId, true, nil)
			print(string.format("[SpellService] Accepted %s from %s", spellId, player.Name))
		else
			castResultRemote:FireClient(player, spellId, false, result.reason)
		end
	end)

	-- Clean up on player leaving
	Players.PlayerRemoving:Connect(function(player: Player)
		playerCooldowns[player] = nil
	end)

	print("[SpellService] Initialized")
end

function SpellService.Start()
	-- No additional start logic needed
	print("[SpellService] Started")
end

return SpellService
