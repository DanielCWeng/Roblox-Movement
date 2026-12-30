--!strict
--[[
	Ragdoll: falling down and getting up. Owner: CORE_FEEL.
	The rules are Core/FighterState's: down, then getting up (safe, helpless), then a moment of protection. The body stays one
	upright box for everybody who judges hits; the limp one people see is drawn by each client (client/Control/Overlay).
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Guard = require("@game/ReplicatedStorage/Shared/Core/Guard")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter

local Rules = Config.Feel.Ragdoll
local FPS = Config.Feel.FPS

local FOR_GOOD = 60 * 60 * 60 -- frames

local Ragdoll = {}

local down: { [Fighter]: boolean } = {}

local function tell(fighter: Fighter, on: boolean, frames: number, escapable: boolean)
	fighter.Model:SetAttribute("Downed", on)
	Tell.body(fighter, { Kind = "Ragdoll", On = on, Frames = frames, Escapable = escapable })
	Tell.near(fighter, { Kind = "Ragdoll", Fighter = fighter.Id, On = on, Frames = frames })
end

function Ragdoll.start(fighter: Fighter, frames: number, escapable: boolean)
	local state = fighter.State
	local now = Fighters.time(fighter)
	Guard.endBlock(fighter.Guard, now, Config.Feel.Block)
	if state.dead then
		-- Down for good; whoever respawns the player removes the body.
		tell(fighter, true, FOR_GOOD, false)
		return
	end
	local fell = FighterState.startRagdoll(
		state,
		now,
		math.max(frames, Rules.MinFrames) / FPS,
		Rules.GetUpFrames / FPS,
		Rules.WakeUpIFrames / FPS,
		Rules.HitsExtendRagdoll,
		not escapable
	)
	if fell then
		down[fighter] = true
		tell(fighter, true, frames, escapable)
	end
end

-- Up again. Also used by the clock escape and the Simul burst, which bring their own protection.
function Ragdoll.stop(fighter: Fighter)
	FighterState.escapeRagdoll(fighter.State, Fighters.time(fighter))
	if down[fighter] then
		down[fighter] = nil
		tell(fighter, false, 0, false)
	end
end

-- Tells everybody when a fighter's time on the floor is over.
function Ragdoll.step()
	for fighter in down do
		if not fighter.Model.Parent then
			down[fighter] = nil
		elseif not fighter.State.dead and not FighterState.isRagdolled(fighter.State, Fighters.time(fighter)) then
			down[fighter] = nil
			tell(fighter, false, Rules.GetUpFrames, false)
			Tell.body(fighter, { Kind = "Protected", Seconds = Rules.WakeUpIFrames / FPS })
		end
	end
end

return Ragdoll
