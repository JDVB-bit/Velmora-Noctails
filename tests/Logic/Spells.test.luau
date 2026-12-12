--!strict
-- Unit tests for Spells data module

local TestRunner = require("../TestRunner")
local Spells = require("../../src/shared/Data/Spells")
local DefaultLoadout = require("../../src/shared/Data/DefaultLoadout")

TestRunner.describe("Spells Data", function()
	TestRunner.it("has exactly 4 spells", function()
		local count = 0
		for _ in pairs(Spells) do
			count += 1
		end
		TestRunner.expect(count).toBe(4)
	end)

	TestRunner.it("ember_bolt exists with correct properties", function()
		local s = Spells.ember_bolt
		TestRunner.expect(s ~= nil).toBe(true)
		TestRunner.expect(s.id).toBe("ember_bolt")
		TestRunner.expect(s.kind).toBe("attack")
		TestRunner.expect(s.delivery).toBe("projectile")
		TestRunner.expect(s.manaCost).toBe(10)
		TestRunner.expect(s.cooldown).toBe(0.8)
		TestRunner.expect(s.damage).toBe(12)
		TestRunner.expect(s.projectileSpeed).toBe(70)
		TestRunner.expect(s.range).toBe(90)
		TestRunner.expect(s.hitRadius).toBe(1.5)
		TestRunner.expect(s.effect == nil).toBe(true)
		TestRunner.expect(s.blinkDistance == nil).toBe(true)
	end)

	TestRunner.it("tide_snare exists with correct properties", function()
		local s = Spells.tide_snare
		TestRunner.expect(s ~= nil).toBe(true)
		TestRunner.expect(s.id).toBe("tide_snare")
		TestRunner.expect(s.kind).toBe("control")
		TestRunner.expect(s.delivery).toBe("projectile")
		TestRunner.expect(s.manaCost).toBe(18)
		TestRunner.expect(s.cooldown).toBe(5)
		TestRunner.expect(s.damage).toBe(4)
		TestRunner.expect(s.projectileSpeed).toBe(50)
		TestRunner.expect(s.range).toBe(70)
		TestRunner.expect(s.hitRadius).toBe(2)
		TestRunner.expect(s.effect ~= nil).toBe(true)
		TestRunner.expect(s.effect.type).toBe("slow")
		TestRunner.expect(s.effect.magnitude).toBe(0.4)
		TestRunner.expect(s.effect.duration).toBe(2.5)
		TestRunner.expect(s.blinkDistance == nil).toBe(true)
	end)

	TestRunner.it("aegis_ward exists with correct properties", function()
		local s = Spells.aegis_ward
		TestRunner.expect(s ~= nil).toBe(true)
		TestRunner.expect(s.id).toBe("aegis_ward")
		TestRunner.expect(s.kind).toBe("defense")
		TestRunner.expect(s.delivery).toBe("self")
		TestRunner.expect(s.manaCost).toBe(20)
		TestRunner.expect(s.cooldown).toBe(9)
		TestRunner.expect(s.damage == nil).toBe(true)
		TestRunner.expect(s.projectileSpeed == nil).toBe(true)
		TestRunner.expect(s.range == nil).toBe(true)
		TestRunner.expect(s.hitRadius == nil).toBe(true)
		TestRunner.expect(s.effect ~= nil).toBe(true)
		TestRunner.expect(s.effect.type).toBe("shield")
		TestRunner.expect(s.effect.magnitude).toBe(25)
		TestRunner.expect(s.effect.duration).toBe(3)
		TestRunner.expect(s.blinkDistance == nil).toBe(true)
	end)

	TestRunner.it("umbral_step exists with correct properties", function()
		local s = Spells.umbral_step
		TestRunner.expect(s ~= nil).toBe(true)
		TestRunner.expect(s.id).toBe("umbral_step")
		TestRunner.expect(s.kind).toBe("utility")
		TestRunner.expect(s.delivery).toBe("blink")
		TestRunner.expect(s.manaCost).toBe(15)
		TestRunner.expect(s.cooldown).toBe(6)
		TestRunner.expect(s.damage == nil).toBe(true)
		TestRunner.expect(s.projectileSpeed == nil).toBe(true)
		TestRunner.expect(s.range == nil).toBe(true)
		TestRunner.expect(s.hitRadius == nil).toBe(true)
		TestRunner.expect(s.effect == nil).toBe(true)
		TestRunner.expect(s.blinkDistance).toBe(18)
	end)

	TestRunner.it("all spell ids match their keys", function()
		for id, spell in pairs(Spells) do
			TestRunner.expect(spell.id).toBe(id)
		end
	end)

	TestRunner.it("all numeric values are positive", function()
		for _, spell in pairs(Spells) do
			TestRunner.expect(spell.manaCost > 0).toBe(true)
			TestRunner.expect(spell.cooldown > 0).toBe(true)
			if spell.damage then
				TestRunner.expect(spell.damage > 0).toBe(true)
			end
			if spell.projectileSpeed then
				TestRunner.expect(spell.projectileSpeed > 0).toBe(true)
			end
			if spell.range then
				TestRunner.expect(spell.range > 0).toBe(true)
			end
			if spell.hitRadius then
				TestRunner.expect(spell.hitRadius > 0).toBe(true)
			end
			if spell.blinkDistance then
				TestRunner.expect(spell.blinkDistance > 0).toBe(true)
			end
			if spell.effect then
				TestRunner.expect(spell.effect.magnitude > 0).toBe(true)
				TestRunner.expect(spell.effect.duration > 0).toBe(true)
			end
		end
	end)

	TestRunner.it("manaCost and cooldown present on all spells", function()
		for _, spell in pairs(Spells) do
			TestRunner.expect(spell.manaCost ~= nil).toBe(true)
			TestRunner.expect(spell.cooldown ~= nil).toBe(true)
		end
	end)

	TestRunner.it("every id in DefaultLoadout exists in Spells", function()
		for _, id in ipairs(DefaultLoadout) do
			TestRunner.expect(Spells[id] ~= nil).toBe(true)
		end
	end)

	TestRunner.it("DefaultLoadout has exactly 4 spells in correct order", function()
		TestRunner.expect(#DefaultLoadout).toBe(4)
		TestRunner.expect(DefaultLoadout[1]).toBe("ember_bolt")
		TestRunner.expect(DefaultLoadout[2]).toBe("tide_snare")
		TestRunner.expect(DefaultLoadout[3]).toBe("aegis_ward")
		TestRunner.expect(DefaultLoadout[4]).toBe("umbral_step")
	end)

	TestRunner.it("attack and control projectile spells have damage, projectileSpeed, range, hitRadius", function()
		local ember = Spells.ember_bolt
		TestRunner.expect(ember.damage ~= nil).toBe(true)
		TestRunner.expect(ember.projectileSpeed ~= nil).toBe(true)
		TestRunner.expect(ember.range ~= nil).toBe(true)
		TestRunner.expect(ember.hitRadius ~= nil).toBe(true)

		local tide = Spells.tide_snare
		TestRunner.expect(tide.damage ~= nil).toBe(true)
		TestRunner.expect(tide.projectileSpeed ~= nil).toBe(true)
		TestRunner.expect(tide.range ~= nil).toBe(true)
		TestRunner.expect(tide.hitRadius ~= nil).toBe(true)
	end)

	TestRunner.it("blink spell has blinkDistance", function()
		local umbral = Spells.umbral_step
		TestRunner.expect(umbral.blinkDistance ~= nil).toBe(true)
	end)

	TestRunner.it("defense spell has shield effect", function()
		local aegis = Spells.aegis_ward
		TestRunner.expect(aegis.effect ~= nil).toBe(true)
		TestRunner.expect(aegis.effect.type).toBe("shield")
	end)
end)
