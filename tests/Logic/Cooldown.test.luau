--!strict
-- Unit tests for Cooldown module

local TestRunner = require("../TestRunner")
local Cooldown = require("../../src/shared/Logic/Cooldown")

TestRunner.describe("Cooldown", function()
	local clock: number
	local fakeClock: () -> number
	local cooldown: any

	TestRunner.beforeEach(function()
		clock = 0
		fakeClock = function()
			return clock
		end
		cooldown = Cooldown.new(fakeClock)
	end)

	TestRunner.it("starts a cooldown and is not ready immediately", function()
		cooldown:start("spell1", 2)
		TestRunner.expect(cooldown:isReady("spell1")).toBe(false)
	end)

	TestRunner.it("is ready after duration passes", function()
		cooldown:start("spell1", 2)
		clock = 2
		TestRunner.expect(cooldown:isReady("spell1")).toBe(true)
	end)

	TestRunner.it("returns correct remaining time", function()
		cooldown:start("spell1", 5)
		clock = 1
		TestRunner.expect(cooldown:remaining("spell1")).toBeNear(4, 0.001)
		clock = 3
		TestRunner.expect(cooldown:remaining("spell1")).toBeNear(2, 0.001)
		clock = 6
		TestRunner.expect(cooldown:remaining("spell1")).toBe(0)
	end)

	TestRunner.it("reset makes key ready immediately", function()
		cooldown:start("spell1", 10)
		cooldown:reset("spell1")
		TestRunner.expect(cooldown:isReady("spell1")).toBe(true)
		TestRunner.expect(cooldown:remaining("spell1")).toBe(0)
	end)

	TestRunner.it("independent keys work separately", function()
		cooldown:start("spell1", 5)
		cooldown:start("spell2", 2)
		clock = 3
		TestRunner.expect(cooldown:isReady("spell1")).toBe(false)
		TestRunner.expect(cooldown:isReady("spell2")).toBe(true)
	end)

	TestRunner.it("zero duration means instant ready", function()
		cooldown:start("spell1", 0)
		TestRunner.expect(cooldown:isReady("spell1")).toBe(true)
		TestRunner.expect(cooldown:remaining("spell1")).toBe(0)
	end)

	TestRunner.it("negative duration means instant ready", function()
		cooldown:start("spell1", -1)
		TestRunner.expect(cooldown:isReady("spell1")).toBe(true)
		TestRunner.expect(cooldown:remaining("spell1")).toBe(0)
	end)

	TestRunner.it("fake clock advancing time works correctly", function()
		cooldown:start("spell1", 10)
		TestRunner.expect(cooldown:isReady("spell1")).toBe(false)
		TestRunner.expect(cooldown:remaining("spell1")).toBeNear(10, 0.001)

		clock = 5
		TestRunner.expect(cooldown:isReady("spell1")).toBe(false)
		TestRunner.expect(cooldown:remaining("spell1")).toBeNear(5, 0.001)

		clock = 10
		TestRunner.expect(cooldown:isReady("spell1")).toBe(true)
		TestRunner.expect(cooldown:remaining("spell1")).toBe(0)

		clock = 15
		TestRunner.expect(cooldown:isReady("spell1")).toBe(true)
		TestRunner.expect(cooldown:remaining("spell1")).toBe(0)
	end)

	TestRunner.it("resetAll clears all cooldowns", function()
		cooldown:start("spell1", 10)
		cooldown:start("spell2", 5)
		cooldown:resetAll()
		TestRunner.expect(cooldown:isReady("spell1")).toBe(true)
		TestRunner.expect(cooldown:isReady("spell2")).toBe(true)
	end)

	TestRunner.it("key that was never started is ready", function()
		TestRunner.expect(cooldown:isReady("nonexistent")).toBe(true)
		TestRunner.expect(cooldown:remaining("nonexistent")).toBe(0)
	end)
end)
