--!strict
--[[
	Push: everything that moves a body on the server's order.
	For a player it is a Body message that the player's own client carries out; for a dummy the server does it.
	Everybody else gets the same order and draws the same way, so nobody waits for positions to arrive.
	Nothing else in the game sets a velocity.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cords = require("@game/ReplicatedStorage/Shared/Cords")
local FightTypes = require("../Fight/FightTypes")
local MoveBudget = require("./MoveBudget")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")
local Puppets = require("./Puppets")
local Tell = require("../Fight/Tell")
local Types = require("@game/ReplicatedStorage/Shared/Types")
local WallHits = require("./WallHits")

type Fighter = FightTypes.Fighter

local Push = {}

local function order(fighter: Fighter, push: any)
	push.From = fighter.Root.Position
	push.At = Tell.now()
	Tell.body(fighter, { Kind = "Push", Push = push })
	Tell.near(fighter, { Kind = "Push", Fighter = fighter.Id, Push = push })
end

-- Up and away, landing after launch.Distance studs. A hitstop holds it like everything else. downFrames 0: standing, as when
-- somebody rises along with the fighter they have punched into the air.
function Push.launch(victim: Fighter, direction: Vector3, launch: Types.Launch, downFrames: number)
	local path = Paths.throw(launch, workspace.Gravity)
	MoveBudget.allow(victim, path.Reach + Config.Feel.Ragdoll.LandingSteerStuds, path.Lift)
	Puppets.play(victim, path, direction)
	WallHits.expect(victim, path, direction)
	if launch.Height < 0 then
		WallHits.Slammed:Fire(victim)
	end
	order(victim, { Kind = "Launch", Direction = direction, Launch = launch, DownFrames = downFrames })
end

-- Along the ground, standing. Negative studs pull. exit: the speed at the end, for somebody who is carried along evenly.
function Push.slide(victim: Fighter, direction: Vector3, studs: number, frames: number, exit: number?)
	if studs < 0 then
		direction, studs = -direction, -studs
	end
	local path = Paths.slide(studs, frames, exit)
	MoveBudget.allow(victim, path.Reach)
	Puppets.play(victim, path, direction)
	order(victim, { Kind = "Slide", Direction = direction, Studs = studs, Frames = frames, Exit = exit })
end

-- A Move.Motion entry, for the fighter who does the move. The client already started it; this is the check's copy.
-- A Blink has no way in between, so Fight/Casts does it with Fighters.place.
function Push.motion(fighter: Fighter, motion: Types.Motion, direction: Vector3)
	local path = Paths.of(motion)
	if path then
		MoveBudget.allow(fighter, path.Reach, path.Lift)
		Puppets.play(fighter, path, direction)
	end
end

-- The same way, only permitted: their own machine may have begun it before it heard that it won't happen.
function Push.excuse(fighter: Fighter, motion: Types.Motion)
	local path = Paths.of(motion)
	if path then
		MoveBudget.allow(fighter, path.Reach, path.Lift)
	end
end

-- Along a cord to that place.
function Push.zip(fighter: Fighter, motion: Types.Motion, to: Vector3, look: Vector3)
	local from = fighter.Root.Position
	local path, direction = Cords.zip(motion, from, to, look)
	MoveBudget.allow(fighter, path.Reach, math.max(0, to.Y - from.Y))
	Puppets.play(fighter, path, direction)
end

-- Drops everything that is moving this fighter.
function Push.stop(fighter: Fighter)
	Puppets.stop(fighter)
	WallHits.forget(fighter)
	order(fighter, { Kind = "Stop" })
end

return Push
