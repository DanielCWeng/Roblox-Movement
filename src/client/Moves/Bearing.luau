--!strict
--[[
	Bearing: how a body carries itself apart from its moves: dashes, block, falling and getting up, being held, statuses,
	the awakened look.
]]

local Animator = require("../Anim/Animator")
local Bodies = require("../Bodies")
local Build = require("../Model/Build")
local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cues = require("./Cues")
local Fx = require("../Fx/Fx")
local Predict = require("../Control/Predict")
local Sounds = require("../Sound/Sounds")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Body = ClientTypes.Body
type Drawn = { Each: { (CFrame, number) -> () }, Maid: ClientTypes.Maid, Until: number }
type Ghosts = { Next: number, Left: number }

local FPS = 60
local GHOST_EVERY = 3 / FPS

local Bearing = {}

local blocking: { [Body]: ClientTypes.Maid } = {}
local ghosts: { [Body]: Ghosts } = {}
local marks: { [Body]: { [string]: Drawn } } = {}
local auras: { [Body]: ClientTypes.Maid } = {}

local function main(body: Body): Color3
	return Build.rgb(body.Character.Colors.Main)
end

------------------------------------------------------------------------------------------------
-- Dashes and block
------------------------------------------------------------------------------------------------

-- kind: "Side", "Back", "Front", "Chase". Out of a fall it is the escape that the chess clock paid for.
function Bearing.dash(body: Body, kind: string, direction: Vector3)
	local numbers = (Config.Feel.Dash :: any)[kind]
	local own = body.Root.CFrame:VectorToObjectSpace(direction)
	local escapes = body.Model:GetAttribute("Downed") == true
	local pose = if escapes
		then "Escape"
		elseif kind == "Side" then (if own.X > 0 then "DashSideRight" else "DashSide")
		elseif kind == "Back" then "DashBack"
		else "DashFront"
	Animator.stop(body, "Reaction", 0.05)
	Animator.play(body, pose, "Action", { Seconds = numbers.Frames / FPS + 0.1, FadeSeconds = 0.04 })
	if numbers.IFrames then
		ghosts[body] = {
			Next = Bodies.time(body) + numbers.IFrames.From / FPS,
			Left = math.floor((numbers.IFrames.To - numbers.IFrames.From) / 3) + 1,
		}
	end
	local feet = body.Root.Position - Vector3.new(0, 2.8, 0)
	Fx.dust(feet, 2.4)
	Fx.streaks(CFrame.lookAlong(body.Root.Position - direction * 1.5, -direction), 4, 5, main(body))
	Sounds.play("Dash", body.Root, { Volume = if body.IsLocal then 1 else 0.6 })
	if escapes then
		Fx.badge(body, "OnlyMove")
		Fx.ring(Fx.down(feet + Vector3.new(0, 0.4, 0)), 10, 0.22, Build.rgb(Config.Art.Colors.Sky))
	end
end

local function stance(body: Body)
	local up: boolean = if body.IsLocal then Predict.isBlocking() else body.Model:GetAttribute("Blocking") == true
	local maid = blocking[body]
	if up and not maid then
		maid = Trove.new() :: any
		blocking[body] = maid
		Animator.play(body, "Block", "Stance", { Upper = true, Hold = true, FadeSeconds = 0.05 })
		Cues.run({ Body = body, Name = "Block", At = body.Root.CFrame, Mine = body.IsLocal, Maid = maid })
	elseif maid and not up then
		blocking[body] = nil
		Animator.stop(body, "Stance", 0.1)
		maid:Clean()
	end
end

-- A partner out of breath after its string: Core/SparringBrain. The word over its head: Screens/WorldTags.
local function winded(body: Body)
	local isWinded = body.Model:GetAttribute("Winded") == true
	if isWinded ~= (Animator.poseOf(body, "Stance") == "Winded") then
		if isWinded and not blocking[body] then
			Animator.play(body, "Winded", "Stance", { Hold = true, FadeSeconds = 0.18 })
		elseif not isWinded then
			Animator.stop(body, "Stance", 0.12)
		end
	end
end

------------------------------------------------------------------------------------------------
-- Falling, being held
------------------------------------------------------------------------------------------------

