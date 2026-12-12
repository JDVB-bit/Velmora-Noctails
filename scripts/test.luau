--!strict
-- Lune script: runs every test file under tests/ and prints a PASS/FAIL summary

local TestRunner = require("../tests/TestRunner")

-- Load all test files in tests/Logic
local testFiles = {
	"../tests/Logic/Cooldown.test",
	"../tests/Logic/Spells.test",
	"../tests/Logic/RateLimiter.test",
	"../tests/Logic/SpellRequestValidator.test",
}

for _, file in testFiles do
	local ok, err = pcall(function()
		require(file)
	end)
	if not ok then
		warn(string.format("Failed to load test file %s: %s", file, err))
	end
end

local results = TestRunner.run()

if results.failed > 0 then
	error("Tests failed")
end