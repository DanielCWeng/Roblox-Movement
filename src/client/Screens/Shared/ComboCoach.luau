--!strict
--[[
	ComboCoach: follows the first combo of the own character (Core/FirstCombo) through the fight: how far it is, which button
	would land now, and whether it has just been done. Screens/Coach draws it, the skill bar and the touch buttons light up by
	it, Screens/Combo celebrates it. When it is taught: Config.Game.Coach.
]]

local Aim = require("../../Control/Aim")
local Bodies = require("../../Bodies")
local ClientState = require("../../Modes/ClientState")
local ComboCue = require("@game/ReplicatedStorage/Shared/Core/ComboCue")
local ComboWalk = require("@game/ReplicatedStorage/Shared/Core/ComboWalk")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local Events = require("../../Events")
local FirstCombo = require("@game/ReplicatedStorage/Shared/Core/FirstCombo")
local Mine = require("./Mine")
local MoveReach = require("@game/ReplicatedStorage/Shared/Core/MoveReach")
local Now = require("./Now")
local Overlay = require("../../Control/Overlay")
local Own = require("../../Control/Own")
local Route = require("@game/ReplicatedStorage/Shared/Core/Route")
local Settings = require("../../Modes/Settings")
local Shuffle = require("@game/ReplicatedStorage/Shared/Core/Shuffle")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")
local Vitals = require("../../Vitals")

local RULES = Config.Game.Coach
local FPS = Config.Feel.FPS
local SOON = 1.5 -- seconds: the three punches before a skill take about this long

local ComboCoach = {
	Route = nil :: Route.Route?,
	Lit = nil :: string?, -- the button to press now; in a lesson Screens/Lesson says which
	ReadyIn = 0, -- seconds until all its skills are there again
	Top = 0, -- how high over the lower edge Screens/Coach or the prompt of Screens/Lesson reaches, in design pixels
	Landed = Signal.new() :: Signal.Signal<Route.Route, number>, -- done; and how often by now
}

local heldUntil = 0 -- os.clock: so long the last blow of it holds them

local function times(id: string): number
	return Mine.get("Combos")[id] or 0
end

-- The button of a skill of it, or nil while another set of skills is on the buttons.
local function buttonOf(step: string): string?
	if ComboWalk.isPunch(step) then
		return "M1"
	elseif step == Own.Special then
		return "Special"
	end
	local at = table.find(Own.Slots, step)
	return if at then `Skill{Shuffle.buttonOf(Own.Order, at)}` else nil
end

-- Is there anything to teach?
function ComboCoach.teaches(): boolean
	local route, told = ComboCoach.Route, ClientState.State.Tutorial
	if not route or Vitals.read().Awaken.Awake or not (told or Settings.get("ComboHelp")) then
		return false
	end
	for _, step in route.Steps do
		if not buttonOf(step) then
			return false
		end
	end
	if told then
		return told.Step == "Combo" and not told.Watch
	end
	local id = route.Character.Id
	local with = Mine.with(id)
	return times(id) < RULES.Times and with.Knockouts + with.Falls < RULES.Fights and not Now.State.InDuel
end

-- In a lesson every button but the one that is asked for steps back.
function ComboCoach.isQuiet(button: string): boolean
	local told = ClientState.State.Tutorial
	return told ~= nil and told.Step ~= "Over" and ComboCoach.Lit ~= button
end

-- What else stands over the health bar stays above this.
function ComboCoach.reach(): number
	return if ClientState.State.Tutorial or ComboCoach.teaches() then ComboCoach.Top else 0
end

local function someoneWithin(studs: number): boolean
	local own = Own.Body
	for _, body in Bodies.all() do
		if own and Aim.mayHurt(body) and not body.Model:GetAttribute("Downed") then
			if (Overlay.position(body) - own.Root.Position).Magnitude <= studs then
				return true
			end
		end
	end
	return false
end

local function longestWait(route: Route.Route): number
	local longest = 0
	for i = route.Done + 1, #route.Steps do
		if not ComboWalk.isPunch(route.Steps[i]) then
			longest = math.max(longest, Cooldowns.remaining(Own.Cooldowns, route.Steps[i], Own.time()))
		end
	end
	return longest
end

local function running(): ComboCue.Running?
	local cast = Own.Cast
	return if cast
		then { MoveId = cast.MoveId, Move = cast.Move, Frame = Own.castFrame(), HasHit = cast.HasHit }
		else nil
end

-- In a lesson the next button is asked for even if they stand too far away or it comes too late: the prompt says why it
-- failed. But never twice for one blow: a fourth punch would throw the king away.
function ComboCoach.next(): string?
	local route = ComboCoach.Route
	if not route or route.Finished or not ComboCoach.teaches() then
		return nil
	end
	Route.wait(route, os.clock())
	local wait = ComboCue.wait(route, running())
	return if wait and wait <= RULES.EarlyFrames then buttonOf(route.Steps[route.Done + 1]) else nil
end

-- Every frame, by Screens/Coach.
function ComboCoach.step()
	ComboCoach.Lit = nil
	local route = ComboCoach.Route
	if not route or not ComboCoach.teaches() then
		return
	end
	Route.wait(route, os.clock())
	ComboCoach.ReadyIn = if route.Finished then 0 else longestWait(route)
	if route.Done == 0 and ComboCoach.ReadyIn > SOON then
		return
	end
	local step = ComboCue.step(route, {
		HeldFrames = (heldUntil - os.clock()) * FPS,
		Running = running(),
		CanAct = (Own.canAct()),
		Reaches = function(id)
			return someoneWithin(MoveReach.of(ComboWalk.move(route.Character, id)))
		end,
		IsReady = function(id)
			return ComboWalk.isPunch(id) or Cooldowns.isReady(Own.Cooldowns, id, Own.time())
		end,
	}, RULES.EarlyFrames)
	ComboCoach.Lit = if step then buttonOf(step) else nil
end

local function become(body: any)
	ComboCoach.Route = if body then Route.new(body.Character, FirstCombo.of(body.Character)) else nil
end

function ComboCoach.start()
	Events.LocalBodyChanged:Connect(become)
	become(Bodies.mine())
	Events.HitSeen:Connect(function(hit)
		local own, route = Bodies.mine(), ComboCoach.Route
		if not own or not route or hit.Attacker ~= own.Id or hit.Victim == own.Id then
			return
		end
		local was, now = route.Finished, os.clock()
		Route.wait(route, now)
		Route.blow(route, hit.Move, Route.through(hit.Outcome), now, hit.Damage, hit.Victim)
		heldUntil = now + (hit.Stun or 0) / FPS
		if route.Finished and not was then
			ComboCoach.Landed:Fire(route, math.min(RULES.Times, times(route.Character.Id) + 1))
		end
	end)
end

return ComboCoach
