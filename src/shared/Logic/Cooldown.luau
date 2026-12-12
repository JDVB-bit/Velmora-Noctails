--!strict
-- Pure cooldown logic module
-- Tracks per-key cooldowns using an injected clock function
-- No Roblox API calls, no hidden globals

export type Clock = () -> number

export type Cooldown = {
	start: (self: Cooldown, key: string, durationSeconds: number) -> (),
	isReady: (self: Cooldown, key: string) -> boolean,
	remaining: (self: Cooldown, key: string) -> number,
	reset: (self: Cooldown, key: string) -> (),
	resetAll: (self: Cooldown) -> (),
}

local Cooldown = {} :: Cooldown
Cooldown.__index = Cooldown

type CooldownData = {
	expiresAt: number,
}

type Private = {
	clock: Clock,
	cooldowns: { [string]: CooldownData },
}

function Cooldown.new(clock: Clock): Cooldown
	local self = setmetatable({}, Cooldown)
	local private: Private = {
		clock = clock,
		cooldowns = {},
	}
	(self :: any)._private = private
	return self
end

function Cooldown:start(key: string, durationSeconds: number)
	local private: Private = (self :: any)._private
	local now = private.clock()
	if durationSeconds <= 0 then
		-- Zero or negative duration means no cooldown (instant ready)
		private.cooldowns[key] = nil
		return
	end
	private.cooldowns[key] = {
		expiresAt = now + durationSeconds,
	}
end

function Cooldown:isReady(key: string): boolean
	local private: Private = (self :: any)._private
	local cd = private.cooldowns[key]
	if not cd then
		return true
	end
	return private.clock() >= cd.expiresAt
end

function Cooldown:remaining(key: string): number
	local private: Private = (self :: any)._private
	local cd = private.cooldowns[key]
	if not cd then
		return 0
	end
	local remaining = cd.expiresAt - private.clock()
	return math.max(0, remaining)
end

function Cooldown:reset(key: string)
	local private: Private = (self :: any)._private
	private.cooldowns[key] = nil
end

function Cooldown:resetAll()
	local private: Private = (self :: any)._private
	private.cooldowns = {}
end

return Cooldown
