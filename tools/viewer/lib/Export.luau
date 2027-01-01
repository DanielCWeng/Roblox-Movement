--[[
	Export: what a client's camera sees at this moment, written down for the renderer: solids, decals, lights,
	particles, beams, trails, highlights, name tags, billboards, surface and screen GUIs, sky and post effects.
]]

local roblox = require("@lune/roblox")

local EngineControls = require("./EngineControls")
local ExportGui = require("./ExportGui")
local Fx = require("./Fx")
local Gui = require("./Gui")
local Instances = require("./Instances")
local Meshes = require("./Meshes")
local Navigation = require("./Navigation")
local Numbers = require("./Numbers")
local Parts = require("./Parts")
local Types = require("./Types")

local Export = {}

local F = Instances.Fields
local PROPS, CHILDREN, PARENT, INFO, ZONE, DATA = F.props, F.children, F.parent, F.info, F.zone, F.data
local Vector3, CFrame, Color3 = roblox.Vector3, roblox.CFrame, roblox.Color3
local round, vector, color, frameOf = Numbers.round, Numbers.vector, Numbers.color, Numbers.frame
local eachDescendant, isA = Instances.eachDescendant, Instances.isA

local MAX_SCREEN = 2048 -- longest side of a SurfaceGui canvas
local FACES = { Right = 0, Left = 1, Top = 2, Bottom = 3, Back = 4, Front = 5 }
local FACE_DIRECTION = {
	Right = Vector3.xAxis,
	Left = -Vector3.xAxis,
	Top = Vector3.yAxis,
	Bottom = -Vector3.yAxis,
	Back = Vector3.zAxis,
	Front = -Vector3.zAxis,
}
local BODY = { UpperTorso = true, LowerTorso = true }
for _, side in { "Left", "Right" } do
	for _, piece in { "UpperArm", "LowerArm", "Hand", "UpperLeg", "LowerLeg", "Foot" } do
		BODY[side .. piece] = true
	end
end
local MESH_SHAPES = {
	Brick = "Box",
	Head = "Head",
	Torso = "RoundedBox",
	Sphere = "Ellipsoid",
	Cylinder = "Cylinder",
	Wedge = "Wedge",
	CornerWedge = "CornerWedge",
}

------------------------------------------------------------------------------------------------
-- Solids
------------------------------------------------------------------------------------------------

-- The shape the renderer should draw for a part: name, size, frame.
local function solidShape(world: any, part: any): (string, any, any)
	local size, cf = part[PROPS].Size, part[PROPS].CFrame
	for _, m in part[CHILDREN] do
		if m[INFO].isA.DataModelMesh then
			local scale, offset = m.Scale, m.Offset
			local class = m[INFO].name
			local shape = "Box"
			if class == "CylinderMesh" then
				-- The old cylinder mesh stands upright.
				return "Cylinder",
					Vector3.new(size.Y * scale.Y, size.X * scale.X, size.Z * scale.Z),
					cf * CFrame.new(offset) * CFrame.Angles(0, 0, math.pi / 2)
			elseif class == "SpecialMesh" then
				local kind = m.MeshType.Name
				if MESH_SHAPES[kind] then
					shape = MESH_SHAPES[kind]
				else
					world:unmodelled(`SpecialMesh of type {kind} ({m.MeshId}): drawn as a box`)
				end
				if kind == "Sphere" or kind == "Head" then
					-- The head mesh is drawn 1.25 times the part.
					local grow = if kind == "Head" then 1.25 else 1
					return shape,
						Vector3.new(size.X * scale.X, size.Y * scale.Y, size.Z * scale.Z) * grow,
						cf * CFrame.new(offset)
				end
			end
			return shape, Vector3.new(size.X * scale.X, size.Y * scale.Y, size.Z * scale.Z), cf * CFrame.new(offset)
		end
	end
	local class = part[INFO].name
	if class == "MeshPart" then
		if part.Name == "Head" then
			return "Head", size, cf
		elseif BODY[part.Name] then
			return "RoundedBox", size, cf
		end
		if Meshes.shape(part.MeshId) then
			return "Mesh", size, cf
		end
		world:unmodelled(`MeshPart {part.Name} ({part.MeshId}): drawn as a box`)
		return "Box", size, cf
	elseif isA(part, "UnionOperation") or class == "PartOperation" then
		world:unmodelled("unions: drawn as boxes")
		return "Box", size, cf
	elseif class == "CornerWedgePart" then
		return "CornerWedge", size, cf
	end
	local shape = Parts.shapeOf(part)
	if shape == "Ball" then
		local d = math.min(size.X, size.Y, size.Z)
		return "Ball", Vector3.new(d, d, d), cf
	elseif shape == "Cylinder" then
		local d = math.min(size.Y, size.Z)
		return "Cylinder", Vector3.new(size.X, d, d), cf
	elseif shape == "Wedge" or shape == "CornerWedge" then
		return shape, size, cf
	end
	return "Box", size, cf
