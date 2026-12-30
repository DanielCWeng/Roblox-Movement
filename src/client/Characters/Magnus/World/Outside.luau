--!strict
--[[
	Outside: what everybody else sees of The Endgame. No dome: a board lies flat over the ground, the hill of pieces stands on
	it, tall enough to be seen from the other end of the map, and before it a king and a pawn who don't move.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Marble = require("../Marble")
local Paper = require("../../../Fx/Paper")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")
local Tower = require("./Tower")

type Square = { Part: BasePart, At: CFrame, Order: number, Weak: number }

local ACROSS = 9 -- squares
local SIZE = 0.42 -- of the hill inside
local COMES = 0.7 -- seconds
local OWN = { Character = "Magnus" }

local Outside = {}

function Outside.build(folder: Folder, at: CFrame, radius: number, maid: ClientTypes.Maid): (number) -> ()
	local cell = radius * 2 / ACROSS
	local random = Random.new(64)
	local squares: { Square } = {}
	local half = (ACROSS - 1) / 2
	for x = -half, half do
		for z = -half, half do
			local place = at * Vector3.new(x * cell, 0, z * cell)
			local ground = Paper.floor(place + Vector3.new(0, 6, 0), 20) or at.Y
			local part = Build.part(
				"Block",
				Vector3.new(cell - 0.12, 1.2, cell - 0.12),
				CFrame.identity,
				if (x + z) % 2 == 0 then Marble.Ivory else Marble.Lacquer,
				{ Material = Enum.Material.Marble, Anchored = true, Shadow = false }
			)
			part.CanCollide = false
			part.Parent = folder
			table.insert(squares, {
				Part = part,
				At = at.Rotation + Vector3.new(place.X, math.max(ground, at.Y - 4), place.Z),
				Order = math.max(math.abs(x), math.abs(z)) / half,
				Weak = random:NextNumber(),
			})
		end
	end
	local kept = 1
	local function draw(share: number)
		for _, one in squares do
			local up = math.clamp((share - one.Order * 0.6) / 0.4, 0, 1)
			local struck = math.clamp((1 - kept) * 1.5 - one.Weak * 0.9, 0, 0.6)
			one.Part.CFrame = one.At
				* CFrame.new(0, -1.1 + 1.15 * up - 2 * struck, 0)
				* CFrame.Angles(struck * (one.Weak - 0.5) * 1.2, 0, struck * 0.4)
		end
	end
	-- The hill fills the back of the board. Its foot is far below: only the upper part of it looks out.
	local hill = at * CFrame.new(0, 4, radius * 0.6)
	local tower: Tower.Tower?
	task.spawn(function()
		local built = Tower.build(folder, hill, maid, SIZE, { Simple = true, Round = true })
		Tower.rise(built, 0)
		tower = built
		maid:Add(Timeline.add(1.1, function(t)
			Tower.rise(built, t)
		end))
	end)
	-- Whoever is inside: a king who sits it out, and a pawn.
	local function figure(kind: string, tall: number, ahead: number, color: Color3)
		local piece = Marble.piece(kind, tall, color)
		piece.Parent = folder
		piece:PivotTo(at * CFrame.new(0, 0.1, -ahead * cell))
	end
	figure("King", 6.8, 1.5, Marble.Lacquer)
	figure("Pawn", 4.6, 3.5, Marble.Ivory)
	maid:Add(Timeline.add(COMES, function(t)
		draw(t)
	end))
	Fx.dust(at.Position, radius)
	Sounds.play("TablesBreak", at.Position, OWN)
	maid:Add(function()
		Fx.dust(at.Position, radius)
		Fx.squares(CFrame.lookAlong(at.Position + Vector3.new(0, 3, 0), Vector3.yAxis), 24, 30, Marble.Ivory)
	end)
	return function(share)
		kept = share
		draw(1)
		if tower then
			-- It leans a little more every time.
			tower.Base = hill * CFrame.Angles(math.rad(-9 * (1 - share)), 0, math.rad(5 * (1 - share)))
			tower.Risen = -1
			Tower.rise(tower, 1)
		end
		Fx.squares(CFrame.lookAlong(at.Position + Vector3.new(0, 6, 0), Vector3.yAxis), 8, 20, Marble.Ivory)
	end
end

return Outside
