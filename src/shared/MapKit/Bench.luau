--!strict
--[[
	Bench: where the map's parts are made. Every builder gets one and works in its own coordinates:
	x right, y up, z towards the viewer, the origin in the middle of its floor. Sizes in studs, turns in degrees.

		local bench = Bench.new(folder, CFrame.new(0, 0, -96))
		bench:stand(6, 18, 26, 10, 0, 0, "Walnut")        -- a block, 6 wide, standing at (10, 0, 0)
		bench:disc(4, 1, CFrame.new(0, 3, 0), "Brass", { Drawn = true })

	Whatever is "Drawn" is only looked at: nobody bumps into it, no shot stops at it. Everything else is solid.

	What is solid catches bodies. So trims, frames, rails and whatever else sticks out less than a fighter is wide are drawn,
	and the thing they sit on is one smooth block behind them (docs/v3/MAP.md, section 11).
]]

local CollectionService = game:GetService("CollectionService")

local Paint = require("./Paint")

export type Options = {
	Drawn: boolean?, -- no collision, no queries
	Hidden: boolean?, -- solid, but nobody sees it
	Material: Enum.Material?,
	Transparency: number?,
	Reflectance: number?,
	Shadow: boolean?, -- default: solid things from 2 studs up
	Vary: boolean?, -- a little lighter or darker than its neighbours
	Name: string?,
}

export type Break = {
	Id: string,
	Strength: number, -- 1: skills and thrown bodies, 2: awakened skills and domains
	Flimsy: boolean?, -- a dash goes through it, and an M1 breaks it
	Look: string?, -- "Wood", "Paper", "Glass", "Felt", "Stone", "Dominoes": pieces and sound on the client
	Alone: boolean?, -- breaks only for whoever calls Breaks.smash with its name
}

-- What is made on a brittle bench can be broken where it is hit (server/World/Walls): solid parts in panels, each on its
-- own; what is only drawn goes with the panel it hangs on.
export type Brittle = {
	Look: string, -- "Wood", "Paper", "Stone", "Glass", "Metal": pieces and sound on the client
	Strength: number?, -- default: Config.Place.Walls.Strength
	Section: string?, -- one of Config.Place.Sections: the part of a house that comes down as a whole
	Role: string?, -- in it: "Support" or "Load"
	Backed: boolean?, -- something firm stands right behind it: it breaks, but nobody gets through
}

export type Bench = {
	Folder: Instance,
	Origin: CFrame,
	Random: Random,
	Shown: boolean?, -- everything made on it is Drawn
	at: (Bench, x: number, y: number, z: number, turn: number?) -> Bench,
	on: (Bench, CFrame) -> Bench,
	model: (Bench, name: string) -> Bench,
	shown: (Bench) -> Bench,
	breakable: (Bench, Break) -> Bench,
	brittle: (Bench, Brittle) -> Bench,
	block: (Bench, size: Vector3, at: CFrame, paint: string, options: Options?) -> Part,
	stand: (
		Bench,
		width: number,
		height: number,
		depth: number,
		x: number,
		y: number,
		z: number,
		paint: string,
		options: Options?
	) -> Part,
	slab: (
		Bench,
		width: number,
		depth: number,
		x: number,
		z: number,
		top: number,
		paint: string,
		options: Options?
	) -> Part,
	disc: (Bench, width: number, height: number, at: CFrame, paint: string, options: Options?) -> Part,
	rod: (Bench, width: number, from: Vector3, to: Vector3, paint: string, options: Options?) -> Part,
	ball: (Bench, width: number, at: CFrame, paint: string, options: Options?) -> Part,
	wedge: (Bench, size: Vector3, at: CFrame, paint: string, options: Options?) -> WedgePart,
	corner: (Bench, size: Vector3, at: CFrame, paint: string, options: Options?) -> CornerWedgePart,
	world: (Bench, CFrame) -> CFrame,
}

local SHADOW_FROM = 2 -- studs
local SLAB_THICK = 0.6

local Bench = {}
Bench.__index = Bench

local function make(folder: Instance, origin: CFrame, random: Random, shown: boolean?): Bench
	local made = { Folder = folder, Origin = origin, Random = random, Shown = shown }
	return (setmetatable(made, Bench) :: any) :: Bench
end

function Bench.new(folder: Instance, origin: CFrame, seed: number): Bench
	return make(folder, origin, Random.new(seed))
end

-- The same bench moved to another place, turned to the left by so many degrees.
function Bench.at(self: any, x: number, y: number, z: number, turn: number?): Bench
	local origin = self.Origin * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(turn or 0), 0)
	return make(self.Folder, origin, self.Random, self.Shown)
end

function Bench.on(self: any, at: CFrame): Bench
	return make(self.Folder, self.Origin * at, self.Random, self.Shown)
end

-- The same bench for things that are only looked at.
function Bench.shown(self: any): Bench
	return make(self.Folder, self.Origin, self.Random, true)