end

local function solid(world: any, part: any): any
	local shape, size, cf = solidShape(world, part)
	return { s = shape, z = vector(size), f = frameOf(cf) }
end

local function partEntry(state: any, part: any): any
	local hidden = 1 - (1 - part.Transparency) * (1 - (part[PROPS].LocalTransparencyModifier or 0))
	local decals
	for _, c in part[CHILDREN] do
		local class = c[INFO].name
		if
			(class == "Decal" or class == "Texture")
			and c.Transparency < 1
			and c.Texture ~= ""
			and not (hidden >= 1 and c.Name == "face")
		then
			state.picture(c.Texture)
			decals = decals or {}
			table.insert(decals, {
				face = FACES[c.Face.Name],
				img = c.Texture,
				c = color(c.Color3),
				a = round((1 - c.Transparency) * (1 - (part[PROPS].LocalTransparencyModifier or 0))),
				tile = if class == "Texture"
					then { c.StudsPerTileU, c.StudsPerTileV, c.OffsetStudsU, c.OffsetStudsV }
					else nil,
			})
		end
	end
	for _, layer in state.surfaces[part] or {} do
		local w, h = Gui.surfaceSize(layer)
		local longest = math.max(w, h)
		if longest >= 1 then
			local shrink = math.min(1, MAX_SCREEN / longest)
			local ops = {}
			-- Laid out at full size; the picture is only made smaller when the canvas is huge.
			ExportGui.layer({ ops = ops, viewport = state.viewport, image = state.picture }, layer, 0, 0, w, h)
			if shrink < 1 then
				state.world:unmodelled(
					`SurfaceGui {layer.Name}: canvas {math.round(w)}x{math.round(h)} is cut off at {MAX_SCREEN}`
				)
			end
			table.insert(
				state.out.screens,
				{ w = math.min(MAX_SCREEN, math.round(w)), h = math.min(MAX_SCREEN, math.round(h)), ops = ops }
			)
			decals = decals or {}
			table.insert(
				decals,
				{ face = FACES[layer.Face.Name], screen = #state.out.screens - 1, lit = layer.LightInfluence }
			)
		end
	end
	if hidden >= 0.99 and not decals then
		return nil
	end
	local entry = solid(state.world, part)
	if entry.s == "Mesh" then
		entry.mesh = part.MeshId
		state.mesh(part.MeshId)
	end
	entry.m, entry.c, entry.t = part.Material.Name, color(part.Color), round(math.clamp(hidden, 0, 1))
	entry.r = if part.Reflectance > 0 then round(part.Reflectance) else nil
	entry.cs = if part.CastShadow then nil else false
	entry.decals = decals
	return entry
end

------------------------------------------------------------------------------------------------
-- Lights and effects
------------------------------------------------------------------------------------------------

local function light(state: any, item: any)
	if not item.Enabled or item.Brightness <= 0 then
		return
	end
	local parent = item[PARENT]
	local frame, size = nil, Vector3.zero
	if parent[INFO].name == "Attachment" then
		frame = Parts.attachmentWorld(parent)
	elseif isA(parent, "BasePart") then
		frame, size = parent[PROPS].CFrame, parent[PROPS].Size
	else
		return
	end
	local class = item[INFO].name
	local entry: any = {
		k = if class == "PointLight" then 0 else 1,
		c = color(item.Color),
		r = item.Range,
		b = item.Brightness,
		sh = item.Shadows,
		p = vector(frame.Position),
	}
	if class ~= "PointLight" then
		local direction = FACE_DIRECTION[item.Face.Name]
		entry.d = vector(frame:VectorToWorldSpace(direction))
		entry.p = vector(frame * (direction * size / 2))
		entry.a = item.Angle
	end
	table.insert(state.out.lights, entry)
end

local function quad(
	state: any,
	corners: { any },
	uv: { number },
	c0: any,
	c1: any,
	a0: number,
	a1: number,
	image: string,
	source: any
)
	if a0 <= 0.002 and a1 <= 0.002 then
		return
	end
	local p = {}
	for i, v in corners do
		p[i * 3 - 2], p[i * 3 - 1], p[i * 3] = round(v.X), round(v.Y), round(v.Z)
	end
	local strength = source.Brightness
	table.insert(state.out.quads, {
		p = p,
		uv = uv,
		a = { round(a0), round(a1) },
		c = {
			round(c0.R * strength),
			round(c0.G * strength),
			round(c0.B * strength),
			round(c1.R * strength),
			round(c1.G * strength),
			round(c1.B * strength),
		},
		img = if image ~= "" then image else nil,
		e = round(source.LightEmission),
		inf = round(source.LightInfluence),
		z = if source[INFO].members.ZOffset then round(source.ZOffset) else 0,
	})
end

local function particles(state: any, emitter: any)
	local image = emitter.Texture
	state.picture(image)
	local camera = state.camera
	local right, up, look = camera.RightVector, camera.UpVector, camera.LookVector
	local orientation = emitter.Orientation.Name
	local layout = emitter.FlipbookLayout.Name
	local grid = if layout == "Grid2x2" then 2 elseif layout == "Grid4x4" then 4 elseif layout == "Grid8x8" then 8 else 1
	for i, p in Fx.particles(emitter) do
		if p.size > 0.001 and p.alpha > 0.002 then
			local x, y = right, up
			if orientation == "FacingCameraWorldUp" then
				y = Vector3.yAxis
				x = look:Cross(y).Unit
			elseif
				(orientation == "VelocityParallel" or orientation == "VelocityPerpendicular")
				and p.velocity.Magnitude > 1e-3
			then
				local v = p.velocity.Unit
				if orientation == "VelocityParallel" then
					y = v
					local side = (p.position - camera.Position):Cross(v)
					x = if side.Magnitude > 1e-4 then side.Unit else right
				else
					x = (if math.abs(v.Y) < 0.95 then v:Cross(Vector3.yAxis) else v:Cross(Vector3.xAxis)).Unit
					y = x:Cross(v).Unit
				end
			end
			local a = math.rad(p.rotation)
			local c, s = math.cos(a), math.sin(a)
			local half = p.size / 2
			local wide, tall = half * 2 ^ -p.squash, half * 2 ^ p.squash
			local ax, ay = (x * c + y * s) * wide, (y * c - x * s) * tall
			local u0, v0, u1, v1 = 0, 0, 1, 1
			if grid > 1 then
				local count = grid * grid
				local cell = if emitter.FlipbookMode.Name == "OneShot"
					then math.min(count - 1, math.floor(p.t * count))
					else (math.floor(state.time * emitter.FlipbookFramerate.Min) + i) % count
				u0, v0 = (cell % grid) / grid, (cell // grid) / grid
				u1, v1 = u0 + 1 / grid, v0 + 1 / grid
			end
			local m = p.position
			quad(
				state,
				{ m - ax + ay, m + ax + ay, m + ax - ay, m - ax - ay },
				{ u0, v0, u1, v0, u1, v1, u0, v1 },
				p.color,
				p.color,
				p.alpha,
				p.alpha,
				image,
				emitter
			)
		end
	end
end

-- A strip of quads along a line of points. Each point: { position, side (half-width vector), t (0..1), length so far }.
local function ribbon(state: any, points: { any }, source: any, offset: number)
	local image = source.Texture
	state.picture(image)
	local mode, repeatEvery = source.TextureMode.Name, math.max(source.TextureLength, 1e-3)
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		local ua, ub
		if mode == "Stretch" then
			ua, ub = a.t / repeatEvery, b.t / repeatEvery
		else
			ua, ub = a.length / repeatEvery, b.length / repeatEvery
		end
		ua, ub = ua + offset, ub + offset
		local whole = math.floor(math.min(ua, ub))
		ua, ub = ua - whole, ub - whole
		local ca, cb = Types.sampleColor(source.Color, a.t), Types.sampleColor(source.Color, b.t)
		local ta, tb =
			1 - Types.sampleNumber(source.Transparency, a.t), 1 - Types.sampleNumber(source.Transparency, b.t)
		quad(
			state,
			{ a.position + a.side, a.position - a.side, b.position - b.side, b.position + b.side },
			{ ua, 0, ua, 1, ub, 1, ub, 0 },
			ca,
			cb,
			ta,
			tb,
			image,
			source
		)
	end
end

local function facing(state: any, position: any, direction: any): any
	local side = (position - state.camera.Position):Cross(direction)
	return if side.Magnitude > 1e-4 then side.Unit else state.camera.RightVector
end

local function beam(state: any, item: any)
	local a0, a1 = item.Attachment0, item.Attachment1
	if not item.Enabled or not a0 or not a1 or not a0[ZONE] or not a1[ZONE] then
		return
	end
	local f0, f1 = Parts.attachmentWorld(a0), Parts.attachmentWorld(a1)
	local p0, p3 = f0.Position, f1.Position
	local p1, p2 = p0 + f0.RightVector * item.CurveSize0, p3 - f1.RightVector * item.CurveSize1
	local points, length, last = {}, 0, p0
	local count = math.max(1, item.Segments)
	for i = 0, count do
		local t = i / count
		local s = 1 - t
		local position = p0 * (s * s * s) + p1 * (3 * s * s * t) + p2 * (3 * s * t * t) + p3 * (t * t * t)
		local direction = (p1 - p0) * (3 * s * s) + (p2 - p1) * (6 * s * t) + (p3 - p2) * (3 * t * t)
		if direction.Magnitude < 1e-5 then
			direction = p3 - p0
		end
		length += (position - last).Magnitude
		last = position
		local side
		if item.FaceCamera then
			side = facing(state, position, direction)
		else
			-- The flat side follows the attachments' own up direction.
			local up = f0.UpVector:Lerp(f1.UpVector, t)
			side = if up.Magnitude > 1e-4 then up.Unit else f0.UpVector
		end
		table.insert(points, {
			position = position,
			side = side * ((item.Width0 + (item.Width1 - item.Width0) * t) / 2),
			t = t,
			length = length,
		})
	end
	ribbon(state, points, item, -(state.time * item.TextureSpeed) % 1)
end

local function trail(state: any, item: any)
	local live = item[DATA].points
	local life = math.max(item.Lifetime, 1e-3)
	local group, length, last = {}, 0, nil
	local function flush()
		if #group > 1 then
			ribbon(state, group, item, 0)
		end
		group = {}
	end
	local list = table.clone(live)
	local a0, a1 = item.Attachment0, item.Attachment1
	if item.Enabled and a0 and a1 and a0[ZONE] and a1[ZONE] and #list > 0 then
		-- The newest piece reaches all the way to the attachments.
		table.insert(
			list,
			{ t = state.time, a = Parts.attachmentWorld(a0).Position, b = Parts.attachmentWorld(a1).Position }
		)
	end
	for i = #list, 1, -1 do
		local p = list[i]
		local middle = (p.a + p.b) / 2
		if last then
			length += (middle - last).Magnitude
		end
		last = middle
		local t = math.clamp((state.time - p.t) / life, 0, 1)
		local side = (p.a - p.b) / 2 * Types.sampleNumber(item.WidthScale, t)
		if item.FaceCamera then
			local nextPoint = list[math.max(1, i - 1)]
			local direction = middle - (nextPoint.a + nextPoint.b) / 2
			if direction.Magnitude > 1e-4 then
				side = facing(state, middle, direction) * side.Magnitude
			end
		end
		table.insert(group, { position = middle, side = side, t = t, length = length })
		if p.gap then
			flush()
		end
	end
	flush()
end

------------------------------------------------------------------------------------------------
-- Highlights and handle adornments
------------------------------------------------------------------------------------------------

local function overlay(
	state: any,
	parts: { any },
	fill: any,
	fillAlpha: number,
	outline: any,
	outlineAlpha: number,
	onTop: boolean
)
	if #parts > 0 and (fillAlpha > 0 or outlineAlpha > 0) then
		table.insert(state.out.overlays, {
			parts = parts,
			fill = color(fill),
			fa = round(fillAlpha),
			outline = color(outline),
			oa = round(outlineAlpha),
			top = onTop,
		})
	end
end

local function highlight(state: any, item: any)
	local target = item.Adornee or item[PARENT]
	if not item.Enabled or not target or not target[ZONE] or target[ZONE][INFO].name ~= "Workspace" then
		return
	end
	local parts = {}
	local function take(p: any)
		if isA(p, "BasePart") and p.Transparency < 1 then
			table.insert(parts, solid(state.world, p))
		end
	end
	take(target)
	eachDescendant(target, take)
	overlay(
		state,
		parts,
		item.FillColor,
		1 - item.FillTransparency,
		item.OutlineColor,
		1 - item.OutlineTransparency,
		item.DepthMode.Name == "AlwaysOnTop"
	)
end

-- A box drawn as a faint fill with bright edges: hitboxes, selection boxes.
function Export.wireBox(frame: any, cf: any, size: any, tint: any, options: any?)
	local o = options or {}
	local thick = o.thickness or 0.05
	local x, y, z = size.X / 2, size.Y / 2, size.Z / 2
	local edges = {}
	for _, i in { -1, 1 } do
		for _, j in { -1, 1 } do
			table.insert(
				edges,
				{ s = "Box", z = { size.X + thick, thick, thick }, f = frameOf(cf * CFrame.new(0, y * i, z * j)) }
			)
			table.insert(
				edges,
				{ s = "Box", z = { thick, size.Y + thick, thick }, f = frameOf(cf * CFrame.new(x * i, 0, z * j)) }
			)
			table.insert(
				edges,
				{ s = "Box", z = { thick, thick, size.Z + thick }, f = frameOf(cf * CFrame.new(x * i, y * j, 0)) }
			)
		end
	end
	local top = o.onTop ~= false
	if (o.fill or 0.16) > 0 then
		table.insert(frame.overlays, {
			parts = { { s = "Box", z = vector(size), f = frameOf(cf) } },
			fill = color(tint),
			fa = o.fill or 0.16,
			outline = { 1, 1, 1 },
			oa = 0,
			top = top,
		})
	end
	table.insert(
		frame.overlays,
		{ parts = edges, fill = color(tint), fa = o.edge or 0.95, outline = { 1, 1, 1 }, oa = 0, top = top }
	)
end

local function adornment(state: any, item: any)
	local target = item.Adornee
	if not target and isA(item, "SelectionBox") then
		target = item[PARENT]
	end
	if not item.Visible or not target or not target[ZONE] then
		return
	end
	local base, extent
	if isA(target, "BasePart") then
		base, extent = target[PROPS].CFrame, target[PROPS].Size
	elseif isA(target, "Model") then
		base, extent = target:GetBoundingBox()
	elseif target[INFO].name == "Attachment" then
		base, extent = Parts.attachmentWorld(target), Vector3.zero
	else
		return
	end
	local class = item[INFO].name
	if class == "SelectionBox" then
		Export.wireBox(state.out, base, extent, item.Color3, {
			thickness = item.LineThickness,
			fill = 1 - item.SurfaceTransparency,
			edge = 1 - item.Transparency,
			onTop = false,
		})
		return
	elseif class == "SelectionSphere" then
		overlay(
			state,
			{ { s = "Ball", z = vector(extent), f = frameOf(base) } },
			item.SurfaceColor3,
			1 - item.SurfaceTransparency,
			item.Color3,
			0,
			false
		)
		return
	end
	local offset = item.SizeRelativeOffset
	local cf = base * CFrame.new(offset * extent / 2) * item.CFrame
	local entry
	if class == "BoxHandleAdornment" then
		entry = { s = "Box", z = vector(item.Size), f = frameOf(cf) }
	elseif class == "SphereHandleAdornment" then
		entry = { s = "Ball", z = { item.Radius * 2, item.Radius * 2, item.Radius * 2 }, f = frameOf(cf) }
	elseif class == "CylinderHandleAdornment" then
		-- Its axis is Z.
		entry = {
			s = "Cylinder",
			z = { item.Height, item.Radius * 2, item.Radius * 2 },
			f = frameOf(cf * CFrame.Angles(0, math.pi / 2, 0)),
		}
	elseif class == "LineHandleAdornment" then
		local thick = math.max(0.03, item.Thickness * 0.02)
		entry = { s = "Box", z = { thick, thick, item.Length }, f = frameOf(cf * CFrame.new(0, 0, -item.Length / 2)) }
	else
		state.world:unmodelled(class)
		return
	end
	overlay(state, { entry }, item.Color3, 1 - item.Transparency, item.Color3, 0, item.AlwaysOnTop)
end

------------------------------------------------------------------------------------------------
-- Sky, light and post effects
------------------------------------------------------------------------------------------------

local function environment(lighting: any): any
	local env: any = {
		clock = lighting.ClockTime,
		latitude = lighting.GeographicLatitude,
		brightness = lighting.Brightness,
		exposure = lighting.ExposureCompensation,
		envDiffuse = lighting.EnvironmentDiffuseScale,
		envSpecular = lighting.EnvironmentSpecularScale,
		ambient = color(lighting.Ambient),
		outdoor = color(lighting.OutdoorAmbient),
		shiftTop = color(lighting.ColorShift_Top),
		shiftBottom = color(lighting.ColorShift_Bottom),
		shadows = lighting.GlobalShadows,
		fogStart = lighting.FogStart,
		fogEnd = round(lighting.FogEnd),
		fogColor = color(lighting.FogColor),
	}
	for _, c in lighting[CHILDREN] do
		local class = c[INFO].name
		if class == "Atmosphere" then
			env.atmosphere = {
				density = c.Density,
				offset = c.Offset,
				glare = c.Glare,
				haze = c.Haze,
				color = color(c.Color),
				decay = color(c.Decay),
			}
		elseif class == "Sky" then
			env.stars = math.min(1, c.StarCount / 3000)
		elseif class == "Clouds" then
			env.clouds = if c.Enabled then c.Cover else 0
		end
	end
	return env
end

local function postEffects(world: any, lighting: any, camera: any): any
	local post: any = { grades = {} }
	for _, holder in { lighting, camera } do
		for _, e in holder[CHILDREN] do
			local class = e[INFO].name
			if e[INFO].isA.PostEffect and e.Enabled then
				if class == "ColorCorrectionEffect" then
					local t = e.TintColor
					table.insert(post.grades, {
						round(e.Brightness),
						round(e.Contrast),
						round(e.Saturation),
						round(t.R),
						round(t.G),
						round(t.B),
					})
				elseif class == "BloomEffect" then
					post.bloom = { e.Intensity, e.Size, e.Threshold }
				elseif class == "BlurEffect" then
					post.blur = (post.blur or 0) + e.Size
				elseif class == "DepthOfFieldEffect" then
					post.focus = { e.FocusDistance, e.InFocusRadius, e.NearIntensity, e.FarIntensity }
				else
					world:unmodelled(class)
				end
			end
		end
	end
	return post
end

------------------------------------------------------------------------------------------------
-- Interface
------------------------------------------------------------------------------------------------

local function project(state: any, position: any): (number, number, number)
	local p = state.camera:PointToObjectSpace(position)
	local depth = -p.Z
	local scale = state.pixels / math.max(depth, 1e-3)
	return state.w / 2 + p.X * scale, state.h / 2 - p.Y * scale, depth
end

local function billboard(state: any, layer: any, list: { any })
	local target = layer.Adornee or layer[PARENT]
	if not layer.Enabled or not target or not target[ZONE] or target[ZONE][INFO].name ~= "Workspace" then
		return
	end
	local base, extent
	if target[INFO].name == "Attachment" then
		base, extent = Parts.attachmentWorld(target), Vector3.zero
	elseif isA(target, "BasePart") then
		base, extent = target[PROPS].CFrame, target[PROPS].Size
	elseif isA(target, "Model") then
		base, extent = target:GetBoundingBox()
	else
		return
	end
	local camera = state.camera
	local position = base.Position
		+ base:VectorToWorldSpace(layer.ExtentsOffsetWorldSpace * extent / 2)
		+ base.Rotation * layer.StudsOffsetWorldSpace
	position += camera:VectorToWorldSpace(layer.StudsOffset + layer.ExtentsOffset * extent / 2)
	local x, y, depth = project(state, position)
	local distance = (position - camera.Position).Magnitude
	if depth < 0.3 or distance > layer.MaxDistance then
		return
	end
	local perStud = state.pixels / depth
	local size = layer.Size
	local w, h = size.X.Offset + size.X.Scale * perStud, size.Y.Offset + size.Y.Scale * perStud
	local shift = layer.SizeOffset
	x, y = x - w / 2 + shift.X * w, y - h / 2 - shift.Y * h
	if x > state.w or y > state.h or x + w < 0 or y + h < 0 or w < 1 or h < 1 then
		return
	end
	table.insert(list, { layer = layer, x = x, y = y, w = w, h = h, depth = distance, top = layer.AlwaysOnTop })
end

-- The name and health bar the engine draws over other characters.
local function nameTag(state: any, humanoid: any, list: { any })
	local model = humanoid[PARENT]
	local head = model and model:FindFirstChild("Head")
	if not head or model == state.own or humanoid.DisplayDistanceType.Name == "None" then
		return
	end
	local position = head[PROPS].CFrame.Position + Vector3.new(0, head[PROPS].Size.Y / 2 + 1, 0)
	local x, y, depth = project(state, position)
	local distance = (position - state.camera.Position).Magnitude
	if depth < 0.3 then
		return
	end
	local name = if humanoid.DisplayName ~= "" then humanoid.DisplayName else model.Name
	local health = humanoid.HealthDisplayType.Name
	local bar = distance < humanoid.HealthDisplayDistance
		and health ~= "AlwaysOff"
		and (health == "AlwaysOn" or humanoid.Health < humanoid.MaxHealth)
	local named = distance < humanoid.NameDisplayDistance and name ~= ""
	if bar or named then
		table.insert(list, {
			depth = distance,
			x = x,
			y = y,
			w = 1,
			h = 1,
			name = if named then name else nil,
			health = if bar then humanoid.Health / math.max(1, humanoid.MaxHealth) else nil,
		})
	end
end

local function prompt(state: any, item: any, list: { any })
	local shown = item[DATA] and item[DATA].shown
	if not shown or item.Style.Name ~= "Default" then
		return
	end
	local parent = item[PARENT]
	local at = if isA(parent, "BasePart")
		then parent[PROPS].CFrame.Position
		elseif isA(parent, "Model") then parent:GetPivot().Position
		else Parts.attachmentWorld(parent).Position
	local x, y, depth = project(state, at)
	if depth > 0.3 then
		table.insert(
			list,
			{ depth = depth, x = x + item.UIOffset.X, y = y + item.UIOffset.Y, w = 1, h = 1, prompt = item, top = true }
		)
	end
end

local function drawPrompt(context: any, entry: any)
	local item = entry.prompt
	local dark, white = Color3.fromRGB(18, 18, 18), ExportGui.White
	local width = 72 + math.max(#item.ActionText * 10, #item.ObjectText * 7) + 24
	local x, y = entry.x - width / 2, entry.y - 36
	ExportGui.box(context, x, y, width, 72, 8, dark, 0.8)
	ExportGui.box(context, x + 14, y + 14, 44, 44, 8, white, 0.9, 2)
	ExportGui.text(context, item.KeyboardKeyCode.Name, x + 36, y + 36, 20, "Montserrat-Medium", white, 1)
	ExportGui.text(
		context,
		item.ActionText,
		x + 72 + (width - 90) / 2,
		y + (if item.ObjectText ~= "" then 45 else 36),
		19,
		"Montserrat-Medium",
		white,
		1
	)
	if item.ObjectText ~= "" then
		ExportGui.text(
			context,
			item.ObjectText,
			x + 72 + (width - 90) / 2,
			y + 23,
			14,
			"Montserrat-Medium",
			Color3.fromRGB(180, 180, 180),
			1
		)
	end
end

local function drawTag(context: any, entry: any)
	local y = entry.y
	if entry.health then
		local green = Color3.fromRGB(60, 200, 90):Lerp(Color3.fromRGB(230, 60, 50), 1 - math.clamp(entry.health, 0, 1))
		ExportGui.box(context, entry.x - 35, y - 6, 70, 7, 3, Color3.fromRGB(40, 40, 40), 0.7)
		ExportGui.box(context, entry.x - 35, y - 6, math.max(0, 70 * math.clamp(entry.health, 0, 1)), 7, 3, green, 1)
		y -= 12
	end
	if entry.name then
		ExportGui.text(context, entry.name, entry.x, y - 8, 18, "SourceSans3-Regular", ExportGui.White, 1, 1)
	end
end

-- The parts of the engine's own interface that a game's HUD has to live with.
local function coreInterface(context: any, machine: any)
	local white, dark = ExportGui.White, Color3.fromRGB(18, 18, 21)
	for name, b in EngineControls(machine.screen, machine) do
		local radius = b.w / 2
		if name == "Menu" then
			ExportGui.box(context, b.x, b.y, b.w, b.h, radius, dark, 0.55)
			for row = -1, 1 do
				ExportGui.box(context, b.x + 13, b.y + 21 + row * 6, 18, 2, 1, white, 0.95)
			end
		elseif name == "Chat" then
			ExportGui.box(context, b.x, b.y, b.w, b.h, radius, dark, 0.55)
			for dot = -1, 1 do
				ExportGui.box(context, b.x + 20 + dot * 7, b.y + 20, 4, 4, 2, white, 0.95)
			end
		elseif name == "Jump" then
			ExportGui.box(context, b.x, b.y, b.w, b.h, radius, white, 0.35, 2)
			ExportGui.text(context, "^", b.x + radius, b.y + b.w * 0.6, b.w * 0.5, "Arimo-Bold", white, 0.4)
		else
			ExportGui.box(context, b.x, b.y, b.w, b.h, radius, white, 0.25, 2)
			ExportGui.box(context, b.x + radius / 2, b.y + radius / 2, radius, radius, radius / 2, white, 0.25)
		end
	end
end

------------------------------------------------------------------------------------------------
-- Frame
------------------------------------------------------------------------------------------------

local function collect(state: any, root: any)
	eachDescendant(root, function(d)
		local info = d[INFO]
		local is = info.isA
		if is.BasePart then
			table.insert(state.parts, d)
		elseif info.name == "SurfaceGui" then
			local part = d.Adornee or d[PARENT]
			if d.Enabled and part and isA(part, "BasePart") then
				state.surfaces[part] = state.surfaces[part] or {}
				table.insert(state.surfaces[part], d)
			end
		else
			table.insert(state.others, d)
		end
	end)
end

local function fill(state: any)
	for _, part in state.parts do
		local entry = partEntry(state, part)
		if entry then
			table.insert(state.out.parts, entry)
		end
	end
end

-- The renderer gets every mesh once and needs to know which.
local function noteMeshes(out: any): (id: string) -> ()
	return function(id)
		out.meshes = out.meshes or {}
		out.meshes[id] = true
	end
end

-- A ViewportFrame: its own small scene with its own camera and light.
local function viewportFrame(renderer: any, world: any, picture: any, self: any, w: number, h: number): number?
	local camera = self.CurrentCamera
	if not camera then
		return nil
	end
	local out: any = {
		w = w,
		h = h,
		ss = 3,
		camera = { cf = frameOf(camera.CFrame), fov = camera.FieldOfView },
		parts = {},
		screens = {},
		lights = {},
		quads = {},
		overlays = {},
		viewport = {
			ambient = color(self.Ambient),
			light = color(self.LightColor),
			direction = vector(self.LightDirection),
		},
	}
	local state = {
		out = out,
		world = world,
		parts = {},
		others = {},
		surfaces = {},
		picture = picture,
		mesh = noteMeshes(out),
		viewport = function()
			return nil
		end,
	}
	collect(state, self)
	fill(state)
	return renderer:add(out)
end

--[[
	The picture on a client's screen now. Options:
	  camera  = { cf, fov }  look from somewhere else than the player's camera
	  gui     = false        leave out every screen interface; "world" keeps billboards only
	  core    = true         also draw the engine's own buttons
	  samples = 1..4         rays per pixel side (2)
	  quick   = true         draw the 3D part at half size: four times faster, a little soft
	  only    = { model }    show just these, on a plain backdrop
	  width, height          picture size (the client's screen)
]]
function Export.frame(renderer: any, machine: any, options: any?): any
	local o = options or {}
	local world = machine.world
	local workspace, lighting = machine:service("Workspace"), machine:service("Lighting")
	local current = workspace.CurrentCamera
	local screen = machine.screen or { width = 1280, height = 720 }
	local cf = if o.camera then o.camera.cf else current.CFrame
	local fov = if o.camera then (o.camera.fov or 70) else current.FieldOfView
	local w, h = o.width or screen.width, o.height or screen.height
	local out: any = {
		w = w,
		h = h,
		ss = o.samples or 2,
		quick = o.quick,
		camera = { cf = frameOf(cf), fov = fov },
		parts = {},
		screens = {},
		lights = {},
		quads = {},
		overlays = {},
		env = environment(lighting),
		post = if o.only then { grades = {} } else postEffects(world, lighting, current),
		backdrop = o.backdrop,
	}
	local function picture(id: string)
		if id ~= "" and not string.find(id, "^rbxasset://") then
			renderer.missing[id] = true
		end
	end
	local state: any = {
		out = out,
		world = world,
		machine = machine,
		camera = cf,
		time = world.time,
		w = w,
		h = h,
		parts = {},
		others = {},
		surfaces = {},
		picture = picture,
		mesh = noteMeshes(out),
		pixels = h / 2 / math.tan(math.rad(fov) / 2),
		own = machine.player and machine.player.Character,
		viewport = function(self, vw, vh)
			return viewportFrame(renderer, world, picture, self, vw, vh)
		end,
	}
	if o.only then
		for _, item in o.only do
			if isA(item, "BasePart") then
				table.insert(state.parts, item)
			end
			collect(state, item)
		end
		out.backdrop = o.backdrop or { 0.42, 0.45, 0.5 }
		out.env.atmosphere = nil
		-- A lamp over the photographer's left shoulder instead of the time of day.
		out.env.sun = vector((cf:VectorToWorldSpace(Vector3.new(-0.55, 0.45, 0.7)) + Vector3.new(0, 0.6, 0)).Unit)
	else
		collect(state, workspace)
	end
	local playerGui = machine.player and machine.player:FindFirstChildOfClass("PlayerGui")
	local screens = {}
	if playerGui then
		eachDescendant(playerGui, function(d)
			local name = d[INFO].name
			if name == "ScreenGui" then
				if d.Enabled then
					table.insert(screens, d)
				end
			elseif name == "SurfaceGui" then
				if d.Enabled and d.Adornee and isA(d.Adornee, "BasePart") then
					state.surfaces[d.Adornee] = state.surfaces[d.Adornee] or {}
					table.insert(state.surfaces[d.Adornee], d)
				end
			elseif name == "BillboardGui" or name == "Highlight" or d[INFO].isA.GuiBase3d then
				table.insert(state.others, d)
			end
		end)
	end
	fill(state)

	local billboards = {}
	for _, d in state.others do
		local info = d[INFO]
		local name, is = info.name, info.isA
		if is.Light then
			light(state, d)
		elseif name == "ParticleEmitter" then
			particles(state, d)
		elseif name == "Beam" then
			beam(state, d)
		elseif name == "Trail" then
			trail(state, d)
		elseif name == "Highlight" then
			highlight(state, d)
		elseif is.HandleAdornment or name == "SelectionBox" or name == "SelectionSphere" then
			adornment(state, d)
		elseif name == "BillboardGui" then
			billboard(state, d, billboards)
		elseif name == "Humanoid" then
			nameTag(state, d, billboards)
		elseif name == "ProximityPrompt" then
			prompt(state, d, billboards)
		elseif
			name == "Fire"
			or name == "Smoke"
			or name == "Sparkles"
			or name == "Explosion"
			or name == "ForceField"
		then
			world:unmodelled(name .. " (the old effect object)")
		end
	end
	if o.gui == false then
		return out
	end

	local ops = {}
	table.sort(billboards, function(a, b)
		if (a.top == true) ~= (b.top == true) then
			return b.top == true
		end
		return a.depth > b.depth
	end)
	for _, b in billboards do
		local context =
			{ ops = ops, depth = if b.top then nil else round(b.depth), viewport = state.viewport, image = picture }
		if b.layer then
			ExportGui.layer(context, b.layer, b.x, b.y, b.w, b.h)
		elseif b.prompt then
			drawPrompt(context, b)
		else
			drawTag(context, b)
		end
	end
	if o.gui ~= "world" and not o.only then
		local context = { ops = ops, viewport = state.viewport, image = picture }
		local rank = {}
		for i, layer in screens do
			rank[layer] = i
		end
		table.sort(screens, function(a, b)
			if a.DisplayOrder ~= b.DisplayOrder then
				return a.DisplayOrder < b.DisplayOrder
			end
			return rank[a] < rank[b]
		end)
		for _, layer in screens do
			local area = Gui.screenArea(layer)
			ExportGui.layer(context, layer, area.x, area.y, area.w, area.h)
		end
		local selection = Navigation.box(machine)
		if selection then
			local b, dark, bright = selection, Color3.fromRGB(30, 27, 34), Color3.fromRGB(217, 164, 65)
			ExportGui.box(context, b.x - 5, b.y - 5, b.w + 10, b.h + 10, 0, dark, 1, 7)
			ExportGui.box(context, b.x - 4, b.y - 4, b.w + 8, b.h + 8, 0, bright, 1, 4)
		end
		if o.core then
			coreInterface(context, machine)
		end
	end
	out.gui = ops
	return out
end

return Export
