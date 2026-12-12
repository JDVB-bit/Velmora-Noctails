--!strict
-- Token bucket rate limiter with injected clock
-- No Roblox API calls, no hidden globals

export type Clock = () -> number

export type RateLimiter = {
	tryConsume: (self: RateLimiter, key: string, cost: number?) -> boolean,
	reset: (self: RateLimiter, key: string) -> (),
	resetAll: (self: RateLimiter) -> (),
}

local RateLimiter = {} :: RateLimiter
RateLimiter.__index = RateLimiter

type Bucket = {
	tokens: number,
	lastRefill: number,
}

type Private = {
	clock: Clock,
	capacity: number,
	refillPerSecond: number,
	buckets: { [string]: Bucket },
}

function RateLimiter.new(clock: Clock, capacity: number, refillPerSecond: number): RateLimiter
	local self = setmetatable({}, RateLimiter)
	local private: Private = {
		clock = clock,
		capacity = capacity,
		refillPerSecond = refillPerSecond,
		buckets = {},
	}
	(self :: any)._private = private
	return self
end

local function refillBucket(private: Private, bucket: Bucket): number
	local now = private.clock()
	local elapsed = now - bucket.lastRefill
	local newTokens = math.min(private.capacity, bucket.tokens + elapsed * private.refillPerSecond)
	bucket.tokens = newTokens
	bucket.lastRefill = now
	return newTokens
end

function RateLimiter:tryConsume(key: string, cost: number?): boolean
	local private: Private = (self :: any)._private
	local c = cost or 1
	local bucket = private.buckets[key]
	if not bucket then
		bucket = {
			tokens = private.capacity,
			lastRefill = private.clock(),
		}
		private.buckets[key] = bucket
	end
	refillBucket(private, bucket)
	if bucket.tokens >= c then
		bucket.tokens -= c
		return true
	end
	return false
end

function RateLimiter:reset(key: string)
	local private: Private = (self :: any)._private
	private.buckets[key] = nil
end

function RateLimiter:resetAll()
	local private: Private = (self :: any)._private
	private.buckets = {}
end

return RateLimiter
