--!strict
--[[
	Casts: the moves that are running, as this client sees them: pose, effects and sound of each.
	A move the local player has just pressed begins here before the server knows of it, with a negative id; the server's
	answer only renames it.
]]

local Animator = require("../Anim/Animator")
local Bodies = require("../Bodies")
local Build = require("../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../ClientTypes")
local Cues = require("./Cues")
local Events = require("../Events")
local Fx = require("../Fx/Fx")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Punches = require("@game/ReplicatedStorage/Shared/Core/Punches")
local Quality = require("../Fx/Quality")
local Sounds = require("../Sound/Sounds")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")
local Types = require("@game/ReplicatedStorage/Shared/Types")
local Grades = require("./Grades")

type Body = ClientTypes.Body

export type Playing = {
	Id: number,
	Body: Body,
	MoveId: string,
	Move: Types.Move,
	StartedAt: number, -- the body's own time
	Maid: ClientTypes.Maid,
	Ghost: number, -- frame of the next afterimage
	Began: string, -- the move it was at first
	Guessed: string?, -- what it has turned into here before the server said so
}

local FPS = 60
local WARNS_WITHIN = 45 -- studs: from there a move may reach one
local GHOST_EVERY = 4 -- frames between two afterimages while nothing can hit the body
local CARRIES = { Rush = true, Leap = true, Dive = true, Walk = true }
-- For a move whose pose nobody has drawn yet.
local STAND_IN: { [string]: string } = {
	Barrage = "M1_1",
	Grab = "M1_4",
	Counter = "Block",
	Projectile = "M1_2",
	Domain = "Awaken",
}

local Casts = {}

local byId: { [number]: Playing } = {}
local byBody: { [Body]: Playing } = {}

function Casts.of(body: Body): Playing?
	return byBody[body]
end

function Casts.get(id: number?): Playing?
	return if id then byId[id] else nil
end

-- Frames since the move began, from 1, on the body's own time.
function Casts.frame(playing: Playing): number
	return math.floor((Bodies.time(playing.Body) - playing.StartedAt) * FPS + 1e-4) + 1
end

-- The whole body belongs to moves that carry it or that root it; for all others the legs may keep walking.
local function upperOnly(move: Types.Move): boolean
	for _, motion in (move.Motion or {}) :: { any } do
		if CARRIES[motion.Kind] then
			return false
		end
	end
	return MovePhase.share(move, 1) > 0
end

local function pose(playing: Playing, startup: number)
	local body, move = playing.Body, playing.Move
	local character = body.Character.Id
	local plain = Punches.plain(playing.MoveId)
	local name = if Animator.find(character, playing.MoveId)
		then playing.MoveId
		elseif Animator.find(character, plain) then plain
		else STAND_IN[move.Kind] or "M1_3"
	Animator.play(body, name, "Action", {
		Upper = upperOnly(move),
		Startup = startup / FPS,
		Seconds = (startup + move.Active + move.Recovery) / FPS,
		FadeSeconds = if startup < 6 then 0.04 else 0.07,
	})
end

-- One's own move, a warning from somebody within reach, or other people's business.
local function rankOf(body: Body): string
	local own = Bodies.mine()
	if body.IsLocal then
		return "Own"
	end
	local isNear = own ~= nil
		and Bodies.together(own, body)
		and (own.Root.Position - body.Root.Position).Magnitude < WARNS_WITHIN
	return if isNear then "Warning" else "Around"
end

local function sound(playing: Playing)
	local character = playing.Body.Character.Id
	local rank = rankOf(playing.Body)
	local plain = Punches.plain(playing.MoveId)
	local isPunch = Punches.get(playing.Body.Character, playing.MoveId) ~= nil
	local volume = if playing.Body.IsLocal then 1 else 0.6
	for _, name in { playing.MoveId, plain } do
		if Sounds.exists(name, character) then
			Sounds.play(name, playing.Body.Root, { Character = character, Volume = volume, Rank = rank })
			return
		end
	end
	if isPunch then
		local heavy = playing.Move.Hit ~= nil and playing.Move.Hit.Down ~= nil
		local delay = math.max(0, playing.Move.Startup - 4) / FPS -- the air is loudest just before the fist arrives
		Sounds.play(
			if heavy then "SwingHeavy" else "Swing",
			playing.Body.Root,
			{ Volume = volume, Delay = delay, Rank = rank }
		)
	end
