--!strict
--[[
	The king that goes first: a king of light, one square after the other, and every square he has been on stays lit for a moment. Where
	he meets somebody he stops and waits for Gukesh.
]]

local Bodies = require("../../../Bodies")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local MOVES: any = Characters.get("Gukesh").Moves
local CHEST = 3 -- studs: a shot flies so high
local SQUARE, HOP = 4, 0.7 -- studs of one step, and how high it goes
local SMALL = 1 -- the piece in his hand
local CLEAR = 0.6 -- he is light, and stands where the two of them fight: his gold bands draw him

local function make(tall: number): Model
	return Pieces.piece("King", tall, {
		Color = Look.Ghost,
		Trim = Look.Gold,
		Material = Enum.Material.Neon,
		Detail = 0.4,
		Clear = if tall > SMALL then CLEAR else nil,
	})
end

-- In his fingers, and down on the floor.
local TAKES = 5
local function sends(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 18
	cue:Wait(TAKES)
	local king = Look.put(make(SMALL), cue.Maid)
	cue.Maid:Add(Hands.draw(cue.Body, startup - TAKES, function(_, t)
		local turn = Look.flat(cue.Body.Root.CFrame.LookVector)
		local at = Hands.at(cue.Body, "Right") - Vector3.new(0, SMALL * 0.8, 0)
		king:PivotTo(CFrame.lookAlong(at, turn))
		king:ScaleTo(math.clamp(t * 4, 0.05, 1))
	end, function()
		king:PivotTo(Pool.Away)
	end))
	cue:Wait(startup - TAKES)
	Look.sound("SetsDown", cue.Body.Root)
	Fx.squares(CFrame.lookAlong(Hands.at(cue.Body, "Right"), Vector3.yAxis), 5, 8, Look.Gold)
end

local function walks(tall: number): ClientTypes.Effect
	return function(cue)
		local king = Look.put(make(tall), cue.Maid)
		local walked, last, squares = 0, cue.At.Position, -1
		cue.Data.Each(function(at: CFrame)
			walked += (at.Position - last).Magnitude
			last = at.Position
			local share = walked / SQUARE % 1
			local grown = math.clamp(walked / 3, 0.2, 1)
			king:ScaleTo(grown)
			king:PivotTo(
				at
					* CFrame.new(0, HOP * math.sin(share * math.pi) - CHEST, 0)
					* CFrame.Angles(-0.12 * math.sin(share * math.pi * 2), 0, 0)
			)
			local now = math.floor(walked / SQUARE)
			if now > squares then
				squares = now
				local floor = at.Position - Vector3.new(0, CHEST - 0.3, 0)
				Fx.square(CFrame.lookAlong(floor, at.LookVector), SQUARE * 0.86, 0.06, Look.Gold, { Hold = 0.42 })
				Look.sound("KingSteps", floor)
				if tall > 7 then
					Fx.dust(floor, 3)
				end
			end
		end)
	end
end

-- Where his way ends he stands, as long as Gukesh can still come to him.
local standing: { [number]: () -> () } = {}
local became: { [number]: number } = {} -- when Gukesh last stepped out of a king, by fighter
local SAME_KING = 0.4 -- seconds in which the end of that king's way may still arrive
local function stops(tall: number, moveId: string): ClientTypes.Effect
	return function(cue)
		local id = cue.Body.Id
		local before = standing[id]
		if before then
			before()
		end
		if os.clock() - (became[id] or 0) < SAME_KING then
			return
		end
		local at = CFrame.lookAlong(cue.At.Position - Vector3.new(0, CHEST, 0), Look.flat(cue.At.LookVector))
		local king = make(tall)
		king.Parent = workspace:FindFirstChild("Effects")
		local seconds = MOVES[moveId].Params.StandsSeconds
		standing[id] = Timeline.add(seconds, function(t)
			local goes = math.clamp((t - 0.85) / 0.15, 0, 1)
			king:ScaleTo(math.max(0.05, 1 - goes))
			king:PivotTo(at * CFrame.Angles(0, goes * 2, 0))
		end, function()
			king:Destroy()
			standing[id] = nil
			Fx.squares(at * CFrame.new(0, tall / 2, 0) * CFrame.Angles(math.pi / 2, 0, 0), 6, 8, Look.Ghost)
		end)
		if cue.Victim then
			Look.box(at.Position, 5, tall, 0.4)
			Fx.ring(at * CFrame.new(0, 3, 0), tall * 1.4, 0.24, Look.Paper)
			Look.sound("KingMeets", at.Position)
		end
	end
end

-- He gets lighter where he was and stands where the king stood.
local function calls(cue: Cue)
	Fx.afterimage(cue.Body, Look.Ghost, 0.35)
	Look.sound("Rush", cue.Body.Root)
	local from, to = Hands.feet(cue.Body), (cue.Data.At :: Vector3) - Vector3.new(0, CHEST, 0)
	Look.line(Look.onFloor(from), Look.onFloor(to), 0.7, 0.3, Look.Ghost)
end

local function becomes(cue: Cue)
	became[cue.Body.Id] = os.clock()
	local gone = standing[cue.Body.Id]
	if gone then
		gone()
	end
	local floor = cue.Data.At :: Vector3
	Look.box(floor, 4.6, 7, 0.36, Look.Ghost)
	Fx.squares(CFrame.lookAlong(floor + Vector3.new(0, 2, 0), Vector3.yAxis), 10, 12, Look.Ghost)
end

local function room(cue: Cue)
	local move = cue.Move
	cue:Wait(if move then move.Startup else 7)
	local radius = if move and move.Hit then (move.Hit.Shape :: any).Radius or 6 else 6
	local feet = Hands.feet(cue.Body)
	Look.sound("Room", cue.Body.Root)
	Look.box(feet, radius * 1.8, 1.2, 0.36)
	Fx.ring(Fx.down(feet + Vector3.new(0, 0.5, 0)), radius * 2.3, 0.26, Look.Paper)
	Fx.dust(feet, radius * 0.7)
	if cue.Mine and Bodies.mine() == cue.Body then
		Fx.speedLines(0.3, 0.2)
	end
end

return {
	KingGoes = sends,
	KingWalksOn = sends,
	WalkingKing = walks(5.4),
	WalkingKingEnd = stops(5.4, "KingGoes"),
	TallKing = walks(10.5),
	TallKingEnd = stops(10.5, "KingWalksOn"),
	KingHere = room,
	KingThere = room,
	KingCalls = calls,
	KingBecomes = becomes,
}
