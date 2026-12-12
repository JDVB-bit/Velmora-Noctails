# Test Report — Contract 002

## File Tree
```
.
├── default.project.json
├── rokit.toml
├── selene.toml
├── stylua.toml
├── AGENTS.md
├── README.md
├── .gitignore
├── docs/
│   ├── ASSETS_NEEDED.md
│   ├── TEST_REPORT_TEMPLATE.md
│   ├── TEST_REPORT_001.md
│   └── TEST_REPORT_002.md
├── scripts/
│   ├── test.luau
│   └── check.sh
├── tests/
│   ├── TestRunner.luau
│   └── Logic/
│       ├── Cooldown.test.luau
│       ├── Spells.test.luau
│       ├── RateLimiter.test.luau
│       └── SpellRequestValidator.test.luau
└── src/
    ├── shared/
    │   ├── Config.luau
    │   ├── Types.luau
    │   ├── Remotes.luau
    │   ├── Locale.luau
    │   ├── Logic/
    │   │   ├── Cooldown.luau
    │   │   ├── RateLimiter.luau
    │   │   └── SpellRequestValidator.luau
    │   └── Data/
    │       ├── Spells.luau
    │       └── DefaultLoadout.luau
    ├── server/
    │   ├── Main.server.luau
    │   └── Services/
    │       ├── HealthCheckService.luau
    │       └── SpellService.luau
    └── client/
        ├── Main.client.luau
        └── Controllers/
            ├── HealthCheckController.luau
            └── DebugCastController.luau
```

## Commands Run
```bash
bash scripts/check.sh
```

## Command Output Summary
```
🔍 Running stylua --check...
🔍 Running selene...
Results:
0 errors
0 warnings
0 parse errors
🔍 Running rojo build...
Building project 'VelmoraNoctails'
Built project to build.rbxlx
🔍 Running lune tests...
🧪 Running tests...

  📁 Cooldown
    ✅ starts a cooldown and is not ready immediately
    ✅ is ready after duration passes
    ✅ returns correct remaining time
    ✅ reset makes key ready immediately
    ✅ independent keys work separately
    ✅ zero duration means instant ready
    ✅ negative duration means instant ready
    ✅ fake clock advancing time works correctly
    ✅ resetAll clears all cooldowns
    ✅ key that was never started is ready
  📁 Spells Data
    ✅ has exactly 4 spells
    ✅ ember_bolt exists with correct properties
    ✅ tide_snare exists with correct properties
    ✅ aegis_ward exists with correct properties
    ✅ umbral_step exists with correct properties
    ✅ all spell ids match their keys
    ✅ all numeric values are positive
    ✅ manaCost and cooldown present on all spells
    ✅ every id in DefaultLoadout exists in Spells
    ✅ DefaultLoadout has exactly 4 spells in correct order
    ✅ attack and control projectile spells have damage, projectileSpeed, range, hitRadius
    ✅ blink spell has blinkDistance
    ✅ defense spell has shield effect
  📁 RateLimiter
    ✅ allows burst up to capacity
    ✅ refills tokens over time with fake clock
    ✅ independent keys have separate buckets
    ✅ reset clears a key's bucket
    ✅ cost greater than 1 consumes multiple tokens
    ✅ never exceeds capacity after refill
    ✅ resetAll clears all buckets
    ✅ default cost is 1
    ✅ refill is continuous, not discrete
  📁 SpellRequestValidator
    ✅ rejects non-table request with BAD_PAYLOAD
    ✅ rejects nil request with BAD_PAYLOAD
    ✅ rejects missing spellId with BAD_PAYLOAD
    ✅ rejects non-string spellId with BAD_PAYLOAD
    ✅ rejects missing direction with BAD_PAYLOAD
    ✅ rejects direction with non-numeric fields with BAD_PAYLOAD
    ✅ rejects NaN in direction with BAD_PAYLOAD
    ✅ rejects +infinity in direction with BAD_PAYLOAD
    ✅ rejects -infinity in direction with BAD_PAYLOAD
    ✅ rejects zero-length direction with BAD_PAYLOAD
    ✅ rejects direction magnitude < 0.9 with BAD_PAYLOAD
    ✅ rejects direction magnitude > 1.1 with BAD_PAYLOAD
    ✅ accepts direction magnitude 0.9 (lower bound)
    ✅ accepts direction magnitude 1.1 (upper bound)
    ✅ rejects unknown spellId with UNKNOWN_SPELL
    ✅ rejects unequipped spell with NOT_EQUIPPED
    ✅ rejects dead player with DEAD
    ✅ rejects on cooldown with ON_COOLDOWN
    ✅ check order: DEAD before ON_COOLDOWN
    ✅ check order: NOT_EQUIPPED before DEAD
    ✅ check order: UNKNOWN_SPELL before NOT_EQUIPPED
    ✅ check order: BAD_PAYLOAD before UNKNOWN_SPELL
    ✅ success case returns ok=true, spellId, and normalized direction
    ✅ success case normalizes direction for all four spells
    ✅ success case with already unit direction
    ✅ validator never starts cooldown

📊 Summary
  Passed: 58
  Failed: 0
  Total:  58
✅ All checks passed!
```

