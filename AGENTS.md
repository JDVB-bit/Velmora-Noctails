# AGENTS.md — Project Rules for OpenCode

These rules are mandatory. Every change must comply.

## Language
- Luau. Every file starts with `--!strict`.

## Code Language
- Code, identifiers and comments in English.
- User-facing text in Spanish in a separate Locale module, never hardcoded in logic.

## Server Authority
- SERVER AUTHORITATIVE: the server decides damage, hit detection, cooldowns, mana, health, rewards and ranking.
- The client only sends INTENTIONS and renders visuals/UI.

## Remote Validation
- Never trust remote arguments: validate type, range, existence, cooldown and distance on the server for every remote.
- Add per-player rate limiting.

## Data-Driven Gameplay
- All gameplay numbers (damage, cooldowns, mana costs, speeds) live in data modules under `shared/Data`, never as magic numbers in logic.

## Testability
- Game rules live in PURE modules under `shared/Logic` with NO Roblox API calls and NO hidden globals.
- Time, randomness and dependencies are injected as parameters.
- Services/Controllers are thin adapters that connect pure logic to Roblox.
- Every pure module must ship with unit tests in `tests/Logic`, runnable headless with Lune.

## Architecture
- Services (server) and Controllers (client) are ModuleScripts exposing `Init()` and `Start()`.
- No gameplay logic in loose Scripts.

## Modern APIs
- Use `task.wait`, `task.spawn`, `task.delay`.
- Never `wait()`, `spawn()`, `delay()`.

## Deprecated APIs
- No deprecated Roblox APIs. If unsure an API is current, say so and ask.

## Scope Discipline
- Do not add features outside the contract.
- If something is ambiguous, list questions BEFORE writing code.

## No Studio Assets
- Do not create assets inside Studio (maps, models, UI, animations).
- Only code.
- If an asset is needed, reference a named placeholder and log it in `docs/ASSETS_NEEDED.md`.

## Honest Reporting
- Never write "verified" for anything that requires running the game in Roblox.
- Mark those items as "NEEDS HUMAN PLAYTEST".

## Commit Granularity
- Make SEVERAL commits per branch: ONE Conventional Commit per logical change (one cohesive unit of work), not one commit for the whole contract and not one commit per file.
- A module and its unit tests belong in the SAME commit. Data, types and their tests belong together when they form one change.
- Never make two commits for the same change (no "fix typo", "oops", "update file", "wip" commits). If you need to adjust your own work, do it before committing.
- Every commit must leave the project in a working state: `bash scripts/check.sh` must pass with zero errors and zero warnings at EACH commit, not only at the last one. Commits are ordered so that each one builds on the previous ones (types and data first, then logic, then adapters, then temporary/debug code).
- Message format: `<type>(<scope>): <imperative summary, max 72 chars>`, optional body, and a "Contract: <NNN>" footer.
- If the contract includes a "COMMIT PLAN" section, follow it exactly (same number of commits, same order, same scopes). If it has no commit plan, propose one in your first reply BEFORE coding and wait for approval.
- Reviews: corrections requested after review go in ONE new commit on the same branch (fix or refactor), never by amending pushed commits.
- Report: list every commit of the branch with `git log --oneline <base>..HEAD`, `git status` (must be clean), and a ready-to-copy Pull Request title and description.
- Before reporting, stage every NEW file you created (check `git status` for untracked files). The report must show `git status` with "nothing to commit, working tree clean". Generated files (build.rbxlx) must be ignored, never committed.