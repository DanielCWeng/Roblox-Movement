--!strict
--[[
	DashAttack: the forward dash ends in a strike (combat systems v2). Blocked, it leaves the dasher open.

	Frame advantage on block (both sides share the block's hitstop, so it cancels out):
	  the blocker is stuck for the blockstun  = Hitstun x BlockstunFraction (the general blocked-hit rule),
	  the dasher is stuck for BlockedStunFrames.
	  punish window = BlockedStunFrames - blockstun   (positive = the blocker acts first by that many frames)
	A punish works if the blocker's attack lands inside that window: its startup must be shorter.
	Pure module.
]]

local DashAttack = {}

export type Config = {
	Hitstun: number,
	BlockedStunFrames: number,
}

-- Blocked hits stun the blocker for this fraction of the move's hitstun (HitService's blocked-hit rule).
DashAttack.BlockstunFraction = 0.5

function DashAttack.blockstunFrames(cfg: Config): number
	return cfg.Hitstun * DashAttack.BlockstunFraction
end

-- Frames the blocker can act before the dasher can (negative would mean the dash is safe).
function DashAttack.punishWindowFrames(cfg: Config): number
	return cfg.BlockedStunFrames - DashAttack.blockstunFrames(cfg)
end

-- Can an attack with `startupFrames` startup punish a blocked dash attack?
function DashAttack.isPunishableBy(cfg: Config, startupFrames: number): boolean
	return startupFrames < DashAttack.punishWindowFrames(cfg)
end

-- Total frames of the forward dash: travel, then the strike's active and recovery frames.
function DashAttack.totalFrames(travelFrames: number, active: number, recovery: number): number
	return travelFrames + active + recovery
end

return DashAttack
