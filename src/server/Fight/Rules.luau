--!strict
--[[
	Rules: switches for the whole server. The fight reads them, server/Modes writes them.
	The rates belong to a private server's owner; everywhere else they stay at 1.
]]

local FightTypes = require("./FightTypes")

return {
	CooldownRate = 1, -- 3: cooldowns pass three times as fast
	EvalRate = 1,
	HealthShare = 1, -- applied when a fighter is spawned
	ThingsBreak = true, -- crates, tables, lamps; read by World/Breaks

	-- Asked last by Fighters.canHurt. Modes says no for people in the lesson and for strangers in the practice bays.
	MayFight = nil :: ((attacker: FightTypes.Fighter, victim: FightTypes.Fighter) -> boolean)?,

	-- The player's choice in the setting "Scenes": "First time", "Always", "Short" or "Off". Modes knows the saved settings.
	SceneSetting = nil :: ((player: Player) -> string)?,
	-- Do this player's skills change places when they are shuffled? Otherwise they rest for a moment.
	MayShuffle = nil :: ((player: Player) -> boolean)?,
	-- Is this the finisher of a deciding round? Everywhere else duels show the short version.
	DecidesDuel = nil :: ((victim: FightTypes.Fighter) -> boolean)?,
}