function Bearing.fall(body: Body, on: boolean, frames: number)
	if on then
		Animator.stop(body, "Action", 0.1)
		Animator.play(body, "HitBack", "Reaction", { Hold = true, FadeSeconds = 0.04 })
		Animator.face(body, "Shut")
		Sounds.play("BodyFall", body.Root, { Delay = 0.28 })
	else
		Animator.face(body, "Calm")
		Animator.play(body, "GetUp", "Reaction", { Seconds = math.max(frames, 10) / FPS, FadeSeconds = 0 })
	end
end

-- pose: one from the Poses of whoever holds them.
function Bearing.held(victim: Body, by: Body, pose: string?, on: boolean)
	if on then
		Animator.play(victim, pose or "Held", "Reaction", { Of = by.Character.Id, Hold = true, FadeSeconds = 0.06 })
		Animator.face(victim, "Shock")
	else
		Animator.stop(victim, "Reaction", 0.1)
		Animator.face(victim, "Calm")
	end
end

------------------------------------------------------------------------------------------------
-- Statuses
------------------------------------------------------------------------------------------------

function Bearing.status(body: Body, id: string, seconds: number, info: any?)
	local own = marks[body] or {}
	marks[body] = own
	local now = Bodies.time(body)
	local old = own[id]
	if old and seconds > 0 then
		old.Until = now + seconds
		return
	elseif old then
		own[id] = nil
		old.Maid:Clean()
	end
	if seconds <= 0 then
		return
	end
	local drawn: Drawn = { Each = {}, Maid = Trove.new() :: any, Until = now + seconds }
	own[id] = drawn
	Cues.run({
		Body = body,
		Name = "Status" .. id,
		At = body.Root.CFrame,
		Mine = body.IsLocal,
		Maid = drawn.Maid,
		Data = {
			Seconds = seconds,
			Info = info,
			Each = function(draw)
				table.insert(drawn.Each, draw)
			end,
		},
	})
end

------------------------------------------------------------------------------------------------
-- Awakening
------------------------------------------------------------------------------------------------

-- The awakened look: other clothes, and the character's effect "Aura" for as long as it lasts.
function Bearing.awaken(body: Body, on: boolean)
	if on == (auras[body] ~= nil) then
		return
	end
	local costume: ClientTypes.Costume? = Characters.part(body.Character.Id, "Costume")
	if on then
		local maid = Trove.new() :: any
		auras[body] = maid
		if costume and costume.Awaken then
			costume.Awaken(body)
		end
		Cues.run({ Body = body, Name = "Aura", At = body.Root.CFrame, Mine = body.IsLocal, Maid = maid })
		Sounds.awakening(body, true)
	else
		auras[body]:Clean()
		auras[body] = nil
		if costume and costume.Calm then
			costume.Calm(body)
		end
		Sounds.awakening(body, false)
	end
end

------------------------------------------------------------------------------------------------
-- Every frame
------------------------------------------------------------------------------------------------

function Bearing.step(dt: number)
	for _, body in Bodies.all() do
		if body.Id > 0 then
			stance(body)
			winded(body)
		end
	end
	for body, trail in ghosts do
		local now = Bodies.time(body)
		if now >= trail.Next then
			trail.Next = now + GHOST_EVERY
			trail.Left -= 1
			if trail.Left <= 0 then
				ghosts[body] = nil
			end
			Fx.afterimage(body, main(body))
		end
	end
	for body, own in marks do
		local now = Bodies.time(body)
		for id, drawn in own do
			if now >= drawn.Until then
				own[id] = nil
				drawn.Maid:Clean()
			else
				for _, draw in drawn.Each do
					draw(body.Root.CFrame, dt)
				end
			end
		end
	end
end

function Bearing.forget(body: Body)
	if blocking[body] then
		blocking[body]:Clean()
	end
	blocking[body], ghosts[body] = nil, nil
	for _, drawn in marks[body] or {} :: { [string]: Drawn } do
		drawn.Maid:Clean()
	end
	marks[body] = nil
	if auras[body] then
		auras[body]:Clean()
		auras[body] = nil
		Sounds.awakening(body, false)
	end
end

return Bearing
