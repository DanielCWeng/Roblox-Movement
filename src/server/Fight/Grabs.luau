--!strict
--[[
	Grabs: one fighter holds another. Owner: CORE_KIT.
	The victim's root is welded to the holder's, so both are one body for physics and nobody sees them drift apart. For
	that time the holder's owner moves it.
]]

local Events = require("../Events")
local FightTypes = require("./FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("./Fighters")
local MoveBudget = require("../Body/MoveBudget")
local Puppets = require("../Body/Puppets")
local Push = require("../Body/Push")
local Tell = require("./Tell")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Hold = { Cast: Cast, Weld: Weld }

local MOST_SECONDS = 6 -- a hold that nobody ends

local Grabs = {}

local held: { [Fighter]: Hold } = {}

local function free(victim: Fighter)
	local hold = held[victim]
	if not hold then
		return
	end
	held[victim] = nil
	hold.Weld:Destroy()
	Puppets.setHeld(victim, false)
	FighterState.unlock(victim.State)
	if Fighters.get(victim.Id) ~= victim then
		return
	end
	if victim.Root:CanSetNetworkOwnership() then
		victim.Root:SetNetworkOwner(victim.Player)
	end
	MoveBudget.forgive(victim, 1)
	Tell.body(victim, { Kind = "Held" })
	Tell.near(victim, {
		Kind = "Grab",
		Fighter = hold.Cast.Fighter.Id,
		Victim = victim.Id,
		Offset = CFrame.identity,
		On = false,
	})
end

-- Holds until release, or until either of them leaves, dies or the holder is hit. offset is from the holder's
-- root. Pose names a pose in the holder's Poses module that is played on the victim.
function Grabs.hold(cast: Cast, victim: Fighter, offset: CFrame, pose: string?): boolean
	local holder = cast.Fighter
	if held[victim] or held[holder] or victim.State.dead or Fighters.get(victim.Id) ~= victim then
		return false
	end
	if victim.Cast then
		victim.Cast:Stop("Hit")
	end
	Push.stop(victim)
	FighterState.lock(victim.State, Fighters.time(victim), MOST_SECONDS)
	victim.Root.CFrame = holder.Root.CFrame * offset
	local weld = Instance.new("Weld")
	weld.Name = "Hold"
	weld.Part0, weld.Part1 = holder.Root, victim.Root
	weld.C0 = offset
	weld.Parent = holder.Root
	held[victim] = { Cast = cast, Weld = weld }
	Puppets.setHeld(victim, true)
	if holder.Root:CanSetNetworkOwnership() then
		holder.Root:SetNetworkOwner(holder.Player)
	end
	MoveBudget.forgive(victim, MOST_SECONDS)
	Tell.body(victim, { Kind = "Held", By = holder.Id, Offset = offset })
	Tell.near(victim, {
		Kind = "Grab",
		Fighter = holder.Id,
		Victim = victim.Id,
		Offset = offset,
		Pose = pose,
		On = true,
	})
	cast.Maid:Add(function()
		if held[victim] and held[victim].Cast == cast then
			free(victim)
		end
	end)
	return true
end

function Grabs.release(cast: Cast, victim: Fighter)
	if held[victim] and held[victim].Cast == cast then
		free(victim)
	end
end

function Grabs.isHeld(fighter: Fighter): boolean
	return held[fighter] ~= nil
end

Events.KnockedOut:Connect(free)
Events.FighterRemoved:Connect(function(fighter)
	free(fighter)
	for victim, hold in held do
		if hold.Cast.Fighter == fighter then
			free(victim)
		end
	end
end)

return Grabs
