--!strict
--[[
	House: what every plain house of the town is made of: four brittle walls, a flat lid one can fight on with a way up to it,
	and inside either one great empty room with wide doorways or nothing at all. The front looks to +z. What makes it a radio or a biscuit tin is hung on it by its own file
	(server/World/Districts/Houses).
]]

local Bench = require("./Bench")
local Cut = require("./Cut")
local Paint = require("./Paint")
local Signs = require("./Signs")

type Bench = Bench.Bench

export type Side = "Front" | "Back" | "Left" | "Right" -- as seen by somebody who looks at the front; Left is -x
export type Door = { Side: Side, At: number?, Wide: number?, High: number?, Y: number? } -- Y: of its sill, on an upper floor
export type Plan = {
	Wide: number,
	Deep: number,
	High: number, -- to the top of the lid
	Paint: string,
	Lid: string?, -- its paint; default: that of the walls
	Look: string?, -- Bench.Brittle; default "Wood"
	Material: Enum.Material?,
	Doors: { Door },
	Eaves: number?, -- how far the lid stands out
	Floor: string?, -- paint
	Hatch: boolean?, -- the middle of the lid is open: light, and a way in
	Floors: { number }?, -- upper ones, with a hole in the middle: how high their feet are
}

local WALL, LID = 1.2, 1
local LONGEST = 28 -- studs of one piece of wall or lid: what is longer would break into panels as large as doors
local DOOR_WIDE, DOOR_HIGH = 24, 16 -- a fight goes through without noticing
local HOLE = 26 -- in lids and upper floors
local LANDING = 10
local PULL = 8 -- studs: what one climbs in one go (Feel.Vault)

local PLAIN: Bench.Options = { Material = Enum.Material.SmoothPlastic } -- no grain under the feet of a fight

local House = { Wall = WALL }

-- One wall that looks to +z, from -long / 2 to long / 2, open where its doors are. Doors don't lie one above the other.
local function wall(bench: Bench, long: number, high: number, paint: string, doors: { Door }, options: Bench.Options)
	table.sort(doors, function(a, b)
		return (a.At or 0) < (b.At or 0)
	end)
	local function solid(from: number, to: number, y: number, top: number)
		if top - y < 0.1 then
			return
		end
		Cut.even(from, to, LONGEST, function(x, wide)
			Cut.even(y, top, LONGEST, function(middle, tall)
				bench:stand(wide, tall, WALL, x, middle - tall / 2, -WALL / 2, paint, options)
			end)
		end)
	end
	local from = -long / 2
	for _, door in doors do
		local middle, half, sill = door.At or 0, (door.Wide or DOOR_WIDE) / 2, door.Y or 0
		solid(from, middle - half, 0, high)
		solid(middle - half, middle + half, 0, sill)
		solid(middle - half, middle + half, sill + (door.High or DOOR_HIGH), high)
		from = middle + half
	end
	solid(from, long / 2, 0, high)
end

-- A lid or an upper floor, in pieces; hole: the one in the middle is left out.
local function deck(
	bench: Bench,
	wide: number,
	deep: number,
	y: number,
	paint: string,
	hole: boolean,
	options: Bench.Options
)
	local whole = { -wide / 2, -deep / 2, wide / 2, deep / 2 }
	local holes: { Cut.Box } = {}
	if hole then
		table.insert(holes, { -HOLE / 2, -HOLE / 2, HOLE / 2, HOLE / 2 })
	end
	for _, box in Cut.without(whole, holes) do
		Cut.even(box[1], box[3], LONGEST, function(x, w)
			Cut.even(box[2], box[4], LONGEST, function(z, d)
				bench:stand(w, LID, d, x, y - LID, z, paint, options)
			end)
		end)
	end
end

local function walls(bench: Bench, plan: Plan)
	for turn, side in { "Front", "Right", "Back", "Left" } :: { Side } do
		local along = turn % 2 == 1
		local out = if along then plan.Deep / 2 else plan.Wide / 2
		local long = if along then plan.Wide else plan.Deep - WALL * 2
		local doors = {}
		for _, door in plan.Doors do
			if door.Side == side then
				table.insert(doors, door)
			end
		end
		local own = bench:on(CFrame.Angles(0, math.rad((turn - 1) * 90), 0) * CFrame.new(0, 0, out))
		wall(own, long, plan.High - LID, plan.Paint, doors, { Material = plan.Material })
	end
end

local function lid(bench: Bench, plan: Plan)
	local more = (plan.Eaves or 0.6) * 2
	local options = { Material = plan.Material }
	deck(bench, plan.Wide + more, plan.Deep + more, plan.High, plan.Lid or plan.Paint, plan.Hatch == true, options)
end

