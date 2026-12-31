--!strict
-- Blades: the dive with two cuts, the spinning cut on the ground and the one out of the air.

local FightTypes = require("../../Fight/FightTypes")
local Ground = require("../../Body/Ground")

type Cast = FightTypes.Cast

local Blades = {}

-- The first cut goes on until it meets somebody; the others belong to whoever it met.
local function cuts(cast: Cast, frames: number)
	local hits = cast.Move.Hits :: any
	for _ = 1, frames do
		cast:Strike(hits[1])
		if next(cast.Landed) then
			break
		end
		cast:Wait(1)
	end
	local before = 0
	for i = 2, #hits do
		if not next(cast.Landed) then
			return
		end
		cast:Wait(hits[i].At - before)
		before = hits[i].At
		cast:Strike(hits[i])
	end
end

function Blades.dive(cast: Cast)
	cast:Startup()
	cuts(cast, cast.Params.CutFrames)
	cast:Recover()
end

function Blades.spin(cast: Cast)
	cast:Startup()
	cuts(cast, cast.Params.CutFrames)
	cast:Recover()
end

-- Down along the line she looks, until there is floor.
function Blades.fall(cast: Cast)
	local fighter = cast.Fighter
	cast:Startup()
	for _ = 1, cast.Move.Active do
		if not Ground.isAirborne(fighter) then
			break
		end
		cast:Wait(1)
	end
	cast:Show("CrownFallLand")
	cast:Strike()
	cast:Wait(cast.Move.Recovery)
end

-- From behind it takes the crown with it: once per use, with the blow that throws.
function Blades.behind(blow: FightTypes.Blow)
	local more = blow.Cast and blow.Cast.Params.BehindDamage
	local connects = blow.Outcome == "Hit" or blow.Outcome == "GuardBreak"
	if more and blow.FromBehind and connects and blow.Hit.Down then
		blow.Damage += more
		blow.Hit.Badge = blow.Hit.Badge or "Brilliant"
	end
end

return Blades
