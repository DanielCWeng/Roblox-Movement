--[[
	CutsceneService: the one shared camera/lock system every cutscene goes through.

	Enforces the cutscene rules (docs/mvp.md section 6) with the pure CutsceneRules module:
	  - every cutscene must be shorter than Config.Cutscene.MaxSeconds (refused otherwise);
	  - participants are locked (cannot act) and invulnerable for the whole cutscene, with the i-frame tell;
	  - clients play the camera shots in sync with the server's start time.
	Shot lists live in Config.Cutscenes. Camera shots for each cutscene are implemented on the client
	(src/client/Cutscene).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local CutsceneRules = require(Shared.Core.CutsceneRules)
local FighterState = require(Shared.Core.FighterState)

local Broadcast = require(script.Parent.Broadcast)
local Physics = require(script.Parent.Physics)
local MoveRunner = require(script.Parent.MoveRunner)

local CutsceneService = {}

local defs: { [string]: any } = {}

function CutsceneService.definition(id: string): any
	return defs[id]
end

-- Seconds from the cutscene's start at which a named shot begins.
function CutsceneService.shotStart(id: string, shot: string): number
	local def = defs[id]
	return CutsceneRules.shotStarts(def)[shot] or 0
end

-- Play a cutscene.
--   participants: fighters involved (locked + invulnerable if the cutscene locks)
--   opts.keep: a fighter whose current move must NOT be cancelled (e.g. the domain caster)
--   opts.data: extra fields sent to clients
-- Returns (ok, startTime, duration).
function CutsceneService.play(id: string, participants: { any }, opts: { [string]: any }?): (boolean, number, number)
	local def = defs[id]
	if not def then
		warn("[Cutscene] unknown cutscene", id)
		return false, 0, 0
	end
	local o = opts or {}
	local now = CombatClock.now()
	local duration = CutsceneRules.duration(def)
	local models = {}
	for _, f in participants do
		table.insert(models, f.model)
		if def.LockParticipants then
			if f ~= o.keep then
				MoveRunner.cancel(f, "Cutscene")
			end
			FighterState.lock(f.state, now, duration)
			Physics.freeze(f, duration)
			Broadcast.all({ Type = "IFrames", Model = f.model, From = now, To = now + duration, Source = "Cutscene" })
			f:sync(now)
		end
	end
	Broadcast.all({
		Type = "Cutscene",
		Id = id,
		Participants = models,
		Start = now,
		Duration = duration,
		Letterbox = def.Letterbox,
		Locks = def.LockParticipants,
		Camera = def.Camera ~= false, -- false: participants keep their own camera
		Shots = def.Shots,
		Data = o.data,
	})
	return true, now, duration
end

-- Stop a cutscene that's playing on clients (camera back to normal). Only for cutscenes that don't lock anyone
-- (e.g. the domain wind-up when a hit cancels it); locked cutscenes always play to the end.
function CutsceneService.stop(id: string)
	Broadcast.all({ Type = "CutsceneStop", Id = id })
end

function CutsceneService.init()
	for id, raw in Config.Cutscenes do
		local def = {
			Id = id,
			Shots = raw.Shots,
			Letterbox = raw.Letterbox,
			LockParticipants = raw.LockParticipants,
			Camera = raw.Camera,
		}
		local ok, why = CutsceneRules.validate(def, Config.Cutscene.MaxSeconds)
		if ok then
			defs[id] = def
		else
			warn("[Cutscene] refused:", why)
		end
	end
end

return CutsceneService