-- A house one runs through. Returns the benches of its walls and of its lid: what is drawn on those breaks together with them.
function House.shell(bench: Bench, plan: Plan): (Bench, Bench)
	local look = plan.Look or "Wood"
	local sides, top = bench:brittle({ Look = look }), bench:brittle({ Look = look })
	walls(sides, plan)
	lid(top, plan)
	local floors: { number } = plan.Floors or {}
	for _, y in floors do
		deck(top, plan.Wide - WALL * 2, plan.Deep - WALL * 2, y, plan.Floor or "Street-", true, PLAIN)
	end
	-- Two lamps under each ceiling. They only glow; the clients hang real light on the near ones (client/World/Lamplight).
	for _, y in { plan.High, table.unpack(floors) } do
		for side = -1, 1, 2 do
			local lamp = top:stand(3, 0.4, 12, side * plan.Wide / 3.4, y - LID - 0.4, 0, "Lamp", {
				Drawn = true,
				Shadow = false,
				Material = Enum.Material.Neon,
			})
			lamp:AddTag("RoomLamp")
		end
	end
	Cut.even(-plan.Wide / 2, plan.Wide / 2, 40, function(x, wide)
		bench:slab(wide, plan.Deep, x, 0, 0.02, plan.Floor or "Street", {
			Shadow = false,
			Material = Enum.Material.SmoothPlastic,
		})
	end)
	return sides, top
end

-- A house without a room: what it is made of breaks off, but nobody gets through.
function House.solid(bench: Bench, plan: Plan): (Bench, Bench)
	local look = plan.Look or "Wood"
	local sides, top = bench:brittle({ Look = look, Backed = true }), bench:brittle({ Look = look, Backed = true })
	walls(sides, plan)
	lid(top, plan)
	local inner = WALL * 2 + 0.04
	bench:stand(plan.Wide - inner, plan.High - LID - 0.02, plan.Deep - inner, 0, 0, 0, Paint.darker(plan.Paint), {
		Material = plan.Material,
		Shadow = false,
	})
	return sides, top
end

-- A slope up to a roof, along x from the left to the right, with a flat piece at its upper end. The bench stands in its middle.
function House.ramp(bench: Bench, long: number, high: number, deep: number, paint: string, top: string)
	local run = long - LANDING
	bench:at(-LANDING / 2, high / 2, 0, 90):wedge(Vector3.new(deep, high, run), CFrame.new(0, 0, 0), paint, PLAIN)
	bench:stand(LANDING, high, deep, (long - LANDING) / 2, 0, 0, paint, PLAIN)
	local slope = math.atan2(high, run)
	for side = -1, 1, 2 do -- so that one sees from afar that it is a way
		bench:block(
			Vector3.new(run / math.cos(slope), 0.2, 0.7),
			CFrame.new(-LANDING / 2, high / 2, side * (deep / 2 - 0.35)) * CFrame.Angles(0, 0, slope),
			top,
			{ Drawn = true, Shadow = false }
		)
	end
end

-- Where a slope would be too steep: boxes along x, each one pull higher than the last, up to one pull under the roof.
function House.stairs(bench: Bench, long: number, high: number, deep: number, paints: { string }, top: string)
	local count = math.ceil(high / PULL) - 1
	local wide = long / count
	for i = 1, count do
		local y = i * PULL
		House.step(bench, (i - 0.5) * wide - long / 2, 0, wide, y, deep, paints[(i - 1) % #paints + 1], top)
	end
end

-- One box to climb.
function House.step(
	bench: Bench,
	x: number,
	z: number,
	wide: number,
	high: number,
	deep: number,
	paint: string,
	top: string
)
	bench:stand(wide, high - 0.8, deep, x, 0, z, paint, PLAIN)
	bench:stand(wide, 0.8, deep, x, high - 0.8, z, top, { Shadow = false, Material = PLAIN.Material })
end

export type Label = { Paper: string?, Text: Signs.Text? }

-- A label on something that looks to +z. y: its lower edge; z: the face it sticks on.
function House.label(
	bench: Bench,
	wide: number,
	high: number,
	x: number,
	y: number,
	z: number,
	words: string,
	l: Label?
)
	local plate = bench:stand(
		wide,
		high,
		0.3,
		x,
		y,
		z + 0.1,
		if l and l.Paper then l.Paper else "Ivory",
		{ Drawn = true, Shadow = false }
	)
	Signs.write(plate, Enum.NormalId.Back, words, if l then l.Text else nil)
	return plate
end

-- A strip around all four sides, as tins and boxes have it.
function House.band(bench: Bench, plan: Plan, y: number, high: number, paint: string)
	local drawn: Bench.Options = { Drawn = true, Shadow = false }
	for side = -1, 1, 2 do
		bench:stand(plan.Wide + 0.4, high, 0.3, 0, y, side * (plan.Deep / 2 + 0.05), paint, drawn)
		bench:stand(0.3, high, plan.Deep, side * (plan.Wide / 2 + 0.05), y, 0, paint, drawn)
	end
end

return House
