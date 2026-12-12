--!strict
-- Spell definitions data module
-- Single source of truth for all spell parameters

local Spells = {
	ember_bolt = {
		id = "ember_bolt",
		kind = "attack",
		delivery = "projectile",
		manaCost = 10,
		cooldown = 0.8,
		damage = 12,
		projectileSpeed = 70,
		range = 90,
		hitRadius = 1.5,
	},

	tide_snare = {
		id = "tide_snare",
		kind = "control",
		delivery = "projectile",
		manaCost = 18,
		cooldown = 5,
		damage = 4,
		projectileSpeed = 50,
		range = 70,
		hitRadius = 2,
		effect = {
			type = "slow",
			magnitude = 0.4,
			duration = 2.5,
		},
	},

	aegis_ward = {
		id = "aegis_ward",
		kind = "defense",
		delivery = "self",
		manaCost = 20,
		cooldown = 9,
		effect = {
			type = "shield",
			magnitude = 25,
			duration = 3,
		},
	},

	umbral_step = {
		id = "umbral_step",
		kind = "utility",
		delivery = "blink",
		manaCost = 15,
		cooldown = 6,
		blinkDistance = 18,
	},
}

return Spells
