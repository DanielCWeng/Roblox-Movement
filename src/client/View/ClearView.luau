--!strict
--!native
--!optimize 2
--[[
	ClearView: nothing stands between the player and a fight. Every frame it looks from the camera at the fighters that
	matter, finds the effects in front of them, and thins those out together until enough of each fighter can be seen.
	It only writes LocalTransparencyModifier, so an effect need not know about it: a new character's are looked after like all
	others, whether their parts come from the Pool or are models in workspace.Effects.
	Numbers: Config.Art.ClearView.
]]

local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Pool = require("../Fx/Pool")
local Quality = require("../Fx/Quality")
local Rivals = require("../Moves/Rivals")
local SeeThrough = require("@game/ReplicatedStorage/Shared/Core/SeeThrough")

type Body = ClientTypes.Body

-- Something that is thinned out as one: a part of the pool by itself, a model with all of its parts.
type Thing = {
	Parts: { BasePart },
	Least: number, -- share of its opacity that it keeps whatever is behind it
	Own: { number }, -- what each part's modifier would be without us
	Set: { number }, -- what we wrote there last
	Kept: number, -- share of its opacity that is left now
	Wanted: number,
}
-- A fighter as the camera sees them: places on the body, and which things stand in front of each.
type Watched = {
	Id: number,
	Places: { Vector3 },
	Way: Vector3, -- from the eye to the middle of the body
	Far: number,
	Things: { { Thing } }, -- by place
	Opacity: { { number } }, -- and how much of it each of them takes away
	Any: boolean,
}

local Rules = Config.Art.ClearView

-- Places on a body that are looked for: the chest counts twice, because it is as large as two others.
local LIMBS = {
	"Head",
	"UpperTorso",
	"UpperTorso",
	"LowerTorso",
	"LeftLowerArm",
	"RightLowerArm",
	"LeftUpperLeg",
	"RightUpperLeg",
	"LeftFoot",
	"RightFoot",
}
local REACH = 3.2 -- studs from the middle of a body to its farthest place
local SKIN = 0.5 -- studs in front of the middle of a limb that are the limb itself
local WRITE_FROM = 0.015 -- smaller changes aren't worth a write

local ClearView = {}

local pooled: { [BasePart]: Thing } = {}
local built: { [Instance]: Thing } = {} -- models and single parts that an effect has made itself
local thinned: { [Thing]: true } = {}
local patience: { [number]: number } = {} -- fighter -> seconds something may still hide them
local watchedFolders: { [Instance]: true } = setmetatable({}, { __mode = "k" }) :: any

