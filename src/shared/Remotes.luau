--!strict
-- Single source of truth for RemoteEvents and RemoteFunctions
-- Both client and server require this module to get the correct names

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

local Remotes = {
	Events = {
		DuelRequest = "DuelRequest",
		DuelAccept = "DuelAccept",
		DuelDecline = "DuelDecline",
		SpellCast = "SpellCast",
		PlayerMove = "PlayerMove",
		HealthUpdate = "HealthUpdate",
		ManaUpdate = "ManaUpdate",
		DuelEnd = "DuelEnd",
		CastSpell = "CastSpell",
		CastResult = "CastResult",
	} :: { [RemoteEventName]: RemoteEventName },

	Functions = {
		GetPlayerData = "GetPlayerData",
		GetSpellData = "GetSpellData",
	} :: { [RemoteFunctionName]: RemoteFunctionName },
}

return Remotes
