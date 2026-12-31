--!strict
--[[
	BoardFlip: Board Game Night: a game with ladders, his little figure on it, the slide it lands on, and what he then does with
	the board. Frames follow the pose "BoardFlip".
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Marble = require("./Marble")
local Pool = require("../../Fx/Pool")
local Sounds = require("../../Sound/Sounds")

local OWN = { Character = "Magnus" }

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local BRIGHT = {
	Color3.fromRGB(236, 116, 92),
	Color3.fromRGB(250, 204, 92),
	Color3.fromRGB(112, 184, 128),
	Color3.fromRGB(104, 160, 214),
}
local GAME, TABLE_TALL = 2.6, 1.05 -- studs
-- The way of his little figure: where it stands on the board after each hop, from the frame on which it lands.
local HOPS: { { number } } = { { 0, 0.9, 0.9 }, { 26, 0.45, 0.45 }, { 42, 0, 0.9 }, { 58, -0.45, 0.45 } }
local SLIDES, BOTTOM = 62, { -0.95, 1 } -- a slide starts exactly there. Of course it does.
local FLIPS, LANDS = 106, 158 -- frames

local function game(): Model
	local parts = {
		Build.part("Block", Vector3.new(GAME, 0.12, GAME), CFrame.identity, Color3.fromRGB(250, 240, 220)),
		Build.part("Block", Vector3.new(GAME + 0.12, 0.08, GAME + 0.12), CFrame.new(0, -0.06, 0), BRIGHT[4]),
	}
	local cell = (GAME - 0.2) / 5
	for x = 0, 4 do
		for z = 0, 4 do
			table.insert(
				parts,
				Build.part(
					"Block",
					Vector3.new(cell * 0.86, 0.04, cell * 0.86),
					CFrame.new((x - 2) * cell, 0.07, (z - 2) * cell),
					BRIGHT[(x * 2 + z) % 4 + 1]
				)
			)
		end
	end
	-- The slide, and a ladder he has never got to.
	table.insert(
		parts,
		Build.part("Block", Vector3.new(0.2, 0.06, 1), CFrame.new(-0.72, 0.12, 0.7) * Build.turn(0, 40, 0), BRIGHT[1])
	)
	for side = -1, 1, 2 do
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(0.06, 0.06, 1.5),
				CFrame.new(0.62, 0.12, -0.5) * Build.turn(0, -24, 0) * CFrame.new(side * 0.13, 0, 0),
				Color3.fromRGB(128, 84, 58)
			)
		)
	end
	for i = -2, 2 do
		table.insert(
			parts,
			Build.part(
				"Block",
				Vector3.new(0.26, 0.05, 0.06),
				CFrame.new(0.62, 0.13, -0.5) * Build.turn(0, -24, 0) * CFrame.new(0, 0, i * 0.28),
				Color3.fromRGB(128, 84, 58)
			)
		)
	end
	return Build.model("Game", parts)
end

local function figure(color: Color3): Model
	return Build.model("Figure", {
		Build.part("Cylinder", Vector3.new(0.1, 0.34, 0.34), CFrame.new(0, 0.05, 0) * Build.turn(0, 0, 90), color),
		Build.part("Cylinder", Vector3.new(0.34, 0.2, 0.2), CFrame.new(0, 0.25, 0) * Build.turn(0, 0, 90), color),
		Build.part("Ball", Vector3.one * 0.28, CFrame.new(0, 0.5, 0), color),
	})
end

