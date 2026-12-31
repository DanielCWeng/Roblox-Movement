--!strict
--[[
	AirJumps: what the second jump looks like, on every screen: the pose, the effect under the feet, the sound, and a landing
	for characters that have one. Names in a character's files: AirJump in Poses, Effects and Sounds, AirJumpLand in Poses.
	Whoever brings none gets the shared ones.
]]

local Animator = require("../Anim/Animator")
local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Cues = require("./Cues")
local Hands = require("./Hands")
local Sounds = require("../Sound/Sounds")

type Body = ClientTypes.Body
type Coming = { Direction: Vector3, Until: number, Speed: number }

local POSE, LANDING, LAYER = "AirJump", "AirJumpLand", "Action"
local FADE = 0.03
local TURNS_UP = 5 -- studs per second faster upwards than a frame ago: the body has jumped
local COMES_WITHIN = 0.5 -- seconds after the word of it

local AirJumps = {}

local coming: { [Body]: Coming } = {} -- we have heard of it, but their body isn't there yet
local flying: { [Body]: boolean } = {} -- after a second jump, until the floor

local function show(body: Body, direction: Vector3)
	flying[body] = true
	Animator.play(body, POSE, LAYER, { FadeSeconds = FADE })
	local way = if direction.Magnitude > 0.1 then direction else body.Root.CFrame.LookVector * Vector3.new(1, 0, 1)
	Cues.run({
		Body = body,
		Name = POSE,
		At = CFrame.lookAlong(Hands.feet(body), if way.Magnitude > 0.01 then way.Unit else Vector3.zAxis),
		Mine = body.IsLocal,
		Data = { Direction = direction },
	})
	Sounds.play(POSE, body.Root, { Character = body.Character.Id, Volume = if body.IsLocal then 1 else 0.6 })
end

-- direction: the stick, flat; zero without one. The own body has jumped at the press; everybody else's gets here later than
-- the word of it, and nothing should kick off from a place where nobody is yet.
function AirJumps.begin(body: Body, direction: Vector3)
	if body.IsLocal then
		show(body, direction)
	else
		coming[body] = {
			Direction = direction,
			Until = os.clock() + COMES_WITHIN,
			Speed = body.Root.AssemblyLinearVelocity.Y,
		}
	end
end

local function land(body: Body)
	local isBusy = Animator.isPlaying(body, LAYER) and Animator.poseOf(body, LAYER) ~= POSE
	if isBusy then
		return
	elseif Animator.find(body.Character.Id, LANDING) then
		Animator.play(body, LANDING, LAYER, { Upper = true, FadeSeconds = 0.05 })
	else
		Animator.stop(body, LAYER, 0.1)
	end
end

-- Every frame, by MovesSystem.
function AirJumps.step()
	local now = os.clock()
	for body, jump in coming do
		local speed = body.Root.AssemblyLinearVelocity.Y
		if speed - jump.Speed > TURNS_UP then
			coming[body] = nil
			show(body, jump.Direction)
		elseif now > jump.Until then
			coming[body] = nil
		else
			jump.Speed = speed
		end
	end
	for body in flying do
		if not Animator.isAirborne(body) and Bodies.get(body.Id) == body then
			flying[body] = nil
			land(body)
		end
	end
end

function AirJumps.forget(body: Body)
	coming[body], flying[body] = nil, nil
end

return AirJumps
