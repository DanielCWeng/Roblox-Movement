--[[
	Fx: ParticleEmitter and Trail state on a client. Only births are recorded while the game runs; where each
	particle is at the moment of a picture follows from its age (Fx.particles), so effects cost almost nothing until
	something is drawn.
]]

local roblox = require("@lune/roblox")

local ClassDb = require("./ClassDb")
local Instances = require("./Instances")
local Parts = require("./Parts")
local Types = require("./Types")

local Fx = {}

local F = Instances.Fields
local PROPS, PARENT, MACHINE, ZONE, DATA, INFO = F.props, F.parent, F.machine, F.zone, F.data, F.info
local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local MAX_PARTICLES = 1500 -- per emitter

function Fx.newState(): any
	return { emitters = {}, trails = {} }
end

for _, class in { "ParticleEmitter", "Trail" } do
	ClassDb.created(class, function(self)
		self[DATA] = { live = {}, debt = 0, points = {} }
	end)
	ClassDb.zone(class, function(self, zone)
		local machine = self[MACHINE]
		if machine.kind ~= "client" then
			return
		end
		local set = if class == "Trail" then machine.emitters.trails else machine.emitters.emitters
		set[self] = if zone ~= nil and zone[INFO].name == "Workspace" then true else nil
	end)
end

local NORMALS = {
	Top = CFrame.identity,
	Bottom = CFrame.Angles(math.pi, 0, 0),
	Front = CFrame.Angles(-math.pi / 2, 0, 0),
	Back = CFrame.Angles(math.pi / 2, 0, 0),
	Right = CFrame.Angles(0, 0, -math.pi / 2),
	Left = CFrame.Angles(0, 0, math.pi / 2),
}

local function source(emitter: any): (any, any, any)
	local parent = emitter[PARENT]
	if not parent then
		return nil, nil, nil
	elseif Instances.isA(parent, "BasePart") then
		return parent[PROPS].CFrame, parent[PROPS].Size, parent
	elseif parent[INFO].name == "Attachment" then
		return Parts.attachmentWorld(parent), nil, parent[PARENT]
	end
	return nil, nil, nil
end

-- A birth position inside the emitter's shape, and the outward direction for shapes that push outwards.
local function birthPlace(emitter: any, size: any, random: any): (any, any)
	if not size then
		return Vector3.zero, nil
	end
	local shape = emitter.Shape.Name
	local surface = emitter.ShapeStyle.Name == "Surface"
	if shape == "Sphere" then
		local d = random:NextUnitVector()
		local r = if surface then 1 else random:NextNumber() ^ (1 / 3)
		return d * r * size / 2, d
	elseif shape == "Cylinder" or shape == "Disc" then
		local a = random:NextNumber(0, math.pi * 2)
		local r = if surface then 1 else math.sqrt(random:NextNumber())
		local d = Vector3.new(math.cos(a), 0, math.sin(a))
		local y = if shape == "Disc" then 0 else random:NextNumber(-0.5, 0.5) * size.Y
		return Vector3.new(d.X * r * size.X / 2, y, d.Z * r * size.Z / 2), d
	end
	local p = Vector3.new(
		random:NextNumber(-0.5, 0.5) * size.X,
		random:NextNumber(-0.5, 0.5) * size.Y,
		random:NextNumber(-0.5, 0.5) * size.Z
	)
	return p, nil
end

function Fx.emit(emitter: any, count: number, early: number?)
	local machine = emitter[MACHINE]
	local frame, size, part = source(emitter)
	if not frame or not emitter[ZONE] then
		return
	end
	local random = machine.random
	local live = emitter[DATA].live
	local spread, speed, life = emitter.SpreadAngle, emitter.Speed, emitter.Lifetime
	local facing = NORMALS[emitter.EmissionDirection.Name]
	local inOut = emitter.ShapeInOut.Name
	for _ = 1, count do
		if #live >= MAX_PARTICLES then
			break
		end
		local place, outward = birthPlace(emitter, size, random)
		local tilt = CFrame.Angles(
			math.rad(random:NextNumber(-spread.X, spread.X)),
			0,
			math.rad(random:NextNumber(-spread.Y, spread.Y))
		)
		local direction = (facing * tilt):VectorToWorldSpace(Vector3.yAxis)
		if outward and emitter.Shape.Name ~= "Box" then
			direction = tilt:VectorToWorldSpace(if inOut == "Inward" then -outward else outward)
		end
		local pushed = random:NextNumber(speed.Min, speed.Max)
		local record = {
			born = machine.world.time - (early or 0),
			life = random:NextNumber(life.Min, life.Max),
			spin = random:NextNumber(emitter.Rotation.Min, emitter.Rotation.Max),
			spinSpeed = random:NextNumber(emitter.RotSpeed.Min, emitter.RotSpeed.Max),
			envelope = random:NextNumber(-1, 1),
		}
		if emitter.LockedToPart then
			record.locked = true
			record.place, record.velocity = place, direction * pushed
		else
			record.place = frame:PointToWorldSpace(place)
			record.velocity = frame:VectorToWorldSpace(direction) * pushed
			local inherit = emitter.VelocityInheritance
			if inherit ~= 0 and part then
				record.velocity += part.AssemblyLinearVelocity * inherit
			end
		end
		table.insert(live, record)
	end
