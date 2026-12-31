--!strict
--[[
	SceneCamera: where the camera of a shot is. What the shot says, and what the place and the screen make of it: past what
	stands in between (ClearView), and with everybody in the picture on a narrow screen (Core/SceneFrame).
]]

local ClearView = require("./ClearView")
local ClientTypes = require("../ClientTypes")
local SceneFrame = require("@game/ReplicatedStorage/Shared/Core/SceneFrame")
local Settings = require("../Modes/Settings")
local ShotList = require("@game/ReplicatedStorage/Shared/Core/ShotList")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Cast = { [number]: ClientTypes.Body? }

-- One for each scene; `start` sets it up for the next shot.
export type Eye = {
	Choice: ClearView.Choice?, -- something was in the way
	Middle: Vector3, -- of the people in the shot, in the scene's coordinates
	Wider: number?, -- than on the screen the scenes are made for
	Depth: number, -- studs to whoever stands farthest away
}

local LONG_FLIGHT = 12 -- studs a camera may travel in a shot with reduced motion
local CALM_FOV = 10
local HALF_BODY = 1.4 -- studs from the middle of somebody to the side
local HEAD = 1.6 -- studs over the middle of a body
local MADE_FOR = 16 / 9
local FAR = 60 -- studs; whoever is farther away has been put away
local NEAR_FOV = 95 -- of a camera that has to stay close
local LOOKED_AT = { 0, 0.5, 1 } -- of a shot: when it is checked whether something is in the way
local WIDENS = 7 -- a second: how fast the picture opens for somebody who comes in

local SceneCamera = {}

local function vector(v: Types.Vec): Vector3
	return Vector3.new(v[1], v[2], v[3])
end

local function tan(fov: number): number
	return math.tan(math.rad(fov / 2))
end

-- mirroredAt: seen from the other side of the people who stand there. They stay where they are in the picture.
local function frameOf(view: ShotList.View, mirroredAt: number?, noRoll: boolean?): CFrame
	local pos, look = vector(view.Pos), vector(view.Look)
	local roll = if noRoll then 0 else view.Roll
	if mirroredAt then
		pos = Vector3.new(2 * mirroredAt - pos.X, pos.Y, pos.Z)
		look = Vector3.new(2 * mirroredAt - look.X, look.Y, look.Z)
		roll = -roll
	end
	return CFrame.lookAt(pos, look) * CFrame.Angles(0, 0, math.rad(roll))
end

function SceneCamera.new(): Eye
	return { Choice = nil, Middle = Vector3.zero, Wider = nil, Depth = 0 }
end

function SceneCamera.leave(eye: Eye)
	ClearView.show(eye.Choice, true)
	eye.Choice, eye.Wider, eye.Depth = nil, nil, 0
end

-- The middle of everybody who is in the picture of a shot, in the scene's coordinates.
local function peopleIn(origin: CFrame, cast: Cast, view: ShotList.View): { Vector3 }
	local list: { Vector3 } = {}
	local frame, tall = frameOf(view), tan(view.Fov)
	for _, body in cast :: { [number]: ClientTypes.Body } do
		local at = origin:PointToObjectSpace(body.Root.Position)
		local seen = frame:PointToObjectSpace(at)
		local depth = -seen.Z
		if depth > HALF_BODY and depth < FAR and math.abs(seen.X) < depth * tall * MADE_FOR then
			if math.abs(seen.Y) < depth * tall + HEAD then
				table.insert(list, at)
			end
		end
	end
	return list
end

-- For a shot that plays on the map: once everybody has taken their place.
function SceneCamera.clear(eye: Eye, scene: Instance, origin: CFrame, entry: ShotList.Entry, cast: Cast)
	local first = ShotList.view(entry, 0)
	if not first then
		return
	end
	local people = peopleIn(origin, cast, first)
	if #people == 0 then
		people[1] = vector(first.Look)
	end
	local middle = Vector3.zero
	local points = {}
	for _, at in people do
		middle += at / #people
		table.insert(points, origin * at)
		table.insert(points, origin * (at + Vector3.new(0, HEAD, 0)))
	end
	local straight, mirrored = {}, {}
	for i, share in LOOKED_AT do
		local view = ShotList.view(entry, entry.Seconds * share) :: ShotList.View
		straight[i] = (origin * frameOf(view)).Position
		mirrored[i] = (origin * frameOf(view, middle.X)).Position
	end
	eye.Middle = middle
	eye.Choice = ClearView.choose(scene, points, origin * middle, straight, mirrored)
	ClearView.show(eye.Choice, false)
end

local function viewAt(entry: ShotList.Entry, t: number): (ShotList.View?, boolean)
	local view = ShotList.view(entry, t)
	local calm = Settings.get("Shake") <= 0
	if view and calm and entry.Shot.From and entry.Shot.To then
		local from, to = entry.Shot.From, entry.Shot.To
		if (vector(from.Pos) - vector(to.Pos)).Magnitude > LONG_FLIGHT then
			view = ShotList.view(entry, entry.Seconds) :: ShotList.View
		else
			view.Fov = from.Fov + math.clamp(view.Fov - from.Fov, -CALM_FOV, CALM_FOV)
		end
	end
	return view, calm
end

-- Without what the screen asks for.
local function placed(eye: Eye, origin: CFrame, entry: ShotList.Entry, t: number): (CFrame?, number, number)
	local view, calm = viewAt(entry, t)
	if not view then
		return nil, 70, 0
	end
	local choice, fov = eye.Choice, view.Fov
	local frame = origin * frameOf(view, if choice and choice.Mirrored then eye.Middle.X else nil, calm)
	if choice and choice.Nearer < 1 then
		-- Nearer to the people, who stay as large as they were.
		frame += (origin * eye.Middle - frame.Position) * (1 - choice.Nearer)
		fov = math.max(fov, math.min(NEAR_FOV, math.deg(math.atan(tan(fov) / choice.Nearer)) * 2))
	end
	return frame, fov, (vector(view.Pos) - vector(view.Look)).Magnitude
end

-- Every frame, after everybody has been put where they are. A narrow screen shows more above and below, instead of less to
-- the sides; and once it does it stays like that for the rest of the shot.
function SceneCamera.measure(eye: Eye, origin: CFrame, entry: ShotList.Entry, cast: Cast, t: number, dt: number)
	local frame, fov = placed(eye, origin, entry, t)
	if not frame then
		return
	end
	local people: { SceneFrame.Seen } = {}
	for _, body in cast :: { [number]: ClientTypes.Body } do
		local at = frame:PointToObjectSpace(body.Root.Position)
		if at.Magnitude < FAR and at.Z < 0 then
			table.insert(people, { X = at.X, Depth = -at.Z, Half = HALF_BODY })
			eye.Depth = math.max(eye.Depth, -at.Z)
		end
	end
	local size = workspace.CurrentCamera.ViewportSize
	local wanted = SceneFrame.wider(people, fov, size.X / math.max(size.Y, 1))
	local now = eye.Wider or wanted
	eye.Wider = now + math.max(0, wanted - now) * math.min(1, dt * WIDENS)
end

-- The camera, its lens, and how far away the thing is that it looks at.
function SceneCamera.lens(eye: Eye, origin: CFrame, entry: ShotList.Entry, t: number): (CFrame?, number, number)
	local frame, fov, far = placed(eye, origin, entry, t)
	if not frame then
		return nil, fov, far
	end
	local lens, back = SceneFrame.lens(fov, eye.Wider or 1, eye.Depth)
	return frame * CFrame.new(0, 0, back), lens, far + back
end

return SceneCamera
