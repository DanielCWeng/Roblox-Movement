--!strict
--[[
	Cues: runs the effect functions of the characters' plug-ins.
	Each runs in its own thread that may only wait with cue:Wait, on the time of the body that does it. A plug-in that fails
	warns once and is left out; the fight goes on.
]]

local Bodies = require("../Bodies")
local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local Quality = require("../Fx/Quality")
local Rivals = require("./Rivals")
local SharedEffects = require("./SharedEffects")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")
local Types = require("@game/ReplicatedStorage/Shared/Types")
local Whose = require("../Fx/Whose")

type Body = ClientTypes.Body
type Cue = ClientTypes.Cue

export type Plan = {
	Body: Body,
	Name: string,
	At: CFrame,
	Mine: boolean,
	Maid: ClientTypes.Maid?, -- of the cast it belongs to; without one it gets its own
	Victim: Body?,
	CastId: number?,
	Move: Types.Move?,
	Data: { [string]: any }?,
}

type Run = { Thread: thread, Body: Body, Until: number, Quiet: boolean }

local AFTER = 2 -- seconds that things in a cue's own maid outlive its function

local Cues = {}

local waiting: { Run } = {}
local warned: { [string]: boolean } = {}

-- "M1_2:RookHit" is looked up as it is, then without the style as "M1_2Hit",
-- then in SharedEffects. "Botez/GambitShot" is that character's, whoever does it: something of theirs in other hands.
local function find(character: string, name: string): ClientTypes.Effect?
	local owner, own = string.match(name, "^(%a+)/(.+)$")
	if owner and own then
		character, name = owner, own
	end
	local plain = string.gsub(name, ":%u%l+", "")
	local effects = Characters.part(character, "Effects")
	return (effects and (effects[name] or effects[plain])) or (SharedEffects :: any)[plain]
end

function Cues.has(character: string, name: string): boolean
	return find(character, name) ~= nil
end

local function wait(cue: Cue, frames: number)
	local thread = coroutine.running()
	table.insert(waiting, {
		Thread = thread,
		Body = cue.Body,
		Until = Bodies.time(cue.Body) + frames / 60,
		Quiet = Whose.isQuiet(),
	})
	coroutine.yield()
end

-- Returns whether there is such an effect.
function Cues.run(plan: Plan): boolean
	local effect = find(plan.Body.Character.Id, plan.Name)
	if effect then
		Cues.start(plan, effect)
	end
	return effect ~= nil
end

-- An effect that is in nobody's Effects: an emote's own.
function Cues.start(plan: Plan, effect: ClientTypes.Effect)
	local character = plan.Body.Character.Id
	local maid = plan.Maid or (Trove.new() :: any)
	local cue: Cue = {
		Body = plan.Body,
		Victim = plan.Victim,
		CastId = plan.CastId or 0,
		Move = plan.Move,
		At = plan.At,
		Data = plan.Data or {},
		Mine = plan.Mine,
		Detail = math.max(0.25, Quality.at(plan.At.Position)),
		Maid = maid,
		Wait = wait,
	}
	local quiet = Rivals.isElsewhere(plan.Body, plan.Victim)
	local thread = coroutine.create(function()
		local ok, problem: any = pcall(effect :: any, cue)
		if not ok and not warned[plan.Name] then
			warned[plan.Name] = true
			warn(`[Moves] effect {character}/{plan.Name}: {problem}`)
		end
		if not plan.Maid then
			task.delay(AFTER, function()
				maid:Clean()
			end)
		end
	end)
	Whose.run(quiet, thread)
	if plan.Maid and coroutine.status(thread) ~= "dead" then
		maid:Add(function()
			if coroutine.status(thread) == "suspended" then
				pcall(task.cancel, thread)
			end
		end)
	end
end

-- Every frame, by MovesSystem.
function Cues.step()
	for i = #waiting, 1, -1 do
		local run = waiting[i]
		if coroutine.status(run.Thread) == "dead" then
			table.remove(waiting, i)
		elseif Bodies.time(run.Body) >= run.Until or not run.Body.Model.Parent then
			table.remove(waiting, i)
			Whose.run(run.Quiet, run.Thread)
		end
	end
end

return Cues
