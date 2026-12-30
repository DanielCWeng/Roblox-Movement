--!strict
-- The Back Room, No Cameras, and the chair he leaves behind: ordinary things in places where they have no business.

local Bodies = require("../../../Bodies")
local Casts = require("../../../Moves/Casts")
local Case = require("../Case")
local Chair = require("../Chair")
local ClientTypes = require("../../../ClientTypes")
local Cut = require("../Cut")
local Darkness = require("../Darkness")
local Doorway = require("../Doorway")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Lamps = require("../Lamps")
local Look = require("../Look")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")
local Vanish = require("../Vanish")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local OWN = 0.62 -- how much of himself the player doesn't see while nobody else sees him
local SHADOW = 0.62 -- hidden and about to hit: a shadow, so that there is something to block

local function sound(name: string, at: Vector3 | BasePart)
	Sounds.play(name, at, { Character = "Fischer" })
end

local function effects(): Instance
	return workspace:FindFirstChild("Effects") :: Instance
end

------------------------------------------------------------------------------------------------
-- The Back Room
------------------------------------------------------------------------------------------------

local GONE_AT, BACK_AT = 11, 44
local LATE = 8 -- frames he may stay unseen longer, if this screen doesn't have him at the second door yet
local AT_DOOR = 8 -- studs

local doors: { [Body]: Vector3 } = {} -- where he will come out

local function backRoom(cue: Cue)
	local body = cue.Body
	local at = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
	-- To his right, its front to him.
	Doorway.play(body, at * CFrame.new(2.7, 0, 0.3) * CFrame.Angles(0, math.pi / 2, 0), {
		Up = 5,
		Opens = 4,
		Wide = 9,
		Shuts = 11,
		Shut = 15,
		Falls = 22,
	})
	sound("DoorOpens", at.Position)
	cue:Wait(GONE_AT)
	Vanish.add(body, "BackRoom", function()
		return if body.IsLocal then OWN else 1
	end)
	cue.Maid:Add(function()
		Vanish.remove(body, "BackRoom")
		doors[body] = nil
	end)
	sound("DoorShuts", at.Position)
	sound("CorridorHum", at.Position)
	cue:Wait(BACK_AT - GONE_AT)
	for _ = 1, LATE do
		local door = doors[body]
		if not door or (body.Root.Position - door).Magnitude < AT_DOOR then
			break
		end
		cue:Wait(1)
	end
	Vanish.remove(body, "BackRoom")
end

-- The second door. It stands before he does, and it knocks.
local function knock(cue: Cue)
	local frames: number = cue.Data.Frames or 12
	local floor: CFrame = cue.Data.At
	doors[cue.Body] = floor.Position
	Doorway.play(cue.Body, floor * CFrame.new(0, 0, 1.1), {
		Up = 4,
		Opens = frames - 4,
		Wide = frames,
		Shuts = frames + 8,
		Shut = frames + 13,
		Falls = frames + 20,
		Clear = cue.Body.IsLocal,
	})
	sound("Knock", floor.Position + Vector3.new(0, 3, 0))
	Fx.square(floor * CFrame.new(0, 0, -1), 4, frames / 60, Look.White, { Hold = 0.05 })
	cue:Wait(frames)
	sound("DoorOpens", floor.Position)
	Fx.dust(floor.Position, 3)
end

------------------------------------------------------------------------------------------------
-- No Cameras
------------------------------------------------------------------------------------------------

local off: { [Body]: (() -> ())? } = {}

local function isNear(body: Body, studs: number): boolean
	return (workspace.CurrentCamera.CFrame.Position - body.Root.Position).Magnitude < studs
end

local function noCameras(cue: Cue)
	cue:Wait(5)
	if isNear(cue.Body, 45) then
		Darkness.to(0.7, 0.15)
	end
	sound("Shutter", cue.Body.Root)
	cue:Wait(9)
	Cut.open(
		cue.Body.Root.Position - Vector3.new(0, 2.6, 0),
		cue.Body.Root.Position + Vector3.new(0, 3.2, 0),
		1.6,
		0.18
	)