## Test Results
- Passed: 58
- Failed: 0
- Total: 58

### Test Breakdown
- Cooldown: 10 tests
- Spells Data: 13 tests
- RateLimiter: 10 tests
- SpellRequestValidator: 25 tests

## NEEDS HUMAN PLAYTEST
- Server bootstrap (Main.server.luau + HealthCheckService + SpellService): prints "[Server] Velmora Noctails v0.1.0 started" and "[SpellService] Initialized" — requires Roblox Studio with Rojo sync to verify output appears in Output window
- Client bootstrap (Main.client.luau + HealthCheckController + DebugCastController): prints "[Client] Velmora Noctails v0.1.0 started" and "[DebugCastController] Started (keys 1-4 cast spells)" — requires Roblox Studio with Rojo sync to verify output appears in Output window
- RemoteEvents/RemoteFunctions creation via Rojo build (CastSpell, CastResult under ReplicatedStorage.Remotes) — requires opening build.rbxlx in Studio to verify structure
- rojo serve connection to Studio — requires manual Studio plugin connection test
- DebugCastController key handling (keys 1-4 cast spells using camera LookVector) — requires in-game testing with player input
- CastResult printing "[Debug] <spellId> accepted/rejected" — requires in-game testing

## Assumptions & Open Questions
- Assumption: Rojo 7.5.1 project structure maps correctly to ReplicatedStorage.Shared, ServerScriptService.Server, StarterPlayerScripts.Client
- Assumption: selene 0.33.0 configuration with std = "roblox" and no explicit lints is sufficient for the codebase
- Assumption: os.clock() is acceptable as injected clock for server-side Cooldown and RateLimiter (Lune tests use fake clock)
- Question: Should Remotes.luau also generate the actual RemoteEvent/RemoteFunction instances at runtime, or is it only the name registry? (Current: name registry only; instance creation in SpellService.Init())
- Question: The test runner uses os.exit which may not be available in all Lune contexts — works in current environment but worth noting
- Question: Should DebugCastController be removed in Contract 003 as marked, or replaced with a proper input controller?
- Question: SpellService uses DefaultLoadout for all players — future contracts will need per-player loadout customization

## Commits
```
aa5046a feat(spells): add spell types, data and locale
89c7353 feat(shared): add token bucket rate limiter
d727133 feat(spells): add spell request validator
fcef6a6 feat(server): add spell service and cast remotes
b61b5be chore(client): add temporary debug cast controller
```

## Git Status
```
On branch feat/contract-002-spell-data
nothing to commit, working tree clean
```

## Pull Request
**Title:** feat: Contract 002 - Spell data, request validation and SpellService

**Description:** Implements spell system foundation per Contract 002:
- Spell types, definitions, default loadout, and Spanish locale
- Token bucket rate limiter (shared/Logic/RateLimiter.luau)
- Spell request validator with strict check ordering (shared/Logic/SpellRequestValidator.luau)
- Server SpellService with per-player cooldowns, rate limiting, and CastSpell/CastResult remotes
- Temporary debug cast controller for keys 1-4 (client)
- All pure logic modules have unit tests (58 tests total, all passing)
- Zero lint warnings, zero format issues, rojo build succeeds

**Contract:** 002