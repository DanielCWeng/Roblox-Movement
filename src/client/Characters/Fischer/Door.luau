--!strict
--[[
	Door: an ordinary brown door in a frame, with nothing round it. Behind it is a corridor with cold light, or as much of one
	as a stage carpenter would build: from the back it is boards and two struts, and when he is done with it, it falls flat.
	The pivot is the middle of the threshold; whoever comes out walks towards -z.
		local door = Door.new(parent, maid)
		door.Place(floor, open)        -- open: 0 shut, 1 wide open
		door.Hide()
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Look = require("./Look")
local Pool = require("../../Fx/Pool")

export type Door = {
	Model: Model,
	Place: (floor: CFrame, open: number) -> (),
	Hide: () -> (),
	Fade: (share: number) -> (), -- 1: one sees through it
}

local WIDE, TALL, THICK = 3.9, 6.9, 0.3
local FRAME = 0.42
local OPEN = math.rad(112)
local BRASS = Color3.fromRGB(196, 150, 70)
local CORRIDOR = Color3.fromRGB(224, 232, 240)
local METAL, NEON = Enum.Material.Metal, Enum.Material.Neon

local at, turn = CFrame.new, Build.turn

local Door = {}

Door.Wide, Door.Tall = WIDE + 2 * FRAME, TALL + FRAME

-- light: how far the corridor's light falls on the floor, 0 for none.
function Door.new(parent: Instance, maid: ClientTypes.Maid, light: number?): Door
	local model = Instance.new("Model")
	model.Name = "Door"
	local home: { [BasePart]: CFrame } = {}
	local leaf: { [BasePart]: boolean } = {}
	local reach = light or 7

	local function add(size: Vector3, where: CFrame, color: Color3, moves: boolean?, options: Build.Options?): BasePart
		local o: Build.Options = options or {}
		o.Anchored = true
		local part = Build.part("Block", size, Pool.Away, color, o)
		home[part] = where
		if moves then
			leaf[part] = true
		end
		part.Parent = model
		return part
	end

	local dark, light_ = Build.darker(Look.Wood, 0.32), Build.lighter(Look.Wood, 0.12)
	for side = -1, 1, 2 do
		add(Vector3.new(FRAME, TALL, 0.7), at((WIDE + FRAME) / 2 * side, TALL / 2, 0), dark)
		-- The struts one isn't supposed to see.
		add(Vector3.new(0.2, 5.6, 0.2), at(1.6 * side, 2.3, 1.5) * turn(-32, 0, 0), light_)
	end
	add(Vector3.new(WIDE + 2 * FRAME, FRAME, 0.7), at(0, TALL + FRAME / 2, 0), dark)
	add(Vector3.new(WIDE + 0.2, 0.1, 0.8), at(0, 0.05, 0), dark)
	add(Vector3.new(WIDE, TALL, 0.12), at(0, TALL / 2, 0.42), light_)
	-- The corridor: flat white light, and a darker line where its floor begins.
	add(Vector3.new(WIDE, TALL, 0.06), at(0, TALL / 2, 0.3), CORRIDOR, false, { Material = NEON, Shadow = false })
	add(Vector3.new(WIDE, 0.5, 0.07), at(0, 0.3, 0.29), Look.Grey, false, { Shadow = false })

	-- The leaf, seen from its hinge at the left (-x) edge.
	local hinge = at(-WIDE / 2, 0, -0.12)
	local function panel(size: Vector3, where: CFrame, color: Color3, options: Build.Options?)
		return add(size, where, color, true, options)
	end
	panel(Vector3.new(WIDE - 0.06, TALL - 0.06, THICK), at(WIDE / 2, TALL / 2, 0), Look.Wood, {
		Material = Enum.Material.Wood,
	})
	for _, face in { -1, 1 } do
		for x = -1, 1, 2 do
			for _, box in { { 1.85, 2.4 }, { 5, 2.8 } } do
				panel(
					Vector3.new(1.35, box[2], 0.08),
					at(WIDE / 2 + 0.88 * x, box[1], face * (THICK / 2 + 0.01)),
					Build.darker(Look.Wood, 0.16)
				)
			end
		end
		panel(
			Vector3.new(0.34, 0.9, 0.06),
			at(WIDE - 0.42, 3.2, face * (THICK / 2 + 0.05)),
			BRASS,
			{ Material = METAL }
		)
		panel(
			Vector3.new(0.7, 0.14, 0.14),
			at(WIDE - 0.62, 3.3, face * (THICK / 2 + 0.22)),
			BRASS,
			{ Material = METAL }
		)
	end

	local glow = if reach > 0
		then add(Vector3.new(0.1, 0.04, 0.1), at(0, 0, 0), CORRIDOR, false, { Material = NEON, Shadow = false })
		else nil
	model.Parent = parent
	maid:Add(model)

	return {
		Model = model,
		Place = function(floor, open)
			local swung = floor * hinge * CFrame.Angles(0, OPEN * open, 0)
			for part, where in home do
				part.CFrame = if leaf[part] then swung * where else floor * where
			end
			if glow then
				-- As wide as the gap: the light on the floor grows with it.
				local long = reach * open
				glow.Size = Vector3.new(WIDE * math.max(open, 0.02), 0.04, math.max(long, 0.05))
				glow.CFrame = floor * at(WIDE / 2 * (1 - open), 0.05, -0.4 - long / 2)
				glow.Transparency = 0.72
			end
		end,
		Fade = function(share)
			for part in home do
				part.LocalTransparencyModifier = share
			end
		end,
		Hide = function()
			for part in home do
				part.CFrame = Pool.Away
			end
		end,
	}
end

return Door