local function thingOf(parts: { BasePart }, least: number?): Thing
	return {
		Parts = parts,
		Least = least or 0,
		Own = table.create(#parts, 0),
		Set = table.create(#parts, 0),
		Kept = 1,
		Wanted = 1,
	}
end

-- What of a watched folder an item belongs to: a model goes as a whole.
local function topOf(item: Instance): Instance
	local top = item
	while top.Parent and not watchedFolders[top.Parent] do
		if top:IsA("Model") and not (top.Parent :: Instance):IsA("Model") then
			break -- a folder of many models: each by itself
		end
		top = top.Parent :: Instance
	end
	return top
end

local function added(item: Instance)
	if not item:IsA("BasePart") or Pool.owns(item) then
		return
	end
	local top = topOf(item)
	local thing = built[top]
	if not thing then
		thing = thingOf({})
		built[top] = thing
	end
	table.insert(thing.Parts, item)
	table.insert(thing.Own, item.LocalTransparencyModifier)
	table.insert(thing.Set, item.LocalTransparencyModifier)
end

local function removing(item: Instance)
	local thing = built[item]
	if thing then
		built[item], thinned[thing] = nil, nil
	elseif item:IsA("BasePart") and not Pool.owns(item) then
		local whole = built[topOf(item)]
		local index = whole and table.find(whole.Parts, item)
		if whole and index then
			table.remove(whole.Parts, index)
			table.remove(whole.Own, index)
			table.remove(whole.Set, index)
		end
	end
end

-- Everything in this folder may be thinned from now on. By ClearViewSystem.
function ClearView.watch(folder: Instance)
	watchedFolders[folder] = true
	folder.DescendantAdded:Connect(added)
	folder.DescendantRemoving:Connect(removing)
	for _, item in folder:GetDescendants() do
		added(item)
	end
end

------------------------------------------------------------------------------------------------
-- Whom to look at
------------------------------------------------------------------------------------------------

local function watched(body: Body, eye: Vector3): Watched?
	local places: { Vector3 } = {} -- a little nearer than the limbs are
	local sum = Vector3.zero
	for _, name in LIMBS do
		local limb = body.Model:FindFirstChild(name) :: BasePart?
		if limb then
			table.insert(places, limb.Position + (eye - limb.Position).Unit * SKIN)
			sum += limb.Position
		end
	end
	-- Of the limbs, not of the root: whoever is thrown by a push is drawn up to ten studs away from their root.
	local middle = if #places > 0 then sum / #places else body.Root.Position
	if #places == 0 or (middle - eye).Magnitude < 1.5 then
		return nil -- first person: there is nothing of one's own to see
	end
	local things, opacity = {}, {}
	for i = 1, #places do
		things[i], opacity[i] = {}, {}
	end
	return {
		Id = body.Id,
		Places = places,
		Way = (middle - eye).Unit,
		Far = (middle - eye).Magnitude,
		Things = things,
		Opacity = opacity,
		Any = false,
	}
end

local function fighters(eye: Vector3, look: Vector3): { Watched }
	local own, rival = Bodies.mine(), Rivals.mine()
	local order: { { Body: Body, Far: number } } = {}
	for _, body in Bodies.all() do
		local way = body.Root.Position - eye
		local far = way.Magnitude
		if far < Rules.WatchStuds and way:Dot(look) > 0 then
			table.insert(order, { Body = body, Far = if body == own then -2 elseif body == rival then -1 else far })
		end
	end
	table.sort(order, function(a, b)
		return a.Far < b.Far
	end)
	local most = Rules.Watched[Quality.level()]
	local list = {}
	for i = 1, math.min(most, #order) do
		local one = watched(order[i].Body, eye)
		if one then
			table.insert(list, one)
		end
	end
	return list
end

------------------------------------------------------------------------------------------------
-- What is in front of them
------------------------------------------------------------------------------------------------

-- Does the straight line between two points, both seen from the middle of a box, meet it?
local function crosses(from: Vector3, to: Vector3, half: Vector3): boolean
	local pace = Vector3.one / (to - from)
	local a, b = (-half - from) * pace, (half - from) * pace
	local near, far = a:Min(b), a:Max(b)
	return math.max(near.X, near.Y, near.Z, 0) <= math.min(far.X, far.Y, far.Z, 1)
end

local function want(thing: Thing, share: number)
	thing.Wanted = math.min(thing.Wanted, math.max(share, thing.Least))
	thinned[thing] = true
end

-- One part of a thing, held against everybody who is watched. find: the thing it is; asked only if it matters.
local function hold(part: BasePart, eye: Vector3, look: Vector3, list: { Watched }, find: (BasePart) -> Thing)
	local size, way = part.Size, part.Position - eye
	local radius = size.Magnitude / 2
	if way:Dot(look) < -radius then
		return -- behind the lens
	end
	local second = size.X + size.Y + size.Z - math.max(size.X, size.Y, size.Z) - math.min(size.X, size.Y, size.Z)
	if second < Rules.LeastStuds or part.Transparency >= 0.97 then
		return
	end
	local far = way.Magnitude
	local frame: CFrame?, from = nil, Vector3.zero
	if far - radius < Rules.LensStuds and second >= Rules.LensLeast then
		local at = part.CFrame
		frame, from = at, at:PointToObjectSpace(eye)
		local gap = (from:Abs() - size / 2):Max(Vector3.zero).Magnitude
		if gap < Rules.LensStuds then
			want(find(part), math.max(gap / Rules.LensStuds, Rules.LeastOpacity))
		end
	end
	for _, one in list do
		local along = way:Dot(one.Way)
		if along - radius > one.Far or along < -radius then
			continue
		end
		local aside = (way - one.Way * along).Magnitude
		if aside > radius + REACH * math.clamp((along + radius) / one.Far, 0, 1) then
			continue
		end
		if not frame then
			local at = part.CFrame
			frame, from = at, at:PointToObjectSpace(eye)
		end
		local thing: Thing? = nil
		for i, place in one.Places do
			if crosses(from, (frame :: CFrame):PointToObjectSpace(place), size / 2) then
				thing = thing or find(part)
				table.insert(one.Things[i], thing :: Thing)
				table.insert(one.Opacity[i], 1 - part.Transparency)
				one.Any = true
			end
		end
	end
end

--[[
	Thins everything in front of somebody by the same share, no more than it takes. The first moment is free, so that a blow lands
	with its whole picture; whoever is hit again and again has used that up.
]]
local function clear(one: Watched, dt: number)
	local kept = if one.Any then SeeThrough.kept(one.Opacity, Rules.MostHidden, Rules.LeastOpacity) else 1
	local free = patience[one.Id] or Rules.FreeSeconds
	free = if kept < 1 then free - dt else math.min(free + dt * Rules.FreeAgain, Rules.FreeSeconds)
	patience[one.Id] = math.max(free, 0)
	if kept < 1 and free <= 0 then
		for _, things in one.Things do
			for _, thing in things do
				want(thing, kept)
			end
		end
	end
end

------------------------------------------------------------------------------------------------
-- Every frame
------------------------------------------------------------------------------------------------

local function ofPool(part: BasePart): Thing
	local thing = pooled[part]
	if not thing then
		local parts: { BasePart } = Pool.shapeOf(part) or { part }
		thing = thingOf(table.clone(parts), Pool.keepOf(part))
		for _, one in parts do
			pooled[one] = thing
		end
	end
	return thing
end

-- A part that goes back to the pool comes out of it as another thing. The parts of a shape go back together.
Pool.Given = function(part: BasePart)
	local thing = pooled[part]
	if thing then
		for _, one in thing.Parts do
			pooled[one] = nil
		end
		thinned[thing] = nil
	end
end

function ClearView.forget(id: number)
	patience[id] = nil
end

-- Returns whether there is still something to do.
local function write(thing: Thing, dt: number): boolean
	local seconds = if thing.Wanted < thing.Kept then Rules.InSeconds else Rules.OutSeconds
	thing.Kept += (thing.Wanted - thing.Kept) * (1 - math.exp(-dt / seconds))
	if thing.Kept > 0.99 then
		thing.Kept = 1
	end
	for i, part in thing.Parts do
		local now = part.LocalTransparencyModifier
		if math.abs(now - thing.Set[i]) > 1e-3 then
			thing.Own[i] = now -- somebody else hides it, for reasons of their own
		end
		local modifier = 1 - (1 - thing.Own[i]) * thing.Kept
		if math.abs(modifier - now) > WRITE_FROM or thing.Kept == 1 then
			part.LocalTransparencyModifier = modifier
			thing.Set[i] = part.LocalTransparencyModifier
		else
			thing.Set[i] = now
		end
	end
	return thing.Kept < 1
end

-- active: false while a scene has the camera; then everything comes back.
function ClearView.step(dt: number, active: boolean)
	for thing in thinned do
		thing.Wanted = 1
	end
	if active then
		local camera = workspace.CurrentCamera.CFrame
		local eye, look = camera.Position, camera.LookVector
		local list = fighters(eye, look)
		for _, part in Pool.out() do
			if not Pool.isSkin(part) then
				hold(part, eye, look, list, ofPool)
			end
		end
		for _, thing in built do
			local function itself()
				return thing
			end
			for _, part in thing.Parts do
				hold(part, eye, look, list, itself)
			end
		end
		for _, one in list do
			clear(one, dt)
		end
	end
	for thing in thinned do
		if not write(thing, dt) then
			thinned[thing] = nil
		end
	end
end

return ClearView
