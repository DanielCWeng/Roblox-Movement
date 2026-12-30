--!strict
--[[
	Dome: a half ball of square boards that fold up, row after row, like the lid of a chess box. Owner: CORE_KIT.
	The same thing seen from inside (a scene) and from outside (the shell of a domain).
]]

local Build = require("./Build")

export type Plan = {
	Radius: number,
	Rows: number,
	Around: number, -- boards in the lowest row
	Colors: { Color3 }, -- two, by turns
	Gap: number?, -- share of each board left open at its edge
	Material: Enum.Material?,
	Thick: number?,
	Half: number?, -- 1: only the boards behind +z, -1: only those behind -z
}
export type Dome = {
	Parts: { BasePart },
	-- share: 0 = every board lies outside on the ground, 1 = closed. keep: how many of the boards are still there, 1 = all
	Draw: (origin: CFrame, share: number, keep: number?) -> (),
}

local OPEN = math.rad(118) -- how far a board swings

local Dome = {}

function Dome.new(plan: Plan, parent: Instance): Dome
	local radius, gap, thick = plan.Radius, 1 - (plan.Gap or 0), plan.Thick or 0.6
	local boards: { { Part: BasePart, Hinge: CFrame, Up: CFrame, Row: number, Order: number } } = {}
	local step = math.pi / 2 / (plan.Rows + 0.35)
	local parts = {}
	for row = 0, plan.Rows - 1 do
		local low, high = step * row, step * (row + 1)
		local around = math.max(6, math.round(plan.Around * math.cos((low + high) / 2)))
		local tall = 2 * radius * math.sin(step / 2)
		local wide = 2 * radius * math.cos(low) * math.tan(math.pi / around)
		for i = 1, around do
			local turn = (i + row * 0.5) / around * math.pi * 2
			if plan.Half and -math.cos(turn) * plan.Half < -0.02 then
				continue
			end
			local part = Build.part(
				"Block",
				Vector3.new(wide * gap, tall * gap, thick),
				CFrame.identity,
				plan.Colors[(i + row) % 2 + 1],
				{ Material = plan.Material, Anchored = true, Shadow = false }
			)
			part.Parent = parent
			table.insert(parts, part)
			-- The lower edge, looking out; the board leans in from there.
			local hinge = CFrame.Angles(0, turn, 0)
				* CFrame.new(0, radius * math.sin(low), -radius * math.cos(low))
				* CFrame.Angles((low + high) / 2, 0, 0)
			table.insert(boards, {
				Part = part,
				Hinge = hinge,
				Up = CFrame.new(0, tall / 2, 0),
				Row = row,
				Order = (i * 0.618034 + row * 0.377) % 1,
			})
		end
	end
	-- The last board: a flat square on top.
	local top = radius * math.sin(step * plan.Rows)
	local lid = 2 * radius * math.cos(step * plan.Rows) + 1
	local cap = Build.part("Block", Vector3.new(lid, thick, lid), CFrame.identity, plan.Colors[1], {
		Material = plan.Material,
		Anchored = true,
		Shadow = false,
	})
	if not plan.Half then
		cap.Parent = parent
		table.insert(parts, cap)
	end

	return {
		Parts = parts,
		Draw = function(origin, share, keep)
			local rows = share * (plan.Rows + 1)
			for _, board in boards do
				local up = math.clamp(rows - board.Row, 0, 1) ^ 2
				local stays = not keep or board.Order <= keep
				board.Part.CFrame = origin * board.Hinge * CFrame.Angles(-OPEN * (1 - up), 0, 0) * board.Up
				board.Part.Transparency = if stays and rows > board.Row - 1 then 0 else 1
			end
			local up = math.clamp(rows - plan.Rows, 0, 1) ^ 2
			cap.CFrame = origin
				* CFrame.new(0, top, -lid / 2)
				* CFrame.Angles(math.pi * 0.9 * (1 - up), 0, 0)
				* CFrame.new(0, 0, lid / 2)
			cap.Transparency = if rows > plan.Rows - 0.5 then 0 else 1
		end,
	}
end

return Dome