end

local function noCamerasEnd(cue: Cue)
	if cue.Data.Reason ~= "Done" and cue.Data.Reason ~= "Chain" and not off[cue.Body] then
		Darkness.to(0, 0.2)
	end
end

local function camerasOff(cue: Cue)
	local body = cue.Body
	local seconds: number = cue.Data.Seconds
	local before = off[body]
	if before then
		before()
	end
	local over = false
	local key = {}
	local function finish()
		if over then
			return
		end
		over = true
		off[body] = nil
		Vanish.remove(body, "NoCameras")
		Lamps.on(key)
		Darkness.to(0, 0.25)
		if body.Model.Parent then
			sound("LampsBack", body.Root)
			Fx.afterimage(body, Look.White, 0.2)
		end
	end
	off[body] = finish
	Vanish.add(body, "NoCameras", function()
		if body.IsLocal then
			return OWN
		end
		local playing = Casts.of(body)
		return if playing and playing.Move.Hit ~= nil or playing and playing.Move.Hits ~= nil then SHADOW else 1
	end)
	Lamps.off(key, function()
		return if body.Model.Parent then body.Root.Position else nil
	end, cue.Data.Radius)
	if isNear(body, cue.Data.Radius) then
		Darkness.to(0.45, 0.4)
	end
	task.delay(seconds + 0.6, finish) -- in case nobody says so
end

local function camerasBack(cue: Cue)
	local finish = off[cue.Body]
	if finish then
		finish()
	end
end

------------------------------------------------------------------------------------------------
-- The Empty Chair, from outside and afterwards
------------------------------------------------------------------------------------------------

local CASE_SIZE = Vector3.new(1.72, 1.2, 0.44)

-- He puts the case down before he goes.
local function emptyChair(cue: Cue)
	local body = cue.Body
	cue:Wait(4)
	Case.empty(body, cue.Maid)
	local floor = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
	local case = Case.model()
	case:PivotTo(floor * CFrame.new(-1.9, CASE_SIZE.Y + 0.22, 0) * CFrame.Angles(0, math.rad(80), 0))
	case.Parent = effects()
	cue.Maid:Add(case)
	sound("CaseDown", floor.Position)
	cue:Wait(14)
	sound("Watch", floor.Position)
end

local CHAIR_STAYS = 20 -- seconds
local TOUCH = 3

local function chairStays(cue: Cue)
	local floor: CFrame = cue.Data.At
	local maid: ClientTypes.Maid = Trove.new() :: any
	local chair = Chair.new(effects(), maid)
	local angle, touchedAt = 0, nil :: number?
	local last = os.clock()
	local stop: () -> ()
	stop = Timeline.add(CHAIR_STAYS, function(t)
		local now = os.clock()
		local dt = now - last
		last = now
		if not touchedAt then
			angle += dt * 1.1
			for _, body in Bodies.all() do
				if body.Id > 0 and (Hands.feet(body) - floor.Position).Magnitude < TOUCH then
					touchedAt = now
					sound("ChairTouched", floor.Position)
				end
			end
			if t > 0.97 then
				touchedAt = now
			end
		end
		local since = if touchedAt then now - touchedAt else 0
		angle += dt * 12 * since * math.max(0, 1 - since)
		if since > 0.9 then
			stop()
			return
		end
		chair.Place(floor * CFrame.new(0, -3.6 * Look.smooth((since - 0.55) / 0.35), 0), angle)
	end, function()
		maid:Clean()
		Fx.squares(CFrame.new(floor.Position + Vector3.new(0, 1, 0)), 10, 10, Look.Leather)
	end)
end

return {
	BackRoom = backRoom,
	BackRoomKnock = knock,
	NoCameras = noCameras,
	NoCamerasEnd = noCamerasEnd,
	CamerasOff = camerasOff,
	CamerasBack = camerasBack,
	EmptyChair = emptyChair,
	ChairStays = chairStays,
}
