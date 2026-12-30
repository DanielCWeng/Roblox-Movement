--!strict
--[[
	EmptyChair: his ultimate, in the place of a domain. He leaves, a chair turns, nobody comes, and then he does. It can't kill:
	whoever is left with one point of health has to live with it. Like a domain it begins with a gesture that a hit breaks off.
]]

local Awakenings = require("../../Fight/Awakenings")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local Push = require("../../Body/Push")
local Ragdoll = require("../../Body/Ragdoll")
local Scenes = require("../../Fight/Scenes")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local SOURCE = "EmptyChair"

local function level(v: Vector3): Vector3
	local flat = Vector3.new(v.X, 0, v.Z)
	return if flat.Magnitude > 0.01 then flat.Unit else -Vector3.zAxis
end

local function refund(fighter: Fighter)
	EvalBar.domainCancelled(fighter.Eval, Fighters.time(fighter), Config.Fight.Awakening)
	Awakenings.tell(fighter)
end

local function mayTake(fighter: Fighter, victim: Fighter, reach: number): boolean
	return Fighters.get(victim.Id) == victim
		and Fighters.canHurt(fighter, victim)
		and not Scenes.isLocked(victim)
		and (victim.Root.Position - fighter.Root.Position).Magnitude <= reach
end

-- Back in the fight: he stands between them and the chair, and they go down the way he went through them.
local function handBack(cast: Cast, victim: Fighter, chair: CFrame)
	local fighter = cast.Fighter
	if Fighters.get(victim.Id) ~= victim or victim.State.dead or fighter.State.dead then
		return
	end
	local hit = cast.Move.Hit :: any
	local theirs, own = Fighters.feet(victim), Fighters.feet(fighter)
	local toChair = level(chair.Position - theirs.Position)
	if (own.Position - theirs.Position).Magnitude > cast.Params.Beside then
		local spot = theirs.Position + toChair * cast.Params.Beside
		Fighters.place(fighter, CFrame.lookAt(spot, theirs.Position))
	end
	Ragdoll.start(victim, hit.Down, false)
	Push.launch(victim, -toChair, hit.Launch, hit.Down)
end

local function perform(cast: Cast, scene: Scenes.Scene, victim: Fighter)
	local fighter = cast.Fighter
	local chair = scene.Origin * CFrame.new(0, 0, -4)
	EvalBar.domainOpened(fighter.Eval)
	scene.Ended = function(reason)
		Awakenings.release(fighter)
		if reason == "Done" then
			handBack(cast, victim, chair)
			Tell.near(fighter, {
				Kind = "Show",
				Fighter = fighter.Id,
				Cast = 0,
				Cue = "ChairStays",
				Data = { At = chair },
			})
		end
	end
	scene:Join({ victim })
	Awakenings.hold(fighter)
	scene:Mark("Hit")
	local hit = cast.Move.Hit :: any
	Hits.hurt(victim, hit.Damage, SOURCE, not hit.NonLethal, fighter)
end

local EmptyChair = {}

function EmptyChair.run(cast: Cast)
	local fighter = cast.Fighter
	local scene = Scenes.play(fighter.Character.Id, "Ultimate", { fighter }, Fighters.feet(fighter), { WindUp = true })
	if not scene then
		return
	end
	local begun = false
	cast.Maid:Add(function()
		if not begun then -- somebody hit him while he was leaving
			scene:Stop("Broken")
			refund(fighter)
		end
	end)
	cast:Startup()
	local victim = cast.Target
	if not (victim and mayTake(fighter, victim, cast.Params.Lost)) then
		return -- nobody left to leave alone
	end
	begun = true
	task.spawn(perform, cast, scene, victim) -- a thread of its own: the lock ends this cast
end

return EmptyChair