end

ClassDb.methods("ParticleEmitter", {
	Emit = function(self, count)
		if self[MACHINE].kind == "client" then
			Fx.emit(self, count or 16)
		end
	end,
	Clear = function(self)
		self[DATA].live = {}
	end,
	FastForward = function(self, frames)
		Fx.emit(self, math.floor(self.Rate * frames / 60), 0)
	end,
})
ClassDb.methods("Trail", {
	Clear = function(self)
		self[DATA].points = {}
	end,
})

function Fx.step(machine: any, dt: number)
	local now = machine.world.time
	for emitter in machine.emitters.emitters do
		local data = emitter[DATA]
		local kept = {}
		local rate = math.max(emitter.TimeScale, 0.001)
		for _, p in data.live do
			if (now - p.born) * rate < p.life then
				table.insert(kept, p)
			end
		end
		data.live = kept
		if emitter.Enabled and emitter.Rate > 0 then
			data.debt += emitter.Rate * dt * rate
			local whole = math.floor(data.debt)
			if whole > 0 then
				data.debt -= whole
				Fx.emit(emitter, whole)
			end
		end
	end
	for trail in machine.emitters.trails do
		local points = trail[DATA].points
		while points[1] and now - points[1].t > trail.Lifetime do
			table.remove(points, 1)
		end
		local a0, a1 = trail.Attachment0, trail.Attachment1
		if trail.Enabled and a0 and a1 and a0[ZONE] and a1[ZONE] then
			local p0, p1 = Parts.attachmentWorld(a0).Position, Parts.attachmentWorld(a1).Position
			local last = points[#points]
			if not last or ((p0 + p1) / 2 - (last.a + last.b) / 2).Magnitude >= trail.MinLength then
				table.insert(points, { t = now, a = p0, b = p1 })
			end
		elseif #points > 0 and not points[#points].gap then
			table.insert(points, { t = now, a = points[#points].a, b = points[#points].b, gap = true })
		end
	end
end

-- Where every living particle of an emitter is now, with its look.
function Fx.particles(emitter: any): { any }
	local now = emitter[MACHINE].world.time
	local out = {}
	local frame = source(emitter)
	local rate = math.max(emitter.TimeScale, 0.001)
	local drag, pull = emitter.Drag, emitter.Acceleration
	for _, p in emitter[DATA].live do
		local age = (now - p.born) * rate
		if age >= 0 and age < p.life then
			-- Drag halves the speed every 1/Drag seconds.
			local travelled = if math.abs(drag) > 1e-3 then (1 - 2 ^ (-drag * age)) / (drag * 0.6931) else age
			local velocity = p.velocity * (if math.abs(drag) > 1e-3 then 2 ^ (-drag * age) else 1) + pull * age
			local place = p.place + p.velocity * travelled + pull * (age * age / 2)
			if p.locked and frame then
				place, velocity = frame:PointToWorldSpace(place), frame:VectorToWorldSpace(velocity)
			end
			local t = age / p.life
			local size = Types.sampleNumber(emitter.Size, t)
			for _, k in emitter.Size.Keypoints do
				if k.Envelope > 0 then
					size += k.Envelope * p.envelope * 0.5
					break
				end
			end
			table.insert(out, {
				position = place,
				velocity = velocity,
				size = math.max(0, size),
				alpha = 1 - math.clamp(Types.sampleNumber(emitter.Transparency, t), 0, 1),
				color = Types.sampleColor(emitter.Color, t),
				rotation = p.spin + p.spinSpeed * age,
				squash = Types.sampleNumber(emitter.Squash, t),
				t = t,
			})
		end
	end
	return out
end

return Fx