return function(cue: ClientTypes.Cue)
	local body = cue.Body
	local board = Marble.put(game(), cue)
	local box = Marble.put(
		Build.model("Crate", {
			Build.part(
				"Block",
				Vector3.new(1.9, TABLE_TALL - 0.12, 1.9),
				CFrame.new(0, (TABLE_TALL - 0.12) / 2, 0),
				Color3.fromRGB(150, 108, 72),
				{ Material = Enum.Material.Wood }
			),
		}),
		cue
	)
	local his, theirs = Marble.put(figure(BRIGHT[1]), cue), Marble.put(figure(BRIGHT[3]), cue)
	local dice = Marble.put(
		Build.model("Dice", {
			Build.part("Block", Vector3.one * 0.3, CFrame.identity, Color3.fromRGB(250, 246, 236)),
			Build.part("Block", Vector3.new(0.09, 0.02, 0.09), CFrame.new(0, 0.15, 0), Marble.Lacquer),
		}),
		cue
	)
	local at = Marble.stand(body) * CFrame.new(0, 0, -2.5)
	local hop, slid, landed = 1, false, false
	cue.Maid:Add(Hands.draw(body, 190, function(frame)
		local there = smooth((frame - 4) / 8) * smooth((188 - frame) / 10)
		if there <= 0 then
			for _, prop in { board, box, his, theirs, dice } do
				prop:PivotTo(Pool.Away)
			end
			return
		end
		local floor = at * CFrame.new(0, -1.6 * (1 - there), 0)
		box:PivotTo(floor)
		local top = floor * CFrame.new(0, TABLE_TALL, 0)
		if frame < FLIPS then
			board:PivotTo(top)
			while HOPS[hop + 1] and frame >= HOPS[hop + 1][1] do
				hop += 1
				Sounds.play("Piece", top.Position, { Character = "Magnus", Pitch = 1.7, Volume = 0.6 })
			end
			local here, next = HOPS[hop], HOPS[hop + 1]
			local x, z, up = here[2], here[3], 0
			if next and frame > next[1] - 8 then
				local u = (frame - next[1] + 8) / 8
				x, z, up = x + (next[2] - x) * u, z + (next[3] - z) * u, 0.5 * math.sin(u * math.pi)
			end
			if frame > SLIDES then
				local u = smooth((frame - SLIDES) / 10)
				x, z = x + (BOTTOM[1] - x) * u, z + (BOTTOM[2] - z) * u
				if not slid then
					slid = true
					Sounds.play("Shush", top.Position, OWN)
				end
			end
			his:PivotTo(top * CFrame.new(x, 0.1 + up, z))
			theirs:PivotTo(top * CFrame.new(0.9, 0.1, -1))
			dice:PivotTo(top * CFrame.new(-0.2, 0.25, -0.7) * CFrame.Angles(0, 0.4, 0))
			return
		end
		-- Everything goes up, the board turning over twice, and comes down on its face.
		local now = (frame - FLIPS) / 60
		local whole = (LANDS - FLIPS) / 60
		local u = math.clamp(now / whole, 0, 1)
		local lies = math.clamp((now - whole) / 0.12, 0, 1)
		board:PivotTo(
			at
				* CFrame.new(0.5 * u, TABLE_TALL * (1 - u) + 0.1 + 26 * whole * whole * u * (1 - u), -3.6 * u)
				* CFrame.Angles(math.pi * 5 * u, 0.5 * u, 0.22 * math.sin(lies * math.pi))
		)
		for i, small in { his, theirs, dice } do
			local side = (i - 2) * 1.6
			local own = math.clamp(now / (whole * (0.8 + 0.1 * i)), 0, 1)
			small:PivotTo(
				at
					* CFrame.new(
						side * own,
						TABLE_TALL * (1 - own) + 0.15 + 20 * whole * whole * own * (1 - own),
						-2.4 * own
					)
					* CFrame.Angles(own * 11 + if own >= 1 then 0.4 else 0, i, 0)
			)
		end
		if frame >= LANDS and not landed then
			landed = true
			Fx.dust((at * CFrame.new(0.5, 0, -3.6)).Position, 5)
		end
	end))
	cue:Wait(FLIPS - 2)
	Sounds.play("BoardFlips", at.Position, OWN)
	cue:Wait(190 - FLIPS + 2)
end
