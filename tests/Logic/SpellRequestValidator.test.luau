--!strict
-- Unit tests for SpellRequestValidator module

local TestRunner = require("../TestRunner")
local SpellRequestValidator = require("../../src/shared/Logic/SpellRequestValidator")
local Cooldown = require("../../src/shared/Logic/Cooldown")
local Spells = require("../../src/shared/Data/Spells")
local DefaultLoadout = require("../../src/shared/Data/DefaultLoadout")

TestRunner.describe("SpellRequestValidator", function()
	local clock: number
	local fakeClock: () -> number
	local cooldowns: any
	local validatorState: any

	TestRunner.beforeEach(function()
		clock = 0
		fakeClock = function()
			return clock
		end
		cooldowns = Cooldown.new(fakeClock)

		validatorState = {
			spells = Spells,
			isEquipped = function(spellId: string): boolean
				for _, id in ipairs(DefaultLoadout) do
					if id == spellId then
						return true
					end
				end
				return false
			end,
			cooldowns = cooldowns,
			isAlive = true,
		}
	end)

	local function makeRequest(spellId: string, direction: { x: number, y: number, z: number })
		return { spellId = spellId, direction = direction }
	end

	TestRunner.it("rejects non-table request with BAD_PAYLOAD", function()
		local result = SpellRequestValidator.validate("not a table", validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("rejects nil request with BAD_PAYLOAD", function()
		local result = SpellRequestValidator.validate(nil, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("rejects missing spellId with BAD_PAYLOAD", function()
		local result = SpellRequestValidator.validate({ direction = { x = 1, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("rejects non-string spellId with BAD_PAYLOAD", function()
		local result = SpellRequestValidator.validate({ spellId = 123, direction = { x = 1, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("rejects missing direction with BAD_PAYLOAD", function()
		local result = SpellRequestValidator.validate({ spellId = "ember_bolt" }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("rejects direction with non-numeric fields with BAD_PAYLOAD", function()
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = "a", y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("rejects NaN in direction with BAD_PAYLOAD", function()
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 0 / 0, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("rejects +infinity in direction with BAD_PAYLOAD", function()
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 1 / 0, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("rejects -infinity in direction with BAD_PAYLOAD", function()
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = -1 / 0, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("rejects zero-length direction with BAD_PAYLOAD", function()
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 0, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("rejects direction magnitude < 0.9 with BAD_PAYLOAD", function()
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 0.5, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("rejects direction magnitude > 1.1 with BAD_PAYLOAD", function()
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 2, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("accepts direction magnitude 0.9 (lower bound)", function()
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 0.9, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(true)
	end)

	TestRunner.it("accepts direction magnitude 1.1 (upper bound)", function()
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 1.1, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(true)
	end)

	TestRunner.it("rejects unknown spellId with UNKNOWN_SPELL", function()
		local result =
			SpellRequestValidator.validate({ spellId = "nonexistent", direction = { x = 1, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("UNKNOWN_SPELL")
	end)

	TestRunner.it("rejects unequipped spell with NOT_EQUIPPED", function()
		local state = {
			spells = Spells,
			isEquipped = function()
				return false
			end,
			cooldowns = cooldowns,
			isAlive = true,
		}
		local result = SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 1, y = 0, z = 0 } }, state)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("NOT_EQUIPPED")
	end)

	TestRunner.it("rejects dead player with DEAD", function()
		local state = {
			spells = Spells,
			isEquipped = function()
				return true
			end,
			cooldowns = cooldowns,
			isAlive = false,
		}
		local result = SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 1, y = 0, z = 0 } }, state)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("DEAD")
	end)

	TestRunner.it("rejects on cooldown with ON_COOLDOWN", function()
		cooldowns:start("ember_bolt", 10)
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 1, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("ON_COOLDOWN")
	end)

	TestRunner.it("check order: DEAD before ON_COOLDOWN", function()
		cooldowns:start("ember_bolt", 10)
		local state = {
			spells = Spells,
			isEquipped = function()
				return true
			end,
			cooldowns = cooldowns,
			isAlive = false,
		}
		local result = SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 1, y = 0, z = 0 } }, state)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("DEAD")
	end)

	TestRunner.it("check order: NOT_EQUIPPED before DEAD", function()
		local state = {
			spells = Spells,
			isEquipped = function()
				return false
			end,
			cooldowns = cooldowns,
			isAlive = false,
		}
		local result = SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 1, y = 0, z = 0 } }, state)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("NOT_EQUIPPED")
	end)

	TestRunner.it("check order: UNKNOWN_SPELL before NOT_EQUIPPED", function()
		local state = {
			spells = Spells,
			isEquipped = function()
				return false
			end,
			cooldowns = cooldowns,
			isAlive = true,
		}
		local result = SpellRequestValidator.validate({ spellId = "nonexistent", direction = { x = 1, y = 0, z = 0 } }, state)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("UNKNOWN_SPELL")
	end)

	TestRunner.it("check order: BAD_PAYLOAD before UNKNOWN_SPELL", function()
		local state = {
			spells = Spells,
			isEquipped = function()
				return true
			end,
			cooldowns = cooldowns,
			isAlive = true,
		}
		local result =
			SpellRequestValidator.validate({ spellId = "nonexistent", direction = { x = "bad", y = 0, z = 0 } }, state)
		TestRunner.expect(result.ok).toBe(false)
		TestRunner.expect(result.reason).toBe("BAD_PAYLOAD")
	end)

	TestRunner.it("success case returns ok=true, spellId, and normalized direction", function()
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 0.6, y = 0.8, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(true)
		TestRunner.expect(result.spellId).toBe("ember_bolt")
		TestRunner.expect(result.direction.x).toBeNear(0.6, 0.001)
		TestRunner.expect(result.direction.y).toBeNear(0.8, 0.001)
		TestRunner.expect(result.direction.z).toBe(0)
	end)

	TestRunner.it("success case normalizes direction for all four spells", function()
		for _, spellId in ipairs(DefaultLoadout) do
			local result = SpellRequestValidator.validate(
				{ spellId = spellId, direction = { x = 5 / 13, y = 0, z = 12 / 13 } },
				validatorState
			)
			TestRunner.expect(result.ok).toBe(true)
			TestRunner.expect(result.spellId).toBe(spellId)
			TestRunner.expect(result.direction.x).toBeNear(5 / 13, 0.001)
			TestRunner.expect(result.direction.y).toBe(0)
			TestRunner.expect(result.direction.z).toBeNear(12 / 13, 0.001)
		end
	end)

	TestRunner.it("success case with already unit direction", function()
		local result =
			SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 1, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(result.ok).toBe(true)
		TestRunner.expect(result.direction.x).toBe(1)
		TestRunner.expect(result.direction.y).toBe(0)
		TestRunner.expect(result.direction.z).toBe(0)
	end)

	TestRunner.it("validator never starts cooldown", function()
		TestRunner.expect(cooldowns:isReady("ember_bolt")).toBe(true)
		SpellRequestValidator.validate({ spellId = "ember_bolt", direction = { x = 1, y = 0, z = 0 } }, validatorState)
		TestRunner.expect(cooldowns:isReady("ember_bolt")).toBe(true)
	end)
end)
