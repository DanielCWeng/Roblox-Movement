--!strict
--[[
	Company: her own cow, on every screen. On foot it stays at her side and can't be touched: it is there because it likes her. In
	the saddle it is under her, looks where her hips go and does what her own pose does (Cow/Moves). A move that sends it borrows it
	and gives it back wherever it has got to; from there it trots home.
]]

local Animator = require("../../Anim/Animator")
local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local CowBody = require("./Cow/Body")
local Doubles = require("../../Scenes/Doubles")
local Fx = require("../../Fx/Fx")
local Moves = require("./Cow/Moves")
local RunService = game:GetService("RunService")
local Seat = require("./Seat")

type Body = ClientTypes.Body
type Maid = ClientTypes.Maid

-- A cow on her way: hers, or one of the herd.
export type Trotter = {
	Cow: CowBody.Cow,
	At: CFrame, -- the floor under her
	Speed: number,
	Phase: number,
	Ground: number,
	GroundAt: number,
	Blend: number, -- how much of an act shows
	Last: any?, -- the act that is fading out
}

export type Company = Trotter & {
	Lent: any?, -- who has her now
	Coming: { From: CFrame, Began: number, Seconds: number }?, -- on her way under her rider
	Act: { Name: string, Began: number }?, -- something she does by herself, on foot
	Under: number, -- 0 beside her, 1 under her
	Load: Body?, -- whom she carries along on her head
}

local BESIDE = CFrame.new(-5.4, 0, 0.6) -- where she likes to be: not behind her, where the camera is
local STAGE_LEFT = CFrame.new(-3.5, 0, 2.2) * CFrame.Angles(0, math.rad(-16), 0) -- on the shelf of the character select: her nose beside a shoulder, never before a face
local NEAR = 1.6 -- studs from there at which she stops
local LOST = 70 -- farther away than this she is simply there again
local CATCHES_UP = 3.2 -- per second
local FASTEST = 58
local TURNS = 7 -- per second
local FAR = 260 -- studs from the camera: nobody sees a cow any more
local LOOKS_THROUGH = 3.4 -- studs: nearer than this to the line of sight of the player she belongs to she gets out of the way
local GROUND_EVERY = 0.1
local SWINGS_IN = 0.3 -- seconds
local FADES = 0.25 -- seconds an act needs to fade

local Company = {}

local all: { [Model]: Company } = {}

local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Exclude
down.RespectCanCollide = true

local function floorUnder(at: Vector3): number?
	down.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: any }
	local hit = workspace:Raycast(at + Vector3.new(0, 4, 0), Vector3.new(0, -14, 0), down)
	return if hit then hit.Position.Y else nil
end

