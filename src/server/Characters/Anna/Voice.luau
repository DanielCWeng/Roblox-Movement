--!strict
--[[
	Voice: what the cow has to say. A ring that pushes everybody back. A block that has only just gone up holds; one that has been
	up for a while is tired and breaks: the answer to whoever hides behind their arms.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Saddle = require("./Saddle")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local Voice = {}

local function tired(victim: Fighter, seconds: number): boolean
	return victim.Guard.blocking and Fighters.time(victim) - victim.Guard.blockStart >= seconds
end

local function ring(cast: Cast, hit: Types.Hit, radius: number)
	local at = cast:Here()
	local shape: Types.Shape = { Kind = "Sphere", Radius = radius }
	cast:Show("MooRing", { At = Fighters.feet(cast.Fighter), Radius = radius })
	for _, victim in Hitbox.find(cast.Fighter, shape, at) do
		local own = table.clone(hit)
		own.BreaksGuard = tired(victim, cast.Params.HeldSeconds)
		cast:Give(victim, own)
	end
	for _, thing in Hitbox.things(cast.Fighter, shape, at) do
		thing.Struck(cast.Fighter, hit.Damage, at.Position)
	end
end

function Voice.moo(cast: Cast)
	local hit = cast.Move.Hit :: any
	cast:Startup()
	ring(cast, hit, if Saddle.isUp(cast.Fighter) then cast.Params.SaddleRadius else hit.Shape.Radius)
	cast:Recover()
end

function Voice.herd(cast: Cast)
	local params, passed = cast.Params, 0
	cast:Say("HerdMoo")
	cast:Startup()
	for index, hit in cast.Move.Hits :: any do
		cast:Wait(params.At[index] - passed)
		passed = params.At[index]
		ring(cast, hit, params.Radius[index])
	end
	cast:Recover()
end

return Voice