end

-- What is made on it goes into a model of its own.
function Bench.model(self: any, name: string): Bench
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = self.Origin
	model.Parent = self.Folder
	return make(model, self.Origin, self.Random, self.Shown)
end

function Bench.breakable(self: any, plan: Break): Bench
	local bench = self:model(plan.Id)
	local model = bench.Folder
	model:SetAttribute("Strength", plan.Strength)
	model:SetAttribute("Look", plan.Look or "Wood")
	model:SetAttribute("Flimsy", plan.Flimsy == true)
	model:SetAttribute("Alone", plan.Alone == true)
	CollectionService:AddTag(model, "Breakable")
	return bench
end

function Bench.brittle(self: any, plan: Brittle): Bench
	local bench = self:model("Brittle")
	local model = bench.Folder
	model:SetAttribute("Look", plan.Look)
	model:SetAttribute("Strength", plan.Strength)
	model:SetAttribute("Section", plan.Section)
	model:SetAttribute("Role", plan.Role)
	model:SetAttribute("Backed", plan.Backed)
	CollectionService:AddTag(model, "Brittle")
	return bench
end

function Bench.world(self: any, at: CFrame): CFrame
	return self.Origin * at
end

local function finish(self: any, part: any, size: Vector3, at: CFrame, paint: string, options: Options?)
	local o: Options = options or {}
	local material = o.Material or Paint.material(paint)
	local color = Paint.color(paint)
	part.Name = o.Name or paint
	part.Anchored = true
	part.Size = size
	part.CFrame = self.Origin * at
	part.Color = if o.Vary then Paint.vary(color, self.Random:NextNumber(-1, 1)) else color
	part.Material = material
	part.Reflectance = o.Reflectance or Paint.shine(paint, material)
	part.Transparency = if o.Hidden then 1 else o.Transparency or 0
	local drawn = o.Drawn == true or self.Shown == true
	part.CanCollide = not drawn
	part.CanQuery = not drawn
	part.CanTouch = false
	part.CastShadow = if o.Hidden
		then false
		elseif o.Shadow ~= nil then o.Shadow
		else math.max(size.X, size.Y, size.Z) >= SHADOW_FROM and size.Y >= 0.5
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = self.Folder
	return part
end

local function part(shape: Enum.PartType): Part
	local made = Instance.new("Part")
	made.Shape = shape
	return made
end

-- at: the middle.
function Bench.block(self: any, size: Vector3, at: CFrame, paint: string, options: Options?): Part
	return finish(self, part(Enum.PartType.Block), size, at, paint, options)
end

-- x, y, z: the middle of its underside.
function Bench.stand(
	self: any,
	width: number,
	height: number,
	depth: number,
	x: number,
	y: number,
	z: number,
	paint: string,
	options: Options?
): Part
	return self:block(Vector3.new(width, height, depth), CFrame.new(x, y + height / 2, z), paint, options)
end

-- A piece of floor; top is where the feet are.
function Bench.slab(
	self: any,
	width: number,
	depth: number,
	x: number,
	z: number,
	top: number,
	paint: string,
	options: Options?
): Part
	return self:block(
		Vector3.new(width, SLAB_THICK, depth),
		CFrame.new(x, top - SLAB_THICK / 2, z),
		paint,
		options or { Shadow = false }
	)
end

-- An upright cylinder; at is its middle. Roblox lays cylinders along x.
function Bench.disc(self: any, width: number, height: number, at: CFrame, paint: string, options: Options?): Part
	return finish(
		self,
		part(Enum.PartType.Cylinder),
		Vector3.new(height, width, width),
		at * CFrame.Angles(0, 0, math.pi / 2),
		paint,
		options
	)
end

-- A round stick from one point to another.
function Bench.rod(self: any, width: number, from: Vector3, to: Vector3, paint: string, options: Options?): Part
	local way = to - from
	local up = if math.abs(way.Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	return finish(
		self,
		part(Enum.PartType.Cylinder),
		Vector3.new(way.Magnitude, width, width),
		CFrame.lookAlong((from + to) / 2, way.Unit, up) * CFrame.Angles(0, math.pi / 2, 0),
		paint,
		options
	)
end

function Bench.ball(self: any, width: number, at: CFrame, paint: string, options: Options?): Part
	return finish(self, part(Enum.PartType.Ball), Vector3.one * width, at, paint, options)
end

-- Its high edge is at the back (+z), the slope looks to the front.
function Bench.wedge(self: any, size: Vector3, at: CFrame, paint: string, options: Options?): WedgePart
	return finish(self, Instance.new("WedgePart"), size, at, paint, options)
end

function Bench.corner(self: any, size: Vector3, at: CFrame, paint: string, options: Options?): CornerWedgePart
	return finish(self, Instance.new("CornerWedgePart"), size, at, paint, options)
end

return Bench
