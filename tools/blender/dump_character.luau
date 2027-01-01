--[[
	Writes down everything Blender needs to know about a character: the body with its joints, the clothes part by part, and
	every animation frame by frame. tools/blender/build_rig.py makes the .blend file out of it.

		tools/viewer/viewer run tools/blender/dump_character.luau --character Polgar --out out/polgar.json

	The game's own code dresses the body and samples the animations, so nothing here can differ from the game.
	Coordinates stay those of the game: studs, x right, y up, -z ahead, turns in degrees.
]]
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local Cast = require("../viewer/lib/Cast")
local Instances = require("../viewer/lib/Instances")
local Posing = require("../viewer/lib/Posing")

local FPS = 60
local AWAY = 6 -- studs to the opponent while the camera is measured: where a punch lands
local LIMBS = {
	HumanoidRootPart = true,
	LowerTorso = true,
	UpperTorso = true,
	Head = true,
}
for _, side in { "Left", "Right" } do
	for _, limb in { "UpperArm", "LowerArm", "Hand", "UpperLeg", "LowerLeg", "Foot" } do
		LIMBS[side .. limb] = true
	end
end

local function vector(v: any): { number }
	return { v.X, v.Y, v.Z }
end

-- Position, then the turn row by row.
local function frame(cf: any): { number }
	return { cf:GetComponents() }
end

local function shapeOf(part: any): (string, any)
	local mesh = part:FindFirstChildWhichIsA("DataModelMesh")
	if mesh then
		return "Ellipsoid", part.Size * mesh.Scale
	elseif part:IsA("MeshPart") then
		return if part.Name == "Head" then "Head" else "RoundedBox", part.Size
	elseif part:IsA("WedgePart") then
		return "Wedge", part.Size
	elseif part:IsA("Part") and part.Shape.Name ~= "Block" then
		return if part.Shape.Name == "Cylinder" then "Cylinder" else "Ellipsoid", part.Size
	end
	return "Box", part.Size
end

-- The limb something is welded to, directly or through other parts.
local function limbOf(part: any): any
	while not LIMBS[part.Name] do
		local weld = part:FindFirstChildOfClass("Weld")
		if not weld or not weld.Part0 then
			return nil
		end
		part = weld.Part0
	end
	return part
end

local function dressed(stage: any, player: any, character: string): any
	local costumes, model = stage:module(player, "Costumes"), nil
	player.client.scheduler:spawn(function()
		model = costumes.mannequin(character)
	end)
	model.Parent = player.client:service("Workspace")
	return model
end

local function bodyOf(model: any): (any, any, any)
	local limbs, joints, clothes = {}, {}, {}
	for _, item in model:GetDescendants() do
		if item:IsA("AnimationConstraint") then
			local a, b = item.Attachment0, item.Attachment1
			table.insert(joints, {
				Name = item.Name,
				Parent = a.Parent.Name,
				Child = b.Parent.Name,
				C0 = vector(a.Position),
				C1 = vector(b.Position),
			})
		elseif item:IsA("BasePart") then
			local shape, size = shapeOf(item)
			local entry = {
				Name = item.Name,
				Shape = shape,
				Size = vector(size),
				Color = { item.Color.R, item.Color.G, item.Color.B },
				Material = item.Material.Name,
			}
			if LIMBS[item.Name] and item.Parent == model then
				if item.Name ~= "HumanoidRootPart" then
					table.insert(limbs, entry)
				end
			elseif item.Transparency < 1 then
				local limb = limbOf(item)
				if limb then
					entry.Limb = limb.Name
					entry.At = frame(limb.CFrame:ToObjectSpace(item.CFrame))
					table.insert(clothes, entry)
				end
			end
		end
	end
	return limbs, joints, clothes
end

local function animations(stage: any, player: any, character: string): any
	local sampler = stage:module(player, "KeyframeSampler")
	local out = {}
	for full, clip in Posing.find(stage, player, character).clips do
		local owner, name = string.match(full, "^(.-)/(.+)$")
		if owner == character then
			local poses = {}
			for i = 0, math.round(clip.Length * FPS) do
				-- The last picture of a loop is its first one again.
				table.insert(poses, sampler.sample(clip, i / FPS))
			end
			out[name] = {
				Frames = math.round(clip.Length * FPS),
				Looped = clip.Looped,
				Contact = clip.Contact and math.round(clip.Contact * FPS),
				Faces = clip.Faces,
				Stride = clip.Stride,
				Poses = poses,
			}
		end
	end
	return out
end

-- Where the player's camera is behind a fighter in a fight, seen from the fighter.
local function camera(stage: any, player: any, character: string): any
	local cast = Cast.find(stage)
	local fighter = cast:become(player, character)
	local target = cast:opponent(cast:feet(fighter), AWAY, character).Model
	player.client.core.zoom = stage:module(player, "Config").Feel.Camera.Distance
	player:follow(target)
	stage:advance(1)
	local view = player.client:service("Workspace").CurrentCamera
	local root = player:character().HumanoidRootPart
	return { At = frame(root.CFrame:ToObjectSpace(view.CFrame)), FieldOfView = view.FieldOfView }
end

return function(Stage: any, args: any)
	local character = args:text("character", "Polgar")
	local stage = Stage.new(args:stage())
	local player = stage:player()
	local model = dressed(stage, player, character)
	local limbs, joints, clothes = bodyOf(model)
	local clips = animations(stage, player, character)
	model:Destroy()
	local out = args:text("out", "out/character.json")
	fs.writeFile(
		out,
		serde.encode("json", {
			Character = character,
			Limbs = limbs,
			Joints = joints,
			Clothes = clothes,
			Animations = clips,
			Camera = camera(stage, player, character),
		})
	)
	print(`wrote {out}: {#limbs} limbs, {#joints} joints, {#clothes} pieces of clothing`)
end