end

local function show(playing: Playing, startup: number, target: Body?)
	pose(playing, startup)
	sound(playing)
	Cues.run({
		Body = playing.Body,
		Name = playing.MoveId,
		At = playing.Body.Root.CFrame,
		Mine = playing.Body.IsLocal,
		Maid = playing.Maid,
		Victim = target,
		CastId = playing.Id,
		Move = playing.Move,
	})
end

function Casts.begin(body: Body, id: number, moveId: string, startup: number?, target: Body?)
	local ok, move = pcall(Characters.move, body.Character.Id, moveId)
	if not ok then
		return
	end
	local old = byBody[body]
	if old then
		Casts.finish(old.Id, "Chain")
	end
	if startup then
		move = table.clone(move)
		move.Startup = startup
	end
	local playing: Playing = {
		Id = id,
		Body = body,
		MoveId = moveId,
		Move = move,
		StartedAt = Bodies.time(body),
		Maid = Trove.new() :: any,
		Ghost = if move.IFrames then move.IFrames.From else math.huge,
		Began = moveId,
	}
	byId[id], byBody[body] = playing, playing
	show(playing, move.Startup, target)
	Events.CastSeen:Fire(body, moveId, id)
end

-- The server has confirmed what this client began by itself.
function Casts.rename(from: number, to: number): boolean
	local playing = byId[from]
	if not playing then
		return false
	end
	byId[from], byId[to] = nil, playing
	playing.Id = to
	return true
end

-- The same cast goes on as another move: a second press, a counter that caught somebody.
function Casts.turn(id: number, moveId: string, target: Body?)
	local playing = byId[id]
	if not playing then
		return
	end
	local ok, move = pcall(Characters.move, playing.Body.Character.Id, moveId)
	if ok then
		playing.Maid:Clean()
		playing.MoveId, playing.Move = moveId, move
		playing.StartedAt = Bodies.time(playing.Body)
		playing.Ghost = if move.IFrames then move.IFrames.From else math.huge
		show(playing, move.Startup, target)
		Events.CastSeen:Fire(playing.Body, moveId, id)
	end
end

function Casts.finish(id: number, reason: string)
	local playing = byId[id]
	if not playing then
		return
	end
	byId[id] = nil
	if byBody[playing.Body] == playing then
		byBody[playing.Body] = nil
	end
	if reason ~= "Done" and reason ~= "Chain" then
		Animator.stop(playing.Body, "Action", if reason == "Hit" then 0.05 else 0.1)
	end
	playing.Maid:Clean()
	Cues.run({
		Body = playing.Body,
		Name = playing.MoveId .. "End",
		At = playing.Body.Root.CFrame,
		Mine = playing.Body.IsLocal,
		CastId = id,
		Move = playing.Move,
		Data = { Reason = reason },
	})
	Grades.over(playing.Body, id, playing.Move, reason)
	Events.CastOver:Fire(playing.Body, id, reason)
end

-- Afterimages for as long as nothing can hit the body, so that everybody sees it.
function Casts.step()
	for body, playing in byBody do
		local window = playing.Move.IFrames
		local frame = if window then Casts.frame(playing) else 0
		if window and frame >= playing.Ghost then
			-- Fewer when the picture is full, but never none: it's how one sees that somebody can't be hit.
			local after = frame + GHOST_EVERY / math.clamp(Quality.at(body.Root.Position), 0.34, 1)
			playing.Ghost = if after <= window.To then after else math.huge
			Fx.afterimage(body, Build.rgb(body.Character.Colors.Main))
		end
	end
end

function Casts.forget(body: Body)
	local playing = byBody[body]
	if playing then
		Casts.finish(playing.Id, "Gone")
	end
end

return Casts
