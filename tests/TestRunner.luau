--!strict
-- Tiny test framework for Lune headless testing

type Expect<T> = {
	toBe: (expected: T) -> (),
	toEqual: (expected: T) -> (),
	toBeNear: (expected: number, epsilon: number?) -> (),
	toThrow: (expectedMessage: string?) -> (),
}

type TestResult = {
	passed: number,
	failed: number,
	failures: { string },
}

local TestRunner = {}

local suites: { { name: string, tests: { { name: string, fn: () -> (), beforeEach: (() -> ())?, afterEach: (() -> ())? } } } } =
	{}
local beforeEachFns: { () -> () } = {}
local afterEachFns: { () -> () } = {}
local results: TestResult = { passed = 0, failed = 0, failures = {} }

local function formatValue(v: any): string
	if type(v) == "table" then
		local parts = {}
		for k, val in pairs(v) do
			table.insert(parts, string.format("%s = %s", tostring(k), formatValue(val)))
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	elseif type(v) == "string" then
		return '"' .. v .. '"'
	else
		return tostring(v)
	end
end

local function deepEqual(a: any, b: any): boolean
	if type(a) ~= type(b) then
		return false
	end
	if type(a) == "table" then
		for k, v in pairs(a) do
			if not deepEqual(v, b[k]) then
				return false
			end
		end
		for k, _ in pairs(b) do
			if a[k] == nil then
				return false
			end
		end
		return true
	end
	return a == b
end

function TestRunner.describe(name: string, fn: () -> ())
	local suite = { name = name, tests = {} }
	table.insert(suites, suite)
	local parentBeforeEach = beforeEachFns
	local parentAfterEach = afterEachFns
	beforeEachFns = {}
	afterEachFns = {}
	fn()
	beforeEachFns = parentBeforeEach
	afterEachFns = parentAfterEach
end

function TestRunner.it(name: string, fn: () -> ())
	if #suites == 0 then
		error("it() must be inside describe()")
	end
	local suite = suites[#suites]
	table.insert(suite.tests, {
		name = name,
		fn = fn,
		beforeEach = beforeEachFns[#beforeEachFns],
		afterEach = afterEachFns[#afterEachFns],
	})
end

function TestRunner.beforeEach(fn: () -> ())
	table.insert(beforeEachFns, fn)
end

function TestRunner.afterEach(fn: () -> ())
	table.insert(afterEachFns, fn)
end

function TestRunner.expect<T>(actual: T): Expect<T>
	return {
		toBe = function(expected: T)
			if actual ~= expected then
				error(string.format("Expected %s, got %s", formatValue(expected), formatValue(actual)), 2)
			end
		end,
		toEqual = function(expected: T)
			if not deepEqual(actual, expected) then
				error(string.format("Expected %s, got %s", formatValue(expected), formatValue(actual)), 2)
			end
		end,
		toBeNear = function(expected: number, epsilon: number?)
			local eps = epsilon or 1e-6
			if type(actual) ~= "number" or type(expected) ~= "number" then
				error("toBeNear requires numbers", 2)
			end
			if math.abs(actual - expected) > eps then
				error(string.format("Expected %s ± %s, got %s", tostring(expected), tostring(eps), tostring(actual)), 2)
			end
		end,
		toThrow = function(expectedMessage: string?)
			local ok, err = pcall(function()
				if type(actual) == "function" then
					actual()
				else
					error("Expected a function to throw", 2)
				end
			end)
			if ok then
				error("Expected function to throw, but it didn't", 2)
			end
			if expectedMessage and type(err) == "string" and not string.find(err, expectedMessage, 1, true) then
				error(string.format("Expected error containing %q, got %q", expectedMessage, err), 2)
			end
		end,
	}
end

local function runSuite(suite: {
	name: string,
	tests: { { name: string, fn: () -> (), beforeEach: (() -> ())?, afterEach: (() -> ())? } },
})
	print(string.format("  📁 %s", suite.name))
	for _, test in suite.tests do
		for _, fn in beforeEachFns do
			fn()
		end
		if test.beforeEach then
			test.beforeEach()
		end

		local ok, err = pcall(test.fn)

		if test.afterEach then
			test.afterEach()
		end
		for i = #afterEachFns, 1, -1 do
			afterEachFns[i]()
		end

		if ok then
			results.passed += 1
			print(string.format("    ✅ %s", test.name))
		else
			results.failed += 1
			local msg = string.format("    ❌ %s: %s", test.name, err)
			print(msg)
			table.insert(results.failures, string.format("%s > %s: %s", suite.name, test.name, err))
		end
	end
end

function TestRunner.run(): TestResult
	print("🧪 Running tests...\n")
	results = { passed = 0, failed = 0, failures = {} }

	if #suites > 0 then
		for _, suite in suites do
			runSuite(suite)
		end
	else
		print("No tests defined.")
	end

	print("\n📊 Summary")
	print(string.format("  Passed: %d", results.passed))
	print(string.format("  Failed: %d", results.failed))
	print(string.format("  Total:  %d", results.passed + results.failed))

	if results.failed > 0 then
		print("\n❌ Failures:")
		for _, f in results.failures do
			print("  - " .. f)
		end
	end

	return results
end

return TestRunner
