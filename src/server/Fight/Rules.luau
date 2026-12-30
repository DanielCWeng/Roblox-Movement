--!strict
--[[
	Rules: switches for the whole server, set by a private server's owner. Owner: CORE_KIT, which reads them;
	Modes/PrivateSystem writes them. Everywhere else they stay at 1.
]]

return {
	CooldownRate = 1, -- 3: cooldowns pass three times as fast
	EvalRate = 1,
	HealthShare = 1, -- applied when a fighter is spawned
}
