--!strict
--[[
	Knock Them Over and Every Last Piece: the wing, everything on the boards nearby, and the pieces that fly. A piece that flies
	is turned wood with a ribbon in its owner's colour, so that everybody sees whose it is and where it goes.
]]

local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Events = require("../../../Events")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")

type Cue = ClientTypes.Cue

local HEIGHTS: { [string]: number } = { Pawn = 1.7, Rook = 1.9, Knight = 2.1, Bishop = 2.2, Queen = 2.6, King = 2.8 }
local GATHERS = 7 -- frame at which the wing is behind it and the air begins to move
local SPIN = 15 -- radians per second

local function winds(cue: Cue, sides: { number })
	local body = cue.Body
	local startup = if cue.Move then cue.Move.Startup else 19
	cue:Wait(GATHERS)
	for _, side in sides do
		local hand = Hands.limb(body, if side < 0 then "LeftHand" else "RightHand")
		Fx.trail(hand, Vector3.new(0, 0.6, 0), Vector3.new(0, -1.7, 0), Look.Pale, 0.24, cue.Maid)
	end
	cue:Wait(startup - GATHERS - 5)
	Fx.star(Hands.at(body, if sides[1] < 0 then "Left" else "Right"), 2, Look.Orange)
end

-- side: -1 the left wing, 1 the right one: it comes from there.
local function sweep(cue: Cue, side: number, reach: number, degrees: number)
	local root = cue.Body.Root.CFrame
	local function hidden(): boolean
		return Doubles.isCovered(cue.Body)
	end
	for level = 0, 1 do
		local at = root * CFrame.new(0, 0.7 - level * 0.9, 0) * CFrame.Angles(0, 0, math.rad(side * (6 + level * 8)))
		Look.fan(
			at,
			reach * (1 - level * 0.24),
			-side * degrees / 2,
			side * degrees / 2,
			reach * (0.46 - level * 0.1),
			0.34 - level * 0.05,
			if level == 0 then nil else Look.Orange,
			level * 0.02,
			hidden
		)
	end
end

local function swept(cue: Cue, reach: number)
	local at: CFrame = cue.Data.At
	Events.TableShook:Fire(at.Position, cue.Data.Shakes)
	Look.sound("PiecesFly", cue.Body.Root)
	Fx.ring(Fx.down(at.Position + Vector3.new(0, 0.4, 0)), reach * 1.7, 0.3, Look.Pale)
	Fx.dust(at.Position, reach * 0.7)
	Look.feathers(cue.Body.Root.CFrame, math.floor(reach), 22)
end

local function knock(cue: Cue)
	winds(cue, { 1 })
end

local function everyPiece(cue: Cue)
	Look.sound("WingsOpen", cue.Body.Root)
	if cue.Mine then
		cue:Wait(1)
		Fx.speedLines(0.5, 0.4)
	end
	winds(cue, { -1, 1 })
end

-- The same cue for both; how far it goes says which one it is.
local function onSweep(cue: Cue)
	local awake = cue.Body.Model:GetAttribute("Awake") == true
	if awake then
		sweep(cue, 1, 13, 180)
		sweep(cue, -1, 13, 180)
		swept(cue, 14)
		Fx.crack(cue.Data.At.Position, 8)
	else
		sweep(cue, 1, 9.6, 200)
		swept(cue, 10)
	end
end

local function flying(kind: string): ClientTypes.Effect
	return function(cue)
		local height = HEIGHTS[kind]
		local light = (cue.CastId or 0) % 2 == 0
		local model = Look.put(
			Pieces.piece(kind, height, {
				Color = if light then Look.Paper else Color3.fromRGB(74, 60, 66),
				Detail = if cue.Detail < 0.6 then 0.3 else 0.6,
			}),
			cue.Maid
		)
		local foot = model:FindFirstChildWhichIsA("BasePart", true)
		if foot then
			Fx.trail(foot, Vector3.new(0, -0.35, 0), Vector3.new(0, 0.35, 0), Look.Orange, 0.2, cue.Maid)
		end
		local spin = 0
		cue.Data.Each(function(at: CFrame, dt: number)
			spin += dt * SPIN
			model:PivotTo(at * CFrame.Angles(-spin, 0, spin * 0.3) * CFrame.new(0, -height / 2, 0))
		end)
	end
end

local function lands(cue: Cue)
	Fx.debris(cue.At.Position, 4, 18, Look.Paper)
	Fx.star(cue.At.Position, 1.6, Look.Pale)
	Look.sound("PieceLands", cue.At.Position)
end

local Effects: { [string]: ClientTypes.Effect } = {
	KnockThemOver = knock,
	EveryLastPiece = everyPiece,
	Sweep = onSweep,
}
for kind in HEIGHTS do
	Effects["Flying" .. kind] = flying(kind)
	Effects["Flying" .. kind .. "End"] = lands
end

return Effects
