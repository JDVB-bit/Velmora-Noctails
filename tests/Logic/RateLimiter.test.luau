--!strict
-- Unit tests for RateLimiter module

local TestRunner = require("../TestRunner")
local RateLimiter = require("../../src/shared/Logic/RateLimiter")

TestRunner.describe("RateLimiter", function()
	local clock: number
	local fakeClock: () -> number
	local limiter: any

	TestRunner.beforeEach(function()
		clock = 0
		fakeClock = function()
			return clock
		end
		limiter = RateLimiter.new(fakeClock, 5, 2) -- capacity 5, refill 2/sec
	end)

	TestRunner.it("allows burst up to capacity", function()
		for i = 1, 5 do
			TestRunner.expect(limiter:tryConsume("key1")).toBe(true)
		end
		TestRunner.expect(limiter:tryConsume("key1")).toBe(false)
	end)

	TestRunner.it("refills tokens over time with fake clock", function()
		-- Use all 5 tokens
		for i = 1, 5 do
			TestRunner.expect(limiter:tryConsume("key1")).toBe(true)
		end
		TestRunner.expect(limiter:tryConsume("key1")).toBe(false)

		-- Advance 1 second -> 2 tokens refilled
		clock = 1
		TestRunner.expect(limiter:tryConsume("key1")).toBe(true)
		TestRunner.expect(limiter:tryConsume("key1")).toBe(true)
		TestRunner.expect(limiter:tryConsume("key1")).toBe(false)
	end)

	TestRunner.it("independent keys have separate buckets", function()
		for i = 1, 5 do
			TestRunner.expect(limiter:tryConsume("key1")).toBe(true)
		end
		TestRunner.expect(limiter:tryConsume("key1")).toBe(false)

		-- key2 should still have full capacity
		for i = 1, 5 do
			TestRunner.expect(limiter:tryConsume("key2")).toBe(true)
		end
		TestRunner.expect(limiter:tryConsume("key2")).toBe(false)
	end)

	TestRunner.it("reset clears a key's bucket", function()
		for i = 1, 5 do
			TestRunner.expect(limiter:tryConsume("key1")).toBe(true)
		end
		TestRunner.expect(limiter:tryConsume("key1")).toBe(false)

		limiter:reset("key1")
		TestRunner.expect(limiter:tryConsume("key1")).toBe(true)
	end)

	TestRunner.it("cost greater than 1 consumes multiple tokens", function()
		TestRunner.expect(limiter:tryConsume("key1", 3)).toBe(true)
		TestRunner.expect(limiter:tryConsume("key1", 3)).toBe(false) -- only 2 left
		TestRunner.expect(limiter:tryConsume("key1", 2)).toBe(true)
		TestRunner.expect(limiter:tryConsume("key1")).toBe(false)
	end)

	TestRunner.it("never exceeds capacity after refill", function()
		-- Use 3 tokens
		TestRunner.expect(limiter:tryConsume("key1", 3)).toBe(true)
		-- Wait long enough to refill fully
		clock = 10
		-- Should have 5 tokens (capacity), not more
		for i = 1, 5 do
			TestRunner.expect(limiter:tryConsume("key1")).toBe(true)
		end
		TestRunner.expect(limiter:tryConsume("key1")).toBe(false)
	end)

	TestRunner.it("resetAll clears all buckets", function()
		TestRunner.expect(limiter:tryConsume("key1", 5)).toBe(true)
		TestRunner.expect(limiter:tryConsume("key2", 5)).toBe(true)
		TestRunner.expect(limiter:tryConsume("key1")).toBe(false)
		TestRunner.expect(limiter:tryConsume("key2")).toBe(false)

		limiter:resetAll()
		TestRunner.expect(limiter:tryConsume("key1")).toBe(true)
		TestRunner.expect(limiter:tryConsume("key2")).toBe(true)
	end)

	TestRunner.it("default cost is 1", function()
		TestRunner.expect(limiter:tryConsume("key1")).toBe(true) -- cost defaults to 1
		for i = 1, 4 do
			TestRunner.expect(limiter:tryConsume("key1")).toBe(true)
		end
		TestRunner.expect(limiter:tryConsume("key1")).toBe(false)
	end)

	TestRunner.it("refill is continuous, not discrete", function()
		TestRunner.expect(limiter:tryConsume("key1", 5)).toBe(true)
		clock = 0.25 -- 0.5 tokens refilled
		TestRunner.expect(limiter:tryConsume("key1")).toBe(false) -- still 0.5, not enough
		clock = 0.5 -- 1 token refilled total
		TestRunner.expect(limiter:tryConsume("key1")).toBe(true)
	end)
end)
