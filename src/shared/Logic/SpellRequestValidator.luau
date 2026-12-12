--!strict
-- Pure spell request validation logic
-- No Roblox API calls, no hidden globals

local Types = require("../Types")
local Cooldown = require("./Cooldown")

export type SpellDefinition = Types.SpellDefinition
export type Vec3 = Types.Vec3
export type RejectReason = Types.RejectReason
export type ValidationResult = Types.ValidationResult

type SpellRequest = {
	spellId: string,
	direction: Vec3,
}

type ValidatorState = {
	spells: { [string]: SpellDefinition },
	isEquipped: (spellId: string) -> boolean,
	cooldowns: Cooldown.Cooldown,
	isAlive: boolean,
}

local function isFiniteNumber(n: any): boolean
	if type(n) ~= "number" then
		return false
	end
	return n == n and n ~= math.huge and n ~= -math.huge
end

local function isValidVec3(v: any): boolean
	if type(v) ~= "table" then
		return false
	end
	return isFiniteNumber(v.x) and isFiniteNumber(v.y) and isFiniteNumber(v.z)
end

local function vec3Magnitude(v: Vec3): number
	return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
end

local function normalizeVec3(v: Vec3): Vec3
	local mag = vec3Magnitude(v)
	if mag == 0 then
		return { x = 0, y = 0, z = 0 }
	end
	return { x = v.x / mag, y = v.y / mag, z = v.z / mag }
end

local function reject(reason: RejectReason): ValidationResult
	return { ok = false, reason = reason }
end

local SpellRequestValidator = {}

function SpellRequestValidator.validate(request: unknown, state: ValidatorState): ValidationResult
	-- 1. Request is a table with string spellId and direction table with numeric x, y, z
	if type(request) ~= "table" then
		return reject("BAD_PAYLOAD")
	end
	local req = request :: SpellRequest
	if type(req.spellId) ~= "string" then
		return reject("BAD_PAYLOAD")
	end
	if not isValidVec3(req.direction) then
		return reject("BAD_PAYLOAD")
	end

	-- 2. All numbers are finite and direction magnitude between 0.9 and 1.1
	local mag = vec3Magnitude(req.direction)
	if mag < 0.9 or mag > 1.1 then
		return reject("BAD_PAYLOAD")
	end

	-- 3. spellId exists in state.spells
	local spell = state.spells[req.spellId]
	if not spell then
		return reject("UNKNOWN_SPELL")
	end

	-- 4. state.isEquipped(spellId)
	if not state.isEquipped(req.spellId) then
		return reject("NOT_EQUIPPED")
	end

	-- 5. state.isAlive
	if not state.isAlive then
		return reject("DEAD")
	end

	-- 6. state.cooldowns:isReady(spellId)
	if not state.cooldowns:isReady(req.spellId) then
		return reject("ON_COOLDOWN")
	end

	-- Success: return ok = true, spellId, and direction re-normalized to length 1
	local normalized = normalizeVec3(req.direction)
	return { ok = true, spellId = req.spellId, direction = normalized }
end

return SpellRequestValidator
