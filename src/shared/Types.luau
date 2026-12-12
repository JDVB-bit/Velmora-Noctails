--!strict
-- Shared type definitions

export type PlayerData = {
	userId: number,
	username: string,
	level: number,
	experience: number,
	mana: number,
	maxMana: number,
	health: number,
	maxHealth: number,
}

export type SpellKind = "attack" | "control" | "defense" | "utility"

export type SpellDelivery = "projectile" | "self" | "blink"

export type SpellEffect = {
	type: "slow" | "shield",
	magnitude: number,
	duration: number,
}

export type SpellDefinition = {
	id: string,
	kind: SpellKind,
	delivery: SpellDelivery,
	manaCost: number,
	cooldown: number,
	damage: number?,
	projectileSpeed: number?,
	range: number?,
	hitRadius: number?,
	blinkDistance: number?,
	effect: SpellEffect?,
}

export type Vec3 = {
	x: number,
	y: number,
	z: number,
}

export type RejectReason = | "RATE_LIMITED" | "BAD_PAYLOAD" | "UNKNOWN_SPELL" | "NOT_EQUIPPED" | "ON_COOLDOWN" | "DEAD"

export type ValidationResult = | { ok: true, spellId: string, direction: Vec3 } | { ok: false, reason: RejectReason }

export type DuelState = "Waiting" | "Active" | "Finished"

export type DuelResult = {
	winner: Player?,
	loser: Player?,
	duration: number,
}

export type RemoteEventName =
	| "DuelRequest"
	| "DuelAccept"
	| "DuelDecline"
	| "SpellCast"
	| "PlayerMove"
	| "HealthUpdate"
	| "ManaUpdate"
	| "DuelEnd"
	| "CastSpell"
	| "CastResult"

export type RemoteFunctionName = | "GetPlayerData" | "GetSpellData"