local function level(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Level, and looking that way.
local function facing(at: Vector3, look: Vector3): CFrame
	local flat = level(look)
	return CFrame.lookAlong(at, if flat.Magnitude > 0.01 then flat.Unit else -Vector3.zAxis)
end

function Company.of(body: Body): Company?
	return all[body.Model]
end

function Company.isUp(model: Instance): boolean
	return model:GetAttribute("Style") == "Riding"
end

------------------------------------------------------------------------------------------------
-- For moves
------------------------------------------------------------------------------------------------

--[[
	Somebody else moves her until they give her back, or until the next one takes her. nil if this screen has no cow for that body.
	isMine: false as soon as another one has her. back: she trots home from wherever she is.
]]
function Company.lend(body: Body): (Company?, () -> boolean, () -> ())
	local own = all[body.Model]
	if not own then
		return nil, function()
			return false
		end, function() end
	end
	local key = {}
	own.Lent, own.Coming = key, nil
	return own,
		function()
			return own.Lent == key
		end,
		function()
			if own.Lent == key then
				own.Lent = nil
			end
		end
end

-- Under her rider in so many seconds.
function Company.come(body: Body, seconds: number)
	local own = all[body.Model]
	if own then
		own.Lent = nil
		own.Coming = { From = own.At, Began = Bodies.time(body), Seconds = seconds }
	end
end

function Company.act(body: Body, name: string)
	local own = all[body.Model]
	if own then
		own.Act = { Name = name, Began = Bodies.time(body) }
	end
end

function Company.trotter(cow: CowBody.Cow, at: CFrame): Trotter
	return { Cow = cow, At = at, Speed = 0, Phase = math.random(), Ground = at.Y, GroundAt = 0, Blend = 0, Last = nil }
end

-- Moves her along and lets her legs go with it. For whoever has borrowed her, too.
function Company.move(own: Trotter, to: CFrame, dt: number, act: any?, bob: boolean?, up: number?)
	local gone = level(to.Position - own.At.Position).Magnitude
	-- Backwards is backwards for her, too.
	local ahead = if (to.Position - own.At.Position):Dot(to.LookVector) < -0.01 then -1 else 1
	own.At = to
	if dt > 0 then
		local speed = math.min(gone / dt, FASTEST * 1.5)
		own.Speed += (speed - own.Speed) * math.min(1, dt * 12)
		own.Phase = (own.Phase + ahead * gone / Moves.stride(own.Speed)) % 1
	end
	local pose = Moves.gait(own.Speed, own.Phase, os.clock(), bob ~= false)
	if act then
		own.Last = act
		own.Blend = math.min(1, own.Blend + dt * 14)
	else
		own.Blend = math.max(0, own.Blend - dt / FADES)
	end
	if own.Last and own.Blend > 0 then
		pose = Moves.blend(pose, own.Last, own.Blend)
	end
	own.Cow.Place(if up then to * CFrame.new(0, up, 0) else to, pose)
end

------------------------------------------------------------------------------------------------
-- On foot
------------------------------------------------------------------------------------------------

-- One step of a cow that wants to be at `wanted`, which looks the way she is to look there. feet: the height of her friend's.
function Company.trot(own: Trotter, wanted: CFrame, feet: number, dt: number, act: any?)
	local now = own.At.Position
	local way = level(wanted.Position - now)
	if way.Magnitude > LOST then
		own.At = wanted
		now, way = wanted.Position, Vector3.zero
	end
	local speed = if way.Magnitude > NEAR then math.min(way.Magnitude * CATCHES_UP, FASTEST) else 0
	local to = now + (if speed > 0 then way.Unit * math.min(speed * dt, way.Magnitude) else Vector3.zero)
	-- Along the way she goes; once she is there, the way her friend looks.
	local look = if speed > 5 then way.Unit else wanted.LookVector
	local turned = own.At.LookVector:Lerp(look, math.min(1, dt * TURNS * (if speed > 0 then 1 else 0.5)))
	if os.clock() > own.GroundAt then
		own.GroundAt = os.clock() + GROUND_EVERY
		own.Ground = floorUnder(Vector3.new(to.X, feet, to.Z)) or feet
	end
	local height = now.Y + (own.Ground - now.Y) * math.min(1, dt * 14)
	Company.move(own, facing(Vector3.new(to.X, height, to.Z), turned), dt, act)
end

local function follow(own: Company, body: Body, dt: number, act: any?)
	local feet = body.Root.Position - Vector3.new(0, Doubles.feet(body), 0)
	Company.trot(own, facing(feet, body.Root.CFrame.LookVector) * BESIDE, feet.Y, dt, act)
end

local function comes(own: Company, body: Body, dt: number, act: any?): boolean
	local coming = own.Coming
	if not coming then
		return false
	end
	local u = math.clamp((Bodies.time(body) - coming.Began) / coming.Seconds, 0, 1)
	local under = Seat.floor(body)
	-- From wherever she is she swings in behind her rider and comes up from there.
	local behind = under * CFrame.new(0, 0, 5)
	local a, b = coming.From.Position:Lerp(behind.Position, u), behind.Position:Lerp(under.Position, u)
	local at = a:Lerp(b, u)
	local way = level(at - own.At.Position)
	local look = if way.Magnitude > 0.05 then way.Unit:Lerp(under.LookVector, u * u) else under.LookVector
	Company.move(own, facing(at, look), dt, act)
	if u >= 1 and not Company.isUp(body.Model) then
		own.Coming = nil -- it came to nothing: she was hit on the way up
	end
	return true
end

------------------------------------------------------------------------------------------------
-- In the saddle
------------------------------------------------------------------------------------------------

local function carry(own: Company, body: Body, dt: number)
	if own.Coming then
		own.Coming, own.Under = nil, 1
	end
	local name, t = Animator.playing(body, "Reaction")
	if not name then
		name, t = Animator.playing(body, "Action")
	end
	local plain = name and string.gsub(name, ":%a+$", "")
	local act = plain and Moves.sample(plain, t)
	if not act and Animator.isAirborne(body) then
		act = Moves.air(body.Root.AssemblyLinearVelocity.Y > 0)
	end
	-- She has been standing beside her: a moment, and she is under her.
	own.Under = math.min(1, own.Under + dt / SWINGS_IN)
	local to = Seat.floor(body)
	if own.Under < 1 then
		to = own.At:Lerp(to, own.Under ^ 2)
	end
	-- The one on her back goes up and down. When she does nothing in particular, so does the cow.
	Company.move(own, to, dt, act, false, Seat.lift(body) * (1 - own.Blend))
end

------------------------------------------------------------------------------------------------
-- Every frame
------------------------------------------------------------------------------------------------

-- Nobody wants to look at the back of a cow: is she between the camera and the player she belongs to?
local function inTheWay(own: Company, body: Body): boolean
	if not body.IsLocal or Company.isUp(body.Model) then
		return false
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local to = body.Root.Position - eye
	local p = own.At.Position + Vector3.new(0, 3, 0) - eye
	local u = math.clamp(p:Dot(to) / math.max(to:Dot(to), 0.01), 0, 0.9)
	return (p - to * u).Magnitude < LOOKS_THROUGH
end

local function step(own: Company, body: Body, dt: number)
	local model = body.Model
	local up = Company.isUp(model) and model:GetAttribute("Downed") ~= true
	local eye = workspace.CurrentCamera.CFrame.Position
	local far = (body.Root.Position - eye).Magnitude > FAR
	local covered = Doubles.isCovered(body) or model:GetAttribute("Hidden") == true
	own.Cow.Show(not (far or covered or (inTheWay(own, body) and not own.Lent)))
	if far or own.Lent then
		return
	end
	local act: any = nil
	if own.Act then
		local t = Bodies.time(body) - own.Act.Began
		local anim = (Moves.Acts :: any)[own.Act.Name]
		if anim and t <= anim.Length then
			act = Moves.sample(own.Act.Name, t)
		else
			own.Act = nil
		end
	end
	if up then
		carry(own, body, dt)
		return
	end
	own.Under = 0
	if not comes(own, body, dt, act) then
		follow(own, body, dt, act)
	end
end

-- On the shelf she stands still, half behind her friend, and only next to the one who has stepped forward.
local function pose(own: Company, body: Body, dt: number)
	if Company.isUp(body.Model) then
		own.Cow.Show(true)
		carry(own, body, dt)
		return
	end
	own.Cow.Show(Animator.isPlaying(body, "Stance"))
	local feet = body.Root.CFrame * CFrame.new(0, -Doubles.feet(body), 0)
	own.Speed = 0
	own.At = feet * STAGE_LEFT
	Company.move(own, own.At, dt, nil)
end

-- Puts a cow beside whoever wears the costume, for as long as they wear it.
function Company.wear(model: Model, maid: Maid, cloth: Color3)
	local folder = workspace:FindFirstChild("Effects") :: Instance
	local function arrive(body: Body): Company
		local made: any = Company.trotter(
			CowBody.new(folder, maid, { Cloth = cloth }),
			body.Root.CFrame * CFrame.new(0, -Doubles.feet(body), 0) * BESIDE
		)
		made.Under = 0
		all[model] = made
		return made
	end
	maid:Connect(RunService.RenderStepped, function(dt: number)
		local body = Bodies.of(model)
		if not body or model:GetAttribute("Alone") then
			return -- a mannequin that nobody plays anything on
		end
		local own = all[model] or arrive(body)
		if body.Id < 0 then
			pose(own, body, dt)
		else
			step(own, body, dt)
		end
	end)
	maid:Add(function()
		all[model] = nil
	end)
end

-- She was thrown: the cow makes a jump of its own.
function Company.startle(body: Body)
	local own = all[body.Model]
	if own then
		own.Act = { Name = "DashSide", Began = Bodies.time(body) }
		Fx.dust(own.At.Position, 4)
	end
end

return Company
